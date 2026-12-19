# Luce giro 5: avvio per più tile (copia di ../../gemmini/programma/start.S con la pila e i dati di ogni hart a parte).
# Ogni hart: pila PILA - 4 KB × hartid, PMP aperta (la PMP è di ogni hart), mie = 0; l'hart 0 azzera MMIO e i flag
# di fine (FATTO, 0x80000800); poi main(hartid), poi wfi per sempre.
.section .text.start, "ax", @progbits
.globl _start
_start:
  csrr a0, mhartid
  li sp, PILA
  slli t1, a0, 12
  sub sp, sp, t1
  li t0, -1
  csrw pmpaddr0, t0
  li t0, 0x1f
  csrw pmpcfg0, t0
  csrw mie, zero
  bnez a0, 2f
  li t0, 0x60000000
  sw zero, 0(t0)
  sw zero, 4(t0)
  li t0, 0x80000800
  li t1, 64
3:
  sd zero, 0(t0)
  addi t0, t0, 8
  addi t1, t1, -1
  bnez t1, 3b
  fence
2:
  call main
1:
  wfi
  j 1b
