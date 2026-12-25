# Every core runs instructions picked at random (wild_program.py) in user and supervisor mode, with virtual memory: to bring the chip from the reset to
# states that mt-mm and all_cores.S never reach (TLB, page table walks, faults, odd operands of the FPU and of the divider). Nothing is computed.
# Memory: 0x80000000 this code and the word of every core (closed by the PMP to the lower modes); 0x1000, 0x2000, 0x3000 the three levels of the
# page table; 0x4000-0xbfff wild instructions; 0xc000-0xffff data. Every trap comes here, whatever it is: a page changes, new registers, new mode,
# new place, and on. This chip has no timer and no software interrupts: a core that loops is lost, other seeds and the other cores make up for it.
# Page table (wild_program.py fills it): root 0, 5, 511 -> second level; root 1: 1 GiB from address 0 (boot ROM); root 2: 1 GiB at 0x80000000 onto
# itself. Second level 0 and 511 -> small pages; 1: 2 MiB at 0x80000000; 2: 2 MiB somewhere. 64 small pages onto the 16 of the memory.
.globl _start
_start:
  la   t0, trap
  csrw mtvec, t0
  li   t0, 0x200001ff       # PMP 0: first 4 KiB, nothing allowed (NAPOT); PMP 1: 64 KiB from 0x80000000, everything allowed
  csrw pmpaddr0, t0
  li   t0, 0x20001fff
  csrw pmpaddr1, t0
  li   t0, -1               # PMP 7: everything else; 2 to 6 change at every trap
  csrw pmpaddr7, t0
  csrw medeleg, zero
  csrw mideleg, zero
  csrw mie, zero
  li   t0, -1
  csrw mcounteren, t0
  csrw scounteren, t0
  csrr t0, mhartid
  addi t0, t0, 1
  li   t1, 0x9e3779b97f4a7c15
  mul  s0, t0, t1           # the random numbers of this core
  j    again
.align 3
maps:                       # where a virtual or physical address can start
  .dword 0x80000000, 0, 0xffffffffc0000000, 0x140000000, 0x3fe00000, 0xffffffffffe00000, 0x200000, 0x80000000
devices:                    # page numbers for the large pages
  .dword 0x80000, 0, 0x60000, 0x2000, 0x60200, 0x80000, 0x80200, 0x7fe00
.macro next                 # xorshift64
  slli t0, s0, 13
  xor  s0, s0, t0
  srli t0, s0, 7
  xor  s0, s0, t0
  slli t0, s0, 17
  xor  s0, s0, t0
.endm
.macro bits to, shift, width
  srli \to, s0, \shift
  slli \to, \to, 64 - \width
  srli \to, \to, 64 - \width
.endm
.align 2
trap:
  csrr t0, mhartid
  slli t0, t0, 3
  li   t1, 0x80000e00
  add  t1, t1, t0
  ld   s0, 0(t1)
again:
  next                      # one small page again: anywhere in memory, permissions at random, mostly good
  bits t1, 8, 6
  slli t1, t1, 3
  li   t0, 0x80003000
  add  t1, t1, t0
  bits t2, 20, 4
  li   t0, 0x80000
  add  t2, t2, t0
  slli t2, t2, 10
  bits t3, 30, 8
  bits t4, 40, 2
  beqz t4, 1f
  ori  t3, t3, 0xcf         # valid, read, write, execute, accessed, dirty; user or not
1:or   t2, t2, t3
  sd   t2, 0(t1)
  bits t4, 50, 3            # now and then the large ones and the way to the small ones
  bnez t4, 2f
  li   t1, 0x80001000
  li   t2, 0x20000801
  sd   t2, 0(t1)
  sd   t2, 40(t1)
  li   t3, 0x80001ff8
  sd   t2, 0(t3)
  li   t2, 0xdf             # 1 GiB from 0, for the user
  sd   t2, 8(t1)
  bits t3, 53, 1
  slli t3, t3, 4
  li   t2, 0x200000cf
  or   t2, t2, t3
  sd   t2, 16(t1)
  li   t1, 0x80002000
  li   t4, 0x20000c01
  sd   t4, 0(t1)
  li   t0, 0x80002ff8
  sd   t4, 0(t0)
  xori t2, t2, 0x10
  sd   t2, 8(t1)
  bits t3, 54, 3
  slli t3, t3, 3
  la   t2, devices
  add  t2, t2, t3
  ld   t2, 0(t2)
  slli t2, t2, 10
  ori  t2, t2, 0xdf
  sd   t2, 16(t1)
2:next                      # PMP 2 to 6
  li   t1, 0x1c1c1c1c1c0000
  and  t1, t1, s0
  li   t2, 0x1f00000000001f18
  or   t1, t1, t2
  csrw pmpcfg0, t1
  li   t2, 0x20000000
  .irp n, 2,3,4,5,6
  srli t1, s0, 5 * \n
  andi t1, t1, 0x7ff
  or   t1, t1, t2
  csrw pmpaddr\n, t1
  slli t2, t2, 1
  .endr
  bits t1, 11, 3            # virtual memory on seven times in eight, with a random address space
  li   t2, 0
  beqz t1, 5f
  li   t2, 0x8000000000080001
  bits t3, 20, 2
  slli t3, t3, 44
  or   t2, t2, t3
5:csrw satp, t2
  bits t3, 30, 2
  bnez t3, 6f
  sfence.vma
6:bits t3, 34, 3
  bnez t3, 7f
  fence.i
7:next
  li   t3, 0x1e7800         # mstatus: FPU on; MXR and SUM as they come, never MPRV; back to user or supervisor
  csrc mstatus, t3
  li   t3, 0x1c0800
  and  t3, t3, s0
  li   t2, 0x6000
  or   t3, t3, t2
  csrs mstatus, t3
  bits t3, 40, 8
  csrw fcsr, t3
  la   t5, maps
  bits t2, 9, 14            # where: 0x4000-0xbfff by any map; without virtual memory by the first
  slli t2, t2, 1
  li   t3, 0x4000
  add  t2, t2, t3
  bits t3, 40, 3
  bnez t1, 8f
  li   t3, 0
8:slli t3, t3, 3
  add  t3, t3, t5
  ld   t3, 0(t3)
  add  t2, t2, t3
  bits t3, 43, 2            # and 64 KiB further on, up to three times: other pages, or nothing there
  slli t3, t3, 16
  beqz t1, 9f
  add  t2, t2, t3
9:csrw mepc, t2
  csrr t1, mhartid
  slli t1, t1, 3
  li   t2, 0x80000e00
  add  t1, t1, t2
  sd   s0, 0(t1)
.macro address reg, map, shift
  bits \reg, \shift, 18
  andi \reg, \reg, -8
  bits t0, \map, 3
  slli t0, t0, 3
  add  t0, t0, t5
  ld   t0, 0(t0)
  add  \reg, \reg, t0
.endm
  address x1, 0, 3
  address x2, 21, 7
  address x3, 24, 11
  address x4, 27, 15
  address x6, 45, 19
  address x7, 48, 23
  next
  address x9, 0, 3
  address x10, 23, 9
  address x11, 26, 17
  address x12, 50, 29
  address x13, 53, 35
  li   x14, 0x40100000      # the boot ROM
  bits x15, 40, 12
  slli x15, x15, 3
  add  x14, x14, x15
  next
  mv   x15, s0
  sra  x16, s0, s0
  srli x17, s0, 58
  li   x18, 0
  li   x19, -1
  li   x20, 1
  li   x21, 1
  slli x21, x21, 63
  next
  sext.w x22, s0
  srl  x23, s0, x22
  fmv.d.x f1, s0
  next
  fmv.d.x f2, s0
  fmv.w.x f3, s0
  fmv.d.x f4, x21
  fmv.d.x f5, zero
  bits x24, 5, 6            # numbers from 2^-8 to 2^55, with few bits
  addi x24, x24, 1015
  slli x24, x24, 52
  bits x26, 20, 3
  slli x26, x26, 49
  or   x24, x24, x26
  fmv.d.x f6, x24
  li   x26, 0x7ff0000000000000
  fmv.d.x f7, x26
  fcvt.s.d f8, f6
  fcvt.d.l f9, x23
  address x25, 0, 6
  address x26, 30, 13
  address x28, 33, 40
  mv   x29, s0
  srl  x31, s0, s0
  mv   x5, x10
  mv   x8, x11
  sra  x30, x29, x22
  mret
