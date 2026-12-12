# Metodo 2 (awk), indipendente: stessa domanda di densita.py ma con attese estratte a caso (Monte Carlo, Box-Muller)
# e somma diretta su un lungo periodo di cicli. Stampa le sandbox per server per metodo, regime e u.
function attesa(reg,   z) { if (reg == 1) { z = sqrt(-2 * log(1 - rand())) * cos(6.283185307 * rand()); return 2.7 * exp(z) }
                             return (reg == 2) ? 12 : (reg == 3) ? 60 : 600 }
BEGIN {
  srand(7); RN = 354.3; RS = 30 * 1024 * 0.9; CS = 8 * 0.9; WMIN = 3; ANT = 1.5; NC = 200000
  m[1] = "N"; r[1] = RN; c[1] = 0
  m[2] = "S zram"; r[2] = 179.0; c[2] = 1.36
  m[3] = "S disco + rilettura"; r[3] = 79.9; c[3] = 0.90
  m[4] = "S disco pigro"; r[4] = 55.6; c[4] = 0.58
  m[5] = "R"; r[5] = 25.0; c[5] = 4.09
  q[1] = 0.75; q[2] = 0.75; q[3] = 0.90; q[4] = 0.90
  split("0.05 0.2 0.5", U, " ")
  for (ui = 1; ui <= 3; ui++) for (reg = 1; reg <= 4; reg++) {
    n = (reg == 1) ? NC : 1000; tw = 0
    for (i = 1; i <= n; i++) { w[i] = attesa(reg); tw += w[i] }
    lav = (tw / n) * (1 - q[reg]) / q[reg]
    for (k = 1; k <= 5; k++) {
      rs = 0; cs = 0; T = 0
      for (i = 1; i <= n; i++) {
        T += w[i] + lav; rs += RN * lav; cs += U[ui] * lav
        if (w[i] >= WMIN && r[k] < RN) { rs += r[k] * (w[i] - ANT) + RN * ANT; cs += c[k] } else rs += RN * w[i]
      }
      kr = RS / (rs / T); kc = CS / (cs / T); cap = (kr < kc) ? kr : kc
      if (k == 1) base = cap
      printf "u=%s regime=%d %-20s %6.0f sandbox %4.2fx limite %s\n", U[ui], reg, m[k], cap, cap / base, (kr < kc) ? "RAM" : "CPU"
    }
  }
}
