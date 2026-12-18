#!/bin/bash
export PATH=/home/claude/strumenti/inst/bin:/home/claude/strumenti/circt/bin:$PATH LD_LIBRARY_PATH=/home/claude/strumenti/inst/lib
PY=/home/claude/strumenti/venv/bin/python
F2=/home/claude/fenvix/lab/rtl-fpga/fase2
ulimit -v 13000000
for d in motore compilatore modello debug; do
  cd $F2/$d
  for t in test/test_*.py; do
    case $t in *guasti*) [ "$1" = guasti ] || continue;; *) [ "$1" = guasti ] && continue;; esac
    s=$(date +%s); timeout 7200 $PY $t > ${LOG:-/tmp}/log_$(basename $d)_$(basename $t .py).txt 2>&1; e=$?
    echo "$d/$t esito $e secondi $(( $(date +%s) - s )) ultima: $(tail -1 ${LOG:-/tmp}/log_$(basename $d)_$(basename $t .py).txt | cut -c1-150)"
  done
done
