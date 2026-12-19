# Stesso conto di margine.py in un secondo modo: ore lette da margine.dati e sommate riga per riga.
# Uso: awk -F';' -f margine.awk margine.dati
{ a[$1] += $3; b[$1] += $4; if ($2 == "U4") u4 = $4; if ($2 == "U5") u5 = $4; if ($2 == "P2") { p2a = $3; p2b = $4 } }
END {
  M = 13.5; R = 33.5 / 66
  ta = a["piano"] + a["nuova"]; tb = b["piano"] + b["nuova"]
  printf "ore gia' nel piano (margine fase 5): %d-%d h; voci nuove P0+P1+U5c parte 1: %d-%d h\n", a["piano"], b["piano"], a["nuova"], b["nuova"]
  printf "con il Piano B anticipato (margine fase 5) | %d-%d h | 8 h/g: %.2f-%.2f g, resta %.2f..%.2f g | ritmo fase 2: %.2f-%.2f g, resta %.2f..%.2f g\n", ta, tb, ta/8, tb/8, M-tb/8, M-ta/8, ta*R, tb*R, M-tb*R, M-ta*R
  for (n = 2; n <= 3; n++) { via = u4 + u5 * (n - 1) / n; resto = tb - via
    printf "rimedio, caso alto, U5 su %d banchi: tolte %.2f h; restano %.2f h = %.2f g, margine %.2f g\n", n, via, resto, resto/8, M-resto/8 }
  ca = a["cocotb"] + a["b5"]; cb = b["cocotb"] + b["b5"]
  printf "fase 5b: cocotb %d-%d h; Piano B (G5 + U5c parte 2 + P2) %d-%d h; insieme %d-%d h | 8 h/g: %.2f-%.2f g | ritmo fase 2: %.2f-%.2f g\n", a["cocotb"], b["cocotb"], a["b5"], b["b5"], ca, cb, ca/8, cb/8, ca*R, cb*R
  for (i = 0; i < 2; i++) { h = (i == 0) ? p2a : p2b; c = h * 0.8064 / 1.0855 * 1.22
    printf "P2 voce B, %d h di m7i.4xlarge: %.2f EUR con IVA, tetto %.2f EUR\n", h, c, c * 1.5 * 1.1 }
}
