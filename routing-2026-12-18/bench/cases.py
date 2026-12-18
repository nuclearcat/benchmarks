"""Map human-readable names to existing drivers, workload IDs and saved results."""
from pathlib import Path
import csv
import re
import json

ROOT=Path(__file__).resolve().parents[1]
LAB=ROOT/'lab.host'
TABLES={
    '4': ('example4',4), '100': ('p100',100), '1k': ('p1000',1000),
    '100k': ('scatter100k',100000),
    'real100k': ('real100k',100000), 'full': ('full',1109764),
}
if (ROOT/'results/gateway.json').is_file():
    TABLES['gateway']=('bypass',json.loads((ROOT/'results/gateway.json').read_text())['bypass']['entries'])
PRIVATE='gateway' in TABLES
SETS={'1000':'1k','scatter100k':'100k','100k-real':'real100k',
      '100k-bgp':'real100k','fullview':'full','bgp':'full'}
if PRIVATE:
    SETS['bypass']='gateway'
ARTICLE={'vpp':'vpp','dpdk':'dpdk','fib':'jit_fib','lpm':'jit_lpm'}
ARRAYS={'hash':'jit_hash','sparse':'jit_dir16','dir24':'jit_dir24'}
LOW={'fib-direct':'fib','raw-lpm':'raw_lpm','raw-hash':'raw_hash'}
IPSET={'ipset':'ipset','ipset-large':'ipset_large','ipset-expanded':'ipset_expanded'}
EXTRA={'sparse16':'jit_dir16_u16','dir24-16':'jit_dir24_u16','hash-expanded':'jit_expanded'}
NFT={'nft-hash':'nft_hash','nft-auto':'nft_auto','nft-interval':'nft_interval'}
DIRECT={'vpp':'vpp','dpdk':'dpdk','vpp4':'vpp4','dpdk4':'dpdk4'}
NATIVE={**ARTICLE,**ARRAYS}
GUEST={**NATIVE,**LOW,'vpp':'vpp_batch','dpdk':'dpdk_batch'}
LINUX={**IPSET,**ARRAYS,**LOW,**EXTRA,'lpm':'jit_lpm','fib':'jit_fib'}
if not PRIVATE:
    del LINUX['ipset-large'], LINUX['ipset-expanded']
MODES={'native':NATIVE,'direct':DIRECT,'thp':DIRECT,'guest':GUEST,'linux':LINUX,'nft':NFT}
ALIASES={'lpm-trie':'lpm','trie':'lpm','bpf-lpm':'lpm','bpf-hash':'hash','bpf-fib':'fib',
         'linux-fib':'fib-direct','dir16':'sparse','article':'compare','nft':'nft-hash'}
PROFILES=['uniform','mixed','hit','miss','hot']
CATALOG=f"""Run one case with ./run_test.sh METHOD-TABLE-CORE [options]

Examples
  ./run_test.sh vpp-100k-pcore
  ./run_test.sh compare-100k-both --saved
  ./run_test.sh compare-100k-pcore --chain --quick
  ./run_test.sh dpdk-real100k-ecore --mode direct
  ./run_test.sh lpm-trie-full-ecore --profile mixed
  ./run_test.sh ipset-{'gateway' if PRIVATE else '100'}-pcore
  ./run_test.sh hash-1000-pcore
  ./run_test.sh vpp-100-cpu0 --local --quick

Tables    4 (nested), 100 and 1000 (/24),{' gateway (private),' if PRIVATE else ''}
          100k (scattered), real100k (sampled BGP), full (1,109,764 BGP)
Cores     pcore, ecore, both (sequential), cpuN (explicit logical CPU)
Methods   compare = vpp + dpdk + fib (BPF helper) + lpm (LPM_TRIE)
          all = all compatible methods in the selected mode
"""
for mode,methods in MODES.items():
    CATALOG += f'  {mode:8}  '+', '.join(methods)+'\n'
CATALOG+=f"""
The mode is inferred from the method unless --mode is supplied.
native    64 keys per group, independent by default. --chain adds dependency.
direct    Direct user-space loops, ordinary pages. thp requests large pages.
guest     KVM, matched groups up to 4,096, elapsed time.
linux     KVM, ipset and BPF, active time. nft uses a separate KVM image.
Defaults  Uniform IPv4 for 4, 100k and real100k. 50% hits for other tables.
          For linux/nft, uniform uses the filtered unicast generator.
Profiles  --profile uniform, mixed or hit. Other modes besides native also
          support miss and hot (repeated 50% mix).
Limits    {'ipset-large and ipset-expanded require gateway.' if PRIVATE else 'Saved linux and nft results cover 100, 1000 and full.'}
          hash-expanded requires {'gateway or ' if PRIVATE else ''}full. sparse16 cannot index scattered 100k.
--saved   Reads original results only. No compilation, SSH or benchmark.
--quick   One seed, one measured pass. Default uses the original 3 seeds.
"""


def plan(args):
    name=args.case.lower().replace('_','-')
    try:
        case,core=name.rsplit('-',1)
        table=next(t for t in sorted([*TABLES,*SETS],key=len,reverse=True) if case.endswith('-'+t))
        method=case[:-len(table)-1]
    except (ValueError,StopIteration):
        raise ValueError('Expected METHOD-TABLE-CORE, e.g. vpp-100k-pcore. See --list.') from None
    method=ALIASES.get(method,method)
    ds,size=TABLES[SETS.get(table,table)]
    if core=='both':
        cores=['pcore','ecore']
    elif core in ('pcore','ecore') or re.fullmatch(r'cpu[0-9]+',core):
        cores=[core]
    else:
        raise ValueError('Core must be pcore, ecore, both or cpuN.')
    if args.saved and core.startswith('cpu'):
        raise ValueError('Saved means are indexed by pcore or ecore.')
    if method in ('all','compare') or method in NATIVE:
        default='native'
    elif method in DIRECT:
        default='direct'
    elif method in NFT:
        default='nft'
    elif method in LINUX:
        default='linux'
    else:
        raise ValueError(f'Unknown method {method!r}. See --list.')
    mode=args.mode or default
    available=MODES[mode].copy()
    if ds=='scatter100k':
        available.pop('sparse16',None)
        if method=='sparse16':
            raise ValueError('The scattered 100k table needs 50,841 child pages. Use sparse (32-bit cells).')
    if ds!='bypass':
        available.pop('ipset-large',None)
        available.pop('ipset-expanded',None)
    if ds not in ('bypass','full'):
        available.pop('hash-expanded',None)
    if method=='all':
        selected=available
    elif method=='compare' and mode in ('native','guest'):
        selected={k:available[k] for k in ARTICLE}
    elif method in available:
        selected={method:available[method]}
    else:
        raise ValueError(f'{method} is unavailable for {table} in {mode} mode. See --list.')
    if args.chain:
        if mode not in ('native','direct','thp') or any(k.endswith('4') and k in DIRECT for k in selected):
            raise ValueError('--chain requires native methods or a scalar direct method.')
        selected={k:v+'_chain' for k,v in selected.items()}
    profile=args.profile or ('uniform' if ds in ('example4','scatter100k','real100k') else 'mixed')
    if mode=='native' and profile in ('miss','hot'):
        raise ValueError('Use --mode guest or --mode direct for hot or miss probes.')
    main=mode in ('linux','nft')
    if args.saved and main and ds not in ('p100','p1000','bypass','full'):
        raise ValueError('No saved Linux/ipset or nftables measurement for this table. Omit --saved to run it.')
    if profile=='uniform' and not main:
        profile='uniform32'
    seed=2026121802 if main else 2026121822
    driver={'native':'matched','linux':'guest','nft':'nft'}.get(mode,'review')
    return dict(name=name,cores=cores,dataset=ds,prefixes=size,mode=mode,methods=selected,
                profile=profile,chain=args.chain,driver=driver,queries=262144 if main else 1000000,
                rounds=1 if args.quick else (10 if main else 3),
                seeds=list(range(seed,seed+(1 if args.quick else 3))))


def saved(spec):
    mode=spec['mode']
    main=mode in ('linux','nft')
    if main:
        path=ROOT/'results/cores.csv'
    else:
        path=ROOT/'results/review'/('summary64.csv' if mode=='native' else 'summary.csv')
    if not path.is_file():
        raise ValueError(f'No recorded {mode} results in this distribution. Omit --saved to measure it.')
    with path.open() as f:
        rows=[r for r in csv.DictReader(f) if r['dataset']==spec['dataset'] and r['profile']==spec['profile']]
    result=[]
    for core in spec['cores']:
        kind=core[0].upper()
        for label,m in spec['methods'].items():
            if main:
                subset=[r for r in rows if r['experiment']==('nftables' if mode=='nft' else 'kvm') and r['method']==m]
            else:
                experiment={'direct':'pmu','guest':'vm'}.get(mode,mode)
                subset=[r for r in rows if r['core']==kind and r['method']==m and r.get('mode','native')==experiment]
            if len(subset)!=1:
                raise ValueError(f'No original result for {label} on this table and mode. Omit --saved to measure it.')
            x=subset[0]
            result.append(dict(core=core,cpu=8 if kind=='P' else 20,method=label,
                    ns=float(x[kind.lower()+'_core_ns'] if main else x['mean_ns']),
                    hits=int(x['hits_per_core' if main else 'hits']),
                    lookups=int(x['lookups_per_core' if main else 'queries'])))
    return result
