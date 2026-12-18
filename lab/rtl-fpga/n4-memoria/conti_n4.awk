# O8 e O5, secondo modo indipendente da conti_n4.py: legge PREFISSO.memorie.tsv (non la colonna parole_memoria di
# core.tsv, che usa il Python) e PREFISSO.core.tsv solo per contare i core; rifà i quattro conti delle URAM di dati
# (oggi, al_posto, insieme, una_a_testa), i core per FPGA e il programma condiviso.
# Uso (S e G: quote e copie del programma condiviso): awk -v W=32768 [-v BR=4] -v S="0.3851 0.4760" -v G="16 16" -f conti_n4.awk PREFISSO.core.tsv PREFISSO.memorie.tsv
function ceil_u(p) { return int((p + 16383) / 16384) }
function minimo(a, b) { return a < b ? a : b }
function core_fpga(prog, d, L, B) { return minimo(int(L / (prog + d) + 1e-9), B) }
FNR == 1 { file++; next }
file == 1 { core[$1]++; ncore++; if ($3 <= 2048) corti++; next }
file == 2 {
  f = $1; c = $2; p = $3
  uso[f SUBSEP c] += p
  una[f] += ceil_u(p)
  nm[f]++; m[f, nm[f]] = p
}
END {
  if (BR == "") BR = 4
  B1 = int(1680 / BR); B2 = int(2016 / BR)
  du = W / 16384
  for (f in core) {
    posto[f] = 0
    for (k in uso) { split(k, z, SUBSEP); if (z[1] == f) posto[f] += ceil_u(uso[k]) }
    # first-fit decrescente: ordina le memorie della FPGA (ordinamento per inserzione, poche centinaia)
    n = nm[f]
    for (i = 1; i <= n; i++) v[i] = m[f, i]
    for (i = 2; i <= n; i++) { x = v[i]; j = i - 1; while (j >= 1 && v[j] < x) { v[j + 1] = v[j]; j-- } v[j + 1] = x }
    ins = 0; nb = 0
    for (i = 1; i <= n; i++) {
      if (v[i] > 16384) { ins += ceil_u(v[i]); continue }
      messo = 0
      for (b = 1; b <= nb; b++) if (lib[b] >= v[i]) { lib[b] -= v[i]; messo = 1; break }
      if (!messo) { nb++; lib[nb] = 16384 - v[i] }
    }
    insieme[f] = ins + nb
    printf "FPGA %d: core %d, URAM dati oggi %d, al_posto %d, insieme %d, una_a_testa %d\n", f, core[f], core[f] * du, posto[f], insieme[f], una[f]
    if (posto[f] / core[f] > dp) dp = posto[f] / core[f]
    if (insieme[f] / core[f] > di) di = insieme[f] / core[f]
    if (una[f] / core[f] > dt) dt = una[f] / core[f]
  }
  printf "core per FPGA (800/960 URAM, %s BRAM per core: %d/%d): oggi %d/%d, al_posto %d/%d, insieme %d/%d, una_a_testa %d/%d\n", BR, B1, B2, \
    core_fpga(1, du, 800, B1), core_fpga(1, du, 960, B2), core_fpga(1, dp, 800, B1), core_fpga(1, dp, 960, B2), \
    core_fpga(1, di, 800, B1), core_fpga(1, di, 960, B2), core_fpga(1, dt, 800, B1), core_fpga(1, dt, 960, B2)
  for (N = 2; N <= 8; N *= 2) {
    mi = 1e9; mxi = 0; pok = 1; mcm = 0
    for (f in core) { d = int(core[f] / N) * 2; if (d < mi) mi = d; if (insieme[f] > mxi) mxi = insieme[f]
      cm = 0; for (k in uso) { split(k, z, SUBSEP); if (z[1] == f && uso[k] > 0) cm++ }
      if (cm > int(core[f] / N)) pok = 0; if (cm > mcm) mcm = cm }
    printf "1 core su %d con 2 URAM: dati per FPGA %d, insieme %d %s, al posto %d core con memoria %s, core per FPGA %d/%d\n", N, mi, mxi, (mxi <= mi ? "basta" : "NON basta"), mcm, (pok ? "basta" : "NON basta"), core_fpga(1, 2 / N, 800, B1), core_fpga(1, 2 / N, 960, B2)
  }
  printf "due programmi per URAM: core con al più 2048 parole %d su %d; core per FPGA con 0,5 URAM di programma: oggi %d/%d, 1 su 2 %d/%d, 1 su 4 %d/%d, 1 su 8 %d/%d\n", corti, ncore, core_fpga(0.5, du, 800, B1), core_fpga(0.5, du, 960, B2), core_fpga(0.5, 1, 800, B1), core_fpga(0.5, 1, 960, B2), core_fpga(0.5, 0.5, 800, B1), core_fpga(0.5, 0.5, 960, B2), core_fpga(0.5, 0.25, 800, B1), core_fpga(0.5, 0.25, 960, B2)
  ns = split(S, ss, " "); split(G, gg, " ")
  for (i = 1; i <= ns; i++) {
    pr = (1 - ss[i]) + ss[i] / gg[i]
    printf "programma condiviso s %s G %s: %.4f URAM per core, URAM di programma %d -> %.0f; core per FPGA oggi %d/%d, al_posto %d/%d, insieme %d/%d, 1 su 2 %d/%d, 1 su 4 %d/%d, 1 su 8 %d/%d\n", \
      ss[i], gg[i], pr, ncore, ncore * pr, core_fpga(pr, du, 800, B1), core_fpga(pr, du, 960, B2), \
      core_fpga(pr, dp, 800, B1), core_fpga(pr, dp, 960, B2), core_fpga(pr, di, 800, B1), core_fpga(pr, di, 960, B2), core_fpga(pr, 1, 800, B1), core_fpga(pr, 1, 960, B2), \
      core_fpga(pr, 0.5, 800, B1), core_fpga(pr, 0.5, 960, B2), core_fpga(pr, 0.25, 800, B1), core_fpga(pr, 0.25, 960, B2)
  }
}
