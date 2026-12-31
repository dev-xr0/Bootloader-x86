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

LAST_RELEASE_TAG=$(curl -s https://api.github.com/repos/dev-xr0/Auto-Build-Cross-Compiler-C/releases | jq -r '.[].tag_name' | sed '/i386-elf/!d' | head -n 1)

echo "Version => $LAST_RELEASE_TAG"

curl -L -o cross_compiler_c.tar.gz "https://github.com/dev-xr0/Auto-Build-Cross-Compiler-C/releases/download/${LAST_RELEASE_TAG}/cross_compiler_c_${LAST_RELEASE_TAG}.tar.gz"

tar -xzf cross_compiler_c.tar.gz -C ../cross_compiler_c

rm -rf ../tmp
