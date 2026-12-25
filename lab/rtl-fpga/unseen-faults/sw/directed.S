# Every core goes, from the reset, where the old unseen faults of the 3x3 can show: what wild.S reaches too rarely. Nothing is computed or checked here:
# hard_states --style run: compares the whole chip at every cycle. Built by wild_program.py --directed PART. Runs for ever, with new numbers at every lap.
#   PART 1  machine mode: float to integer for every exponent, loads of numbers below the smallest normal one, the boot ROM, divisions of every width,
#           float divisions and roots
#   PART 2  supervisor mode with virtual memory: calls and returns in 96 small pages, sfence.vma of one page, pages of 2 MiB and 1 GiB onto memory,
#           devices and nothing, and the PMP moving under them
# Page table: 0x80001000 root, 0x80002000 second level, 0x80003000 small pages. 0x80004000-0x8000bfff: returns, at 0x100 of every
# page. 0x8000c000: 64 bytes for every core.
.globl _start
.macro next                 # xorshift64
  slli t0, s0, 13
  xor  s0, s0, t0
  srli t0, s0, 7
  xor  s0, s0, t0
  slli t0, s0, 17
  xor  s0, s0, t0
.endm
_start:
  la   t0, trap
  csrw mtvec, t0
  li   t0, 0x6000
  csrs mstatus, t0
  csrr s1, mhartid
  addi t0, s1, 1
  li   s0, 0x9e3779b97f4a7c15
  mul  s0, s0, t0
  slli s2, s1, 6
  li   t0, 0x8000c000
  add  s2, s2, t0           # s2 = this core's 64 bytes
.if PART == 1
  li   s8, 0                # lap
lap:
  li   t0, 171              # the boot ROM, a sixth for each core, another sixth at every lap
  add  t1, s1, s8
  li   t2, 6
  remu t1, t1, t2
  slli t1, t1, 3
  li   t2, 0x100000
  add  t1, t1, t2
3:ld   a0, 0(t1)
  addi t1, t1, 48
  addi t0, t0, -1
  bnez t0, 3b
  li   s3, 0                # divisions: a of every width by b of every width
4:next
  srl  t1, s0, s3
  li   t2, 11
  mul  t2, t2, s3
  add  t2, t2, s8
  next
  srl  t2, s0, t2
  divu a0, t1, t2
  rem  a1, t1, t2
  divuw a2, t2, t1
  remw a3, t1, t2
  mulhsu a4, t1, t2
  mul  a5, t1, t2
  mul  a6, t2, t1
  mulw a7, t1, t2
  addi s3, s3, 1
  li   t0, 64
  bltu s3, t0, 4b
  li   s3, 24               # float divisions and roots
5:next
  fmv.d.x f1, s0
  next
  fmv.d.x f2, s0
  fdiv.d f3, f1, f2
  fabs.d f4, f1
  fsqrt.d f5, f4
  fcvt.s.w f6, s0
  srli t1, s0, 32
  fcvt.s.w f7, t1
  fdiv.s f8, f6, f7
  fabs.s f9, f6
  fsqrt.s f10, f9
  next                      # quotients below the smallest normal number, by a little and by a lot
  srli t1, s0, 12
  li   t2, 24
  add  t2, t2, s3
  slli t2, t2, 52
  or   t1, t1, t2
  fmv.d.x f1, t1
  srli t1, t1, 1            # and the divisor from 2^1 to 2^96
  slli t1, t1, 16
  srli t1, t1, 16
  slli t2, s3, 2
  addi t2, t2, 1024
  slli t2, t2, 52
  or   t1, t1, t2
  fmv.d.x f2, t1
  fdiv.d f3, f1, f2
  srli t1, s0, 41
  slli t2, s3, 23
  or   t1, t1, t2
  fmv.w.x f6, t1
  srli t1, s0, 18
  slli t1, t1, 41
  srli t1, t1, 41
  addi t2, s3, 127
  slli t2, t2, 23
  or   t1, t1, t2
  fmv.w.x f7, t1
  fdiv.s f8, f6, f7
  addi s3, s3, -1
  bnez s3, 5b
  li   s3, 1019             # float to integer
1:slli t1, s3, 52
  next
  srli t2, s0, 12
  or   t2, t2, t1           # a number as it comes
  li   t3, -1
  srli t3, t3, 12
  or   t3, t3, t1           # all ones
  srl  t4, t3, s3
  or   t4, t4, t1           # ones at the bottom only
  addi t5, t1, 1            # a single one, at the bottom
  .irp r, t1, t2, t3, t4, t5
  fmv.d.x f1, \r
  fneg.d f2, f1
  fcvt.w.d  a0, f1, rne
  fcvt.wu.d a0, f1, rtz
  fcvt.l.d  a0, f1, rup
  fcvt.lu.d a0, f1, rmm
  fcvt.w.d  a0, f2, rdn
  fcvt.l.d  a0, f2, rne
  fcvt.lu.d a0, f2, rtz
  fcvt.wu.d a0, f2, rne     # just below -1/2 it becomes -1, which no unsigned number is
  fcvt.lu.d a0, f2, rne
  fcvt.s.d  f3, f1
  fcvt.w.s  a0, f3, rne
  fcvt.lu.s a0, f3, rup
  .endr
  addi s3, s3, 1
  li   t0, 1092
  bltu s3, t0, 1b
  li   s3, 0                # loads below the smallest normal number
2:li   t1, 1
  sll  t1, t1, s3
  next
  srl  t2, s0, s3
  srli t2, t2, 12
  sd   t1, 0(s2)
  sd   t2, 8(s2)
  fld  f1, 0(s2)
  fld  f2, 8(s2)
  li   t3, 0x7fffff
  and  t1, t1, t3
  srlw t2, t2, s3
  and  t2, t2, t3
  sw   t1, 16(s2)
  sw   t2, 20(s2)
  flw  f3, 16(s2)
  flw  f4, 20(s2)
  fadd.d f5, f1, f2
  fmadd.s f6, f3, f4, f4
  addi s3, s3, 1
  li   t0, 53
  bltu s3, t0, 2b
  addi s8, s8, 1
  j    lap
trap:                       # none is expected; the instruction is skipped
  csrw mscratch, t0
  csrr t0, mepc
  addi t0, t0, 4
  csrw mepc, t0
  csrr t0, mscratch
  mret
.else
  li   t0, -1               # PMP 0 allows everything: the others only make the pages be seen as different
  csrw pmpaddr0, t0
  li   t0, 0x1f
  csrw pmpcfg0, t0
  slli t1, s1, 3            # small pages: 256 onto the 8 with the returns, a global one every two; each core writes one in six
  li   t2, 0x80003000
  add  t1, t1, t2
  mv   t2, s1
1:andi t3, t2, 7
  li   t0, 0x80004
  add  t3, t3, t0
  slli t3, t3, 10
  andi t0, t2, 1
  slli t0, t0, 5
  or   t3, t3, t0
  ori  t3, t3, 0xcf
  sd   t3, 0(t1)
  addi t1, t1, 48
  addi t2, t2, 6
  li   t0, 256
  bltu t2, t0, 1b
  li   t1, 0x80002000       # second level: the small ones, then 2 MiB from the list
  li   t0, 0x20000c01
  sd   t0, 0(t1)
  la   t2, large
  li   t4, 15
2:ld   t3, 0(t2)
  slli t3, t3, 10
  ori  t3, t3, 0xcf
  sd   t3, 8(t1)
  addi t1, t1, 8
  addi t2, t2, 8
  addi t4, t4, -1
  bnez t4, 2b
  li   t1, 0x80001000       # root: the second level twice, 1 GiB from 0, from 0x40000000 and from 0x80000000 (this code)
  li   t0, 0x20000801
  sd   t0, 0(t1)
  sd   t0, 40(t1)
  li   t0, 0xcf
  sd   t0, 8(t1)
  li   t0, 0x100000cf
  sd   t0, 24(t1)
  li   t0, 0x200000cf
  sd   t0, 16(t1)
  li   t1, 0x80004100       # the returns
  li   t2, 0x00008067
  li   t3, 8
  li   t4, 0x1000
3:sw   t2, 0(t1)
  add  t1, t1, t4
  addi t3, t3, -1
  bnez t3, 3b
  fence
  fence.i
  li   t0, 0x8000000000080001
  csrw satp, t0
  sfence.vma
  li   t0, 0x1000
  csrc mstatus, t0
  li   t0, 0x800
  csrs mstatus, t0
  la   t0, lap
  csrw mepc, t0
  mret                      # to supervisor mode, same addresses
lap:
  li   s4, 12               # the large pages, with another PMP every time
6:next
  ecall                     # PMP from s0, and sfence.vma
  li   s3, 1
7:slli t1, s3, 21
  li   t0, 0x4100
  add  t2, t1, t0
  ld   a0, 0(t2)
  jalr t2
  addi s3, s3, 1
  li   t0, 7
  bltu s3, t0, 7b
  li   t2, 0x40004100
  jalr t2
  li   t2, 0xc0004100
  jalr t2
  li   t2, 0x140004100
  ld   a0, 0(t2)
  jalr t2
  addi s4, s4, -1
  bnez s4, 6b
  li   s4, 3                # three times over 32 small pages, calls in each, then one page is forgotten
  next
  srli s5, s0, 20
  andi s5, s5, 0xe0         # which 32
4:li   s3, 0
5:add  t1, s5, s3
  slli t1, t1, 12
  addi t2, t1, 0x100
  ld   a0, 0(t1)
  jalr t2
  jalr t2
  jalr t2
  addi s3, s3, 1
  li   t0, 32
  bltu s3, t0, 5b
  next
  srli t1, s0, 30
  andi t1, t1, 31
  add  t1, t1, s5
  slli t1, t1, 12
  sfence.vma t1, zero
  srli t1, s0, 40
  andi t1, t1, 31
  add  t1, t1, s5
  slli t1, t1, 12
  li   t2, 0
  sfence.vma t1, t2
  addi s4, s4, -1
  bnez s4, 4b
  j    lap
.align 2
trap:
  csrw mscratch, t1
  csrr t0, mcause
  li   t1, 9
  beq  t0, t1, 8f
  li   t1, 1                # a fetch that fails: back to the caller
  beq  t0, t1, 9f
  li   t1, 12
  beq  t0, t1, 9f
  li   t1, 2                # or finds zeros, where there is an address but no memory
  beq  t0, t1, 9f
  csrr t0, mepc
  addi t0, t0, 4
  csrw mepc, t0
  csrr t1, mscratch
  mret
9:csrw mepc, ra
  csrr t1, mscratch
  mret
8:csrr t0, mepc
  addi t0, t0, 4
  csrw mepc, t0
  srli t1, s0, 50           # one of 2 and 3 alone, on: with all of them on, every page is cut by somebody
  andi t1, t1, 8
  addi t1, t1, 16
  srli t2, s0, 55
  andi t2, t2, 0x1f
  ori  t2, t2, 8            # up to an address, or a power of two
  sll  t1, t2, t1
  ori  t1, t1, 0x1f
  csrw pmpcfg0, t1
  li   t2, 0x1ff80000       # around 0x80000000: some within 4 KiB of it, some a few times 2 MiB away
  .irp n, 1,2,3,4,5,6,7
  srli t1, s0, 4 * \n
  slli t1, t1, 64 - 9 - 2 * \n
  srli t1, t1, 64 - 9 - 2 * \n
  srli t0, s0, 40 + \n
  andi t0, t0, 7
  slli t0, t0, 18
  add  t1, t1, t0
  add  t1, t1, t2
  csrw pmpaddr\n, t1
  .endr
  sfence.vma
  csrr t1, mscratch
  mret
.align 3
large:
  .dword 0x80000, 0x7fe00, 0x80200, 0x80400, 0x80000, 0x60000, 0, 0x2000, 0x60200, 0x5fe00, 0x200, 0x2200, 0x1e00, 0x100000, 0x20000
.endif
