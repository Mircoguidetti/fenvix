# Secondo modo indipendente (awk): stessi dati, formule riscritte a mano.
BEGIN {
  # metodo 2 per voce: quota*taglio
  li = 0.40*17/18*0.50; le = 0; mc = 0.10*0.50; apm = 0.25*0.10; inf = 0.20*0.05; alt = 0.05*0.20
  t = li+le+mc+apm+inf+alt
  printf "taglio per voce = %.4f\n", t
  b = 154090
  printf "mediana: risparmio %.0f, quota 25%% %.0f\n", b*t, b*t/4
  printf "500k: quota 25%% %.0f\n", 500000*t/4
  printf "tetto: %.2f M$\n", 4860*b*t/4/1e6
  # casi: ordino a mano 0.10, 0.40, 0.40, 0.45, 0.605 -> mediana 0.40
  printf "mediana casi = 0.40 ; Hashnode = %.4f\n", 23/38
}
