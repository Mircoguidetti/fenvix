# Secondo modo, indipendente da mappa.py: stessi conteggi con awk (campi separati da ;), anche nei due gruppi per
# emulazione. Colonne: 1 azienda, 3 uvm, 4 principale, 5 cocotb, 6 cpp, 7 banco_c, 8 verilator, 9 sim_commerciale,
# 10 emulazione
BEGIN { FS = ";"; g[1] = "tutte"; g[2] = "nominano emulazione o prototipo FPGA"; g[3] = "non la nominano" }
NR == 1 || NF == 0 || $1 == "" { next }
{ tot++; aggiungi(1); if ($10 == 1) aggiungi(2); else aggiungi(3) }
function aggiungi(k) { n[k]++; u[k] += $3; c[k] += $5; p[k] += $6; bc[k] += $7; v[k] += $8; s[k] += $9; e[k] += $10
  pr[k, $4]++; chiavi[$4] = 1; if ($4 ~ /UVM/) up[k]++; if ($4 ~ /cocotb/) cp[k]++ }
function riga(nome, x, m) { printf "  %s: %d su %d = %.1f%%\n", nome, x, m, 100*x/m }
END { if (tot == 0) { print "nessuna azienda nel file" > "/dev/stderr"; exit 1 }
  for (k = 1; k <= 3; k++) {
    printf "%s: %d aziende\n", g[k], n[k]
    if (n[k] == 0) continue
    riga("UVM nominato", u[k], n[k]); riga("cocotb nominato", c[k], n[k]); riga("C/C++ nominato come linguaggio", p[k], n[k]); riga("banchi in C/C++ o DPI detti esplicitamente", bc[k], n[k])
    riga("Verilator", v[k], n[k]); riga("simulatore commerciale nominato", s[k], n[k])
    riga("emulazione o prototipo FPGA", e[k], n[k])
    fflush(); cmd = "LC_ALL=C sort"
    for (q in chiavi) if ((k, q) in pr) printf "  metodo principale %s: %d su %d = %.1f%%\n", q, pr[k, q], n[k], 100*pr[k, q]/n[k] | cmd
    close(cmd)
    riga("UVM come metodo principale (anche con cocotb)", up[k], n[k])
    riga("cocotb come metodo principale (anche con UVM)", cp[k], n[k])
  } }
