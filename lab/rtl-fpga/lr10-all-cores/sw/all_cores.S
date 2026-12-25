# Every core of the chip works (docs/rtl-fpga/lr10-all-cores/PIANO.md, section 1). Bare metal, machine mode, RV64GC, no stack, no interrupts.
# Grown from uvm-reference-bench/sw/traffic.S at 258de858. Memory: 64 KiB at 0x80000000, kept in step with make_program.py:
#   0x0000 code; 0x0c00 expected result of every core; 0x0fc0 parameters: cores, laps, reps, expected total, report
#   0x1000 barrier count, 0x1040 barrier sense, 0x1080 four counters (one block each), 0x1180 contended block, 0x11c0 and 0x1200
#   broadcast blocks, 0x1240 cores that finished, 0x1400 results, 0x1800 cycles and 0x1c00 useful instructions of every core
#   tags 2-15 of every L1 set: private blocks (address = tag * 4096 + set * 64); in each block dword (lap mod 8) is written in a lap;
#   dwords 4-6 of the first one are the scratch of the units part (so laps is at most 4)
#   0xfff8 a word nobody reads
# Each core, each lap: private blocks (read the dword of the lap before, accumulate, write this lap's dword); the units part, reps
# times, inside the L1; shared counter, contended block and broadcast block as in traffic.S; barrier.
# At the end each core reads its private blocks once more and stores its accumulator. Core 0 waits for all, compares every result and the total
# of the counters, and writes to 0x60000000: 1 all right, 2 + n result of core n wrong, 2 + cores total wrong. A trap writes 256 + core.
# With report = 1 core 0 first writes cycles and useful instructions of every core from 0x60000008 on: same run up to there.
.globl _start
_start:
  la   t0, trap
  csrw mtvec, t0
  li   t0, 0x6000           # mstatus.FS: the FPU is off after reset
  csrs mstatus, t0
  csrw fcsr, zero
  .irp r, 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
  fmv.d.x f\r, zero
  .endr
  csrr s0, mhartid
  li   s1, 0x80000fc0
  ld   s2, 0(s1)            # s2 = cores
  ld   s3, 8(s1)            # s3 = laps
  li   s4, 0x80001000       # s4 = shared area
  li   s5, 0x9e3779b97f4a7c15 # s5 = K
  addi s6, s0, 1            # s6 = accumulator, starts at core + 1
  li   s7, 0                # s7 = lap
  csrr tp, minstret         # tp = instructions that do not count: before here, and in the barrier
  csrr gp, mcycle           # gp = first cycle
  # private sets: s8 = first set, s9 = sets, s10 = first tag, s11 = tags
  li   t0, 64
  li   s10, 2
  bgtu s2, t0, many
  divu s9, t0, s2
  mul  s8, s0, s9
  li   s11, 14
  j    ready
many:
  li   s9, 1
  andi s8, s0, 63
  li   s11, 7
  bltu s0, t0, ready
  li   s10, 9
ready:
  slli sp, s8, 6            # sp = first private block
  slli t0, s10, 12
  add  sp, sp, t0
  li   t0, 0x80000000
  add  sp, sp, t0
  addi a7, sp, 40           # a7 = dword 5 of it, for lr/sc

lap:
  andi t6, s7, 7
  slli t6, t6, 3            # t6 = dword written in this lap
  addi a6, s7, 7
  andi a6, a6, 7
  slli a6, a6, 3
  sub  a6, a6, t6           # a6 = from there to the dword written in the lap before
  li   a0, 0                # a0 = set index
  li   a4, 1                # a4 = running block number
  add  t5, sp, t6           # t5 = address in the first tag
set:
  mv   t0, t5
  mv   a1, s11              # a1 = tags left
  li   t2, 4096
block:
  add  t3, t0, a6
  ld   t3, 0(t3)
  xor  s6, s6, t3
  mul  s6, s6, s5
  add  s6, s6, a4
  sd   s6, 0(t0)
  addi a4, a4, 1
  add  t0, t0, t2
  addi a1, a1, -1
  bnez a1, block
  addi t5, t5, 64
  addi a0, a0, 1
  bltu a0, s9, set

  # units part: a0 = repetitions left
  ld   a0, 16(s1)
units:
  # stores of 1, 2 and 4 bytes over an 8-byte one, then loads of every size
  sd   s6, 32(sp)
  srli t0, s6, 9
  sb   t0, 33(sp)
  srli t1, s6, 21
  sh   t1, 34(sp)
  srli t2, s6, 5
  sw   t2, 36(sp)
  ld   t3, 32(sp)
  lb   t4, 33(sp)
  lhu  t5, 34(sp)
  lw   t6, 36(sp)
  add  t3, t3, t4
  xor  t3, t3, t5
  sub  t3, t3, t6
  # load reserved, store conditional
1:
  lr.d t0, (a7)
  add  t0, t0, t3
  sc.d t1, t0, (a7)
  bnez t1, 1b
  xor  s6, s6, t0
  mulhu t1, s6, s5
  mulh t2, s6, s5
  sraiw t4, s6, 7
  sltu t5, t1, t2
  add  s6, s6, t1
  xor  s6, s6, t2
  add  s6, s6, t4
  add  s6, s6, t5
  # numbers with a fraction: x and y are 1 to 65536
  slli t0, s6, 48
  srli t0, t0, 48
  addi t0, t0, 1            # x
  slli t1, s6, 32
  srli t1, t1, 48
  addi t1, t1, 1            # y
  fcvt.d.lu fa0, t0
  fcvt.d.lu fa1, t1
  fmul.d fa2, fa0, fa1
  fmadd.d fa3, fs0, fa1, fa0  # fs0: from the last slow part, not a whole number
  fsub.d fa4, fa3, fa2
  fsd  fa4, 48(sp)
  fld  fa5, 48(sp)
  fcvt.s.d fa6, fa5
  fcvt.s.d fa7, fa3
  fmul.s ft0, fa6, fa7
  fmv.x.d t2, fa5
  fmv.x.w t3, ft0
  flt.d t4, fa3, fa2
  fcvt.l.d t5, fa3, rtz
  xor  s6, s6, t2
  add  s6, s6, t3
  xor  s6, s6, t4
  add  s6, s6, t5
  # one time in eight, the units that take many cycles
  andi t6, a0, 7
  bnez t6, 2f
  srli t2, s6, 40
  ori  t2, t2, 1
  divu t3, s6, t2
  rem  t4, s6, t2
  divw t5, s6, t2
  xor  s6, s6, t3
  add  s6, s6, t4
  xor  s6, s6, t5
  fdiv.d fs0, fa0, fa1
  fsqrt.d fs1, fa1
  fcvt.s.d ft1, fa0
  fcvt.s.d ft2, fa1
  fdiv.s ft3, ft1, ft2
  fsqrt.s ft4, ft1
  fmv.x.d t2, fs0
  fmv.x.d t3, fs1
  fmv.x.w t4, ft3
  fmv.x.w t5, ft4
  xor  s6, s6, t2
  add  s6, s6, t3
  xor  s6, s6, t4
  add  s6, s6, t5
2:
  mul  s6, s6, s5
  add  s6, s6, a0
  addi a0, a0, -1
  bnez a0, units

  # shared counter (lap mod 4) += core + 1
  andi t0, s7, 3
  slli t0, t0, 6
  add  t0, t0, s4
  addi t1, s0, 1
  addi t2, t0, 0x80
  ld   t3, 0(t2)
  amoadd.d zero, t1, (t2)
  # contended block, dword (core mod 8) += lap + 1
  andi t0, s0, 7
  slli t0, t0, 3
  add  t0, t0, s4
  addi t0, t0, 0x180
  addi t1, s7, 1
  ld   t3, 0(t0)
  amoadd.d zero, t1, (t0)
  # broadcast: slot lap mod 2, written by core lap mod cores
  andi a5, s7, 1
  slli a5, a5, 6
  add  a5, a5, s4
  addi a5, a5, 0x1c0
  remu t0, s7, s2
  bne  t0, s0, wrote
  mul  t1, t1, s5
  sd   t1, 0(a5)
wrote:
  fence
  csrr a2, minstret
  jal  ra, barrier
  csrr a3, minstret
  sub  a3, a3, a2
  add  tp, tp, a3
  ld   t1, 0(a5)
  xor  s6, s6, t1
  bltu s7, s3, lap          # s7 was already moved to the next lap by the barrier

  # the private blocks once more: what the last lap wrote
  addi t6, s7, -1
  slli t6, t6, 3
  add  t5, sp, t6
  li   a0, 0
  li   t2, 4096
again:
  mv   t0, t5
  mv   a1, s11
3:
  ld   t3, 0(t0)
  xor  s6, s6, t3
  mul  s6, s6, s5
  add  t0, t0, t2
  addi a1, a1, -1
  bnez a1, 3b
  addi t5, t5, 64
  addi a0, a0, 1
  bltu a0, s9, again

  # result, cycles, useful instructions
  slli t0, s0, 3
  add  t0, t0, s4
  sd   s6, 0x400(t0)
  csrr t1, mcycle
  sub  t1, t1, gp
  addi t0, t0, 0x7ff
  sd   t1, 1(t0)
  csrr t1, minstret
  sub  t1, t1, tp
  sd   t1, 0x401(t0)
  fence
  li   t2, 1
  addi t3, s4, 0x240
  amoadd.d zero, t2, (t3)
  bnez s0, park
alldone:
  ld   t4, 0(t3)
  bne  t4, s2, alldone
  fence
  # a7 = verdict
  li   a0, 0
  addi t0, s4, 0x400
  li   t1, 0x80000c00
check:
  ld   t2, 0(t0)
  ld   t3, 0(t1)
  addi a7, a0, 2
  bne  t2, t3, verdict
  addi t0, t0, 8
  addi t1, t1, 8
  addi a0, a0, 1
  bltu a0, s2, check
  # total of the shared counters and of the contended block
  li   a0, 0
  li   a1, 4
  addi t0, s4, 0x80
4:
  ld   t5, 0(t0)
  add  a0, a0, t5
  addi t0, t0, 64
  addi a1, a1, -1
  bnez a1, 4b
  li   a1, 8                # t0 is now the contended block
5:
  ld   t5, 0(t0)
  add  a0, a0, t5
  addi t0, t0, 8
  addi a1, a1, -1
  bnez a1, 5b
  ld   t1, 24(s1)
  addi a7, s2, 2
  bne  a0, t1, verdict
  li   a7, 1
verdict:
  li   t0, 0x60000000
  ld   t1, 32(s1)
  beqz t1, finish
  li   t2, 0x80001800
  li   t4, 0x400
  add  t4, t4, t2
  addi t3, t0, 8
  mv   a1, s2
6:
  # The mmio area is 1 KiB and then starts again: two words for every core fit up to 63 cores. For more, make_program.py assembles the other
  # form, cycles * 2^32 + instructions in one word. Only report programs run this loop; both forms have the same length, so that a program
  # and its report version have the same code everywhere else.
.if PACKED
  ld   t5, 0(t2)
  ld   t6, 0(t4)
  slli t5, t5, 32
  add  t5, t5, t6
  sd   t5, 0(t3)
  addi t2, t2, 8
  addi t4, t4, 8
  addi t3, t3, 8
.else
  ld   t5, 0(t2)
  sd   t5, 0(t3)
  ld   t5, 0(t4)
  sd   t5, 8(t3)
  addi t2, t2, 8
  addi t4, t4, 8
  addi t3, t3, 16
.endif
  addi a1, a1, -1
  bnez a1, 6b
  fence
finish:
  sd   a7, 0(t0)            # 64 bits: with 32 the bus shows the value twice
park:
  j    park

  .balign 4
trap:
  csrr t0, mhartid
  addi t0, t0, 256
  li   t1, 0x60000000
  sd   t0, 0(t1)
7:
  j    7b

barrier:                    # last core to arrive resets the count and moves the sense to lap + 1
  addi s7, s7, 1
  li   t2, 1
  amoadd.d t3, t2, (s4)
  addi t3, t3, 1
  bne  t3, s2, spin
  sd   zero, 0(s4)
  fence
  sd   s7, 0x40(s4)
  fence
  ret
spin:
  ld   t3, 0x40(s4)
  bltu t3, s7, spin
  fence
  ret
