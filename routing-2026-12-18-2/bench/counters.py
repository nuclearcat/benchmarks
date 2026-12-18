"""Validate the two independent user-mode counter diagnostics."""
from collections import defaultdict
import csv
from decimal import Decimal
from readings import DATA, CORES, N, ROUNDS, check

DEVICES = {'atom': ('cpu', 'silvermont', 4),
           'pcore': ('cpu_core', 'alderlake_hybrid', 4),
           'ecore': ('cpu_atom', 'alderlake_hybrid', 10)}
DATASETS = ('scatter100k', 'real100k')


def transcript(core, mode, raw):
    name = raw / f'{core}-{mode}.log'
    with name.open(newline='') as f:
        lines = list(csv.reader(f))
    check(len(lines) == (29 if mode == 'pmu' else 53), f'incomplete {name}')
    dev, arch, num = DEVICES[core]
    check(lines[0] == ['PMU_DEVICE', dev, arch], 'PMU type')
    check(lines[1][0] == 'BEFORE' and lines[-1][0] == 'AFTER' and lines[-2] == ['PASS'], str(name))
    check(0 < Decimal(lines[-1][1])-Decimal(lines[1][1]) <= 9, 'PMU timeout')
    events = ['0xc4', '0xc5'] + (['0x3c', '0xc0'] if mode == 'pmu' else [])
    check(lines[2] == ['COUNTERS', str(CORES[core]), str(num)] + events, 'counter selection')
    return lines[3:-2]


def process(traces, raw=DATA/'raw'):
    keys = {(r['dataset'], r['round']): (r['hits'], r['fingerprint']) for r in traces}
    samples, order, pmu, grouped, intervals = [], [], [], [], []
    second, permutations = {}, {}
    for core in CORES:
        seen = set()
        for row in transcript(core, 'pmu', raw):
            type_, ds, method, *data = row
            i, n, fp, child, b, miss, cyc, inst, br_e, br_r, ci_e, ci_r = map(int, data)
            trial = ds, method, i
            check(type_ == 'PMU' and trial not in seen and i in ROUNDS and n == N, 'bad PMU trial')
            seen.add(trial)
            check(ds in DATASETS and method in ['vpp', 'vpp_chain', 'dpdk', 'dpdk_chain'], 'PMU method')
            check(fp == keys[ds, i][1] and 0 < child < N and
                  child == second.setdefault((ds, i), child), 'PMU workload')
            check(br_e == br_r > 0 and ci_e == ci_r > 0 and 0 <= miss <= b and
                  min(b, inst, cyc) > 0, 'PMU duty cycle or count')
            samples.append(dict(core=core, dataset=ds, method=method, round=i,
                queries=n, fingerprint=fp, vpp_child_reads=child, branches=b, branch_misses=miss,
                cycles=cyc, instructions=inst, branch_running_ns=br_r, ipc_running_ns=ci_r))
        check(len(seen) == 24, 'missing PMU trial')
        seen.clear()
        schedules = defaultdict(list)
        for row in transcript(core, 'order', raw):
            type_, ds, method, i, step, kind, *data = row
            i, step = int(i), int(step)
            n, hits, fp, fp2, child, elapsed, b, miss, enabled, running = map(int, data)
            trial = ds, method, i, step
            check(type_ == 'ORDER' and trial not in seen and i in ROUNDS and n == N, 'bad order trial')
            seen.add(trial)
            check(ds in DATASETS and method in ['vpp', 'dpdk'] and kind in ['original', 'grouped'],
                  'order method')
            check(keys[ds, i] == (hits, fp) and second[ds, i] == child and
                  (fp2 == fp) == (kind == 'original') and
                  fp2 == permutations.setdefault((ds, i, kind), fp2), 'order fingerprint')
            check(enabled == running > 0 and 0 <= miss <= b and elapsed > 0 and b > 0, 'order timer')
            plan = schedules[ds, method, i]
            check(step == len(plan), 'order sequence')
            plan.append(kind)
            order.append(dict(core=core, dataset=ds, method=method, round=i, step=step,
                schedule=kind, queries=n, hits=hits, original_fingerprint=fp, fingerprint=fp2,
                vpp_child_reads=child, elapsed_ns=elapsed, mean_ns=elapsed/n,
                branches=b, branch_misses=miss, branch_running_ns=running))
        check(len(seen) == 48 and len(schedules) == 12 and all(
            a == d and b == c and a != b for a,b,c,d in schedules.values()), 'order balance')
    for src, dest, fields in [(samples, pmu, ('core', 'dataset', 'method')),
                               (order, grouped, ('core', 'dataset', 'method', 'schedule'))]:
        groups = defaultdict(list)
        for r in src:
            groups[tuple(r[k] for k in fields)].append(r)
        for k, rows in sorted(groups.items()):
            def total(field):
                return sum(r[field] for r in rows)
            n, b, miss = total('queries'), total('branches'), total('branch_misses')
            entry = dict(zip(fields, k))
            entry.update(queries=n, vpp_child_pct=100*total('vpp_child_reads')/n,
                branches_per_lookup=b/n, misses_per_1000=1000*miss/n, mispredicted_pct=100*miss/b)
            if src is samples:
                entry.update(cycles_per_lookup=total('cycles')/n, instructions_per_lookup=total('instructions')/n)
            else:
                times = [x['mean_ns'] for x in rows]
                entry.update(mean_ns=total('elapsed_ns')/n, minimum_ns=min(times), maximum_ns=max(times))
            dest.append(entry)
    for core in CORES:
        for ds in DATASETS:
            for method in ('vpp', 'dpdk'):
                cases = [r for r in order if (r['core'], r['dataset'], r['method']) == (core, ds, method)]
                for i in ROUNDS:
                    a, b = [[r for r in cases if r['round']==i and r['schedule']==kind]
                            for kind in ('original', 'grouped')]
                    old, new = [sum(x['elapsed_ns'] for x in z)/(2*N) for z in [a, b]]
                    intervals.append(dict(core=core, dataset=ds, method=method, round=i,
                        original_ns=old, grouped_ns=new, change_pct=100*(new/old-1)))
    return dict(pmu_rounds=samples, pmu=pmu, order_rounds=order, order_summary=grouped,
                order_paired=intervals)
