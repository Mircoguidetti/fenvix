# Every core runs instructions picked at random (wild_program.py) in user and supervisor mode, with virtual memory: to bring the chip from the reset to
# states that mt-mm and all_cores.S never reach (TLB, page table walks, faults, odd operands of the FPU and of the divider). Nothing is computed.
# Memory: 0x80000000 this code and the word of every core (closed by the PMP to the lower modes); 0x1000, 0x2000, 0x3000 the three levels of the
# page table; 0x4000-0xbfff wild instructions; 0xc000-0xffff data. Every trap comes here, whatever it is: new registers, new mode, new place, and on.
.globl _start
_start:
  la   t0, trap
  csrw mtvec, t0
  li   t0, 0x200001ff       # PMP 0: first 4 KiB, nothing allowed (NAPOT)
  csrw pmpaddr0, t0
  li   t0, 0x20001fff       # PMP 1: 64 KiB from 0x80000000, everything allowed; the rest of the world is closed
  csrw pmpaddr1, t0
  li   t0, 0x1f18
  csrw pmpcfg0, t0
  csrw medeleg, zero
  csrw mideleg, zero
  csrw mie, zero            # this chip has no timer and no software interrupts: a core that loops is lost, use other seeds
  li   t0, -1
  csrw mcounteren, t0
  csrw scounteren, t0
  csrr t0, mhartid
  addi t0, t0, 1
  li   t1, 0x9e3779b97f4a7c15
  mul  s0, t0, t1           # the random numbers of this core
  j    again
.align 2
trap:
  csrr t0, mhartid
  slli t0, t0, 3
  li   t1, 0x80000e00
  add  t1, t1, t0
  ld   s0, 0(t1)
.macro next                 # xorshift64
  slli t0, s0, 13
  xor  s0, s0, t0
  srli t0, s0, 7
  xor  s0, s0, t0
  slli t0, s0, 17
  xor  s0, s0, t0
.endm
again:
  next
  srli t1, s0, 8            # one entry of the last level again: page 0-15, permissions at random, mostly good
  andi t1, t1, 0x1f8
  li   t0, 0x80003000
  add  t1, t1, t0
  srli t2, s0, 20
  andi t2, t2, 15
  li   t0, 0x80000
  add  t2, t2, t0
  slli t2, t2, 10
  srli t3, s0, 30
  andi t3, t3, 0xff
  srli t4, s0, 40
  andi t4, t4, 3
  beqz t4, 3f
  ori  t3, t3, 0xcf         # valid, read, write, execute, accessed, dirty; user or not
3:or   t2, t2, t3
  sd   t2, 0(t1)
  next
  srli t1, s0, 50           # the two superpages, now and then
  andi t1, t1, 31
  bnez t1, 4f
  li   t1, 0x80001010       # 1 GiB at 0x80000000, onto itself
  li   t2, 0x200000cf
  andi t0, s0, 0x10
  or   t2, t2, t0
  sd   t2, 0(t1)
  li   t1, 0x80001000       # and the way to the small pages
  li   t2, 0x20000801
  sd   t2, 0(t1)
  li   t1, 0x80002000
  li   t2, 0x20000c01
  sd   t2, 0(t1)
  li   t1, 0x80002008       # 2 MiB at 0x200000 onto 0x80000000
  li   t2, 0x200000cf
  andi t0, s0, 0x10
  xori t0, t0, 0x10
  or   t2, t2, t0
  sd   t2, 0(t1)
4:next
  srli t1, s0, 11           # virtual memory on three times in four, with a random address space
  andi t1, t1, 3
  li   t2, 0
  beqz t1, 5f
  li   t2, 0x8000000000080001
  srli t1, s0, 20
  andi t1, t1, 3
  slli t1, t1, 44
  or   t2, t2, t1
5:csrw satp, t2
  srli t1, s0, 30
  andi t1, t1, 7
  bnez t1, 6f
  sfence.vma
6:srli t1, s0, 34
  andi t1, t1, 7
  bnez t1, 7f
  fence.i
7:next
  li   t1, 0x1e6000         # mstatus: FPU on; MXR, SUM and MPRV as they come; back to user or supervisor
  csrc mstatus, t1
  li   t1, 0x1c0800
  and  t1, t1, s0
  li   t2, 0x20000          # never MPRV
  not  t2, t2
  and  t1, t1, t2
  li   t2, 0x6000
  or   t1, t1, t2
  li   t2, 0x1800
  csrc mstatus, t2
  csrs mstatus, t1
  srli t1, s0, 40
  andi t1, t1, 0xff
  csrw fcsr, t1
  next
  li   t2, 0x7ffe           # where: 0x4000-0xbfff, by one of the three maps
  srli t1, s0, 9
  and  t1, t1, t2
  li   t2, 0x4000
  add  t1, t1, t2
  srli t2, s0, 40
  andi t2, t2, 3
  li   t3, 0x80000000
  beqz t2, 8f
  li   t3, 0
  addi t2, t2, -1
  beqz t2, 8f
  li   t3, 0x200000
  addi t2, t2, -1
  beqz t2, 8f
  li   t3, 0x80000000
8:add  t1, t1, t3
  csrw mepc, t1
  csrr t1, mhartid
  slli t1, t1, 3
  li   t2, 0x80000e00
  add  t1, t1, t2
  sd   s0, 0(t1)
.macro address reg, map, shift
  srli \reg, s0, \shift
  slli \reg, \reg, 48
  srli \reg, \reg, 48
  andi \reg, \reg, -8
  li   t0, \map
  add  \reg, \reg, t0
.endm
  address x1, 0x80000000, 3
  address x2, 0, 7
  address x3, 0x200000, 11
  address x4, 0x80000000, 15
  address x6, 0, 19
  address x7, 0x200000, 23
  next
  address x9, 0x80000000, 2
  address x10, 0, 9
  address x11, 0x200000, 17
  address x12, 0x80000000, 29
  address x13, 0, 35
  mv   x14, s0
  next
  mv   x15, s0
  srai x16, s0, 40
  srli x17, s0, 58
  li   x18, 0
  li   x19, -1
  li   x20, 1
  li   x21, 1
  slli x21, x21, 63
  next
  sext.w x22, s0
  fmv.d.x f1, s0
  next
  fmv.d.x f2, s0
  fmv.w.x f3, s0
  fmv.d.x f4, x21
  fmv.d.x f5, zero
  li   x23, 0x7ff0000000000000
  fmv.d.x f6, x23
  li   x24, 0x3ff0000000000000
  fmv.d.x f7, x24
  address x25, 0x80000000, 6
  address x26, 0, 13
  address x28, 0x200000, 21
  mv   x29, s0
  srli x30, s0, 33
  mv   x31, x9
  mv   x5, x10
  mv   x8, x11
  mret
