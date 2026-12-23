#!/bin/bash
# Prova mirata del 22/12/2026 (chiesta da Mirco dopo la chiusura di N5): casi scritti a mano accanto alla prova a
# caso fuzz/prova_mirata.py. pm_elemento_a_pezzi_dati, pm_elemento_intero_e_pezzo, pm_elemento_a_pezzi_bit_da_1:
# memoria piccola con un elemento scritto a pezzi di bit con dati (giusti: devono passare con 0 differenze; con il
# convertitore di 7065644b il primo e il terzo si fermano, fermata di troppo); pm_pezzo_costante e
# pm_elemento_mai_scritto: un pezzo o un elemento che circt-verilog sostituisce con una costante (devono fermarsi);
# pm_mem_*: memorie tenute intere con un elemento scritto solo con costanti (devono passare con 0 differenze).
# pm_d6_*, pm_c56_2_*: rilievo del revisore esterno (gstack/58): `line con un commento prima sulla stessa riga o
# dentro una macro (devono fermarsi; con il convertitore di 7065644b danno un valore sbagliato in silenzio).
# Giro 2 (gstack/59, gstack/60), devono fermarsi e con 7065644b danno un valore sbagliato in silenzio: pm_cr_*: un \r
# senza \n dopo (circt-verilog lo conta come fine riga, Verilator no); pm_nome_V_*: nomi che cominciano con __V
# (saltati come variabili di Verilator); pm_d6_include_solo_circt/: `line in un file incluso solo dentro
# `ifndef VERILATOR (cartella: q.v e y.vh).
# Giro 3 (gstack/61, gstack/62), devono fermarsi e con 7065644b danno un valore sbagliato in silenzio:
# pm_nome_codificato.v (`k__x` accanto a un registro `k___05Fx`, il nome codificato da Verilator); pm_cr_include_macro/, pm_cr_include_sub/,
# pm_cr_include_D/ (\r in un file incluso con il nome da una macro, in una sottocartella, o da una -D);
# pm_gen_registro_prestato.v (variabile `g.sm` di un blocco generate contata fra i registri dell'array `sm`).
# Devono passare con 0 differenze (fermate di troppo tolte al giro 3): pm_include_defs/ (`include di soli `define
# con reset attivo basso), pm_vt_reset.v (\v con reset attivo basso).
# Giro 4 (gstack/63, gstack/64), devono fermarsi: pm_nome_escape_punto.v (`\g.k ` accanto al blocco generate g con k:
# con la correzione del giro 3 passava sbagliato), pm_gen_f0_e_blocco_f_0.v (`f[0]` e un blocco `f_0`),
# pm_modulo_chiamato_s_0.v (modulo dell'utente `s_0` accanto alle copie di `s`), pm_d6_line_da_argomento.v e
# pm_pezzo_costante_line_da_argomento.v (`line costruito da una macro con argomento: `define LA(d) `d ...; il
# secondo con la correzione del giro 3 passava sbagliato). Devono passare con 0 differenze: pm_copie_indici_diversi.v,
# pm_copie_bit_basso_diversi.v (copie di un sotto-modulo con indici o bit più basso diversi: la correzione del giro 3
# le fermava).
# Colonne della lista: file top reset(- = nessuno) clock [definizioni -D separate da |].
# Ogni file deve fermarsi o passare con 0 differenze. Convertitore v2 + confronto con Verilator (prova2.py, modi
# v2 e v0, semi 3 e 5, 200 tick attivi).
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): bash .../misura_prova_mirata.sh
# (per un altro commit: questo programma e i pm_* copiati in un albero fatto con git archive)
set -u
C=$(cd "$(dirname "$0")" && pwd)
while read -r f top rst clk defs; do
  [ "${rst:-}" = "-" ] && rst=""
  echo "== $f (top $top${rst:+, reset $rst})"
  python3 -I - "$C/../../fnxir2" "$C/$f" "$top" "${rst:-}" "${clk:-clka=2}" "${defs:-}" <<'PY' 2>&1 | cut -c1-220
import os, sys, tempfile
sys.path.insert(0, sys.argv[1])
import prova2 as P, banco2 as B2
C = sys.modules["converti"]
reset = [x for x in sys.argv[4].split(",") if x]
defs = [x for x in sys.argv[6].split("|") if x]
import shutil
with tempfile.TemporaryDirectory(prefix="n5_pc_") as cart:
    # i file si copiano byte per byte (un \r da solo deve restare: rilievo di gstack/60); una cartella si copia
    # intera e il file principale è q.v; @SELF@ = percorso di q.v, @DIR@ = cartella
    d = os.path.join(cart, "src")
    if os.path.isdir(sys.argv[2]):
        shutil.copytree(sys.argv[2], d)
    else:
        os.makedirs(d)
        shutil.copy(sys.argv[2], os.path.join(d, "q.v"))
    f = os.path.join(d, "q.v")
    for radice, _c, nomi in os.walk(d):
        for x in nomi:
            q = os.path.join(radice, x)
            with open(q, "rb") as h:
                testo = h.read()
            with open(q, "wb") as h:
                h.write(testo.replace(b"@SELF@", f.encode()).replace(b"@DIR@", d.encode()))
    lavoro = os.path.join(cart, "lavoro")
    os.makedirs(lavoro)
    try:
        p = P.prepara([f], sys.argv[3], [sys.argv[5]], lavoro, defs)
    except C.ErroreConversione as e:
        print("ERRORE del convertitore:", str(e)[:200])
        sys.exit(0)
    for seme in (3, 5):
        for modo in ("v2", "v0"):
            try:
                P.corsa(p, modo, seme, 200, reset)
                print(f"  seme {seme} modo {modo}: 0 differenze")
            except B2.Differenza as e:
                print(f"  seme {seme} modo {modo}: DIFFERENZA: {str(e)[:160]}")
PY
done <<'LISTA'
pm_elemento_a_pezzi_dati.v q
pm_elemento_intero_e_pezzo.v q
pm_elemento_a_pezzi_bit_da_1.v q
pm_pezzo_costante.v q
pm_elemento_mai_scritto.v q
pm_mem_scritta_solo_costante.v q
pm_mem_elemento_costante.v q
pm_d6_commento_prima_di_line.v q rst_n clk=2
pm_c56_2_commento_prima_di_line.v q rst_n clk=2
pm_d6_line_in_macro.v q rst_n clk=2
pm_cr_d6.v q rst_n clk=2
pm_cr_commento.v q - clka=2
pm_nome_V_array.v q - clka=2
pm_nome_V_registro.v q - clka=2
pm_nome_V_c56_3.v cima - clk=2
pm_nome_V_r55_varianti.v t - clk=2
pm_d6_include_solo_circt q rst_n clk=2
pm_nome_codificato.v q - clka=2
pm_cr_include_macro q - clka=2
pm_cr_include_sub q - clk=2
pm_cr_include_D q - clka=2 INC=`include "y.vh"
pm_gen_registro_prestato.v q - clk=2
pm_include_defs q rst_n clk=2
pm_vt_reset.v q rst_n clk=2
pm_nome_escape_punto.v q - clka=2
pm_gen_f0_e_blocco_f_0.v q - clka=2
pm_modulo_chiamato_s_0.v t - clka=2
pm_d6_line_da_argomento.v q rst_n clk=2
pm_pezzo_costante_line_da_argomento.v q - clka=2
pm_copie_indici_diversi.v t - clka=2
pm_copie_bit_basso_diversi.v t - clka=2
LISTA
