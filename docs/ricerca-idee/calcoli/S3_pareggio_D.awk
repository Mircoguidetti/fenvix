# S3 (giro 3) - METODO 2, indipendente da S3_pareggio_D.py. Uso: awk -f S3_pareggio_D.awk < /dev/null
# Cosa vendiamo e a chi: software per provider KVM medi che fa vendere piu' RAM sui server che hanno gia'.
# Cosa si conta: GB vendibili in piu' oltre i livelli locali (100 server x 512 GB) e il PUNTO DI PAREGGIO, con la
#   lettura dell'NVMe del cliente D e la latenza di rete X come parametri (rilievi R-A1, R-M1, R-M2 del giro 2).
# Differenze dal metodo 1 (stesse ipotesi di partenza, conto diverso):
#  - pagine DISCRETE: M = 20.000 blocchi per server, blocco i con frequenza i^(-a) (metodo 1: integrale continuo);
#  - SIMULAZIONE passo per passo: si parte con il 30% piu' freddo su NVMe, i blocchi spostati piu' caldi passano
#    nel pool, poi si sposta un blocco alla volta finche' il rallentamento non supera quello del solo NVMe;
#  - SERVER PER SERVER: l'offerta del pool (RAM bloccata) si distribuisce un server alla volta;
#  - PAREGGIO trovato con una SCANSIONE (X o D che sale a passi di 1 us, poi di 0,05 us), non con bisezione,
#    e senza nessun "se L_pool >= L_nvme allora 0": lo 0 esce dalla simulazione.
# Ipotesi e fonti: vedi l'intestazione di S3_pareggio_D.py (L_nvme = S_n + D; percorso P1 L_pool = S_n + X,
#   LIMITE ALTO; percorso P2 L_pool = F misurato da FluidMem con RAMCloud [S3015 r.528-538]: InfiniBand nativo,
#   sull'host senza VM [R8001 r.321-327; S3015 r.555-560], INDICATIVO; a = 1; k = 30%).
# Giro 4 (rilievi G3-A1, G3-M2): colonne X = 41 e 54,6 (TCP del kernel dentro una VM, S3_fluidmem_vm) e
#   TABELLA 3 = caso 2, rallentamento ammesso FISSO (quello di D = 25): K' trovato spostando un blocco alla volta.
function server(ln, lp, cap,    i, kk, bud) {
  # caso 1: k = 30% fisso, rallentamento ammesso = ln x (frequenze del 30% piu' freddo)
  kk = int(K * M + 0.5); bud = 0
  for (i = M - kk + 1; i <= M; i++) bud += ln * R[i]
  return server2(ln, lp, cap, kk, bud)
}
function kprimo(ln, bud,    n, c) {
  # caso 2: blocchi spostabili sul solo NVMe con rallentamento "bud", uno alla volta dal piu' freddo
  c = 0; n = 0
  while (n < M - 1) { if (c + ln * R[M - n] > bud) break; c += ln * R[M - n]; n++ }
  return n
}
function server2(ln, lp, cap, kk, bud,    i, cost, n, pool, low, r) {
  # blocchi in piu' spostabili (oltre kk) per un server con un pool di "cap" blocchi e rallentamento "bud"
  if (cap < 1) return 0
  cost = 0; pool = 0
  for (i = M - kk + 1; i <= M; i++) {
    if (i <= M - kk + cap) { cost += lp * R[i]; pool++ } else cost += ln * R[i]
  }
  if (cost > bud) return 0     # il pool peggiora: la simulazione non sposta nulla in piu'
  low = M - kk + pool; n = kk
  while (n < M - 1) {
    i = M - n
    if (pool < cap) { r = cost + lp * R[i]; if (r > bud) break; cost = r; pool++; n++; continue }
    r = cost + lp * R[i] + (ln - lp) * R[low]
    if (r > bud) break
    cost = r; low--; n++
  }
  return n - kk
}
function gbscen2(p, s0, ln, lp, kk, bud,    nsrv, off, q, j, cap, tot, cb, key) {
  nsrv = int(p * NS + 0.5); off = s0 * NS * C; q = off / nsrv; tot = 0
  for (j = 1; j <= nsrv; j++) {
    cap = q; if (cap > off) cap = off; off -= cap
    cb = int(cap / C * M); key = "c2" SUBSEP ln SUBSEP lp SUBSEP cb SUBSEP kk
    if (!(key in MEMO)) MEMO[key] = server2(ln, lp, cb, kk, bud)
    tot += MEMO[key] / M * C * U
  }
  return tot
}
function gbscen(p, s0, ln, lp,    nsrv, off, q, j, cap, tot, cb, key) {
  # server per server; il risultato di server() si ricorda per capacita' uguali (stesso conto)
  nsrv = int(p * NS + 0.5); off = s0 * NS * C; q = off / nsrv; tot = 0
  for (j = 1; j <= nsrv; j++) {
    cap = q; if (cap > off) cap = off; off -= cap
    cb = int(cap / C * M); key = ln SUBSEP lp SUBSEP cb
    if (!(key in MEMO)) MEMO[key] = server(ln, lp, cb)
    tot += MEMO[key] / M * C * U
  }
  return tot
}
function parx(d, sn, cb,    x, ln) {
  # scansione su X: ultima X a cui il pool (P1) aggiunge almeno un blocco
  ln = sn + d
  if (server(ln, sn + 0, cb) == 0) return 0
  for (x = 1; x <= 2000; x += 1) if (server(ln, sn + x, cb) == 0) break
  for (x = x - 1; x <= 2000; x += 0.05) if (server(ln, sn + x, cb) == 0) break
  return x - 0.05
}
function pard(f, sn, cb,    d) {
  # scansione su D: prima D a cui il pool con percorso misurato (P2, L_pool = f) aggiunge almeno un blocco
  for (d = 0; d <= 2000; d += 1) if (server(sn + d, f, cb) > 0) break
  for (d = d - 1; d <= 2000; d += 0.05) if (server(sn + d, f, cb) > 0) break
  return d
}
BEGIN {
  M = 20000; NS = 100; C = 512; K = 0.30; U = 1.0; A = 1.0
  for (i = 1; i <= M; i++) R[i] = i ^ (-A)
  nsn = split("18.2 9.0", SN, " ")
  nd = split("5 6 10 20 25 30 40 60 80 90 120", DP, " ")
  ndt = split("6 25 30 80 90 120", DT, " ")
  nx = split("4.3 10.9 12.9 19 30 41 51 54.6 155 500", XT, " ")
  nf = split("34.9 48.3 86.2", FT, " ")
  cref = int(0.18 / 0.29 * M)
  print "METODO 2 (simulazione a blocchi, scansione). TABELLA 1 - pareggio"
  for (s = 1; s <= nsn; s++) {
    printf "  S_n = %s us\n    D (us): ", SN[s]
    for (j = 1; j <= nd; j++) printf "%7s ", DP[j]
    printf "\n    X* P1 : "
    for (j = 1; j <= nd; j++) printf "%7.2f ", parx(DP[j] + 0, SN[s] + 0, cref)
    printf "\n"
    for (j = 1; j <= nf; j++) printf "    P2 L_pool=%5.1f us -> D* = %6.2f us\n", FT[j], pard(FT[j] + 0, SN[s] + 0, cref)
  }
  print ""
  print "TABELLA 2 - GB in piu' (P1 = LIMITE ALTO; P2 = FluidMem, INDICATIVO)"
  split("0.90 0.45 0.49 0.23 0.29", P, " "); split("0.016 0.048 0.08 0.24 0.18", S0, " ")
  split("0.90 0.45 0.49 0.23 0.29", P3, " "); split("0.90 0.90 0.49 0.49 0.29", PP, " ")
  NOME[1] = "VPS medio, dopo = prima (ipotesi)"; NOME[2] = "VPS medio, s0 x3, p /2 (ipotesi)"
  NOME[3] = "Azure CPU condivisa, s0 fisso 8%"; NOME[4] = "Azure CPU condivisa, dopo = Coach CPU+Mem"
  NOME[5] = "Azure core dedicati, s0 fisso 18%"
  for (s = 1; s <= nsn; s++) for (k = 1; k <= 5; k++) {
    printf "== S_n=%s | %s\n  D(us) ", SN[s], NOME[k]
    for (j = 1; j <= nx; j++) printf "%9s", "X=" XT[j]
    for (j = 1; j <= nf; j++) printf "%9s", "F=" FT[j]
    printf "\n"
    for (r = 1; r <= ndt; r++) {
      ln = SN[s] + DT[r]
      printf "  %5s  ", DT[r]
      for (j = 1; j <= nx; j++) printf "%9.0f", gbscen(P[k] + 0, S0[k] + 0, ln, SN[s] + XT[j])
      for (j = 1; j <= nf; j++) printf "%9.0f", gbscen(P[k] + 0, S0[k] + 0, ln, FT[j] + 0)
      printf "\n"
    }
  }
  print ""
  print "TABELLA 3 - CASO 2: rallentamento ammesso FISSO = quello di D=25 (S_n=18,2). Blocchi, uno alla volta."
  sn = 18.2; kk = int(K * M + 0.5); bud2 = 0
  for (i = M - kk + 1; i <= M; i++) bud2 += (sn + 25) * R[i]
  split("6 25 80 120", D3, " "); split("4.3 10.9 19 54.6", X3, " ")
  for (r = 1; r <= 4; r++) {
    ln = sn + D3[r]; k2 = kprimo(ln, bud2)
    printf "  D=%3d us: K'=%5.1f%%\n", D3[r], 100 * k2 / M
    for (k = 1; k <= 5; k++) {
      al = PP[k] * NS * C * (k2 / M) / (1 - k2 / M)
      printf "    %-42s (A)=%7.0f", NOME[k], al
      for (j = 1; j <= 4; j++) { g = gbscen2(P3[k] + 0, S0[k] + 0, ln, sn + X3[j], k2, bud2); printf " | X=%s: %6.0f (%5.1f%%)", X3[j], g, 100 * g / al }
      printf "\n"
    }
  }
}
