fib_trie.o fib_table_lookup (1350 bytes, .text+0x2b80)
  +0x0000  41 57                             push      r15
  +0x0002  41 56                             push      r14
  +0x0004  41 55                             push      r13
  +0x0006  41 54                             push      r12
  +0x0008  55                                push      rbp
  +0x0009  53                                push      rbx
  +0x000a  48 83 ec 78                       sub       rsp, 0x78
  +0x000e  4c 8b 57 28                       mov       r10, qword ptr [rdi + 0x28]
  +0x0012  48 89 14 24                       mov       qword ptr [rsp], rdx
  +0x0016  4d 8b 42 08                       mov       r8, qword ptr [r10 + 8]
  +0x001a  89 4c 24 08                       mov       dword ptr [rsp + 8], ecx
  +0x001e  4d 85 c0                          test      r8, r8
  +0x0021  0f 84 98 00 00 00                 je        +0x00bf
  +0x0027  8b 5e 2c                          mov       ebx, dword ptr [rsi + 0x2c]
  +0x002a  48 89 fd                          mov       rbp, rdi
  +0x002d  49 89 f4                          mov       r12, rsi
  +0x0030  45 31 c9                          xor       r9d, r9d
  +0x0033  0f cb                             bswap     ebx
  +0x0035  45 8b 18                          mov       r11d, dword ptr [r8]
  +0x0038  41 0f b6 78 04                    movzx     edi, byte ptr [r8 + 4]
  +0x003d  41 be 01 00 00 00                 mov       r14d, 1
  +0x0043  44 89 d8                          mov       eax, r11d
  +0x0046  89 f9                             mov       ecx, edi
  +0x0048  31 d8                             xor       eax, ebx
  +0x004a  89 c6                             mov       esi, eax
  +0x004c  d3 ee                             shr       esi, cl
  +0x004e  41 0f b6 48 05                    movzx     ecx, byte ptr [r8 + 5]
  +0x0053  89 f2                             mov       edx, esi
  +0x0055  49 d3 e6                          shl       r14, cl
  +0x0058  4c 39 f2                          cmp       rdx, r14
  +0x005b  0f 83 99 00 00 00                 jae       +0x00fa
  +0x0061  84 c9                             test      cl, cl
  +0x0063  0f 84 bd 00 00 00                 je        +0x0126
  +0x0069  41 3a 78 06                       cmp       dil, byte ptr [r8 + 6]
  +0x006d  4d 0f 42 d0                       cmovb     r10, r8
  +0x0071  4d 8b 44 d0 08                    mov       r8, qword ptr [r8 + rdx*8 + 8]
  +0x0076  44 0f 42 ce                       cmovb     r9d, esi
  +0x007a  4d 85 c0                          test      r8, r8
  +0x007d  75 b6                             jne       +0x0035
  +0x007f  45 85 c9                          test      r9d, r9d
  +0x0082  75 57                             jne       +0x00db
  +0x0084  41 0f b6 4a 04                    movzx     ecx, byte ptr [r10 + 4]
  +0x0089  45 8b 0a                          mov       r9d, dword ptr [r10]
  +0x008c  eb 2c                             jmp       +0x00ba
  +0x008e  0f 1f 80 00 00 00 00              nop       dword ptr [rax]
  +0x0095  66 66 2e 0f 1f 84 00 00 00 00 00  nop       word ptr cs:[rax + rax]
  +0x00a0  4d 8b 52 f8                       mov       r10, qword ptr [r10 - 8]
  +0x00a4  41 8b 02                          mov       eax, dword ptr [r10]
  +0x00a7  41 0f b6 4a 04                    movzx     ecx, byte ptr [r10 + 4]
  +0x00ac  41 31 c1                          xor       r9d, eax
  +0x00af  49 d3 e9                          shr       r9, cl
  +0x00b2  4d 85 c9                          test      r9, r9
  +0x00b5  75 24                             jne       +0x00db
  +0x00b7  41 89 c1                          mov       r9d, eax
  +0x00ba  80 f9 1f                          cmp       cl, 0x1f
  +0x00bd  76 e1                             jbe       +0x00a0
  +0x00bf  41 be f5 ff ff ff                 mov       r14d, 0xfffffff5
  +0x00c5  48 83 c4 78                       add       rsp, 0x78
  +0x00c9  44 89 f0                          mov       eax, r14d
  +0x00cc  5b                                pop       rbx
  +0x00cd  5d                                pop       rbp
  +0x00ce  41 5c                             pop       r12
  +0x00d0  41 5d                             pop       r13
  +0x00d2  41 5e                             pop       r14
  +0x00d4  41 5f                             pop       r15
  +0x00d6  e9 00 00 00 00                    jmp       <relocation> [+0xd7 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x00db  41 8d 41 ff                       lea       eax, [r9 - 1]
  +0x00df  41 21 c1                          and       r9d, eax
  +0x00e2  41 8d 41 01                       lea       eax, [r9 + 1]
  +0x00e6  4d 8d 04 c2                       lea       r8, [r10 + rax*8]
  +0x00ea  4d 8b 00                          mov       r8, qword ptr [r8]
  +0x00ed  4d 85 c0                          test      r8, r8
  +0x00f0  74 8d                             je        +0x007f
  +0x00f2  45 8b 18                          mov       r11d, dword ptr [r8]
  +0x00f5  89 d8                             mov       eax, ebx
  +0x00f7  44 31 d8                          xor       eax, r11d
  +0x00fa  44 89 da                          mov       edx, r11d
  +0x00fd  f7 da                             neg       edx
  +0x00ff  44 09 da                          or        edx, r11d
  +0x0102  85 c2                             test      edx, eax
  +0x0104  0f 85 75 ff ff ff                 jne       +0x007f
  +0x010a  41 0f b6 78 04                    movzx     edi, byte ptr [r8 + 4]
  +0x010f  41 38 78 06                       cmp       byte ptr [r8 + 6], dil
  +0x0113  0f 84 66 ff ff ff                 je        +0x007f
  +0x0119  41 80 78 05 00                    cmp       byte ptr [r8 + 5], 0
  +0x011e  74 06                             je        +0x0126
  +0x0120  49 83 c0 08                       add       r8, 8
  +0x0124  eb c4                             jmp       +0x00ea
  +0x0126  4d 8b 58 08                       mov       r11, qword ptr [r8 + 8]
  +0x012a  4d 85 db                          test      r11, r11
  +0x012d  0f 84 4c ff ff ff                 je        +0x007f
  +0x0133  8b 7c 24 08                       mov       edi, dword ptr [rsp + 8]
  +0x0137  48 8b 34 24                       mov       rsi, qword ptr [rsp]
  +0x013b  48 89 6c 24 20                    mov       qword ptr [rsp + 0x20], rbp
  +0x0140  4d 89 de                          mov       r14, r11
  +0x0143  4c 89 d2                          mov       rdx, r10
  +0x0146  4d 89 e3                          mov       r11, r12
  +0x0149  49 89 ea                          mov       r10, rbp
  +0x014c  4c 89 e5                          mov       rbp, r12
  +0x014f  89 7c 24 18                       mov       dword ptr [rsp + 0x18], edi
  +0x0153  89 df                             mov       edi, ebx
  +0x0155  41 0f b6 4e 1b                    movzx     ecx, byte ptr [r14 + 0x1b]
  +0x015a  bb 01 00 00 00                    mov       ebx, 1
  +0x015f  48 d3 e3                          shl       rbx, cl
  +0x0162  48 39 d8                          cmp       rax, rbx
  +0x0165  73 4f                             jae       +0x01b6
  +0x0167  41 0f b6 4e 18                    movzx     ecx, byte ptr [r14 + 0x18]
  +0x016c  84 c9                             test      cl, cl
  +0x016e  74 0b                             je        +0x017b
  +0x0170  0f b6 5d 10                       movzx     ebx, byte ptr [rbp + 0x10]
  +0x0174  83 e3 1c                          and       ebx, 0x1c
  +0x0177  38 d9                             cmp       cl, bl
  +0x0179  75 3b                             jne       +0x01b6
  +0x017b  49 8b 5e 10                       mov       rbx, qword ptr [r14 + 0x10]
  +0x017f  0f b6 4b 44                       movzx     ecx, byte ptr [rbx + 0x44]
  +0x0183  84 c9                             test      cl, cl
  +0x0185  75 2f                             jne       +0x01b6
  +0x0187  0f b6 4d 11                       movzx     ecx, byte ptr [rbp + 0x11]
  +0x018b  38 4b 46                          cmp       byte ptr [rbx + 0x46], cl
  +0x018e  72 26                             jb        +0x01b6
  +0x0190  41 0f b6 4e 1a                    movzx     ecx, byte ptr [r14 + 0x1a]
  +0x0195  f6 c1 01                          test      cl, 1
  +0x0198  74 34                             je        +0x01ce
  +0x019a  41 0f b6 4e 19                    movzx     ecx, byte ptr [r14 + 0x19]
  +0x019f  44 8b 24 cd 00 00 00 00           mov       r12d, dword ptr [rcx*8] [+0x1a3 R_X86_64_32S fib_props+0]
  +0x01a7  45 85 e4                          test      r12d, r12d
  +0x01aa  0f 88 a2 01 00 00                 js        +0x0352
  +0x01b0  f6 43 40 01                       test      byte ptr [rbx + 0x40], 1
  +0x01b4  74 21                             je        +0x01d7
  +0x01b6  4d 8b 36                          mov       r14, qword ptr [r14]
  +0x01b9  4d 85 f6                          test      r14, r14
  +0x01bc  75 97                             jne       +0x0155
  +0x01be  4c 89 d5                          mov       rbp, r10
  +0x01c1  89 fb                             mov       ebx, edi
  +0x01c3  49 89 d2                          mov       r10, rdx
  +0x01c6  4d 89 dc                          mov       r12, r11
  +0x01c9  e9 b1 fe ff ff                    jmp       +0x007f
  +0x01ce  83 c9 01                          or        ecx, 1
  +0x01d1  41 88 4e 1a                       mov       byte ptr [r14 + 0x1a], cl
  +0x01d5  eb c3                             jmp       +0x019a
  +0x01d7  48 8b 4b 68                       mov       rcx, qword ptr [rbx + 0x68]
  +0x01db  48 85 c9                          test      rcx, rcx
  +0x01de  0f 85 76 01 00 00                 jne       +0x035a
  +0x01e4  44 8b 7b 60                       mov       r15d, dword ptr [rbx + 0x60]
  +0x01e8  c7 44 24 10 00 00 00 00           mov       dword ptr [rsp + 0x10], 0
  +0x01f0  45 85 ff                          test      r15d, r15d
  +0x01f3  74 c1                             je        +0x01b6
  +0x01f5  48 89 54 24 48                    mov       qword ptr [rsp + 0x48], rdx
  +0x01fa  44 89 4c 24 50                    mov       dword ptr [rsp + 0x50], r9d
  +0x01ff  89 7c 24 58                       mov       dword ptr [rsp + 0x58], edi
  +0x0203  48 89 44 24 60                    mov       qword ptr [rsp + 0x60], rax
  +0x0208  4c 89 54 24 68                    mov       qword ptr [rsp + 0x68], r10
  +0x020d  4c 89 5c 24 70                    mov       qword ptr [rsp + 0x70], r11
  +0x0212  44 89 7c 24 40                    mov       dword ptr [rsp + 0x40], r15d
  +0x0217  49 89 f7                          mov       r15, rsi
  +0x021a  48 89 5c 24 30                    mov       qword ptr [rsp + 0x30], rbx
  +0x021f  48 83 eb 80                       sub       rbx, -0x80
  +0x0223  44 89 64 24 38                    mov       dword ptr [rsp + 0x38], r12d
  +0x0228  49 89 ec                          mov       r12, rbp
  +0x022b  4c 89 c5                          mov       rbp, r8
  +0x022e  48 63 44 24 10                    movsxd    rax, dword ptr [rsp + 0x10]
  +0x0233  8b 74 24 18                       mov       esi, dword ptr [rsp + 0x18]
  +0x0237  4c 89 e2                          mov       rdx, r12
  +0x023a  48 6b c0 68                       imul      rax, rax, 0x68
  +0x023e  48 01 d8                          add       rax, rbx
  +0x0241  48 89 c7                          mov       rdi, rax
  +0x0244  48 89 44 24 28                    mov       qword ptr [rsp + 0x28], rax
  +0x0249  e8 00 00 00 00                    call      <relocation> [+0x24a R_X86_64_PLT32 fib_lookup_good_nhc-4]
  +0x024e  84 c0                             test      al, al
  +0x0250  74 76                             je        +0x02c8
  +0x0252  4d 89 f3                          mov       r11, r14
  +0x0255  48 8b 4c 24 30                    mov       rcx, qword ptr [rsp + 0x30]
  +0x025a  44 8b 74 24 38                    mov       r14d, dword ptr [rsp + 0x38]
  +0x025f  49 89 e8                          mov       r8, rbp
  +0x0262  f6 44 24 18 01                    test      byte ptr [rsp + 0x18], 1
  +0x0267  0f 84 99 00 00 00                 je        +0x0306
  +0x026d  41 8b 00                          mov       eax, dword ptr [r8]
  +0x0270  49 83 c0 08                       add       r8, 8
  +0x0274  0f c8                             bswap     eax
  +0x0276  41 89 07                          mov       dword ptr [r15], eax
  +0x0279  b8 20 00 00 00                    mov       eax, 0x20
  +0x027e  41 2a 43 1b                       sub       al, byte ptr [r11 + 0x1b]
  +0x0282  41 88 47 04                       mov       byte ptr [r15 + 4], al
  +0x0286  0f b6 44 24 10                    movzx     eax, byte ptr [rsp + 0x10]
  +0x028b  41 88 47 05                       mov       byte ptr [r15 + 5], al
  +0x028f  48 8b 44 24 28                    mov       rax, qword ptr [rsp + 0x28]
  +0x0294  49 89 47 10                       mov       qword ptr [r15 + 0x10], rax
  +0x0298  41 0f b6 43 19                    movzx     eax, byte ptr [r11 + 0x19]
  +0x029d  41 88 47 06                       mov       byte ptr [r15 + 6], al
  +0x02a1  0f b6 41 46                       movzx     eax, byte ptr [rcx + 0x46]
  +0x02a5  41 88 47 07                       mov       byte ptr [r15 + 7], al
  +0x02a9  41 0f b6 43 18                    movzx     eax, byte ptr [r11 + 0x18]
  +0x02ae  49 89 4f 18                       mov       qword ptr [r15 + 0x18], rcx
  +0x02b2  41 88 47 0c                       mov       byte ptr [r15 + 0xc], al
  +0x02b6  48 8b 44 24 20                    mov       rax, qword ptr [rsp + 0x20]
  +0x02bb  4d 89 47 28                       mov       qword ptr [r15 + 0x28], r8
  +0x02bf  49 89 47 20                       mov       qword ptr [r15 + 0x20], rax
  +0x02c3  e9 fd fd ff ff                    jmp       +0x00c5
  +0x02c8  83 44 24 10 01                    add       dword ptr [rsp + 0x10], 1
  +0x02cd  8b 7c 24 40                       mov       edi, dword ptr [rsp + 0x40]
  +0x02d1  39 7c 24 10                       cmp       dword ptr [rsp + 0x10], edi
  +0x02d5  0f 85 53 ff ff ff                 jne       +0x022e
  +0x02db  49 89 e8                          mov       r8, rbp
  +0x02de  48 8b 54 24 48                    mov       rdx, qword ptr [rsp + 0x48]
  +0x02e3  44 8b 4c 24 50                    mov       r9d, dword ptr [rsp + 0x50]
  +0x02e8  4c 89 e5                          mov       rbp, r12
  +0x02eb  8b 7c 24 58                       mov       edi, dword ptr [rsp + 0x58]
  +0x02ef  48 8b 44 24 60                    mov       rax, qword ptr [rsp + 0x60]
  +0x02f4  4c 89 fe                          mov       rsi, r15
  +0x02f7  4c 8b 54 24 68                    mov       r10, qword ptr [rsp + 0x68]
  +0x02fc  4c 8b 5c 24 70                    mov       r11, qword ptr [rsp + 0x70]
  +0x0301  e9 b0 fe ff ff                    jmp       +0x01b6
  +0x0306  48 8d 79 3c                       lea       rdi, [rcx + 0x3c]
  +0x030a  b8 01 00 00 00                    mov       eax, 1
  +0x030f  f0 0f c1 41 3c                    lock xadd dword ptr [rcx + 0x3c], eax
  +0x0314  85 c0                             test      eax, eax
  +0x0316  0f 84 d6 01 00 00                 je        +0x04f2
  +0x031c  8d 50 01                          lea       edx, [rax + 1]
  +0x031f  09 c2                             or        edx, eax
  +0x0321  0f 89 46 ff ff ff                 jns       +0x026d
  +0x0327  be 01 00 00 00                    mov       esi, 1
  +0x032c  4c 89 5c 24 18                    mov       qword ptr [rsp + 0x18], r11
  +0x0331  48 89 4c 24 08                    mov       qword ptr [rsp + 8], rcx
  +0x0336  4c 89 04 24                       mov       qword ptr [rsp], r8
  +0x033a  e8 00 00 00 00                    call      <relocation> [+0x33b R_X86_64_PLT32 refcount_warn_saturate-4]
  +0x033f  4c 8b 5c 24 18                    mov       r11, qword ptr [rsp + 0x18]
  +0x0344  48 8b 4c 24 08                    mov       rcx, qword ptr [rsp + 8]
  +0x0349  4c 8b 04 24                       mov       r8, qword ptr [rsp]
  +0x034d  e9 1b ff ff ff                    jmp       +0x026d
  +0x0352  45 89 e6                          mov       r14d, r12d
  +0x0355  e9 6b fd ff ff                    jmp       +0x00c5
  +0x035a  49 89 f7                          mov       r15, rsi
  +0x035d  48 89 ce                          mov       rsi, rcx
  +0x0360  48 89 e8                          mov       rax, rbp
  +0x0363  4d 89 dd                          mov       r13, r11
  +0x0366  80 7e 66 00                       cmp       byte ptr [rsi + 0x66], 0
  +0x036a  4d 89 f3                          mov       r11, r14
  +0x036d  4c 89 d5                          mov       rbp, r10
  +0x0370  45 89 e6                          mov       r14d, r12d
  +0x0373  49 89 d2                          mov       r10, rdx
  +0x0376  48 89 d9                          mov       rcx, rbx
  +0x0379  48 89 c2                          mov       rdx, rax
  +0x037c  89 fb                             mov       ebx, edi
  +0x037e  48 8b 86 80 00 00 00              mov       rax, qword ptr [rsi + 0x80]
  +0x0385  4d 89 ec                          mov       r12, r13
  +0x0388  0f 84 fa 00 00 00                 je        +0x0488
  +0x038e  66 83 78 08 01                    cmp       word ptr [rax + 8], 1
  +0x0393  77 15                             ja        +0x03aa
  +0x0395  48 8b 40 18                       mov       rax, qword ptr [rax + 0x18]
  +0x0399  48 8b 80 80 00 00 00              mov       rax, qword ptr [rax + 0x80]
  +0x03a0  80 78 19 00                       cmp       byte ptr [rax + 0x19], 0
  +0x03a4  0f 85 90 01 00 00                 jne       +0x053a
  +0x03aa  48 8b 86 80 00 00 00              mov       rax, qword ptr [rsi + 0x80]
  +0x03b1  44 0f b7 68 08                    movzx     r13d, word ptr [rax + 8]
  +0x03b6  66 45 85 ed                       test      r13w, r13w
  +0x03ba  0f 84 bf fc ff ff                 je        +0x007f
  +0x03c0  44 89 74 24 60                    mov       dword ptr [rsp + 0x60], r14d
  +0x03c5  49 89 d6                          mov       r14, rdx
  +0x03c8  48 89 6c 24 38                    mov       qword ptr [rsp + 0x38], rbp
  +0x03cd  48 8d 68 18                       lea       rbp, [rax + 0x18]
  +0x03d1  4c 89 64 24 40                    mov       qword ptr [rsp + 0x40], r12
  +0x03d6  45 31 e4                          xor       r12d, r12d
  +0x03d9  4c 89 7c 24 68                    mov       qword ptr [rsp + 0x68], r15
  +0x03de  44 8b 7c 24 18                    mov       r15d, dword ptr [rsp + 0x18]
  +0x03e3  4c 89 44 24 48                    mov       qword ptr [rsp + 0x48], r8
  +0x03e8  4c 89 54 24 10                    mov       qword ptr [rsp + 0x10], r10
  +0x03ed  44 89 4c 24 28                    mov       dword ptr [rsp + 0x28], r9d
  +0x03f2  89 5c 24 30                       mov       dword ptr [rsp + 0x30], ebx
  +0x03f6  48 89 4c 24 50                    mov       qword ptr [rsp + 0x50], rcx
  +0x03fb  4c 89 5c 24 58                    mov       qword ptr [rsp + 0x58], r11
  +0x0400  eb 0d                             jmp       +0x040f
  +0x0402  41 83 c4 01                       add       r12d, 1
  +0x0406  45 39 ec                          cmp       r12d, r13d
  +0x0409  0f 84 0e 01 00 00                 je        +0x051d
  +0x040f  49 63 c4                          movsxd    rax, r12d
  +0x0412  4c 89 f2                          mov       rdx, r14
  +0x0415  44 89 fe                          mov       esi, r15d
  +0x0418  48 8d 04 80                       lea       rax, [rax + rax*4]
  +0x041c  48 c1 e0 04                       shl       rax, 4
  +0x0420  48 8b 44 05 00                    mov       rax, qword ptr [rbp + rax]
  +0x0425  48 8b 98 80 00 00 00              mov       rbx, qword ptr [rax + 0x80]
  +0x042c  48 83 c3 20                       add       rbx, 0x20
  +0x0430  48 89 df                          mov       rdi, rbx
  +0x0433  e8 00 00 00 00                    call      <relocation> [+0x434 R_X86_64_PLT32 fib_lookup_good_nhc-4]
  +0x0438  84 c0                             test      al, al
  +0x043a  74 c6                             je        +0x0402
  +0x043c  4c 8b 54 24 10                    mov       r10, qword ptr [rsp + 0x10]
  +0x0441  44 8b 4c 24 28                    mov       r9d, dword ptr [rsp + 0x28]
  +0x0446  44 89 64 24 10                    mov       dword ptr [rsp + 0x10], r12d
  +0x044b  4c 8b 44 24 48                    mov       r8, qword ptr [rsp + 0x48]
  +0x0450  48 8b 4c 24 50                    mov       rcx, qword ptr [rsp + 0x50]
  +0x0455  48 89 5c 24 28                    mov       qword ptr [rsp + 0x28], rbx
  +0x045a  4c 8b 5c 24 58                    mov       r11, qword ptr [rsp + 0x58]
  +0x045f  8b 5c 24 30                       mov       ebx, dword ptr [rsp + 0x30]
  +0x0463  44 8b 74 24 60                    mov       r14d, dword ptr [rsp + 0x60]
  +0x0468  48 8b 6c 24 38                    mov       rbp, qword ptr [rsp + 0x38]
  +0x046d  4c 8b 64 24 40                    mov       r12, qword ptr [rsp + 0x40]
  +0x0472  4c 8b 7c 24 68                    mov       r15, qword ptr [rsp + 0x68]
  +0x0477  48 83 7c 24 28 00                 cmp       qword ptr [rsp + 0x28], 0
  +0x047d  0f 85 df fd ff ff                 jne       +0x0262
  +0x0483  e9 f7 fb ff ff                    jmp       +0x007f
  +0x0488  80 78 19 00                       cmp       byte ptr [rax + 0x19], 0
  +0x048c  0f 85 a8 00 00 00                 jne       +0x053a
  +0x0492  48 8b 86 80 00 00 00              mov       rax, qword ptr [rsi + 0x80]
  +0x0499  8b 74 24 18                       mov       esi, dword ptr [rsp + 0x18]
  +0x049d  44 89 4c 24 38                    mov       dword ptr [rsp + 0x38], r9d
  +0x04a2  4c 89 54 24 10                    mov       qword ptr [rsp + 0x10], r10
  +0x04a7  48 83 c0 20                       add       rax, 0x20
  +0x04ab  4c 89 5c 24 48                    mov       qword ptr [rsp + 0x48], r11
  +0x04b0  48 89 c7                          mov       rdi, rax
  +0x04b3  48 89 4c 24 40                    mov       qword ptr [rsp + 0x40], rcx
  +0x04b8  4c 89 44 24 30                    mov       qword ptr [rsp + 0x30], r8
  +0x04bd  48 89 44 24 28                    mov       qword ptr [rsp + 0x28], rax
  +0x04c2  e8 00 00 00 00                    call      <relocation> [+0x4c3 R_X86_64_PLT32 fib_lookup_good_nhc-4]
  +0x04c7  4c 8b 54 24 10                    mov       r10, qword ptr [rsp + 0x10]
  +0x04cc  44 8b 4c 24 38                    mov       r9d, dword ptr [rsp + 0x38]
  +0x04d1  84 c0                             test      al, al
  +0x04d3  0f 84 a6 fb ff ff                 je        +0x007f
  +0x04d9  c7 44 24 10 00 00 00 00           mov       dword ptr [rsp + 0x10], 0
  +0x04e1  4c 8b 44 24 30                    mov       r8, qword ptr [rsp + 0x30]
  +0x04e6  48 8b 4c 24 40                    mov       rcx, qword ptr [rsp + 0x40]
  +0x04eb  4c 8b 5c 24 48                    mov       r11, qword ptr [rsp + 0x48]
  +0x04f0  eb 85                             jmp       +0x0477
  +0x04f2  be 02 00 00 00                    mov       esi, 2
  +0x04f7  4c 89 5c 24 18                    mov       qword ptr [rsp + 0x18], r11
  +0x04fc  48 89 4c 24 08                    mov       qword ptr [rsp + 8], rcx
  +0x0501  4c 89 04 24                       mov       qword ptr [rsp], r8
  +0x0505  e8 00 00 00 00                    call      <relocation> [+0x506 R_X86_64_PLT32 refcount_warn_saturate-4]
  +0x050a  4c 8b 04 24                       mov       r8, qword ptr [rsp]
  +0x050e  48 8b 4c 24 08                    mov       rcx, qword ptr [rsp + 8]
  +0x0513  4c 8b 5c 24 18                    mov       r11, qword ptr [rsp + 0x18]
  +0x0518  e9 50 fd ff ff                    jmp       +0x026d
  +0x051d  4c 8b 54 24 10                    mov       r10, qword ptr [rsp + 0x10]
  +0x0522  44 8b 4c 24 28                    mov       r9d, dword ptr [rsp + 0x28]
  +0x0527  8b 5c 24 30                       mov       ebx, dword ptr [rsp + 0x30]
  +0x052b  48 8b 6c 24 38                    mov       rbp, qword ptr [rsp + 0x38]
  +0x0530  4c 8b 64 24 40                    mov       r12, qword ptr [rsp + 0x40]
  +0x0535  e9 45 fb ff ff                    jmp       +0x007f
  +0x053a  44 8b 35 00 00 00 00              mov       r14d, dword ptr [rip] [+0x53d R_X86_64_PC32 fib_props+44]
  +0x0541  e9 7f fb ff ff                    jmp       +0x00c5

fib_trie.o fib_lookup_good_nhc (101 bytes, .text+0x2b00)
  +0x0000  48 89 d1                          mov       rcx, rdx
  +0x0003  0f b6 57 0f                       movzx     edx, byte ptr [rdi + 0xf]
  +0x0007  31 c0                             xor       eax, eax
  +0x0009  f6 c2 01                          test      dl, 1
  +0x000c  74 05                             je        +0x0013
  +0x000e  e9 00 00 00 00                    jmp       <relocation> [+0xf R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0013  48 8b 07                          mov       rax, qword ptr [rdi]
  +0x0016  48 8b 80 08 04 00 00              mov       rax, qword ptr [rax + 0x408]
  +0x001d  48 85 c0                          test      rax, rax
  +0x0020  74 15                             je        +0x0037
  +0x0022  4c 8b 05 00 00 00 00              mov       r8, qword ptr [rip] [+0x25 R_X86_64_PC32 init_net+1260]
  +0x0029  45 8b 40 78                       mov       r8d, dword ptr [r8 + 0x78]
  +0x002d  45 85 c0                          test      r8d, r8d
  +0x0030  74 1b                             je        +0x004d
  +0x0032  83 e2 10                          and       edx, 0x10
  +0x0035  75 22                             jne       +0x0059
  +0x0037  8b 11                             mov       edx, dword ptr [rcx]
  +0x0039  b8 01 00 00 00                    mov       eax, 1
  +0x003e  85 d2                             test      edx, edx
  +0x0040  74 cc                             je        +0x000e
  +0x0042  39 57 08                          cmp       dword ptr [rdi + 8], edx
  +0x0045  0f 94 c0                          sete      al
  +0x0048  e9 00 00 00 00                    jmp       <relocation> [+0x49 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x004d  8b 80 38 01 00 00                 mov       eax, dword ptr [rax + 0x138]
  +0x0053  85 c0                             test      eax, eax
  +0x0055  74 e0                             je        +0x0037
  +0x0057  eb d9                             jmp       +0x0032
  +0x0059  31 c0                             xor       eax, eax
  +0x005b  83 e6 02                          and       esi, 2
  +0x005e  75 d7                             jne       +0x0037
  +0x0060  e9 00 00 00 00                    jmp       <relocation> [+0x61 R_X86_64_PLT32 __x86_return_thunk-4]

fib_frontend.o fib_get_table (62 bytes, .text+0x1060)
  +0x0000  85 f6                             test      esi, esi
  +0x0002  74 2e                             je        +0x0032
  +0x0004  40 0f b6 c6                       movzx     eax, sil
  +0x0008  48 c1 e0 03                       shl       rax, 3
  +0x000c  48 03 87 48 05 00 00              add       rax, qword ptr [rdi + 0x548]
  +0x0013  eb 10                             jmp       +0x0025
  +0x0015  66 66 2e 0f 1f 84 00 00 00 00 00  nop       word ptr cs:[rax + rax]
  +0x0020  39 70 10                          cmp       dword ptr [rax + 0x10], esi
  +0x0023  74 08                             je        +0x002d
  +0x0025  48 8b 00                          mov       rax, qword ptr [rax]
  +0x0028  48 85 c0                          test      rax, rax
  +0x002b  75 f3                             jne       +0x0020
  +0x002d  e9 00 00 00 00                    jmp       <relocation> [+0x2e R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0032  b8 f0 07 00 00                    mov       eax, 0x7f0
  +0x0037  be fe 00 00 00                    mov       esi, 0xfe
  +0x003c  eb ce                             jmp       +0x000c

fib_semantics.o fib_select_multipath (748 bytes, .text+0x35a0)
  +0x0000  41 57                             push      r15
  +0x0002  48 89 d0                          mov       rax, rdx
  +0x0005  49 89 f9                          mov       r9, rdi
  +0x0008  41 89 f2                          mov       r10d, esi
  +0x000b  41 56                             push      r14
  +0x000d  41 55                             push      r13
  +0x000f  41 54                             push      r12
  +0x0011  55                                push      rbp
  +0x0012  53                                push      rbx
  +0x0013  48 83 ec 20                       sub       rsp, 0x20
  +0x0017  4c 8b 6f 18                       mov       r13, qword ptr [rdi + 0x18]
  +0x001b  49 8b 55 68                       mov       rdx, qword ptr [r13 + 0x68]
  +0x001f  48 85 d2                          test      rdx, rdx
  +0x0022  0f 85 88 02 00 00                 jne       +0x02b0
  +0x0028  49 8b 7d 30                       mov       rdi, qword ptr [r13 + 0x30]
  +0x002c  44 0f b6 87 c8 06 00 00           movzx     r8d, byte ptr [rdi + 0x6c8]
  +0x0034  48 85 c0                          test      rax, rax
  +0x0037  0f 84 64 02 00 00                 je        +0x02a1
  +0x003d  44 8b 70 28                       mov       r14d, dword ptr [rax + 0x28]
  +0x0041  c7 04 24 00 00 00 00              mov       dword ptr [rsp], 0
  +0x0048  45 85 f6                          test      r14d, r14d
  +0x004b  0f 85 2a 02 00 00                 jne       +0x027b
  +0x0051  48 89 7c 24 18                    mov       qword ptr [rsp + 0x18], rdi
  +0x0056  49 8d 9d 80 00 00 00              lea       rbx, [r13 + 0x80]
  +0x005d  31 ed                             xor       ebp, ebp
  +0x005f  41 bf ff ff ff ff                 mov       r15d, 0xffffffff
  +0x0065  48 85 d2                          test      rdx, rdx
  +0x0068  0f 85 00 01 00 00                 jne       +0x016e
  +0x006e  41 8b 45 60                       mov       eax, dword ptr [r13 + 0x60]
  +0x0072  39 c5                             cmp       ebp, eax
  +0x0074  73 36                             jae       +0x00ac
  +0x0076  44 8b 63 2c                       mov       r12d, dword ptr [rbx + 0x2c]
  +0x007a  41 83 fc ff                       cmp       r12d, -1
  +0x007e  0f 84 da 00 00 00                 je        +0x015e
  +0x0084  45 84 c0                          test      r8b, r8b
  +0x0087  75 36                             jne       +0x00bf
  +0x0089  45 85 f6                          test      r14d, r14d
  +0x008c  0f 85 05 01 00 00                 jne       +0x0197
  +0x0092  45 39 e2                          cmp       r10d, r12d
  +0x0095  0f 8f 71 01 00 00                 jg        +0x020c
  +0x009b  45 85 ff                          test      r15d, r15d
  +0x009e  0f 8f b6 00 00 00                 jg        +0x015a
  +0x00a4  41 88 69 05                       mov       byte ptr [r9 + 5], bpl
  +0x00a8  49 89 59 10                       mov       qword ptr [r9 + 0x10], rbx
  +0x00ac  48 83 c4 20                       add       rsp, 0x20
  +0x00b0  5b                                pop       rbx
  +0x00b1  5d                                pop       rbp
  +0x00b2  41 5c                             pop       r12
  +0x00b4  41 5d                             pop       r13
  +0x00b6  41 5e                             pop       r14
  +0x00b8  41 5f                             pop       r15
  +0x00ba  e9 00 00 00 00                    jmp       <relocation> [+0xbb R_X86_64_PLT32 __x86_return_thunk-4]
  +0x00bf  80 7b 0c fd                       cmp       byte ptr [rbx + 0xc], 0xfd
  +0x00c3  75 c4                             jne       +0x0089
  +0x00c5  65 48 ff 05 00 00 00 00           inc       qword ptr gs:[rip] [+0xc9 R_X86_64_PC32 __preempt_count-4]
  +0x00cd  80 7b 0e 02                       cmp       byte ptr [rbx + 0xe], 2
  +0x00d1  0f 85 b2 01 00 00                 jne       +0x0289
  +0x00d7  48 8b 13                          mov       rdx, qword ptr [rbx]
  +0x00da  31 f6                             xor       esi, esi
  +0x00dc  f6 82 a8 00 00 00 18              test      byte ptr [rdx + 0xa8], 0x18
  +0x00e3  75 03                             jne       +0x00e8
  +0x00e5  8b 73 18                          mov       esi, dword ptr [rbx + 0x18]
  +0x00e8  48 89 d0                          mov       rax, rdx
  +0x00eb  48 8b 3d 00 00 00 00              mov       rdi, qword ptr [rip] [+0xee R_X86_64_PC32 arp_tbl+572]
  +0x00f2  b9 20 00 00 00                    mov       ecx, 0x20
  +0x00f7  48 c1 e8 20                       shr       rax, 0x20
  +0x00fb  48 31 d0                          xor       rax, rdx
  +0x00fe  2b 4f 08                          sub       ecx, dword ptr [rdi + 8]
  +0x0101  31 f0                             xor       eax, esi
  +0x0103  0f af 47 0c                       imul      eax, dword ptr [rdi + 0xc]
  +0x0107  d3 e8                             shr       eax, cl
  +0x0109  48 8b 0f                          mov       rcx, qword ptr [rdi]
  +0x010c  48 8d 04 c1                       lea       rax, [rcx + rax*8]
  +0x0110  0f 1f 44 00 00                    nop       dword ptr [rax + rax]
  +0x0115  66 66 2e 0f 1f 84 00 00 00 00 00  nop       word ptr cs:[rax + rax]
  +0x0120  48 8b 00                          mov       rax, qword ptr [rax]
  +0x0123  48 85 c0                          test      rax, rax
  +0x0126  0f 84 5d 01 00 00                 je        +0x0289
  +0x012c  48 3b 90 80 01 00 00              cmp       rdx, qword ptr [rax + 0x180]
  +0x0133  75 eb                             jne       +0x0120
  +0x0135  39 b0 88 01 00 00                 cmp       dword ptr [rax + 0x188], esi
  +0x013b  75 e3                             jne       +0x0120
  +0x013d  0f b6 80 9c 00 00 00              movzx     eax, byte ptr [rax + 0x9c]
  +0x0144  65 48 ff 0d 00 00 00 00           dec       qword ptr gs:[rip] [+0x148 R_X86_64_PC32 __preempt_count-4]
  +0x014c  0f 84 90 01 00 00                 je        +0x02e2
  +0x0152  a8 de                             test      al, 0xde
  +0x0154  0f 85 2f ff ff ff                 jne       +0x0089
  +0x015a  49 8b 55 68                       mov       rdx, qword ptr [r13 + 0x68]
  +0x015e  48 83 c3 68                       add       rbx, 0x68
  +0x0162  83 c5 01                          add       ebp, 1
  +0x0165  48 85 d2                          test      rdx, rdx
  +0x0168  0f 84 00 ff ff ff                 je        +0x006e
  +0x016e  b8 01 00 00 00                    mov       eax, 1
  +0x0173  80 7a 66 00                       cmp       byte ptr [rdx + 0x66], 0
  +0x0177  0f 84 f5 fe ff ff                 je        +0x0072
  +0x017d  48 8b 8a 80 00 00 00              mov       rcx, qword ptr [rdx + 0x80]
  +0x0184  80 79 0a 00                       cmp       byte ptr [rcx + 0xa], 0
  +0x0188  0f 84 e4 fe ff ff                 je        +0x0072
  +0x018e  0f b7 41 08                       movzx     eax, word ptr [rcx + 8]
  +0x0192  e9 db fe ff ff                    jmp       +0x0072
  +0x0197  8b 43 64                          mov       eax, dword ptr [rbx + 0x64]
  +0x019a  39 04 24                          cmp       dword ptr [rsp], eax
  +0x019d  0f 84 8f 00 00 00                 je        +0x0232
  +0x01a3  80 7b 0d 02                       cmp       byte ptr [rbx + 0xd], 2
  +0x01a7  41 0f b6 55 46                    movzx     edx, byte ptr [r13 + 0x46]
  +0x01ac  44 89 54 24 14                    mov       dword ptr [rsp + 0x14], r10d
  +0x01b1  4c 89 4c 24 08                    mov       qword ptr [rsp + 8], r9
  +0x01b6  44 88 44 24 13                    mov       byte ptr [rsp + 0x13], r8b
  +0x01bb  0f 84 89 00 00 00                 je        +0x024a
  +0x01c1  48 8b 3b                          mov       rdi, qword ptr [rbx]
  +0x01c4  31 f6                             xor       esi, esi
  +0x01c6  e8 00 00 00 00                    call      <relocation> [+0x1c7 R_X86_64_PLT32 inet_select_addr-4]
  +0x01cb  44 0f b6 44 24 13                 movzx     r8d, byte ptr [rsp + 0x13]
  +0x01d1  4c 8b 4c 24 08                    mov       r9, qword ptr [rsp + 8]
  +0x01d6  44 8b 54 24 14                    mov       r10d, dword ptr [rsp + 0x14]
  +0x01db  41 39 c6                          cmp       r14d, eax
  +0x01de  74 5a                             je        +0x023a
  +0x01e0  45 39 e2                          cmp       r10d, r12d
  +0x01e3  7f 27                             jg        +0x020c
  +0x01e5  45 85 ff                          test      r15d, r15d
  +0x01e8  0f 8f 6c ff ff ff                 jg        +0x015a
  +0x01ee  41 88 69 05                       mov       byte ptr [r9 + 5], bpl
  +0x01f2  41 bf 01 00 00 00                 mov       r15d, 1
  +0x01f8  83 c5 01                          add       ebp, 1
  +0x01fb  49 89 59 10                       mov       qword ptr [r9 + 0x10], rbx
  +0x01ff  48 83 c3 68                       add       rbx, 0x68
  +0x0203  49 8b 55 68                       mov       rdx, qword ptr [r13 + 0x68]
  +0x0207  e9 59 ff ff ff                    jmp       +0x0165
  +0x020c  31 c0                             xor       eax, eax
  +0x020e  41 39 c7                          cmp       r15d, eax
  +0x0211  0f 8d 43 ff ff ff                 jge       +0x015a
  +0x0217  41 88 69 05                       mov       byte ptr [r9 + 5], bpl
  +0x021b  41 89 c7                          mov       r15d, eax
  +0x021e  83 c5 01                          add       ebp, 1
  +0x0221  49 89 59 10                       mov       qword ptr [r9 + 0x10], rbx
  +0x0225  48 83 c3 68                       add       rbx, 0x68
  +0x0229  49 8b 55 68                       mov       rdx, qword ptr [r13 + 0x68]
  +0x022d  e9 33 ff ff ff                    jmp       +0x0165
  +0x0232  8b 43 60                          mov       eax, dword ptr [rbx + 0x60]
  +0x0235  41 39 c6                          cmp       r14d, eax
  +0x0238  75 a6                             jne       +0x01e0
  +0x023a  45 39 e2                          cmp       r10d, r12d
  +0x023d  0f 8e 61 fe ff ff                 jle       +0x00a4
  +0x0243  b8 02 00 00 00                    mov       eax, 2
  +0x0248  eb c4                             jmp       +0x020e
  +0x024a  8b 73 18                          mov       esi, dword ptr [rbx + 0x18]
  +0x024d  48 8b 3b                          mov       rdi, qword ptr [rbx]
  +0x0250  e8 00 00 00 00                    call      <relocation> [+0x251 R_X86_64_PLT32 inet_select_addr-4]
  +0x0255  48 8b 74 24 18                    mov       rsi, qword ptr [rsp + 0x18]
  +0x025a  44 8b 54 24 14                    mov       r10d, dword ptr [rsp + 0x14]
  +0x025f  4c 8b 4c 24 08                    mov       r9, qword ptr [rsp + 8]
  +0x0264  44 0f b6 44 24 13                 movzx     r8d, byte ptr [rsp + 0x13]
  +0x026a  89 43 60                          mov       dword ptr [rbx + 0x60], eax
  +0x026d  8b 96 a4 06 00 00                 mov       edx, dword ptr [rsi + 0x6a4]
  +0x0273  89 53 64                          mov       dword ptr [rbx + 0x64], edx
  +0x0276  e9 60 ff ff ff                    jmp       +0x01db
  +0x027b  8b 87 a4 06 00 00                 mov       eax, dword ptr [rdi + 0x6a4]
  +0x0281  89 04 24                          mov       dword ptr [rsp], eax
  +0x0284  e9 c8 fd ff ff                    jmp       +0x0051
  +0x0289  65 48 ff 0d 00 00 00 00           dec       qword ptr gs:[rip] [+0x28d R_X86_64_PC32 __preempt_count-4]
  +0x0291  0f 85 f2 fd ff ff                 jne       +0x0089
  +0x0297  e8 00 00 00 00                    call      <relocation> [+0x298 R_X86_64_PLT32 preempt_schedule_thunk-4]
  +0x029c  e9 e8 fd ff ff                    jmp       +0x0089
  +0x02a1  c7 04 24 00 00 00 00              mov       dword ptr [rsp], 0
  +0x02a8  45 31 f6                          xor       r14d, r14d
  +0x02ab  e9 a1 fd ff ff                    jmp       +0x0051
  +0x02b0  48 89 3c 24                       mov       qword ptr [rsp], rdi
  +0x02b4  48 89 d7                          mov       rdi, rdx
  +0x02b7  e8 00 00 00 00                    call      <relocation> [+0x2b8 R_X86_64_PLT32 nexthop_select_path-4]
  +0x02bc  4c 8b 0c 24                       mov       r9, qword ptr [rsp]
  +0x02c0  48 8b 80 80 00 00 00              mov       rax, qword ptr [rax + 0x80]
  +0x02c7  48 83 c0 20                       add       rax, 0x20
  +0x02cb  49 89 41 10                       mov       qword ptr [r9 + 0x10], rax
  +0x02cf  48 83 c4 20                       add       rsp, 0x20
  +0x02d3  5b                                pop       rbx
  +0x02d4  5d                                pop       rbp
  +0x02d5  41 5c                             pop       r12
  +0x02d7  41 5d                             pop       r13
  +0x02d9  41 5e                             pop       r14
  +0x02db  41 5f                             pop       r15
  +0x02dd  e9 00 00 00 00                    jmp       <relocation> [+0x2de R_X86_64_PLT32 __x86_return_thunk-4]
  +0x02e2  e8 00 00 00 00                    call      <relocation> [+0x2e3 R_X86_64_PLT32 preempt_schedule_thunk-4]
  +0x02e7  e9 66 fe ff ff                    jmp       +0x0152

filter.o bpf_skb_fib_lookup (221 bytes, .text+0xa5f0)
  +0x0000  81 f9 ff 00 00 00                 cmp       ecx, 0xff
  +0x0006  77 3d                             ja        +0x0045
  +0x0008  83 fa 3f                          cmp       edx, 0x3f
  +0x000b  76 38                             jbe       +0x0045
  +0x000d  49 89 f8                          mov       r8, rdi
  +0x0010  89 cf                             mov       edi, ecx
  +0x0012  f6 c1 80                          test      cl, 0x80
  +0x0015  75 1d                             jne       +0x0034
  +0x0017  83 e1 40                          and       ecx, 0x40
  +0x001a  48 c7 c0 ea ff ff ff              mov       rax, 0xffffffffffffffea
  +0x0021  75 0c                             jne       +0x002f
  +0x0023  48 c7 c0 9f ff ff ff              mov       rax, 0xffffffffffffff9f
  +0x002a  80 3e 02                          cmp       byte ptr [rsi], 2
  +0x002d  74 22                             je        +0x0051
  +0x002f  e9 00 00 00 00                    jmp       <relocation> [+0x30 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0034  48 c7 c0 ea ff ff ff              mov       rax, 0xffffffffffffffea
  +0x003b  f6 c1 0a                          test      cl, 0xa
  +0x003e  74 d7                             je        +0x0017
  +0x0040  e9 00 00 00 00                    jmp       <relocation> [+0x41 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0045  48 c7 c0 ea ff ff ff              mov       rax, 0xffffffffffffffea
  +0x004c  e9 00 00 00 00                    jmp       <relocation> [+0x4d R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0051  41 56                             push      r14
  +0x0053  48 89 f0                          mov       rax, rsi
  +0x0056  4d 89 c6                          mov       r14, r8
  +0x0059  53                                push      rbx
  +0x005a  48 89 f3                          mov       rbx, rsi
  +0x005d  48 83 ec 08                       sub       rsp, 8
  +0x0061  0f b7 4e 06                       movzx     ecx, word ptr [rsi + 6]
  +0x0065  89 fe                             mov       esi, edi
  +0x0067  48 89 c7                          mov       rdi, rax
  +0x006a  66 85 c9                          test      cx, cx
  +0x006d  89 0c 24                          mov       dword ptr [rsp], ecx
  +0x0070  0f 95 c2                          setne     dl
  +0x0073  0f b6 d2                          movzx     edx, dl
  +0x0076  e8 85 fa ff ff                    call      <bpf_ipv4_fib_lookup.constprop.0>
  +0x007b  85 c0                             test      eax, eax
  +0x007d  75 51                             jne       +0x00d0
  +0x007f  66 83 3c 24 00                    cmp       word ptr [rsp], 0
  +0x0084  75 4a                             jne       +0x00d0
  +0x0086  8b 73 08                          mov       esi, dword ptr [rbx + 8]
  +0x0089  48 c7 c7 00 00 00 00              mov       rdi, 0 [+0x8c R_X86_64_32S init_net+0]
  +0x0090  e8 00 00 00 00                    call      <relocation> [+0x91 R_X86_64_PLT32 dev_get_by_index_rcu-4]
  +0x0095  48 85 c0                          test      rax, rax
  +0x0098  74 3a                             je        +0x00d4
  +0x009a  4c 89 f6                          mov       rsi, r14
  +0x009d  48 89 c7                          mov       rdi, rax
  +0x00a0  48 89 04 24                       mov       qword ptr [rsp], rax
  +0x00a4  e8 00 00 00 00                    call      <relocation> [+0xa5 R_X86_64_PLT32 is_skb_forwardable-4]
  +0x00a9  48 8b 14 24                       mov       rdx, qword ptr [rsp]
  +0x00ad  83 f0 01                          xor       eax, 1
  +0x00b0  8b 52 38                          mov       edx, dword ptr [rdx + 0x38]
  +0x00b3  48 8d 04 c5 00 00 00 00           lea       rax, [rax*8]
  +0x00bb  25 f8 07 00 00                    and       eax, 0x7f8
  +0x00c0  66 89 53 06                       mov       word ptr [rbx + 6], dx
  +0x00c4  48 83 c4 08                       add       rsp, 8
  +0x00c8  5b                                pop       rbx
  +0x00c9  41 5e                             pop       r14
  +0x00cb  e9 00 00 00 00                    jmp       <relocation> [+0xcc R_X86_64_PLT32 __x86_return_thunk-4]
  +0x00d0  48 98                             cdqe
  +0x00d2  eb f0                             jmp       +0x00c4
  +0x00d4  48 c7 c0 ed ff ff ff              mov       rax, 0xffffffffffffffed
  +0x00db  eb e7                             jmp       +0x00c4

filter.o bpf_ipv4_fib_lookup.constprop.0 (1261 bytes, .text+0xa0f0)
  +0x0000  55                                push      rbp
  +0x0001  31 c0                             xor       eax, eax
  +0x0003  b9 06 00 00 00                    mov       ecx, 6
  +0x0008  48 89 e5                          mov       rbp, rsp
  +0x000b  41 57                             push      r15
  +0x000d  41 89 d7                          mov       r15d, edx
  +0x0010  41 56                             push      r14
  +0x0012  49 89 fe                          mov       r14, rdi
  +0x0015  41 55                             push      r13
  +0x0017  41 54                             push      r12
  +0x0019  53                                push      rbx
  +0x001a  89 f3                             mov       ebx, esi
  +0x001c  48 83 c4 80                       add       rsp, -0x80
  +0x0020  4c 8d 64 24 18                    lea       r12, [rsp + 0x18]
  +0x0025  4c 8d 6c 24 48                    lea       r13, [rsp + 0x48]
  +0x002a  4c 89 e7                          mov       rdi, r12
  +0x002d  f3 48 ab                          rep stosq qword ptr [rdi], rax
  +0x0030  b9 07 00 00 00                    mov       ecx, 7
  +0x0035  4c 89 ef                          mov       rdi, r13
  +0x0038  f3 48 ab                          rep stosq qword ptr [rdi], rax
  +0x003b  48 c7 c7 00 00 00 00              mov       rdi, 0 [+0x3e R_X86_64_32S init_net+0]
  +0x0042  41 8b 76 08                       mov       esi, dword ptr [r14 + 8]
  +0x0046  e8 00 00 00 00                    call      <relocation> [+0x47 R_X86_64_PLT32 dev_get_by_index_rcu-4]
  +0x004b  48 85 c0                          test      rax, rax
  +0x004e  0f 84 56 03 00 00                 je        +0x03aa
  +0x0054  89 da                             mov       edx, ebx
  +0x0056  81 e2 80 00 00 00                 and       edx, 0x80
  +0x005c  89 54 24 14                       mov       dword ptr [rsp + 0x14], edx
  +0x0060  74 35                             je        +0x0097
  +0x0062  41 0f b7 46 30                    movzx     eax, word ptr [r14 + 0x30]
  +0x0067  66 3d 81 00                       cmp       ax, 0x81
  +0x006b  0f 84 11 01 00 00                 je        +0x0182
  +0x0071  41 b8 ea ff ff ff                 mov       r8d, 0xffffffea
  +0x0077  66 3d 88 a8                       cmp       ax, 0xa888
  +0x007b  0f 84 01 01 00 00                 je        +0x0182
  +0x0081  48 83 ec 80                       sub       rsp, -0x80
  +0x0085  44 89 c0                          mov       eax, r8d
  +0x0088  5b                                pop       rbx
  +0x0089  41 5c                             pop       r12
  +0x008b  41 5d                             pop       r13
  +0x008d  41 5e                             pop       r14
  +0x008f  41 5f                             pop       r15
  +0x0091  5d                                pop       rbp
  +0x0092  e9 00 00 00 00                    jmp       <relocation> [+0x93 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0097  48 8b 90 08 04 00 00              mov       rdx, qword ptr [rax + 0x408]
  +0x009e  48 85 d2                          test      rdx, rdx
  +0x00a1  0f 84 0e 03 00 00                 je        +0x03b5
  +0x00a7  8b 92 c8 00 00 00                 mov       edx, dword ptr [rdx + 0xc8]
  +0x00ad  85 d2                             test      edx, edx
  +0x00af  0f 84 00 03 00 00                 je        +0x03b5
  +0x00b5  f6 c3 02                          test      bl, 2
  +0x00b8  0f 85 cf 00 00 00                 jne       +0x018d
  +0x00be  8b 90 d8 00 00 00                 mov       edx, dword ptr [rax + 0xd8]
  +0x00c4  31 c0                             xor       eax, eax
  +0x00c6  89 44 24 48                       mov       dword ptr [rsp + 0x48], eax
  +0x00ca  41 0f b6 46 0c                    movzx     eax, byte ptr [r14 + 0xc]
  +0x00cf  89 54 24 4c                       mov       dword ptr [rsp + 0x4c], edx
  +0x00d3  83 e0 fc                          and       eax, 0xfffffffc
  +0x00d6  c6 44 24 59 00                    mov       byte ptr [rsp + 0x59], 0
  +0x00db  88 44 24 58                       mov       byte ptr [rsp + 0x58], al
  +0x00df  c6 44 24 5b 00                    mov       byte ptr [rsp + 0x5b], 0
  +0x00e4  41 0f b6 46 01                    movzx     eax, byte ptr [r14 + 1]
  +0x00e9  88 44 24 5a                       mov       byte ptr [rsp + 0x5a], al
  +0x00ed  41 8b 46 20                       mov       eax, dword ptr [r14 + 0x20]
  +0x00f1  89 44 24 74                       mov       dword ptr [rsp + 0x74], eax
  +0x00f5  41 8b 46 10                       mov       eax, dword ptr [r14 + 0x10]
  +0x00f9  89 44 24 70                       mov       dword ptr [rsp + 0x70], eax
  +0x00fd  41 0f b7 46 02                    movzx     eax, word ptr [r14 + 2]
  +0x0102  66 89 44 24 7a                    mov       word ptr [rsp + 0x7a], ax
  +0x0107  41 0f b7 46 04                    movzx     eax, word ptr [r14 + 4]
  +0x010c  c7 44 24 64 00 00 00 00           mov       dword ptr [rsp + 0x64], 0
  +0x0114  66 89 44 24 78                    mov       word ptr [rsp + 0x78], ax
  +0x0119  f6 c3 01                          test      bl, 1
  +0x011c  74 7d                             je        +0x019b
  +0x011e  be fe 00 00 00                    mov       esi, 0xfe
  +0x0123  f6 c3 08                          test      bl, 8
  +0x0126  74 0c                             je        +0x0134
  +0x0128  41 8b 76 30                       mov       esi, dword ptr [r14 + 0x30]
  +0x012c  41 c7 46 30 00 00 00 00           mov       dword ptr [r14 + 0x30], 0
  +0x0134  48 c7 c7 00 00 00 00              mov       rdi, 0 [+0x137 R_X86_64_32S init_net+0]
  +0x013b  e8 00 00 00 00                    call      <relocation> [+0x13c R_X86_64_PLT32 fib_get_table-4]
  +0x0140  48 85 c0                          test      rax, rax
  +0x0143  74 3d                             je        +0x0182
  +0x0145  b9 01 00 00 00                    mov       ecx, 1
  +0x014a  4c 89 e2                          mov       rdx, r12
  +0x014d  4c 89 ee                          mov       rsi, r13
  +0x0150  48 89 c7                          mov       rdi, rax
  +0x0153  e8 00 00 00 00                    call      <relocation> [+0x154 R_X86_64_PLT32 fib_table_lookup-4]
  +0x0158  41 89 c0                          mov       r8d, eax
  +0x015b  45 85 c0                          test      r8d, r8d
  +0x015e  0f 84 ed 00 00 00                 je        +0x0251
  +0x0164  41 83 f8 ea                       cmp       r8d, -0x16
  +0x0168  0f 84 aa 02 00 00                 je        +0x0418
  +0x016e  41 83 f8 8f                       cmp       r8d, -0x71
  +0x0172  0f 84 ee 02 00 00                 je        +0x0466
  +0x0178  41 83 f8 f3                       cmp       r8d, -0xd
  +0x017c  0f 84 3e 02 00 00                 je        +0x03c0
  +0x0182  41 b8 04 00 00 00                 mov       r8d, 4
  +0x0188  e9 f4 fe ff ff                    jmp       +0x0081
  +0x018d  41 8b 46 08                       mov       eax, dword ptr [r14 + 8]
  +0x0191  ba 01 00 00 00                    mov       edx, 1
  +0x0196  e9 2b ff ff ff                    jmp       +0x00c6
  +0x019b  89 d8                             mov       eax, ebx
  +0x019d  83 e0 20                          and       eax, 0x20
  +0x01a0  74 04                             je        +0x01a6
  +0x01a2  41 8b 46 34                       mov       eax, dword ptr [r14 + 0x34]
  +0x01a6  80 3d 00 00 00 00 00              cmp       byte ptr [rip], 0 [+0x1a8 R_X86_64_PC32 init_net+1339]
  +0x01ad  89 44 24 54                       mov       dword ptr [rsp + 0x54], eax
  +0x01b1  48 c7 44 24 68 00 00 00 00        mov       qword ptr [rsp + 0x68], 0
  +0x01ba  48 c7 44 24 5c 00 00 00 00        mov       qword ptr [rsp + 0x5c], 0
  +0x01c3  0f 85 30 02 00 00                 jne       +0x03f9
  +0x01c9  65 48 ff 05 00 00 00 00           inc       qword ptr gs:[rip] [+0x1cd R_X86_64_PC32 __preempt_count-4]
  +0x01d1  48 8b 3d 00 00 00 00              mov       rdi, qword ptr [rip] [+0x1d4 R_X86_64_PC32 init_net+1316]
  +0x01d8  c7 44 24 20 00 00 00 00           mov       dword ptr [rsp + 0x20], 0
  +0x01e0  48 85 ff                          test      rdi, rdi
  +0x01e3  74 18                             je        +0x01fd
  +0x01e5  b9 01 00 00 00                    mov       ecx, 1
  +0x01ea  4c 89 e2                          mov       rdx, r12
  +0x01ed  4c 89 ee                          mov       rsi, r13
  +0x01f0  e8 00 00 00 00                    call      <relocation> [+0x1f1 R_X86_64_PLT32 fib_table_lookup-4]
  +0x01f5  41 89 c0                          mov       r8d, eax
  +0x01f8  83 f8 f5                          cmp       eax, -0xb
  +0x01fb  75 24                             jne       +0x0221
  +0x01fd  48 8b 3d 00 00 00 00              mov       rdi, qword ptr [rip] [+0x200 R_X86_64_PC32 init_net+1324]
  +0x0204  48 85 ff                          test      rdi, rdi
  +0x0207  74 30                             je        +0x0239
  +0x0209  b9 01 00 00 00                    mov       ecx, 1
  +0x020e  4c 89 e2                          mov       rdx, r12
  +0x0211  4c 89 ee                          mov       rsi, r13
  +0x0214  e8 00 00 00 00                    call      <relocation> [+0x215 R_X86_64_PLT32 fib_table_lookup-4]
  +0x0219  41 89 c0                          mov       r8d, eax
  +0x021c  83 f8 f5                          cmp       eax, -0xb
  +0x021f  74 18                             je        +0x0239
  +0x0221  65 48 ff 0d 00 00 00 00           dec       qword ptr gs:[rip] [+0x225 R_X86_64_PC32 __preempt_count-4]
  +0x0229  0f 85 2c ff ff ff                 jne       +0x015b
  +0x022f  e8 00 00 00 00                    call      <relocation> [+0x230 R_X86_64_PLT32 preempt_schedule_thunk-4]
  +0x0234  e9 22 ff ff ff                    jmp       +0x015b
  +0x0239  65 48 ff 0d 00 00 00 00           dec       qword ptr gs:[rip] [+0x23d R_X86_64_PC32 __preempt_count-4]
  +0x0241  0f 85 3b ff ff ff                 jne       +0x0182
  +0x0247  e8 00 00 00 00                    call      <relocation> [+0x248 R_X86_64_PLT32 preempt_schedule_thunk-4]
  +0x024c  e9 31 ff ff ff                    jmp       +0x0182
  +0x0251  80 7c 24 1e 01                    cmp       byte ptr [rsp + 0x1e], 1
  +0x0256  0f 85 26 ff ff ff                 jne       +0x0182
  +0x025c  48 8b 44 24 30                    mov       rax, qword ptr [rsp + 0x30]
  +0x0261  48 8b 50 68                       mov       rdx, qword ptr [rax + 0x68]
  +0x0265  48 85 d2                          test      rdx, rdx
  +0x0268  0f 85 42 02 00 00                 jne       +0x04b0
  +0x026e  8b 40 60                          mov       eax, dword ptr [rax + 0x60]
  +0x0271  83 f8 01                          cmp       eax, 1
  +0x0274  0f 87 51 01 00 00                 ja        +0x03cb
  +0x027a  31 d2                             xor       edx, edx
  +0x027c  45 84 ff                          test      r15b, r15b
  +0x027f  0f 85 9e 01 00 00                 jne       +0x0423
  +0x0285  48 8b 4c 24 28                    mov       rcx, qword ptr [rsp + 0x28]
  +0x028a  48 83 79 10 00                    cmp       qword ptr [rcx + 0x10], 0
  +0x028f  0f 85 59 01 00 00                 jne       +0x03ee
  +0x0295  48 8b 44 24 30                    mov       rax, qword ptr [rsp + 0x30]
  +0x029a  4c 8b 29                          mov       r13, qword ptr [rcx]
  +0x029d  8b 40 50                          mov       eax, dword ptr [rax + 0x50]
  +0x02a0  41 89 46 0c                       mov       dword ptr [r14 + 0xc], eax
  +0x02a4  41 8b 85 d8 00 00 00              mov       eax, dword ptr [r13 + 0xd8]
  +0x02ab  41 89 46 08                       mov       dword ptr [r14 + 8], eax
  +0x02af  f6 c3 10                          test      bl, 0x10
  +0x02b2  0f 85 b9 01 00 00                 jne       +0x0471
  +0x02b8  0f b6 41 0e                       movzx     eax, byte ptr [rcx + 0xe]
  +0x02bc  3c 0a                             cmp       al, 0xa
  +0x02be  0f 84 10 02 00 00                 je        +0x04d4
  +0x02c4  84 c0                             test      al, al
  +0x02c6  0f 84 8c 01 00 00                 je        +0x0458
  +0x02cc  8b 41 18                          mov       eax, dword ptr [rcx + 0x18]
  +0x02cf  41 89 46 20                       mov       dword ptr [r14 + 0x20], eax
  +0x02d3  83 e3 04                          and       ebx, 4
  +0x02d6  0f 85 b4 00 00 00                 jne       +0x0390
  +0x02dc  80 79 0e 0a                       cmp       byte ptr [rcx + 0xe], 0xa
  +0x02e0  0f 84 bf 01 00 00                 je        +0x04a5
  +0x02e6  41 f6 85 a8 00 00 00 18           test      byte ptr [r13 + 0xa8], 0x18
  +0x02ee  75 08                             jne       +0x02f8
  +0x02f0  41 8b 46 20                       mov       eax, dword ptr [r14 + 0x20]
  +0x02f4  89 44 24 14                       mov       dword ptr [rsp + 0x14], eax
  +0x02f8  48 8b 35 00 00 00 00              mov       rsi, qword ptr [rip] [+0x2fb R_X86_64_PC32 arp_tbl+572]
  +0x02ff  4c 89 e8                          mov       rax, r13
  +0x0302  b9 20 00 00 00                    mov       ecx, 0x20
  +0x0307  48 c1 e8 20                       shr       rax, 0x20
  +0x030b  4c 31 e8                          xor       rax, r13
  +0x030e  33 44 24 14                       xor       eax, dword ptr [rsp + 0x14]
  +0x0312  2b 4e 08                          sub       ecx, dword ptr [rsi + 8]
  +0x0315  0f af 46 0c                       imul      eax, dword ptr [rsi + 0xc]
  +0x0319  d3 e8                             shr       eax, cl
  +0x031b  48 8b 0e                          mov       rcx, qword ptr [rsi]
  +0x031e  48 8d 04 c1                       lea       rax, [rcx + rax*8]
  +0x0322  0f 1f 00                          nop       dword ptr [rax]
  +0x0325  66 66 2e 0f 1f 84 00 00 00 00 00  nop       word ptr cs:[rax + rax]
  +0x0330  48 8b 00                          mov       rax, qword ptr [rax]
  +0x0333  48 85 c0                          test      rax, rax
  +0x0336  0f 84 69 01 00 00                 je        +0x04a5
  +0x033c  4c 3b a8 80 01 00 00              cmp       r13, qword ptr [rax + 0x180]
  +0x0343  75 eb                             jne       +0x0330
  +0x0345  8b 5c 24 14                       mov       ebx, dword ptr [rsp + 0x14]
  +0x0349  39 98 88 01 00 00                 cmp       dword ptr [rax + 0x188], ebx
  +0x034f  75 df                             jne       +0x0330
  +0x0351  0f b6 88 9c 00 00 00              movzx     ecx, byte ptr [rax + 0x9c]
  +0x0358  81 e1 de 00 00 00                 and       ecx, 0xde
  +0x035e  0f 84 41 01 00 00                 je        +0x04a5
  +0x0364  8b 88 b0 00 00 00                 mov       ecx, dword ptr [rax + 0xb0]
  +0x036a  41 89 4e 3a                       mov       dword ptr [r14 + 0x3a], ecx
  +0x036e  0f b7 80 b4 00 00 00              movzx     eax, word ptr [rax + 0xb4]
  +0x0375  66 41 89 46 3e                    mov       word ptr [r14 + 0x3e], ax
  +0x037a  49 8b 85 18 04 00 00              mov       rax, qword ptr [r13 + 0x418]
  +0x0381  8b 08                             mov       ecx, dword ptr [rax]
  +0x0383  41 89 4e 34                       mov       dword ptr [r14 + 0x34], ecx
  +0x0387  0f b7 40 04                       movzx     eax, word ptr [rax + 4]
  +0x038b  66 41 89 46 38                    mov       word ptr [r14 + 0x38], ax
  +0x0390  41 c7 46 30 00 00 00 00           mov       dword ptr [r14 + 0x30], 0
  +0x0398  85 d2                             test      edx, edx
  +0x039a  0f 84 e1 fc ff ff                 je        +0x0081
  +0x03a0  66 41 89 56 06                    mov       word ptr [r14 + 6], dx
  +0x03a5  e9 d7 fc ff ff                    jmp       +0x0081
  +0x03aa  41 b8 ed ff ff ff                 mov       r8d, 0xffffffed
  +0x03b0  e9 cc fc ff ff                    jmp       +0x0081
  +0x03b5  41 b8 05 00 00 00                 mov       r8d, 5
  +0x03bb  e9 c1 fc ff ff                    jmp       +0x0081
  +0x03c0  41 b8 03 00 00 00                 mov       r8d, 3
  +0x03c6  e9 b6 fc ff ff                    jmp       +0x0081
  +0x03cb  31 c9                             xor       ecx, ecx
  +0x03cd  4c 89 ea                          mov       rdx, r13
  +0x03d0  4c 89 e6                          mov       rsi, r12
  +0x03d3  48 c7 c7 00 00 00 00              mov       rdi, 0 [+0x3d6 R_X86_64_32S init_net+0]
  +0x03da  44 89 44 24 10                    mov       dword ptr [rsp + 0x10], r8d
  +0x03df  e8 00 00 00 00                    call      <relocation> [+0x3e0 R_X86_64_PLT32 fib_select_path-4]
  +0x03e4  44 8b 44 24 10                    mov       r8d, dword ptr [rsp + 0x10]
  +0x03e9  e9 8c fe ff ff                    jmp       +0x027a
  +0x03ee  41 b8 06 00 00 00                 mov       r8d, 6
  +0x03f4  e9 88 fc ff ff                    jmp       +0x0081
  +0x03f9  b9 01 00 00 00                    mov       ecx, 1
  +0x03fe  4c 89 e2                          mov       rdx, r12
  +0x0401  4c 89 ee                          mov       rsi, r13
  +0x0404  48 c7 c7 00 00 00 00              mov       rdi, 0 [+0x407 R_X86_64_32S init_net+0]
  +0x040b  e8 00 00 00 00                    call      <relocation> [+0x40c R_X86_64_PLT32 __fib_lookup-4]
  +0x0410  41 89 c0                          mov       r8d, eax
  +0x0413  e9 43 fd ff ff                    jmp       +0x015b
  +0x0418  41 b8 01 00 00 00                 mov       r8d, 1
  +0x041e  e9 5e fc ff ff                    jmp       +0x0081
  +0x0423  41 8b 76 20                       mov       esi, dword ptr [r14 + 0x20]
  +0x0427  4c 89 e7                          mov       rdi, r12
  +0x042a  44 89 44 24 10                    mov       dword ptr [rsp + 0x10], r8d
  +0x042f  e8 00 00 00 00                    call      <relocation> [+0x430 R_X86_64_PLT32 ip_mtu_from_fib_result-4]
  +0x0434  44 8b 44 24 10                    mov       r8d, dword ptr [rsp + 0x10]
  +0x0439  89 c2                             mov       edx, eax
  +0x043b  41 0f b7 46 06                    movzx     eax, word ptr [r14 + 6]
  +0x0440  39 c2                             cmp       edx, eax
  +0x0442  0f 83 3d fe ff ff                 jae       +0x0285
  +0x0448  66 41 89 56 06                    mov       word ptr [r14 + 6], dx
  +0x044d  41 b8 08 00 00 00                 mov       r8d, 8
  +0x0453  e9 29 fc ff ff                    jmp       +0x0081
  +0x0458  83 e3 04                          and       ebx, 4
  +0x045b  0f 84 85 fe ff ff                 je        +0x02e6
  +0x0461  e9 2a ff ff ff                    jmp       +0x0390
  +0x0466  41 b8 02 00 00 00                 mov       r8d, 2
  +0x046c  e9 10 fc ff ff                    jmp       +0x0081
  +0x0471  4c 89 e6                          mov       rsi, r12
  +0x0474  48 c7 c7 00 00 00 00              mov       rdi, 0 [+0x477 R_X86_64_32S init_net+0]
  +0x047b  44 89 44 24 04                    mov       dword ptr [rsp + 4], r8d
  +0x0480  48 89 4c 24 08                    mov       qword ptr [rsp + 8], rcx
  +0x0485  89 54 24 10                       mov       dword ptr [rsp + 0x10], edx
  +0x0489  e8 00 00 00 00                    call      <relocation> [+0x48a R_X86_64_PLT32 fib_result_prefsrc-4]
  +0x048e  44 8b 44 24 04                    mov       r8d, dword ptr [rsp + 4]
  +0x0493  48 8b 4c 24 08                    mov       rcx, qword ptr [rsp + 8]
  +0x0498  41 89 46 10                       mov       dword ptr [r14 + 0x10], eax
  +0x049c  8b 54 24 10                       mov       edx, dword ptr [rsp + 0x10]
  +0x04a0  e9 13 fe ff ff                    jmp       +0x02b8
  +0x04a5  41 b8 07 00 00 00                 mov       r8d, 7
  +0x04ab  e9 d1 fb ff ff                    jmp       +0x0081
  +0x04b0  80 7a 66 00                       cmp       byte ptr [rdx + 0x66], 0
  +0x04b4  0f 84 c0 fd ff ff                 je        +0x027a
  +0x04ba  48 8b 82 80 00 00 00              mov       rax, qword ptr [rdx + 0x80]
  +0x04c1  80 78 0a 00                       cmp       byte ptr [rax + 0xa], 0
  +0x04c5  0f 84 af fd ff ff                 je        +0x027a
  +0x04cb  0f b7 40 08                       movzx     eax, word ptr [rax + 8]
  +0x04cf  e9 9d fd ff ff                    jmp       +0x0271
  +0x04d4  41 c6 06 0a                       mov       byte ptr [r14], 0xa
  +0x04d8  48 8b 71 18                       mov       rsi, qword ptr [rcx + 0x18]
  +0x04dc  48 8b 79 20                       mov       rdi, qword ptr [rcx + 0x20]
  +0x04e0  49 89 76 20                       mov       qword ptr [r14 + 0x20], rsi
  +0x04e4  49 89 7e 28                       mov       qword ptr [r14 + 0x28], rdi
  +0x04e8  e9 e6 fd ff ff                    jmp       +0x02d3

filter.o bpf_xdp_fib_lookup (90 bytes, .text+0xa6e0)
  +0x0000  41 89 c8                          mov       r8d, ecx
  +0x0003  81 f9 ff 00 00 00                 cmp       ecx, 0xff
  +0x0009  77 2c                             ja        +0x0037
  +0x000b  83 fa 3f                          cmp       edx, 0x3f
  +0x000e  76 27                             jbe       +0x0037
  +0x0010  f6 c1 80                          test      cl, 0x80
  +0x0013  75 11                             jne       +0x0026
  +0x0015  80 3e 02                          cmp       byte ptr [rsi], 2
  +0x0018  74 29                             je        +0x0043
  +0x001a  48 c7 c0 9f ff ff ff              mov       rax, 0xffffffffffffff9f
  +0x0021  e9 00 00 00 00                    jmp       <relocation> [+0x22 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0026  83 e1 0a                          and       ecx, 0xa
  +0x0029  48 c7 c0 ea ff ff ff              mov       rax, 0xffffffffffffffea
  +0x0030  74 e3                             je        +0x0015
  +0x0032  e9 00 00 00 00                    jmp       <relocation> [+0x33 R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0037  48 c7 c0 ea ff ff ff              mov       rax, 0xffffffffffffffea
  +0x003e  e9 00 00 00 00                    jmp       <relocation> [+0x3f R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0043  48 89 f7                          mov       rdi, rsi
  +0x0046  ba 01 00 00 00                    mov       edx, 1
  +0x004b  44 89 c6                          mov       esi, r8d
  +0x004e  e8 bd f9 ff ff                    call      <bpf_ipv4_fib_lookup.constprop.0>
  +0x0053  48 98                             cdqe
  +0x0055  e9 00 00 00 00                    jmp       <relocation> [+0x56 R_X86_64_PLT32 __x86_return_thunk-4]

routebench.o run_fib (153 bytes, .text+0x70)
  +0x0000  41 57                             push      r15
  +0x0002  31 c0                             xor       eax, eax
  +0x0004  b9 07 00 00 00                    mov       ecx, 7
  +0x0009  41 56                             push      r14
  +0x000b  41 89 f6                          mov       r14d, esi
  +0x000e  41 55                             push      r13
  +0x0010  49 89 d5                          mov       r13, rdx
  +0x0013  41 54                             push      r12
  +0x0015  55                                push      rbp
  +0x0016  53                                push      rbx
  +0x0017  48 89 fb                          mov       rbx, rdi
  +0x001a  48 83 ec 68                       sub       rsp, 0x68
  +0x001e  48 8d 6c 24 30                    lea       rbp, [rsp + 0x30]
  +0x0023  48 89 ef                          mov       rdi, rbp
  +0x0026  f3 48 ab                          rep stosq qword ptr [rdi], rax
  +0x0029  48 89 e7                          mov       rdi, rsp
  +0x002c  b9 06 00 00 00                    mov       ecx, 6
  +0x0031  f3 48 ab                          rep stosq qword ptr [rdi], rax
  +0x0034  e8 00 00 00 00                    call      <relocation> [+0x35 R_X86_64_PLT32 ktime_get-4]
  +0x0039  49 89 c7                          mov       r15, rax
  +0x003c  45 85 f6                          test      r14d, r14d
  +0x003f  74 3d                             je        +0x007e
  +0x0041  4e 8d 34 b3                       lea       r14, [rbx + r14*4]
  +0x0045  8b 03                             mov       eax, dword ptr [rbx]
  +0x0047  b9 01 00 00 00                    mov       ecx, 1
  +0x004c  48 89 e2                          mov       rdx, rsp
  +0x004f  48 89 ee                          mov       rsi, rbp
  +0x0052  4c 89 ef                          mov       rdi, r13
  +0x0055  89 44 24 5c                       mov       dword ptr [rsp + 0x5c], eax
  +0x0059  e8 00 00 00 00                    call      <relocation> [+0x5a R_X86_64_PLT32 fib_table_lookup-4]
  +0x005e  85 c0                             test      eax, eax
  +0x0060  b8 00 00 00 00                    mov       eax, 0
  +0x0065  75 08                             jne       +0x006f
  +0x0067  48 8b 44 24 18                    mov       rax, qword ptr [rsp + 0x18]
  +0x006c  8b 40 50                          mov       eax, dword ptr [rax + 0x50]
  +0x006f  89 83 00 40 00 00                 mov       dword ptr [rbx + 0x4000], eax
  +0x0075  48 83 c3 04                       add       rbx, 4
  +0x0079  4c 39 f3                          cmp       rbx, r14
  +0x007c  75 c7                             jne       +0x0045
  +0x007e  e8 00 00 00 00                    call      <relocation> [+0x7f R_X86_64_PLT32 ktime_get-4]
  +0x0083  48 83 c4 68                       add       rsp, 0x68
  +0x0087  4c 29 f8                          sub       rax, r15
  +0x008a  5b                                pop       rbx
  +0x008b  5d                                pop       rbp
  +0x008c  41 5c                             pop       r12
  +0x008e  41 5d                             pop       r13
  +0x0090  41 5e                             pop       r14
  +0x0092  41 5f                             pop       r15
  +0x0094  e9 00 00 00 00                    jmp       <relocation> [+0x95 R_X86_64_PLT32 __x86_return_thunk-4]

routebench.o run_jit (189 bytes, .text+0x120)
  +0x0000  41 57                             push      r15
  +0x0002  49 89 ff                          mov       r15, rdi
  +0x0005  41 56                             push      r14
  +0x0007  41 55                             push      r13
  +0x0009  41 54                             push      r12
  +0x000b  41 89 f4                          mov       r12d, esi
  +0x000e  55                                push      rbp
  +0x000f  48 89 d5                          mov       rbp, rdx
  +0x0012  53                                push      rbx
  +0x0013  48 89 cb                          mov       rbx, rcx
  +0x0016  48 83 ec 10                       sub       rsp, 0x10
  +0x001a  e8 00 00 00 00                    call      <relocation> [+0x1b R_X86_64_PLT32 ktime_get-4]
  +0x001f  48 89 44 24 08                    mov       qword ptr [rsp + 8], rax
  +0x0024  45 85 e4                          test      r12d, r12d
  +0x0027  74 3a                             je        +0x0063
  +0x0029  48 8d 45 60                       lea       rax, [rbp + 0x60]
  +0x002d  4f 8d 2c a7                       lea       r13, [r15 + r12*4]
  +0x0031  48 89 04 24                       mov       qword ptr [rsp], rax
  +0x0035  41 8b 07                          mov       eax, dword ptr [r15]
  +0x0038  89 83 98 00 00 00                 mov       dword ptr [rbx + 0x98], eax
  +0x003e  66 90                             nop
  +0x0040  48 8b 45 48                       mov       rax, qword ptr [rbp + 0x48]
  +0x0044  48 8b 34 24                       mov       rsi, qword ptr [rsp]
  +0x0048  48 89 df                          mov       rdi, rbx
  +0x004b  e8 00 00 00 00                    call      <relocation> [+0x4c R_X86_64_PLT32 __x86_indirect_thunk_rax-4]
  +0x0050  41 89 c4                          mov       r12d, eax
  +0x0053  45 89 a7 00 40 00 00              mov       dword ptr [r15 + 0x4000], r12d
  +0x005a  49 83 c7 04                       add       r15, 4
  +0x005e  4d 39 ef                          cmp       r15, r13
  +0x0061  75 d2                             jne       +0x0035
  +0x0063  e8 00 00 00 00                    call      <relocation> [+0x64 R_X86_64_PLT32 ktime_get-4]
  +0x0068  48 2b 44 24 08                    sub       rax, qword ptr [rsp + 8]
  +0x006d  48 83 c4 10                       add       rsp, 0x10
  +0x0071  5b                                pop       rbx
  +0x0072  5d                                pop       rbp
  +0x0073  41 5c                             pop       r12
  +0x0075  41 5d                             pop       r13
  +0x0077  41 5e                             pop       r14
  +0x0079  41 5f                             pop       r15
  +0x007b  e9 00 00 00 00                    jmp       <relocation> [+0x7c R_X86_64_PLT32 __x86_return_thunk-4]
  +0x0080  e8 00 00 00 00                    call      <relocation> [+0x81 R_X86_64_PLT32 sched_clock-4]
  +0x0085  48 89 df                          mov       rdi, rbx
  +0x0088  48 8b 34 24                       mov       rsi, qword ptr [rsp]
  +0x008c  49 89 c6                          mov       r14, rax
  +0x008f  48 8b 45 48                       mov       rax, qword ptr [rbp + 0x48]
  +0x0093  e8 00 00 00 00                    call      <relocation> [+0x94 R_X86_64_PLT32 __x86_indirect_thunk_rax-4]
  +0x0098  41 89 c4                          mov       r12d, eax
  +0x009b  e8 00 00 00 00                    call      <relocation> [+0x9c R_X86_64_PLT32 sched_clock-4]
  +0x00a0  48 8b 75 38                       mov       rsi, qword ptr [rbp + 0x38]
  +0x00a4  48 85 f6                          test      rsi, rsi
  +0x00a7  74 aa                             je        +0x0053
  +0x00a9  65 48 03 35 00 00 00 00           add       rsi, qword ptr gs:[rip] [+0xad R_X86_64_PC32 this_cpu_off-4]
  +0x00b1  48 ff 06                          inc       qword ptr [rsi]
  +0x00b4  4c 29 f0                          sub       rax, r14
  +0x00b7  48 01 46 08                       add       qword ptr [rsi + 8], rax
  +0x00bb  eb 96                             jmp       +0x0053
