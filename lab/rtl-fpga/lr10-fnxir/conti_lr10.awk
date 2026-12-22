# Secondo modo di conti_lr10.py, scritto da capo. Uso (dalla cartella lr10-fnxir):
# awk -f conti_lr10.awk ../fase2/numeri/dati.txt risultati/conta-10x10.txt risultati/divisione-10x10-s1.txt risultati/divisione-10x10-senza-morti-s1.txt
function teste() {
  printf "operazioni per core: 266 core per FPGA %.0f, 320 %.0f, 420 %.0f, 504 %.0f\n", ops / 2128, ops / 2560, ops / 3360, ops / 4032
  printf "porte per operazione %.2f, istruzioni x86 per operazione %.2f\n", 20000000 / ops, 5120000 / ops
}
function stampa(  k, i, mr, mc, ir, ic, p, a, s) {
  printf "%s\n", nome; p = v["parole_scambiate"]; a = v["parole_se_stretti_impacchettati_a"]; s = 34865 * xl / x64
  printf "parole: stimate %.0f, misurate %d, %.1f volte meno\n", s, p, s / p
  printf "stretti %.0f%% delle parole; impacchettati %d (%.0f%% in meno), minimo %d\n", 100 * v["parole_stretti"] / p, a, 100 - 100 * a / p, v["parole_minimo_senza_comprimere"]
  n[1] = "coppie"; n[2] = "pacchi_a"
  for (k = 1; k <= 2; k++) {
    mr = mc = -1
    for (i = 0; i < 8; i++) { if (r[n[k], i] > mr) { mr = r[n[k], i]; ir = i } if (c[n[k], i] > mc) { mc = c[n[k], i]; ic = i } }
    printf "%s: byte dello scrittore più carico %d (FPGA %d), del lettore più carico %d (FPGA %d, %.0f%% delle parole), medio %.0f\n", n[k], mr, ir, mc, ic, 100 * cw[n[k], ic] / tot[n[k]], t[n[k]] / 8
  }
  delete v; delete tot; delete r; delete c; delete cw; delete t
}
function su(x) { return x == int(x) ? x : int(x) + 1 }
FILENAME ~ /dati.txt/ { if ($1 == "lr10_x86") xl = $2; if ($1 == "chip" && $2 == "64core-F8-k96") x64 = $5; next }
FILENAME ~ /conta-/ { if ($1 == "operazioni" && !ops) { ops = $2; sub(/[^0-9].*/, "", ops) } next }
FNR == 1 { if (nome) { if (!testa) { teste(); testa = 1 } stampa() } nome = FILENAME; sub(/.*\//, "", nome) }
$1 ~ /_da_[0-7]$/ { split($1, z, "_da_"); for (i = 2; i <= 9; i++) { tot[z[1]] += $i; b = 64 * su($i / 32); r[z[1], z[2]] += b; c[z[1], i - 2] += b; cw[z[1], i - 2] += $i; t[z[1]] += b } next }
{ v[$1] = $2 }
END { stampa() }
