vpp.o vpp_scalar (126 bytes, .text+0x610)
  +0x0000  48 85 d2                          test      rdx, rdx
  +0x0003  74 78                             je        +0x007d
  +0x0005  48 8b 05 00 00 00 00              mov       rax, qword ptr [rip] [+0x8 R_X86_64_PC32 ip4_fib_16s-4]
  +0x000c  48 8b 0d 00 00 00 00              mov       rcx, qword ptr [rip] [+0xf R_X86_64_PC32 ip4_ply_pool-4]
  +0x0013  45 31 c0                          xor       r8d, r8d
  +0x0016  eb 17                             jmp       +0x002f
  +0x0018  0f 1f 84 00 00 00 00 00           nop       dword ptr [rax + rax]
  +0x0020  41 d1 ea                          shr       r10d, 1
  +0x0023  46 89 14 86                       mov       dword ptr [rsi + r8*4], r10d
  +0x0027  49 ff c0                          inc       r8
  +0x002a  4c 39 c2                          cmp       rdx, r8
  +0x002d  74 4e                             je        +0x007d
  +0x002f  46 8b 0c 87                       mov       r9d, dword ptr [rdi + r8*4]
  +0x0033  45 0f b7 d1                       movzx     r10d, r9w
  +0x0037  46 8b 14 90                       mov       r10d, dword ptr [rax + r10*4]
  +0x003b  41 f6 c2 01                       test      r10b, 1
  +0x003f  75 1f                             jne       +0x0060
  +0x0041  41 d1 ea                          shr       r10d, 1
  +0x0044  4d 69 d2 40 05 00 00              imul      r10, r10, 0x540
  +0x004b  49 01 ca                          add       r10, rcx
  +0x004e  45 89 cb                          mov       r11d, r9d
  +0x0051  41 c1 eb 0e                       shr       r11d, 0xe
  +0x0055  41 81 e3 fc 03 00 00              and       r11d, 0x3fc
  +0x005c  47 8b 14 13                       mov       r10d, dword ptr [r11 + r10]
  +0x0060  41 f6 c2 01                       test      r10b, 1
  +0x0064  75 ba                             jne       +0x0020
  +0x0066  41 c1 e9 18                       shr       r9d, 0x18
  +0x006a  41 d1 ea                          shr       r10d, 1
  +0x006d  4d 69 d2 40 05 00 00              imul      r10, r10, 0x540
  +0x0074  49 01 ca                          add       r10, rcx
  +0x0077  47 8b 14 8a                       mov       r10d, dword ptr [r10 + r9*4]
  +0x007b  eb a3                             jmp       +0x0020
  +0x007d  c3                                ret

vpp.o vpp_chain (136 bytes, .text+0x880)
  +0x0000  48 85 d2                          test      rdx, rdx
  +0x0003  0f 84 7e 00 00 00                 je        +0x0087
  +0x0009  48 8b 05 00 00 00 00              mov       rax, qword ptr [rip] [+0xc R_X86_64_PC32 ip4_fib_16s-4]
  +0x0010  31 c9                             xor       ecx, ecx
  +0x0012  4c 8b 05 00 00 00 00              mov       r8, qword ptr [rip] [+0x15 R_X86_64_PC32 ip4_ply_pool-4]
  +0x0019  45 31 c9                          xor       r9d, r9d
  +0x001c  eb 11                             jmp       +0x002f
  +0x001e  66 90                             nop
  +0x0020  41 d1 e9                          shr       r9d, 1
  +0x0023  44 89 0c 8e                       mov       dword ptr [rsi + rcx*4], r9d
  +0x0027  48 ff c1                          inc       rcx
  +0x002a  48 39 ca                          cmp       rdx, rcx
  +0x002d  74 58                             je        +0x0087
  +0x002f  45 89 ca                          mov       r10d, r9d
  +0x0032  41 c1 e2 10                       shl       r10d, 0x10
  +0x0036  45 09 ca                          or        r10d, r9d
  +0x0039  44 33 14 8f                       xor       r10d, dword ptr [rdi + rcx*4]
  +0x003d  45 0f b7 ca                       movzx     r9d, r10w
  +0x0041  46 8b 0c 88                       mov       r9d, dword ptr [rax + r9*4]
  +0x0045  41 f6 c1 01                       test      r9b, 1
  +0x0049  75 1f                             jne       +0x006a
  +0x004b  41 d1 e9                          shr       r9d, 1
  +0x004e  4d 69 c9 40 05 00 00              imul      r9, r9, 0x540
  +0x0055  4d 01 c1                          add       r9, r8
  +0x0058  45 89 d3                          mov       r11d, r10d
  +0x005b  41 c1 eb 0e                       shr       r11d, 0xe
  +0x005f  41 81 e3 fc 03 00 00              and       r11d, 0x3fc
  +0x0066  47 8b 0c 0b                       mov       r9d, dword ptr [r11 + r9]
  +0x006a  41 f6 c1 01                       test      r9b, 1
  +0x006e  75 b0                             jne       +0x0020
  +0x0070  41 c1 ea 18                       shr       r10d, 0x18
  +0x0074  41 d1 e9                          shr       r9d, 1
  +0x0077  4d 69 c9 40 05 00 00              imul      r9, r9, 0x540
  +0x007e  4d 01 c1                          add       r9, r8
  +0x0081  47 8b 0c 91                       mov       r9d, dword ptr [r9 + r10*4]
  +0x0085  eb 99                             jmp       +0x0020
  +0x0087  c3                                ret

dpdk.o dpdk_scalar (106 bytes, .text+0x430)
  +0x0000  48 85 d2                          test      rdx, rdx
  +0x0003  74 64                             je        +0x0069
  +0x0005  48 8b 05 00 00 00 00              mov       rax, qword ptr [rip] [+0x8 R_X86_64_PC32 .bss-4]
  +0x000c  31 c9                             xor       ecx, ecx
  +0x000e  66 90                             nop
  +0x0010  44 8b 0c 8f                       mov       r9d, dword ptr [rdi + rcx*4]
  +0x0014  45 89 c8                          mov       r8d, r9d
  +0x0017  41 c1 e8 08                       shr       r8d, 8
  +0x001b  46 8b 04 80                       mov       r8d, dword ptr [rax + r8*4]
  +0x001f  45 89 c2                          mov       r10d, r8d
  +0x0022  41 f7 d2                          not       r10d
  +0x0025  41 f7 c2 00 00 00 03              test      r10d, 0x3000000
  +0x002c  74 23                             je        +0x0051
  +0x002e  45 89 c1                          mov       r9d, r8d
  +0x0031  41 c1 e1 07                       shl       r9d, 7
  +0x0035  41 c1 f9 1f                       sar       r9d, 0x1f
  +0x0039  45 21 c1                          and       r9d, r8d
  +0x003c  41 81 e1 ff ff ff 00              and       r9d, 0xffffff
  +0x0043  44 89 0c 8e                       mov       dword ptr [rsi + rcx*4], r9d
  +0x0047  48 ff c1                          inc       rcx
  +0x004a  48 39 ca                          cmp       rdx, rcx
  +0x004d  75 c1                             jne       +0x0010
  +0x004f  eb 18                             jmp       +0x0069
  +0x0051  45 0f b6 c9                       movzx     r9d, r9b
  +0x0055  41 c1 e0 08                       shl       r8d, 8
  +0x0059  45 09 c8                          or        r8d, r9d
  +0x005c  4c 8b 88 00 00 00 04              mov       r9, qword ptr [rax + 0x4000000]
  +0x0063  47 8b 04 81                       mov       r8d, dword ptr [r9 + r8*4]
  +0x0067  eb c5                             jmp       +0x002e
  +0x0069  c3                                ret

dpdk.o dpdk_chain (132 bytes, .text+0x6b0)
  +0x0000  48 85 d2                          test      rdx, rdx
  +0x0003  74 7e                             je        +0x0083
  +0x0005  45 31 c0                          xor       r8d, r8d
  +0x0008  48 8b 05 00 00 00 00              mov       rax, qword ptr [rip] [+0xb R_X86_64_PC32 .bss-4]
  +0x000f  31 c9                             xor       ecx, ecx
  +0x0011  66 66 66 66 66 66 2e 0f 1f 84 00 00 00 00 00  nop       word ptr cs:[rax + rax]
  +0x0020  45 89 c2                          mov       r10d, r8d
  +0x0023  41 c1 e2 10                       shl       r10d, 0x10
  +0x0027  45 09 c2                          or        r10d, r8d
  +0x002a  44 33 14 8f                       xor       r10d, dword ptr [rdi + rcx*4]
  +0x002e  45 89 d0                          mov       r8d, r10d
  +0x0031  41 c1 e8 08                       shr       r8d, 8
  +0x0035  46 8b 0c 80                       mov       r9d, dword ptr [rax + r8*4]
  +0x0039  45 89 c8                          mov       r8d, r9d
  +0x003c  41 f7 d0                          not       r8d
  +0x003f  41 f7 c0 00 00 00 03              test      r8d, 0x3000000
  +0x0046  74 23                             je        +0x006b
  +0x0048  45 89 c8                          mov       r8d, r9d
  +0x004b  41 c1 e0 07                       shl       r8d, 7
  +0x004f  41 c1 f8 1f                       sar       r8d, 0x1f
  +0x0053  45 21 c8                          and       r8d, r9d
  +0x0056  41 81 e0 ff ff ff 00              and       r8d, 0xffffff
  +0x005d  44 89 04 8e                       mov       dword ptr [rsi + rcx*4], r8d
  +0x0061  48 ff c1                          inc       rcx
  +0x0064  48 39 ca                          cmp       rdx, rcx
  +0x0067  75 b7                             jne       +0x0020
  +0x0069  eb 18                             jmp       +0x0083
  +0x006b  45 0f b6 c2                       movzx     r8d, r10b
  +0x006f  41 c1 e1 08                       shl       r9d, 8
  +0x0073  45 09 c1                          or        r9d, r8d
  +0x0076  4c 8b 80 00 00 00 04              mov       r8, qword ptr [rax + 0x4000000]
  +0x007d  47 8b 0c 88                       mov       r9d, dword ptr [r8 + r9*4]
  +0x0081  eb c5                             jmp       +0x0048
  +0x0083  c3                                ret
