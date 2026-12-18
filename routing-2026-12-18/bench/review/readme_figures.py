#!/usr/bin/env python3
"""Build portable README illustrations from the four-route input and saved means."""
import argparse
import csv
from bisect import bisect_right
from decimal import Decimal
from ipaddress import IPv4Address, IPv4Network
from pathlib import Path
import re
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parents[2]
REVIEW = ROOT / 'results/review'
INK, SUB, LINE, PAPER = '#122B37', '#415867', '#D7E2E6', '#FFFFFF'
TEAL, VIOLET = '#00796F', '#5744AC'
SEA, LILAC, PALE = '#E2F5F1', '#EFEDFB', '#F3F7F9'
SANS = 'Lato, Arial, Liberation Sans, sans-serif'
MONO = 'Liberation Mono, Consolas, monospace'


class Figure:
    """Plain SVG with a fixed viewBox, no scripts or external resources."""
    def __init__(self, height, title, description):
        self.svg = [
            f'<svg xmlns="http://www.w3.org/2000/svg" width="900" height="{height}" '
            f'viewBox="0 0 900 {height}" role="img" aria-labelledby="title desc">',
            f'<title id="title">{escape(title)}</title>',
            f'<desc id="desc">{escape(description)}</desc>',
            f'<rect width="900" height="{height}" fill="{PAPER}"/>',
        ]
        self.text(28, 41, title, 27, bold=True)

    def text(self, x, y, s, size=17, color=INK, *, bold=False, anchor='start', mono=False):
        family = MONO if mono else SANS
        self.svg.append(f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-family="{family}" '
                        f'font-size="{size}" font-weight="{700 if bold else 400}" '
                        f'fill="{color}">{escape(str(s))}</text>')

    def rect(self, x, y, w, h, color, radius=0):
        self.svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{radius}" fill="{color}"/>')

    def path(self, d, color=LINE, width=1.4):
        self.svg.append(f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}" '
                        'stroke-linejoin="round" stroke-linecap="round"/>')

    def arrow(self, x, y, end, color=SUB):
        self.path(f'M{x} {y} H{end} m-7 -5 l7 5 -7 5', color, 2)

    def label(self, x, y, value, color=INK):
        self.svg.append(f'<circle cx="{x}" cy="{y}" r="15" fill="{color}"/>')
        self.text(x, y+6, value, 18, PAPER, bold=True, anchor='middle')

    def render(self):
        return '\n'.join(self.svg + ['</svg>', ''])


def examples():
    # Follow the input loader's insertion order, with nonzero IDs starting at 1.
    source = (ROOT / 'bench/review/inputs.h').read_text()
    nets = [IPv4Network(s) for s in re.findall(r'"(\d+(?:\.\d+){3}/\d+)"', source)]
    if [n.prefixlen for n in nets] != [8, 16, 24, 32] or not all(
            b.subnet_of(a) for a, b in zip(nets, nets[1:])):
        raise ValueError('Revisit the illustrations for the changed four-route example')
    routes = {net: i for i, net in enumerate(nets, 1)}
    probes = [nets[-1].network_address, nets[-1].network_address+1, IPv4Address('10.1.9.9')]
    winners = [max((n for n in nets if ip in n), key=lambda n: n.prefixlen) for ip in probes]
    return routes, [(ip, net, routes[net]) for ip, net in zip(probes, winners, strict=True)]


def lookup():
    routes, probes = examples()
    fig = Figure(354, 'Two adjacent addresses, two different matches',
                 'The four nested prefixes have labels 1 to 4. ' +
                 ' '.join(f'{ip} matches {net} and returns label {label}.'
                          for ip, net, label in probes[:2]) +
                 ' The timer covers the lookup and result store. Validation runs afterward.')
    fig.path('M308 71 V250')
    fig.text(28, 84, 'Loaded prefix', 16, SUB, bold=True)
    fig.text(260, 84, 'Label', 16, SUB, anchor='middle', bold=True)
    for i, (net, label) in enumerate(routes.items()):
        y = 113 + i*40
        x = 30 + i*17
        if i:
            fig.path(f'M{x-11} {y-24} V{y} h6', '#93AAB4', 1.8)
        fig.text(x+3, y+6, net, 18, mono=True)
        fig.label(260, y, label, TEAL if i >= 2 else SUB)

    for x, title in [(355, 'Destination'), (555, 'Longest match'), (815, 'Result')]:
        fig.text(x, 84, title, 16, SUB, bold=True, anchor='middle' if x == 815 else 'start')
    for i, (ip, net, label) in enumerate(probes[:2]):
        y = 133 + i*80
        fig.rect(331, y-28, 541, 56, SEA if i == 0 else PALE, 8)
        fig.text(354, y+7, ip, 21, mono=True, bold=True)
        fig.arrow(481, y, 523, SUB)
        fig.text(553, y+7, net, 20, mono=True, bold=True)
        fig.arrow(719, y, 765, SUB)
        fig.label(815, y, label, TEAL)
    fig.path('M28 270 H872')
    fig.text(116, 318, 'Prepare inputs', 18, SUB, anchor='middle')
    fig.arrow(225, 312, 265)
    fig.rect(286, 287, 327, 49, TEAL, 8)
    # Stopwatch with a single hand marks the exact timing boundary.
    fig.path('M315 301 a11 11 0 1 0 0.01 0 M312 297 h6 M315 298 v3 M315 306 v6 l5 3', PAPER, 2)
    fig.text(464, 318, 'Time lookup and store', 18, PAPER, bold=True, anchor='middle')
    fig.arrow(634, 312, 674)
    fig.text(699, 318, 'Verify every label', 18, SUB)
    return fig.render()


def dependency():
    _, probes = examples()
    fig = Figure(322, 'Independent and dependent lookups',
                 'Three of the 64 positions in a group are illustrated. Independent addresses are all ready. '
                 'In a dependent chain each returned label decodes the next address. '
                 'The two methods see the same decoded addresses and return the same labels.')
    fig.text(872, 39, '3 of 64 keys shown', 17, SUB, anchor='end')
    fig.path('M28 180 H872')
    for i, (title, color, tint, note) in enumerate([
            ('Independent', TEAL, SEA, 'All keys are ready'),
            ('Dependent', VIOLET, LILAC, 'Only key 1 is ready')]):
        y = 111 + i*133
        fig.text(28, y-1, title, 22, color, bold=True)
        fig.text(28, y+25, note, 16, SUB)
        for j, (ip, _, value) in enumerate(probes):
            x = 229 + j*235
            if not i:
                fig.text(x+85, y-34, 'Ready', 16, color, bold=True, anchor='middle')
            elif j:
                fig.arrow(x-57, y, x-8, color)
                fig.text(x+86, y-34, f'Decoded with {probes[j-1][2]}', 16, color,
                         bold=True, anchor='middle')
            else:
                fig.text(x+85, y-34, 'Ready', 16, color, bold=True, anchor='middle')
            fig.rect(x, y-23, 172, 46, tint, 7)
            fig.text(x+10, y+6, ip, 17, mono=True, bold=True)
            fig.arrow(x+101, y, x+123, color)
            fig.label(x+148, y, value, color)
        label = 'Lookups can overlap' if i == 0 else 'Each result is needed before the next lookup can start'
        fig.text(229, y+50, label, 17, SUB)
    return fig.render()


def native():
    """Use only the native comparison on the identical 100k scatter trace."""
    series = [('vpp', 'VPP 25.10'), ('dpdk', 'DPDK 23.11'),
              ('jit_fib', 'FIB via BPF'), ('jit_lpm', 'BPF LPM trie')]
    with (REVIEW / 'summary64.csv').open() as f:
        rows = [r for r in csv.DictReader(f)
                if r['dataset'] == 'scatter100k' and r['profile'] == 'uniform32']
    data = {(r['core'], r['method']): Decimal(r['mean_ns']) for r in rows}
    counts = {(int(r['queries']), int(r['hits'])) for r in rows}
    if len(data) != len(rows) or len(counts) != 1:
        raise ValueError('Ambiguous methods or mismatched native workloads')
    (count, hits), = counts
    desc = 'Independent then dependent mean nanoseconds per lookup, P-core then E-core. '
    for key, label in series:
        values = (data[core, key+suffix] for core in 'PE' for suffix in ('', '_chain'))
        desc += label + ' ' + ', '.join(f'{v:.2f}' for v in values) + '. '
    fig = Figure(434, '100,000 scattered prefixes', desc)
    for x, color, name in [(552, TEAL, 'Independent'), (729, VIOLET, 'Dependent')]:
        fig.rect(x, 27, 23, 13, color, 2)
        fig.text(x+32, 40, name, 17, bold=True)
    fig.text(28, 70, f'Mean ns per lookup   ·   Native, 64 keys   ·   Uniform IPv4   ·   '
             f'{hits/count:.2%} hits   ·   {count:,} queries per mean', 17, SUB)
    for i, (_, label) in enumerate(series):
        fig.text(28, 164+i*69, label, 18, bold=True)
    for core, left in [('P', 170), ('E', 539)]:
        fig.text(left, 112, core+'-core', 20, bold=True)
        for tick in range(0, 201, 50):
            x = left + tick*1.3
            fig.path(f'M{x} 126 V397', LINE if tick else '#9CB1BA')
            fig.text(x, 419, tick, 15, SUB, anchor='middle')
        for i, (key, _) in enumerate(series):
            for suffix, dy, color in [('', -12, TEAL), ('_chain', 12, VIOLET)]:
                y = 158 + i*69 + dy
                value = data[core, key+suffix]
                if not 0 < value <= 210:
                    raise ValueError('Adjust the common axis for new native timings')
                extent = round(float(value)*1.3, 3)
                fig.rect(left, y-8, extent, 16, color)
                # Leave the numeric label legible where an axis line passes behind it.
                end = round(left+extent, 3)
                fig.rect(end+4, y-10, 60, 20, PAPER)
                fig.text(round(end+8, 3), y+6, f'{value:.2f}', 17, bold=True)
    return fig.render()


def linux(tables, description):
    methods = [('ipset', 'ipset hash:net'), ('jit_hash', 'BPF hash'), ('jit_lpm', 'BPF LPM trie'),
               ('jit_fib', 'FIB via BPF'), ('fib', 'FIB direct'),
               ('jit_dir16_u16', 'Sparse (16-bit)'), ('jit_dir24_u16', 'DIR-24 (16-bit)')]
    selected = {key for key, _ in tables}
    if len(selected) != len(tables) or len(tables) not in (3, 4):
        raise ValueError('Expected three or four distinct prefix sets')
    with (ROOT / 'results/cores.csv').open() as f:
        rows = [r for r in csv.DictReader(f) if r['experiment'] == 'kvm'
                and r['profile'] == 'mixed' and r['dataset'] in selected]
    data = {(r['dataset'], r['method']): r for r in rows}
    counts = {(int(r['hits_per_core']), int(r['lookups_per_core'])) for r in rows}
    if len(rows) != len(data) or len(counts) != 1:
        raise ValueError('Ambiguous methods or inconsistent Linux workloads')
    (hits, count), = counts
    if 2*hits != count:
        raise ValueError('The mixed experiment must have equal hits and misses')
    fig = Figure(473, 'Linux lookup time by prefix set',
                 'Mean active nanoseconds per lookup in the Linux guest. Each pair shows P-core '
                 f'then E-core. {description} Darker cells indicate more time per lookup.')
    fig.text(28, 70, f'Active ns per lookup   ·   Linux 7.1.10 KVM   ·   {hits/count:.0%} hits   ·   '
             f'{count:,} queries per mean', 17, SUB)
    colors = ['#EAF4F5', '#C5E5E4', '#83CAC5', '#187A77', '#154256']
    limits = [20, 50, 100, 250]
    for i, (_, method) in enumerate(methods):
        fig.text(28, 169+i*38, method, 17, bold=True)
    stride = 174 if len(tables) == 4 else 232
    width = (stride - 12) // 2
    for j, (ds, name) in enumerate(tables):
        x = 191 + j*stride
        fig.text(x+width-1, 107, name, 18, bold=True, anchor='middle')
        for k, core in enumerate('pe'):
            left = x + k*width
            fig.text(left+(width-3)//2, 133, core.upper()+'-core', 15, SUB, anchor='middle')
            for i, (method, _) in enumerate(methods):
                value = Decimal(data[ds, method][core+'_core_ns']).quantize(Decimal('0.1'))
                level = bisect_right(limits, value)
                fig.rect(left, 146+i*38, width-3, 35, colors[level], 3)
                fig.text(left+(width-3)//2, 169+i*38, value, 18, PAPER if level >= 3 else INK,
                         bold=True, anchor='middle')
    for i, label in enumerate(['Under 20', '20–49.9', '50–99.9', '100–249.9', '250 and up']):
        x = 192+i*138
        fig.rect(x, 435, 23, 16, colors[i], 2)
        fig.text(x+30, 449, label, 16, SUB)
    fig.text(28, 449, 'ns per lookup', 16, SUB, bold=True)
    return fig.render()


def public_figures():
    tables = [('p100', '100 × /24'), ('p1000', '1,000 × /24'), ('full', 'Full · 1,109,764')]
    caption = 'The table compares two synthetic /24 sets and one full IPv4 view.'
    return {REVIEW / 'lookup.svg': lookup(),
            REVIEW / 'dependencies.svg': dependency(),
            REVIEW / 'native-100k.svg': native(),
            REVIEW / 'linux.svg': linux(tables, caption)}


def generate(figures):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true', help='fail on missing or stale illustrations')
    args = parser.parse_args()
    for path, svg in figures.items():
        if args.check:
            if not path.is_file() or path.read_bytes() != svg.encode('utf-8'):
                raise SystemExit(f'Regenerate {path.name} from the recorded data')
        else:
            path.write_bytes(svg.encode('utf-8'))
        print('Checked' if args.check else 'Wrote', path.relative_to(ROOT))


if __name__ == '__main__':
    generate(public_figures())
