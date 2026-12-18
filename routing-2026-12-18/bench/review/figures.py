#!/usr/bin/env python3
"""Static figures for the Markdown review, derived solely from the reduced CSV."""
import csv
from pathlib import Path
import os
import sys
import json

base=Path(__file__).resolve().parents[2]
folder=Path(sys.argv[1]) if len(sys.argv)>1 else base/'results/review'
os.environ.setdefault('MPLCONFIGDIR',str(base/'build'/'.mpl'))
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
from matplotlib.ticker import FuncFormatter

ink='#122B37'
muted='#415867'
grid='#DEE6EA'
teal='#00796F'
purple='#5744AC'
plt.rcParams.update({'font.family':['Lato','DejaVu Sans'],'text.color':ink,'axes.labelcolor':ink,
                     'xtick.color':muted,'ytick.color':muted,'axes.titleweight':'bold','font.size':12,
                     'axes.spines.top':False,'axes.spines.right':False,'axes.spines.left':False,
                     'axes.spines.bottom':False,'axes.axisbelow':True,'ytick.major.size':0,'xtick.major.size':0})
with (folder/'summary.csv').open() as f:
    data={(r['mode'],r['core'],r['dataset'],r['method'],r['profile']):r for r in csv.DictReader(f)}
table=json.loads((folder/'tables.json').read_text())
n=int(next(iter(data.values()))['queries'])//1000000
with (folder/'profiles.csv').open() as f:
    info={(r['dataset'],r['profile']):r for r in csv.DictReader(f)}


def title(fig,heading,label):
    fig.text(.065,.941,heading,fontsize=22,fontweight='bold',va='top')
    fig.text(.065,.876,label,fontsize=12.7,color=muted,va='top')


def finish(fig,name):
    fig.savefig(folder/f'{name}.png',dpi=160,facecolor='white',metadata={'Software':'route lookup lab'})
    plt.close(fig)


def cache():
    fig,axes=plt.subplots(3,1,figsize=(11.4,9.4),sharex=True)
    fig.subplots_adjust(left=.099,right=.923,bottom=.17,top=.762,hspace=.52)
    title(fig,'Random DPDK lookups slow down as the address range grows',
          'Intel Core i9-12900T   /   DPDK 23.11   /   Four fixed prefixes   /   All misses   /   Ordinary pages')
    xs=sorted(int(p[3:]) for ds,p in info if ds=='sweep')
    series=[('P',teal,'o','-'),('E',purple,'s','--')]
    keys=[('dpdk','mean_ns','Independent queries    ·    ns per lookup'),
          ('dpdk_chain','mean_ns','Each query depends on the previous result    ·    ns per lookup'),
          ('dpdk','cache_misses_per_query','Independent queries    ·    L3 miss events per lookup')]
    for idx,(ax,(method,field,name)) in enumerate(zip(axes,keys,strict=True)):
        ax.set_xscale('log',base=2)
        ax.set_xlim(3.6,68000)
        ax.grid(axis='y',color=grid)
        ax.set_title(name,loc='left',fontsize=13.5,pad=8)
        ax.axvspan(1280,2048,color='#ECF0F2',zorder=-1)
        ax.axvline(30720,color='#6B818F',linestyle=(0,(3,3)),lw=1.1,zorder=0)
        for core,color,marker,ls in series:
            rows=[data['pmu',core,'sweep',method,'kib'+str(x)] for x in xs]
            vals=[float(r[field]) for r in rows]
            if field=='mean_ns':
                ax.fill_between(xs,[float(r['min_seed_ns']) for r in rows],
                                [float(r['max_seed_ns']) for r in rows],color=color,alpha=.14,linewidth=0)
            ax.plot(xs,vals,color=color,marker=marker,lw=2.2,ms=4.8,linestyle=ls)
            dy=0 if idx!=1 else (5 if core=='E' else -5)
            ax.annotate(f'{vals[-1]:.2f}' if idx==2 else f'{vals[-1]:.1f}',
                        (xs[-1],vals[-1]),xytext=(7,dy),textcoords='offset points',
                        va='center',color=color,fontweight='bold',fontsize=11)
        ax.set_ylim(0,ax.get_ylim()[1]*1.12)
        ax.yaxis.set_major_locator(matplotlib.ticker.MaxNLocator(nbins=4))
        ax.tick_params(axis='both',pad=7,labelsize=11)
    axes[0].text(1215,.92,'L2 sizes',transform=axes[0].get_xaxis_transform(),ha='right',va='top',fontsize=10.3,color=muted)
    axes[0].text(29300,.92,'30 MiB L3',transform=axes[0].get_xaxis_transform(),ha='right',va='top',fontsize=10.3,color=muted)
    ticks=[4,16,64,256,1024,4096,16384,65536]
    axes[-1].set_xticks(ticks)
    axes[-1].xaxis.set_major_formatter(FuncFormatter(lambda x,_: f'{x:g} KiB' if x<1024 else f'{x/1024:g} MiB'))
    axes[-1].set_xlabel('Address window in the first-level DPDK table',labelpad=10)
    handles=[Line2D([],[],color=c,lw=2.3,marker=m,linestyle=ls,label=f'{k}-core') for k,c,m,ls in series]
    fig.legend(handles=handles,ncol=2,frameon=False,loc='upper left',bbox_to_anchor=(.054,.842))
    fig.text(.065,.065,f'{n} million queries per point. Bands span the seed means. Gray shading marks the 1.25 and 2 MiB L2 sizes.',
             fontsize=11,color=muted)
    fig.text(.065,.036,'The largest window excludes 10/8. Miss events include prefetches and other requests from the measured loop.',
             fontsize=11,color=muted)
    finish(fig,'cache')


def placement():
    fig,axes=plt.subplots(1,2,figsize=(11.4,7.35),sharey=True)
    fig.subplots_adjust(left=.257,right=.963,bottom=.196,top=.72,wspace=.17)
    title(fig,'Route placement changes the cost of a VPP lookup',
          'Uniform IPv4 probes   /   Intel Core i9-12900T   /   Independent scalar lookups   /   Ordinary pages')
    labels=[('scatter100k','100k scattered'),('real100k','100k sampled'),('full','1.11M full view')]
    series=[('vpp',teal,'VPP 25.10'),('dpdk',purple,'DPDK 23.11')]
    for ax,core in zip(axes,['P','E'],strict=True):
        ax.set_title(core+'-core',loc='left',fontsize=15,pad=11)
        ax.grid(axis='x',color=grid)
        ax.set_yticks([])
        ax.set_ylim(-.57,2.62)
        ax.set_xlabel('Mean ns per lookup',labelpad=11)
        maximum=max(float(data['pmu',core,d,m,'uniform32']['max_seed_ns'])
                    for d,_ in labels for m,_,_ in series for core in ['P','E'])
        ax.set_xlim(0,maximum*1.245)
        ax.xaxis.set_major_locator(matplotlib.ticker.MaxNLocator(nbins=5))
        for i,(ds,title_) in enumerate(labels):
            y=2-i
            if core=='P':
                t=table[ds]
                mib=(t['vpp_root_B']+t['vpp_children_B'])/1048576
                second=float(info[ds,'uniform32']['vpp_second_pct'])
                for dy,line,weight,size,color in [(.16,title_,'bold',13,ink),(-.05,f'{mib:.1f} MiB VPP table','normal',11,muted),
                                (-.235,f'{second:.1f}% use a child','normal',11,muted)]:
                    ax.text(-.052,y+dy,line,ha='right',va='center',fontsize=size,color=color,
                            fontweight=weight,transform=ax.get_yaxis_transform())
            for j,(method,color,_) in enumerate(series):
                z=y+(.157 if j==0 else -.157)
                row=data['pmu',core,ds,method,'uniform32']
                x,low,high=[float(row[k]) for k in ['mean_ns','min_seed_ns','max_seed_ns']]
                ax.barh(z,x,height=.232,color=color)
                ax.plot([low,high],[z,z],lw=1.4,color=ink,marker='|',markersize=6)
                ax.annotate(f'{x:.2f}',(high,z),xytext=(6,0),textcoords='offset points',
                            fontsize=11.2,color=ink,va='center',fontweight='bold')
    handles=[Line2D([],[],color=color,lw=7,label=label) for _,color,label in series]
    fig.legend(handles=handles,frameon=False,ncol=2,loc='upper left',bbox_to_anchor=(.054,.833))
    fig.text(.065,.074,'The 100k sets have identical prefix-length counts, including 63,979 /24s. The sample retains the real BGP addresses.',
            fontsize=11,color=muted)
    fig.text(.065,.038,f'{n} million queries per bar. Whiskers span the seed means. The DPDK root is 64 MiB in every case.',
            fontsize=11,color=muted)
    finish(fig,'placement')


if __name__=='__main__':
    cache()
    placement()
