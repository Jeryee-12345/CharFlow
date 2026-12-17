OUTPUT_ARCH(riscv)
ENTRY(_start)
MEMORY { RAM (rwx) : ORIGIN = 0x00000000, LENGTH = 32K }
SECTIONS {
 .text : { KEEP(*(.text.start)) *(.text .text.*) } > RAM
 .rodata : { *(.rodata .rodata.*) } > RAM
 .data : { . = ALIGN(4); __global_pointer$ = . + 0x800; *(.sdata .sdata.* .data .data.*) } > RAM
 .bss (NOLOAD) : { . = ALIGN(4); _bss_start = .; *(.sbss .sbss.* .bss .bss.* COMMON) . = ALIGN(4); _bss_end = .; } > RAM
 _stack_top = ORIGIN(RAM) + LENGTH(RAM);
 ASSERT(_bss_end + 2048 <= _stack_top, "RAM overflow: reserve 2 KiB stack")
 /DISCARD/ : { *(.comment .eh_frame .riscv.attributes) }
}
