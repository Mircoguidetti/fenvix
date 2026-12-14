#!/bin/sh
# Secondo modo per script/parendi.py: costo IPU/CPU per test = (2,13 * miglior_verilator_1t) / (0,048 * parendi_khz)
grep -v '^#' "$1" | awk -F, '{st=($2>$4?$2:$4); printf "%s %.2f\n",$1,(2.13*st)/(0.048*$6)}'
