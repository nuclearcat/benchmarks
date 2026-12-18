fib_trie.o fib_table_lookup (1528 bytes, .text+0x2bf0)
  +0x0000  f3 0f 1e fa                       endbr64
  +0x0004  41 57                             push      r15
  +0x0006  41 56                             push      r14
  +0x0008  41 55                             push      r13
  +0x000a  41 54                             push      r12
  +0x000c  49 89 fc                          mov       r12, rdi
  +0x000f  55                                push      rbp
  +0x0010  48 89 f5                          mov       rbp, rsi
  +0x0013  53                                push      rbx
  +0x0014  48 83 ec 58                       sub       rsp, 0x58
  +0x0018  4c 8b 5f 28                       mov       r11, qword ptr [rdi + 0x28]
  +0x001c  89 0c 24                          mov       dword ptr [rsp], ecx
  +0x001f  4d 8b 4b 08                       mov       r9, qword ptr [r11 + 8]
  +0x0023  4d 85 c9                          test      r9, r9
  +0x0026  0f 84 83 00 00 00                 je        +0x00af
  +0x002c  8b 5e 2c                          mov       ebx, dword ptr [rsi + 0x2c]
  +0x002f  49 89 d5                          mov       r13, rdx
  +0x0032  45 31 d2                          xor       r10d, r10d
  +0x0035  0f cb                             bswap     ebx
  +0x0037  45 8b 01                          mov       r8d, dword ptr [r9]
  +0x003a  41 0f b6 79 04                    movzx     edi, byte ptr [r9 + 4]
  +0x003f  41 bf 01 00 00 00                 mov       r15d, 1
  +0x0045  44 89 c0                          mov       eax, r8d
  +0x0048  89 f9                             mov       ecx, edi
  +0x004a  31 d8                             xor       eax, ebx
  +0x004c  89 c6                             mov       esi, eax
  +0x004e  d3 ee                             shr       esi, cl
  +0x0050  41 0f b6 49 05                    movzx     ecx, byte ptr [r9 + 5]
  +0x0055  89 f2                             mov       edx, esi
  +0x0057  49 d3 e7                          shl       r15, cl
  +0x005a  4c 39 fa                          cmp       rdx, r15
  +0x005d  0f 83 8c 00 00 00                 jae       +0x00ef
  +0x0063  84 c9                             test      cl, cl
  +0x0065  0f 84 b0 00 00 00                 je        +0x011b
  +0x006b  41 3a 79 06                       cmp       dil, byte ptr [r9 + 6]
  +0x006f  4d 0f 42 d9                       cmovb     r11, r9
  +0x0073  4d 8b 4c d1 08                    mov       r9, qword ptr [r9 + rdx*8 + 8]
  +0x0078  44 0f 42 d6                       cmovb     r10d, esi
  +0x007c  4d 85 c9                          test      r9, r9
  +0x007f  75 b6                             jne       +0x0037
  +0x0081  45 85 d2                          test      r10d, r10d
  +0x0084  75 4a                             jne       +0x00d0
  +0x0086  41 0f b6 4b 04                    movzx     ecx, byte ptr [r11 + 4]
  +0x008b  45 8b 13                          mov       r10d, dword ptr [r11]
  +0x008e  eb 1a                             jmp       +0x00aa
  +0x0090  4d 8b 5b f8                       mov       r11, qword ptr [r11 - 8]
  +0x0094  41 8b 03                          mov       eax, dword ptr [r11]
  +0x0097  41 0f b6 4b 04                    movzx     ecx, byte ptr [r11 + 4]
  +0x009c  41 31 c2                          xor       r10d, eax
  +0x009f  49 d3 ea                          shr       r10, cl
  +0x00a2  4d 85 d2                          test      r10, r10
  +0x00a5  75 29                             jne       +0x00d0
  +0x00a7  41 89 c2                          mov       r10d, eax
  +0x00aa  80 f9 1f                          cmp       cl, 0x1f
  +0x00ad  76 e1                             jbe       +0x0090
  +0x00af  0f 1f 44 00 00                    nop       dword ptr [rax + rax]
  +0x00b4  41 bf f5 ff ff ff                 mov       r15d, 0xfffffff5
  +0x00ba  48 83 c4 58                       add       rsp, 0x58
  +0x00be  44 89 f8                          mov       eax, r15d
  +0x00c1  5b                                pop       rbx
  +0x00c2  5d                                pop       rbp
  +0x00c3  41 5c                             pop       r12
  +0x00c5  41 5d                             pop       r13
  +0x00c7  41 5e                             pop       r14
  +0x00c9  41 5f                             pop       r15
  +0x00cb  e9 00 00 00 00                    jmp       <relocation> [+0xcc R_X86_64_PLT32 __x86_return_thunk-4]
  +0x00d0  41 8d 42 ff                       lea       eax, [r10 - 1]
  +0x00d4  41 21 c2                          and       r10d, eax
  +0x00d7  41 8d 42 01                       lea       eax, [r10 + 1]
  +0x00db  4d 8d 0c c3                       lea       r9, [r11 + rax*8]
  +0x00df  4d 8b 09                          mov       r9, qword ptr [r9]
  +0x00e2  4d 85 c9                          test      r9, r9
  +0x00e5  74 9a                             je        +0x0081
  +0x00e7  45 8b 01                          mov       r8d, dword ptr [r9]
  +0x00ea  89 d8                             mov       eax, ebx
  +0x00ec  44 31 c0                          xor       eax, r8d
  +0x00ef  44 89 c2                          mov       edx, r8d
  +0x00f2  f7 da                             neg       edx
  +0x00f4  44 09 c2                          or        edx, r8d
  +0x00f7  85 c2                             test      edx, eax
  +0x00f9  0f 85 82 ff ff ff                 jne       +0x0081
  +0x00ff  41 0f b6 79 04                    movzx     edi, byte ptr [r9 + 4]
  +0x0104  41 38 79 06                       cmp       byte ptr [r9 + 6], dil
  +0x0108  0f 84 73 ff ff ff                 je        +0x0081
  +0x010e  41 80 79 05 00                    cmp       byte ptr [r9 + 5], 0
  +0x0113  74 06                             je        +0x011b
  +0x0115  49 83 c1 08                       add       r9, 8
  +0x0119  eb c4                             jmp       +0x00df
  +0x011b  4d 8b 41 08                       mov       r8, qword ptr [r9 + 8]
  +0x011f  4d 85 c0                          test      r8, r8
  +0x0122  0f 84 59 ff ff ff                 je        +0x0081
  +0x0128  4d 89 c7                          mov       r15, r8
  +0x012b  89 de                             mov       esi, ebx
  +0x012d  4c 89 e7                          mov       rdi, r12
  +0x0130  4d 89 e8                          mov       r8, r13
  +0x0133  41 0f b6 4f 1b                    movzx     ecx, byte ptr [r15 + 0x1b]
  +0x0138  ba 01 00 00 00                    mov       edx, 1
  +0x013d  48 d3 e2                          shl       rdx, cl
  +0x0140  48 39 d0                          cmp       rax, rdx
  +0x0143  73 4f                             jae       +0x0194
  +0x0145  41 0f b6 57 18                    movzx     edx, byte ptr [r15 + 0x18]
  +0x014a  84 d2                             test      dl, dl
  +0x014c  74 0b                             je        +0x0159
  +0x014e  0f b6 4d 10                       movzx     ecx, byte ptr [rbp + 0x10]
  +0x0152  83 e1 1c                          and       ecx, 0x1c
  +0x0155  38 ca                             cmp       dl, cl
  +0x0157  75 3b                             jne       +0x0194
  +0x0159  49 8b 5f 10                       mov       rbx, qword ptr [r15 + 0x10]
  +0x015d  0f b6 53 44                       movzx     edx, byte ptr [rbx + 0x44]
  +0x0161  84 d2                             test      dl, dl
  +0x0163  75 2f                             jne       +0x0194
  +0x0165  0f b6 55 11                       movzx     edx, byte ptr [rbp + 0x11]
  +0x0169  38 53 46                          cmp       byte ptr [rbx + 0x46], dl
  +0x016c  72 26                             jb        +0x0194
  +0x016e  41 0f b6 57 1a                    movzx     edx, byte ptr [r15 + 0x1a]
  +0x0173  f6 c2 01                          test      dl, 1
  +0x0176  74 31                             je        +0x01a9
  +0x0178  41 0f b6 57 19                    movzx     edx, byte ptr [r15 + 0x19]
  +0x017d  44 8b 2c d5 00 00 00 00           mov       r13d, dword ptr [rdx*8] [+0x181 R_X86_64_32S fib_props+0]
  +0x0185  45 85 ed                          test      r13d, r13d
  +0x0188  0f 88 42 02 00 00                 js        +0x03d0
  +0x018e  f6 43 40 01                       test      byte ptr [rbx + 0x40], 1
  +0x0192  74 6d                             je        +0x0201
  +0x0194  4d 8b 3f                          mov       r15, qword ptr [r15]
  +0x0197  4d 85 ff                          test      r15, r15
  +0x019a  75 97                             jne       +0x0133
  +0x019c  89 f3                             mov       ebx, esi
  +0x019e  49 89 fc                          mov       r12, rdi
  +0x01a1  4d 89 c5                          mov       r13, r8
  +0x01a4  e9 d8 fe ff ff                    jmp       +0x0081
  +0x01a9  83 ca 01                          or        edx, 1
  +0x01ac  41 88 57 1a                       mov       byte ptr [r15 + 0x1a], dl
  +0x01b0  eb c6                             jmp       +0x0178
  +0x01b2  41 8b 74 24 10                    mov       esi, dword ptr [r12 + 0x10]
  +0x01b7  65 8b 05 00 00 00 00              mov       eax, dword ptr gs:[rip] [+0x1ba R_X86_64_PC32 cpu_number-4]
  +0x01be  48 0f a3 05 00 00 00 00           bt        qword ptr [rip], rax [+0x1c2 R_X86_64_PC32 __cpu_online_mask-4]
  +0x01c6  0f 83 e8 fe ff ff                 jae       +0x00b4
  +0x01cc  48 8b 1d 00 00 00 00              mov       rbx, qword ptr [rip] [+0x1cf R_X86_64_PC32 tracepoint_srcu-4]
  +0x01d3  65 48 ff 03                       inc       qword ptr gs:[rbx]
  +0x01d7  48 8b 05 00 00 00 00              mov       rax, qword ptr [rip] [+0x1da R_X86_64_PC32 __tracepoint_fib_table_lookup+52]
  +0x01de  48 85 c0                          test      rax, rax
  +0x01e1  74 14                             je        +0x01f7
  +0x01e3  48 8b 78 08                       mov       rdi, qword ptr [rax + 8]
  +0x01e7  41 b8 f5 ff ff ff                 mov       r8d, 0xfffffff5
  +0x01ed  31 c9                             xor       ecx, ecx
  +0x01ef  48 89 ea                          mov       rdx, rbp
  +0x01f2  e8 00 00 00 00                    call      <relocation> [+0x1f3 R_X86_64_PLT32 __SCT__tp_func_fib_table_lookup-4]
  +0x01f7  65 48 ff 43 08                    inc       qword ptr gs:[rbx + 8]
  +0x01fc  e9 b3 fe ff ff                    jmp       +0x00b4
  +0x0201  48 8b 53 68                       mov       rdx, qword ptr [rbx + 0x68]
  +0x0205  48 85 d2                          test      rdx, rdx
  +0x0208  0f 85 1a 02 00 00                 jne       +0x0428
  +0x020e  44 8b 63 60                       mov       r12d, dword ptr [rbx + 0x60]
  +0x0212  c7 44 24 08 00 00 00 00           mov       dword ptr [rsp + 8], 0
  +0x021a  45 85 e4                          test      r12d, r12d
  +0x021d  0f 84 71 ff ff ff                 je        +0x0194
  +0x0223  4c 89 4c 24 18                    mov       qword ptr [rsp + 0x18], r9
  +0x0228  4c 89 5c 24 38                    mov       qword ptr [rsp + 0x38], r11
  +0x022d  44 89 54 24 40                    mov       dword ptr [rsp + 0x40], r10d
  +0x0232  89 74 24 4c                       mov       dword ptr [rsp + 0x4c], esi
  +0x0236  48 89 44 24 50                    mov       qword ptr [rsp + 0x50], rax
  +0x023b  44 89 64 24 30                    mov       dword ptr [rsp + 0x30], r12d
  +0x0240  49 89 fc                          mov       r12, rdi
  +0x0243  48 89 5c 24 20                    mov       qword ptr [rsp + 0x20], rbx
  +0x0248  44 89 6c 24 28                    mov       dword ptr [rsp + 0x28], r13d
  +0x024d  4c 8d ab 80 00 00 00              lea       r13, [rbx + 0x80]
  +0x0254  48 89 eb                          mov       rbx, rbp
  +0x0257  4c 89 c5                          mov       rbp, r8
  +0x025a  48 63 44 24 08                    movsxd    rax, dword ptr [rsp + 8]
  +0x025f  8b 34 24                          mov       esi, dword ptr [rsp]
  +0x0262  48 89 da                          mov       rdx, rbx
  +0x0265  48 6b c0 68                       imul      rax, rax, 0x68
  +0x0269  4c 01 e8                          add       rax, r13
  +0x026c  48 89 c7                          mov       rdi, rax
  +0x026f  48 89 44 24 10                    mov       qword ptr [rsp + 0x10], rax
  +0x0274  e8 00 00 00 00                    call      <relocation> [+0x275 R_X86_64_PLT32 fib_lookup_good_nhc-4]
  +0x0279  84 c0                             test      al, al
  +0x027b  0f 84 ca 00 00 00                 je        +0x034b
  +0x0281  4d 89 f8                          mov       r8, r15
  +0x0284  4c 8b 4c 24 18                    mov       r9, qword ptr [rsp + 0x18]
  +0x0289  48 8b 4c 24 20                    mov       rcx, qword ptr [rsp + 0x20]
  +0x028e  49 89 ed                          mov       r13, rbp
  +0x0291  44 8b 7c 24 28                    mov       r15d, dword ptr [rsp + 0x28]
  +0x0296  48 89 dd                          mov       rbp, rbx
  +0x0299  f6 04 24 01                       test      byte ptr [rsp], 1
  +0x029d  0f 84 e1 00 00 00                 je        +0x0384
  +0x02a3  41 8b 01                          mov       eax, dword ptr [r9]
  +0x02a6  49 83 c1 08                       add       r9, 8
  +0x02aa  0f c8                             bswap     eax
  +0x02ac  41 89 45 00                       mov       dword ptr [r13], eax
  +0x02b0  b8 20 00 00 00                    mov       eax, 0x20
  +0x02b5  41 2a 40 1b                       sub       al, byte ptr [r8 + 0x1b]
  +0x02b9  41 88 45 04                       mov       byte ptr [r13 + 4], al
  +0x02bd  0f b6 44 24 08                    movzx     eax, byte ptr [rsp + 8]
  +0x02c2  41 88 45 05                       mov       byte ptr [r13 + 5], al
  +0x02c6  48 8b 44 24 10                    mov       rax, qword ptr [rsp + 0x10]
  +0x02cb  49 89 45 10                       mov       qword ptr [r13 + 0x10], rax
  +0x02cf  41 0f b6 40 19                    movzx     eax, byte ptr [r8 + 0x19]
  +0x02d4  41 88 45 06                       mov       byte ptr [r13 + 6], al
  +0x02d8  0f b6 41 46                       movzx     eax, byte ptr [rcx + 0x46]
  +0x02dc  41 88 45 07                       mov       byte ptr [r13 + 7], al
  +0x02e0  41 0f b6 40 18                    movzx     eax, byte ptr [r8 + 0x18]
  +0x02e5  49 89 4d 18                       mov       qword ptr [r13 + 0x18], rcx
  +0x02e9  41 88 45 0c                       mov       byte ptr [r13 + 0xc], al
  +0x02ed  4d 89 65 20                       mov       qword ptr [r13 + 0x20], r12
  +0x02f1  4d 89 4d 28                       mov       qword ptr [r13 + 0x28], r9
  +0x02f5  66 90                             nop
  +0x02f7  e9 be fd ff ff                    jmp       +0x00ba
  +0x02fc  41 8b 74 24 10                    mov       esi, dword ptr [r12 + 0x10]
  +0x0301  65 8b 05 00 00 00 00              mov       eax, dword ptr gs:[rip] [+0x304 R_X86_64_PC32 cpu_number-4]
  +0x0308  48 0f a3 05 00 00 00 00           bt        qword ptr [rip], rax [+0x30c R_X86_64_PC32 __cpu_online_mask-4]
  +0x0310  0f 83 a4 fd ff ff                 jae       +0x00ba
  +0x0316  48 8b 1d 00 00 00 00              mov       rbx, qword ptr [rip] [+0x319 R_X86_64_PC32 tracepoint_srcu-4]
  +0x031d  65 48 ff 03                       inc       qword ptr gs:[rbx]
  +0x0321  48 8b 05 00 00 00 00              mov       rax, qword ptr [rip] [+0x324 R_X86_64_PC32 __tracepoint_fib_table_lookup+52]
  +0x0328  48 85 c0                          test      rax, rax
  +0x032b  74 14                             je        +0x0341
  +0x032d  48 8b 78 08                       mov       rdi, qword ptr [rax + 8]
  +0x0331  48 8b 4c 24 10                    mov       rcx, qword ptr [rsp + 0x10]
  +0x0336  45 89 f8                          mov       r8d, r15d
  +0x0339  48 89 ea                          mov       rdx, rbp
  +0x033c  e8 00 00 00 00                    call      <relocation> [+0x33d R_X86_64_PLT32 __SCT__tp_func_fib_table_lookup-4]
  +0x0341  65 48 ff 43 08                    inc       qword ptr gs:[rbx + 8]
  +0x0346  e9 6f fd ff ff                    jmp       +0x00ba
  +0x034b  83 44 24 08 01                    add       dword ptr [rsp + 8], 1
  +0x0350  8b 7c 24 30                       mov       edi, dword ptr [rsp + 0x30]
  +0x0354  39 7c 24 08                       cmp       dword ptr [rsp + 8], edi
  +0x0358  0f 85 fc fe ff ff                 jne       +0x025a
  +0x035e  49 89 e8                          mov       r8, rbp
  +0x0361  4c 8b 4c 24 18                    mov       r9, qword ptr [rsp + 0x18]
  +0x0366  4c 8b 5c 24 38                    mov       r11, qword ptr [rsp + 0x38]
  +0x036b  4c 89 e7                          mov       rdi, r12
  +0x036e  44 8b 54 24 40                    mov       r10d, dword ptr [rsp + 0x40]
  +0x0373  8b 74 24 4c                       mov       esi, dword ptr [rsp + 0x4c]
  +0x0377  48 89 dd                          mov       rbp, rbx
  +0x037a  48 8b 44 24 50                    mov       rax, qword ptr [rsp + 0x50]
  +0x037f  e9 10 fe ff ff                    jmp       +0x0194
  +0x0384  48 8d 79 3c                       lea       rdi, [rcx + 0x3c]
  +0x0388  b8 01 00 00 00                    mov       eax, 1
  +0x038d  f0 0f c1 41 3c                    lock xadd dword ptr [rcx + 0x3c], eax
  +0x0392  85 c0                             test      eax, eax
  +0x0394  0f 84 0a 02 00 00                 je        +0x05a4
  +0x039a  8d 50 01                          lea       edx, [rax + 1]
  +0x039d  09 c2                             or        edx, eax
  +0x039f  0f 89 fe fe ff ff                 jns       +0x02a3
  +0x03a5  be 01 00 00 00                    mov       esi, 1
  +0x03aa  4c 89 44 24 20                    mov       qword ptr [rsp + 0x20], r8
  +0x03af  48 89 4c 24 18                    mov       qword ptr [rsp + 0x18], rcx
  +0x03b4  4c 89 0c 24                       mov       qword ptr [rsp], r9
  +0x03b8  e8 00 00 00 00                    call      <relocation> [+0x3b9 R_X86_64_PLT32 refcount_warn_saturate-4]
  +0x03bd  4c 8b 44 24 20                    mov       r8, qword ptr [rsp + 0x20]
  +0x03c2  48 8b 4c 24 18                    mov       rcx, qword ptr [rsp + 0x18]
  +0x03c7  4c 8b 0c 24                       mov       r9, qword ptr [rsp]
  +0x03cb  e9 d3 fe ff ff                    jmp       +0x02a3
  +0x03d0  45 89 ef                          mov       r15d, r13d
  +0x03d3  49 89 fc                          mov       r12, rdi
  +0x03d6  66 90                             nop
  +0x03d8  e9 dd fc ff ff                    jmp       +0x00ba
  +0x03dd  41 8b 74 24 10                    mov       esi, dword ptr [r12 + 0x10]
  +0x03e2  65 8b 05 00 00 00 00              mov       eax, dword ptr gs:[rip] [+0x3e5 R_X86_64_PC32 cpu_number-4]
  +0x03e9  48 0f a3 05 00 00 00 00           bt        qword ptr [rip], rax [+0x3ed R_X86_64_PC32 __cpu_online_mask-4]
  +0x03f1  0f 83 c3 fc ff ff                 jae       +0x00ba
  +0x03f7  48 8b 1d 00 00 00 00              mov       rbx, qword ptr [rip] [+0x3fa R_X86_64_PC32 tracepoint_srcu-4]
  +0x03fe  65 48 ff 03                       inc       qword ptr gs:[rbx]
  +0x0402  48 8b 05 00 00 00 00              mov       rax, qword ptr [rip] [+0x405 R_X86_64_PC32 __tracepoint_fib_table_lookup+52]
  +0x0409  48 85 c0                          test      rax, rax
  +0x040c  0f 84 2f ff ff ff                 je        +0x0341
  +0x0412  48 8b 78 08                       mov       rdi, qword ptr [rax + 8]
  +0x0416  45 89 f8                          mov       r8d, r15d
  +0x0419  31 c9                             xor       ecx, ecx
  +0x041b  48 89 ea                          mov       rdx, rbp
  +0x041e  e8 00 00 00 00                    call      <relocation> [+0x41f R_X86_64_PLT32 __SCT__tp_func_fib_table_lookup-4]
  +0x0423  e9 19 ff ff ff                    jmp       +0x0341
  +0x0428  4c 89 c0                          mov       rax, r8
  +0x042b  80 7a 66 00                       cmp       byte ptr [rdx + 0x66], 0
  +0x042f  48 89 d9                          mov       rcx, rbx
  +0x0432  4d 89 f8                          mov       r8, r15
  +0x0435  89 f3                             mov       ebx, esi
  +0x0437  45 89 ef                          mov       r15d, r13d
  +0x043a  49 89 fc                          mov       r12, rdi
  +0x043d  49 89 c5                          mov       r13, rax
  +0x0440  48 8b 82 80 00 00 00              mov       rax, qword ptr [rdx + 0x80]
  +0x0447  0f 84 eb 00 00 00                 je        +0x0538
  +0x044d  66 83 78 08 01                    cmp       word ptr [rax + 8], 1
  +0x0452  77 15                             ja        +0x0469
  +0x0454  48 8b 40 18                       mov       rax, qword ptr [rax + 0x18]
  +0x0458  48 8b 80 80 00 00 00              mov       rax, qword ptr [rax + 0x80]
  +0x045f  80 78 19 00                       cmp       byte ptr [rax + 0x19], 0
  +0x0463  0f 85 83 01 00 00                 jne       +0x05ec
  +0x0469  48 8b 92 80 00 00 00              mov       rdx, qword ptr [rdx + 0x80]
  +0x0470  44 0f b7 72 08                    movzx     r14d, word ptr [rdx + 8]
  +0x0475  66 45 85 f6                       test      r14w, r14w
  +0x0479  0f 84 02 fc ff ff                 je        +0x0081
  +0x047f  44 89 7c 24 4c                    mov       dword ptr [rsp + 0x4c], r15d
  +0x0484  4c 8d 7a 18                       lea       r15, [rdx + 0x18]
  +0x0488  4c 89 64 24 20                    mov       qword ptr [rsp + 0x20], r12
  +0x048d  45 31 e4                          xor       r12d, r12d
  +0x0490  4c 89 6c 24 28                    mov       qword ptr [rsp + 0x28], r13
  +0x0495  44 8b 2c 24                       mov       r13d, dword ptr [rsp]
  +0x0499  4c 89 4c 24 30                    mov       qword ptr [rsp + 0x30], r9
  +0x049e  4c 89 5c 24 08                    mov       qword ptr [rsp + 8], r11
  +0x04a3  44 89 54 24 10                    mov       dword ptr [rsp + 0x10], r10d
  +0x04a8  89 5c 24 18                       mov       dword ptr [rsp + 0x18], ebx
  +0x04ac  48 89 4c 24 38                    mov       qword ptr [rsp + 0x38], rcx
  +0x04b1  4c 89 44 24 40                    mov       qword ptr [rsp + 0x40], r8
  +0x04b6  eb 0d                             jmp       +0x04c5
  +0x04b8  41 83 c4 01                       add       r12d, 1
  +0x04bc  45 39 f4                          cmp       r12d, r14d
  +0x04bf  0f 84 0a 01 00 00                 je        +0x05cf
  +0x04c5  49 63 c4                          movsxd    rax, r12d
  +0x04c8  48 89 ea                          mov       rdx, rbp
  +0x04cb  44 89 ee                          mov       esi, r13d
  +0x04ce  48 8d 04 80                       lea       rax, [rax + rax*4]
  +0x04d2  48 c1 e0 04                       shl       rax, 4
  +0x04d6  49 8b 04 07                       mov       rax, qword ptr [r15 + rax]
  +0x04da  48 8b 98 80 00 00 00              mov       rbx, qword ptr [rax + 0x80]
  +0x04e1  48 83 c3 20                       add       rbx, 0x20
  +0x04e5  48 89 df                          mov       rdi, rbx
  +0x04e8  e8 00 00 00 00                    call      <relocation> [+0x4e9 R_X86_64_PLT32 fib_lookup_good_nhc-4]
  +0x04ed  84 c0                             test      al, al
  +0x04ef  74 c7                             je        +0x04b8
  +0x04f1  4c 8b 5c 24 08                    mov       r11, qword ptr [rsp + 8]
  +0x04f6  44 8b 54 24 10                    mov       r10d, dword ptr [rsp + 0x10]
  +0x04fb  44 89 64 24 08                    mov       dword ptr [rsp + 8], r12d
  +0x0500  4c 8b 4c 24 30                    mov       r9, qword ptr [rsp + 0x30]
  +0x0505  48 8b 4c 24 38                    mov       rcx, qword ptr [rsp + 0x38]
  +0x050a  48 89 5c 24 10                    mov       qword ptr [rsp + 0x10], rbx
  +0x050f  4c 8b 44 24 40                    mov       r8, qword ptr [rsp + 0x40]
  +0x0514  8b 5c 24 18                       mov       ebx, dword ptr [rsp + 0x18]
  +0x0518  44 8b 7c 24 4c                    mov       r15d, dword ptr [rsp + 0x4c]
  +0x051d  4c 8b 64 24 20                    mov       r12, qword ptr [rsp + 0x20]
  +0x0522  4c 8b 6c 24 28                    mov       r13, qword ptr [rsp + 0x28]
  +0x0527  48 83 7c 24 10 00                 cmp       qword ptr [rsp + 0x10], 0
  +0x052d  0f 85 66 fd ff ff                 jne       +0x0299
  +0x0533  e9 49 fb ff ff                    jmp       +0x0081
  +0x0538  80 78 19 00                       cmp       byte ptr [rax + 0x19], 0
  +0x053c  0f 85 aa 00 00 00                 jne       +0x05ec
  +0x0542  48 8b 82 80 00 00 00              mov       rax, qword ptr [rdx + 0x80]
  +0x0549  8b 34 24                          mov       esi, dword ptr [rsp]
  +0x054c  48 89 ea                          mov       rdx, rbp
  +0x054f  44 89 54 24 20                    mov       dword ptr [rsp + 0x20], r10d
  +0x0554  4c 89 5c 24 08                    mov       qword ptr [rsp + 8], r11
  +0x0559  48 83 c0 20                       add       rax, 0x20
  +0x055d  4c 89 44 24 30                    mov       qword ptr [rsp + 0x30], r8
  +0x0562  48 89 c7                          mov       rdi, rax
  +0x0565  48 89 4c 24 28                    mov       qword ptr [rsp + 0x28], rcx
  +0x056a  4c 89 4c 24 18                    mov       qword ptr [rsp + 0x18], r9
  +0x056f  48 89 44 24 10                    mov       qword ptr [rsp + 0x10], rax
  +0x0574  e8 00 00 00 00                    call      <relocation> [+0x575 R_X86_64_PLT32 fib_lookup_good_nhc-4]
  +0x0579  4c 8b 5c 24 08                    mov       r11, qword ptr [rsp + 8]
  +0x057e  44 8b 54 24 20                    mov       r10d, dword ptr [rsp + 0x20]
  +0x0583  84 c0                             test      al, al
  +0x0585  0f 84 f6 fa ff ff                 je        +0x0081
  +0x058b  c7 44 24 08 00 00 00 00           mov       dword ptr [rsp + 8], 0
  +0x0593  4c 8b 4c 24 18                    mov       r9, qword ptr [rsp + 0x18]
  +0x0598  48 8b 4c 24 28                    mov       rcx, qword ptr [rsp + 0x28]
  +0x059d  4c 8b 44 24 30                    mov       r8, qword ptr [rsp + 0x30]
  +0x05a2  eb 83                             jmp       +0x0527
  +0x05a4  be 02 00 00 00                    mov       esi, 2
  +0x05a9  4c 89 44 24 20                    mov       qword ptr [rsp + 0x20], r8
  +0x05ae  48 89 4c 24 18                    mov       qword ptr [rsp + 0x18], rcx
  +0x05b3  4c 89 0c 24                       mov       qword ptr [rsp], r9
  +0x05b7  e8 00 00 00 00                    call      <relocation> [+0x5b8 R_X86_64_PLT32 refcount_warn_saturate-4]
  +0x05bc  4c 8b 0c 24                       mov       r9, qword ptr [rsp]
  +0x05c0  48 8b 4c 24 18                    mov       rcx, qword ptr [rsp + 0x18]
  +0x05c5  4c 8b 44 24 20                    mov       r8, qword ptr [rsp + 0x20]
  +0x05ca  e9 d4 fc ff ff                    jmp       +0x02a3
  +0x05cf  4c 8b 5c 24 08                    mov       r11, qword ptr [rsp + 8]
  +0x05d4  44 8b 54 24 10                    mov       r10d, dword ptr [rsp + 0x10]
  +0x05d9  8b 5c 24 18                       mov       ebx, dword ptr [rsp + 0x18]
  +0x05dd  4c 8b 64 24 20                    mov       r12, qword ptr [rsp + 0x20]
  +0x05e2  4c 8b 6c 24 28                    mov       r13, qword ptr [rsp + 0x28]
  +0x05e7  e9 95 fa ff ff                    jmp       +0x0081
  +0x05ec  44 8b 3d 00 00 00 00              mov       r15d, dword ptr [rip] [+0x5ef R_X86_64_PC32 fib_props+44]
  +0x05f3  e9 de fd ff ff                    jmp       +0x03d6
