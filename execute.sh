#!/bin/bash

mkdir -p bin
mkdir -p bin/bin

nasm -f bin -o bin/bin/boot.bin src/boot/boot.asm
nasm -f bin -o bin/bin/start_protect_mode.bin src/boot/start_protect_mode.asm

cat bin/bin/boot.bin bin/bin/start_protect_mode.bin > bin/boot.bin

sudo qemu-system-i386 -drive file=bin/boot.bin,format=raw