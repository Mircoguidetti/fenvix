#!/bin/bash
# piccola memoria dei .o del runtime di Verilator (uguali per tutti i casi): OBJCACHE documentato, Verilator non cambia
rt=0; for a in "$@"; do case "$a" in */share/verilator/include/verilated*.cpp) rt=1;; esac; done
if [ $rt = 0 ]; then exec "$@"; fi
o=""; p=""; for a in "$@"; do [ "$p" = "-o" ] && o="$a"; p="$a"; done
D=${RACC_LAVORO:-/tmp/racc-lavoro}/cache; mkdir -p $D; k=$D/$(printf '%s\n' "$@" | sha1sum | cut -c1-40)
if [ -f $k.o ]; then cp $k.o "$o"; [ -f $k.d ] && cp $k.d "${o%.o}.d"; exit 0; fi
"$@" || exit $?
cp "$o" $k.o.$$ && mv $k.o.$$ $k.o; [ -f "${o%.o}.d" ] && cp "${o%.o}.d" $k.d
exit 0
