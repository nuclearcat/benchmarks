#!/usr/bin/env python3
"""Convert the raw routing jobs and perf groups to independently checkable CSVs."""
import argparse
from collections import defaultdict
from readings import CORES, CHAIN, DATA, FOUR, GEOMETRY, csv_text, check, load_all, ratios, summarize
from counters import process


def calculated():
    rows, jobs, traces = load_all()
    summary = summarize(rows)
    check(len(rows) == 552 and len(summary) == 184 and len(traces) == 15, 'study size')
    factors, scales, overlap = [], [], []
    blocks = defaultdict(dict)
    for r in summary:
        blocks[r['mode'],r['dataset'],r['method']][r['core']] = r['mean_ns']
    for (mode, ds, method), vals in sorted(blocks.items()):
        if mode == 'guest':
            continue
        check(set(vals)==set(CORES), 'incomplete cross-core comparison')
        scales.append(dict(mode=mode, dataset=ds, method=method,
            atom_ns=vals['atom'], pcore_ns=vals['pcore'], ecore_ns=vals['ecore'],
            atom_over_pcore=vals['atom']/vals['pcore'], atom_over_ecore=vals['atom']/vals['ecore']))
    for core in CORES:
        for ds in GEOMETRY:
            for chained in (False,True):
                if chained and not ds.endswith('100k'):
                    continue
                selected = [s for s in summary if s['core']==core and s['dataset']==ds and
                            s['method'] in (CHAIN if chained else FOUR)]
                check(len(selected)==4, 'incomplete ratios')
                bare = [dict(r, method=r['method'].removesuffix('_chain')) for r in selected]
                factors.append(dict(core=core, dataset=ds,
                    dependency='chained' if chained else 'independent', **ratios(bare)))
                if chained:
                    for m in FOUR:
                        a = blocks['native',ds,m][core]
                        b = blocks['native',ds,m+'_chain'][core]
                        overlap.append(dict(core=core, dataset=ds, method=m, independent_ns=a,
                                            chained_ns=b, chained_over_independent=b/a))
    return dict(rounds=rows, jobs=jobs, traces=traces, summary=summary, ratios=factors,
                core_comparison=scales, dependency=overlap, **process(traces))


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--check', action='store_true')
    opts = p.parse_args()
    for name, values in calculated().items():
        f = DATA / (name+'.csv')
        data = csv_text(values)
        if opts.check:
            check(f.read_text()==data, f'stale table {f}')
        else:
            f.write_text(data)
    print('Verified 552 timing rounds, 184 means, 15 trace fingerprints and 216 PMU samples.')


if __name__ == '__main__':
    main()
