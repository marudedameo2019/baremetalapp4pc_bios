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

    # 1文字出力
    mov ah, 0x0E    # BIOSテレタイプ出力ファンクションを指定
    mov al, '1'     # 出力したい文字をALにセット
    mov bh, 0x00    # ページ番号 (通常は0でOK)
    mov bl, 0x07    # 文字色 (グラフィックモード時のみ有効、通常は0x07でOK)
    int 0x10        # BIOS割り込み実行

    hlt

.org 446
    .quad 0
    .quad 0
    .quad 0
    .quad 0

.org 510
.word 0xaa55
