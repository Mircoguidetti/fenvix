# Secondo modo di piccoli.py. Uso: awk -F';' -f calcoli/piccoli.awk dati/gruppi-per-azienda.csv
NR == 1 { for (i = 1; i <= NF; i++) col[$i] = i; next }
$col["gruppo"] == "A" || $col["gruppo"] == "B" { ab++ }
$col["gruppo"] == "A" && $col["zona"] == "fuori" { af++ }
$col["zona"] == "fuori" { tf++; if ($col["gruppo"] == "D1") d1f++; if ($col["gruppo"] ~ /^D/) df++
  if ($1 != "Cadence" && $1 != "Synopsys") { ts++; if ($col["gruppo"] ~ /^D/) ds++ } }
END { printf "A+B %d, A fuori %d\n", ab, af
      printf "1 macchina: %d $, raddoppiato %d $\n", ab*44620, 2*ab*44620
      printf "3 macchine: %d $, raddoppiato %d $\n", ab*133860, 2*ab*133860
      printf "compilazione: %.2f-%.2f volte\n", 2202/377, 2711/377
      printf "D1 fuori: %d / %d = %.1f%%\n", d1f, tf, 100*d1f/tf
      printf "D fuori %d / %d; senza Cadence e Synopsys %d / %d = %.1f%%\n", df, tf, ds, ts, 100*ds/ts
      # S minimo per bisezione (secondo modo): guadagno = S*CPU + (S-1)*0,25*ING - (F2 + 23)
      lo = 1; hi = 10; for (i = 0; i < 100; i++) { m = (lo+hi)/2; if (m*2.856 + (m-1)*0.25*108.22 - 15.84 - 23 > 0) hi = m; else lo = m }
      printf "S minimo prezzo 23 w 0,25: %.3f\n", m
      printf "Vendr: %.2f e %.2f $/h\n", 28000/8760, 28000/2000 }
