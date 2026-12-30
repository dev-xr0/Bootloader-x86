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

cd ../../

# Récupération des numéros des versions actuelles de GCC et de Binutils
VERSION_BINUTILS_LAST_CHECK=$(curl 'https://ftp.gnu.org/gnu/binutils/?C=M;O=D' | sed s/'>'/'\n'/g | grep 'href="binutils-'.*'.tar.gz"' | sed s/'<a href="binutils-'//g | sed s/'.tar.gz"'//g | head --lines=1)
VERSION_GCC_LAST_CHECK=$(curl 'https://ftp.gnu.org/gnu/gcc/?C=M;O=D' | sed s/'>'/'\n'/g | grep 'href="gcc-'.*'/"' | sed s/'<a href="gcc-'//g | sed s/..$//g | head --lines=1)

rm -fr cross_compiler_c
mkdir -p cross_compiler_c
cd cross_compiler_c

# Téléchargement du code source du compilateur
curl -O https://ftp.gnu.org/gnu/gcc/gcc-${VERSION_GCC_LAST_CHECK}/gcc-${VERSION_GCC_LAST_CHECK}.tar.gz
curl -O https://ftp.gnu.org/gnu/binutils/binutils-${VERSION_BINUTILS_LAST_CHECK}.tar.gz

# Extration du code source compressés
tar -xf gcc-${VERSION_GCC_LAST_CHECK}.tar.gz
tar -xf binutils-${VERSION_BINUTILS_LAST_CHECK}.tar.gz

# Suppression des fichiers compressés plus nécessaire
rm -f gcc-${VERSION_GCC_LAST_CHECK}.tar.gz binutils-${VERSION_BINUTILS_LAST_CHECK}.tar.gz

# Création des répertoire de build du compilateur
mkdir -p gcc-build binutils-build cross-compiler-build

export TARGET="i386-elf"
export PREFIX="$PWD/cross-compiler-build"
export PATH="$PWD/cross-compiler-build/bin:$PATH"

# Configurer le paramatère du build :
# --target => architecture du compilateur: i386 => 32 bits (Intel 3ème gen)
# --prefix => dossier d'installation du compilateur
# --with-sysroot => Ne cherche pas les bibliothèque du systèmes hôtes
# --disable-nls => Ne cherche pas les bibliothèque pour traduire les messages d'erreur
# --disable-werror => Ne s'arrête pas après un avertissement
# --without-headers => Ne cherche pas les fichiers headers du systèmes hôtes
# --enable-languages => Choix des langages que pourra être compiler

cd binutils-build
../binutils-${VERSION_BINUTILS_LAST_CHECK}/configure --target=$TARGET --prefix="$PREFIX" --with-sysroot --disable-nls --disable-werror
# make => compilation de binutils
# make install => copie des fichiers de builtils dans le dossier configurer prefix
# -j$(nproc) => Définition du nombre de coeurs cpu utilisé pour la compilation en récupérant la valeur du nombre de coeur totale de la machine hôte via la commande nproc
make -j$(nproc)
make install

cd ../gcc-build
../gcc-${VERSION_GCC_LAST_CHECK}/configure --target=$TARGET --prefix="$PREFIX" --disable-nls --enable-languages=c --without-headers
# make all-gcc => compilation du compilateur
# make all-target-libgcc => compilation qu'une librairie gére les calculs
# make install-gcc => copie des fichiers de gcc dans le dossier configurer prefix
# make install-target-libgcc => copie des fichiers de la librairie dans le dossier configurer prefix
make all-gcc -j$(nproc)
make all-target-libgcc -j$(nproc)
make install-gcc
make install-target-libgcc

# Supprimer les fichiers plus nécessaire
cd ..
rm -rf gcc-build binutils-build binutils-${VERSION_BINUTILS_LAST_CHECK} gcc-${VERSION_GCC_LAST_CHECK}
