# Stesso conto di margine.py in un secondo modo: ore lette da margine.dati e sommate riga per riga.
# Uso: awk -F';' -f margine.awk margine.dati
{ a[$1] += $3; b[$1] += $4; if ($2 == "U4") { u4 = $4 } if ($2 == "U5") { u5 = $4 } }
END {
  M = 13.5; R = 33.5 / 66
  ta = a["piano"] + a["nuova"]; tb = b["piano"] + b["nuova"]
  printf "ore gia' nel piano (margine fase 5): %d-%d h; voci nuove P0+P1+U5c: %d-%d h\n", a["piano"], b["piano"], a["nuova"], b["nuova"]
  printf "con il Piano B anticipato (margine fase 5) | %d-%d h | 8 h/g: %.2f-%.2f g, resta %.2f..%.2f g | ritmo fase 2: %.2f-%.2f g, resta %.2f..%.2f g\n", ta, tb, ta/8, tb/8, M-tb/8, M-ta/8, ta*R, tb*R, M-tb*R, M-ta*R
  for (n = 2; n <= 3; n++) { via = u4 + u5 * (n - 1) / n; resto = tb - via
    printf "rimedio, caso alto, U5 su %d banchi: tolte %.2f h; restano %.2f h = %.2f g, margine %.2f g\n", n, via, resto, resto/8, M-resto/8 }
  ca = a["cocotb"] + a["p2"]; cb = b["cocotb"] + b["p2"]
  printf "fase 5b: cocotb %d-%d h; con P2 (xsim) %d-%d h | 8 h/g: %.2f-%.2f g | ritmo fase 2: %.2f-%.2f g\n", a["cocotb"], b["cocotb"], ca, cb, ca/8, cb/8, ca*R, cb*R
}
