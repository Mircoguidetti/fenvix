# Avvio del programma di prova per Rocket (S8h, S8j): pila in cima alla memoria dati (PILA da compila.sh), main,
# poi wfi per sempre.
.section .text.start, "ax", @progbits
.globl _start
_start:
  li sp, PILA
#ifdef FPU
  li t0, 0x2000       # L4: mstatus.FS = iniziale (01), così la FPU accetta le istruzioni (solo con -DFPU)
  csrs mstatus, t0
#endif
  li t0, 0x60000000   # MMIO: marcatore e controllo a 0, così quelli letti alla fine sono di questa esecuzione
  sw zero, 0(t0)      # (la memoria MMIO non si azzera con il reset; review 20)
  sw zero, 4(t0)
  call main
1:
  wfi
  j 1b
