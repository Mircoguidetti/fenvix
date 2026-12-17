# Avvio in RAM dei carichi del risveglio (PIANO-RISVEGLIO.md): pila, FPU, gestore di trappola, main, wfi.
.section .text.start, "ax", @progbits
.globl _start_ram
_start_ram:
  li sp, 0x80010000
  li t0, 0x2000          # mstatus.FS = iniziale
  csrs mstatus, t0
  csrw fcsr, zero
  la t0, trappola
  csrw mtvec, t0
  call main
1:
  wfi
  j 1b

# gestore di trappola in M: salva i registri che C può cambiare, chiama gestore_c(mcause, &mepc), mret
.align 2
.globl trappola
trappola:
  addi sp, sp, -144
  sd ra, 0(sp)
  sd t0, 8(sp)
  sd t1, 16(sp)
  sd t2, 24(sp)
  sd a0, 32(sp)
  sd a1, 40(sp)
  sd a2, 48(sp)
  sd a3, 56(sp)
  sd a4, 64(sp)
  sd a5, 72(sp)
  sd a6, 80(sp)
  sd a7, 88(sp)
  sd t3, 96(sp)
  sd t4, 104(sp)
  sd t5, 112(sp)
  sd t6, 120(sp)
  csrr t0, mepc
  sd t0, 128(sp)
#if defined(C2) || defined(C3) || defined(C5)
  csrr a0, mcause
  addi a1, sp, 128
  call gestore_c
#endif
#ifdef C3
  csrr t0, mcause
  li t1, 9
  bne t0, t1, 2f
  csrw satp, zero        # ecall dal modo S: niente più memoria virtuale, si torna in M a dopo_s
  sfence.vma
  li t0, 0x1800
  csrs mstatus, t0       # MPP = M
  la t0, dopo_s
  sd t0, 128(sp)
2:
#endif
  ld t0, 128(sp)
  csrw mepc, t0
  ld ra, 0(sp)
  ld t0, 8(sp)
  ld t1, 16(sp)
  ld t2, 24(sp)
  ld a0, 32(sp)
  ld a1, 40(sp)
  ld a2, 48(sp)
  ld a3, 56(sp)
  ld a4, 64(sp)
  ld a5, 72(sp)
  ld a6, 80(sp)
  ld a7, 88(sp)
  ld t3, 96(sp)
  ld t4, 104(sp)
  ld t5, 112(sp)
  ld t6, 120(sp)
  addi sp, sp, 144
  mret

#ifdef C3
# PMP che permette tutto (in modo S senza regioni ogni accesso è vietato), tabella Sv39 a 0x80004000 con due
# gigapagine identiche (0x40000000 per l'MMIO, 0x80000000 per la RAM), satp, mret in S a lavoro_in_s; il suo ret va
# a chiama_m (ecall), la trappola torna in M a dopo_s, che torna a main.
.globl entra_in_s
entra_in_s:
  addi sp, sp, -16
  sd ra, 0(sp)
  li t0, -1
  srli t0, t0, 10
  csrw pmpaddr0, t0
  li t0, 0x1f            # NAPOT, R, W, X
  csrw pmpcfg0, t0
  li t0, 0x80004000
  li t1, 512
3:
  sd zero, 0(t0)
  addi t0, t0, 8
  addi t1, t1, -1
  bnez t1, 3b
  li t0, 0x80004000
  li t1, 0x10000000      # (0x40000000 >> 12) << 10
  ori t1, t1, 0xcf       # V R W X A D
  sd t1, 8(t0)           # voce 1
  li t1, 0x20000000      # (0x80000000 >> 12) << 10
  ori t1, t1, 0xcf
  sd t1, 16(t0)          # voce 2
  li t0, 8
  slli t0, t0, 60
  li t1, 0x80004
  or t0, t0, t1          # Sv39, radice a 0x80004000
  csrw satp, t0
  sfence.vma
  li t0, 0x1800
  csrc mstatus, t0
  li t0, 0x0800
  csrs mstatus, t0       # MPP = S
  la t0, lavoro_in_s
  csrw mepc, t0
  la ra, chiama_m
  mret
chiama_m:
  ecall
dopo_s:
  ld ra, 0(sp)
  addi sp, sp, 16
  ret
#endif
