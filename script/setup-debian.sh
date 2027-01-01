#!/bin/bash

# Mettre à jour les dépots
sudo apt update -y

# Installation des paquets nécessaire :
# nasm => Compilateur asm en bin
# qemu-system => système de virtualisation pour lancer le binaire finale
# bison / flex => Vérification de la bonne syntaxe du code source
# libgmp3-dev => Gére les grands nombres
# libmpc-dev => Gére les nombres flottants
# libmpfr-dev => Gére les calcules complexes
# texinfo => Gére la création du manuel d'utilisation
sudo apt install nasm qemu-system-x86 bison flex libgmp3-dev libmpc-dev libmpfr-dev texinfo gcc gcc-c++ make -y

cd ..

rm -fr cross_compiler_c

mkdir -p tmp cross_compiler_c
cd tmp

curl https://raw.githubusercontent.com/dev-xr0/Auto-Build-Cross-Compiler-C/refs/heads/i386-elf/download_last_release.sh | sh

mv cross_compiler_c ..

rm -rf ../tmp
