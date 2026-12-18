"""Single-command front end to the dated IPv4 benchmarks."""
import argparse
import csv
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
from zipfile import ZIP_DEFLATED, ZipFile

from cases import ROOT, LAB, MODES, PROFILES, CATALOG, plan, saved
from presentation import display, persist


def sha(path):
    with path.open('rb') as raw:
        return hashlib.file_digest(raw,'sha256').hexdigest()


def guest_files(z,folder,driver,inputs,mode):
    """Prepare the complete offline guest and the host-side QEMU runtime."""
    nft=mode=='nft'
    kernel=ROOT/'build'/('bzImage-7.1.10-nft' if nft else 'bzImage-7.1.10')
    if not kernel.exists():
        raise ValueError('Build the KVM image first with bench/kernel.sh'+(' --nft' if nft else '')+
                         ' as described in README.md.')
    for binary in ('qemu-system-x86_64','busybox','cpio','ldd'):
        if not shutil.which(binary):
            raise ValueError(f'Missing {binary} for the KVM launcher. See README.md.')
    root=folder/'initrd'
    for item in ['bin','proc','sys','dev']:
        (root/item).mkdir(parents=True)
    busy=Path(shutil.which('busybox'))
    if subprocess.run(['ldd',busy],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL).returncode==0:
        raise ValueError('A static busybox is required for the KVM guest')
    shutil.copy(busy,root/'bin/busybox')
    (root/'bin/sh').symlink_to('busybox')
    shutil.copy(driver,root/'guest')
    for file in inputs:
        shutil.copy(file,root/file.name)
    (root/'init').write_text("""#!/bin/sh
/bin/busybox mount -t proc proc /proc
/bin/busybox mount -t sysfs sys /sys
/bin/busybox mount -t devtmpfs dev /dev
/bin/busybox uname -r
/bin/busybox cat /sys/devices/system/clocksource/clocksource0/current_clocksource
/guest "$@"
echo Guest_exit=$?
/bin/busybox poweroff -f
""")
    (root/'init').chmod(0o700)
    entries=['.']+sorted(str(f.relative_to(root)) for f in root.rglob('*'))
    with (folder/'guest.cpio').open('wb') as f:
        subprocess.run(['cpio','--quiet','-o','-H','newc'],cwd=root,text=True,
                       input='\n'.join(entries)+'\n',stdout=f,check=True)
    z.write(folder/'guest.cpio','payload/guest.cpio')
    z.write(kernel,'payload/kernel')
    qemu=Path(shutil.which('qemu-system-x86_64'))
    z.write(qemu,'payload/qemu')
    deps=subprocess.check_output(['ldd',qemu],text=True)
    if 'not found' in deps:
        raise ValueError('Unresolved QEMU dependencies')
    for dep in set(re.findall(r'\s(/[^\s]+)\s+\(0x',deps)):
        z.write(dep,'payload/lib/'+Path(dep).name)
    for n in ['bios-256k.bin','linuxboot_dma.bin','linuxboot.bin','kvmvapic.bin']:
        src=next((Path(p)/n for p in ('/usr/share/qemu','/usr/share/seabios') if (Path(p)/n).is_file()),None)
        if not src:
            raise ValueError(f'Missing QEMU firmware {n}')
        z.write(src,'payload/firmware/'+n)


def build_job(dest,spec):
    inputs=[]
    if spec['dataset']=='bypass':
        inputs=[ROOT/'data/bypass.save']
    elif spec['dataset'] in ('real100k','scatter100k','full'):
        inputs=[ROOT/'data/full.txt']
    for source in inputs:
        if not source.is_file():
            raise ValueError(f'Missing {source.name}. See the input instructions in README.md.')
    spec['input_sha256']={source.name:sha(source) for source in inputs}
    if 'full.txt' in spec['input_sha256'] and spec['input_sha256']['full.txt'] != (
            'd8fac51de6efde59eaf37113a390bf4a94f79039309825ed3c4ae272bdfe3048'):
        raise ValueError('full.txt differs from the recorded BGP view. See README.md.')
    protocol=ROOT/'results/protocol.json'
    if protocol.exists():
        hashes=json.loads(protocol.read_text())['tested_sha256']
        for source in inputs:
            k='gateway_policy' if source.name=='bypass.save' else 'full_view'
            if hashes[k]!=spec['input_sha256'][source.name]:
                raise ValueError(f'{source.name} differs from the recorded input')
    source=ROOT/'results/review/traces.csv'
    if spec['driver'] in ('matched','review') and source.is_file():
        with source.open() as f:
            spec['fingerprints']={r['seed']+'/'+r['round']:r['fingerprint'] for r in csv.DictReader(f)
                                  if r['dataset']==spec['dataset'] and r['profile']==spec['profile']}
        if len(spec['fingerprints'])!=9:
            raise ValueError('Missing fingerprints for the requested workload')
    subprocess.run(['bench/build_named.sh',spec['driver']],cwd=ROOT,check=True,stdout=sys.stderr)
    driver=ROOT/'build/named'/spec['driver']
    spec['driver_sha256']=sha(driver)
    with tempfile.TemporaryDirectory(prefix='routing-build-') as work:
        stage=Path(work)/'job.pyz'
        # Files in the reproducible public tar have Unix epoch timestamps.
        # Python clamps these to ZIP's earliest supported date (1980).
        with ZipFile(stage,'w',compression=ZIP_DEFLATED,compresslevel=2,strict_timestamps=False) as z:
            z.write(ROOT/'bench/worker.py','__main__.py')
            z.write(ROOT/'bench/presentation.py','presentation.py')
            z.writestr('review/__init__.py','')
            z.write(ROOT/'bench/review/ratios.py','review/ratios.py')
            if spec['mode'] in ('guest','linux','nft'):
                guest_files(z,Path(work),driver,inputs,spec['mode'])
            else:
                z.write(driver,'payload/driver')
                for f in inputs:
                    z.write(f,'payload/'+f.name)
            spec['payload']=[n[8:] for n in z.namelist() if n.startswith('payload/')]
            z.writestr('job.json',json.dumps(spec))
        with stage.open('rb') as src,dest.open('xb') as out:
            shutil.copyfileobj(src,out)


def remote_command(path):
    host=LAB.read_text().strip()
    if not re.fullmatch(r'[A-Za-z0-9_][A-Za-z0-9_.@-]*',host):
        raise ValueError('Expected a single SSH destination in lab.host')
    ssh=['ssh']
    config=Path.home()/'.ssh/config'
    if config.is_file():
        ssh+=['-F',str(config)]
    command="""set -eu
umask 077
d=$(mktemp -d /tmp/routing-job.XXXXXXXX)
trap 'rm -rf -- "$d"' EXIT
trap 'exit 130' INT HUP TERM
cd "$d"
cat > case.pyz
echo 'DIGEST  case.pyz' | sha256sum -c --quiet -
python3 -I -B case.pyz --stream
""".replace('DIGEST',sha(path))
    return ssh+['-T','-o','BatchMode=yes','-o','ConnectTimeout=10','-o','ServerAliveInterval=20',
                host,command]


def main():
    p=argparse.ArgumentParser(prog='./run_test.sh',description='Run a named IPv4 lookup benchmark.',
                              epilog=CATALOG,formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('case',nargs='?',metavar='METHOD-TABLE-CORE')
    p.add_argument('--list',action='store_true',help='show methods and examples')
    p.add_argument('--mode',choices=MODES,help='select an execution path')
    p.add_argument('--profile',choices=PROFILES,help='choose the address distribution')
    p.add_argument('--chain',action='store_true',help='depend on each preceding answer')
    p.add_argument('--quick',action='store_true',help='one measured pass with one seed')
    p.add_argument('--json',action='store_true',help='print machine-readable output')
    p.add_argument('--pmu',action='store_true',help='enable Intel counters for direct measurements')
    dest=p.add_mutually_exclusive_group()
    dest.add_argument('--saved',action='store_true',help='display original measurements offline')
    dest.add_argument('--local',action='store_true',help='run on the current host')
    dest.add_argument('--lab',action='store_true',help='run via SSH using lab.host')
    dest.add_argument('--bundle',type=Path,metavar='CASE.pyz',help='write a portable job for python3 on the target')
    args=p.parse_args()
    if args.list or not args.case:
        print(CATALOG)
        return
    spec=plan(args)
    if args.saved:
        if args.quick or args.pmu:
            p.error('--saved always reads all recorded rounds and their original settings')
        print(display(spec,saved(spec),'Recorded 2026-12-18 / i9-12900T',args.json))
        return
    if args.pmu and spec['mode']!='direct':
        p.error('--pmu is available with --mode direct')
    spec['pmu']=args.pmu
    if args.bundle:
        if args.bundle.exists():
            p.error('Bundle already exists. Choose a new path.')
        build_job(args.bundle,spec)
        print(f'Run on the target with python3 {args.bundle.name}')
        if spec['dataset']=='bypass':
            print('Private bundle contains the gateway policy.',file=sys.stderr)
        return
    local_hybrid=Path('/sys/devices/cpu_core/cpus').is_file() and Path('/sys/devices/cpu_atom/cpus').is_file()
    remote=args.lab or (not args.local and LAB.exists() and not local_hybrid
                        and not spec['cores'][0].startswith('cpu'))
    if remote and not LAB.is_file():
        p.error('Set lab.host to an SSH destination or use --local')
    with tempfile.TemporaryDirectory(prefix='routing-submit-') as work:
        path=Path(work)/'case.pyz'
        build_job(path,spec)
        if remote:
            cmd=remote_command(path)
            print(f'SSH to {LAB.read_text().strip()}',file=sys.stderr)
            with path.open('rb') as stream:
                output=subprocess.check_output(cmd,stdin=stream)
        else:
            output=subprocess.check_output([sys.executable,'-I','-B',path,'--stream'])
    persist(spec,json.loads(output),ROOT,args.json)


if __name__=='__main__':
    os.umask(0o077)
    try:
        main()
    except subprocess.CalledProcessError as e:
        sys.exit(f'{e.cmd[0]} exited with status {e.returncode}. No measurement saved.')
    except (OSError,ValueError) as e:
        sys.exit(f'Error: {e}')
