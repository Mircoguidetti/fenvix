# Our start-up code for a program of `tests/` of the PicoRV32 repository (in place of firmware/start.S, which puts them
# all in a row and uses interrupts and instructions that our chip does not have). Compile with -DPROGRAM=<name>
# -DPROGRAM_RET=<name>_ret, the same names given to the program. Every program, if it passes, writes "<name>..OK\n" to
# 0x10000000 and jumps to PROGRAM_RET; if it goes wrong it writes "ERROR\n" and executes ebreak, without coming here.
.section .text.start, "ax", @progbits
.globl _start
.globl PROGRAM_RET
_start:
# registers at 0: in the chip they start as X, and the bench cannot decide on data that depend on X (P1, like fase1)
.irp r, 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
  li x\r, 0
.endr
  jal zero, PROGRAM
PROGRAM_RET:
  li t0, 0x10000004        # the bench marks the end with the value written here
  li t1, 0x600D            # only a program that gets here writes it
  sw t1, 0(t0)
  ebreak                   # trap: the bench stops
