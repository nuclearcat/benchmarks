#!/usr/bin/env python3
"""Expected VPP child tables for the two samplers, conditional on the same length counts."""
from collections import Counter
from functools import cache
import hashlib
import json
from math import comb, fsum, isclose, prod
from pathlib import Path
from socket import inet_aton

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'results/review'
RIB_HASH = 'd8fac51de6efde59eaf37113a390bf4a94f79039309825ed3c4ae272bdfe3048'


@cache
def avoid(total, draws, local):
    """Probability a uniformly drawn subset misses all local prefixes."""
    assert 0 <= draws <= total and 0 <= local <= total
    if draws + local > total:
        return 0.0
    # C(total-local, draws)/C(total, draws). Multiplying over local
    # avoids huge binomials. At most 256 terms per /16 and length.
    return prod(1.0 - draws / (total - i) for i in range(local))


def check():
    for n in range(1, 16):
        for k in range(n + 1):
            for m in range(n + 1):
                assert isclose(avoid(n, k, m), comb(n-m, k)/comb(n, k), abs_tol=1e-15)


def main():
    check()
    tables = json.loads((OUT / 'tables.json').read_text())
    full = tables['full']
    sample = tables['real100k']
    scatter = tables['scatter100k']
    assert sample['lengths'] == scatter['lengths']
    assert all(x['parents24'] == 0 for x in [full, sample, scatter])
    draws = {int(k): v for k, v in sample['lengths'].items() if int(k) > 16}
    totals = Counter()
    local = {l: Counter() for l in range(17, 25)}
    source = ROOT / 'data/full.txt'
    with source.open('rb') as raw:
        assert hashlib.file_digest(raw, 'sha256').hexdigest() == RIB_HASH
    with source.open() as f:
        for row in f:
            ip, length = row.strip().split('/')
            l = int(length)
            totals[l] += 1
            if l > 16:
                parent = int.from_bytes(inet_aton(ip)[:2], 'big')
                local[l][parent] += 1
    assert totals == Counter({int(k): v for k, v in full['lengths'].items()})
    assert len(set().union(*local.values())) == full['vpp_parents16']
    # Conditional on the length counts, sampling without replacement is
    # independent across lengths. Split if any longer prefix is drawn.
    real = fsum(1.0 - prod(avoid(totals[l], k, local[l][parent]) for l, k in draws.items())
                for parent in range(65536))
    random = 65536 * (1.0 - prod(avoid(2**l, k, 2**(l-16)) for l, k in draws.items()))
    out = {'condition': 'Fixed per-length counts from the 100k pair, sampled without replacement',
           'rib_sha256': RIB_HASH, 'routes_over_16': sum(draws.values())}
    for label, expected, table in [('scatter100k', random, scatter), ('real100k', real, sample)]:
        actual = table['vpp_parents16']
        out[label] = dict(expected_split16=round(expected, 6), observed_split16=actual,
                          expected_second_read_pct=round(expected/65536*100, 6),
                          relative_difference_pct=round((actual/expected-1)*100, 6))
    text = json.dumps(out, indent=2) + '\n'
    (OUT / 'placement.json').write_text(text)
    print(text, end='')


if __name__ == '__main__':
    main()
