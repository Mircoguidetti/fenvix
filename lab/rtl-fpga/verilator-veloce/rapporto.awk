# Secondo modo del rapporto (rapporto.py): stesse fonti, scritto da capo in awk.
BEGIN {
  noi["pico"] = "394000"; noi["piccolo"] = "203000"; noi["grande"] = "171000"; noi["64"] = "73000 46100 85400"
  vec["pico"] = 6490000; vec["piccolo"] = 470000; vec["grande"] = 170000; vec["64"] = 703
  ipv["pico"] = 1712; ipv["piccolo"] = 15483; ipv["grande"] = 40511; ipv["64"] = 1541605
  print "# rapporto rifatto in awk (rapporto.awk): chip, cicli/s GitHub, GitHub/vecchia, noi/Verilator GitHub, istruzioni/ciclo e scarto dalla vecchia"
}
/^# T9 / { sub(":", "", $3); chip = $3 }
/^RISULTATO / { for (i = 1; i <= NF; i++) if ($i == "istruzioni/ciclo") ip[chip] = $(i + 1) }
/cicli\/s \(MISURATO/ {
  for (i = 1; i <= NF; i++) if ($i == "cicli/s") cs[chip] = $(i - 1)
}
END {
  split("pico piccolo grande 64", ordine, " ")
  for (k = 1; k <= 4; k++) {
    c = ordine[k]
    if (!(c in cs) || !(c in ip)) { print c, "MANCA"; continue }
    n = split(noi[c], v, " ")
    r = ""
    for (j = 1; j <= n; j++) r = r sprintf(" %.3g", v[j] / cs[c])
    printf "%s %d %.3g%s istruzioni/ciclo %d scarto %+.2f%%\n", c, cs[c], cs[c] / vec[c], r, ip[c], (ip[c] - ipv[c]) / ipv[c] * 100
  }
}
