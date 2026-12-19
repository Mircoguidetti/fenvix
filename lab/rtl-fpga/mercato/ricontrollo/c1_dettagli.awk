# Secondo modo di c1_dettagli.py. Uso (da lab/rtl-fpga/mercato):
# awk -F';' -f ricontrollo/c1_dettagli.awk dati/gruppi-per-azienda.csv dati/prove.csv
FNR == 1 { f++; next }
f == 1 && $11 == "C1" && $3 == "fuori" {
  if ($9 != "1") se++
  if ($9 != "1" && $10 != "1") { n++; scelta[$1] = 1; if ($8 == "1") sim++ }
}
f == 2 && ($1 in scelta) { m = split($5, u, / \| /); for (i = 1; i <= m; i++) { if (u[i] ~ /^ *fondi:/) continue; k = $1 SUBSEP u[i]; if (!(k in visto)) { visto[k] = 1; nf[$1]++ } } }
END {
  printf "C1 fuori senza emulatore ne FPGA: %d; con VCS/Xcelium/Questa/ModelSim %d; solo UVM %d\n", n, sim, n - sim
  # lista ordinata (il for-in di awk non fissa l'ordine): ordinamento per inserzione, senza programmi esterni
  for (a in scelta) if (nf[a] == 1) una++; else { k = ++np; v[k] = a; while (k > 1 && v[k-1] > v[k]) { t = v[k]; v[k] = v[k-1]; v[k-1] = t; k-- } }
  for (i = 1; i <= np; i++) piu = piu (i > 1 ? ", " : "") v[i]
  printf "con una sola fonte %d; con piu fonti %d (%s)\n", una, n - una, piu
  printf "C1 fuori senza emulatore nominato (FPGA ammessa): %d\n", se
}
