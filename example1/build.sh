#!/bin/bash
set -e

echo "=== コンパイル ==="
gcc -c -g boot.s

echo "=== デバッグ情報付きのバイナリ ==="
ld -T link.ld boot.o -o example1.elf

echo "=== RAWディスクイメージの作成 ==="
objcopy -O binary example1.elf example1.bin

echo "=== ビルド完了 ==="
