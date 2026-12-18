#!/usr/bin/env python3
"""Replay a recorded lookup case or run it in a fresh directory."""
import argparse
import csv
import hashlib
import json
from pathlib import Path
import re
import shlex
import subprocess
import sys
import tarfile
import tempfile
import time

from readings import (CORES, DATA, FOUR, JOBS, METHODS, ROOT, TABLES, check, csv_text,
                      expected, read_log, summarize)

HELP = """Usage: ./run_test.sh METHOD-TABLE-CORE [--saved] [--chain] [--json]
       ./run_test.sh suite-CORE [--saved]
       ./run_test.sh --check

Methods   vpp dpdk fib lpm lpm-trie hash sparse dir24 compare all ipset ipset-kvm
Tables    100 1000 100k real100k full
Cores     atom pcore ecore both all local
Groups    compare = VPP, DPDK, FIB helper, LPM trie
          all = the seven native lookup methods
          both = i9 P + E, all cores = Atom + i9 P + E
          suite = six native jobs (includes controls) and one UML ipset job
Options   --chain runs the four dependent methods on the two 100k tables
          --saved reads the archived results without SSH, root, or a build
          --cpu N pins one fresh case; local requires --cpu
          --host [user@]host selects one SSH host for a fresh case
          --host local forces the current machine
The ipset guest runs all five tables in one boot. The requested row is printed.
ipset-kvm is available on the i9 only. Use ipset for the three-core comparison.
"""
NAMES = {**METHODS, 'lpm-trie':'jit_lpm'}
MODES = ('atom', 'pcore', 'ecore', 'both', 'all', 'local')
BUILD = ROOT/'build'


def plan(case, chain):
    parts = case.rsplit('-', 1)
    check(len(parts)==2 and parts[1] in MODES, 'use METHOD-TABLE-CORE, see --list')
    spec, cpu = parts
    if spec == 'suite':
        check(not chain, 'suite already includes the chained tests')
        return cpu, [(j, expected(j)) for j in JOBS if j != 'guest'], None
    pair = spec.rsplit('-',1)
    check(len(pair)==2 and pair[1] in TABLES, 'invalid table, see --list')
    method, size = pair
    ds = TABLES[size]
    if method in ('ipset','ipset-kvm'):
        check(not chain, 'ipset has no chained case')
        if method == 'ipset-kvm':
            check(cpu not in ('atom','all'), 'Atom KVM guest did not boot. Use ipset-TABLE-CORE.')
        return cpu, [('uml' if method=='ipset' else 'guest',['ipset'])], ds
    if method=='compare' or (method=='all' and chain):
        ms = FOUR.copy()
    elif method=='all':
        ms = list(METHODS.values())
    else:
        check(method in NAMES, 'invalid method, see --list')
        ms = [NAMES[method]]
    if chain:
        check(ds.endswith('100k') and set(ms)<=set(FOUR), 'chained cases use VPP, DPDK, FIB or LPM on 100k')
        ms = [m+'_chain' for m in ms]
    if ds=='full' and 'jit_fib' in ms:
        others = [m for m in ms if m!='jit_fib']
        return cpu, ([('full', others)] if others else []) + [('fullfib',['jit_fib'])], ds
    return cpu, [(ds, ms)], ds


def endpoints(core, opts):
    configs = {}
    if not opts.host and (ROOT/'lab.host').exists():
        for line in (ROOT/'lab.host').read_text().splitlines():
            if line.strip() and not line.lstrip().startswith('#'):
                key, value, number = line.split()
                check(key in CORES and key not in configs, 'bad lab.host entry')
                configs[key] = value, int(number)
    for c in core:
        host, cpu = configs.get(c, ('local', CORES.get(c)))
        if opts.cpu is not None:
            cpu = opts.cpu
        if opts.host:
            host = opts.host
        check(cpu is not None and 0 <= cpu < 65536, 'provide --cpu to pin a local trial')
        check(re.fullmatch(r'[\w.]+(?:[\w.-]*@)?[\w.-]*', host) and not host.startswith('-'),
              'invalid SSH host')
        yield c, host, cpu


def files(job):
    if job=='uml':
        return [(BUILD/'uml'/file,file) for file in
                ('linux','uml-run.sh','uml-launch','uml.sha256','guest.cpio')]
    if job=='guest':
        b=BUILD/'kvm'
        ps=[b/f for f in ('kernel','qemu','guest.sh','guest.sha256','guest.cpio')]
        ps+=sorted((b/'firmware').glob('*'))+sorted((b/'lib').glob('*'))
        return [(p,p.relative_to(b).as_posix()) for p in ps]
    ps=[(ROOT/'bench/execute.sh','execute.sh'), (BUILD/'matched','matched')]
    dataset = 'full' if job=='fullfib' else job
    if not dataset.startswith('p'):
        ps.append((BUILD/(dataset+'.routes'),dataset+'.routes'))
    return ps


def ensure_payload(items):
    for f,_ in items:
        if not f.is_file():
            raise ValueError(f'missing {f.relative_to(ROOT)}. See METHODOLOGY.md for build commands.')


def sha(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest()


def package(stage, job):
    items=files(job)
    ensure_payload(items)
    manifest=stage/'payload.sha256'
    manifest.write_text(''.join(f'{sha(p)}  {name}\n' for p,name in items))
    archive=stage/'payload.tar.gz'
    def portable(entry):
        entry.uid=entry.gid=entry.mtime=0
        entry.uname=entry.gname=''
        return entry
    with tarfile.open(archive,'w:gz',compresslevel=1,dereference=True) as f:
        for path,name in items + [(manifest,manifest.name)]:
            f.add(path,arcname=name,recursive=False,filter=portable)
    return archive


def commands(core, cpu, job, methods):
    # Only static method names, a validated CPU label and an integer reach the shell.
    script = '''set -eu
umask 077
d=$(mktemp -d /tmp/route-case.XXXXXXXX)
trap 'rm -rf -- "$d"' EXIT
cd "$d"
tar -xzf -
sha256sum -c payload.sha256 >/dev/null
'''
    if core=='atom':
        script+='grep -q "Z3740" /proc/cpuinfo || { echo "expected Atom Z3740" >&2; exit 2; }\n'
    if core in ('pcore', 'ecore'):
        pmu = 'cpu_core' if core=='pcore' else 'cpu_atom'
        script += f"""grep -q 'i9-12900T' /proc/cpuinfo || {{ echo 'expected Core i9-12900T' >&2; exit 2; }}
awk -v n={cpu} -F, '{{for(i=1;i<=NF;i++){{split($i,a,"-"); if(n>=a[1] && n<=(a[2]?a[2]:a[1])) ok=1}}}} END{{exit !ok}}' /sys/bus/event_source/devices/{pmu}/cpus || {{ echo 'wrong core type' >&2; exit 2; }}
"""
    if job in ('uml','guest'):
        cmd = ['sh','uml-run.sh' if job=='uml' else 'guest.sh',str(cpu)]
    else:
        cmd = ['sh','execute.sh',str(cpu),job,','.join(methods)]
    return script + shlex.join(cmd)


def perform(core, host, cpu, jobs, ref, folder):
    rows=[]
    for job, methods in jobs:
        stage=folder/(core+'-'+job)
        stage.mkdir()
        archive=package(stage,job)
        script=commands(core,cpu,job,methods)
        config=Path.home()/'.ssh'/'config'
        ssh=['ssh'] + (['-F',str(config)] if config.is_file() else [])
        executable=['sh','-c',script] if host=='local' else ssh+[
            '-o','BatchMode=yes','-o','ConnectTimeout=8','-T',host,script]
        logfile=stage/'raw.log'
        try:
            with archive.open('rb') as data, logfile.open('wb') as out:
                result=subprocess.run(executable,stdin=data,stdout=out,timeout=150)
            check(result.returncode==0, f'job failed, see {logfile}')
        finally:
            archive.unlink(missing_ok=True)
        status,traces,values=read_log(logfile,core,cpu,job,methods)
        check(all(ref.get(k)==v for k,v in traces.items()), f'fingerprint mismatch in {logfile}')
        (stage/'job.json').write_text(json.dumps(status,indent=2)+'\n')
        rows.extend(values)
    return rows


def load_saved(cores, jobs):
    rows=[]
    for core in cores:
        for job,methods in jobs:
            _,_,all_rows=read_log(DATA/'raw'/f'{core}-{job}.log',core,CORES[core],job)
            use=[r for r in all_rows if r['method'] in methods]
            check({r['method'] for r in use}==set(methods), 'missing method')
            rows.extend(use)
    return rows


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('case',nargs='?')
    for flag in ('list','check','chain','saved','json'):
        p.add_argument('--'+flag,action='store_true')
    p.add_argument('--host')
    p.add_argument('--cpu',type=int)
    args=p.parse_args()
    if args.check:
        for name in ('bench/report.py','fib-config/bench/analyze.py','bench/figures.py'):
            subprocess.run([sys.executable,'-B',name,'--check'],check=True)
        subprocess.run([sys.executable,'-B','bench/verify.py'],check=True)
        return
    if args.list or not args.case:
        print(HELP)
        return
    target,jobs,dataset=plan(args.case,args.chain)
    cores={'all':list(CORES),'both':['pcore','ecore']}.get(target,[target])
    check(len(cores)==1 or (args.host is None and args.cpu is None), 'pin one case at a time')
    if args.saved:
        check(not args.host and args.cpu is None and target!='local', 'use a recorded core without host/CPU overrides')
        rows=load_saved(cores,jobs)
    else:
        for j,_ in jobs:
            ensure_payload(files(j))
        with (DATA/'traces.csv').open() as f:
            ref={(r['dataset'],int(r['round'])):(r['profile'],int(r['queries']),int(r['hits']),int(r['fingerprint']))
                 for r in csv.DictReader(f)}
        base=ROOT/'runs'
        base.mkdir(exist_ok=True)
        stamp=time.strftime('%Y%m%d-%H%M%S')
        folder=Path(tempfile.mkdtemp(dir=base,prefix=stamp+'-'+args.case+'-'))
        print(f'Saving {folder.relative_to(ROOT)}/',file=sys.stderr)
        rows=[]
        for c,host,cpu in endpoints(cores,args):
            rows.extend(perform(c,host,cpu,jobs,ref,folder))
        (folder/'rounds.csv').write_text(csv_text(rows))
        (folder/'summary.csv').write_text(csv_text(summarize(rows)))
    data=summarize([r for r in rows if dataset is None or r['dataset']==dataset])
    data.sort(key=lambda r: (cores.index(r['core']),r['dataset'],r['mode'],r['method']))
    if args.json:
        print(json.dumps(data,indent=2))
        return
    print('core    method           table        mode      mean ns   round 1   round 2   round 3')
    for r in data:
        print('{core:7} {method:16} {dataset:12} {mode:7} {mean_ns:9.2f} {round1_ns:9.2f} {round2_ns:9.2f} {round3_ns:9.2f}'.format(**r))


if __name__=='__main__':
    try:
        main()
    except (OSError,ValueError,subprocess.SubprocessError) as e:
        sys.exit(str(e))
