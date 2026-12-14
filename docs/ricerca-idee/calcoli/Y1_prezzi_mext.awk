# Metodo 2 (indipendente): somme cumulative passo per passo, niente divisioni dirette dove possibile.
BEGIN {
  # A) sottrazione ripetuta: quante volte 12 mesi stanno in 3.99 (ricerca per passi di 0.0001)
  x = 0; while (x * 12 < 3.99) x += 0.0001; printf "A) ~%.4f $/GB-mese\n", x
  split("256 512 1024 4096", g, " "); split("160 325 650 2600", r, " ")
  for (i = 1; i <= 4; i++) {
    # somma il prezzo per GB finché copre il ricavo mensile
    p = 0; while (p * g[i] < r[i]) p += 0.0001
    printf "B) %d GB -> ~%.4f $/GB-mese, ~%.2f $/GB-anno\n", g[i], p, p * 12
  }
  # C) quota pagata = 601k su 3.3M; risparmio come complemento, con ricerca per passi
  q = 0; while (q * 3300000 < 601000) q += 0.0001; printf "C) risparmio ~%.4f\n", 1 - q
  s = 0; while (s * 58000 < 601000) s += 0.01; printf "C) MEXT ~%.2f $/GB\n", s
  t = 0; while (t * 58000 < 3300000) t += 0.01; printf "C) DRAM ~%.2f $/GB\n", t
  d = 0; while (0.4314 * (1 + d) < 0.6029) d += 0.0001; printf "D) aumento ~%.4f\n", d
}
