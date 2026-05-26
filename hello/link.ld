OUTPUT_FORMAT("elf64-x86-64")
ENTRY(_start)

PHDRS
{
    rx_seg PT_LOAD FLAGS(5); /* [RX] */
    rw_seg PT_LOAD FLAGS(6); /* [RW] */
}

SECTIONS
{
    . = 0x7C00;

    .text : {
        boot.o(.text)
    }

    . = 0x7e00;
    _rest_of_code_start = .;
    .text64 : {
        boot.o(.text64)
        *(.text*)              /* main.cpp などのC++コード */
    }

    .rodata : { *(.rodata*) } : rx_seg
    .data   : { *(.data*) }   : rw_seg
    _rest_of_code_end = .;
    _rest_of_code_size = _rest_of_code_end - _rest_of_code_start;
    _sectors_to_read = (_rest_of_code_size + 511) / 512;
    _sectors_to_read_imm = _sectors_to_read & 0xFF;

    .bss    : { *(.bss*) }    : rw_seg
}
