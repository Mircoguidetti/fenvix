# Stesso conto di margine.py in un secondo modo: le ore lette da margine.dati, somme fatte riga per riga.
# Uso: awk -F';' -f margine.awk margine.dati
{ a[$1] += $2; b[$1] += $3 }
END {
  M = 13.5; R = 33.5 / 66
  printf "guscio G0-G4: %d-%d h; UVM U0,U3-U5: %d-%d h; cocotb K1-K2: %d-%d h\n", a["G"], b["G"], a["U"], b["U"], a["K"], b["K"]
  va = a["G"] + a["K"] + a["P"]; vb = b["G"] + b["K"] + b["P"]
  na = a["G"] + a["U"] + a["UG3"] + a["P"]; nb = b["G"] + b["U"] + b["UG3"] + b["P"]
  printf "vecchio: G0-K2 + parte 1 (margine fase 5) | %d-%d h | 8 h/g: %.2f-%.2f g, resta %.2f..%.2f g | ritmo fase 2: %.2f-%.2f g, resta %.2f..%.2f g\n", va, vb, va/8, vb/8, M-vb/8, M-va/8, va*R, vb*R, M-vb*R, M-va*R
  printf "nuovo: G0-G4 + U0,U3-U5,U5b + parte 1 (margine fase 5) | %d-%d h | 8 h/g: %.2f-%.2f g, resta %.2f..%.2f g | ritmo fase 2: %.2f-%.2f g, resta %.2f..%.2f g\n", na, nb, na/8, nb/8, M-nb/8, M-na/8, na*R, nb*R, M-nb*R, M-na*R
  printf "nuovo senza parte 1 (UVM da solo con il guscio, STIMA §4: 59-95, piu' U5b): %d-%d h\n", a["G"]+a["U"]+a["UG3"], b["G"]+b["U"]+b["UG3"]
  for (n = 2; n <= 3; n++) { via = b["U5"] * (n - 1) / n; resto = nb - b["U4"] - via
    printf "rimedio, caso alto, %d banchi: tolte %.2f h; restano %.2f h = %.2f g, margine %.2f g\n", n, b["U4"] + via, resto, resto/8, M-resto/8 }
  ca = a["K"] + a["K0"]; cb = b["K"] + b["K0"]
  printf "cocotb dopo la prova finale (K0 + K1-K2): %d-%d h | 8 h/g: %.2f-%.2f g | ritmo fase 2: %.2f-%.2f g\n", ca, cb, ca/8, cb/8, ca*R, cb*R
  printf "rimedio, ore spostate: U5 %.2f-%.2f h; con U4 %.2f-%.2f h\n", a["U5"]/2, b["U5"]*2/3, a["U4"] + a["U5"]/2, b["U4"] + b["U5"]*2/3
}
