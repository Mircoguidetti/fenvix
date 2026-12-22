# Misura con N agenti, secondo modo (controlla analisi_agenti.py con un altro programma): mediane invece delle
# medie, pendenza fra il N più piccolo e il più grande invece dei minimi quadrati, impronta attesa ricavata qui con
# l'aritmetica a 64 bit spezzata in due metà da 32 (awk non ha interi a 64 bit).
# Uso: awk -F, -f analisi_agenti.awk misure_agenti.csv
function mediana(s,   n, a, i, j, x) {
  n = split(s, a, " ")
  for (i = 2; i <= n; i++) { x = a[i]; for (j = i - 1; j >= 1 && a[j] > x; j--) a[j+1] = a[j]; a[j+1] = x }
  return (n % 2) ? a[(n+1)/2] : (a[n/2] + a[n/2+1]) / 2
}
# FNV-1a a 64 bit su due metà: h = hi*2^32 + lo; primo = 2^40 + 0x1b3
function mul_primo(   l0, l1, p, c) {
  # (hi, lo) * (0x100, 0x1b3): lo*0x1b3, hi*0x1b3 + lo*0x100, tutto modulo 2^64
  p = lo * 435
  l0 = p % 4294967296; c = int(p / 4294967296)
  l1 = (hi * 435 + lo * 256 + c) % 4294967296
  lo = l0; hi = l1
}
function xor8(a, b,   r, i, x, y) {
  r = 0
  for (i = 0; i < 8; i++) { x = int(a / 2^i) % 2; y = int(b / 2^i) % 2; if (x != y) r += 2^i }
  return r
}
function attesa(n,   k, b, una_lo, una_hi, byte, lb) {
  hi = 3421674724; lo = 2216829733          # 0xcbf29ce4 84222325
  una_hi = 1756361904; una_lo = 1451027838  # 0x68aff4b0 567ced7e
  for (k = 0; k < n; k++)
    for (b = 0; b < 8; b++) {
      byte = (b < 4) ? int(una_lo / 2^(8*b)) % 256 : int(una_hi / 2^(8*(b-4))) % 256
      lb = lo % 256
      lo = lo - lb + xor8(lb, byte)
      mul_primo()
    }
  return sprintf("%08x%08x", hi, lo)
}
NR == 1 { next }
{
  if ($6 != "OK" || $5 != 621533 || $7 != attesa($1)) { print "corsa non valida: " $0; male = 1 }
  t[$1 "," $2] = t[$1 "," $2] " " ($4 / 621533 * 1e6); visti[$1] = 1
  sec[$1 "," $2 "," $3] = $4
}
END {
  if (male) exit 1
  T_VER = 1e6 / 9270; T_NOI = 1e6 / 27800
  split("rtl-base rtl-uvm17 rtl-uvm20 gus-base gus-uvm17 gus-uvm20", V, " ")
  nmin = 1e9; nmax = 0
  for (n in visti) { n += 0; if (n < nmin) nmin = n; if (n > nmax) nmax = n }
  for (n in visti) for (i = 1; i <= 6; i++) {
    if (!((n "," V[i]) in t)) { print "variante mancante: N=" n " " V[i]; exit 1 }
    m[n "," V[i]] = mediana(t[n "," V[i]])
  }
  print "corse valide; N da " nmin " a " nmax
  split("uvm17 uvm20", U, " "); split("rtl gus", M, " ")
  for (q = 1; q <= 2; q++) for (p = 1; p <= 2; p++) {
    u = U[q]; mm = M[p]
    lo_b = m[nmin "," mm "-" u] - m[nmin "," mm "-base"]
    hi_b = m[nmax "," mm "-" u] - m[nmax "," mm "-base"]
    b = (hi_b - lo_b) / (nmax - nmin)
    printf "%s %s (mediane): B(N=%d) %.2f us, B(N=%d) %.2f us, per agente in più %.2f us\n", u, mm, nmin, lo_b, nmax, hi_b, b
    for (n in visti) Bm[u "," mm "," n] = m[n "," mm "-" u] - m[n "," mm "-base"]
    for (n in visti) {
      B = m[n "," mm "-" u] - m[n "," mm "-base"]
      printf "  N=%d: B %.2f us, quota %.1f%%, velocità lr10 RT 0/2/10: %.2f / %.2f / %.2f\n", n, B, 100 * B / (T_VER + B),
        (T_VER + B) / (T_NOI + B), (T_VER + B) / (T_NOI + B + 2), (T_VER + B) / (T_NOI + B + 10)
    }
    b20 = 0.2 / 0.8 * T_VER
    printf "  agenti per la quota 20%%: %.1f, per il 50%%: %.1f\n", nmin + (b20 - lo_b) / b, nmin + (T_VER - lo_b) / b
  }
  # modo 3: guscio senza motore sulla CPU (varianti rip-*), dove misurate; velocità con il modo 1 dal lato di Verilator
  for (q = 1; q <= 2; q++) for (n in visti)
    if (((n ",rip-base") in t) && ((n ",rip-" U[q]) in t)) {
      b3 = mediana(t[n ",rip-" U[q]]) - mediana(t[n ",rip-base"]); b1 = m[n ",rtl-" U[q]] - m[n ",rtl-base"]
      printf "%s N=%d: modo 3 (mediane) %.2f us, modo 1 %.2f us; velocità lr10 RT 0/2/10: %.2f / %.2f / %.2f\n", U[q], n,
        b3, b1, (T_VER + b1) / (T_NOI + b3), (T_VER + b1) / (T_NOI + b3 + 2), (T_VER + b1) / (T_NOI + b3 + 10)
    }
  # differenze a coppie: ogni corsa gus-uvm meno la corsa gus-base della stessa ripetizione
  for (q = 1; q <= 2; q++) for (n in visti) {
    s = ""
    for (k in sec) { split(k, a, ","); if (a[1] == n && a[2] == "gus-" U[q] && ((n ",gus-base," a[3]) in sec))
      s = s " " ((sec[k] - sec[n ",gus-base," a[3]]) / 621533 * 1e6) }
    if (s != "") printf "%s N=%d: modo 2 a coppie, mediana %.2f us\n", U[q], n, mediana(s)
  }
  for (q = 1; q <= 2; q++) for (n in visti)
    printf "%s N=%d: modo 2 meno modo 1 (mediane) %.2f us; caso meno favorevole RT 0/2/10: %.2f / %.2f / %.2f\n", U[q], n,
      Bm[U[q] ",gus," n] - Bm[U[q] ",rtl," n], (T_VER + Bm[U[q] ",rtl," n]) / (T_NOI + Bm[U[q] ",gus," n]),
      (T_VER + Bm[U[q] ",rtl," n]) / (T_NOI + Bm[U[q] ",gus," n] + 2), (T_VER + Bm[U[q] ",rtl," n]) / (T_NOI + Bm[U[q] ",gus," n] + 10)
}
