# Controllo indipendente (awk) su file 'sito;inizio_ore;fine_ore;kWh':
# energia totale, potenza media sul periodo (pavimento per qualunque programma),
# massimo di veicoli attaccati nella stessa ora x 7.4 kW (tetto se tutti caricano insieme).
BEGIN { FS = ";" }
{ loc = $1; s = $2 + 0; f = $3 + 0; e = $4 + 0
  if (e <= 0 || f <= s) next
  E[loc] += e; n[loc]++
  if (!(loc in t0) || s < t0[loc]) t0[loc] = s
  if (!(loc in t1) || f > t1[loc]) t1[loc] = f
  for (h = int(s); h < f; h++) { occ[loc, h]++; if (occ[loc, h] > mx[loc]) mx[loc] = occ[loc, h] } }
END { print "sito;sessioni;kWh;ore_periodo;kW_medio;max_attaccati;max_attaccati_x7.4"
  for (l in E) if (n[l] >= 30) printf "%s;%d;%.0f;%.0f;%.2f;%d;%.1f\n", l, n[l], E[l], t1[l]-t0[l], E[l]/(t1[l]-t0[l]), mx[l], mx[l]*7.4 }
