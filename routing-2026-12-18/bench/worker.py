"""Entry point of a self-contained, short-lived benchmark job."""
import json
import os
from pathlib import Path
import platform
import pwd
import hashlib
import subprocess
import sys
import zipimport

from presentation import persist, validate


def cpu_set(path):
    if not path.is_file():
        return set()
    result=set()
    for group in path.read_text().strip().split(','):
        lo,_,hi=group.partition('-')
        result.update(range(int(lo),int(hi or lo)+1))
    return result


def choose(core, allowed, types):
    if core.startswith('cpu'):
        cpu=int(core[3:])
        if cpu not in allowed:
            raise ValueError(f'CPU {cpu} is outside the allowed CPU set')
        return cpu
    candidates=types[core] & allowed
    if not candidates or types['pcore'] & types['ecore']:
        raise ValueError(f'No verified {core} on this host. Use an explicit -cpuN suffix or the Intel lab.')
    preferred={'pcore':8,'ecore':20}[core]
    return preferred if preferred in candidates else min(candidates)


def hardware():
    root=Path('/sys/devices')
    types={k:cpu_set(root/pmu/'cpus') for k,pmu in [('pcore','cpu_core'),('ecore','cpu_atom')]}
    allowed=os.sched_getaffinity(0)
    text=Path('/proc/cpuinfo').read_text()
    model=next((l.split(':',1)[1].strip() for l in text.splitlines() if l.startswith('model name')),platform.machine())
    return model,allowed,types


def command(spec,seed,cpu):
    mode=spec['mode']
    vm=mode in ('guest','linux','nft')
    flag={'direct':'--plain','thp':'--thp','guest':'--vm'}.get(mode,'')
    if mode=='direct' and spec.get('pmu'):
        flag='--pmu'
    args=['--only',','.join(spec['methods'].values()),spec['profile']]
    if flag:
        args.append(flag)
    args.extend(map(str,[spec['rounds'],spec['queries'],seed,spec['dataset']]))
    if vm:
        if not os.access('/dev/kvm',os.R_OK|os.W_OK):
            raise ValueError('KVM is required on the execution host for this mode')
        cmd=['./lib/ld-linux-x86-64.so.2','--library-path','./lib','./qemu','-L','firmware',
             '-nodefaults','-no-user-config','-display','none','-no-reboot','-nic','none',
             '-serial','stdio','-monitor','none','-accel','kvm','-cpu','host','-smp','1',
             '-m','4096','-kernel','kernel','-initrd','guest.cpio',
             '-append','console=ttyS0 loglevel=4 panic=-1 -- '+' '.join(args)]
    else:
        cmd=['./driver',*args]
    return ['taskset','-c',str(cpu),*cmd],flag


def execute(zipfile,work,spec):
    model,allowed,types=hardware()
    selected={name:choose(name,allowed,types) for name in spec['cores']}
    if platform.machine()!='x86_64':
        raise ValueError('The supplied drivers require x86-64 Linux')
    vm=spec['mode'] in ('guest','linux','nft')
    privileged=spec['mode']=='native' and any(m.startswith('jit_') for m in spec['methods'].values())
    if vm and not Path('/dev/kvm').exists():
        raise ValueError('No /dev/kvm on the execution host')
    for name in spec['payload']:
        relative=Path(name)
        if relative.is_absolute() or '..' in relative.parts:
            raise ValueError('Unexpected job path')
        dst=work/relative
        dst.parent.mkdir(parents=True,exist_ok=True)
        data=zipfile.get_data('payload/'+name)
        if name=='driver' and hashlib.sha256(data).hexdigest()!=spec['driver_sha256']:
            raise ValueError('Driver checksum mismatch')
        if name in spec['input_sha256'] and hashlib.sha256(data).hexdigest()!=spec['input_sha256'][name]:
            raise ValueError('Input checksum mismatch')
        with dst.open('xb') as f:
            f.write(data)
        del data
        dst.chmod(0o700 if dst.name in ('driver','qemu','ld-linux-x86-64.so.2') else 0o600)
    # Run QEMU and ordinary lookup loops unprivileged even on the root lab login.
    wrapper=[]
    if os.geteuid()==0 and not privileged and not spec.get('pmu') and spec['mode']!='thp':
        nobody=pwd.getpwnam('nobody')
        gid=Path('/dev/kvm').stat().st_gid if vm else nobody.pw_gid
        for entry in [*work.rglob('*'),work]:
            os.chown(entry,nobody.pw_uid,gid)
        wrapper=['setpriv','--reuid',str(nobody.pw_uid),'--regid',str(gid),'--clear-groups','--no-new-privs']
    result=dict(model=model,kernel=platform.release(),selected=selected,allowed=sorted(allowed),
                topology={k:sorted(v) for k,v in types.items()},runs=[])
    for core,cpu in selected.items():
        for seed in spec['seeds']:
            cmd,flag=command(spec,seed,cpu)
            print(f"Running {spec['name']} on {core} CPU {cpu}, seed {seed}",file=sys.stderr,flush=True)
            p=subprocess.run(wrapper+cmd,cwd=work,stdin=subprocess.DEVNULL,stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT,timeout=900,text=True,errors='replace',
                             env={'PATH':'/usr/sbin:/usr/bin:/sbin:/bin','LC_ALL':'C','HOME':'.'})
            part=dict(core=core,cpu=cpu,seed=seed,flag=flag,log=p.stdout)
            try:
                if p.returncode:
                    raise ValueError(f'Driver exited with status {p.returncode}')
                validate(spec,part)
            except ValueError:
                print(p.stdout[-1600:],file=sys.stderr)
                raise
            result['runs'].append(part)
    return result


if __name__=='__main__':
    os.umask(0o077)
    try:
        # The lab has minimal Python. zipimport and os.urandom work without
        # zipfile, shutil or tempfile installed on the target.
        z=zipimport.zipimporter(sys.argv[0])
        spec=json.loads(z.get_data('job.json'))
        d=Path('/tmp')/('route-test-'+os.urandom(12).hex())
        d.mkdir(mode=0o700)
        try:
            result=execute(z,d,spec)
        finally:
            subprocess.run(['rm','-rf','--',str(d)],check=True)
        if sys.argv[1:]==['--stream']:
            print(json.dumps(result))
        else:
            persist(spec,result,Path.cwd())
    except (OSError,ValueError,subprocess.SubprocessError) as e:
        sys.exit(f'Benchmark failed: {e}')
