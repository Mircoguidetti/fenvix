# Second way for speed.py. Usage: awk -v cycles="2266 2622" -f speed.awk
BEGIN { n = split(cycles, C, " "); split("1 1.024 1.07", R, " "); split("as compiled;received words 2.4 %;received words 7 %", T, ";")
  for (i = 1; i <= n; i++) { printf "%d cycles", C[i]
    for (j = 1; j <= 3; j++) printf "|%s: %.2fx at 250 MHz, %.2fx at 229.9", T[j], 250000 / C[i] / R[j] / 19.96, 229900 / C[i] / R[j] / 19.96
    print "" } }
