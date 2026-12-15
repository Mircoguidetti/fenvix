/* Programma nella ROM di avvio (0x10000, vettore di reset S8h); dati solo in DTIM (0x80000000, 16 KB). */
MEMORY { ROM (rx) : ORIGIN = 0x10000, LENGTH = 0x8000
         DTIM (rw) : ORIGIN = 0x80000000, LENGTH = 0x4000 }
SECTIONS {
  .text : { *(.text.start) *(.text*) *(.rodata*) *(.srodata*) } > ROM
  /DISCARD/ : { *(.data*) *(.sdata*) *(.bss*) *(.sbss*) *(.comment) *(.riscv.attributes) }
}
