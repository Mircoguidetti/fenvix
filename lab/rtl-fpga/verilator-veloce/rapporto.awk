# Secondo modo del rapporto (rapporto.py): stesse fonti, scritto da capo in awk.
BEGIN {
  noi["pico"] = "394000"; noi["piccolo"] = "203000"; noi["grande"] = "171000"; noi["64"] = "73000 46100 85400"
  vec["pico"] = 6490000; vec["piccolo"] = 470000; vec["grande"] = 170000; vec["64"] = 703
  print "# rapporto rifatto in awk (rapporto.awk): chip, cicli/s GitHub, GitHub/vecchia, noi/Verilator GitHub"
}
/^# T9 / { sub(":", "", $3); chip = $3 }
/cicli\/s \(MISURATO/ {
  for (i = 1; i <= NF; i++) if ($i == "cicli/s") cs[chip] = $(i - 1)
}
END {
  split("pico piccolo grande 64", ordine, " ")
  for (k = 1; k <= 4; k++) {
    c = ordine[k]
    if (!(c in cs)) { print c, "MANCA"; continue }
    n = split(noi[c], v, " ")
    r = ""
    for (j = 1; j <= n; j++) r = r sprintf(" %.2f", v[j] / cs[c])
    printf "%s %d %.2f%s\n", c, cs[c], cs[c] / vec[c], r
  }
}
