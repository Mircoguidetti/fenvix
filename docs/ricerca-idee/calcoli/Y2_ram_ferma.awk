# Y2 - RAM allocata ma non usata. METODO 2 (awk, indipendente dal Python: altro linguaggio, altro modo di contare).
# Uso (D = cartella dati, vedi Y2_ram_ferma.py per i comandi di download):
#  Google:  zcat D/goo/te/*.gz | awk -F, -v MODO=greq '...'  -> non serve: tutto in un comando:
#    { zcat D/goo/te/part-0000*.gz | sed 's/^/E,/'; zcat D/goo/tu/part-*.gz | sed 's/^/U,/'; } \
#       | awk -F, -v MODO=google -f Y2_ram_ferma.awk
#    zcat D/goo/machine_events.csv.gz | sed 's/^/M,/' + task_usage con prefisso U -> MODO=server
#  Alibaba: { sed 's/^/S,/' D/ali/container_meta.csv; sed 's/^/U,/' D/ali/cu_part.csv; } | awk -F, -v MODO=alibaba -f ...
#           sed 's/^/U,/' D/ali/mu_part.csv | awk -F, -v MODO=alimac -f Y2_ram_ferma.awk
# Differenze volute dal metodo 1: (a) percentili per "rango piu' vicino" (non interpolati) calcolati con un ordinamento
# fatto qui (shell sort scritto a mano); (b) Google: media per task come media semplice dei campioni pesata con la loro durata,
# ma la request e' la PRIMA request valida (il Python usa l'ultima); (c) Alibaba: contenitori pesati con mem_size
# presa dalla PRIMA riga di container_meta (il Python usa l'ultima).
function ordina(a, n,   g, i, j, x) {  # shell sort (mawk non ha asort)
  for (g = int(n / 2); g > 0; g = int(g / 2))
    for (i = g + 1; i <= n; i++) { x = a[i]; for (j = i; j > g && a[j - g] > x; j -= g) a[j] = a[j - g]; a[j] = x }
}
function rango(a, n, q,   k) { k = int(q / 100 * n + 0.999999); if (k < 1) k = 1; if (k > n) k = n; return a[k] }
function stampa(nome, v, n,   i, s, b) {
  s = 0; for (i = 1; i <= n; i++) { s += v[i]; b[i] = v[i] }
  ordina(b, n)
  printf "  %s: n = %d  media %5.1f%%  mediana %5.1f%%  p10 %5.1f%%  p90 %5.1f%%\n", nome, n, 100*s/n,
    100*rango(b,n,50), 100*rango(b,n,10), 100*rango(b,n,90)
}
MODO == "google" && $1 == "E" { if (NF >= 14 && $12 != "" && !(($4 "," $5) in req)) req[$4 "," $5] = $12; next }
MODO == "google" && $1 == "U" {
  if (NF < 12 || $8 == "") next
  dt = ($3 - $2) / 1e6; if (dt <= 0) next
  k = $4 "," $5; u[k] += $8 * dt; t[k] += dt; next }
MODO == "server" && $1 == "M" { if (NF >= 7 && ($4 == "0" || $4 == "2") && $7 != "") cap[$3] = $7; next }
MODO == "server" && $1 == "U" {
  if (NF < 12 || $8 == "") next
  dt = ($3 - $2) / 1e6; if (dt <= 0) next
  mu[$6] += $8 * dt; if ($2 < t0 || t0 == "") t0 = $2; if ($3 > t1) t1 = $3; next }
MODO == "alibaba" && $1 == "S" { if (NF >= 9 && !($2 in sz) && $9 != "" && $9 != "-1" && $9 != "101") sz[$2] = $9; next }
MODO == "alibaba" && $1 == "U" {
  if (NF < 12 || $2 == "" || $6 == "" || $6 < 0 || $6 > 100) next
  s[$2] += $6; c[$2]++; next }
MODO == "alimac" {
  if (NF < 10 || $5 == "" || $5 < 0 || $5 > 100) next
  s[$2] += $5; c[$2]++; next }
END {
  if (MODO == "google") {
    n = 0; su = 0; sr = 0
    for (k in t) if ((k in req) && req[k] > 0) { n++; v[n] = 1 - u[k] / t[k] / req[k]; su += u[k]; sr += req[k] * t[k] }
    print "GOOGLE 2011, metodo awk (request = prima valida)"
    stampa("per task, non usata", v, n)
    printf "  parco (pesato request x tempo): non usata %5.1f%%\n", 100 * (1 - su / sr)
  }
  if (MODO == "server") {
    d = (t1 - t0) / 1e6; n = 0; tc = 0; tu = 0
    for (m in mu) if ((m in cap) && cap[m] > 0) { n++; v[n] = 1 - mu[m] / (cap[m] * d); tc += cap[m]; tu += mu[m] / d }
    print "GOOGLE 2011 server, metodo awk"
    stampa("per server, memoria libera", v, n)
    printf "  parco server: non usata %5.1f%% della capacita'\n", 100 * (1 - tu / tc)
  }
  if (MODO == "alibaba") {
    n = 0; sw = 0; swu = 0
    for (k in c) { n++; x = s[k] / c[k] / 100; v[n] = 1 - x; if ((k in sz) && sz[k] > 0) { sw += sz[k]; swu += sz[k] * x } }
    print "ALIBABA 2018 contenitori, metodo awk (mem_size = prima riga)"
    stampa("per contenitore, non usata", v, n)
    printf "  parco (pesato mem_size): non usata %5.1f%%\n", 100 * (1 - swu / sw)
  }
  if (MODO == "alimac") {
    n = 0; for (k in c) { n++; v[n] = 1 - s[k] / c[k] / 100 }
    print "ALIBABA 2018 server, metodo awk"
    stampa("per server, memoria libera", v, n)
  }
}
