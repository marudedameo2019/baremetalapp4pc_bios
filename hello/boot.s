.intel_syntax noprefix

.code16
.global _start
_start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7c00

    # BIOS機能を使い64bitコードであるセクタ1以降を 0x7E00 へ読み込む
    xor ax, ax
    mov es, ax
    mov bx, 0x7e00      # ES:BX = 0x0000:0x7E00

    mov ax, offset _sectors_to_read_imm
    mov ah, 0x02        # BIOS セクタ読み込み機能
    mov ch, 0           # シリンダ 0
    mov cl, 2           # セクタ 2（セクタ1がMBRなので、その直後から）
    mov dh, 0           # ヘッド 0
    # dl はBIOSが起動ドライブ番号（0x80など）を入れてくれているのでそのまま利用
    sti
    int 0x13
    cli

    # 32bitプロテクトモードへの移行
    mov ax, 0x2401    # AX = 0x2401 (A20有効化のファンクション)
    sti
    int 0x15          # BIOS割り込み呼び出し
    cli
    lgdt [gdt_ptr]
    mov eax, cr0
    or eax, 1
    mov cr0, eax
    jmp 0x08:start32

.code32
start32:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    # 暫定ページテーブルの構築 (0x1000 〜 0x4000)
    mov edi, 0x1000
    xor eax, eax
    mov ecx, 3072         # 1024 * 3 = 3072。3072 * 4 byte = 12KiB = 0x3000 bytes
    rep stosd

    mov dword ptr [0x1000], 0x00002003 # 上位32bitは全て0なので変更しない
    mov dword ptr [0x2000], 0x00003003
    mov dword ptr [0x3000], 0x00000083 

    # PAEとロングモードの有効化
    mov eax, 0x1000
    mov cr3, eax

    mov eax, cr4
    or eax, 0x20
    mov cr4, eax

    mov ecx, 0xc0000080
    rdmsr
    or eax, 0x00000100
    wrmsr

    mov eax, cr0
    or eax, 0x80000000
    mov cr0, eax

    # 64bitモードへ
    jmp 0x18:start64

# ────────────────────────────────────────────────────────
# GDT定義＆フットプリント
# ────────────────────────────────────────────────────────
.align 8
gdt_start:
    .quad 0x0000000000000000
    .quad 0x00cf9a000000ffff
    .quad 0x00cf92000000ffff
    .quad 0x00209a0000000000
    .quad 0x0000920000000000
gdt_end:

gdt_ptr:
    .word gdt_end - gdt_start - 1
    .long gdt_start

.org 446
    .quad 0
    .quad 0
    .quad 0
    .quad 0

.org 510
.word 0xaa55

.section .text64, "ax", @progbits
.code64
start64:
    # セグメントの確定
    mov ax, 0x20
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    mov rsp, offset stack_top
    call main
forever:
    hlt
    jmp forever

.section .note.GNU-stack,"",@progbits
.section .bss
.align 16
stack_bottom:
    .skip 0x4000
stack_top:
