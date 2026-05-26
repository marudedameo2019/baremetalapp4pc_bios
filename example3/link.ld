OUTPUT_FORMAT("elf64-x86-64")
ENTRY(_start)

SECTIONS
{
    . = 0x7C00;

    .text : {
        boot.o(.text)
    }
}
