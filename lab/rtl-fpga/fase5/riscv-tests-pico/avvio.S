# Avvio nostro per un programma di `tests/` del repository di PicoRV32 (al posto di firmware/start.S, che li mette
# tutti in fila e usa interruzioni e istruzioni che il nostro chip non ha). Compilare con -DPROVA=<nome>
# -DPROVA_RET=<nome>_ret, gli stessi nomi dati al programma. Ogni programma, se passa, scrive "<nome>..OK\n" a
# 0x10000000 e salta a PROVA_RET; se sbaglia scrive "ERROR\n" ed esegue ebreak, senza passare di qui.
.section .text.start, "ax", @progbits
.globl _start
.globl PROVA_RET
_start:
# registri a 0: nel chip partono X, e il banco non può scegliere su un dato che dipende da X (P1, come fase1)
.irp r, 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
  li x\r, 0
.endr
  jal zero, PROVA
PROVA_RET:
  li t0, 0x10000004        # il banco segna la fine con il valore scritto qui
  li t1, 0x600D            # solo chi arriva qui lo scrive
  sw t1, 0(t0)
  ebreak                   # trap: il banco si ferma
