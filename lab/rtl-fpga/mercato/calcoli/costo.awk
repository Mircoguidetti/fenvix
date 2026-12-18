# Secondo modo del punto 6, indipendente da costo.py: conto per UN test lungo T ore sul sistema di oggi.
# Oggi: costo = T × (macchina + licenza) + T × w × ingegnere (attesa).  Con noi: T/S ore di f2 → costo = (T/S) × (F2 + P + w × ingegnere).
# Il prezzo massimo P si trova per bisezione (guadagno = 0), senza usare la formula chiusa di costo.py.
# Uso: awk -v PARENDI=../dati/parendi_tab3.csv -f calcoli/costo.awk
function guad(T, s, mac, lic, w, p) { return T*(mac+lic) + T*w*ING - (T/s)*(F2 + p + w*ING) }
function pmax(s, mac, lic, w,   lo, hi, mid, i) {
  lo = -1000; hi = 100000
  for (i = 0; i < 200; i++) { mid = (lo+hi)/2; if (guad(1000, s, mac, lic, w, mid) > 0) lo = mid; else hi = mid }
  return mid
}
function scf(f1, q, s, rt, fn,   b) { b = s/(1-s)/FMT; return (1/(f1*q) + b) / (1/fn + b + rt*1e-6) }
function guadb(T, s, lic, w, p) { return T*(CORE+lic) + T*w*ING - (T/s)*(F2 + p + lic + w*ING) }
function pmaxb(s, lic, w,   lo, hi, mid, i) {
  lo = -1000; hi = 100000
  for (i = 0; i < 200; i++) { mid = (lo+hi)/2; if (guadb(1000, s, lic, w, mid) > 0) lo = mid; else hi = mid }
  return mid
}
function lstarb(s, p,   lo, hi, mid, i) {
  if (guadb(1000, s, 1e6, 0, p) <= 0) return "mai"
  lo = -10; hi = 1e6
  for (i = 0; i < 300; i++) { mid = (lo+hi)/2; if (guadb(1000, s, mid, 0, p) > 0) hi = mid; else lo = mid }
  return sprintf("%.2f", mid)
}
BEGIN {
  F2 = 15.84; CPU = 2.856; ING = 108.22; CORE = CPU/32
  split("1.25 1.94 2.3 2.32 3", S, " "); split("0 0.1 0.25 0.5", W, " ")
  print "== A e B: prezzo massimo per w = 0 / 0,1 / 0,25 / 0,5"
  for (i = 1; i <= 5; i++) { printf "S %s:", S[i]; for (j = 1; j <= 4; j++) printf " %.2f", pmax(S[i], CPU, 0, W[j]); printf "\n" }
  printf "pareggio w=0, P=0: S con guadagno 0 = %.2f\n", F2/CPU
  # frequenze lette dal file di Parendi (riga lr10: Verilator 1 thread e multithread, kHz)
  while ((getline riga < PARENDI) > 0) { n = split(riga, c, ","); if (c[1] == "lr10") { F1 = c[2]*1000; FMT = c[3]*1000 } }
  printf "G lr10 = %.3f\n", FMT/F1
  # secondo modo per S_c: frequenze e secondi invece di microsecondi e G. Per un ciclo:
  # oggi = 1/(F1g*q1) + banco; con noi = 1/FN + banco + viaggio; banco = s/(1-s)/FMT (quota s del tempo di Verilator MT)
  # FN = 27800 (traguardo) oppure FMT*1,94 e FMT*2,32 (stima fase 2).
  # Piano B: con noi resta accesa una licenza, quindi il costo con noi per T ore oggi e' (T/S_c)*(F2 + P + L + w*ING).
  split(F1 " " FMT/2.296, FG, " "); split("0.5 0.2", SQ, " "); split("10 0", RT, " ")
  split("3.200 24.259 0.417 0.233 0.284 12.046", Q, " ")
  split("0 0.267750 0.446250 2.40", L, " ")
  print "== C dopo la fase 5, traguardo, w = 0,25, banco UVM fisso, Piano B: prezzo massimo per L = 0 / 3x / 5x / 2,40; L* Piano B e strada Verilator a P = 0 e 23"
  for (g = 1; g <= 2; g++) for (i = 1; i <= 2; i++) for (k = 1; k <= 6; k++) {
    sc = scf(FG[g], Q[k], SQ[i], RT[i], 27800)
    printf "G %.3f s %s RT %s q1 %s S_c %.2f:", FMT/FG[g], SQ[i], RT[i], Q[k], sc
    for (j = 1; j <= 4; j++) printf " %.2f", pmaxb(sc, L[j], 0.25)
    for (pp = 0; pp <= 23; pp += 23) printf " LB*%s", lstarb(sc, pp)
    for (pp = 0; pp <= 23; pp += 23) { lo = -10; hi = 1000
      for (n = 0; n < 200; n++) { mid = (lo+hi)/2; if (guad(1000, sc, CORE, mid, 0, pp) > 0) hi = mid; else lo = mid }
      printf " LV*%.2f", mid }
    printf "\n" }
  print "== C con motore fase 2: S_c e prezzo massimo L = 0"
  split("1.94 2.32", MF, " "); split("1 6", QQ, " ")
  for (m = 1; m <= 2; m++) for (g = 1; g <= 2; g++) for (i = 1; i <= 2; i++) for (k = 1; k <= 2; k++) {
    sc = scf(FG[g], Q[QQ[k]], SQ[i], RT[i], FMT*MF[m])
    printf "motore %s G %.3f s %s q1 %s S_c %.2f max %.2f\n", MF[m], FMT/FG[g], SQ[i], Q[QQ[k]], sc, pmaxb(sc, 0, 0.25) }
  for (i = 1; i <= 2; i++) { sc = scf(FMT/3.373, 12.046, SQ[i], RT[i], 27800)
    printf "OpenPiton8 G 3.373 s %s: S_c %.2f max %.2f\n", SQ[i], sc, pmaxb(sc, 0, 0.25) }
  for (i = 1; i <= 2; i++) { b = SQ[i]/(1-SQ[i])/FMT/3.2
    printf "sensibilita banco b/q1 (G lr10, GEM media) s %s: S_c %.2f\n", SQ[i], (1/(F1*3.2) + b) / (1/27800 + b + RT[i]*1e-6) }
  # pareggio per bisezione su S_c (L = 0, w = 0,25, prezzo 0 e 23)
  for (pp = 0; pp <= 23; pp += 23) { lo = 0.01; hi = 100
    for (n = 0; n < 200; n++) { mid = (lo+hi)/2; if (guad(1000, mid, CORE, 0, 0.25, pp) > 0) hi = mid; else lo = mid }
    printf "pareggio S_c prezzo %d: %.2f\n", pp, mid }
}
