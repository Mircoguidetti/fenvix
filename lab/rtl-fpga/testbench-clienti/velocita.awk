# Secondo modo, scritto da capo: lavora con le frequenze (cicli al secondo dei due sistemi) invece che con i tempi.
# Frequenza di un sistema con il banco = 1 / (1/f_chip + banco/N + RT/N). Rapporto = f_noi / f_verilator.
function freq(fchip, n, banco, rt) { return 1 / (1/fchip + (banco + rt) / n / 1000000) }
function rapp(n, banco, rt) { return freq(27800, n, banco, rt) / freq(9270, n, banco, 0) }
BEGIN {
  pc = 563 / 120                            # (580-17) s = 563e6 us, diviso 1,2e8 cicli = 563/120 us
  pa = 4116 / 36167 * 1000                  # (5,116-1) s / 36.167 cicli in us
  printf "T_VER %.2f us, T_NOI %.2f us, banco solo clock %.2f us, banco attivo %.2f us\n", 1000000/9270, 1000000/27800, pc, pa
  print "cocotb, banco che interviene ogni N cicli: velocita relativa con RT 0 / 2 / 10 us"
  nb = split("solo clock,banco 20 us,banco attivo,banco 200 us", nomi, ",")
  b[1] = pc; b[2] = 20; b[3] = pa; b[4] = 200
  nn = split("1 10 100 1000", N, " ")
  for (k = 1; k <= nb; k++) for (i = 1; i <= nn; i++)
    printf "  %-12s N=%5d: %.2f / %.2f / %.2f\n", nomi[k], N[i], rapp(N[i], b[k], 0), rapp(N[i], b[k], 2), rapp(N[i], b[k], 10)
  print "UVM a segnali, intervento a ogni ciclo, quota s del banco nel tempo totale di Verilator: RT 0 / 2 / 10 us"
  # con s del tempo totale: f_ver_totale = 9270 * (1 - s); il banco in us = 1e6/f_ver_totale - 1e6/9270
  split("0.2 0.5", S, " ")
  for (j = 1; j <= 2; j++) {
    bu = 1000000 / (9270 * (1 - S[j])) - 1000000 / 9270
    printf "  s=%.0f%% (banco %.2f us): %.2f / %.2f / %.2f\n", S[j]*100, bu, rapp(1, bu, 0), rapp(1, bu, 2), rapp(1, bu, 10)
  }
  print "senza comando a blocchi ma senza Python a ogni ciclo (il runtime in C fa N=1 viaggi): banco 0, RT 2 / 10 us"
  printf "  %.2f / %.2f\n", rapp(1, 0, 2), rapp(1, 0, 10)
  printf "tetto con motore infinitamente veloce: s=20%% %.1f, s=50%% %.1f (Amdahl)\n", 1/0.2, 1/0.5
}
