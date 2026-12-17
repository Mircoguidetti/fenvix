/* Carico del risveglio: gira a 0x80008000 (RAM). .bss e .data in RAM dopo il codice, non azzerate (si scrivono
   prima di leggerle). */
MEMORY { RAM (rwx) : ORIGIN = 0x80008000, LENGTH = 0x2000 }
SECTIONS {
  .text : { *(.text.start) *(.text*) *(.rodata*) *(.srodata*) } > RAM
  .data : { *(.data*) *(.sdata*) *(.bss*) *(.sbss*) } > RAM
  /DISCARD/ : { *(.comment) *(.riscv.attributes) }
}
