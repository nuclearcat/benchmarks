#!/usr/bin/env python3
"""Rebuild the paired, four-build IPv4 comparisons from the guest transcripts."""
from collections import defaultdict
import argparse
import csv
from decimal import Decimal
from pathlib import Path
from statistics import mean, median
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT.parent / 'bench'))
from readings import GEOMETRY, N, SEED, ROUNDS, check, csv_text
OUT = ROOT / 'results'
ORDER = [['11'], ['00', '01', '11', '10'], ['01', '10', '00', '11'],
         ['10', '11', '01', '00'], ['11', '00', '10', '01']]
BATCH = {'fib': 4096, 'jit_fib': 4096, 'jit_fib64': 64}
CONTRASTS = {'netfilter_v6_off': ('00', '01'), 'netfilter_v6_on': ('10', '11'),
             'ipv6_nf_off': ('00', '10'), 'ipv6_nf_on': ('01', '11'),
             'both': ('00', '11')}


def parse(path, series, traces, host):
    lines = iter(path.read_text().splitlines())
    check(next(lines).split(',') == host, 'host settings differ across series')
    readings, boots = [], []
    for block, codes in enumerate(ORDER):
        for position, code in enumerate(codes, 1):
            tag, b, conf, start = next(lines).split(',')
            check((tag, b, conf) == ('BOOT', str(block), code), 'unexpected boot order')
            log = defaultdict(list)
            for line in lines:
                what, *r = line.split(',')
                if what == 'END':
                    break
                check(not any(s in line for s in ['FAIL', 'BUG:', 'ERROR', 'panic', 'Oops:']), line)
                log[what].append(r)
            check(what == 'END' and r[:2] == [b, code], 'incomplete boot')
            seconds = Decimal(r[2]) - Decimal(start)
            check(0 < seconds <= 19, 'timeout')
            for marker in ('7.3.4', 'kvm-clock', 'PASS', 'Guest_exit=0'):
                check(log[marker] == [[]], f'expected {marker}')
            check(log['PARAMS'] == [[str(x) for x in (3, N, SEED, 0, 4096, 64)]], 'parameters')
            check(log['DATA'] == [[d, str(v[0]), str(v[1])] for d, v in GEOMETRY.items()], 'routes')
            check(log['CHECK'] == [[d, str(v[2]), '3'] for d, v in GEOMETRY.items()], 'boundaries')
            check(log['ROUND'] == [[d, str(i)] for d in GEOMETRY for i in range(4)], 'warm-up')
            check(len(log['JIT']) == 10 and {(d, m) for d, m, size in log['JIT'] if int(size) > 0}
                  == {(d, m) for d in GEOMETRY for m in ('jit_fib', 'jit_fib64')}, 'missing JIT')
            check(len(log['TRACE']) == 15, 'missing trace')
            check({(d, int(i)): (p, int(n), int(h), int(f)) for d, p, i, n, h, f in log['TRACE']}
                  == traces, 'trace differs from native run')
            prefix = dict(series=series, block=block, position=position, config=code,
                          ipv6=int(code[0]), netfilter=int(code[1]))
            boots.append(dict(**prefix, warmup=int(not block), seconds=str(seconds)))
            seen = set()
            for row in log['ROW']:
                d, p, m, i, n, h, elapsed, batches, worst, steal, interrupted = row
                trial = d, m, int(i)
                check(trial not in seen and m in BATCH, 'duplicate or unknown method')
                seen.add(trial)
                check((p, int(n), int(h)) == traces[d, int(i)][:3], 'wrong workload')
                active = int(elapsed) - int(steal)
                check(0 <= int(steal) < int(elapsed) and 0 < int(worst) <= active, 'timer')
                check(int(batches)*BATCH[m] == N and 0 <= int(interrupted) <= int(batches), 'batch')
                if m == 'jit_fib64':
                    check(int(steal) == int(interrupted) == 0, '64-key runner reports kernel duration only')
                if block:
                    readings.append(dict(**prefix, dataset=d, method=m, round=int(i), queries=N,
                        hits=int(h), elapsed_ns=int(elapsed), steal_ns=int(steal), measured_ns=active,
                        mean_ns=active/N, batches=int(batches), interrupted=int(interrupted),
                        worst_batch_ns=int(worst)))
            check(len(seen) == 45, 'incomplete boot')
    check(list(lines) == ['COMPLETE'], 'extra or incomplete boot sequence')
    return readings, boots


def stats(values):
    return dict(mean=mean(values), median=median(values), minimum=min(values), maximum=max(values))


def tables(raw):
    trace_file = ROOT.parent/'results'/'raw'/'atom-'
    traces = {}
    for ds in GEOMETRY:
        with open(str(trace_file)+ds+'.log') as f:
            for row in csv.reader(f):
                if row[0] == 'TRACE':
                    _, name, p, i, n, h, fp = row
                    traces[name, int(i)] = p, int(n), int(h), int(fp)
    check(len(traces) == 15, 'need native reference fingerprints')
    with (raw/'fib-matrix.log').open() as first:
        host = first.readline().rstrip().split(',')
    check(len(host) == 4 and host[0]=='MATRIX' and host[1].isdigit(), 'bad run header')
    if raw.resolve()==OUT.resolve():
        check(host==['MATRIX', '8', '7.3.7', 'powersave'], 'reference host')
    boots, rows = [], []
    for series, suffix in enumerate(['', '-2', '-3'], 1):
        trial, metadata = parse(raw/f'fib-matrix{suffix}.log', series, traces, host)
        boots.extend(metadata)
        rows.extend(trial)
    check(len(rows) == 2160 and len(boots) == 51, 'matrix size')
    vector = defaultdict(list)
    wall = defaultdict(list)
    for r in rows:
        k = r['dataset'], r['method'], r['config'], r['series'], r['block']
        vector[k].append(r['mean_ns'])
        wall[k].append(r['elapsed_ns']/N)
    check(len(vector) == 720 and all(len(v) == 3 for v in vector.values()), 'boot means')
    means, deltas, pairings, per_boot = [], [], [], []
    for ds in GEOMETRY:
        for method in BATCH:
            root = dict(dataset=ds, method=method)
            agg = defaultdict(list)
            for series in (1, 2, 3):
                for block in range(1, 5):
                    cell = {}
                    for code in ('00', '01', '10', '11'):
                        key = ds, method, code, series, block
                        value = mean(vector[key])
                        cell[code] = value
                        per_boot.append(dict(**root, series=series, block=block, config=code,
                           ipv6=int(code[0]), netfilter=int(code[1]), mean_ns=value,
                           elapsed_per_lookup_ns=mean(wall[key])))
                        agg[code].append(value)
                    for effect, (off, on) in CONTRASTS.items():
                        diff = 100*(cell[on]/cell[off]-1)
                        pairings.append(dict(**root, series=series, block=block, contrast=effect,
                            config_a=off, config_b=on, ns_a=cell[off], ns_b=cell[on],
                            delta_ns=cell[on]-cell[off], change_pct=diff))
                        agg[effect].append(diff)
            for code in ('00', '01', '10', '11'):
                means.append(dict(**root, config=code, ipv6=int(code[0]), netfilter=int(code[1]),
                    boots=12, queries=12*3*N, **{k+'_ns': v for k, v in stats(agg[code]).items()}))
            for effect, (off, on) in CONTRASTS.items():
                deltas.append(dict(**root, contrast=effect, config_a=off, config_b=on, pairs=12,
                    **{k+'_pct': v for k, v in stats(agg[effect]).items()},
                    increases=sum(x > 0 for x in agg[effect])))
    return dict(boots=boots, rounds=rows, by_boot=per_boot, means=means, paired=pairings, changes=deltas)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--directory', type=Path, default=OUT,
                        help='directory of three transcripts, also receives the CSV tables')
    args = parser.parse_args()
    for name, data in tables(args.directory).items():
        path = args.directory/(name+'.csv')
        content = csv_text(data)
        if args.check:
            check(path.read_text() == content, f'stale output {path}')
        else:
            path.write_text(content)
    print('Verified 3 warm-up boots, 48 measured boots, 2,160 rounds and 900 paired differences.')


if __name__ == '__main__':
    main()
