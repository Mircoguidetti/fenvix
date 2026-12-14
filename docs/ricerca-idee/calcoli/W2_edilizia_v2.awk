# W2 idea B - METODO 2 (indipendente: altre fonti e altro procedimento).
# (1) peso dei PdC dalla tabella annuale 2013-2019 del Comune di Bologna (W3015), non dall'aggregato 2017-2025.
#     Si conta anche quante autorizzazioni paesaggistiche ci sono per ogni PdC.
# (2) condoni: invece delle ore per pratica (ipotesi), uso la VELOCITA' STORICA osservata a Bologna
#     (W3013 r.85: 1985: 56.000 domande, 90% chiuse entro il 1998; 1994: 7.200, 96% in 5 anni; 2003: 641, 90% entro il 2007)
#     e conto quanti "uffici come Bologna" servirebbero per chiudere 3,0-4,26 M pratiche nelle finestre delle bozze.
# (3) volume delle ricostruzioni dello stato legittimo: accessi agli atti a Bologna 2018 (W3015: 15.919) rapportati
#     alle compravendite di Bologna (OMI 2025, W3026 Tab.35: 6.089) e ai titoli 2018 (12.785). Anni diversi: ordine di grandezza.
BEGIN {
  split("2015 2016 2017 2018 2019", an, " ")
  split("4266 4595 4404 4526 4362", cila, " ")
  split("40 75 86 95 76", pdc, " ")
  split("1870 2262 2528 2538 2396", scia, " ")
  split("286 359 320 213 55", paes, " ")
  for (i=1;i<=5;i++) {
    t = cila[i]+pdc[i]+scia[i]
    printf "(1) Bologna %s: PdC %.2f%% di CILA+SCIA+PdC; autorizz. paesaggistiche per PdC = %.1f\n", an[i], 100*pdc[i]/t, paes[i]/pdc[i]
  }
  v85 = 56000*0.90/13; v94 = 7200*0.96/5; v03 = 641*0.90/4
  printf "(2) velocita' storica Bologna: 1985 %.0f/anno; 1994 %.0f/anno; 2003 %.0f/anno\n", v85, v94, v03
  n[1]=3.0e6; n[2]=4.261e6
  split("0.5 1.667 3.0", fin, " ")
  split("bozza_9/12 bozza_MIT accordo_13/12", nome, " ")
  for (j=1;j<=3;j++) for (k=1;k<=2;k++)
    printf "(2) %s, %.2f M pratiche in %.2f anni: %.0f pratiche/anno = %.0f volte la velocita' di Bologna 1985-98\n", nome[j], n[k]/1e6, fin[j], n[k]/fin[j], n[k]/fin[j]/v85
  acc=15919; ntnbo=6089; tit18=12785; ntn=766757
  printf "(3) accessi agli atti Bologna 2018 = %.2f per compravendita (2025) e %.2f per titolo edilizio (2018)\n", acc/ntnbo, acc/tit18
  printf "(3) se in Italia valesse lo stesso rapporto: %.2f M accessi/anno (contro %.2f M compravendite)\n", acc/ntnbo*ntn/1e6, ntn/1e6
}
