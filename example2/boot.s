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

    # ----------------------------------------------------
    # 1. 現在のカーソル位置（VRAM内のオフセット）を取得
    # ----------------------------------------------------
    
    # 上位8ビットの読み込み
    mov al, 0x0E                # カーソル位置（上位8ビット）のインデックス
    mov dx, 0x03D4              # VGAインデックスポート
    out dx, al
    mov dx, 0x03D5              # VGAデータポート
    in  al, dx
    mov ah, al                  # ah = カーソル位置の上位8ビット

    # 下位8ビットの読み込み
    mov al, 0x0F                # カーソル位置（下位8ビット）のインデックス
    mov dx, 0x03D4              # VGAインデックスポート
    out dx, al
    mov dx, 0x03D5              # VGAデータポート
    in  al, dx                  # al = カーソル位置の下位8ビット
    
    # eax（ax）に入ったカーソル位置（0〜1999等）をebxにコピー
    movzx ebx, ax

    # ----------------------------------------------------
    # 2. 現行のカーソル位置に文字 '2' を書き込み
    # ----------------------------------------------------
    
    lea edi, [0x000B8000 + ebx * 2]
    
    mov al, '2'                 # 出力文字
    mov ah, 0x07                # 黒背景・白文字
    mov [edi], ax               # VRAMへ直接書き込み

    # ----------------------------------------------------
    # 3. カーソル位置を1つ進めて、VGAレジスタに再設定
    # ----------------------------------------------------
    
    inc ebx                     # 次の文字位置へ

    # 上位8ビットの書き込み
    mov al, 0x0E                # カーソル位置（上位8ビット）のインデックス
    mov dx, 0x03D4              # VGAインデックスポート
    out dx, al
    mov al, bh                  # bh = 新しい位置の上位8ビット
    mov dx, 0x03D5              # VGAデータポート
    out dx, al

    # 下位8ビットの書き込み
    mov al, 0x0F                # カーソル位置（下位8ビット）のインデックス
    mov dx, 0x03D4              # VGAインデックスポート
    out dx, al
    mov al, bl                  # bl = 新しい位置の下位8ビット
    mov dx, 0x03D5              # VGAデータポート
    out dx, al

    hlt

# ────────────────────────────────────────────────────────
# GDT定義＆フットプリント
# ────────────────────────────────────────────────────────
.align 8
gdt_start:
    .quad 0x0000000000000000
    .quad 0x00cf9a000000ffff
    .quad 0x00cf92000000ffff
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
