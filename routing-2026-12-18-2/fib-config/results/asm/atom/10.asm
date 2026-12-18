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
  +0x00af  e9 fe 00 00 00                    jmp       +0x01b2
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
  +0x02f5  eb 05                             jmp       +0x02fc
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
  +0x03d6  eb 05                             jmp       +0x03dd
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

fib_trie.o fib_lookup_good_nhc (115 bytes, .text+0x2b60)
  +0x0000  f3 0f 1e fa                       endbr64
  +0x0004  48 89 d1                          mov       rcx, rdx
  +0x0007  0f b6 57 0f                       movzx     edx, byte ptr [rdi + 0xf]
  +0x000b  31 c0                             xor       eax, eax
  +0x000d  f6 c2 01                          test      dl, 1
  +0x0010  74 05                             je        +0x0017
  +0x0012  e9 00 00 00 00                    jmp       <relocation> [+0x13 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0017  48 8b 07                          mov       rax, qword ptr [rdi]
  +0x001a  48 8b 80 20 04 00 00              mov       rax, qword ptr [rax + 0x420]
  +0x0021  48 85 c0                          test      rax, rax
  +0x0024  74 1f                             je        +0x0045
  +0x0026  4c 8b 00                          mov       r8, qword ptr [rax]
  +0x0029  4d 8b 80 00 01 00 00              mov       r8, qword ptr [r8 + 0x100]
  +0x0030  4d 8b 80 30 05 00 00              mov       r8, qword ptr [r8 + 0x530]
  +0x0037  45 8b 40 78                       mov       r8d, dword ptr [r8 + 0x78]
  +0x003b  45 85 c0                          test      r8d, r8d
  +0x003e  74 1b                             je        +0x005b
  +0x0040  83 e2 10                          and       edx, 0x10
  +0x0043  75 22                             jne       +0x0067
  +0x0045  8b 11                             mov       edx, dword ptr [rcx]
  +0x0047  b8 01 00 00 00                    mov       eax, 1
  +0x004c  85 d2                             test      edx, edx
  +0x004e  74 c2                             je        +0x0012
  +0x0050  39 57 08                          cmp       dword ptr [rdi + 8], edx
  +0x0053  0f 94 c0                          sete      al
  +0x0056  e9 00 00 00 00                    jmp       <relocation> [+0x57 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x005b  8b 80 38 01 00 00                 mov       eax, dword ptr [rax + 0x138]
  +0x0061  85 c0                             test      eax, eax
  +0x0063  74 e0                             je        +0x0045
  +0x0065  eb d9                             jmp       +0x0040
  +0x0067  31 c0                             xor       eax, eax
  +0x0069  83 e6 02                          and       esi, 2
  +0x006c  75 d7                             jne       +0x0045
  +0x006e  e9 00 00 00 00                    jmp       <relocation> [+0x6f R_X86_64_PLT32 __x86_return_thunk-4]

fib_frontend.o fib_get_table (62 bytes, .text+0x13a0)
  +0x0000  f3 0f 1e fa                       endbr64
  +0x0004  85 f6                             test      esi, esi
  +0x0006  74 2a                             je        +0x0032
  +0x0008  40 0f b6 c6                       movzx     eax, sil
  +0x000c  48 c1 e0 03                       shl       rax, 3
  +0x0010  48 03 87 88 05 00 00              add       rax, qword ptr [rdi + 0x588]
  +0x0017  eb 0c                             jmp       +0x0025
  +0x0019  0f 1f 80 00 00 00 00              nop       dword ptr [rax]
  +0x0020  39 70 10                          cmp       dword ptr [rax + 0x10], esi
  +0x0023  74 08                             je        +0x002d
  +0x0025  48 8b 00                          mov       rax, qword ptr [rax]
  +0x0028  48 85 c0                          test      rax, rax
  +0x002b  75 f3                             jne       +0x0020
  +0x002d  e9 00 00 00 00                    jmp       <relocation> [+0x2e R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0032  b8 f0 07 00 00                    mov       eax, 0x7f0
  +0x0037  be fe 00 00 00                    mov       esi, 0xfe
  +0x003c  eb d2                             jmp       +0x0010

fib_semantics.o fib_select_multipath (966 bytes, .text+0x3940)
  +0x0000  f3 0f 1e fa                       endbr64
  +0x0004  41 57                             push      r15
  +0x0006  41 56                             push      r14
  +0x0008  49 89 fe                          mov       r14, rdi
  +0x000b  41 55                             push      r13
  +0x000d  41 54                             push      r12
  +0x000f  55                                push      rbp
  +0x0010  53                                push      rbx
  +0x0011  48 83 ec 28                       sub       rsp, 0x28
  +0x0015  4c 8b 6f 18                       mov       r13, qword ptr [rdi + 0x18]
  +0x0019  89 74 24 04                       mov       dword ptr [rsp + 4], esi
  +0x001d  49 8b 7d 68                       mov       rdi, qword ptr [r13 + 0x68]
  +0x0021  48 85 ff                          test      rdi, rdi
  +0x0024  0f 85 b4 02 00 00                 jne       +0x02de
  +0x002a  4d 8b 5d 30                       mov       r11, qword ptr [r13 + 0x30]
  +0x002e  45 0f b6 8b 3c 07 00 00           movzx     r9d, byte ptr [r11 + 0x73c]
  +0x0036  48 85 d2                          test      rdx, rdx
  +0x0039  0f 84 71 02 00 00                 je        +0x02b0
  +0x003f  44 8b 7a 28                       mov       r15d, dword ptr [rdx + 0x28]
  +0x0043  45 31 d2                          xor       r10d, r10d
  +0x0046  45 85 ff                          test      r15d, r15d
  +0x0049  0f 85 55 02 00 00                 jne       +0x02a4
  +0x004f  44 89 54 24 08                    mov       dword ptr [rsp + 8], r10d
  +0x0054  49 8d 9d 80 00 00 00              lea       rbx, [r13 + 0x80]
  +0x005b  4d 89 f2                          mov       r10, r14
  +0x005e  31 ed                             xor       ebp, ebp
  +0x0060  45 89 fe                          mov       r14d, r15d
  +0x0063  4c 89 5c 24 18                    mov       qword ptr [rsp + 0x18], r11
  +0x0068  41 bf ff ff ff ff                 mov       r15d, 0xffffffff
  +0x006e  48 85 ff                          test      rdi, rdi
  +0x0071  0f 85 2a 01 00 00                 jne       +0x01a1
  +0x0077  41 8b 45 60                       mov       eax, dword ptr [r13 + 0x60]
  +0x007b  39 c5                             cmp       ebp, eax
  +0x007d  73 38                             jae       +0x00b7
  +0x007f  44 8b 63 2c                       mov       r12d, dword ptr [rbx + 0x2c]
  +0x0083  41 83 fc ff                       cmp       r12d, -1
  +0x0087  0f 84 04 01 00 00                 je        +0x0191
  +0x008d  45 84 c9                          test      r9b, r9b
  +0x0090  75 38                             jne       +0x00ca
  +0x0092  45 85 f6                          test      r14d, r14d
  +0x0095  0f 85 2f 01 00 00                 jne       +0x01ca
  +0x009b  44 39 64 24 04                    cmp       dword ptr [rsp + 4], r12d
  +0x00a0  0f 8f 92 01 00 00                 jg        +0x0238
  +0x00a6  45 85 ff                          test      r15d, r15d
  +0x00a9  0f 8f de 00 00 00                 jg        +0x018d
  +0x00af  41 88 6a 05                       mov       byte ptr [r10 + 5], bpl
  +0x00b3  49 89 5a 10                       mov       qword ptr [r10 + 0x10], rbx
  +0x00b7  48 83 c4 28                       add       rsp, 0x28
  +0x00bb  5b                                pop       rbx
  +0x00bc  5d                                pop       rbp
  +0x00bd  41 5c                             pop       r12
  +0x00bf  41 5d                             pop       r13
  +0x00c1  41 5e                             pop       r14
  +0x00c3  41 5f                             pop       r15
  +0x00c5  e9 00 00 00 00                    jmp       <relocation> [+0xc6 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x00ca  80 7b 0c fd                       cmp       byte ptr [rbx + 0xc], 0xfd
  +0x00ce  75 c2                             jne       +0x0092
  +0x00d0  4c 89 54 24 10                    mov       qword ptr [rsp + 0x10], r10
  +0x00d5  44 88 4c 24 0c                    mov       byte ptr [rsp + 0xc], r9b
  +0x00da  e8 00 00 00 00                    call      <relocation> [+0xdb R_X86_64_PLT32 __rcu_read_lock-4]
  +0x00df  0f b6 43 0e                       movzx     eax, byte ptr [rbx + 0xe]
  +0x00e3  44 0f b6 4c 24 0c                 movzx     r9d, byte ptr [rsp + 0xc]
  +0x00e9  4c 8b 54 24 10                    mov       r10, qword ptr [rsp + 0x10]
  +0x00ee  3c 02                             cmp       al, 2
  +0x00f0  0f 85 c5 01 00 00                 jne       +0x02bb
  +0x00f6  48 8b 13                          mov       rdx, qword ptr [rbx]
  +0x00f9  31 f6                             xor       esi, esi
  +0x00fb  f6 82 a8 00 00 00 18              test      byte ptr [rdx + 0xa8], 0x18
  +0x0102  75 03                             jne       +0x0107
  +0x0104  8b 73 18                          mov       esi, dword ptr [rbx + 0x18]
  +0x0107  48 89 d0                          mov       rax, rdx
  +0x010a  48 8b 3d 00 00 00 00              mov       rdi, qword ptr [rip] [+0x10d R_X86_64_PC32 arp_tbl+580]
  +0x0111  b9 20 00 00 00                    mov       ecx, 0x20
  +0x0116  48 c1 e8 20                       shr       rax, 0x20
  +0x011a  48 31 d0                          xor       rax, rdx
  +0x011d  2b 4f 08                          sub       ecx, dword ptr [rdi + 8]
  +0x0120  31 f0                             xor       eax, esi
  +0x0122  0f af 47 0c                       imul      eax, dword ptr [rdi + 0xc]
  +0x0126  d3 e8                             shr       eax, cl
  +0x0128  48 8b 0f                          mov       rcx, qword ptr [rdi]
  +0x012b  48 8d 04 c1                       lea       rax, [rcx + rax*8]
  +0x012f  66 0f 1f 44 00 00                 nop       word ptr [rax + rax]
  +0x0135  66 66 2e 0f 1f 84 00 00 00 00 00  nop       word ptr cs:[rax + rax]
  +0x0140  48 8b 00                          mov       rax, qword ptr [rax]
  +0x0143  48 85 c0                          test      rax, rax
  +0x0146  0f 84 73 01 00 00                 je        +0x02bf
  +0x014c  48 3b 90 80 01 00 00              cmp       rdx, qword ptr [rax + 0x180]
  +0x0153  75 eb                             jne       +0x0140
  +0x0155  39 b0 88 01 00 00                 cmp       dword ptr [rax + 0x188], esi
  +0x015b  75 e3                             jne       +0x0140
  +0x015d  0f b6 80 9c 00 00 00              movzx     eax, byte ptr [rax + 0x9c]
  +0x0164  4c 89 54 24 20                    mov       qword ptr [rsp + 0x20], r10
  +0x0169  44 88 4c 24 10                    mov       byte ptr [rsp + 0x10], r9b
  +0x016e  88 44 24 0c                       mov       byte ptr [rsp + 0xc], al
  +0x0172  e8 00 00 00 00                    call      <relocation> [+0x173 R_X86_64_PLT32 __rcu_read_unlock-4]
  +0x0177  f6 44 24 0c de                    test      byte ptr [rsp + 0xc], 0xde
  +0x017c  44 0f b6 4c 24 10                 movzx     r9d, byte ptr [rsp + 0x10]
  +0x0182  4c 8b 54 24 20                    mov       r10, qword ptr [rsp + 0x20]
  +0x0187  0f 85 05 ff ff ff                 jne       +0x0092
  +0x018d  49 8b 7d 68                       mov       rdi, qword ptr [r13 + 0x68]
  +0x0191  48 83 c3 68                       add       rbx, 0x68
  +0x0195  83 c5 01                          add       ebp, 1
  +0x0198  48 85 ff                          test      rdi, rdi
  +0x019b  0f 84 d6 fe ff ff                 je        +0x0077
  +0x01a1  b8 01 00 00 00                    mov       eax, 1
  +0x01a6  80 7f 66 00                       cmp       byte ptr [rdi + 0x66], 0
  +0x01aa  0f 84 cb fe ff ff                 je        +0x007b
  +0x01b0  48 8b 97 80 00 00 00              mov       rdx, qword ptr [rdi + 0x80]
  +0x01b7  80 7a 0a 00                       cmp       byte ptr [rdx + 0xa], 0
  +0x01bb  0f 84 ba fe ff ff                 je        +0x007b
  +0x01c1  0f b7 42 08                       movzx     eax, word ptr [rdx + 8]
  +0x01c5  e9 b1 fe ff ff                    jmp       +0x007b
  +0x01ca  8b 43 64                          mov       eax, dword ptr [rbx + 0x64]
  +0x01cd  39 44 24 08                       cmp       dword ptr [rsp + 8], eax
  +0x01d1  0f 84 87 00 00 00                 je        +0x025e
  +0x01d7  80 7b 0d 02                       cmp       byte ptr [rbx + 0xd], 2
  +0x01db  41 0f b6 55 46                    movzx     edx, byte ptr [r13 + 0x46]
  +0x01e0  4c 89 54 24 10                    mov       qword ptr [rsp + 0x10], r10
  +0x01e5  44 88 4c 24 0c                    mov       byte ptr [rsp + 0xc], r9b
  +0x01ea  0f 84 88 00 00 00                 je        +0x0278
  +0x01f0  48 8b 3b                          mov       rdi, qword ptr [rbx]
  +0x01f3  31 f6                             xor       esi, esi
  +0x01f5  e8 00 00 00 00                    call      <relocation> [+0x1f6 R_X86_64_PLT32 inet_select_addr-4]
  +0x01fa  44 0f b6 4c 24 0c                 movzx     r9d, byte ptr [rsp + 0xc]
  +0x0200  4c 8b 54 24 10                    mov       r10, qword ptr [rsp + 0x10]
  +0x0205  41 39 c6                          cmp       r14d, eax
  +0x0208  74 5c                             je        +0x0266
  +0x020a  44 39 64 24 04                    cmp       dword ptr [rsp + 4], r12d
  +0x020f  7f 27                             jg        +0x0238
  +0x0211  45 85 ff                          test      r15d, r15d
  +0x0214  0f 8f 73 ff ff ff                 jg        +0x018d
  +0x021a  41 88 6a 05                       mov       byte ptr [r10 + 5], bpl
  +0x021e  41 bf 01 00 00 00                 mov       r15d, 1
  +0x0224  83 c5 01                          add       ebp, 1
  +0x0227  49 89 5a 10                       mov       qword ptr [r10 + 0x10], rbx
  +0x022b  48 83 c3 68                       add       rbx, 0x68
  +0x022f  49 8b 7d 68                       mov       rdi, qword ptr [r13 + 0x68]
  +0x0233  e9 60 ff ff ff                    jmp       +0x0198
  +0x0238  31 c0                             xor       eax, eax
  +0x023a  41 39 c7                          cmp       r15d, eax
  +0x023d  0f 8d 4a ff ff ff                 jge       +0x018d
  +0x0243  41 88 6a 05                       mov       byte ptr [r10 + 5], bpl
  +0x0247  41 89 c7                          mov       r15d, eax
  +0x024a  83 c5 01                          add       ebp, 1
  +0x024d  49 89 5a 10                       mov       qword ptr [r10 + 0x10], rbx
  +0x0251  48 83 c3 68                       add       rbx, 0x68
  +0x0255  49 8b 7d 68                       mov       rdi, qword ptr [r13 + 0x68]
  +0x0259  e9 3a ff ff ff                    jmp       +0x0198
  +0x025e  8b 43 60                          mov       eax, dword ptr [rbx + 0x60]
  +0x0261  41 39 c6                          cmp       r14d, eax
  +0x0264  75 a4                             jne       +0x020a
  +0x0266  44 39 64 24 04                    cmp       dword ptr [rsp + 4], r12d
  +0x026b  0f 8e 3e fe ff ff                 jle       +0x00af
  +0x0271  b8 02 00 00 00                    mov       eax, 2
  +0x0276  eb c2                             jmp       +0x023a
  +0x0278  8b 73 18                          mov       esi, dword ptr [rbx + 0x18]
  +0x027b  48 8b 3b                          mov       rdi, qword ptr [rbx]
  +0x027e  e8 00 00 00 00                    call      <relocation> [+0x27f R_X86_64_PLT32 inet_select_addr-4]
  +0x0283  48 8b 74 24 18                    mov       rsi, qword ptr [rsp + 0x18]
  +0x0288  4c 8b 54 24 10                    mov       r10, qword ptr [rsp + 0x10]
  +0x028d  89 43 60                          mov       dword ptr [rbx + 0x60], eax
  +0x0290  44 0f b6 4c 24 0c                 movzx     r9d, byte ptr [rsp + 0xc]
  +0x0296  8b 96 e4 06 00 00                 mov       edx, dword ptr [rsi + 0x6e4]
  +0x029c  89 53 64                          mov       dword ptr [rbx + 0x64], edx
  +0x029f  e9 61 ff ff ff                    jmp       +0x0205
  +0x02a4  45 8b 93 e4 06 00 00              mov       r10d, dword ptr [r11 + 0x6e4]
  +0x02ab  e9 9f fd ff ff                    jmp       +0x004f
  +0x02b0  45 31 ff                          xor       r15d, r15d
  +0x02b3  45 31 d2                          xor       r10d, r10d
  +0x02b6  e9 94 fd ff ff                    jmp       +0x004f
  +0x02bb  3c 0a                             cmp       al, 0xa
  +0x02bd  74 46                             je        +0x0305
  +0x02bf  4c 89 54 24 10                    mov       qword ptr [rsp + 0x10], r10
  +0x02c4  44 88 4c 24 0c                    mov       byte ptr [rsp + 0xc], r9b
  +0x02c9  e8 00 00 00 00                    call      <relocation> [+0x2ca R_X86_64_PLT32 __rcu_read_unlock-4]
  +0x02ce  44 0f b6 4c 24 0c                 movzx     r9d, byte ptr [rsp + 0xc]
  +0x02d4  4c 8b 54 24 10                    mov       r10, qword ptr [rsp + 0x10]
  +0x02d9  e9 b4 fd ff ff                    jmp       +0x0092
  +0x02de  e8 00 00 00 00                    call      <relocation> [+0x2df R_X86_64_PLT32 nexthop_select_path-4]
  +0x02e3  48 8b 80 80 00 00 00              mov       rax, qword ptr [rax + 0x80]
  +0x02ea  48 83 c0 20                       add       rax, 0x20
  +0x02ee  49 89 46 10                       mov       qword ptr [r14 + 0x10], rax
  +0x02f2  48 83 c4 28                       add       rsp, 0x28
  +0x02f6  5b                                pop       rbx
  +0x02f7  5d                                pop       rbp
  +0x02f8  41 5c                             pop       r12
  +0x02fa  41 5d                             pop       r13
  +0x02fc  41 5e                             pop       r14
  +0x02fe  41 5f                             pop       r15
  +0x0300  e9 00 00 00 00                    jmp       <relocation> [+0x301 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0305  48 8b 3d 00 00 00 00              mov       rdi, qword ptr [rip] [+0x308 R_X86_64_PC32 nd_tbl+580]
  +0x030c  8b 4b 20                          mov       ecx, dword ptr [rbx + 0x20]
  +0x030f  8b 73 1c                          mov       esi, dword ptr [rbx + 0x1c]
  +0x0312  48 8b 13                          mov       rdx, qword ptr [rbx]
  +0x0315  44 8b 5b 24                       mov       r11d, dword ptr [rbx + 0x24]
  +0x0319  44 8b 43 18                       mov       r8d, dword ptr [rbx + 0x18]
  +0x031d  89 4c 24 0c                       mov       dword ptr [rsp + 0xc], ecx
  +0x0321  8b 4f 10                          mov       ecx, dword ptr [rdi + 0x10]
  +0x0324  48 89 d0                          mov       rax, rdx
  +0x0327  48 c1 e8 20                       shr       rax, 0x20
  +0x032b  0f af ce                          imul      ecx, esi
  +0x032e  48 89 44 24 10                    mov       qword ptr [rsp + 0x10], rax
  +0x0333  89 c8                             mov       eax, ecx
  +0x0335  8b 4f 18                          mov       ecx, dword ptr [rdi + 0x18]
  +0x0338  41 0f af cb                       imul      ecx, r11d
  +0x033c  01 c1                             add       ecx, eax
  +0x033e  8b 44 24 0c                       mov       eax, dword ptr [rsp + 0xc]
  +0x0342  0f af 47 14                       imul      eax, dword ptr [rdi + 0x14]
  +0x0346  01 c1                             add       ecx, eax
  +0x0348  48 8b 44 24 10                    mov       rax, qword ptr [rsp + 0x10]
  +0x034d  48 31 d0                          xor       rax, rdx
  +0x0350  44 31 c0                          xor       eax, r8d
  +0x0353  0f af 47 0c                       imul      eax, dword ptr [rdi + 0xc]
  +0x0357  01 c8                             add       eax, ecx
  +0x0359  b9 20 00 00 00                    mov       ecx, 0x20
  +0x035e  2b 4f 08                          sub       ecx, dword ptr [rdi + 8]
  +0x0361  d3 e8                             shr       eax, cl
  +0x0363  48 8b 0f                          mov       rcx, qword ptr [rdi]
  +0x0366  48 8d 04 c1                       lea       rax, [rcx + rax*8]
  +0x036a  66 66 2e 0f 1f 84 00 00 00 00 00  nop       word ptr cs:[rax + rax]
  +0x0375  66 66 2e 0f 1f 84 00 00 00 00 00  nop       word ptr cs:[rax + rax]
  +0x0380  48 8b 00                          mov       rax, qword ptr [rax]
  +0x0383  48 85 c0                          test      rax, rax
  +0x0386  0f 84 33 ff ff ff                 je        +0x02bf
  +0x038c  48 3b 90 80 01 00 00              cmp       rdx, qword ptr [rax + 0x180]
  +0x0393  75 eb                             jne       +0x0380
  +0x0395  8b 88 88 01 00 00                 mov       ecx, dword ptr [rax + 0x188]
  +0x039b  8b b8 8c 01 00 00                 mov       edi, dword ptr [rax + 0x18c]
  +0x03a1  44 31 c1                          xor       ecx, r8d
  +0x03a4  31 f7                             xor       edi, esi
  +0x03a6  09 cf                             or        edi, ecx
  +0x03a8  8b 4c 24 0c                       mov       ecx, dword ptr [rsp + 0xc]
  +0x03ac  33 88 90 01 00 00                 xor       ecx, dword ptr [rax + 0x190]
  +0x03b2  09 f9                             or        ecx, edi
  +0x03b4  8b b8 94 01 00 00                 mov       edi, dword ptr [rax + 0x194]
  +0x03ba  44 31 df                          xor       edi, r11d
  +0x03bd  09 cf                             or        edi, ecx
  +0x03bf  75 bf                             jne       +0x0380
  +0x03c1  e9 97 fd ff ff                    jmp       +0x015d

filter.o bpf_skb_fib_lookup (382 bytes, .text+0x13bf0)
  +0x0000  f3 0f 1e fa                       endbr64
  +0x0004  81 f9 ff 00 00 00                 cmp       ecx, 0xff
  +0x000a  0f 87 05 01 00 00                 ja        +0x0115
  +0x0010  83 fa 3f                          cmp       edx, 0x3f
  +0x0013  0f 86 fc 00 00 00                 jbe       +0x0115
  +0x0019  41 89 ca                          mov       r10d, ecx
  +0x001c  f6 c1 80                          test      cl, 0x80
  +0x001f  0f 85 db 00 00 00                 jne       +0x0100
  +0x0025  83 e1 40                          and       ecx, 0x40
  +0x0028  48 c7 c0 ea ff ff ff              mov       rax, 0xffffffffffffffea
  +0x002f  0f 85 db 00 00 00                 jne       +0x0110
  +0x0035  48 83 ec 20                       sub       rsp, 0x20
  +0x0039  48 8b 47 10                       mov       rax, qword ptr [rdi + 0x10]
  +0x003d  44 0f b7 5e 06                    movzx     r11d, word ptr [rsi + 6]
  +0x0042  49 89 f9                          mov       r9, rdi
  +0x0045  48 8b b8 00 01 00 00              mov       rdi, qword ptr [rax + 0x100]
  +0x004c  0f b6 06                          movzx     eax, byte ptr [rsi]
  +0x004f  66 45 85 db                       test      r11w, r11w
  +0x0053  0f 95 c1                          setne     cl
  +0x0056  3c 02                             cmp       al, 2
  +0x0058  0f 84 de 00 00 00                 je        +0x013c
  +0x005e  3c 0a                             cmp       al, 0xa
  +0x0060  0f 85 bb 00 00 00                 jne       +0x0121
  +0x0066  0f b6 c9                          movzx     ecx, cl
  +0x0069  44 89 d2                          mov       edx, r10d
  +0x006c  4c 89 4c 24 18                    mov       qword ptr [rsp + 0x18], r9
  +0x0071  44 89 5c 24 14                    mov       dword ptr [rsp + 0x14], r11d
  +0x0076  48 89 3c 24                       mov       qword ptr [rsp], rdi
  +0x007a  48 89 74 24 08                    mov       qword ptr [rsp + 8], rsi
  +0x007f  e8 7c f2 ff ff                    call      <bpf_ipv6_fib_lookup>
  +0x0084  4c 8b 4c 24 18                    mov       r9, qword ptr [rsp + 0x18]
  +0x0089  44 8b 5c 24 14                    mov       r11d, dword ptr [rsp + 0x14]
  +0x008e  4c 8b 44 24 08                    mov       r8, qword ptr [rsp + 8]
  +0x0093  48 8b 3c 24                       mov       rdi, qword ptr [rsp]
  +0x0097  85 c0                             test      eax, eax
  +0x0099  0f 85 92 00 00 00                 jne       +0x0131
  +0x009f  66 45 85 db                       test      r11w, r11w
  +0x00a3  0f 85 88 00 00 00                 jne       +0x0131
  +0x00a9  41 8b 70 08                       mov       esi, dword ptr [r8 + 8]
  +0x00ad  4c 89 4c 24 08                    mov       qword ptr [rsp + 8], r9
  +0x00b2  4c 89 04 24                       mov       qword ptr [rsp], r8
  +0x00b6  e8 00 00 00 00                    call      <relocation> [+0xb7 R_X86_64_PLT32 dev_get_by_index_rcu-4]
  +0x00bb  48 85 c0                          test      rax, rax
  +0x00be  0f 84 ae 00 00 00                 je        +0x0172
  +0x00c4  48 8b 74 24 08                    mov       rsi, qword ptr [rsp + 8]
  +0x00c9  48 89 c7                          mov       rdi, rax
  +0x00cc  48 89 44 24 08                    mov       qword ptr [rsp + 8], rax
  +0x00d1  e8 00 00 00 00                    call      <relocation> [+0xd2 R_X86_64_PLT32 is_skb_forwardable-4]
  +0x00d6  48 8b 54 24 08                    mov       rdx, qword ptr [rsp + 8]
  +0x00db  4c 8b 04 24                       mov       r8, qword ptr [rsp]
  +0x00df  83 f0 01                          xor       eax, 1
  +0x00e2  8b 52 38                          mov       edx, dword ptr [rdx + 0x38]
  +0x00e5  48 8d 04 c5 00 00 00 00           lea       rax, [rax*8]
  +0x00ed  25 f8 07 00 00                    and       eax, 0x7f8
  +0x00f2  66 41 89 50 06                    mov       word ptr [r8 + 6], dx
  +0x00f7  48 83 c4 20                       add       rsp, 0x20
  +0x00fb  e9 00 00 00 00                    jmp       <relocation> [+0xfc R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0100  48 c7 c0 ea ff ff ff              mov       rax, 0xffffffffffffffea
  +0x0107  f6 c1 0a                          test      cl, 0xa
  +0x010a  0f 84 15 ff ff ff                 je        +0x0025
  +0x0110  e9 00 00 00 00                    jmp       <relocation> [+0x111 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0115  48 c7 c0 ea ff ff ff              mov       rax, 0xffffffffffffffea
  +0x011c  e9 00 00 00 00                    jmp       <relocation> [+0x11d R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0121  48 c7 c0 9f ff ff ff              mov       rax, 0xffffffffffffff9f
  +0x0128  48 83 c4 20                       add       rsp, 0x20
  +0x012c  e9 00 00 00 00                    jmp       <relocation> [+0x12d R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0131  48 98                             cdqe
  +0x0133  48 83 c4 20                       add       rsp, 0x20
  +0x0137  e9 00 00 00 00                    jmp       <relocation> [+0x138 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x013c  0f b6 c9                          movzx     ecx, cl
  +0x013f  44 89 d2                          mov       edx, r10d
  +0x0142  4c 89 4c 24 18                    mov       qword ptr [rsp + 0x18], r9
  +0x0147  44 89 5c 24 14                    mov       dword ptr [rsp + 0x14], r11d
  +0x014c  48 89 3c 24                       mov       qword ptr [rsp], rdi
  +0x0150  48 89 74 24 08                    mov       qword ptr [rsp + 8], rsi
  +0x0155  e8 26 f8 ff ff                    call      <bpf_ipv4_fib_lookup>
  +0x015a  48 8b 3c 24                       mov       rdi, qword ptr [rsp]
  +0x015e  4c 8b 44 24 08                    mov       r8, qword ptr [rsp + 8]
  +0x0163  44 8b 5c 24 14                    mov       r11d, dword ptr [rsp + 0x14]
  +0x0168  4c 8b 4c 24 18                    mov       r9, qword ptr [rsp + 0x18]
  +0x016d  e9 25 ff ff ff                    jmp       +0x0097
  +0x0172  48 c7 c0 ed ff ff ff              mov       rax, 0xffffffffffffffed
  +0x0179  e9 79 ff ff ff                    jmp       +0x00f7

filter.o bpf_ipv4_fib_lookup (1472 bytes, .text+0x13570)
  +0x0000  55                                push      rbp
  +0x0001  48 89 e5                          mov       rbp, rsp
  +0x0004  41 57                             push      r15
  +0x0006  49 89 f7                          mov       r15, rsi
  +0x0009  41 56                             push      r14
  +0x000b  41 55                             push      r13
  +0x000d  41 54                             push      r12
  +0x000f  41 89 d4                          mov       r12d, edx
  +0x0012  53                                push      rbx
  +0x0013  48 89 fb                          mov       rbx, rdi
  +0x0016  48 81 ec 88 00 00 00              sub       rsp, 0x88
  +0x001d  89 4c 24 14                       mov       dword ptr [rsp + 0x14], ecx
  +0x0021  48 8d 7c 24 18                    lea       rdi, [rsp + 0x18]
  +0x0026  b9 06 00 00 00                    mov       ecx, 6
  +0x002b  4c 8d 74 24 48                    lea       r14, [rsp + 0x48]
  +0x0030  65 48 8b 05 00 00 00 00           mov       rax, qword ptr gs:[rip] [+0x34 R_X86_64_PC32 __ref_stack_chk_guard-4]
  +0x0038  48 89 84 24 80 00 00 00           mov       qword ptr [rsp + 0x80], rax
  +0x0040  31 c0                             xor       eax, eax
  +0x0042  f3 48 ab                          rep stosq qword ptr [rdi], rax
  +0x0045  b9 07 00 00 00                    mov       ecx, 7
  +0x004a  4c 89 f7                          mov       rdi, r14
  +0x004d  f3 48 ab                          rep stosq qword ptr [rdi], rax
  +0x0050  48 89 df                          mov       rdi, rbx
  +0x0053  8b 76 08                          mov       esi, dword ptr [rsi + 8]
  +0x0056  e8 00 00 00 00                    call      <relocation> [+0x57 R_X86_64_PLT32 dev_get_by_index_rcu-4]
  +0x005b  48 85 c0                          test      rax, rax
  +0x005e  0f 84 66 03 00 00                 je        +0x03ca
  +0x0064  44 89 e2                          mov       edx, r12d
  +0x0067  81 e2 80 00 00 00                 and       edx, 0x80
  +0x006d  89 54 24 10                       mov       dword ptr [rsp + 0x10], edx
  +0x0071  74 4e                             je        +0x00c1
  +0x0073  41 0f b7 47 30                    movzx     eax, word ptr [r15 + 0x30]
  +0x0078  66 3d 81 00                       cmp       ax, 0x81
  +0x007c  0f 84 2b 01 00 00                 je        +0x01ad
  +0x0082  41 b8 ea ff ff ff                 mov       r8d, 0xffffffea
  +0x0088  66 3d 88 a8                       cmp       ax, 0xa888
  +0x008c  0f 84 1b 01 00 00                 je        +0x01ad
  +0x0092  48 8b 84 24 80 00 00 00           mov       rax, qword ptr [rsp + 0x80]
  +0x009a  65 48 2b 05 00 00 00 00           sub       rax, qword ptr gs:[rip] [+0x9e R_X86_64_PC32 __ref_stack_chk_guard-4]
  +0x00a2  0f 85 13 05 00 00                 jne       +0x05bb
  +0x00a8  48 81 c4 88 00 00 00              add       rsp, 0x88
  +0x00af  44 89 c0                          mov       eax, r8d
  +0x00b2  5b                                pop       rbx
  +0x00b3  41 5c                             pop       r12
  +0x00b5  41 5d                             pop       r13
  +0x00b7  41 5e                             pop       r14
  +0x00b9  41 5f                             pop       r15
  +0x00bb  5d                                pop       rbp
  +0x00bc  e9 00 00 00 00                    jmp       <relocation> [+0xbd R_X86_64_PLT32 __x86_return_thunk-4]
  +0x00c1  48 8b 90 20 04 00 00              mov       rdx, qword ptr [rax + 0x420]
  +0x00c8  48 85 d2                          test      rdx, rdx
  +0x00cb  0f 84 04 03 00 00                 je        +0x03d5
  +0x00d1  8b 92 c8 00 00 00                 mov       edx, dword ptr [rdx + 0xc8]
  +0x00d7  85 d2                             test      edx, edx
  +0x00d9  0f 84 f6 02 00 00                 je        +0x03d5
  +0x00df  41 f6 c4 02                       test      r12b, 2
  +0x00e3  0f 85 cf 00 00 00                 jne       +0x01b8
  +0x00e9  8b 90 d8 00 00 00                 mov       edx, dword ptr [rax + 0xd8]
  +0x00ef  31 c0                             xor       eax, eax
  +0x00f1  89 44 24 48                       mov       dword ptr [rsp + 0x48], eax
  +0x00f5  41 0f b6 47 0c                    movzx     eax, byte ptr [r15 + 0xc]
  +0x00fa  89 54 24 4c                       mov       dword ptr [rsp + 0x4c], edx
  +0x00fe  83 e0 fc                          and       eax, 0xfffffffc
  +0x0101  c6 44 24 59 00                    mov       byte ptr [rsp + 0x59], 0
  +0x0106  88 44 24 58                       mov       byte ptr [rsp + 0x58], al
  +0x010a  c6 44 24 5b 00                    mov       byte ptr [rsp + 0x5b], 0
  +0x010f  41 0f b6 47 01                    movzx     eax, byte ptr [r15 + 1]
  +0x0114  88 44 24 5a                       mov       byte ptr [rsp + 0x5a], al
  +0x0118  41 8b 47 20                       mov       eax, dword ptr [r15 + 0x20]
  +0x011c  89 44 24 74                       mov       dword ptr [rsp + 0x74], eax
  +0x0120  41 8b 47 10                       mov       eax, dword ptr [r15 + 0x10]
  +0x0124  89 44 24 70                       mov       dword ptr [rsp + 0x70], eax
  +0x0128  41 0f b7 47 02                    movzx     eax, word ptr [r15 + 2]
  +0x012d  66 89 44 24 7a                    mov       word ptr [rsp + 0x7a], ax
  +0x0132  41 0f b7 47 04                    movzx     eax, word ptr [r15 + 4]
  +0x0137  c7 44 24 64 00 00 00 00           mov       dword ptr [rsp + 0x64], 0
  +0x013f  66 89 44 24 78                    mov       word ptr [rsp + 0x78], ax
  +0x0144  41 f6 c4 01                       test      r12b, 1
  +0x0148  74 7c                             je        +0x01c6
  +0x014a  be fe 00 00 00                    mov       esi, 0xfe
  +0x014f  41 f6 c4 08                       test      r12b, 8
  +0x0153  74 0c                             je        +0x0161
  +0x0155  41 8b 77 30                       mov       esi, dword ptr [r15 + 0x30]
  +0x0159  41 c7 47 30 00 00 00 00           mov       dword ptr [r15 + 0x30], 0
  +0x0161  48 89 df                          mov       rdi, rbx
  +0x0164  e8 00 00 00 00                    call      <relocation> [+0x165 R_X86_64_PLT32 fib_get_table-4]
  +0x0169  48 85 c0                          test      rax, rax
  +0x016c  74 3f                             je        +0x01ad
  +0x016e  b9 01 00 00 00                    mov       ecx, 1
  +0x0173  48 8d 54 24 18                    lea       rdx, [rsp + 0x18]
  +0x0178  4c 89 f6                          mov       rsi, r14
  +0x017b  48 89 c7                          mov       rdi, rax
  +0x017e  e8 00 00 00 00                    call      <relocation> [+0x17f R_X86_64_PLT32 fib_table_lookup-4]
  +0x0183  41 89 c0                          mov       r8d, eax
  +0x0186  45 85 c0                          test      r8d, r8d
  +0x0189  0f 84 dd 00 00 00                 je        +0x026c
  +0x018f  41 83 f8 ea                       cmp       r8d, -0x16
  +0x0193  0f 84 9b 02 00 00                 je        +0x0434
  +0x0199  41 83 f8 8f                       cmp       r8d, -0x71
  +0x019d  0f 84 e2 02 00 00                 je        +0x0485
  +0x01a3  41 83 f8 f3                       cmp       r8d, -0xd
  +0x01a7  0f 84 50 02 00 00                 je        +0x03fd
  +0x01ad  41 b8 04 00 00 00                 mov       r8d, 4
  +0x01b3  e9 da fe ff ff                    jmp       +0x0092
  +0x01b8  41 8b 47 08                       mov       eax, dword ptr [r15 + 8]
  +0x01bc  ba 01 00 00 00                    mov       edx, 1
  +0x01c1  e9 2b ff ff ff                    jmp       +0x00f1
  +0x01c6  44 89 e0                          mov       eax, r12d
  +0x01c9  83 e0 20                          and       eax, 0x20
  +0x01cc  74 04                             je        +0x01d2
  +0x01ce  41 8b 47 34                       mov       eax, dword ptr [r15 + 0x34]
  +0x01d2  89 44 24 54                       mov       dword ptr [rsp + 0x54], eax
  +0x01d6  48 c7 44 24 68 00 00 00 00        mov       qword ptr [rsp + 0x68], 0
  +0x01df  48 c7 44 24 5c 00 00 00 00        mov       qword ptr [rsp + 0x5c], 0
  +0x01e8  80 bb 80 05 00 00 00              cmp       byte ptr [rbx + 0x580], 0
  +0x01ef  0f 85 eb 01 00 00                 jne       +0x03e0
  +0x01f5  e8 00 00 00 00                    call      <relocation> [+0x1f6 R_X86_64_PLT32 __rcu_read_lock-4]
  +0x01fa  48 8b bb 68 05 00 00              mov       rdi, qword ptr [rbx + 0x568]
  +0x0201  c7 44 24 20 00 00 00 00           mov       dword ptr [rsp + 0x20], 0
  +0x0209  48 85 ff                          test      rdi, rdi
  +0x020c  74 2e                             je        +0x023c
  +0x020e  b9 01 00 00 00                    mov       ecx, 1
  +0x0213  48 8d 54 24 18                    lea       rdx, [rsp + 0x18]
  +0x0218  4c 89 f6                          mov       rsi, r14
  +0x021b  e8 00 00 00 00                    call      <relocation> [+0x21c R_X86_64_PLT32 fib_table_lookup-4]
  +0x0220  41 89 c0                          mov       r8d, eax
  +0x0223  83 f8 f5                          cmp       eax, -0xb
  +0x0226  74 14                             je        +0x023c
  +0x0228  44 89 44 24 08                    mov       dword ptr [rsp + 8], r8d
  +0x022d  e8 00 00 00 00                    call      <relocation> [+0x22e R_X86_64_PLT32 __rcu_read_unlock-4]
  +0x0232  44 8b 44 24 08                    mov       r8d, dword ptr [rsp + 8]
  +0x0237  e9 4a ff ff ff                    jmp       +0x0186
  +0x023c  48 8b bb 70 05 00 00              mov       rdi, qword ptr [rbx + 0x570]
  +0x0243  48 85 ff                          test      rdi, rdi
  +0x0246  74 1a                             je        +0x0262
  +0x0248  b9 01 00 00 00                    mov       ecx, 1
  +0x024d  48 8d 54 24 18                    lea       rdx, [rsp + 0x18]
  +0x0252  4c 89 f6                          mov       rsi, r14
  +0x0255  e8 00 00 00 00                    call      <relocation> [+0x256 R_X86_64_PLT32 fib_table_lookup-4]
  +0x025a  41 89 c0                          mov       r8d, eax
  +0x025d  83 f8 f5                          cmp       eax, -0xb
  +0x0260  75 c6                             jne       +0x0228
  +0x0262  e8 00 00 00 00                    call      <relocation> [+0x263 R_X86_64_PLT32 __rcu_read_unlock-4]
  +0x0267  e9 41 ff ff ff                    jmp       +0x01ad
  +0x026c  80 7c 24 1e 01                    cmp       byte ptr [rsp + 0x1e], 1
  +0x0271  0f 85 36 ff ff ff                 jne       +0x01ad
  +0x0277  48 8b 44 24 30                    mov       rax, qword ptr [rsp + 0x30]
  +0x027c  48 8b 50 68                       mov       rdx, qword ptr [rax + 0x68]
  +0x0280  48 85 d2                          test      rdx, rdx
  +0x0283  0f 85 44 02 00 00                 jne       +0x04cd
  +0x0289  8b 40 60                          mov       eax, dword ptr [rax + 0x60]
  +0x028c  83 f8 01                          cmp       eax, 1
  +0x028f  0f 87 73 01 00 00                 ja        +0x0408
  +0x0295  31 d2                             xor       edx, edx
  +0x0297  80 7c 24 14 00                    cmp       byte ptr [rsp + 0x14], 0
  +0x029c  0f 85 9d 01 00 00                 jne       +0x043f
  +0x02a2  4c 8b 4c 24 28                    mov       r9, qword ptr [rsp + 0x28]
  +0x02a7  49 83 79 10 00                    cmp       qword ptr [r9 + 0x10], 0
  +0x02ac  0f 85 77 01 00 00                 jne       +0x0429
  +0x02b2  48 8b 44 24 30                    mov       rax, qword ptr [rsp + 0x30]
  +0x02b7  4d 8b 31                          mov       r14, qword ptr [r9]
  +0x02ba  8b 40 50                          mov       eax, dword ptr [rax + 0x50]
  +0x02bd  41 89 47 0c                       mov       dword ptr [r15 + 0xc], eax
  +0x02c1  41 8b 86 d8 00 00 00              mov       eax, dword ptr [r14 + 0xd8]
  +0x02c8  41 89 47 08                       mov       dword ptr [r15 + 8], eax
  +0x02cc  41 f6 c4 10                       test      r12b, 0x10
  +0x02d0  0f 85 ba 01 00 00                 jne       +0x0490
  +0x02d6  41 0f b6 41 0e                    movzx     eax, byte ptr [r9 + 0xe]
  +0x02db  3c 0a                             cmp       al, 0xa
  +0x02dd  0f 84 0e 02 00 00                 je        +0x04f1
  +0x02e3  84 c0                             test      al, al
  +0x02e5  0f 84 8b 01 00 00                 je        +0x0476
  +0x02eb  41 8b 41 18                       mov       eax, dword ptr [r9 + 0x18]
  +0x02ef  41 89 47 20                       mov       dword ptr [r15 + 0x20], eax
  +0x02f3  41 83 e4 04                       and       r12d, 4
  +0x02f7  0f 85 b3 00 00 00                 jne       +0x03b0
  +0x02fd  41 80 79 0e 0a                    cmp       byte ptr [r9 + 0xe], 0xa
  +0x0302  0f 84 02 02 00 00                 je        +0x050a
  +0x0308  41 f6 86 a8 00 00 00 18           test      byte ptr [r14 + 0xa8], 0x18
  +0x0310  75 08                             jne       +0x031a
  +0x0312  41 8b 47 20                       mov       eax, dword ptr [r15 + 0x20]
  +0x0316  89 44 24 10                       mov       dword ptr [rsp + 0x10], eax
  +0x031a  48 8b 35 00 00 00 00              mov       rsi, qword ptr [rip] [+0x31d R_X86_64_PC32 arp_tbl+580]
  +0x0321  4c 89 f0                          mov       rax, r14
  +0x0324  b9 20 00 00 00                    mov       ecx, 0x20
  +0x0329  48 c1 e8 20                       shr       rax, 0x20
  +0x032d  4c 31 f0                          xor       rax, r14
  +0x0330  33 44 24 10                       xor       eax, dword ptr [rsp + 0x10]
  +0x0334  2b 4e 08                          sub       ecx, dword ptr [rsi + 8]
  +0x0337  0f af 46 0c                       imul      eax, dword ptr [rsi + 0xc]
  +0x033b  d3 e8                             shr       eax, cl
  +0x033d  48 8b 0e                          mov       rcx, qword ptr [rsi]
  +0x0340  48 8d 04 c1                       lea       rax, [rcx + rax*8]
  +0x0344  90                                nop
  +0x0345  66 66 2e 0f 1f 84 00 00 00 00 00  nop       word ptr cs:[rax + rax]
  +0x0350  48 8b 00                          mov       rax, qword ptr [rax]
  +0x0353  48 85 c0                          test      rax, rax
  +0x0356  0f 84 66 01 00 00                 je        +0x04c2
  +0x035c  4c 3b b0 80 01 00 00              cmp       r14, qword ptr [rax + 0x180]
  +0x0363  75 eb                             jne       +0x0350
  +0x0365  8b 5c 24 10                       mov       ebx, dword ptr [rsp + 0x10]
  +0x0369  39 98 88 01 00 00                 cmp       dword ptr [rax + 0x188], ebx
  +0x036f  75 df                             jne       +0x0350
  +0x0371  0f b6 88 9c 00 00 00              movzx     ecx, byte ptr [rax + 0x9c]
  +0x0378  81 e1 de 00 00 00                 and       ecx, 0xde
  +0x037e  0f 84 3e 01 00 00                 je        +0x04c2
  +0x0384  8b 88 b0 00 00 00                 mov       ecx, dword ptr [rax + 0xb0]
  +0x038a  41 89 4f 3a                       mov       dword ptr [r15 + 0x3a], ecx
  +0x038e  0f b7 80 b4 00 00 00              movzx     eax, word ptr [rax + 0xb4]
  +0x0395  66 41 89 47 3e                    mov       word ptr [r15 + 0x3e], ax
  +0x039a  49 8b 86 38 04 00 00              mov       rax, qword ptr [r14 + 0x438]
  +0x03a1  8b 08                             mov       ecx, dword ptr [rax]
  +0x03a3  41 89 4f 34                       mov       dword ptr [r15 + 0x34], ecx
  +0x03a7  0f b7 40 04                       movzx     eax, word ptr [rax + 4]
  +0x03ab  66 41 89 47 38                    mov       word ptr [r15 + 0x38], ax
  +0x03b0  41 c7 47 30 00 00 00 00           mov       dword ptr [r15 + 0x30], 0
  +0x03b8  85 d2                             test      edx, edx
  +0x03ba  0f 84 d2 fc ff ff                 je        +0x0092
  +0x03c0  66 41 89 57 06                    mov       word ptr [r15 + 6], dx
  +0x03c5  e9 c8 fc ff ff                    jmp       +0x0092
  +0x03ca  41 b8 ed ff ff ff                 mov       r8d, 0xffffffed
  +0x03d0  e9 bd fc ff ff                    jmp       +0x0092
  +0x03d5  41 b8 05 00 00 00                 mov       r8d, 5
  +0x03db  e9 b2 fc ff ff                    jmp       +0x0092
  +0x03e0  b9 01 00 00 00                    mov       ecx, 1
  +0x03e5  48 8d 54 24 18                    lea       rdx, [rsp + 0x18]
  +0x03ea  4c 89 f6                          mov       rsi, r14
  +0x03ed  48 89 df                          mov       rdi, rbx
  +0x03f0  e8 00 00 00 00                    call      <relocation> [+0x3f1 R_X86_64_PLT32 __fib_lookup-4]
  +0x03f5  41 89 c0                          mov       r8d, eax
  +0x03f8  e9 89 fd ff ff                    jmp       +0x0186
  +0x03fd  41 b8 03 00 00 00                 mov       r8d, 3
  +0x0403  e9 8a fc ff ff                    jmp       +0x0092
  +0x0408  31 c9                             xor       ecx, ecx
  +0x040a  4c 89 f2                          mov       rdx, r14
  +0x040d  48 8d 74 24 18                    lea       rsi, [rsp + 0x18]
  +0x0412  48 89 df                          mov       rdi, rbx
  +0x0415  44 89 44 24 08                    mov       dword ptr [rsp + 8], r8d
  +0x041a  e8 00 00 00 00                    call      <relocation> [+0x41b R_X86_64_PLT32 fib_select_path-4]
  +0x041f  44 8b 44 24 08                    mov       r8d, dword ptr [rsp + 8]
  +0x0424  e9 6c fe ff ff                    jmp       +0x0295
  +0x0429  41 b8 06 00 00 00                 mov       r8d, 6
  +0x042f  e9 5e fc ff ff                    jmp       +0x0092
  +0x0434  41 b8 01 00 00 00                 mov       r8d, 1
  +0x043a  e9 53 fc ff ff                    jmp       +0x0092
  +0x043f  41 8b 77 20                       mov       esi, dword ptr [r15 + 0x20]
  +0x0443  48 8d 7c 24 18                    lea       rdi, [rsp + 0x18]
  +0x0448  44 89 44 24 14                    mov       dword ptr [rsp + 0x14], r8d
  +0x044d  e8 00 00 00 00                    call      <relocation> [+0x44e R_X86_64_PLT32 ip_mtu_from_fib_result-4]
  +0x0452  44 8b 44 24 14                    mov       r8d, dword ptr [rsp + 0x14]
  +0x0457  89 c2                             mov       edx, eax
  +0x0459  41 0f b7 47 06                    movzx     eax, word ptr [r15 + 6]
  +0x045e  39 c2                             cmp       edx, eax
  +0x0460  0f 83 3c fe ff ff                 jae       +0x02a2
  +0x0466  66 41 89 57 06                    mov       word ptr [r15 + 6], dx
  +0x046b  41 b8 08 00 00 00                 mov       r8d, 8
  +0x0471  e9 1c fc ff ff                    jmp       +0x0092
  +0x0476  41 83 e4 04                       and       r12d, 4
  +0x047a  0f 84 88 fe ff ff                 je        +0x0308
  +0x0480  e9 2b ff ff ff                    jmp       +0x03b0
  +0x0485  41 b8 02 00 00 00                 mov       r8d, 2
  +0x048b  e9 02 fc ff ff                    jmp       +0x0092
  +0x0490  48 8d 74 24 18                    lea       rsi, [rsp + 0x18]
  +0x0495  48 89 df                          mov       rdi, rbx
  +0x0498  44 89 44 24 04                    mov       dword ptr [rsp + 4], r8d
  +0x049d  4c 89 4c 24 08                    mov       qword ptr [rsp + 8], r9
  +0x04a2  89 54 24 14                       mov       dword ptr [rsp + 0x14], edx
  +0x04a6  e8 00 00 00 00                    call      <relocation> [+0x4a7 R_X86_64_PLT32 fib_result_prefsrc-4]
  +0x04ab  44 8b 44 24 04                    mov       r8d, dword ptr [rsp + 4]
  +0x04b0  4c 8b 4c 24 08                    mov       r9, qword ptr [rsp + 8]
  +0x04b5  41 89 47 10                       mov       dword ptr [r15 + 0x10], eax
  +0x04b9  8b 54 24 14                       mov       edx, dword ptr [rsp + 0x14]
  +0x04bd  e9 14 fe ff ff                    jmp       +0x02d6
  +0x04c2  41 b8 07 00 00 00                 mov       r8d, 7
  +0x04c8  e9 c5 fb ff ff                    jmp       +0x0092
  +0x04cd  80 7a 66 00                       cmp       byte ptr [rdx + 0x66], 0
  +0x04d1  0f 84 be fd ff ff                 je        +0x0295
  +0x04d7  48 8b 82 80 00 00 00              mov       rax, qword ptr [rdx + 0x80]
  +0x04de  80 78 0a 00                       cmp       byte ptr [rax + 0xa], 0
  +0x04e2  0f 84 ad fd ff ff                 je        +0x0295
  +0x04e8  0f b7 40 08                       movzx     eax, word ptr [rax + 8]
  +0x04ec  e9 9b fd ff ff                    jmp       +0x028c
  +0x04f1  41 c6 07 0a                       mov       byte ptr [r15], 0xa
  +0x04f5  49 8b 49 18                       mov       rcx, qword ptr [r9 + 0x18]
  +0x04f9  49 8b 59 20                       mov       rbx, qword ptr [r9 + 0x20]
  +0x04fd  49 89 4f 20                       mov       qword ptr [r15 + 0x20], rcx
  +0x0501  49 89 5f 28                       mov       qword ptr [r15 + 0x28], rbx
  +0x0505  e9 e9 fd ff ff                    jmp       +0x02f3
  +0x050a  4c 8b 1d 00 00 00 00              mov       r11, qword ptr [rip] [+0x50d R_X86_64_PC32 nd_tbl+580]
  +0x0511  45 8b 57 24                       mov       r10d, dword ptr [r15 + 0x24]
  +0x0515  45 8b 4f 2c                       mov       r9d, dword ptr [r15 + 0x2c]
  +0x0519  41 8b 7f 28                       mov       edi, dword ptr [r15 + 0x28]
  +0x051d  41 8b 43 10                       mov       eax, dword ptr [r11 + 0x10]
  +0x0521  41 8b 4b 18                       mov       ecx, dword ptr [r11 + 0x18]
  +0x0525  41 8b 77 20                       mov       esi, dword ptr [r15 + 0x20]
  +0x0529  41 0f af c9                       imul      ecx, r9d
  +0x052d  41 0f af c2                       imul      eax, r10d
  +0x0531  01 c8                             add       eax, ecx
  +0x0533  41 8b 4b 14                       mov       ecx, dword ptr [r11 + 0x14]
  +0x0537  0f af cf                          imul      ecx, edi
  +0x053a  01 c8                             add       eax, ecx
  +0x053c  4c 89 f1                          mov       rcx, r14
  +0x053f  48 c1 e9 20                       shr       rcx, 0x20
  +0x0543  4c 31 f1                          xor       rcx, r14
  +0x0546  31 f1                             xor       ecx, esi
  +0x0548  41 0f af 4b 0c                    imul      ecx, dword ptr [r11 + 0xc]
  +0x054d  01 c8                             add       eax, ecx
  +0x054f  b9 20 00 00 00                    mov       ecx, 0x20
  +0x0554  41 2b 4b 08                       sub       ecx, dword ptr [r11 + 8]
  +0x0558  d3 e8                             shr       eax, cl
  +0x055a  49 8b 0b                          mov       rcx, qword ptr [r11]
  +0x055d  48 8d 04 c1                       lea       rax, [rcx + rax*8]
  +0x0561  0f 1f 40 00                       nop       dword ptr [rax]
  +0x0565  66 66 2e 0f 1f 84 00 00 00 00 00  nop       word ptr cs:[rax + rax]
  +0x0570  48 8b 00                          mov       rax, qword ptr [rax]
  +0x0573  48 85 c0                          test      rax, rax
  +0x0576  0f 84 46 ff ff ff                 je        +0x04c2
  +0x057c  4c 3b b0 80 01 00 00              cmp       r14, qword ptr [rax + 0x180]
  +0x0583  75 eb                             jne       +0x0570
  +0x0585  8b 88 88 01 00 00                 mov       ecx, dword ptr [rax + 0x188]
  +0x058b  44 8b 98 8c 01 00 00              mov       r11d, dword ptr [rax + 0x18c]
  +0x0592  31 f1                             xor       ecx, esi
  +0x0594  45 31 d3                          xor       r11d, r10d
  +0x0597  44 09 d9                          or        ecx, r11d
  +0x059a  44 8b 98 90 01 00 00              mov       r11d, dword ptr [rax + 0x190]
  +0x05a1  41 31 fb                          xor       r11d, edi
  +0x05a4  44 09 d9                          or        ecx, r11d
  +0x05a7  44 8b 98 94 01 00 00              mov       r11d, dword ptr [rax + 0x194]
  +0x05ae  45 31 cb                          xor       r11d, r9d
  +0x05b1  44 09 d9                          or        ecx, r11d
  +0x05b4  75 ba                             jne       +0x0570
  +0x05b6  e9 b6 fd ff ff                    jmp       +0x0371
  +0x05bb  e8 00 00 00 00                    call      <relocation> [+0x5bc R_X86_64_PLT32 __stack_chk_fail-4]

filter.o bpf_ipv6_fib_lookup (1374 bytes, .text+0x12ef0)
  +0x0000  55                                push      rbp
  +0x0001  48 89 e5                          mov       rbp, rsp
  +0x0004  41 57                             push      r15
  +0x0006  49 89 f7                          mov       r15, rsi
  +0x0009  41 56                             push      r14
  +0x000b  49 89 fe                          mov       r14, rdi
  +0x000e  41 55                             push      r13
  +0x0010  41 54                             push      r12
  +0x0012  41 89 d4                          mov       r12d, edx
  +0x0015  41 52                             push      r10
  +0x0017  53                                push      rbx
  +0x0018  48 8d 9d 70 ff ff ff              lea       rbx, [rbp - 0x90]
  +0x001f  48 89 df                          mov       rdi, rbx
  +0x0022  48 81 ec a0 00 00 00              sub       rsp, 0xa0
  +0x0029  89 8d 4c ff ff ff                 mov       dword ptr [rbp - 0xb4], ecx
  +0x002f  b9 0b 00 00 00                    mov       ecx, 0xb
  +0x0034  65 48 8b 05 00 00 00 00           mov       rax, qword ptr gs:[rip] [+0x38 R_X86_64_PC32 __ref_stack_chk_guard-4]
  +0x003c  48 89 45 c8                       mov       qword ptr [rbp - 0x38], rax
  +0x0040  31 c0                             xor       eax, eax
  +0x0042  48 c7 85 50 ff ff ff 00 00 00 00  mov       qword ptr [rbp - 0xb0], 0
  +0x004d  48 c7 85 58 ff ff ff 00 00 00 00  mov       qword ptr [rbp - 0xa8], 0
  +0x0058  48 c7 85 60 ff ff ff 00 00 00 00  mov       qword ptr [rbp - 0xa0], 0
  +0x0063  48 c7 85 68 ff ff ff 00 00 00 00  mov       qword ptr [rbp - 0x98], 0
  +0x006e  f3 48 ab                          rep stosq qword ptr [rdi], rax
  +0x0071  48 8d 7e 20                       lea       rdi, [rsi + 0x20]
  +0x0075  e8 00 00 00 00                    call      <relocation> [+0x76 R_X86_64_PLT32 __ipv6_addr_type-4]
  +0x007a  a8 32                             test      al, 0x32
  +0x007c  0f 85 81 01 00 00                 jne       +0x0203
  +0x0082  49 8d 47 10                       lea       rax, [r15 + 0x10]
  +0x0086  48 89 c7                          mov       rdi, rax
  +0x0089  48 89 85 40 ff ff ff              mov       qword ptr [rbp - 0xc0], rax
  +0x0090  e8 00 00 00 00                    call      <relocation> [+0x91 R_X86_64_PLT32 __ipv6_addr_type-4]
  +0x0095  83 e0 32                          and       eax, 0x32
  +0x0098  89 85 48 ff ff ff                 mov       dword ptr [rbp - 0xb8], eax
  +0x009e  0f 85 5f 01 00 00                 jne       +0x0203
  +0x00a4  41 8b 77 08                       mov       esi, dword ptr [r15 + 8]
  +0x00a8  4c 89 f7                          mov       rdi, r14
  +0x00ab  e8 00 00 00 00                    call      <relocation> [+0xac R_X86_64_PLT32 dev_get_by_index_rcu-4]
  +0x00b0  48 85 c0                          test      rax, rax
  +0x00b3  0f 84 22 02 00 00                 je        +0x02db
  +0x00b9  44 89 e2                          mov       edx, r12d
  +0x00bc  81 e2 80 00 00 00                 and       edx, 0x80
  +0x00c2  89 95 3c ff ff ff                 mov       dword ptr [rbp - 0xc4], edx
  +0x00c8  0f 85 3d 01 00 00                 jne       +0x020b
  +0x00ce  48 8b 90 b8 00 00 00              mov       rdx, qword ptr [rax + 0xb8]
  +0x00d5  48 85 d2                          test      rdx, rdx
  +0x00d8  0f 84 08 02 00 00                 je        +0x02e6
  +0x00de  8b 92 ac 02 00 00                 mov       edx, dword ptr [rdx + 0x2ac]
  +0x00e4  85 d2                             test      edx, edx
  +0x00e6  0f 84 fa 01 00 00                 je        +0x02e6
  +0x00ec  41 f6 c4 02                       test      r12b, 2
  +0x00f0  0f 84 a6 01 00 00                 je        +0x029c
  +0x00f6  45 8b 57 08                       mov       r10d, dword ptr [r15 + 8]
  +0x00fa  ba 01 00 00 00                    mov       edx, 1
  +0x00ff  44 89 d0                          mov       eax, r10d
  +0x0102  89 85 70 ff ff ff                 mov       dword ptr [rbp - 0x90], eax
  +0x0108  41 8b 47 0c                       mov       eax, dword ptr [r15 + 0xc]
  +0x010c  89 95 74 ff ff ff                 mov       dword ptr [rbp - 0x8c], edx
  +0x0112  89 45 b8                          mov       dword ptr [rbp - 0x48], eax
  +0x0115  c7 45 c0 00 00 00 00              mov       dword ptr [rbp - 0x40], 0
  +0x011c  49 8b 57 28                       mov       rdx, qword ptr [r15 + 0x28]
  +0x0120  c6 45 81 00                       mov       byte ptr [rbp - 0x7f], 0
  +0x0124  c6 45 83 00                       mov       byte ptr [rbp - 0x7d], 0
  +0x0128  41 0f b6 47 01                    movzx     eax, byte ptr [r15 + 1]
  +0x012d  88 45 82                          mov       byte ptr [rbp - 0x7e], al
  +0x0130  49 8b 47 20                       mov       rax, qword ptr [r15 + 0x20]
  +0x0134  48 89 55 a0                       mov       qword ptr [rbp - 0x60], rdx
  +0x0138  48 89 45 98                       mov       qword ptr [rbp - 0x68], rax
  +0x013c  49 8b 47 10                       mov       rax, qword ptr [r15 + 0x10]
  +0x0140  49 8b 57 18                       mov       rdx, qword ptr [r15 + 0x18]
  +0x0144  48 89 45 a8                       mov       qword ptr [rbp - 0x58], rax
  +0x0148  48 89 55 b0                       mov       qword ptr [rbp - 0x50], rdx
  +0x014c  41 0f b7 47 02                    movzx     eax, word ptr [r15 + 2]
  +0x0151  66 89 45 be                       mov       word ptr [rbp - 0x42], ax
  +0x0155  41 0f b7 47 04                    movzx     eax, word ptr [r15 + 4]
  +0x015a  66 89 45 bc                       mov       word ptr [rbp - 0x44], ax
  +0x015e  41 f6 c4 01                       test      r12b, 1
  +0x0162  0f 84 e4 00 00 00                 je        +0x024c
  +0x0168  be fe 00 00 00                    mov       esi, 0xfe
  +0x016d  41 f6 c4 08                       test      r12b, 8
  +0x0171  0f 85 40 01 00 00                 jne       +0x02b7
  +0x0177  4c 89 f7                          mov       rdi, r14
  +0x017a  44 89 95 38 ff ff ff              mov       dword ptr [rbp - 0xc8], r10d
  +0x0181  e8 00 00 00 00                    call      <relocation> [+0x182 R_X86_64_PLT32 fib6_get_table-4]
  +0x0186  48 85 c0                          test      rax, rax
  +0x0189  74 78                             je        +0x0203
  +0x018b  48 8d b5 50 ff ff ff              lea       rsi, [rbp - 0xb0]
  +0x0192  44 8b 8d 48 ff ff ff              mov       r9d, dword ptr [rbp - 0xb8]
  +0x0199  48 89 d9                          mov       rcx, rbx
  +0x019c  4c 89 f7                          mov       rdi, r14
  +0x019f  8b 95 38 ff ff ff                 mov       edx, dword ptr [rbp - 0xc8]
  +0x01a5  48 89 b5 30 ff ff ff              mov       qword ptr [rbp - 0xd0], rsi
  +0x01ac  49 89 f0                          mov       r8, rsi
  +0x01af  48 89 c6                          mov       rsi, rax
  +0x01b2  e8 00 00 00 00                    call      <relocation> [+0x1b3 R_X86_64_PLT32 fib6_table_lookup-4]
  +0x01b7  41 89 c2                          mov       r10d, eax
  +0x01ba  45 85 d2                          test      r10d, r10d
  +0x01bd  75 44                             jne       +0x0203
  +0x01bf  48 8b 85 58 ff ff ff              mov       rax, qword ptr [rbp - 0xa8]
  +0x01c6  48 3d 00 f0 ff ff                 cmp       rax, -0x1000
  +0x01cc  77 35                             ja        +0x0203
  +0x01ce  48 85 c0                          test      rax, rax
  +0x01d1  74 30                             je        +0x0203
  +0x01d3  49 3b 86 58 09 00 00              cmp       rax, qword ptr [r14 + 0x958]
  +0x01da  74 27                             je        +0x0203
  +0x01dc  0f b6 85 64 ff ff ff              movzx     eax, byte ptr [rbp - 0x9c]
  +0x01e3  3c 07                             cmp       al, 7
  +0x01e5  0f 84 c3 02 00 00                 je        +0x04ae
  +0x01eb  0f 87 d7 00 00 00                 ja        +0x02c8
  +0x01f1  3c 01                             cmp       al, 1
  +0x01f3  0f 84 f8 00 00 00                 je        +0x02f1
  +0x01f9  41 ba 01 00 00 00                 mov       r10d, 1
  +0x01ff  3c 06                             cmp       al, 6
  +0x0201  74 1f                             je        +0x0222
  +0x0203  41 ba 04 00 00 00                 mov       r10d, 4
  +0x0209  eb 17                             jmp       +0x0222
  +0x020b  41 0f b7 47 30                    movzx     eax, word ptr [r15 + 0x30]
  +0x0210  66 3d 81 00                       cmp       ax, 0x81
  +0x0214  74 ed                             je        +0x0203
  +0x0216  41 ba ea ff ff ff                 mov       r10d, 0xffffffea
  +0x021c  66 3d 88 a8                       cmp       ax, 0xa888
  +0x0220  74 e1                             je        +0x0203
  +0x0222  48 8b 45 c8                       mov       rax, qword ptr [rbp - 0x38]
  +0x0226  65 48 2b 05 00 00 00 00           sub       rax, qword ptr gs:[rip] [+0x22a R_X86_64_PC32 __ref_stack_chk_guard-4]
  +0x022e  0f 85 25 03 00 00                 jne       +0x0559
  +0x0234  48 8d 65 d0                       lea       rsp, [rbp - 0x30]
  +0x0238  44 89 d0                          mov       eax, r10d
  +0x023b  5b                                pop       rbx
  +0x023c  41 5a                             pop       r10
  +0x023e  41 5c                             pop       r12
  +0x0240  41 5d                             pop       r13
  +0x0242  41 5e                             pop       r14
  +0x0244  41 5f                             pop       r15
  +0x0246  5d                                pop       rbp
  +0x0247  e9 00 00 00 00                    jmp       <relocation> [+0x248 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x024c  44 89 e0                          mov       eax, r12d
  +0x024f  83 e0 20                          and       eax, 0x20
  +0x0252  74 04                             je        +0x0258
  +0x0254  41 8b 47 34                       mov       eax, dword ptr [r15 + 0x34]
  +0x0258  89 85 7c ff ff ff                 mov       dword ptr [rbp - 0x84], eax
  +0x025e  44 89 d6                          mov       esi, r10d
  +0x0261  48 89 da                          mov       rdx, rbx
  +0x0264  4c 89 f7                          mov       rdi, r14
  +0x0267  48 8d 85 50 ff ff ff              lea       rax, [rbp - 0xb0]
  +0x026e  44 8b 85 48 ff ff ff              mov       r8d, dword ptr [rbp - 0xb8]
  +0x0275  48 c7 45 90 00 00 00 00           mov       qword ptr [rbp - 0x70], 0
  +0x027d  48 89 c1                          mov       rcx, rax
  +0x0280  48 c7 45 84 00 00 00 00           mov       qword ptr [rbp - 0x7c], 0
  +0x0288  48 89 85 30 ff ff ff              mov       qword ptr [rbp - 0xd0], rax
  +0x028f  e8 00 00 00 00                    call      <relocation> [+0x290 R_X86_64_PLT32 fib6_lookup-4]
  +0x0294  41 89 c2                          mov       r10d, eax
  +0x0297  e9 1e ff ff ff                    jmp       +0x01ba
  +0x029c  44 8b 90 d8 00 00 00              mov       r10d, dword ptr [rax + 0xd8]
  +0x02a3  31 c0                             xor       eax, eax
  +0x02a5  c7 85 48 ff ff ff 04 00 00 00     mov       dword ptr [rbp - 0xb8], 4
  +0x02af  44 89 d2                          mov       edx, r10d
  +0x02b2  e9 4b fe ff ff                    jmp       +0x0102
  +0x02b7  41 8b 77 30                       mov       esi, dword ptr [r15 + 0x30]
  +0x02bb  41 c7 47 30 00 00 00 00           mov       dword ptr [r15 + 0x30], 0
  +0x02c3  e9 af fe ff ff                    jmp       +0x0177
  +0x02c8  41 ba 03 00 00 00                 mov       r10d, 3
  +0x02ce  3c 08                             cmp       al, 8
  +0x02d0  0f 84 4c ff ff ff                 je        +0x0222
  +0x02d6  e9 28 ff ff ff                    jmp       +0x0203
  +0x02db  41 ba ed ff ff ff                 mov       r10d, 0xffffffed
  +0x02e1  e9 3c ff ff ff                    jmp       +0x0222
  +0x02e6  41 ba 05 00 00 00                 mov       r10d, 5
  +0x02ec  e9 31 ff ff ff                    jmp       +0x0222
  +0x02f1  8b 8d 70 ff ff ff                 mov       ecx, dword ptr [rbp - 0x90]
  +0x02f7  8b 85 48 ff ff ff                 mov       eax, dword ptr [rbp - 0xb8]
  +0x02fd  48 89 da                          mov       rdx, rbx
  +0x0300  4c 89 f7                          mov       rdi, r14
  +0x0303  44 89 95 38 ff ff ff              mov       dword ptr [rbp - 0xc8], r10d
  +0x030a  41 b9 00 00 00 00                 mov       r9d, 0
  +0x0310  85 c9                             test      ecx, ecx
  +0x0312  50                                push      rax
  +0x0313  48 8b b5 30 ff ff ff              mov       rsi, qword ptr [rbp - 0xd0]
  +0x031a  41 0f 95 c0                       setne     r8b
  +0x031e  45 0f b6 c0                       movzx     r8d, r8b
  +0x0322  e8 00 00 00 00                    call      <relocation> [+0x323 R_X86_64_PLT32 fib6_select_path-4]
  +0x0327  80 bd 4c ff ff ff 00              cmp       byte ptr [rbp - 0xb4], 0
  +0x032e  44 8b 95 38 ff ff ff              mov       r10d, dword ptr [rbp - 0xc8]
  +0x0335  59                                pop       rcx
  +0x0336  0f 85 88 01 00 00                 jne       +0x04c4
  +0x033c  48 8b 85 50 ff ff ff              mov       rax, qword ptr [rbp - 0xb0]
  +0x0343  48 83 78 10 00                    cmp       qword ptr [rax + 0x10], 0
  +0x0348  0f 85 6b 01 00 00                 jne       +0x04b9
  +0x034e  80 78 0e 00                       cmp       byte ptr [rax + 0xe], 0
  +0x0352  74 10                             je        +0x0364
  +0x0354  48 8b 48 18                       mov       rcx, qword ptr [rax + 0x18]
  +0x0358  48 8b 58 20                       mov       rbx, qword ptr [rax + 0x20]
  +0x035c  49 89 4f 20                       mov       qword ptr [r15 + 0x20], rcx
  +0x0360  49 89 5f 28                       mov       qword ptr [r15 + 0x28], rbx
  +0x0364  48 8b 18                          mov       rbx, qword ptr [rax]
  +0x0367  48 8b 85 58 ff ff ff              mov       rax, qword ptr [rbp - 0xa8]
  +0x036e  8b 90 90 00 00 00                 mov       edx, dword ptr [rax + 0x90]
  +0x0374  41 89 57 0c                       mov       dword ptr [r15 + 0xc], edx
  +0x0378  8b 93 d8 00 00 00                 mov       edx, dword ptr [rbx + 0xd8]
  +0x037e  41 89 57 08                       mov       dword ptr [r15 + 8], edx
  +0x0382  41 f6 c4 10                       test      r12b, 0x10
  +0x0386  74 21                             je        +0x03a9
  +0x0388  8b 90 8c 00 00 00                 mov       edx, dword ptr [rax + 0x8c]
  +0x038e  85 d2                             test      edx, edx
  +0x0390  0f 84 8a 01 00 00                 je        +0x0520
  +0x0396  48 8b 90 84 00 00 00              mov       rdx, qword ptr [rax + 0x84]
  +0x039d  48 8b 40 7c                       mov       rax, qword ptr [rax + 0x7c]
  +0x03a1  49 89 57 18                       mov       qword ptr [r15 + 0x18], rdx
  +0x03a5  49 89 47 10                       mov       qword ptr [r15 + 0x10], rax
  +0x03a9  41 83 e4 04                       and       r12d, 4
  +0x03ad  0f 85 db 00 00 00                 jne       +0x048e
  +0x03b3  48 8b 15 00 00 00 00              mov       rdx, qword ptr [rip] [+0x3b6 R_X86_64_PC32 nd_tbl+580]
  +0x03ba  45 8b 4f 24                       mov       r9d, dword ptr [r15 + 0x24]
  +0x03be  48 89 d9                          mov       rcx, rbx
  +0x03c1  45 8b 47 2c                       mov       r8d, dword ptr [r15 + 0x2c]
  +0x03c5  41 8b 7f 28                       mov       edi, dword ptr [r15 + 0x28]
  +0x03c9  48 c1 e9 20                       shr       rcx, 0x20
  +0x03cd  8b 42 10                          mov       eax, dword ptr [rdx + 0x10]
  +0x03d0  44 8b 5a 18                       mov       r11d, dword ptr [rdx + 0x18]
  +0x03d4  48 31 d9                          xor       rcx, rbx
  +0x03d7  41 8b 77 20                       mov       esi, dword ptr [r15 + 0x20]
  +0x03db  45 0f af d8                       imul      r11d, r8d
  +0x03df  41 0f af c1                       imul      eax, r9d
  +0x03e3  31 f1                             xor       ecx, esi
  +0x03e5  0f af 4a 0c                       imul      ecx, dword ptr [rdx + 0xc]
  +0x03e9  44 01 d8                          add       eax, r11d
  +0x03ec  44 8b 5a 14                       mov       r11d, dword ptr [rdx + 0x14]
  +0x03f0  44 0f af df                       imul      r11d, edi
  +0x03f4  44 01 d8                          add       eax, r11d
  +0x03f7  01 c8                             add       eax, ecx
  +0x03f9  b9 20 00 00 00                    mov       ecx, 0x20
  +0x03fe  2b 4a 08                          sub       ecx, dword ptr [rdx + 8]
  +0x0401  48 8b 12                          mov       rdx, qword ptr [rdx]
  +0x0404  d3 e8                             shr       eax, cl
  +0x0406  48 8d 04 c2                       lea       rax, [rdx + rax*8]
  +0x040a  66 0f 1f 44 00 00                 nop       word ptr [rax + rax]
  +0x0410  48 8b 00                          mov       rax, qword ptr [rax]
  +0x0413  48 85 c0                          test      rax, rax
  +0x0416  0f 84 f9 00 00 00                 je        +0x0515
  +0x041c  48 3b 98 80 01 00 00              cmp       rbx, qword ptr [rax + 0x180]
  +0x0423  75 eb                             jne       +0x0410
  +0x0425  8b 90 88 01 00 00                 mov       edx, dword ptr [rax + 0x188]
  +0x042b  8b 88 8c 01 00 00                 mov       ecx, dword ptr [rax + 0x18c]
  +0x0431  31 f2                             xor       edx, esi
  +0x0433  44 31 c9                          xor       ecx, r9d
  +0x0436  09 ca                             or        edx, ecx
  +0x0438  8b 88 90 01 00 00                 mov       ecx, dword ptr [rax + 0x190]
  +0x043e  31 f9                             xor       ecx, edi
  +0x0440  09 ca                             or        edx, ecx
  +0x0442  8b 88 94 01 00 00                 mov       ecx, dword ptr [rax + 0x194]
  +0x0448  44 31 c1                          xor       ecx, r8d
  +0x044b  09 ca                             or        edx, ecx
  +0x044d  75 c1                             jne       +0x0410
  +0x044f  0f b6 90 9c 00 00 00              movzx     edx, byte ptr [rax + 0x9c]
  +0x0456  81 e2 de 00 00 00                 and       edx, 0xde
  +0x045c  0f 84 b3 00 00 00                 je        +0x0515
  +0x0462  8b 90 b0 00 00 00                 mov       edx, dword ptr [rax + 0xb0]
  +0x0468  41 89 57 3a                       mov       dword ptr [r15 + 0x3a], edx
  +0x046c  0f b7 80 b4 00 00 00              movzx     eax, word ptr [rax + 0xb4]
  +0x0473  66 41 89 47 3e                    mov       word ptr [r15 + 0x3e], ax
  +0x0478  48 8b 83 38 04 00 00              mov       rax, qword ptr [rbx + 0x438]
  +0x047f  8b 10                             mov       edx, dword ptr [rax]
  +0x0481  41 89 57 34                       mov       dword ptr [r15 + 0x34], edx
  +0x0485  0f b7 40 04                       movzx     eax, word ptr [rax + 4]
  +0x0489  66 41 89 47 38                    mov       word ptr [r15 + 0x38], ax
  +0x048e  8b 85 3c ff ff ff                 mov       eax, dword ptr [rbp - 0xc4]
  +0x0494  41 c7 47 30 00 00 00 00           mov       dword ptr [r15 + 0x30], 0
  +0x049c  85 c0                             test      eax, eax
  +0x049e  0f 84 7e fd ff ff                 je        +0x0222
  +0x04a4  66 41 89 47 06                    mov       word ptr [r15 + 6], ax
  +0x04a9  e9 74 fd ff ff                    jmp       +0x0222
  +0x04ae  41 ba 02 00 00 00                 mov       r10d, 2
  +0x04b4  e9 69 fd ff ff                    jmp       +0x0222
  +0x04b9  41 ba 06 00 00 00                 mov       r10d, 6
  +0x04bf  e9 5e fd ff ff                    jmp       +0x0222
  +0x04c4  48 8b 95 40 ff ff ff              mov       rdx, qword ptr [rbp - 0xc0]
  +0x04cb  48 8b bd 30 ff ff ff              mov       rdi, qword ptr [rbp - 0xd0]
  +0x04d2  49 8d 77 20                       lea       rsi, [r15 + 0x20]
  +0x04d6  44 89 95 4c ff ff ff              mov       dword ptr [rbp - 0xb4], r10d
  +0x04dd  e8 00 00 00 00                    call      <relocation> [+0x4de R_X86_64_PLT32 ip6_mtu_from_fib6-4]
  +0x04e2  44 8b 95 4c ff ff ff              mov       r10d, dword ptr [rbp - 0xb4]
  +0x04e9  89 c3                             mov       ebx, eax
  +0x04eb  89 85 3c ff ff ff                 mov       dword ptr [rbp - 0xc4], eax
  +0x04f1  41 0f b7 47 06                    movzx     eax, word ptr [r15 + 6]
  +0x04f6  39 c3                             cmp       ebx, eax
  +0x04f8  0f 83 3e fe ff ff                 jae       +0x033c
  +0x04fe  0f b7 85 3c ff ff ff              movzx     eax, word ptr [rbp - 0xc4]
  +0x0505  41 ba 08 00 00 00                 mov       r10d, 8
  +0x050b  66 41 89 47 06                    mov       word ptr [r15 + 6], ax
  +0x0510  e9 0d fd ff ff                    jmp       +0x0222
  +0x0515  41 ba 07 00 00 00                 mov       r10d, 7
  +0x051b  e9 02 fd ff ff                    jmp       +0x0222
  +0x0520  4c 8b 85 40 ff ff ff              mov       r8, qword ptr [rbp - 0xc0]
  +0x0527  31 c9                             xor       ecx, ecx
  +0x0529  48 8d 55 98                       lea       rdx, [rbp - 0x68]
  +0x052d  48 89 de                          mov       rsi, rbx
  +0x0530  4c 89 f7                          mov       rdi, r14
  +0x0533  44 89 95 4c ff ff ff              mov       dword ptr [rbp - 0xb4], r10d
  +0x053a  e8 00 00 00 00                    call      <relocation> [+0x53b R_X86_64_PLT32 ipv6_dev_get_saddr-4]
  +0x053f  44 8b 95 4c ff ff ff              mov       r10d, dword ptr [rbp - 0xb4]
  +0x0546  85 c0                             test      eax, eax
  +0x0548  0f 84 5b fe ff ff                 je        +0x03a9
  +0x054e  41 ba 09 00 00 00                 mov       r10d, 9
  +0x0554  e9 c9 fc ff ff                    jmp       +0x0222
  +0x0559  e8 00 00 00 00                    call      <relocation> [+0x55a R_X86_64_PLT32 __stack_chk_fail-4]

filter.o bpf_xdp_fib_lookup (145 bytes, .text+0x13b40)
  +0x0000  f3 0f 1e fa                       endbr64
  +0x0004  41 89 c8                          mov       r8d, ecx
  +0x0007  81 f9 ff 00 00 00                 cmp       ecx, 0xff
  +0x000d  77 32                             ja        +0x0041
  +0x000f  83 fa 3f                          cmp       edx, 0x3f
  +0x0012  76 2d                             jbe       +0x0041
  +0x0014  f6 c1 80                          test      cl, 0x80
  +0x0017  75 17                             jne       +0x0030
  +0x0019  0f b6 06                          movzx     eax, byte ptr [rsi]
  +0x001c  3c 02                             cmp       al, 2
  +0x001e  74 4f                             je        +0x006f
  +0x0020  3c 0a                             cmp       al, 0xa
  +0x0022  74 29                             je        +0x004d
  +0x0024  48 c7 c0 9f ff ff ff              mov       rax, 0xffffffffffffff9f
  +0x002b  e9 00 00 00 00                    jmp       <relocation> [+0x2c R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0030  83 e1 0a                          and       ecx, 0xa
  +0x0033  48 c7 c0 ea ff ff ff              mov       rax, 0xffffffffffffffea
  +0x003a  74 dd                             je        +0x0019
  +0x003c  e9 00 00 00 00                    jmp       <relocation> [+0x3d R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0041  48 c7 c0 ea ff ff ff              mov       rax, 0xffffffffffffffea
  +0x0048  e9 00 00 00 00                    jmp       <relocation> [+0x49 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x004d  48 8b 47 20                       mov       rax, qword ptr [rdi + 0x20]
  +0x0051  b9 01 00 00 00                    mov       ecx, 1
  +0x0056  44 89 c2                          mov       edx, r8d
  +0x0059  48 8b 00                          mov       rax, qword ptr [rax]
  +0x005c  48 8b b8 00 01 00 00              mov       rdi, qword ptr [rax + 0x100]
  +0x0063  e8 48 f3 ff ff                    call      <bpf_ipv6_fib_lookup>
  +0x0068  48 98                             cdqe
  +0x006a  e9 00 00 00 00                    jmp       <relocation> [+0x6b R_X86_64_PLT32 __x86_return_thunk-4]
  +0x006f  48 8b 47 20                       mov       rax, qword ptr [rdi + 0x20]
  +0x0073  b9 01 00 00 00                    mov       ecx, 1
  +0x0078  44 89 c2                          mov       edx, r8d
  +0x007b  48 8b 00                          mov       rax, qword ptr [rax]
  +0x007e  48 8b b8 00 01 00 00              mov       rdi, qword ptr [rax + 0x100]
  +0x0085  e8 a6 f9 ff ff                    call      <bpf_ipv4_fib_lookup>
  +0x008a  48 98                             cdqe
  +0x008c  e9 00 00 00 00                    jmp       <relocation> [+0x8d R_X86_64_PLT32 __x86_return_thunk-4]
