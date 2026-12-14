# S3 - secondo modo, indipendente da S3_pool_vs_tiering.py (stesse ipotesi, conto diverso).
# Cosa vendiamo e a chi: software per provider KVM medi che fa vendere piu' RAM sui server che hanno gia'.
# Cosa si conta: GB vendibili in piu' su 100 server da 512 GB, server per server (non con la formula sul totale):
#   - si crea la lista dei 100 server; i primi round(p*N) sono "limitati dalla RAM", gli altri "limitati dalla CPU";
#   - ogni server limitato dalla CPU ha RAM bloccata = s0/(1-p) della sua DRAM (cosi' la media sul cluster e' s0);
#   - livelli locali: ogni server limitato dalla RAM vende in piu' C*(k/(1-k))*u GB;
#   - pool: la RAM bloccata (meno la quota b recuperata con migrazioni gratuite) viene prestata server per server,
#     a ciascun server limitato dalla RAM fino alla sua domanda: senza livelli la domanda e' la sua parte fredda
#     C*e*u; con livelli e rete TCP LENTA la domanda e' 0 (IPOTESI fissata a mano: vale solo se la rete per 4 KiB
#     e' >= alla lettura NVMe, ~25 us; caso generale in S3_latenza_tcp.awk, giro 2); con livelli e
#     RDMA la domanda e' C*w*u (pagine "tiepide", ipotesi).
# Uso: awk -f S3_pool_vs_tiering.awk
function giro(p, s0, k, u, b, w, modo,    i, nm, x, offerta, dom, presi, e, tot_liv, d) {
  N = 100; C = 512; e = k / (1 - k)
  nm = int(p * N + 0.5)
  x = s0 / (1 - p)
  # offerta: un server alla volta
  offerta = 0
  for (i = nm + 1; i <= N; i++) offerta += C * x * (1 - b)
  presi = 0; tot_liv = 0
  for (i = 1; i <= nm; i++) {
    tot_liv += C * e * u
    if (modo == "solo") d = C * e * u
    else if (modo == "tcp") d = 0
    else d = C * w * u
    if (d > offerta) d = offerta
    offerta -= d; presi += d
  }
  if (modo == "livelli") return tot_liv
  return presi
}
BEGIN {
  prezzo = 5.99 / 4 * 12
  split("0.49 0.29 0.90", P, " "); split("0.08 0.18 0.016", S, " ")
  split("Azure_CPU_condivisa Azure_core_dedicati VPS_medio_ipotesi", NOME, " ")
  for (j = 1; j <= 3; j++) {
    printf "== %s p=%s s0=%s\n", NOME[j], P[j], S[j]
    for (k = 0.25; k <= 0.351; k += 0.10)
      for (u = 1.0; u >= 0.49; u -= 0.5)
        for (b = 0.0; b <= 0.51; b += 0.5)
          for (w = 0.05; w <= 0.101; w += 0.05)
            printf "  k=%.2f u=%.1f b=%.1f w=%.2f: livelli %.0f GB | pool da solo %.0f | +TCP lenta(ipotesi) %.0f | +RDMA %.0f GB (%.0f EUR)\n", \
              k, u, b, w, giro(P[j], S[j], k, u, b, w, "livelli"), giro(P[j], S[j], k, u, b, w, "solo"), \
              giro(P[j], S[j], k, u, b, w, "tcp"), giro(P[j], S[j], k, u, b, w, "rdma"), \
              giro(P[j], S[j], k, u, b, w, "rdma") * prezzo
  }
  print "SINTESI VPS medio k=0.30 u=1 b=0 w=0.10:"
  printf "  livelli %.0f GB (%.0f EUR), pool da solo %.0f, +TCP lenta(ipotesi) %.0f, +RDMA %.0f GB (%.0f EUR)\n", \
    giro(0.90, 0.016, 0.30, 1, 0, 0.10, "livelli"), giro(0.90, 0.016, 0.30, 1, 0, 0.10, "livelli") * prezzo, \
    giro(0.90, 0.016, 0.30, 1, 0, 0.10, "solo"), giro(0.90, 0.016, 0.30, 1, 0, 0.10, "tcp"), \
    giro(0.90, 0.016, 0.30, 1, 0, 0.10, "rdma"), giro(0.90, 0.016, 0.30, 1, 0, 0.10, "rdma") * prezzo
  print "SINTESI Azure CPU condivisa k=0.30 u=1 b=0 w=0.10:"
  printf "  livelli %.0f GB (%.0f EUR), pool da solo %.0f, +TCP lenta(ipotesi) %.0f, +RDMA %.0f GB (%.0f EUR)\n", \
    giro(0.49, 0.08, 0.30, 1, 0, 0.10, "livelli"), giro(0.49, 0.08, 0.30, 1, 0, 0.10, "livelli") * prezzo, \
    giro(0.49, 0.08, 0.30, 1, 0, 0.10, "solo"), giro(0.49, 0.08, 0.30, 1, 0, 0.10, "tcp"), \
    giro(0.49, 0.08, 0.30, 1, 0, 0.10, "rdma"), giro(0.49, 0.08, 0.30, 1, 0, 0.10, "rdma") * prezzo
}
END {
  print "Controllo CPU che blocca la RAM (host 512 GB, 128 thread):"
  for (g = 2; g <= 4; g += 2) for (r = 1; r <= 16; r *= 2) if (r != 8) {
    v = 128 * r * g; if (v > 512) v = 512
    printf "  %d GB/vCPU, CPU %d:1 -> vendibile %d GB, bloccata %d GB (%.0f%%)\n", g, r, v, 512 - v, (512 - v) / 512 * 100
  }
}
