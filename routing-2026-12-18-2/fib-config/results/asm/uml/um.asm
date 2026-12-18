routebench.o run_ipset (290 bytes, .text+0x50)
  +0x0000  f3 0f 1e fa                       endbr64
  +0x0004  41 57                             push      r15
  +0x0006  31 c0                             xor       eax, eax
  +0x0008  41 89 f7                          mov       r15d, esi
  +0x000b  48 be 00 00 00 00 00 00 00 00     movabs    rsi, 0 [+0xd R_X86_64_64 init_net+0]
  +0x0015  41 56                             push      r14
  +0x0017  49 89 fe                          mov       r14, rdi
  +0x001a  41 55                             push      r13
  +0x001c  41 54                             push      r12
  +0x001e  55                                push      rbp
  +0x001f  48 89 cd                          mov       rbp, rcx
  +0x0022  b9 06 00 00 00                    mov       ecx, 6
  +0x0027  53                                push      rbx
  +0x0028  48 81 ec a8 00 00 00              sub       rsp, 0xa8
  +0x002f  4c 8b a5 b8 00 00 00              mov       r12, qword ptr [rbp + 0xb8]
  +0x0036  44 0f b7 ad a8 00 00 00           movzx     r13d, word ptr [rbp + 0xa8]
  +0x003e  48 8d 7c 24 38                    lea       rdi, [rsp + 0x38]
  +0x0043  89 54 24 04                       mov       dword ptr [rsp + 4], edx
  +0x0047  48 8d 54 24 38                    lea       rdx, [rsp + 0x38]
  +0x004c  f3 48 ab                          rep stosq qword ptr [rdi], rax
  +0x004f  48 8d 7c 24 68                    lea       rdi, [rsp + 0x68]
  +0x0054  b9 07 00 00 00                    mov       ecx, 7
  +0x0059  c6 44 24 39 02                    mov       byte ptr [rsp + 0x39], 2
  +0x005e  f3 48 ab                          rep stosq qword ptr [rdi], rax
  +0x0061  48 89 74 24 58                    mov       qword ptr [rsp + 0x58], rsi
  +0x0066  48 b8 02 01 02 00 00 01 00 00     movabs    rax, 0x10000020102
  +0x0070  48 89 44 24 68                    mov       qword ptr [rsp + 0x68], rax
  +0x0075  48 b8 00 00 00 00 00 00 00 00     movabs    rax, 0 [+0x77 R_X86_64_64 ktime_get+0]
  +0x007f  48 c7 44 24 18 00 00 00 00        mov       qword ptr [rsp + 0x18], 0
  +0x0088  48 c7 44 24 20 00 00 00 00        mov       qword ptr [rsp + 0x20], 0
  +0x0091  48 c7 44 24 30 00 00 00 00        mov       qword ptr [rsp + 0x30], 0
  +0x009a  48 89 54 24 28                    mov       qword ptr [rsp + 0x28], rdx
  +0x009f  c7 84 24 98 00 00 00 ff ff ff ff  mov       dword ptr [rsp + 0x98], 0xffffffff
  +0x00aa  ff d0                             call      rax
  +0x00ac  48 89 44 24 08                    mov       qword ptr [rsp + 8], rax
  +0x00b1  45 85 ff                          test      r15d, r15d
  +0x00b4  74 49                             je        +0x00ff
  +0x00b6  4d 01 ec                          add       r12, r13
  +0x00b9  4f 8d 3c be                       lea       r15, [r14 + r15*4]
  +0x00bd  45 31 ed                          xor       r13d, r13d
  +0x00c0  41 8b 06                          mov       eax, dword ptr [r14]
  +0x00c3  8b 7c 24 04                       mov       edi, dword ptr [rsp + 4]
  +0x00c7  48 8d 4c 24 68                    lea       rcx, [rsp + 0x68]
  +0x00cc  48 89 ee                          mov       rsi, rbp
  +0x00cf  48 8d 54 24 18                    lea       rdx, [rsp + 0x18]
  +0x00d4  41 89 44 24 0c                    mov       dword ptr [r12 + 0xc], eax
  +0x00d9  48 b8 00 00 00 00 00 00 00 00     movabs    rax, 0 [+0xdb R_X86_64_64 ip_set_test+0]
  +0x00e3  ff d0                             call      rax
  +0x00e5  85 c0                             test      eax, eax
  +0x00e7  44 89 e8                          mov       eax, r13d
  +0x00ea  0f 45 44 24 70                    cmovne    eax, dword ptr [rsp + 0x70]
  +0x00ef  49 83 c6 04                       add       r14, 4
  +0x00f3  41 89 86 fc 3f 00 00              mov       dword ptr [r14 + 0x3ffc], eax
  +0x00fa  4d 39 fe                          cmp       r14, r15
  +0x00fd  75 c1                             jne       +0x00c0
  +0x00ff  48 b8 00 00 00 00 00 00 00 00     movabs    rax, 0 [+0x101 R_X86_64_64 ktime_get+0]
  +0x0109  ff d0                             call      rax
  +0x010b  48 2b 44 24 08                    sub       rax, qword ptr [rsp + 8]
  +0x0110  48 81 c4 a8 00 00 00              add       rsp, 0xa8
  +0x0117  5b                                pop       rbx
  +0x0118  5d                                pop       rbp
  +0x0119  41 5c                             pop       r12
  +0x011b  41 5d                             pop       r13
  +0x011d  41 5e                             pop       r14
  +0x011f  41 5f                             pop       r15
  +0x0121  c3                                ret

ip_set_core.o ip_set_test (303 bytes, .text+0xb70)
  +0x0000  f3 0f 1e fa                       endbr64
  +0x0004  53                                push      rbx
  +0x0005  49 89 c8                          mov       r8, rcx
  +0x0008  48 83 ec 20                       sub       rsp, 0x20
  +0x000c  48 8b 42 10                       mov       rax, qword ptr [rdx + 0x10]
  +0x0010  48 8b 48 20                       mov       rcx, qword ptr [rax + 0x20]
  +0x0014  a1 00 00 00 00 00 00 00 00        movabs    eax, dword ptr [0] [+0x15 R_X86_64_64 .bss+4]
  +0x001d  48 8b 89 c8 09 00 00              mov       rcx, qword ptr [rcx + 0x9c8]
  +0x0024  89 c0                             mov       eax, eax
  +0x0026  48 8b 04 c1                       mov       rax, qword ptr [rcx + rax*8]
  +0x002a  48 8b 00                          mov       rax, qword ptr [rax]
  +0x002d  0f b7 ff                          movzx     edi, di
  +0x0030  48 8b 1c f8                       mov       rbx, qword ptr [rax + rdi*8]
  +0x0034  48 85 db                          test      rbx, rbx
  +0x0037  0f 84 00 00 00 00                 je        <relocation> [+0x39 R_X86_64_PC32 .text.unlikely+483]
  +0x003d  48 8b 4b 60                       mov       rcx, qword ptr [rbx + 0x60]
  +0x0041  31 c0                             xor       eax, eax
  +0x0043  0f b6 79 31                       movzx     edi, byte ptr [rcx + 0x31]
  +0x0047  41 38 78 01                       cmp       byte ptr [r8 + 1], dil
  +0x004b  72 5c                             jb        +0x00a9
  +0x004d  0f b6 4b 70                       movzx     ecx, byte ptr [rbx + 0x70]
  +0x0051  41 38 08                          cmp       byte ptr [r8], cl
  +0x0054  74 04                             je        +0x005a
  +0x0056  84 c9                             test      cl, cl
  +0x0058  75 4f                             jne       +0x00a9
  +0x005a  48 8b 43 68                       mov       rax, qword ptr [rbx + 0x68]
  +0x005e  4c 89 44 24 18                    mov       qword ptr [rsp + 0x18], r8
  +0x0063  b9 02 00 00 00                    mov       ecx, 2
  +0x0068  48 89 df                          mov       rdi, rbx
  +0x006b  48 89 54 24 10                    mov       qword ptr [rsp + 0x10], rdx
  +0x0070  48 89 74 24 08                    mov       qword ptr [rsp + 8], rsi
  +0x0075  ff 10                             call      qword ptr [rax]
  +0x0077  48 8b 74 24 08                    mov       rsi, qword ptr [rsp + 8]
  +0x007c  48 8b 54 24 10                    mov       rdx, qword ptr [rsp + 0x10]
  +0x0081  83 f8 f5                          cmp       eax, -0xb
  +0x0084  4c 8b 44 24 18                    mov       r8, qword ptr [rsp + 0x18]
  +0x0089  89 c1                             mov       ecx, eax
  +0x008b  74 33                             je        +0x00c0
  +0x008d  41 f6 40 04 80                    test      byte ptr [r8 + 4], 0x80
  +0x0092  74 1c                             je        +0x00b0
  +0x0094  48 8b 43 60                       mov       rax, qword ptr [rbx + 0x60]
  +0x0098  f6 40 40 80                       test      byte ptr [rax + 0x40], 0x80
  +0x009c  74 12                             je        +0x00b0
  +0x009e  85 c9                             test      ecx, ecx
  +0x00a0  7f 7e                             jg        +0x0120
  +0x00a2  31 c0                             xor       eax, eax
  +0x00a4  83 f9 d9                          cmp       ecx, -0x27
  +0x00a7  74 77                             je        +0x0120
  +0x00a9  48 83 c4 20                       add       rsp, 0x20
  +0x00ad  5b                                pop       rbx
  +0x00ae  c3                                ret
  +0x00af  90                                nop
  +0x00b0  31 c0                             xor       eax, eax
  +0x00b2  85 c9                             test      ecx, ecx
  +0x00b4  0f 49 c1                          cmovns    eax, ecx
  +0x00b7  48 83 c4 20                       add       rsp, 0x20
  +0x00bb  5b                                pop       rbx
  +0x00bc  c3                                ret
  +0x00bd  0f 1f 00                          nop       dword ptr [rax]
  +0x00c0  48 8b 43 68                       mov       rax, qword ptr [rbx + 0x68]
  +0x00c4  80 78 70 00                       cmp       byte ptr [rax + 0x70], 0
  +0x00c8  75 1a                             jne       +0x00e4
  +0x00ca  48 a1 00 00 00 00 00 00 00 00     movabs    rax, qword ptr [0] [+0xcc R_X86_64_64 cpu_tasks+0]
  +0x00d4  8b 48 0c                          mov       ecx, dword ptr [rax + 0xc]
  +0x00d7  81 c1 00 02 00 00                 add       ecx, 0x200
  +0x00dd  89 48 0c                          mov       dword ptr [rax + 0xc], ecx
  +0x00e0  48 8b 43 68                       mov       rax, qword ptr [rbx + 0x68]
  +0x00e4  31 c9                             xor       ecx, ecx
  +0x00e6  48 89 df                          mov       rdi, rbx
  +0x00e9  ff 10                             call      qword ptr [rax]
  +0x00eb  48 8b 43 68                       mov       rax, qword ptr [rbx + 0x68]
  +0x00ef  80 78 70 00                       cmp       byte ptr [rax + 0x70], 0
  +0x00f3  74 0b                             je        +0x0100
  +0x00f5  b8 01 00 00 00                    mov       eax, 1
  +0x00fa  eb ad                             jmp       +0x00a9
  +0x00fc  0f 1f 40 00                       nop       dword ptr [rax]
  +0x0100  48 b8 00 00 00 00 00 00 00 00     movabs    rax, 0 [+0x102 R_X86_64_64 __local_bh_enable_ip+0]
  +0x010a  be 00 02 00 00                    mov       esi, 0x200
  +0x010f  48 8d 3d 00 00 00 00              lea       rdi, [rip]
  +0x0116  ff d0                             call      rax
  +0x0118  eb db                             jmp       +0x00f5
  +0x011a  66 0f 1f 44 00 00                 nop       word ptr [rax + rax]
  +0x0120  f7 d9                             neg       ecx
  +0x0122  b8 00 00 00 00                    mov       eax, 0
  +0x0127  0f 49 c1                          cmovns    eax, ecx
  +0x012a  e9 7a ff ff ff                    jmp       +0x00a9

ip_set_hash_net.o hash_net4_kadt (385 bytes, .text+0x40)
  +0x0000  f3 0f 1e fa                       endbr64
  +0x0004  41 55                             push      r13
  +0x0006  89 c9                             mov       ecx, ecx
  +0x0008  41 54                             push      r12
  +0x000a  49 89 cb                          mov       r11, rcx
  +0x000d  55                                push      rbp
  +0x000e  53                                push      rbx
  +0x000f  48 89 fb                          mov       rbx, rdi
  +0x0012  48 83 ec 48                       sub       rsp, 0x48
  +0x0016  48 8b 87 b0 00 00 00              mov       rax, qword ptr [rdi + 0xb0]
  +0x001d  48 8b 57 68                       mov       rdx, qword ptr [rdi + 0x68]
  +0x0021  48 c7 44 24 08 00 00 00 00        mov       qword ptr [rsp + 8], 0
  +0x002a  48 8b 40 08                       mov       rax, qword ptr [rax + 8]
  +0x002e  4c 8b 4c ca 10                    mov       r9, qword ptr [rdx + rcx*8 + 0x10]
  +0x0033  80 78 14 00                       cmp       byte ptr [rax + 0x14], 0
  +0x0037  0f 84 c3 00 00 00                 je        +0x0100
  +0x003d  44 8b 68 18                       mov       r13d, dword ptr [rax + 0x18]
  +0x0041  44 8b 66 68                       mov       r12d, dword ptr [rsi + 0x68]
  +0x0045  45 8b 50 30                       mov       r10d, dword ptr [r8 + 0x30]
  +0x0049  41 81 fd ff 00 00 00              cmp       r13d, 0xff
  +0x0050  0f 86 b2 00 00 00                 jbe       +0x0108
  +0x0056  48 8d 54 24 10                    lea       rdx, [rsp + 0x10]
  +0x005b  b9 06 00 00 00                    mov       ecx, 6
  +0x0060  31 c0                             xor       eax, eax
  +0x0062  44 89 ed                          mov       ebp, r13d
  +0x0065  48 89 d7                          mov       rdi, rdx
  +0x0068  f3 48 ab                          rep stosq qword ptr [rdi], rax
  +0x006b  4c 89 64 24 28                    mov       qword ptr [rsp + 0x28], r12
  +0x0070  48 c7 44 24 20 01 00 00 00        mov       qword ptr [rsp + 0x20], 1
  +0x0079  41 83 fa ff                       cmp       r10d, -1
  +0x007d  0f 84 dd 00 00 00                 je        +0x0160
  +0x0083  44 89 54 24 38                    mov       dword ptr [rsp + 0x38], r10d
  +0x0088  c6 44 24 3e 01                    mov       byte ptr [rsp + 0x3e], 1
  +0x008d  45 84 ed                          test      r13b, r13b
  +0x0090  0f 84 e1 00 00 00                 je        +0x0177
  +0x0096  40 0f b6 cd                       movzx     ecx, bpl
  +0x009a  41 83 fb 02                       cmp       r11d, 2
  +0x009e  75 0a                             jne       +0x00aa
  +0x00a0  b9 20 00 00 00                    mov       ecx, 0x20
  +0x00a5  bd 20 00 00 00                    mov       ebp, 0x20
  +0x00aa  0f b7 86 a8 00 00 00              movzx     eax, word ptr [rsi + 0xa8]
  +0x00b1  40 88 6c 24 0f                    mov       byte ptr [rsp + 0xf], bpl
  +0x00b6  48 89 df                          mov       rdi, rbx
  +0x00b9  48 03 86 b8 00 00 00              add       rax, qword ptr [rsi + 0xb8]
  +0x00c0  41 f6 40 02 02                    test      byte ptr [r8 + 2], 2
  +0x00c5  48 89 c6                          mov       rsi, rax
  +0x00c8  8b 40 10                          mov       eax, dword ptr [rax + 0x10]
  +0x00cb  0f 45 46 0c                       cmovne    eax, dword ptr [rsi + 0xc]
  +0x00cf  48 c1 e1 04                       shl       rcx, 4
  +0x00d3  48 be 00 00 00 00 00 00 00 00     movabs    rsi, 0 [+0xd5 R_X86_64_64 ip_set_netmask_map+0]
  +0x00dd  23 04 0e                          and       eax, dword ptr [rsi + rcx]
  +0x00e0  49 8d 48 08                       lea       rcx, [r8 + 8]
  +0x00e4  45 8b 40 04                       mov       r8d, dword ptr [r8 + 4]
  +0x00e8  89 44 24 08                       mov       dword ptr [rsp + 8], eax
  +0x00ec  48 8d 74 24 08                    lea       rsi, [rsp + 8]
  +0x00f1  41 ff d1                          call      r9
  +0x00f4  48 83 c4 48                       add       rsp, 0x48
  +0x00f8  5b                                pop       rbx
  +0x00f9  5d                                pop       rbp
  +0x00fa  41 5c                             pop       r12
  +0x00fc  41 5d                             pop       r13
  +0x00fe  c3                                ret
  +0x00ff  90                                nop
  +0x0100  44 8b 66 68                       mov       r12d, dword ptr [rsi + 0x68]
  +0x0104  45 8b 50 30                       mov       r10d, dword ptr [r8 + 0x30]
  +0x0108  48 8d 54 24 10                    lea       rdx, [rsp + 0x10]
  +0x010d  b9 06 00 00 00                    mov       ecx, 6
  +0x0112  31 c0                             xor       eax, eax
  +0x0114  48 89 d7                          mov       rdi, rdx
  +0x0117  f3 48 ab                          rep stosq qword ptr [rdi], rax
  +0x011a  4c 89 64 24 28                    mov       qword ptr [rsp + 0x28], r12
  +0x011f  48 c7 44 24 20 01 00 00 00        mov       qword ptr [rsp + 0x20], 1
  +0x0128  41 83 fa ff                       cmp       r10d, -1
  +0x012c  74 1a                             je        +0x0148
  +0x012e  44 89 54 24 38                    mov       dword ptr [rsp + 0x38], r10d
  +0x0133  c6 44 24 3e 01                    mov       byte ptr [rsp + 0x3e], 1
  +0x0138  bd 20 00 00 00                    mov       ebp, 0x20
  +0x013d  e9 54 ff ff ff                    jmp       +0x0096
  +0x0142  66 0f 1f 44 00 00                 nop       word ptr [rax + rax]
  +0x0148  8b 43 74                          mov       eax, dword ptr [rbx + 0x74]
  +0x014b  c6 44 24 3e 01                    mov       byte ptr [rsp + 0x3e], 1
  +0x0150  89 44 24 38                       mov       dword ptr [rsp + 0x38], eax
  +0x0154  eb e2                             jmp       +0x0138
  +0x0156  66 2e 0f 1f 84 00 00 00 00 00     nop       word ptr cs:[rax + rax]
  +0x0160  44 8b 53 74                       mov       r10d, dword ptr [rbx + 0x74]
  +0x0164  c6 44 24 3e 01                    mov       byte ptr [rsp + 0x3e], 1
  +0x0169  44 89 54 24 38                    mov       dword ptr [rsp + 0x38], r10d
  +0x016e  45 84 ed                          test      r13b, r13b
  +0x0171  0f 85 1f ff ff ff                 jne       +0x0096
  +0x0177  b8 ea ff ff ff                    mov       eax, 0xffffffea
  +0x017c  e9 73 ff ff ff                    jmp       +0x00f4

ip_set_hash_net.o hash_net4_test (1023 bytes, .text+0x40b0)
  +0x0000  f3 0f 1e fa                       endbr64
  +0x0004  41 57                             push      r15
  +0x0006  41 56                             push      r14
  +0x0008  41 55                             push      r13
  +0x000a  41 54                             push      r12
  +0x000c  55                                push      rbp
  +0x000d  48 89 f5                          mov       rbp, rsi
  +0x0010  53                                push      rbx
  +0x0011  48 83 ec 48                       sub       rsp, 0x48
  +0x0015  48 89 4c 24 08                    mov       qword ptr [rsp + 8], rcx
  +0x001a  48 b9 00 00 00 00 00 00 00 00     movabs    rcx, 0 [+0x1c R_X86_64_64 cpu_tasks+0]
  +0x0024  48 89 14 24                       mov       qword ptr [rsp], rdx
  +0x0028  48 8b 11                          mov       rdx, qword ptr [rcx]
  +0x002b  44 89 44 24 14                    mov       dword ptr [rsp + 0x14], r8d
  +0x0030  4c 8b 87 b0 00 00 00              mov       r8, qword ptr [rdi + 0xb0]
  +0x0037  8b 42 0c                          mov       eax, dword ptr [rdx + 0xc]
  +0x003a  05 00 02 00 00                    add       eax, 0x200
  +0x003f  89 42 0c                          mov       dword ptr [rdx + 0xc], eax
  +0x0042  49 8b 30                          mov       rsi, qword ptr [r8]
  +0x0045  80 7d 07 20                       cmp       byte ptr [rbp + 7], 0x20
  +0x0049  0f 85 f7 01 00 00                 jne       +0x0246
  +0x004f  4c 8b a7 b0 00 00 00              mov       r12, qword ptr [rdi + 0xb0]
  +0x0056  48 8b 09                          mov       rcx, qword ptr [rcx]
  +0x0059  4d 8b 34 24                       mov       r14, qword ptr [r12]
  +0x005d  8b 41 0c                          mov       eax, dword ptr [rcx + 0xc]
  +0x0060  05 00 02 00 00                    add       eax, 0x200
  +0x0065  89 41 0c                          mov       dword ptr [rcx + 0xc], eax
  +0x0068  49 89 ea                          mov       r10, rbp
  +0x006b  4c 89 f5                          mov       rbp, r14
  +0x006e  4d 89 e6                          mov       r14, r12
  +0x0071  49 89 fc                          mov       r12, rdi
  +0x0074  4d 8b 4e 08                       mov       r9, qword ptr [r14 + 8]
  +0x0078  45 8b 79 10                       mov       r15d, dword ptr [r9 + 0x10]
  +0x007c  41 f6 c7 01                       test      r15b, 1
  +0x0080  0f 85 49 03 00 00                 jne       +0x03cf
  +0x0086  41 80 79 14 00                    cmp       byte ptr [r9 + 0x14], 0
  +0x008b  0f 84 37 03 00 00                 je        +0x03c8
  +0x0091  44 89 7c 24 3c                    mov       dword ptr [rsp + 0x3c], r15d
  +0x0096  4c 89 e7                          mov       rdi, r12
  +0x0099  4d 89 f7                          mov       r15, r14
  +0x009c  31 f6                             xor       esi, esi
  +0x009e  4d 8d 41 18                       lea       r8, [r9 + 0x18]
  +0x00a2  4d 89 ce                          mov       r14, r9
  +0x00a5  49 89 ec                          mov       r12, rbp
  +0x00a8  0f 1f 84 00 00 00 00 00           nop       dword ptr [rax + rax]
  +0x00b0  48 63 c6                          movsxd    rax, esi
  +0x00b3  41 8b 04 80                       mov       eax, dword ptr [r8 + rax*4]
  +0x00b7  3d ff 00 00 00                    cmp       eax, 0xff
  +0x00bc  0f 86 e5 02 00 00                 jbe       +0x03a7
  +0x00c2  0f b6 d0                          movzx     edx, al
  +0x00c5  41 88 42 07                       mov       byte ptr [r10 + 7], al
  +0x00c9  48 b9 00 00 00 00 00 00 00 00     movabs    rcx, 0 [+0xcb R_X86_64_64 ip_set_netmask_map+0]
  +0x00d3  48 c1 e2 04                       shl       rdx, 4
  +0x00d7  8b 0c 11                          mov       ecx, dword ptr [rcx + rdx]
  +0x00da  41 23 0a                          and       ecx, dword ptr [r10]
  +0x00dd  41 89 0a                          mov       dword ptr [r10], ecx
  +0x00e0  41 8b 47 7c                       mov       eax, dword ptr [r15 + 0x7c]
  +0x00e4  8d 90 f7 be ad de                 lea       edx, [rax - 0x21524109]
  +0x00ea  41 8b 42 04                       mov       eax, dword ptr [r10 + 4]
  +0x00ee  01 d1                             add       ecx, edx
  +0x00f0  01 d0                             add       eax, edx
  +0x00f2  41 89 c3                          mov       r11d, eax
  +0x00f5  31 c2                             xor       edx, eax
  +0x00f7  41 c1 c3 0e                       rol       r11d, 0xe
  +0x00fb  44 29 da                          sub       edx, r11d
  +0x00fe  41 89 d3                          mov       r11d, edx
  +0x0101  31 d1                             xor       ecx, edx
  +0x0103  41 c1 c3 0b                       rol       r11d, 0xb
  +0x0107  44 29 d9                          sub       ecx, r11d
  +0x010a  41 89 cb                          mov       r11d, ecx
  +0x010d  31 c8                             xor       eax, ecx
  +0x010f  41 c1 cb 07                       ror       r11d, 7
  +0x0113  44 29 d8                          sub       eax, r11d
  +0x0116  41 89 c3                          mov       r11d, eax
  +0x0119  31 c2                             xor       edx, eax
  +0x011b  41 c1 c3 10                       rol       r11d, 0x10
  +0x011f  44 29 da                          sub       edx, r11d
  +0x0122  41 89 d3                          mov       r11d, edx
  +0x0125  31 d1                             xor       ecx, edx
  +0x0127  41 c1 c3 04                       rol       r11d, 4
  +0x012b  44 29 d9                          sub       ecx, r11d
  +0x012e  31 c8                             xor       eax, ecx
  +0x0130  c1 c1 0e                          rol       ecx, 0xe
  +0x0133  29 c8                             sub       eax, ecx
  +0x0135  41 0f b6 4c 24 08                 movzx     ecx, byte ptr [r12 + 8]
  +0x013b  31 c2                             xor       edx, eax
  +0x013d  c1 c8 08                          ror       eax, 8
  +0x0140  41 89 d3                          mov       r11d, edx
  +0x0143  ba ff ff ff ff                    mov       edx, 0xffffffff
  +0x0148  d3 e2                             shl       edx, cl
  +0x014a  41 29 c3                          sub       r11d, eax
  +0x014d  f7 d2                             not       edx
  +0x014f  44 21 da                          and       edx, r11d
  +0x0152  48 83 c2 04                       add       rdx, 4
  +0x0156  4d 8b 5c d4 08                    mov       r11, qword ptr [r12 + rdx*8 + 8]
  +0x015b  4d 85 db                          test      r11, r11
  +0x015e  0f 84 43 02 00 00                 je        +0x03a7
  +0x0164  41 0f b6 6b 19                    movzx     ebp, byte ptr [r11 + 0x19]
  +0x0169  40 84 ed                          test      bpl, bpl
  +0x016c  0f 84 35 02 00 00                 je        +0x03a7
  +0x0172  4c 89 74 24 18                    mov       qword ptr [rsp + 0x18], r14
  +0x0177  31 db                             xor       ebx, ebx
  +0x0179  4d 89 fe                          mov       r14, r15
  +0x017c  4d 89 dd                          mov       r13, r11
  +0x017f  4d 89 e7                          mov       r15, r12
  +0x0182  89 74 24 38                       mov       dword ptr [rsp + 0x38], esi
  +0x0186  4d 89 d4                          mov       r12, r10
  +0x0189  4c 89 44 24 30                    mov       qword ptr [rsp + 0x30], r8
  +0x018e  eb 0c                             jmp       +0x019c
  +0x0190  48 83 c3 01                       add       rbx, 1
  +0x0194  39 dd                             cmp       ebp, ebx
  +0x0196  0f 8e f4 01 00 00                 jle       +0x0390
  +0x019c  49 0f a3 5d 10                    bt        qword ptr [r13 + 0x10], rbx
  +0x01a1  73 ed                             jae       +0x0190
  +0x01a3  48 8b 87 88 00 00 00              mov       rax, qword ptr [rdi + 0x88]
  +0x01aa  48 0f af c3                       imul      rax, rbx
  +0x01ae  4d 8d 44 05 20                    lea       r8, [r13 + rax + 0x20]
  +0x01b3  41 8b 04 24                       mov       eax, dword ptr [r12]
  +0x01b7  41 39 00                          cmp       dword ptr [r8], eax
  +0x01ba  75 d4                             jne       +0x0190
  +0x01bc  41 0f b6 44 24 07                 movzx     eax, byte ptr [r12 + 7]
  +0x01c2  41 38 40 07                       cmp       byte ptr [r8 + 7], al
  +0x01c6  75 c8                             jne       +0x0190
  +0x01c8  8b 4c 24 14                       mov       ecx, dword ptr [rsp + 0x14]
  +0x01cc  48 8b 54 24 08                    mov       rdx, qword ptr [rsp + 8]
  +0x01d1  48 89 7c 24 20                    mov       qword ptr [rsp + 0x20], rdi
  +0x01d6  48 b8 00 00 00 00 00 00 00 00     movabs    rax, 0 [+0x1d8 R_X86_64_64 ip_set_match_extensions+0]
  +0x01e0  4c 89 44 24 28                    mov       qword ptr [rsp + 0x28], r8
  +0x01e5  48 8b 34 24                       mov       rsi, qword ptr [rsp]
  +0x01e9  ff d0                             call      rax
  +0x01eb  48 8b 7c 24 20                    mov       rdi, qword ptr [rsp + 0x20]
  +0x01f0  84 c0                             test      al, al
  +0x01f2  74 9c                             je        +0x0190
  +0x01f4  4c 8b 6c 24 28                    mov       r13, qword ptr [rsp + 0x28]
  +0x01f9  4c 89 fd                          mov       rbp, r15
  +0x01fc  4d 89 e2                          mov       r10, r12
  +0x01ff  44 8b 7c 24 3c                    mov       r15d, dword ptr [rsp + 0x3c]
  +0x0204  4c 8b 4c 24 18                    mov       r9, qword ptr [rsp + 0x18]
  +0x0209  49 89 fc                          mov       r12, rdi
  +0x020c  41 80 7d 06 00                    cmp       byte ptr [r13 + 6], 0
  +0x0211  0f 85 ca 01 00 00                 jne       +0x03e1
  +0x0217  bb 01 00 00 00                    mov       ebx, 1
  +0x021c  41 8b 41 10                       mov       eax, dword ptr [r9 + 0x10]
  +0x0220  44 39 f8                          cmp       eax, r15d
  +0x0223  0f 85 4b fe ff ff                 jne       +0x0074
  +0x0229  48 bd 00 00 00 00 00 00 00 00     movabs    rbp, 0 [+0x22b R_X86_64_64 __local_bh_enable_ip+0]
  +0x0233  be 00 02 00 00                    mov       esi, 0x200
  +0x0238  48 8d 3d 00 00 00 00              lea       rdi, [rip]
  +0x023f  ff d5                             call      rbp
  +0x0241  e9 1a 01 00 00                    jmp       +0x0360
  +0x0246  41 8b 40 7c                       mov       eax, dword ptr [r8 + 0x7c]
  +0x024a  8b 55 04                          mov       edx, dword ptr [rbp + 4]
  +0x024d  8b 4d 00                          mov       ecx, dword ptr [rbp]
  +0x0250  2d 09 41 52 21                    sub       eax, 0x21524109
  +0x0255  01 c2                             add       edx, eax
  +0x0257  01 c1                             add       ecx, eax
  +0x0259  41 89 d0                          mov       r8d, edx
  +0x025c  31 d0                             xor       eax, edx
  +0x025e  41 c1 c0 0e                       rol       r8d, 0xe
  +0x0262  44 29 c0                          sub       eax, r8d
  +0x0265  41 89 c0                          mov       r8d, eax
  +0x0268  31 c1                             xor       ecx, eax
  +0x026a  41 c1 c0 0b                       rol       r8d, 0xb
  +0x026e  44 29 c1                          sub       ecx, r8d
  +0x0271  41 89 c8                          mov       r8d, ecx
  +0x0274  31 ca                             xor       edx, ecx
  +0x0276  41 c1 c8 07                       ror       r8d, 7
  +0x027a  44 29 c2                          sub       edx, r8d
  +0x027d  41 89 d0                          mov       r8d, edx
  +0x0280  31 d0                             xor       eax, edx
  +0x0282  41 c1 c0 10                       rol       r8d, 0x10
  +0x0286  44 29 c0                          sub       eax, r8d
  +0x0289  41 89 c0                          mov       r8d, eax
  +0x028c  31 c1                             xor       ecx, eax
  +0x028e  41 c1 c0 04                       rol       r8d, 4
  +0x0292  44 29 c1                          sub       ecx, r8d
  +0x0295  31 ca                             xor       edx, ecx
  +0x0297  c1 c1 0e                          rol       ecx, 0xe
  +0x029a  29 ca                             sub       edx, ecx
  +0x029c  0f b6 4e 08                       movzx     ecx, byte ptr [rsi + 8]
  +0x02a0  31 d0                             xor       eax, edx
  +0x02a2  c1 ca 08                          ror       edx, 8
  +0x02a5  41 89 c1                          mov       r9d, eax
  +0x02a8  b8 ff ff ff ff                    mov       eax, 0xffffffff
  +0x02ad  d3 e0                             shl       eax, cl
  +0x02af  41 29 d1                          sub       r9d, edx
  +0x02b2  f7 d0                             not       eax
  +0x02b4  44 21 c8                          and       eax, r9d
  +0x02b7  48 83 c0 04                       add       rax, 4
  +0x02bb  4c 8b 6c c6 08                    mov       r13, qword ptr [rsi + rax*8 + 8]
  +0x02c0  4d 85 ed                          test      r13, r13
  +0x02c3  0f 84 b7 00 00 00                 je        +0x0380
  +0x02c9  45 0f b6 75 19                    movzx     r14d, byte ptr [r13 + 0x19]
  +0x02ce  45 84 f6                          test      r14b, r14b
  +0x02d1  0f 84 a9 00 00 00                 je        +0x0380
  +0x02d7  48 bb 00 00 00 00 00 00 00 00     movabs    rbx, 0 [+0x2d9 R_X86_64_64 ip_set_match_extensions+0]
  +0x02e1  45 31 e4                          xor       r12d, r12d
  +0x02e4  eb 17                             jmp       +0x02fd
  +0x02e6  66 2e 0f 1f 84 00 00 00 00 00     nop       word ptr cs:[rax + rax]
  +0x02f0  49 83 c4 01                       add       r12, 1
  +0x02f4  45 39 e6                          cmp       r14d, r12d
  +0x02f7  0f 8e 83 00 00 00                 jle       +0x0380
  +0x02fd  4d 0f a3 65 10                    bt        qword ptr [r13 + 0x10], r12
  +0x0302  73 ec                             jae       +0x02f0
  +0x0304  48 8b 87 88 00 00 00              mov       rax, qword ptr [rdi + 0x88]
  +0x030b  49 0f af c4                       imul      rax, r12
  +0x030f  4d 8d 7c 05 20                    lea       r15, [r13 + rax + 0x20]
  +0x0314  8b 45 00                          mov       eax, dword ptr [rbp]
  +0x0317  41 39 07                          cmp       dword ptr [r15], eax
  +0x031a  75 d4                             jne       +0x02f0
  +0x031c  0f b6 45 07                       movzx     eax, byte ptr [rbp + 7]
  +0x0320  41 38 47 07                       cmp       byte ptr [r15 + 7], al
  +0x0324  75 ca                             jne       +0x02f0
  +0x0326  8b 4c 24 14                       mov       ecx, dword ptr [rsp + 0x14]
  +0x032a  48 8b 34 24                       mov       rsi, qword ptr [rsp]
  +0x032e  48 89 7c 24 18                    mov       qword ptr [rsp + 0x18], rdi
  +0x0333  4d 89 f8                          mov       r8, r15
  +0x0336  48 8b 54 24 08                    mov       rdx, qword ptr [rsp + 8]
  +0x033b  ff d3                             call      rbx
  +0x033d  48 8b 7c 24 18                    mov       rdi, qword ptr [rsp + 0x18]
  +0x0342  84 c0                             test      al, al
  +0x0344  74 aa                             je        +0x02f0
  +0x0346  41 80 7f 06 00                    cmp       byte ptr [r15 + 6], 0
  +0x034b  0f 85 9a 00 00 00                 jne       +0x03eb
  +0x0351  48 bd 00 00 00 00 00 00 00 00     movabs    rbp, 0 [+0x353 R_X86_64_64 __local_bh_enable_ip+0]
  +0x035b  bb 01 00 00 00                    mov       ebx, 1
  +0x0360  be 00 02 00 00                    mov       esi, 0x200
  +0x0365  48 8d 3d 00 00 00 00              lea       rdi, [rip]
  +0x036c  ff d5                             call      rbp
  +0x036e  89 d8                             mov       eax, ebx
  +0x0370  48 83 c4 48                       add       rsp, 0x48
  +0x0374  5b                                pop       rbx
  +0x0375  5d                                pop       rbp
  +0x0376  41 5c                             pop       r12
  +0x0378  41 5d                             pop       r13
  +0x037a  41 5e                             pop       r14
  +0x037c  41 5f                             pop       r15
  +0x037e  c3                                ret
  +0x037f  90                                nop
  +0x0380  48 bd 00 00 00 00 00 00 00 00     movabs    rbp, 0 [+0x382 R_X86_64_64 __local_bh_enable_ip+0]
  +0x038a  31 db                             xor       ebx, ebx
  +0x038c  eb d2                             jmp       +0x0360
  +0x038e  66 90                             nop
  +0x0390  4d 89 e2                          mov       r10, r12
  +0x0393  8b 74 24 38                       mov       esi, dword ptr [rsp + 0x38]
  +0x0397  4d 89 fc                          mov       r12, r15
  +0x039a  4c 8b 44 24 30                    mov       r8, qword ptr [rsp + 0x30]
  +0x039f  4d 89 f7                          mov       r15, r14
  +0x03a2  4c 8b 74 24 18                    mov       r14, qword ptr [rsp + 0x18]
  +0x03a7  41 0f b6 46 14                    movzx     eax, byte ptr [r14 + 0x14]
  +0x03ac  83 c6 01                          add       esi, 1
  +0x03af  39 c6                             cmp       esi, eax
  +0x03b1  0f 8c f9 fc ff ff                 jl        +0x00b0
  +0x03b7  4d 89 f1                          mov       r9, r14
  +0x03ba  4d 89 fe                          mov       r14, r15
  +0x03bd  44 8b 7c 24 3c                    mov       r15d, dword ptr [rsp + 0x3c]
  +0x03c2  4c 89 e5                          mov       rbp, r12
  +0x03c5  49 89 fc                          mov       r12, rdi
  +0x03c8  31 db                             xor       ebx, ebx
  +0x03ca  e9 4d fe ff ff                    jmp       +0x021c
  +0x03cf  f3 90                             pause
  +0x03d1  45 8b 79 10                       mov       r15d, dword ptr [r9 + 0x10]
  +0x03d5  41 f6 c7 01                       test      r15b, 1
  +0x03d9  0f 84 a7 fc ff ff                 je        +0x0086
  +0x03df  eb ee                             jmp       +0x03cf
  +0x03e1  bb d9 ff ff ff                    mov       ebx, 0xffffffd9
  +0x03e6  e9 31 fe ff ff                    jmp       +0x021c
  +0x03eb  48 bd 00 00 00 00 00 00 00 00     movabs    rbp, 0 [+0x3ed R_X86_64_64 __local_bh_enable_ip+0]
  +0x03f5  bb d9 ff ff ff                    mov       ebx, 0xffffffd9
  +0x03fa  e9 61 ff ff ff                    jmp       +0x0360
