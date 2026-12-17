# Secondo modo, indipendente dal conto per ora di valore.py: conto PER TEST, in secondi, e costo
# dell'ingegnere rifatto per giorno lavorativo invece che per anno.
# Un test di N cicli di lr10. Con Verilator multithread dura N/f_v secondi su una c7i.16xlarge;
# con Fenvix dura N/(S f_v) secondi su una f2.48xlarge. L'ingegnere perde w x durata in entrambi i casi.
# Prezzo massimo di Fenvix = il prezzo orario p per cui il costo totale dei due test e' uguale,
# trovato per bisezione (non con la formula chiusa di valore.py).
# Poi l'incasso annuo rifatto sommando test uno per uno (macchina piena di test da 1 ora di Fenvix).
# Uso: awk -F, -f per_test.awk ../dati/ingressi.csv
!/^#/ && NF >= 2 { v[$1] = $2 + 0 }
END {
  F2 = v["f2_usd_h"]; CPU = v["cpu_usd_h"]; fv = v["verilator_mt_khz"] * 1000
  cambio = v["usd_per_eur"] / v["gbp_per_eur"]
  giorni = v["ore_anno"] / 7.5                       # giorni lavorativi all'anno
  sal = v["stipendio_gbp"]
  annuo = sal + v["ni_aliquota"] * (sal - v["ni_soglia_gbp"]) + v["pensione_aliquota"] * sal
  ing_giorno = annuo * cambio / giorni                 # USD per giorno lavorativo
  ING_s = ing_giorno / (7.5 * 3600)                    # USD per secondo di lavoro
  printf "costo ingegnere: %.2f USD al giorno, %.2f USD/h\n", ing_giorno, ING_s * 3600
  N = 1e9                                              # cicli del test (il risultato non dipende da N)
  split("1.5 1.9 3 3.5 5 10 30", SS, " "); split("0 0.1 0.25 0.5", WW, " ")
  print "prezzo massimo (USD/h) per S (righe) e w (colonne), per bisezione su un test di 1e9 cicli"
  for (i = 1; i <= 7; i++) {
    S = SS[i]; riga = sprintf("S=%-5s", S)
    for (j = 1; j <= 4; j++) {
      w = WW[j]
      tv = N / fv; tf = N / (S * fv)                    # secondi
      costo_v = tv * CPU / 3600 + w * tv * ING_s
      lo = -1000; hi = 5000
      for (k = 0; k < 200; k++) {
        p = (lo + hi) / 2
        costo_f = tf * (F2 + p) / 3600 + w * tf * ING_s
        if (costo_f < costo_v) lo = p; else hi = p
      }
      riga = riga sprintf("  %9.2f", p)
      if (S == 3 && w == 0.25) netto = p
    }
    print riga
  }
  printf "netto di riferimento (S=3, w=0,25): %.2f USD/h\n", netto
  split("0.25 0.5 0.75", Q, " "); split("basso medio alto", NOMI, " ")
  for (q = 1; q <= 3; q++) {
    p = int(Q[q] * netto)
    # incasso: si sommano 2000 test da 1 ora di Fenvix per macchina, uno per uno
    inc = 0
    for (t = 0; t < 2000; t++) inc += p * (1 - v["commissione_privata"])
    printf "%s %d USD/h: 1 macchina %.0f, 3 macchine %.0f, 5 macchine %.0f USD/anno\n", NOMI[q], p, inc, 3 * inc, 5 * inc
  }
  # sensibilita': stipendio medio Payscale UK, stesso conto per test
  sp = v["stipendio_payscale_gbp"]
  ING_p = (sp + v["ni_aliquota"] * (sp - v["ni_soglia_gbp"]) + v["pensione_aliquota"] * sp) * cambio / giorni / (7.5 * 3600)
  tv = N / fv; tf = N / (3 * fv); costo_v = tv * CPU / 3600 + 0.25 * tv * ING_p
  lo = -1000; hi = 5000
  for (k = 0; k < 200; k++) { p = (lo + hi) / 2; if (tf * (F2 + p) / 3600 + 0.25 * tf * ING_p < costo_v) lo = p; else hi = p }
  printf "sensibilita' Payscale: netto di riferimento %.2f USD/h\n", p
  # pareggio senza nessuno che aspetta (regressione notturna): S tale che S ore CPU = 1 ora F2
  lo = 1; hi = 100
  for (k = 0; k < 200; k++) { S = (lo + hi) / 2; if (S * CPU < F2) lo = S; else hi = S }
  printf "S di pareggio a prezzo 0, w=0: %.2f\n", S
  # in regressione: la CPU fa test a 1 thread su tutti i 32 core
  farm = v["core_cpu"] * v["verilator_1t_khz"] * 1000
  lo = 1; hi = 100
  for (k = 0; k < 200; k++) { S = (lo + hi) / 2; if (S * fv / farm * CPU < F2) lo = S; else hi = S }
  printf "S di pareggio a prezzo 0 in regressione (1 thread per core): %.2f\n", S
}
