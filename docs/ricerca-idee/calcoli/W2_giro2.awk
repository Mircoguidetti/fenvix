# W2 - risposta alla revisione giro 2. METODO 2 (awk), indipendente dal Python:
# (a) titoli = totale di tutte le righe 2018 meno le righe che non sono titoli (W3015 r.90-111).
# (b) prezzi di ALTRE fonti: studi singoli, non reti. Architetto di Como 690 + 4% cassa = 717,60 EUR, senza IVA
#     (regime forfettario, RP019); studio di Firenze 800-2.000 EUR (RJ012 r.132). Provincia di Bologna presa da
#     un'ALTRA tabella OMI (comune 6.089 + cintura 2.780 + altri comuni 6.949, W3026 r.4903, r.4917, r.4931).
#     Per confronto, prezzi delle reti come li paga il cliente (IVA inclusa): Immodoc 490, CRIF RES 650 x 1,22.
# (c) geometri: quota = 686.000 / 1,29 M (RP001 r.140, r.169), da confrontare col 53% dichiarato.
# (d)-(e) MDR: i numeri NON sono scritti a mano: si leggono dal file della fonte W2005 (righe del grafico),
#     in ordine S#19..S#1; S#12 = 8o valore, S#18 = 2o valore.
# (f) condono 1985: volte = pratiche/anno x anni / (56.000 x 0,9).
# (g) condoni 2027: mesi contati dalle date (anno*12+mese), inizio comune 1/2027 (IPOTESI).
# Uso: awk -f W2_giro2.awk ../fonti/W2005-nb-survey-dec25.txt
function val(s) { gsub(/\*/, "", s); gsub(/\./, "", s); return s + 0 }
function mesi(a1, m1, a2, m2) { return (a2*12 + m2) - (a1*12 + m1) + 1 }
{
  line = $0; gsub(/S#[0-9]+[^ ]*/, "", line)
  n = split(line, t, " ")
  for (i = 1; i <= n; i++) if (t[i] ~ /^[0-9]{1,2}\.[0-9][0-9][0-9]\*?$/ || t[i] ~ /^[0-9][0-9][0-9]\*?$/) {
    if (FNR >= 385 && FNR <= 403) dom[++nd] = val(t[i])
    if (FNR >= 405 && FNR <= 423) agr[++na] = val(t[i])
    if (FNR >= 476 && FNR <= 494) qms[++nq] = val(t[i])
    if (FNR >= 496 && FNR <= 514) prd[++np] = val(t[i])
  }
}
END {
  non_tit = 3651 + 0 + 213 + 560 + 32 + 500 + 22 + 760
  tot_righe = non_tit + 4526 + 95 + 2538
  printf "(a) righe 2018 = %d (la slide scrive 12.785); titoli = %d; accessi/titolo = %.2f\n", tot_righe, tot_righe - non_tit, 15919/(tot_righe - non_tit)

  ertos = 68348 + 51566; boprov = 6089 + 2780 + 6949
  split("717.6 800 2000", ps, " "); split("architetto_Como studio_Firenze_min studio_Firenze_max", pn, " ")
  for (i = 1; i <= 3; i++)
    printf "(b) %s %.0f EUR: ER+Toscana %.1f M EUR/anno (tetto); provincia di Bologna (%d) %.1f M EUR/anno\n", pn[i], ps[i], ertos*ps[i]/1e6, boprov, boprov*ps[i]/1e6
  printf "(b) reti, IVA inclusa: Immodoc 490 -> %.1f M; CRIF RES %.0f -> %.1f M EUR/anno (ER+Toscana)\n", ertos*490/1e6, 650*1.22, ertos*650*1.22/1e6

  printf "(c) geometri: 686.000 / 1.290.000 = %.1f%% (dichiarato 53%%); 132.000 bloccate = %.1f%% delle difficili\n", 100*686000/1290000, 100*132000/686000

  printf "(d) valori letti dal file: domande %d, accordi %d, QMS %d, prodotto %d (attesi 19 ciascuno)\n", nd, na, nq, np
  d = dom[2] - dom[8]; a = agr[2] - agr[8]; c = (qms[2] - qms[8]) + (prd[2] - prd[8])
  printf "(d) S#12 -> S#18 (12 mesi dopo le scadenze): domande %d, accordi %d, certificati %d (QMS %d + prodotto %d)\n", d, a, c, qms[2]-qms[8], prd[2]-prd[8]
  mn = d; if (a < mn) mn = a; if (c < mn) mn = c
  mx = d; if (a > mx) mx = a; if (c > mx) mx = c
  printf "(d) spesa: %.1f - %.1f M EUR/anno; certificati/domande = %.2f; accordi/domande = %.2f\n", mn*7140/1e6, mx*45600/1e6, c/d, a/d
  printf "(d) controllo vecchia lettura: domande S#7 %d, S#13 %d, S#18 %d; accordi S#7 %d, S#13 %d, S#18 %d\n", dom[13], dom[7], dom[2], agr[13], agr[7], agr[2]
  printf "(d) corsa alla scadenza: domande S#8 -> S#10 (feb-giu 2024) = %d in 4 mesi; S#10 -> S#12 (giu-ott 2024) = %d\n", dom[10]-dom[12], dom[8]-dom[10]
  printf "(e) TEF 2.300 EUR: %.1f - %.1f M EUR/anno; TEF 23.000: %.1f - %.1f; Johner 4.900: %.1f - %.1f\n", mn*2300/1e6, mx*2300/1e6, mn*23000/1e6, mx*23000/1e6, mn*4900/1e6, mx*4900/1e6

  split("11.5 12.75 13", an, " ")
  for (i = 1; i <= 3; i++) printf "(f) %.2f anni: %.0f - %.0f volte la velocita' di Bologna\n", an[i], 1e6*an[i]/(56000*0.9), 1420333*an[i]/(56000*0.9)

  # (g) mesi dall'inizio (1/2027) alla scadenza: 9/12 semplici 10/2027, vincolate 4/2028; MIT 12/2028; accordo 12/2028 e 12/2029
  split("2027 10 2028 4|2028 12 2028 12|2028 12 2029 12", bz, "|"); split("bozza_9/12 bozza_MIT accordo_13/12", bn, " ")
  for (j = 1; j <= 3; j++) {
    split(bz[j], x, " "); ms = mesi(2027, 1, x[1], x[2]); mc = mesi(2027, 1, x[3], x[4])
    for (k = 1; k <= 2; k++) {
      N = (k == 1 ? 3.0e6 : 4.261e6)
      lo = (N*0.75*2/ms + N*0.25*2/mc) * 12 / 1600; hi = lo * 4
      printf "(g) %s, %.2f M: mesi %d/%d -> %.0f - %.0f persone\n", bn[j], N/1e6, ms, mc, lo, hi
    }
  }
}
