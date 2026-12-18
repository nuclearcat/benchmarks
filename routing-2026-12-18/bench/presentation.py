"""Validate each named trial, aggregate exact durations and format the comparison."""
import csv
from datetime import datetime, timezone
import json
from pathlib import Path
import os
import sys

from review.ratios import factors

DESCRIPTIONS={
    'native':'native / 64 keys per batch / elapsed time',
    'guest':'Linux 7.1.10 KVM / up to 4,096 keys / elapsed time',
    'linux':'Linux 7.1.10 KVM / 4,096 keys / active time',
    'nft':'Linux 7.1.10 KVM / nftables / 4,096 keys / active time',
    'direct':'native / direct scalar or x4 / ordinary pages',
    'thp':'native / direct scalar or x4 / large pages requested',
}
MIX={'uniform32':'uniform IPv4','uniform':'filtered uniform unicast','mixed':'50% hits, shuffled',
     'hit':'hits only','miss':'misses only','hot':'repeated 50% mix'}


def check(condition, explanation):
    if not condition:
        raise ValueError(explanation)


def validate(spec, run):
    ds,profile,n=spec['dataset'],spec['profile'],spec['queries']
    mode,seed,rounds=spec['mode'],run['seed'],spec['rounds']
    methods=set(spec['methods'].values())
    lines=run['log'].splitlines()
    check(lines.count('PASS')==1 and not any(l.startswith(('FAIL','ERROR','BUG:','Oops:')) for l in lines),
          'Missing PASS or error in benchmark output')
    if mode in ('linux','nft','guest'):
        check('Guest_exit=0' in lines and 'kvm-clock' in lines,'KVM guest failed or kvm-clock unavailable')
    data=[l.split(',') for l in lines if l.startswith('DATA,')]
    check(len(data)==1 and data[0][1:3]==[ds,str(spec['prefixes'])],'Incorrect prefix count')
    checks=[l.split(',') for l in lines if l.startswith('CHECK,')]
    check(len(checks)==1 and checks[0][1]==ds and int(checks[0][2])>0 and
          int(checks[0][3])==len(methods),'Boundary checks missing')
    params=[l.split(',')[1:] for l in lines if l.startswith('PARAMS,')]
    check(len(params)==1,'Missing driver parameters')
    p=params[0]
    if spec['driver']=='review':
        check(p[0]==run['flag'],'Incorrect execution mode')
        p=p[1:]
    check(list(map(int,p[:3]))==[rounds,n,seed],'Incorrect run parameters')
    if mode in ('native','direct','thp'):
        check(int(p[3])==run['cpu'],'Wrong CPU for native driver')
    if mode=='native':
        check(int(p[-1])==64,'Wrong batch size')
        if methods.intersection({'jit_fib','jit_fib_chain'}):
            check('ISOLATION,new_netns_lo_only' in lines,'FIB namespace check failed')
        jits={l.split(',')[2] for l in lines if l.startswith('JIT,') and int(l.split(',')[3])>0}
        check(jits=={m for m in methods if m.startswith('jit_')},'Missing BPF JIT confirmation')
    check([l for l in lines if l.startswith('ROUND,')]==[f'ROUND,{ds},{r}' for r in range(rounds+1)],
          'Incomplete warm-up or measured round')
    traces={}
    rows={}
    for fields in csv.reader(lines):
        if not fields: continue
        if fields[0]=='TRACE':
            _,table,mix,i,count,hits,*tail=fields
            check((table,mix,count)==(ds,profile,str(n)) and i not in traces,'Unexpected trace')
            traces[i]=(int(hits),tail[-1])
            known=spec.get('fingerprints',{}).get(f'{seed}/{i}')
            if known:
                check(tail[-1]==known,'Probe fingerprint differs from the recorded trace')
        if fields[0]!='ROW': continue
        _,table,mix,method,i,count,hits,elapsed,*tail=fields
        check((table,mix,count)==(ds,profile,str(n)) and method in methods,'Unexpected timed row')
        check((method,i) not in rows and int(elapsed)>0,'Duplicate or empty measurement')
        hits=int(hits)
        check(0<=hits<=n,'Invalid hit count')
        if profile in ('hit','miss','mixed','hot'):
            check(hits=={'hit':n,'miss':0,'mixed':n//2,'hot':n//2}[profile],'Incorrect hit rate')
        if spec['driver'] in ('matched','review'):
            check(i in traces and traces[i][0]==hits,'Trace does not match measured hits')
        if mode=='native':
            check(int(tail[0])*64==n,'Incomplete native batch')
        if mode in ('linux','nft'):
            check(int(tail[2])*4096==n,'Incomplete Linux batch')
        steal=int(tail[0]) if mode in ('linux','nft') else 0
        check(0<=steal<int(elapsed),'Invalid reported steal time')
        rows[method,i]=(int(elapsed)-steal,hits)
    indices=[str(i) for i in range(1,rounds+1)]
    check(set(rows)=={(m,i) for m in methods for i in indices},'Missing measured method or round')
    for i in indices:
        check(len({rows[m,i][1] for m in methods})==1,'Methods have different inputs')
    return {m:(sum(rows[m,i][0] for i in indices),sum(rows[m,i][1] for i in indices)) for m in methods}


def aggregate(spec,runs):
    check([(r['core'],r['seed']) for r in runs]==[(c,s) for c in spec['cores'] for s in spec['seeds']],
          'Incomplete run sequence')
    result=[]
    for c in spec['cores']:
        group=[r for r in runs if r['core']==c]
        check(len({r['cpu'] for r in group})==1,'Core changed during measurement')
        totals=[validate(spec,r) for r in group]
        count=len(group)*spec['rounds']*spec['queries']
        for label,m in spec['methods'].items():
            result.append(dict(core=c,cpu=group[0]['cpu'],method=label,
                               ns=sum(r[m][0] for r in totals)/count,
                               hits=sum(r[m][1] for r in totals),lookups=count))
    return result


def display(spec,stats,source,as_json=False):
    ratios=[]
    lines=[f"{source}  |  {spec['dataset']} ({spec['prefixes']:,} prefixes)  |  {MIX[spec['profile']]}",
           DESCRIPTIONS[spec['mode']]+' / '+('dependent' if spec['chain'] else 'independent')]
    for c in spec['cores']:
        rows=[r for r in stats if r['core']==c]
        first=rows[0]
        check(len({(x['hits'],x['lookups']) for x in rows})==1,'Inconsistent workload totals')
        lines.append(f"\n{c} (CPU {first['cpu']})   {first['lookups']:,} lookups per method   "
                     f"{first['hits']/first['lookups']:.4%} hits")
        methods={r['method']:r['ns'] for r in rows}
        for m,v in methods.items():
            lines.append(f"  {m:<17} {v:9.2f} ns/lookup")
        if {'vpp','dpdk','fib','lpm'}<=methods.keys():
            q=factors(methods['vpp'],methods['dpdk'],methods['fib'],methods['lpm'])
            ratios.append(dict(core=c,**q))
            lines.extend(['  Time ratios            / VPP     / DPDK',
                          f"  FIB via BPF         {q['fib_over_vpp']:7.1f}×   {q['fib_over_dpdk']:7.1f}×",
                          f"  BPF LPM trie        {q['trie_over_vpp']:7.1f}×   {q['trie_over_dpdk']:7.1f}×",
                          f"  Range               {min(q.values()):.1f}–{max(q.values()):.1f}×"])
    if ratios and spec['dataset']=='scatter100k':
        lines.append('\nPublished 100k range: 44.7–70.2× (separate platform and workload).')
    output=dict(source=source,case=spec['name'],mode=spec['mode'],dataset=spec['dataset'],
                profile=spec['profile'],dependent=spec['chain'],measurements=stats,ratios=ratios)
    return json.dumps(output,indent=2) if as_json else '\n'.join(lines)


def persist(spec,capture,base,as_json=False):
    stats=aggregate(spec,capture['runs'])
    source=f"Measured on {capture['model']} / Linux {capture['kernel']}"
    root=Path(base)/'runs'
    root.mkdir(mode=0o700,exist_ok=True)
    prefix=datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%SZ-')+spec['name']+'-'
    path=root/(prefix+os.urandom(5).hex())
    path.mkdir(mode=0o700)
    for r in capture['runs']:
        (path/f"{r['core']}-{r['seed']}.log").write_text(r['log'])
    meta={k:v for k,v in capture.items() if k!='runs'}
    meta.update(spec)
    (path/'run.json').write_text(json.dumps(meta,indent=2)+'\n')
    (path/'summary.json').write_text(display(spec,stats,source,True)+'\n')
    with (path/'summary.csv').open('w') as f:
        w=csv.DictWriter(f,fieldnames=stats[0],lineterminator='\n')
        w.writeheader()
        w.writerows(stats)
    print(display(spec,stats,source,as_json))
    print('Saved',path,file=sys.stderr)
