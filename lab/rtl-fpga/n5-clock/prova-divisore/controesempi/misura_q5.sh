#!/bin/bash
# Buchi del controllo Q5 nella v0: per ogni file, la versione salvata (r_o = r2) e una con r_o = r1 (così r2 non esce
# dal chip da un filo): conversione con il convertitore di oggi, poi interprete FNX-IR contro Verilator, 3 semi.
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): bash .../controesempi/misura_q5.sh
set -u
C=$(cd "$(dirname "$0")" && pwd)
L=/tmp/n5_q5; rm -rf "$L"; mkdir -p "$L"
CONV="$C/../../../fase1/fnxir/converti.py"
for f in q q2 qf qc qvf; do
  for var in r2 r1; do
    v="$L/${f}_$var.v"
    sed "s/assign r_o = r2;/assign r_o = $var;/" "$C/$f.v" > "$v"
    grep -q "assign r_o = $var;" "$v" || { echo "$f $var: riga r_o non trovata"; continue; }
    esito=$(python3 -I "$CONV" verilog "$v" --top q -o "$L/${f}_$var.fnx" 2>&1 | head -1)
    if [ ! -s "$L/${f}_$var.fnx" ]; then echo "$f.v r_o=$var: FERMATO dal convertitore: $esito"; continue; fi
    verilator --cc --exe --build -Wno-fatal -O2 --prefix Vq --Mdir "$L/o_${f}_$var" "$v" "$C/banco_q.cpp" -o banco >/dev/null 2>&1
    r=$(for s in 7 11 23; do python3 -I "$C/prova_q.py" "$L/o_${f}_$var/banco" "$L/${f}_$var.fnx" $s | grep -o "[0-9]*$"; done | paste -sd/)
    echo "$f.v r_o=$var: ACCETTATO dal convertitore, differenze semi 7/11/23: $r"
  done
done
