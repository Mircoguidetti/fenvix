# Uso: awk -f S1_blocchi_rete_vs_nvme.awk < /dev/null
# S1 (giro 2) - METODO 2: invece del tempo per blocco, si calcola il PUNTO DI PAREGGIO: per ogni dimensione di blocco,
# la banda di rete minima perche' rete e NVMe impieghino lo stesso tempo:
#   X0 + B*8/R = D0 + B/W   ->   R = B*8 / (D0 + B/W - X0)   (se il denominatore e' <= 0 la rete non pareggia mai)
# Dati e ipotesi come nel .py: D0 = 25 us [S2015], W = 5 o 5,6 GiB/s [S2017], X0 = 5/11/50 us (ipotesi, fonti nel .py).
BEGIN {
  split("4096 65536 2097152", B, " "); split("4 KiB|64 KiB|2 MiB", N, "|")
  for (i = 1; i <= 3; i++) for (w = 5.0; w <= 5.61; w += 0.6) for (x = 1; x <= 3; x++) {
    split("5 11 50", X, " "); x0 = X[x]
    t_nvme = 25 + B[i] / (w * 1024^3) * 1e6
    den = t_nvme - x0
    if (den <= 0) printf "%-6s NVMe %.1f GiB/s, X0=%2d us: la rete non pareggia mai (NVMe %.1f us)\n", N[i], w, x0, t_nvme
    else printf "%-6s NVMe %.1f GiB/s, X0=%2d us: serve una rete da almeno %7.1f Gbit/s\n", N[i], w, x0, B[i]*8/den/1000
  }
}
