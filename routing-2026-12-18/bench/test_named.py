#!/usr/bin/env python3
"""Offline checks for named jobs, saved results and transport. No SSH or BPF."""
import csv
from collections import defaultdict
from decimal import Decimal
import json
from pathlib import Path
import re
import subprocess
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch
import xml.etree.ElementTree as ET
import zipfile

import cases
import presentation
import run_test
import worker


def setup_case(case, *, mode=None, profile=None, chain=False, quick=False, saved=True):
    return cases.plan(SimpleNamespace(**locals()))


class NamedCases(unittest.TestCase):
    def test_readme_timings(self):
        """Recompute displayed nanoseconds directly from individual timed rounds."""
        results = cases.ROOT / 'results'

        def values(path, decimals):
            root = ET.parse(results / path).getroot()
            numbers = re.compile(r'\d+\.\d{' + str(decimals) + '}')
            return [t.text for t in root.findall('{*}text') if numbers.fullmatch(t.text)]

        def totals(path, profile):
            elapsed, count = defaultdict(int), defaultdict(int)
            with (results / path).open() as stream:
                for r in csv.DictReader(stream):
                    if r['profile'] != profile:
                        continue
                    key = r['dataset'], r.get('core'), r['method']
                    elapsed[key] += int(r['elapsed_ns']) - int(r.get('steal_ns', 0))
                    count[key] += int(r['queries'])
            return {key: Decimal(ns) / count[key] for key, ns in elapsed.items()}

        ns = totals('review/rounds64.csv', 'uniform32')
        native = [format(ns['scatter100k', core, method + suffix], '.2f')
                  for core in 'PE' for method in ('vpp', 'dpdk', 'jit_fib', 'jit_lpm')
                  for suffix in ('', '_chain')]
        self.assertEqual(values('review/native-100k.svg', 2), native)
        both = [totals(p, 'mixed') for p in ('rounds.csv', 'e-core/rounds.csv')]
        methods = ('ipset', 'jit_hash', 'jit_lpm', 'jit_fib', 'fib', 'jit_dir16_u16', 'jit_dir24_u16')
        tables = {'review/linux.svg': ('p100', 'p1000', 'full')}
        if cases.PRIVATE:
            tables['linux-comparison.svg'] = ('p100', 'p1000', 'bypass', 'full')
        for path, datasets in tables.items():
            linux = [format(data[ds, None, method], '.1f')
                     for ds in datasets for data in both for method in methods]
            self.assertEqual(values(path, 1), linux)

    def test_method_reference(self):
        """Keep the command-to-CSV mapping and full-suite controls documented."""
        doc = (cases.ROOT / 'METHODOLOGY.md').read_text()
        rows = [line.split('|') for line in doc.splitlines() if line.startswith('| `')]
        for mode, methods in cases.MODES.items():
            self.assertIn(f'| `{mode}` |', doc)
            for name, identifier in methods.items():
                with self.subTest(mode=mode, method=name):
                    self.assertTrue(any(row[1].strip() == f'`{name}`' and f'`{identifier}`' in row[2]
                                        for row in rows), (name, identifier))
        for alias in cases.ALIASES:
            self.assertIn(f'`{alias}`', doc)
        files = ['review/summary.csv', 'review/summary64.csv', 'cores.csv']
        for file in files:
            with (cases.ROOT / 'results' / file).open() as f:
                recorded = {r['method'].removesuffix('_chain') for r in csv.DictReader(f)}
            for name in recorded:
                self.assertIn(f'`{name}`', doc, file)

    def test_names(self):
        s = setup_case('vpp-100k-pcore')
        self.assertEqual((s['mode'], s['dataset'], s['profile'], s['methods']),
                         ('native', 'scatter100k', 'uniform32', {'vpp': 'vpp'}))
        self.assertEqual(s['queries'] * s['rounds'] * len(s['seeds']), 9_000_000)
        s = setup_case('lpm-trie-1000-both', chain=True)
        self.assertEqual(s['methods'], {'lpm': 'jit_lpm_chain'})
        self.assertEqual(s['cores'], ['pcore', 'ecore'])
        self.assertEqual((s['dataset'], s['profile']), ('p1000', 'mixed'))
        self.assertEqual(setup_case('hash-100k-real-ecore')['dataset'], 'real100k')
        self.assertEqual(setup_case('vpp4-100-pcore')['mode'], 'direct')
        self.assertEqual(setup_case('ipset-full-pcore')['mode'], 'linux')
        self.assertEqual(setup_case('nft-interval-full-both')['mode'], 'nft')
        self.assertNotIn('sparse16', setup_case('all-100k-pcore', mode='linux', saved=False)['methods'])

    def test_rejections(self):
        for name, opts in [('unknown-1000-ecore', {}), ('hash-100-other', {}),
                           ('ipset-1000-both', {'chain': True}), ('vpp4-full-pcore', {'chain': True}),
                           ('sparse16-100k-both', {'saved': False}), ('ipset-100k-both', {}),
                           ('vpp-100-cpu0', {}), ('compare-100k-pcore', {'profile': 'hot'}),
                           ('ipset-expanded-full-both', {}), ('hash-expanded-100-ecore', {})]:
            with self.subTest(name=name), self.assertRaises(ValueError):
                setup_case(name, **opts)

    def test_cpu_selection(self):
        types = {'pcore': {0, 8, 9}, 'ecore': {17, 20}}
        self.assertEqual(worker.choose('pcore', {0, 8, 20}, types), 8)
        self.assertEqual(worker.choose('ecore', {8, 17, 20}, types), 20)
        self.assertEqual(worker.choose('pcore', {9}, types), 9)
        self.assertEqual(worker.choose('cpu17', {17}, types), 17)
        with self.assertRaises(ValueError):
            worker.choose('cpu20', {0}, types)
        with self.assertRaises(ValueError):
            worker.choose('ecore', {8, 9}, types)
        with self.assertRaises(ValueError):
            worker.choose('pcore', {8}, {**types, 'ecore': {8}})

    def test_recorded_ratios(self):
        names = {ds: key for key, (ds, count) in cases.TABLES.items()}
        with (cases.ROOT / 'results/review/ratios.csv').open() as f:
            reference = list(csv.DictReader(f))
        self.assertEqual(len(reference), 22 * len(names))
        for row in reference:
            mode = 'guest' if row['mode'] == 'guest' else 'native'
            table = names[row['dataset']]
            profile = 'uniform' if row['profile'] == 'uniform32' else row['profile']
            case = f"compare-{table}-{row['core'].lower()}core"
            s = setup_case(case, mode=mode, profile=profile, chain=row['mode'] == 'dependent')
            with self.subTest(case=case, mode=row['mode'], profile=profile):
                data = json.loads(presentation.display(s, cases.saved(s), 'test', True))
                self.assertEqual(len(data['measurements']), 4)
                for r in data['measurements']:
                    column = cases.ARTICLE[r['method']] + '_ns'
                    self.assertAlmostEqual(r['ns'], float(row[column]), places=6)
                    self.assertEqual((r['hits'], r['lookups']), (int(row['hits']), int(row['queries'])))
                q = data['ratios'][0]
                self.assertEqual(len(q), 5)
                for key in q.keys() - {'core'}:
                    self.assertAlmostEqual(q[key], float(row[key]), delta=1e-6)

    def test_saved_command(self):
        cmd = [cases.ROOT / 'run_test.sh', 'compare-100k-both', '--saved', '--json']
        data = json.loads(subprocess.check_output(cmd))
        self.assertEqual([r['cpu'] for r in data['measurements']], [8] * 4 + [20] * 4)
        self.assertEqual([r['hits'] for r in data['measurements']], [718865] * 8)
        self.assertEqual([r['core'] for r in data['ratios']], ['pcore', 'ecore'])

    def test_interpretation_tables(self):
        guide = (cases.ROOT / 'INTERPRETATION.md').read_text()
        native = []
        for chain in (False, True):
            stats = cases.saved(setup_case('all-100k-pcore', chain=chain))
            native.append({r['method']: r['ns'] for r in stats})
        for key, label in [('vpp', 'VPP scalar'), ('dpdk', 'DPDK scalar'),
                           ('fib', 'Linux FIB helper via BPF'), ('lpm', 'BPF LPM trie'),
                           ('dir24', 'BPF DIR-24 array')]:
            self.assertIn(f'| {label} | {native[0][key]:.2f} | {native[1][key]:.2f} |', guide)
        for sample in native:
            self.assertIn(f"{sample['vpp'] * 64:,.0f} ns", guide)
        for profile, label in [('mixed', 'Fresh shuffled mix'), ('hot', 'Repeated 1,000-key block')]:
            s = setup_case('compare-100k-pcore', mode='guest', profile=profile)
            stats = cases.saved(s)
            ns = [r['ns'] for r in stats]
            ratios = [n / d for n in ns[2:] for d in ns[:2]]
            values = ' | '.join(f'{x:.2f}' for x in ns)
            self.assertIn(f'| {label} | {values} | {min(ratios):.1f}–{max(ratios):.1f}× |', guide)

    def test_non_comparison_modes(self):
        for mode in ('linux', 'nft', 'direct', 'thp'):
            for table in ('100', '1k', 'full', 'gateway'):
                if table not in cases.TABLES:
                    continue
                with self.subTest(mode=mode, table=table):
                    s = setup_case('all-' + table + '-both', mode=mode)
                    stats = cases.saved(s)
                    self.assertEqual(len(stats), len(s['methods']) * 2)
                    self.assertTrue(all(r['ns'] > 0 and r['hits'] * 2 == r['lookups'] for r in stats))

    def test_reject_wrong_public_view_before_build(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            (root / 'data').mkdir()
            (root / 'data/full.txt').write_text('192.0.2.0/24\n')
            with patch.object(run_test, 'ROOT', root):
                for table in ('100k', 'real100k', 'full'):
                    spec = setup_case('vpp-' + table + '-pcore', saved=False)
                    with self.assertRaisesRegex(ValueError, 'recorded BGP view'):
                        run_test.build_job(root / 'case.pyz', spec)

    def test_invalid_measurements(self):
        s = setup_case('vpp-100k-pcore', saved=False, quick=True)
        s['fingerprints'] = {'2026121822/1': '123'}
        log = """PARAMS,1,1000000,2026121822,8,64
DATA,scatter100k,100000,343168512
CHECK,scatter100k,396842,1
ROUND,scatter100k,0
TRACE,scatter100k,uniform32,1,1000000,80179,123
ROW,scatter100k,uniform32,vpp,1,1000000,80179,8000000,15625,4500
ROUND,scatter100k,1
PASS
"""
        run = dict(log=log, seed=s['seeds'][0], cpu=8, core='pcore')
        self.assertEqual(presentation.aggregate(s, [run])[0]['ns'], 8)
        row = next(l for l in log.splitlines() if l.startswith('ROW,'))
        for bad in [log.replace('PASS', ''), log + row, log.replace('123', '0'),
                    log.replace('15625', '1'), log.replace('8000000', '0'),
                    log.replace(',8,64', ',20,64'), log.replace('vpp,', 'dpdk,')]:
            with self.assertRaises(ValueError):
                presentation.aggregate(s, [{**run, 'log': bad}])
        with self.assertRaises(ValueError):
            presentation.aggregate(s, [run, run])

    def test_job_transport(self):
        # Execute only the POSIX remote shell locally with a harmless test
        # payload. Check that a corrupt transfer never starts the Python job.
        with tempfile.TemporaryDirectory() as temp:
            host = Path(temp) / 'lab.host'
            host.write_text('lab.example\n')
            path = Path(temp) / 'test.pyz'
            with zipfile.ZipFile(path, 'w') as z:
                z.writestr('__main__.py', 'import os, sys\nprint(os.getcwd(), sys.argv[1])\n')
            with patch.object(run_test, 'LAB', host):
                ssh = run_test.remote_command(path)
                host.write_text('-o bad-option')
                with self.assertRaises(ValueError):
                    run_test.remote_command(path)
            self.assertEqual((ssh[0], ssh[-2]), ('ssh', 'lab.example'))
            shell = ['sh', '-c', ssh[-1]]
            out = subprocess.check_output(shell, input=path.read_bytes()).decode()
            removed, flag = out.strip().split()
            self.assertEqual(flag, '--stream')
            self.assertFalse(Path(removed).exists())
            bad = subprocess.run(shell, input=b'broken', capture_output=True)
            self.assertNotEqual(bad.returncode, 0)
            self.assertNotIn(b'--stream', bad.stdout)


if __name__ == '__main__':
    unittest.main()
