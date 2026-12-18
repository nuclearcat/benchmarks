#!/usr/bin/env python3
"""Compare Linux ET_REL bodies and in-function relocations, with linked-image verification."""
import argparse
import csv
import hashlib
import io
import itertools
import json
import subprocess
import tempfile
from pathlib import Path
from capstone import Cs, CS_ARCH_X86, CS_MODE_64, CS_GRP_CALL, CS_GRP_JUMP
from capstone.x86 import X86_OP_IMM
from elftools.elf.elffile import ELFFile
from elftools.elf.descriptions import describe_reloc_type

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'results'
BUILD = ROOT / 'build'
HOST_ID = '465c22903074b383154ad4b7a9718bd0a49240dc'
FILES = {
    'fib_trie.o': ['fib_table_lookup','fib_lookup_good_nhc'],
    'fib_frontend.o': ['fib_get_table'],
    'fib_semantics.o': ['fib_select_multipath'],
    'filter.o': ['bpf_skb_fib_lookup', 'bpf_ipv4_fib_lookup','bpf_ipv6_fib_lookup','bpf_xdp_fib_lookup'],
}
IPSET = {'routebench.o': ['run_ipset'], 'ip_set_core.o': ['ip_set_test'],
         'ip_set_hash_net.o': ['hash_net4_kadt','hash_net4_test']}
USER = {'vpp.o':['vpp_scalar','vpp_chain'], 'dpdk.o':['dpdk_scalar','dpdk_chain']}
# Number of bytes the linker writes at each relocation site in these x86-64 objects.
WIDTH = {1:8, 2:4, 4:4, 9:4, 10:4, 11:4, 41:4, 42:4}
md = Cs(CS_ARCH_X86,CS_MODE_64)
md.detail = True


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def save(file, rows):
    buf=io.StringIO()
    w=csv.DictWriter(buf,fieldnames=rows[0],lineterminator='\n')
    w.writeheader()
    w.writerows(rows)
    file.parent.mkdir(parents=True,exist_ok=True)
    file.write_text(buf.getvalue())


class Object:
    def __init__(self,path):
        self.name=path.name
        self.data=path.read_bytes()
        elf=ELFFile(io.BytesIO(self.data))
        if elf['e_type']!='ET_REL' or elf['e_machine']!='EM_X86_64':
            raise ValueError(path)
        self.text=elf.get_section_by_name('.text').data()
        idx=elf.get_section_index('.text')
        table=elf.get_section_by_name('.symtab')
        self.symbols={s.name:s for s in table.iter_symbols()
                      if s['st_shndx']==idx and s['st_info']['type']=='STT_FUNC'}
        self.labels={s['st_value']:s.name for s in self.symbols.values()}
        rs=elf.get_section_by_name('.rela.text')
        self.relocations=[]
        if rs:
            for r in rs.iter_relocations():
                s=table.get_symbol(r['r_info_sym'])
                sym=s.name or elf.get_section(s['st_shndx']).name
                tid=r['r_info_type']
                self.relocations.append((r['r_offset'],describe_reloc_type(tid,elf),sym,r['r_addend'],WIDTH.get(tid)))
        self.relocations.sort()

    def function(self,name):
        matches=[n for n in self.symbols if name==n or n.startswith(name+'.constprop.')]
        if len(matches)!=1:
            raise ValueError(f'{self.name} {name} expected one, found {matches}')
        s=self.symbols[matches[0]]
        start=s['st_value']
        stop=start+s['st_size']
        body=self.text[start:stop]
        rels=[(off-start,*r) for off,*r in self.relocations if start<=off<stop]
        if any(r[-1] is None for r in rels):
            raise ValueError(f'unhandled relocation {rels}')
        lines=[f'{self.name} {matches[0]} ({len(body)} bytes, .text+0x{start:x})']
        jumps=0
        insns=list(md.disasm(body,start))
        if sum(i.size for i in insns)!=len(body):
            raise ValueError(f'partial decode {name}')
        for ins in insns:
            addr=ins.address-start
            op=ins.op_str
            call=ins.group(CS_GRP_CALL)
            jump=ins.group(CS_GRP_JUMP)
            if jump and ins.mnemonic!='jmp':
                jumps+=1
            rset=[r for r in rels if addr<=r[0]<addr+ins.size]
            if (call or jump) and ins.operands[0].type==X86_OP_IMM:
                dest=ins.operands[0].imm
                if rset:
                    op='<relocation>'
                elif start<=dest<stop:
                    op=f'+0x{dest-start:04x}'
                elif dest in self.labels:
                    op=f'<{self.labels[dest]}>'
            anno=' '.join(f' [+0x{off:x} {kind} {sym}{add:+d}]' for off,kind,sym,add,_ in rset)
            lines.append(f'  +0x{addr:04x}  {ins.bytes.hex(" "):<32}  {ins.mnemonic:<9} {op}{anno}'.rstrip())
        rbytes=json.dumps(rels,separators=(',',':')).encode()
        row=dict(object=self.name,symbol=name,elf_symbol=s.name,bytes=len(body),instructions=len(insns),
                 conditional_jumps=jumps,relocations=len(rels),text_sha256=digest(body),
                 reloc_sha256=digest(rbytes))
        return row,body,rels,'\n'.join(lines)+'\n'


def load_image(file):
    with open(file,'rb') as f:
        elf=ELFFile(f)
        ids=[n['n_desc'] for n in elf.get_section_by_name('.notes').iter_notes()
             if n['n_type']=='NT_GNU_BUILD_ID']
        if ids!=[HOST_ID]:
            raise ValueError('unexpected Atom kernel build ID')
        return elf.get_section_by_name('.text').data()


def compare_linked(text,body,rels):
    mask=bytearray([1]*len(body))
    for off,_,_,_,width in rels:
        mask[off:off+width]=bytes(width)
    # Locate one unambiguous position by its longest contiguous unrelocated span.
    runs=[]
    for val,indices in itertools.groupby(range(len(mask)),key=lambda n:mask[n]):
        indices=list(indices)
        if val:
            runs.append((len(indices),indices[0]))
    n,start=max(runs)
    needle=body[start:start+n]
    found=text.find(needle)
    if found<start or text.find(needle,found+1)>=0:
        raise ValueError('missing or non-unique linked code anchor')
    pos=found-start
    dest=text[pos:pos+len(body)]
    mismatch=[i for i,(x,y,keep) in enumerate(zip(body,dest,mask,strict=True)) if keep and x!=y]
    return dict(body_bytes=len(body),compared_bytes=sum(mask),relocated_bytes=len(mask)-sum(mask),
                anchor_bytes=n,mismatch_bytes=len(mismatch),linked_sha256=digest(dest))


def offsets(base,code):
    with (base/'rb_offsets.o').open('rb') as f:
        tab=ELFFile(f).get_section_by_name('.symtab')
        return [dict(config=code,field=s.name,decimal=s['st_size']-s.name.startswith('off_'),
                     hex=hex(s['st_size']-s.name.startswith('off_'))) for s in
                sorted(tab.iter_symbols(),key=lambda s:s.name) if s.name.startswith(('off_','size_'))]


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--image',type=Path,help='stripped vmlinux from the reference Atom build')
    ap.add_argument('--objtool',type=Path,help='matching Linux tools/objtool/objtool')
    ap.add_argument('--out',type=Path,default=OUT)
    options=ap.parse_args()
    out=options.out
    if bool(options.image) != bool(options.objtool):
        ap.error('pass --image and --objtool together')
    image=load_image(options.image) if options.image else None
    symbols,objects,linked,layout=[],[],[],[]
    linked_apps=[]
    apps=ROOT.parent/'build'
    binaries={}
    for binary in ('matched','branches','order','uml/linux'):
        data=(apps/binary).read_bytes()
        elf=ELFFile(io.BytesIO(data))
        binaries[binary]=elf.get_section_by_name('.text').data()
        objects.append(dict(target='uml' if '/' in binary else 'portable', config='um' if '/' in binary else 'v2',
                            file=binary,bytes=len(data),sha256=digest(data)))
    for target,codes in {'atom':['00','01','10','11'],'guest':['00','01','10','11'],
                         'portable':['v2'],'uml':['um']}.items():
        for code in codes:
            if target=='atom':
                base=BUILD/code
                layout.extend(offsets(base,code))
                files=FILES
            elif target=='guest':
                base=BUILD/'guest'/code
                files=FILES|{'routebench.o':['run_fib','run_jit']}
            elif target=='uml':
                base=apps/'uml'
                files=IPSET
            else:
                base=apps/'portable'/'build'
                files=USER
            dst=out/'asm'/target
            dst.mkdir(parents=True,exist_ok=True)
            if target!='portable':
                (dst/(code+'.diff')).write_bytes((base/'diff.txt').read_bytes())
                for file in ['.config']+{'guest':['bzImage'],'atom':['rb_offsets.o'],'uml':[]}[target]:
                    data=(base/file).read_bytes()
                    objects.append(dict(target=target,config=code,file=file,bytes=len(data),sha256=digest(data)))
            lines=[]
            for file,names in files.items():
                obj=Object(base/file)
                objects.append(dict(target=target,config=code,file=file,bytes=len(obj.data),sha256=digest(obj.data)))
                for name in names:
                    if name=='bpf_ipv6_fib_lookup' and code[0]=='0':
                        continue
                    row,body,rels,asm=obj.function(name)
                    symbols.append(dict(target=target,config=code,**row))
                    lines.append(asm)
                    if target in ('portable','uml'):
                        for b in (['uml/linux'] if target=='uml' else ['matched','branches','order']):
                            info=compare_linked(binaries[b],body,rels)
                            linked_apps.append(dict(binary=b,symbol=name,**info))
                    if image and target=='atom' and code=='11':
                        fixed=body
                        if name=='fib_table_lookup':
                            # Apply the actual Linux jump-label pass to a temporary copy.
                            with tempfile.TemporaryDirectory() as work:
                                path=Path(work)/file
                                path.write_bytes(obj.data)
                                subprocess.run([options.objtool,'--hacks=jump_label',path],check=True)
                                _,fixed,newrels,after=Object(path).function(name)
                                if rels!=newrels or len(body)!=len(fixed):
                                    raise ValueError('unexpected objtool relocation change')
                                (dst/'11-fib-after-objtool.asm').write_text(after)
                        info=compare_linked(image,fixed,rels)
                        changed=sum(x!=y for x,y in zip(body,fixed,strict=True))
                        linked.append(dict(build_id=HOST_ID,symbol=name,objtool_changed_bytes=changed,**info))
            (dst/(code+'.asm')).write_text('\n'.join(lines))
    for file,rows in [('objects',objects),('symbols',symbols),('layout',layout),('linked',linked),('linked_apps',linked_apps)]:
        if rows:
            save(out/(file+'.csv'),rows)
    print(f'{len(symbols)} symbol records, {len(linked)} Atom kernel comparisons, {len(linked_apps)} app comparisons')
    if any(r['mismatch_bytes'] for r in linked + linked_apps):
        raise ValueError('linked mismatch')


if __name__=='__main__':
    main()
