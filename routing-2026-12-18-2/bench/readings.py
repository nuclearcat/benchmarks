"""Read the portable 64-key tests and the isolated ipset measurements."""
from collections import defaultdict
import csv
from decimal import Decimal
import io
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / 'results'
CORES = {'atom': 3, 'pcore': 8, 'ecore': 20}
TABLES = {'100': 'p100', '1000': 'p1000', '100k': 'scatter100k',
          'real100k': 'real100k', 'full': 'full'}
# Prefix and address counts come from the sibling study's tables.json.
GEOMETRY = {'p100': (100, 25600, 402), 'p1000': (1000, 256000, 4000),
            'scatter100k': (100000, 343168512, 4096),
            'real100k': (100000, 344502528, 4096),
            'full': (1109764, 3128284672, 4096)}
METHODS = {'vpp': 'vpp', 'dpdk': 'dpdk', 'fib': 'jit_fib', 'lpm': 'jit_lpm',
           'hash': 'jit_hash', 'sparse': 'jit_dir16', 'dir24': 'jit_dir24'}
FOUR = list(METHODS.values())[:4]
CHAIN = [m + '_chain' for m in FOUR]
NATIVE = list(METHODS.values()) + ['memcpy', 'jit_empty']
JOBS = [*TABLES.values(), 'fullfib', 'uml', 'guest']
SEED = 2026121822
N = 65536
ROUNDS = (1, 2, 3)


def check(ok, message):
    if not ok:
        raise ValueError(message)


def expected(job):
    if job in ('guest', 'uml'):
        return ['ipset']
    if job == 'fullfib':
        return ['jit_fib']
    if job == 'full':
        return [m for m in NATIVE if m != 'jit_fib']
    return NATIVE + (CHAIN if job.endswith('100k') else [])


def read_log(path, core, cpu, job, methods=None):
    """Fail closed on incomplete, duplicate, unmatched or failed trials."""
    lines = path.read_text().splitlines()
    groups = defaultdict(list)
    for line in lines:
        kind, *rest = line.split(',')
        groups[kind].append(rest)

    def require(ok, msg):
        check(ok, f'{path.name}: {msg}')

    def one(kind):
        require(len(groups[kind]) == 1, f'expected one {kind}')
        return groups[kind][0]

    methods = methods or expected(job)
    guest = job in ('guest', 'uml')
    batch = 4096 if guest else 64
    tables = list(GEOMETRY) if guest else ['full' if job == 'fullfib' else job]
    require(groups['PASS'] == [[]] and not any(
        any(tag in l for tag in ('FAIL:', 'ERROR', 'Kernel panic', 'Oops:', 'BUG:')) for l in lines),
        'missing PASS or diagnostic')
    job_id, cpu_id, limit, *ran = one('JOB')
    require((job_id, int(cpu_id)) == (job, cpu), 'unexpected job or CPU')
    require(sorted(ran) == sorted(methods), 'unexpected method selection')
    require(list(map(int, one('PARAMS'))) == [3, N, SEED, 0 if guest else cpu, batch],
            'wrong rounds, count, seed, affinity or batch size')
    kernel, model, governor = one('SYSTEM')
    if guest:
        model_id, clock = ('host', 'kvm-clock') if job == 'guest' else ('um', 'timer')
        require(one('GUEST') == ['7.3.4', '512', '1', model_id] and
                '7.3.4' in lines and clock in lines and 'Guest_exit=0' in lines, 'guest status')
        require(len(groups['SET']) == len(tables), 'incomplete ipset setup')
        for name, buckets, size, init in groups['SET']:
            params = (1024, 65536) if name in ('p100', 'p1000') else (
                (1 << 21, 1 << 21) if name == 'full' else (262144, 262144))
            require((int(buckets), int(size)) == params and int(init) == 0x45123456,
                    'wrong ipset layout')
    else:
        isolation, = one('ISOLATION')
        accepted = {'new_netns_lo_only', 'new_netns_lo_sit0_down'} if any(
            m.startswith('jit_fib') for m in methods) else {'no_fib'}
        require(isolation in accepted, 'invalid isolation marker')
        jit = {(ds, m) for ds in tables for m in methods if m.startswith('jit_')}
        require(len(groups['JIT']) == len(jit) and
                {(ds, m) for ds, m, size in groups['JIT'] if int(size) > 0} == jit, 'JIT program missing')
        require(all(not m.startswith('jit_') for m in methods) or one('JIT_ENABLED') == ['1'],
                'JIT disabled')
        require([s[:2] for s in groups['SAMPLE']] == [[tables[0], str(i)] for i in range(4)],
                'missing CPU sample')
    require(groups['DATA'] == [[ds, str(GEOMETRY[ds][0]), str(GEOMETRY[ds][1])] for ds in tables],
            'incorrect prefix or coverage count')
    require(groups['CHECK'] == [[ds, str(GEOMETRY[ds][2]), str(len(methods))] for ds in tables],
            'boundary check incomplete')
    require(groups['ROUND'] == [[ds, str(i)] for ds in tables for i in range(4)], 'missing round')
    before, free = one('BEFORE')
    after, remaining = one('AFTER')
    duration = Decimal(after) - Decimal(before)
    require(0 <= duration <= int(limit) + 1, 'invalid job duration')
    status = dict(core=core, cpu=cpu, job=job, host_kernel=kernel, governor=governor,
                  model=' '.join(model.split()), seconds=str(duration), limit_s=limit,
                  available_before_kib=free, available_after_kib=remaining)
    traces, records = {}, {}
    for ds, profile, number, count, hits, fingerprint in groups['TRACE']:
        key = ds, int(number)
        require(ds in tables and key not in traces and int(number) in ROUNDS, 'bad trace')
        require(int(count) == N and 0 <= int(hits) <= N and 0 < int(fingerprint) < 2**64, 'bad trace counts')
        require(profile == ('uniform32' if ds.endswith('100k') else 'mixed'), 'unexpected profile')
        require(profile != 'mixed' or 2 * int(hits) == N, 'invalid mixed profile')
        traces[key] = (profile, int(count), int(hits), int(fingerprint))
    require(len(traces) == 3 * len(tables), 'missing trace')
    for row in groups['ROW']:
        ds, profile, method, number, count, hits, elapsed, batches, worst, *extras = row
        trial = ds, int(number)
        key = ds, method, int(number)
        require(trial in traces and key not in records and method in methods, 'unknown or duplicate measurement')
        require(traces[trial][:3] == (profile, int(count), int(hits)), 'workload mismatch')
        require(len(extras) == (2 if guest else 0), 'wrong timing fields')
        steal, interrupted = map(int, extras or ['0', '0'])
        if job == 'uml':
            require(steal == interrupted == 0, 'UML lacks a steal clock')
        ns = int(elapsed) - steal
        require(0 <= steal < int(elapsed) and 0 < int(worst) <= ns and int(batches)*batch == N and
                0 <= interrupted <= int(batches), 'invalid batch totals')
        records[key] = dict(core=core, mode=job if guest else 'native', dataset=ds, profile=profile,
                            method=method, round=int(number), queries=N, hits=int(hits),
                            elapsed_ns=int(elapsed), steal_ns=steal, measured_ns=ns,
                            batches=int(batches), worst_batch_ns=int(worst), interrupted=interrupted if guest else '')
    require(len(records) == 3 * len(tables) * len(methods), 'missing measurements')
    return status, traces, list(records.values())


def summarize(rows):
    blocks = defaultdict(list)
    for r in rows:
        blocks[(r['core'], r['mode'], r['dataset'], r['profile'], r['method'])].append(r)
    summary = []
    for (core, mode, ds, profile, method), block in sorted(blocks.items()):
        block.sort(key=lambda r: r['round'])
        check([r['round'] for r in block] == list(ROUNDS), 'expected three distinct rounds')
        count = sum(r['queries'] for r in block)
        hits = sum(r['hits'] for r in block)
        elapsed = sum(r['elapsed_ns'] for r in block)
        steal = sum(r['steal_ns'] for r in block)
        times = [r['measured_ns']/r['queries'] for r in block]
        summary.append(dict(core=core, mode=mode, dataset=ds, profile=profile, method=method,
                            queries=count, hits=hits, elapsed_ns=elapsed, steal_ns=steal,
                            mean_ns=(elapsed-steal)/count, wall_ns=elapsed/count,
                            round1_ns=times[0], round2_ns=times[1], round3_ns=times[2]))
    return summary


def csv_text(rows):
    buf = io.StringIO()
    w = csv.DictWriter(buf, fieldnames=rows[0].keys(), lineterminator='\n')
    w.writeheader()
    for r in rows:
        w.writerow({k: f'{v:.9f}' if isinstance(v, float) else v for k, v in r.items()})
    return buf.getvalue()


def ratios(means):
    v = {r['method']: r['mean_ns'] for r in means}
    return {l + '_over_' + d: v[k]/v[d] for d in ['vpp', 'dpdk']
            for l, k in [('fib', 'jit_fib'), ('trie', 'jit_lpm')]}


def load_all(raw=DATA / 'raw', jobs=JOBS):
    rows, meta, fingerprints = [], [], {}
    for core, cpu in CORES.items():
        for job in jobs:
            # The KVM guest on the Atom stopped before the workload began.
            if core == 'atom' and job == 'guest':
                continue
            path = raw / f'{core}-{job}.log'
            status, traces, readings = read_log(path, core, cpu, job)
            check(('Z3740' if core == 'atom' else 'i9-12900T') in status['model'], f'wrong model in {path}')
            for k, t in traces.items():
                check(t == fingerprints.setdefault(k, t), f'unmatched address/label fingerprint {path} {k}')
            rows.extend(readings)
            meta.append(status)
    traces = [dict(dataset=k[0], round=k[1], profile=v[0], queries=v[1], hits=v[2], fingerprint=v[3])
              for k, v in sorted(fingerprints.items())]
    return rows, meta, traces
