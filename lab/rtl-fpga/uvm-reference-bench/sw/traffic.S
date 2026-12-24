# Traffic program of the UVM reference bench: every core works (docs/rtl-fpga/uvm-reference-bench/PIANO.md, section 2).
# RV64IMA, no stack, no interrupts. Memory map (128 KiB at 0x80000000), kept in step with traffic_model.svh:
#   0x0000-0x0fbf code, 0x0fc0 parameters (cores, laps), written by make_hex.py and never by the program
#   0x1000 barrier count, 0x1040 barrier sense, 0x1080 four counters (one block each), 0x1180 contended block,
#   0x11c0 and 0x1200 broadcast blocks, 0x1240 cores that finished
#   tags 2-31 of every L1 set: private blocks (address = tag * 4096 + set * 64)
#
# Each core, each lap: for each private block, read the dword written in the lap before, accumulate, write this lap's dword;
# read and then add to a shared counter and to the contended block (the read makes some cores ask to go from reader to writer); core (lap mod cores) writes the broadcast block; barrier; everybody reads the broadcast block.
# At the end each core writes its accumulator to 0x60000008 + 8 * core; core 0 waits for all of them, writes the total of the
# shared counters to 0x60000008 + 8 * cores and then 1 to 0x60000000 (test finished).
.globl _start
.option norvc
_start:
  csrr s0, mhartid
  li   s1, 0x80000fc0
  ld   s2, 0(s1)            # s2 = cores
  ld   s3, 8(s1)            # s3 = laps
  li   s4, 0x80001000       # s4 = shared area
  li   s5, 0x9e3779b97f4a7c15 # s5 = K
  addi s6, s0, 1            # s6 = accumulator, starts at core + 1
  li   s7, 0                # s7 = lap
  # private sets: s8 = first set, s9 = sets, s10 = first tag, s11 = tags
  li   t0, 64
  li   s10, 2
  bgtu s2, t0, many
  divu s9, t0, s2
  mul  s8, s0, s9
  li   s11, 30
  j    lap
many:
  li   s9, 1
  andi s8, s0, 63
  li   s11, 15
  bltu s0, t0, lap
  li   s10, 17
lap:
  andi t6, s7, 7
  slli t6, t6, 3            # t6 = dword written in this lap
  addi a6, s7, 7
  andi a6, a6, 7
  slli a6, a6, 3
  sub  a6, a6, t6           # a6 = from there to the dword written in the lap before
  li   a0, 0                # a0 = set index
  li   a4, 1                # a4 = running block number
set:
  add  t0, s8, a0
  slli t0, t0, 6
  slli t1, s10, 12
  add  t0, t0, t1
  li   t1, 0x80000000
  add  t0, t0, t1
  add  t0, t0, t6           # t0 = address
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
  addi a0, a0, 1
  bltu a0, s9, set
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
  jal  ra, barrier
  ld   t1, 0(a5)
  xor  s6, s6, t1
  bltu s7, s3, lap          # s7 was already moved to the next lap by the barrier
  # results
  slli t0, s0, 3
  li   t1, 0x60000008
  add  t0, t0, t1
  sd   s6, 0(t0)
  fence
  li   t2, 1
  addi t3, s4, 0x240
  amoadd.d zero, t2, (t3)
  bnez s0, park
alldone:
  ld   t4, 0(t3)
  bne  t4, s2, alldone
  fence
  # total of the shared counters and of the contended block
  li   a0, 0
  li   a1, 4
  addi t0, s4, 0x80
c1:
  ld   t5, 0(t0)
  add  a0, a0, t5
  addi t0, t0, 64
  addi a1, a1, -1
  bnez a1, c1
  li   a1, 8                # t0 is now the contended block
c2:
  ld   t5, 0(t0)
  add  a0, a0, t5
  addi t0, t0, 8
  addi a1, a1, -1
  bnez a1, c2
  slli t0, s2, 3
  add  t0, t0, t1
  sd   a0, 0(t0)
  fence
  li   t0, 0x60000000
  li   t2, 1
  sw   t2, 0(t0)
park:
  j    park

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
