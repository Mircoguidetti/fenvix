# Q1 - secondo modo (awk): stessi dati del .py, calcolo in ordine diverso:
# prima il tasso netto per euro di spesa (tasso * quota XML * incassato * commissione), poi per cliente.
# Fonti e ipotesi: vedi intestazione di Q1_recupero_fatture.py (ISTAT Q1037, Cerved Q1035, Texas Q1003/Q1004/Q1009/Q1011,
# Missouri Q1011, Xelix P2007, apexanalytix Q1048/P2004, AdE Q1014).
BEGIN {
  fatt = 901778; va = 178986; n = 24796          # M EUR, ISTAT 2022 classe 50-249
  r = (fatt - va) / fatt
  Smed = 13 * r; Smean = (fatt - va) / n        # M EUR
  printf "rapporto costi/fatturato %.3f; mediana %.1f M; media %.1f M\n", r, Smed, Smean
  fee = 0.225; anni = 2
  # modo A: tasso netto per euro (in parti per milione) per i casi estremi
  tA["basso (LBB pubblico, x=0.3, Texas 24%)"] = 0.0004 * 0.3 * (205475/840613)
  tA["alto (Xelix storico, x=0.5, Missouri 68%)"] = 0.00375 * 0.5 * (1.13/1.67)
  tA["centrale (LBB privato, x=0.5, Missouri 68%)"] = 0.0010 * 0.5 * (1.13/1.67)
  for (k in tA) {
    ppm = tA[k] * 1e6
    printf "A %-45s %8.2f ppm restituito; a noi mediana %6.2f k, media %6.2f k\n", k, ppm, Smed*1e3*anni*tA[k]*fee, Smean*1e3*anni*tA[k]*fee
  }
  # modo B: incassato osservato
  tB["Texas 2006-10"] = 1.084944 / 57650.285
  tB["Texas 2012-14"] = 0.121784 / 14253.079188
  tB["Texas 2016-19"] = 0.205475 / 54101.74914076
  tB["Missouri 1997-02"] = 1.13 / 1750
  for (k in tB) {
    printf "B %-16s %8.3f ppm; x=1: a noi mediana %6.3f k, media %6.3f k\n", k, tB[k]*1e6, Smed*1e3*anni*tB[k]*fee, Smean*1e3*anni*tB[k]*fee
  }
  best = 0.00375 * 0.5 * (1.13/1.67) * fee * anni
  printf "clienti per 1 M EUR (caso alto A): mediana %.0f, media %.0f\n", 1/(Smed*best), 1/(Smean*best)
  printf "controllo Texas: valide/spesa %.5f%%, lordi/spesa %.5f%%, contestati %.1f%%, LBB proiezione %.1f%% realizzata\n", 840613/54101749140.76*100, 4095290.42/54101749140.76*100, 2917355.02/4095290.42*100, 1084944/23060114*100
}
