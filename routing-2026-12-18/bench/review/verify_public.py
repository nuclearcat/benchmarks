#!/usr/bin/env python3
"""Recalculate all public means and PMU rates from the raw per-round totals."""
import csv
from collections import defaultdict
from itertools import product
from math import isclose
from pathlib import Path


folder = Path(__file__).resolve().parents[2] / 'results/review'
datasets = {'example4', 'p100', 'p1000', 'scatter100k', 'real100k', 'full', 'sweep'}
seeds = ['2026121822', '2026121823', '2026121824']
rounds = set(product(seeds, ['1', '2', '3']))


def read(name):
    with (folder / name).open() as stream:
        for x in csv.DictReader(stream):
            if x['dataset'] in datasets:
                yield x


def identity(x):
    return x.get('mode', '64'), x['core'], x['dataset'], x['profile'], x['method']


def trace_id(x):
    return tuple(x[k] for k in ['dataset', 'profile', 'seed', 'round'])


def equal(value, expected):
    assert isclose(float(value), expected, abs_tol=1e-6), (value, expected)


def verify(suffix, traces):
    by_method = defaultdict(dict)
    for r in read('rounds' + suffix + '.csv'):
        key = identity(r)
        block = by_method[key]
        query_id = r['seed'], r['round']
        assert query_id not in block
        assert int(r['queries']) == 1_000_000 and int(r['elapsed_ns']) > 0
        assert int(r['hits']) == traces[trace_id(r)]
        if suffix:
            assert 64 * int(r['batches']) == 1_000_000
        block[query_id] = r
    count = len(by_method)
    for x in read('summary' + suffix + '.csv'):
        block = by_method.pop(identity(x))
        assert set(block) == rounds and int(x['rounds']) == len(rounds)
        assert int(x['queries']) == 9_000_000
        assert int(x['hits']) == sum(int(r['hits']) for r in block.values())
        times = [sum(int(r['elapsed_ns']) for (seed, _), r in block.items() if seed == s)
                 for s in seeds]
        equal(x['mean_ns'], sum(times) / 9e6)
        equal(x['min_seed_ns'], min(times) / 3e6)
        equal(x['max_seed_ns'], max(times) / 3e6)
        for i, ns in enumerate(times, 1):
            equal(x[f'seed_{i}_ns'], ns / 3e6)
        if x.get('mode') in {'pmu', 'thp'}:
            for field in ('cache_refs', 'cache_misses', 'cycles'):
                total = sum(int(r[field]) * int(r['enabled_ns']) / int(r['running_ns'])
                            for r in block.values())
                equal(x[field + '_per_query'], total / 9e6)
    assert not by_method
    return count



def verify_linux():
    """Check the paired P/E means against both Linux guest builds."""
    blocks = defaultdict(dict)
    expected = set(product(range(2026121802, 2026121805), range(1, 11)))
    for experiment, subdir in [('kvm', ''), ('nftables', 'nft/')]:
        for core, prefix in [('p', ''), ('e', 'e-core/')]:
            for r in read('../' + prefix + subdir + 'rounds.csv'):
                key = experiment, r['dataset'], r['method'], r['profile'], core
                block = blocks[key]
                trial = int(r['boot']), int(r['round'])
                assert trial not in block
                assert int(r['queries']) == int(r['batches']) * 4096 == 262144
                elapsed, steal = int(r['elapsed_ns']), int(r['steal_ns'])
                assert 0 <= steal < elapsed and 0 <= int(r['hits']) <= 262144
                block[trial] = (int(r['hits']), elapsed, elapsed - steal)
    count = len(blocks)
    for row in read('../cores.csv'):
        if row['experiment'] not in ('kvm', 'nftables'):
            continue
        key = row['experiment'], row['dataset'], row['method'], row['profile']
        n = int(row['lookups_per_core'])
        assert n == len(expected) * 262144
        means = {}
        for core in 'pe':
            block = blocks.pop((*key, core))
            assert set(block) == expected
            hits, elapsed, active = zip(*(block[t] for t in sorted(expected)))
            assert sum(hits) == int(row['hits_per_core'])
            if core == 'p':
                p_hits = hits
            else:
                assert hits == p_hits
            means[core] = sum(active) / n
            equal(row[core + '_core_ns'], means[core])
            equal(row[core + '_elapsed_ns'], sum(elapsed) / n)
        assert float(row['e_div_p']) == round(means['e'] / means['p'], 5)
    assert not blocks and count == 570
    print(f'PASS. Verified {count} Linux and nftables active means and their elapsed means.')


def verify_ratios():
    means={(x.get('mode','64'),x['core'],x['dataset'],x['profile'],x['method']):x
           for suffix in ['', '64'] for x in read('summary'+suffix+'.csv')}
    seen=set()
    for row in read('ratios.csv'):
        experiment=row['mode']
        assert experiment in ('native','guest','dependent')
        mode='vm' if experiment=='guest' else '64'
        pair=row['core'],row['dataset'],row['profile']
        assert (experiment,pair) not in seen
        seen.add((experiment,pair))
        values={}
        for key in ('vpp','dpdk','jit_fib','jit_lpm'):
            method=key
            if mode=='vm' and key in ('vpp','dpdk'):
                method+='_batch'
            if experiment=='dependent':
                method+='_chain'
            item=means[(mode,*pair,method)]
            assert (item['queries'],item['hits'])==(row['queries'],row['hits'])
            values[key]=float(item['mean_ns'])
            equal(row[key+'_ns'],values[key])
        for target in ('vpp','dpdk'):
            for label,key in [('fib','jit_fib'),('trie','jit_lpm')]:
                equal(row[label+'_over_'+target],values[key]/values[target])
    assert len(seen)==132
    print(f'PASS. Verified all {len(seen)*4} public speed ratios.')

if __name__ == '__main__':
    if not __debug__:
        raise SystemExit('Run without -O to enable verification.')
    traces = {trace_id(r): int(r['hits']) for r in read('traces.csv')}
    assert len(traces) == 414
    verify_ratios()
    verify_linux()
    counts = verify('', traces), verify('64', traces)
    assert counts == (2368, 612)
    print(f'PASS. Verified {sum(counts):,} public means on {len(traces)} trace blocks.')
