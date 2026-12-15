# Avvio del programma di prova per Rocket (S8h, S8j): pila in cima alla memoria dati (PILA da compila.sh), main,
# poi wfi per sempre.
.section .text.start, "ax", @progbits
.globl _start
_start:
  li sp, PILA
  call main
1:
  wfi
  j 1b
