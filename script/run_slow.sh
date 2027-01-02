#!/bin/bash

# export PATH="$PWD/cross_compiler_c/cross-compiler-build/bin:$PATH"

cd ..

mkdir -p bin
rm -rf bin/*
mkdir -p bin/file

nasm -f bin -o bin/file/boot.bin src/bootloader/bootloader.asm
nasm -f bin -o bin/file/start_protect_mode_slow.bin src/bootloader/start_protect_mode_slow.asm

# -ffreestanding => Compiler un programme qui ne va pas être executer sur un OS
# -c => Compile le code sans lien
# i386-elf-gcc -ffreestanding -c src/kernel/kernel.c -o bin/file/kernel.o
./cross_compiler_c/cross-compiler-build/bin/i386-elf-gcc -ffreestanding -c src/kernel/kernel.c -o bin/file/kernel.o

# -Ttext => Adresse de référence
# --oformat => Générer un code bin pur
# i386-elf-ld -o bin/file/kernel.bin -Ttext 0x0900 bin/file/kernel.o --oformat binary
./cross_compiler_c/cross-compiler-build/bin/i386-elf-ld -o bin/file/kernel.bin -Ttext 0x0900 bin/file/kernel.o --oformat binary


cat bin/file/boot.bin bin/file/start_protect_mode_slow.bin bin/file/kernel.bin > bin/disk.bin

sudo qemu-system-i386 -drive file=bin/disk.bin,format=raw -nic none
