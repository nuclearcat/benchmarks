#!/usr/bin/env python3
"""Check published values, object listings and negative cases with the standard library."""
import csv
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile
from xml.etree import ElementTree

from readings import CORES, DATA, METHODS, ROOT, check, read_log
from run_test import plan

FIB = ROOT/'fib-config'
STUDY = FIB/'results'
CODES = ['00','01','10','11']


def sha(data):
    return hashlib.sha256(data).hexdigest()


def records(path):
    with path.open(newline='') as f:
        return list(csv.DictReader(f))


def table(path, header):
    lines = path.read_text().splitlines()
    start = next(i for i, line in enumerate(lines) if line.startswith('| '+header+' |'))
    out = []
    for line in lines[start+2:]:
        if not line.startswith('|'):
            break
        out.append([s.strip() for s in line.strip('|').split('|')])
    return out


def displayed():
    main = ROOT/'README.md'
    comp = FIB/'README.md'
    summary = {(r['core'],r['dataset'],r['mode'],r['method']):float(r['mean_ns'])
               for r in records(DATA/'summary.csv')}
    names = {'p100':'100 /24s','p1000':'1,000 /24s','scatter100k':'Scattered 100k',
             'real100k':'BGP sample 100k','full':'Full view'}
    native, ipset, matrix = [], [], []
    timings = {(r['dataset'],r['method'],r['config']):float(r['mean_ns'])
               for r in records(STUDY/'means.csv')}
    for ds, label in names.items():
        for c, short in zip(CORES, ('Atom','P','E'), strict=True):
            vals = [f'{summary[c,ds,"native",m]:,.2f}' for m in METHODS.values()]
            native.append([label if c=='atom' else '',short]+vals)
        ipset.append([label]+[f'{summary[c,ds,"uml","ipset"]:,.2f}' for c in CORES])
        for m, title in [('fib','Direct FIB'),('jit_fib','BPF helper'),('jit_fib64','BPF helper ×64')]:
            matrix.append([label if m=='fib' else '',title]+[f'{timings[ds,m,k]:.2f}' for k in CODES])
    check(table(main,'Input | Core')==native,'native table in README')
    check(table(main,'Input | Atom')==ipset,'UML table in README')
    check(table(comp,'Input | Timer')==matrix,'guest table in README')
    labels = dict(atom='Atom',pcore='P-core',ecore='E-core')
    factors = [[labels[r['core']]+', '+r['dependency']] + [f'{float(r[k]):.2f}×' for k in
        ('fib_over_vpp','trie_over_vpp','fib_over_dpdk','trie_over_dpdk')]
        for r in records(DATA/'ratios.csv') if r['dataset']=='scatter100k']
    reference=ROOT.parent/'routing-2026-12-18'/'VPP_REVIEW.md'
    ratio_table=table(main,'Scattered 100k comparison')
    check(ratio_table[1:]==factors,'ratios in README')
    check(ratio_table[0][1:]==table(reference,'Measurement')[0][1:],'published ratio row')
    for chart in DATA.glob('*.svg'):
        root = ElementTree.parse(chart).getroot()
        check(root.tag.endswith('svg') and root.attrib['role']=='img','invalid chart')


def listings():
    rows=records(STUDY/'symbols.csv')
    check(len(rows)==76,'symbol count')
    widths={'R_X86_64_64':8,'R_X86_64_PC32':4,'R_X86_64_PLT32':4,'R_X86_64_GOTPCREL':4,
        'R_X86_64_32':4,'R_X86_64_32S':4,'R_X86_64_GOTPCRELX':4,'R_X86_64_REX_GOTPCRELX':4}
    sources={}
    for r in rows:
        target,code=r['target'],r['config']
        path=STUDY/'asm'/target/(code+'.asm')
        if path not in sources:
            sources[path]={chunk.splitlines()[0].split()[1]:chunk.splitlines()[1:]
                           for chunk in path.read_text().strip().split('\n\n')}
        body=bytearray()
        rels=[]
        lines=sources[path][r['elf_symbol']]
        for line in lines:
            item=re.match(r'  \+0x([a-f0-9]+)  ((?:[0-9a-f]{2} )*[0-9a-f]{2})  ',line)
            check(item and int(item[1],16)==len(body),f'bad offset in {path}: {line}')
            body.extend(bytes.fromhex(item[2]))
            for off,kind,name,addition in re.findall(
                    r'\[\+0x([0-9a-f]+) (R_X86_64_\w+) (\S+?)([+-]\d+)\]',line):
                rels.append((int(off,16),kind,name,int(addition),widths[kind]))
        check(len(body)==int(r['bytes']) and sha(body)==r['text_sha256'], f'text hash {path}')
        check(len(lines)==int(r['instructions']) and len(rels)==int(r['relocations']), f'count {path}')
        check(sha(json.dumps(rels,separators=(',',':')).encode())==r['reloc_sha256'],f'relocations {path}')
    for target,size in [('atom',1528),('guest',1350)]:
        cells=[r for r in rows if r['target']==target and r['symbol']=='fib_table_lookup']
        check([r['config'] for r in cells]==CODES and all(int(r['bytes'])==size for r in cells),
              'trie size')
        check(len({(r['text_sha256'],r['reloc_sha256']) for r in cells})==1,'trie differs')
    for name,count in [('linked',8),('linked_apps',16)]:
        tests=records(STUDY/(name+'.csv'))
        check(len(tests)==count and all(int(r['mismatch_bytes'])==0 and
              int(r['compared_bytes'])+int(r['relocated_bytes'])==int(r['body_bytes'])
              for r in tests),'unmatched linked code')
    config=sha((FIB/'bench/atom.config').read_bytes())
    check('CONFIG_SHA256,'+config in (DATA/'raw/atom-system.log').read_text(),'Atom config hash')
    # Kbuild writes ARCH into one comment. Keep the captured file byte-exact.
    rebuilt=sha((FIB/'bench/atom.config').read_bytes().replace(
        b'# Linux/x86 7.3.4 Kernel Configuration',b'# Linux/x86_64 7.3.4 Kernel Configuration',1))
    objs=records(STUDY/'objects.csv')
    check(any(r['target']=='atom' and r['config']=='11' and r['file']=='.config'
              and r['sha256']==rebuilt for r in objs),'baseline config')
    for r in objs:
        if r['file']=='bzImage':
            check(f"{r['sha256']}  kernel-{r['config']}" in (STUDY/'guest.sha256').read_text(),'boot image')
    for label,filename in [('portable','native'),('uml','uml')]:
        for r in objs:
            if r['target']==label and r['file'] in ('matched','order','branches','uml/linux'):
                check(f"{r['sha256']}  {Path(r['file']).name}" in (DATA/(filename+'.sha256')).read_text(),
                      'binary manifest')


def commands():
    for case, opts, m, count in [
        ('vpp-100k-atom',[],'vpp',1), ('compare-100k-all',['--chain'],'jit_lpm_chain',12),
        ('ipset-full-all',[],'ipset',3), ('ipset-kvm-100-both',[],'ipset',2),
        ('all-full-atom',[],'jit_fib',7), ('suite-all',[],'jit_hash',174),
        ('lpm-trie-1000-both',[],'jit_lpm',2)]:
        data=json.loads(subprocess.check_output([ROOT/'run_test.sh',case,'--saved','--json',*opts]))
        check(len(data)==count and any(r['method']==m for r in data),f'case {case}')
    for case,chain in [('unknown-100-atom',False),('ipset-kvm-full-atom',False),
                       ('hash-100k-pcore',True),('compare-full-all',True),('vpp-55-all',False)]:
        try:
            plan(case,chain)
        except ValueError:
            continue
        raise ValueError(f'invalid case accepted {case}')
    base=(DATA/'raw/atom-p100.log').read_text()
    with tempfile.TemporaryDirectory() as d:
        path=Path(d)/'damaged.log'
        row=next(l for l in base.splitlines() if l.startswith('ROW,'))
        for version in [base.replace('PASS','FAIL:'),base.replace('ISOLATION,new_netns_lo_sit0_down',
                        'ISOLATION,no_fib'),base.replace(row,''),base+row+'\n']:
            path.write_text(version)
            try:
                read_log(path,'atom',3,'p100')
            except ValueError:
                continue
            raise ValueError('invalid trial accepted')


def hashes():
    for entry in (ROOT/'SHA256SUMS').read_text().splitlines():
        digest, name = entry.split('  ',1)
        file=ROOT/name
        check(file.resolve().is_relative_to(ROOT) and sha(file.read_bytes())==digest,name)


if __name__=='__main__':
    displayed()
    listings()
    commands()
    hashes()
    print('Verified published tables, 76 disassemblies, 24 linked-code checks, named cases and SHA-256 hashes.')
