# Avvio del programma di prova di Gemmini: pila, PMP aperta su tutta la memoria (il TLB di Gemmini controlla gli
# accessi come modo U: con le regioni spente al reset li negherebbe; PIANO-GEMMINI.md), mie = 0 (non ha reset), MMIO a
# zero, main, poi wfi per sempre.
.section .text.start, "ax", @progbits
.globl _start
_start:
  li sp, PILA
  li t0, -1
  csrw pmpaddr0, t0   # NAPOT su tutto lo spazio
  li t0, 0x1f         # pmp0cfg: A = NAPOT, R, W, X
  csrw pmpcfg0, t0
  csrw mie, zero
  li t0, 0x60000000
  sw zero, 0(t0)
  sw zero, 4(t0)
  call main
1:
  wfi
  j 1b
