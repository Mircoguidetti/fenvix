# J4 - secondo modo, indipendente dal .py: si parte dalle CLASSI di consumo delle piccole imprese
# (ARERA AR 2026, tab. 3.19, servizio a tutele graduali piccole imprese, 2025) [J4025] usate come FORMA
# della distribuzione, si scala al consumo richiedente dello scenario centrale e si divide il budget
# classe per classe (somma per classi, non formula unica). Poi si ricava aiuto e fee per punto di prelievo.
# Uso: awk -f J4_energy_release.awk
BEGIN {
  budget = 1430e6 * 0.98                 # 2028, netto gestione 2% [J4007]
  consumo_richiedente = 122.56e6 * 0.7 * 0.5   # MWh, scenario centrale (stesso del .py)
  prezzo = 230.82; massimo = 0.25 * prezzo
  # classe, GWh, punti (tab. 3.19)
  n = split("0-5,5-10,10-15,15-20,20-50,50-100,100-500,500-2000", cl, ",")
  split("56,57,79,45,314,236,233,17", gwh, ",")
  split("31260,7103,5901,2494,9953,3394,1434,26", pt, ",")
  totg = 0; for (i = 1; i <= n; i++) totg += gwh[i]
  # 1) aiuto per MWh ricavato sommando le classi: ogni classe riceve budget * quota volume, poi / volume scalato
  somma = 0
  for (i = 1; i <= n; i++) {
    vol_scalato = consumo_richiedente * gwh[i] / totg          # MWh della classe nello scenario
    quota_budget = budget * gwh[i] / totg
    eur_mwh[i] = quota_budget / vol_scalato
    if (eur_mwh[i] > massimo) eur_mwh[i] = massimo
    somma += eur_mwh[i] * vol_scalato
  }
  printf "aiuto per MWh (classi): %.2f EUR/MWh; budget distribuito %.0f M EUR (deve essere <= %.0f)\n", eur_mwh[1], somma/1e6, budget/1e6
  print "classe MWh | consumo medio per punto (kWh) | aiuto/anno EUR | fee 10% EUR | quota punti"
  totp = 0; for (i = 1; i <= n; i++) totp += pt[i]
  for (i = 1; i <= n; i++) {
    medio_mwh = gwh[i] * 1000 / pt[i]
    aiuto = eur_mwh[i] * medio_mwh
    printf "%-9s | %8.0f | %8.0f | %7.0f | %5.1f%%\n", cl[i], medio_mwh*1000, aiuto, aiuto*0.10, pt[i]/totp*100
  }
}
