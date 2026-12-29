#!/bin/sh
# Build the current source and install it into ~/.local.
set -e
cd ~/Projects/Pixee/build-linux
# make doesn't track VERSION.txt: re-run qmake and rebuild the two files that
# embed APP_VERSION, or the binary keeps reporting the old version.
~/Qt/6.11.1/gcc_64/bin/qmake ../Pixee.pro PREFIX="$HOME/.local"
rm -f main.o Pixee.o
make -j"$(nproc)"
make install
