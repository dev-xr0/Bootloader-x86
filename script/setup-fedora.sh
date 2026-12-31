#!/bin/bash

# Mettre à jour les dépots
sudo dnf update -y

# Installation des paquets nécessaire :
# nasm => Compilateur asm en bin
# qemu-system => système de virtualisation pour lancer le binaire finale
# bison / flex => Vérification de la bonne syntaxe du code source
# gmp-devel => Gére les grands nombres
# libmpc-devel => Gére les nombres flottants
# mpfr-devel => Gére les calcules complexes
# texinfo => Gére la création du manuel d'utilisation
sudo dnf install nasm qemu-system-x86 bison flex gmp-devel libmpc-devel mpfr-devel texinfo gcc gcc-c++ make -y

cd ..

rm -fr cross_compiler_c

mkdir -p tmp cross_compiler_c
cd tmp

LAST_RELEASE_TAG=$(curl -s https://api.github.com/repos/dev-xr0/Auto-Build-Cross-Compiler-C/releases | jq -r '.[].tag_name' | sed '/i386-elf/!d' | head -n 1)

echo "Version => $LAST_RELEASE_TAG"

curl -L -o cross_compiler_c.tar.gz "https://github.com/dev-xr0/Auto-Build-Cross-Compiler-C/releases/download/${LAST_RELEASE_TAG}/cross_compiler_c_${LAST_RELEASE_TAG}.tar.gz"

tar -xzf cross_compiler_c.tar.gz -C ../cross_compiler_c

rm -rf ../tmp
