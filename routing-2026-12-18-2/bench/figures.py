#!/usr/bin/env python3
"""Two static, accessible SVG figures drawn only from the recorded measurements."""
import argparse
import csv
from html import escape
from readings import DATA, check

INK, MUTED, GRID, TEAL, BLUE, ORANGE = '#142d46','#486078','#dce5ee','#007c73','#335fb0','#bf5529'
FONT='DejaVu Sans, Arial, sans-serif'


class Plot:
    def __init__(self,h,title,desc):
        self.p=[f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 {h}" width="1080" height="{h}" role="img" aria-labelledby="title desc">',
                f'<title id="title">{escape(title)}</title>',f'<desc id="desc">{escape(desc)}</desc>',
                f'<rect width="1080" height="{h}" fill="#fff"/>']
        self.txt(32,42,title,26,INK,700)

    def txt(self,x,y,s,size=17,color=INK,w=400,anchor='start'):
        self.p.append(f'<text x="{x:g}" y="{y:g}" fill="{color}" font-family="{FONT}" font-size="{size}" font-weight="{w}" text-anchor="{anchor}">{escape(str(s))}</text>')

    def bar(self,x,y,width,h,color):
        self.p.append(f'<rect x="{x:g}" y="{y:g}" width="{width:.3f}" height="{h}" rx="{min(3,h/2):g}" fill="{color}"/>')

    def dot(self,x,y,color):
        self.p.append(f'<circle cx="{x:.3f}" cy="{y}" r="6.5" fill="{color}" stroke="white" stroke-width="1.5"/>')

    def render(self):
        return '\n'.join(self.p+['</svg>',''])


def data(name,*keys):
    with (DATA/(name+'.csv')).open(newline='') as f:
        return {tuple(r[k] for k in keys):r for r in csv.DictReader(f)}


def placement():
    s=data('summary','core','mode','dataset','method')
    p=data('pmu','core','dataset','method')
    fig=Plot(442,'IPv4 lookup time at 100,000 prefixes',
        'VPP takes less time on each core when the same prefix lengths use networks sampled from a BGP view. Each panel has a separate scale.')
    fig.txt(32,72,'Mean ns per lookup   ·   64 independent keys per call   ·   Uniform IPv4 queries',17,MUTED)
    for x,title,col in [(40,'Scattered prefixes',BLUE),(283,'BGP sample',TEAL)]:
        fig.bar(x,97,21,13,col)
        fig.txt(x+30,110,title,16)
    fig.txt(1042,110,'Separate scale for each core',16,MUTED,400,'end')
    for i,(core,title,limit) in enumerate([('atom','Atom Z3740',120),('pcore','i9 P-core',10),('ecore','i9 E-core',24)]):
        left=34+352*i
        x=left+62
        w=197
        fig.txt(left,154,title,20,INK,700)
        for j in range(3):
            pos=x+w*j/2
            fig.bar(pos,175,1,164,GRID)
            fig.txt(pos,360,f'{limit*j/2:g}',14,MUTED,400,'middle')
        for k,method in enumerate(('vpp','dpdk')):
            y=182+88*k
            fig.txt(left,y+31,method.upper(),15,INK,700)
            for dy,ds,col in [(0,'scatter100k',BLUE),(32,'real100k',TEAL)]:
                v=float(s[core,'native',ds,method]['mean_ns'])
                bar=w*v/limit
                fig.bar(x,y+dy,bar,23,col)
                fig.txt(x+bar+7,y+dy+17,f'{v:.2f}',15,col,700)
    a,b=[float(p['atom',ds,'vpp']['vpp_child_pct']) for ds in ('scatter100k','real100k')]
    fig.bar(32,386,1016,1,GRID)
    fig.txt(32,419,f'VPP second-table reads per 100 queries     {a:.2f} scattered     /     {b:.2f} BGP sample',17,INK,600)
    return fig.render()


def branch():
    rows=data('order_summary','core','dataset','method','schedule')
    fig=Plot(394,'Atom Z3740  /  Same keys, different order',
        'The VPP child-table test becomes more predictable after grouping. Both VPP lookup time and branch misses fall. DPDK has a smaller timing change.')
    fig.txt(32,72,'The same 64 addresses stay in each batch. Grouping and answer verification are outside the timer.',17,MUTED)
    for x,t,c in [(39,'Original order',BLUE),(255,'Grouped by VPP first-level outcome',ORANGE)]:
        fig.dot(x,103,c)
        fig.txt(x+15,109,t,16)
    fig.txt(32,152,'Table and method',17,INK,700)
    for x,t in [(308,'Branch misses / 1,000'), (706,'Mean ns / lookup')]:
        fig.txt(x,152,t,17,INK,700)
    cases=[('scatter100k','vpp','Scattered · VPP'),('real100k','vpp','BGP sample · VPP'),
           ('scatter100k','dpdk','Scattered · DPDK'),('real100k','dpdk','BGP sample · DPDK')]
    for i,(ds,m,t) in enumerate(cases):
        y=187+i*47
        fig.txt(32,y+6,t,17)
        for x,field,limit in [(308,'misses_per_1000',360),(706,'mean_ns',125)]:
            a,b=[float(rows['atom',ds,m,q][field]) for q in ('original','grouped')]
            u,v=x+183*a/limit,x+183*b/limit
            fig.bar(x,y-1,183,2,GRID)
            fig.bar(min(u,v),y-2,abs(v-u),4,MUTED)
            fig.dot(u,y,BLUE)
            fig.dot(v,y,ORANGE)
            fig.txt(x+258,y+6,f'{a:.2f}',16,BLUE,700,'end')
            fig.txt(x+271,y+6,'→',16,MUTED,400,'middle')
            fig.txt(x+285,y+6,f'{b:.2f}',16,ORANGE,700)
    fig.bar(32,355,1016,1,GRID)
    fig.txt(32,381,'Timing and counter sweeps are separate. Reordering also changes memory access order.',16,MUTED)
    return fig.render()


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check',action='store_true')
    args=parser.parse_args()
    for name,svg in [('placement',placement()),('branch-order',branch())]:
        path=DATA/(name+'.svg')
        if args.check:
            check(path.read_text()==svg,f'changed figure {name}')
        else:
            path.write_text(svg)
    print('Checked placement and query-order figures.' if args.check else 'Wrote two figures.')
