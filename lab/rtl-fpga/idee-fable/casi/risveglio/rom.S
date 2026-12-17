# Caricatore nella ROM (0x10000): azzera i segni MMIO, copia il carico (payload.bin) a 0x80008000, fence.i, salta.
.section .text.start, "ax", @progbits
.option norvc
.globl _start
_start:
  li t0, 0x60000000
  sw zero, 0(t0)
  sw zero, 4(t0)
  sw zero, 8(t0)
  la a0, carico
  la a1, carico_fine
  li a2, 0x80008000
1:
  lw t1, 0(a0)
  sw t1, 0(a2)
  addi a0, a0, 4
  addi a2, a2, 4
  bltu a0, a1, 1b
  fence
  fence.i
  li a2, 0x80008000
  jr a2
.align 3
carico:
  .incbin "payload.bin"
.align 2
carico_fine:
