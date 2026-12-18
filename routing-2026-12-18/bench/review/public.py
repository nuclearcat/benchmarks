#!/usr/bin/env python3
"""Run only the public inputs. No private files, devices or network access are required at runtime."""
import argparse
import csv
import hashlib
import os
from pathlib import Path
from statistics import mean
import subprocess
from collections import defaultdict

root=Path(__file__).resolve().parents[2]
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--cpu',required=True,type=int,help='Available logical CPU to pin')
p.add_argument('--mode',choices=['plain','pmu','thp'],default='plain')
p.add_argument('--rib',action='store_true',help='Add both 100k sets and the full RIPE view')
p.add_argument('--out',type=Path,required=True,help='A new, empty output directory')
p.add_argument('--smoke',action='store_true',help='Check the build with small probes instead of measuring')
args=p.parse_args()
if args.cpu not in os.sched_getaffinity(0):
    p.error('The CPU is outside the allowed CPU set')
os.sched_setaffinity(0,{args.cpu})
tables=['example4','p100','p1000']
data=root/'data'
if args.rib:
    with (data/'full.txt').open('rb') as f:
        if hashlib.file_digest(f,'sha256').hexdigest()!='d8fac51de6efde59eaf37113a390bf4a94f79039309825ed3c4ae272bdfe3048':
            p.error('Expected the AS20612 IPv4 view extracted from RRC20 on 2026-12-18')
    tables+=['scatter100k','real100k','full']
tables+=['sweep']
out=args.out.resolve()
out.mkdir(parents=True,exist_ok=False)
rounds,n,seeds=(1,16000,[222]) if args.smoke else (3,1000000,[2026121822,2026121823,2026121824])
expected={'vpp','vpp4','dpdk','dpdk4','vpp_chain','dpdk_chain','memcpy'}
stats=defaultdict(list)
for seed in seeds:
    cmd=[str(root/'build/review'),'--'+args.mode,str(rounds),str(n),str(seed),*tables]
    file=out/f'{seed}.log'
    print('Running',seed,flush=True)
    with file.open('x') as f:
        subprocess.run(cmd,cwd=data if args.rib else root,stdout=f,check=True)
    log=file.read_text().splitlines()
    assert log[-1]=='PASS' and log[0].split(',')[5]==str(args.cpu)
    sets,keys,seen=[],{},defaultdict(set)
    for x in csv.reader(log):
        if x[0]=='CHECK':
            assert int(x[3])==len(expected)
            sets.append(x[1])
        if x[0]=='TRACE':
            key=(x[1],x[2],int(x[3]))
            assert key not in keys and int(x[4])==n
            keys[key]=int(x[5])
        if x[0]=='ROW':
            _,ds,prof,m,i,nn,hits,ns,*rest=x
            key=(ds,prof,int(i))
            assert m not in seen[key] and int(nn)==n and int(hits)==keys[key] and int(ns)>0
            seen[key].add(m)
            stats[ds,prof,m].append((int(ns),int(hits)))
    assert sets==tables and len(keys)==((len(tables)-1)*5+16)*rounds
    assert keys.keys()==seen.keys() and all(v==expected for v in seen.values())
if args.smoke:
    print('Smoke test passed. No benchmark estimates reported.')
else:
    with (out/'means.csv').open('x',newline='') as f:
        w=csv.writer(f,lineterminator='\n')
        w.writerow(['cpu','mode','dataset','profile','method','lookups','hit_pct','mean_ns','seed_1_ns','seed_2_ns','seed_3_ns'])
        for (ds,prof,m),records in sorted(stats.items()):
            assert len(records)==rounds*len(seeds)
            count=len(records)*n
            total=sum(v[0] for v in records)
            hits=sum(v[1] for v in records)
            means=[mean(x[0] for x in records[i:i+rounds])/n for i in range(0,len(records),rounds)]
            w.writerow([args.cpu,args.mode,ds,prof,m,count,round(100*hits/count,6),round(total/count,7),
                        *[round(v,7) for v in means]])
            if prof=='uniform32' and m in ['vpp','dpdk']:
                print(f'{ds:14} {m:5} {total/count:7.2f} ns   {hits/count:.4%} hits')
    print('Saved',out/'means.csv')
