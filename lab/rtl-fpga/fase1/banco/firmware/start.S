# Avvio del firmware di prova per PicoRV32 (rv32i): pila in cima alla memoria da 64 KiB, poi main, poi ebreak.
.section .text.start
.global _start
_start:
    # tutti i registri a 0: i registri della CPU non hanno valore iniziale (X) e il firmware salva in pila anche
    # quelli mai scritti; senza questo il banco riceverebbe dati che dipendono da X (decisione P1)
    li x1, 0
    li x2, 0
    li x3, 0
    li x4, 0
    li x5, 0
    li x6, 0
    li x7, 0
    li x8, 0
    li x9, 0
    li x10, 0
    li x11, 0
    li x12, 0
    li x13, 0
    li x14, 0
    li x15, 0
    li x16, 0
    li x17, 0
    li x18, 0
    li x19, 0
    li x20, 0
    li x21, 0
    li x22, 0
    li x23, 0
    li x24, 0
    li x25, 0
    li x26, 0
    li x27, 0
    li x28, 0
    li x29, 0
    li x30, 0
    li x31, 0
    li sp, 0x10000
    call main
    li t0, 0x10000004      # indirizzo di fine prova: scrive il risultato di main
    sw a0, 0(t0)
    ebreak
