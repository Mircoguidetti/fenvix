# Revisione S giro 2 - SECONDO MODO: copia di S3_latenza_tcp.awk con D = 80 us e L_nvme 98,2/118,2 us, X = 4,3/10,9/51/155. Uso: awk -f R3_sensibilita_D.awk
# S3 (giro 2) - METODO 2, indipendente da S3_latenza_tcp.py. Uso: awk -f S3_latenza_tcp.awk
# Cosa vendiamo e a chi: software per provider KVM medi che fa vendere piu' RAM sui server che hanno gia'.
# Cosa si conta: GB vendibili in piu' oltre i livelli locali, se il pool di RAM tra server ha latenza di rete X.
# Differenze dal metodo 1 (stesse ipotesi di partenza, conto diverso):
#  - pagine DISCRETE: ogni server ha M = 20.000 blocchi; il blocco i (1 = il piu' caldo) ha frequenza i^(-a)
#    (nel metodo 1 e' un integrale continuo);
#  - nessuna bisezione: SIMULAZIONE passo per passo. Si parte con la quota k piu' fredda su NVMe; poi i blocchi
#    spostati piu' caldi passano nel pool; poi si aggiunge un blocco alla volta (il successivo piu' caldo), che va
#    nel pool; se il pool del server e' pieno, il blocco piu' freddo del pool scende su NVMe. Ci si ferma quando
#    il rallentamento supera quello del solo NVMe;
#  - SERVER PER SERVER: si crea la lista dei server; l'offerta del pool (RAM bloccata) si distribuisce un server
#    alla volta e si sommano i GB di ciascuno.
# Ipotesi e fonti come nel .py: L_nvme 43,2/63,2 us e D = 25 us [S2015]; L_pool = L_nvme - D + X (IPOTESI);
# Zipf a = 0,8/1,0/1,2 (IPOTESI); k = 30%; u = 1; b = 0; scenari da Coach [S3010] e ipotesi VPS.
function server(a, ln, lp, cap,    i, kk, bud, cost, n, pool, low, r) {
  # restituisce i blocchi in piu' spostabili (oltre k) per un server con pool di "cap" blocchi
  kk = int(K * M + 0.5); bud = 0
  for (i = M - kk + 1; i <= M; i++) bud += ln * R[i]
  if (lp >= ln || cap < 1) return 0
  # passo 1: i blocchi spostati piu' caldi entrano nel pool (fino a cap)
  cost = 0; pool = 0
  for (i = M - kk + 1; i <= M; i++) {
    if (i <= M - kk + cap) { cost += lp * R[i]; pool++ } else cost += ln * R[i]
  }
  low = M - kk + pool          # indice del blocco piu' freddo nel pool
  n = kk                       # blocchi spostati
  # passo 2: aggiungi blocchi piu' caldi uno alla volta
  while (n < M - 1) {
    i = M - n                  # prossimo blocco da spostare
    if (pool < cap) { r = cost + lp * R[i]; if (r > bud) break; cost = r; pool++; n++; continue }
    r = cost + lp * R[i] + (ln - lp) * R[low]
    if (r > bud) break
    cost = r; low--; n++
  }
  return n - kk
}
function scen(nome, p, s0,    j, nsrv, off, quota, tot, cap, ex, lp, x) {
  printf "== %s: p=%s, RAM bloccata %s\n", nome, p, s0
  printf "  X (us)"
  for (ia = 1; ia <= 3; ia++) for (il = 1; il <= 2; il++) printf "  a=%s Ln=%s", A[ia], L[il]
  printf "\n"
  for (ix = 1; ix <= NX; ix++) {
    x = X[ix]; printf "  %6.1f", x
    for (ia = 1; ia <= 3; ia++) {
      for (i = 1; i <= M; i++) R[i] = i ^ (-A[ia])
      for (il = 1; il <= 2; il++) {
        lp = L[il] - D + x
        nsrv = int(p * NS + 0.5); off = s0 * NS * C      # offerta totale in GB
        quota = off / nsrv; tot = 0
        for (j = 1; j <= nsrv; j++) {                      # un server alla volta
          cap = quota; if (cap > off) cap = off; off -= cap
          ex = server(A[ia], L[il], lp, int(cap / C * M))
          tot += ex / M * C * U
        }
        printf "  %12.0f", tot
      }
    }
    printf "\n"
  }
}
BEGIN {
  M = 20000; NS = 100; C = 512; K = 0.30; U = 1.0; D = 80
  split("0.8 1.0 1.2", A, " "); split("98.2 118.2", L, " ")
  NX = split("4.3 10.9 51 155", X, " ")
  scen("VPS medio, dopo = prima (ipotesi)", 0.90, 0.016)
  scen("VPS medio, dopo: s0 x3, p /2 (ipotesi)", 0.45, 0.048)
  scen("Azure CPU condivisa, s0 fisso 8%", 0.49, 0.08)
  scen("Azure CPU condivisa, dopo = Coach CPU+Mem", 0.23, 0.24)
  scen("Azure core dedicati, s0 fisso 18%", 0.29, 0.18)
}
