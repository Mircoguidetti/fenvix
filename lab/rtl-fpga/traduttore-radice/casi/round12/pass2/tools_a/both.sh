#!/bin/bash
# both.sh FILE... : check.py e jd.py su ogni file; top = nome del file; //C nella prima riga = clock
. /tmp/rev_g12p2_a/tools/env.sh
one() { f=$1; t=$(basename ${f%.sv}); c=$(sed -n '1s/^\/\/C //p' $f); [ -z "$c" ] && { grep -q 'input clk' $f && c=clk=2 || c=-; }
 a=$(timeout 100 python3 -I $C $f $t - $c 2>&1 | grep -v "^\[" | tail -1 | cut -c1-420); b=$(timeout 100 python3 -I $J $f $t $c 2>&1 | grep -v "^\[" | tail -1 | cut -c1-420); printf '%s\n   C %s\n   J %s\n' "$t" "$a" "$b"; }
export -f one; export C J
printf '%s\n' "$@" | xargs -P 2 -I{} bash -c 'one {}'
