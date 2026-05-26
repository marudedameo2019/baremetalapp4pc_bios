#!/bin/bash
set -e

echo "=== コンパイル ==="
gcc -c -g boot.s
g++ -c -g -ffreestanding -fno-rtti -fno-exceptions -O2 main.cpp

echo "=== デバッグ情報付きのバイナリ ==="
ld -T link.ld -Map=hello.map boot.o main.o -o hello.elf

echo "=== RAWディスクイメージの作成 ==="
objcopy -O binary hello.elf hello.bin

echo "=== ビルド完了 ==="
