#!/bin/bash
set -e

echo "=== コンパイル ==="
gcc -c -g boot.s

echo "=== デバッグ情報付きのバイナリ ==="
ld -T link.ld boot.o -o example3.elf

echo "=== RAWディスクイメージの作成 ==="
objcopy -O binary example3.elf example3.bin

echo "=== ビルド完了 ==="
