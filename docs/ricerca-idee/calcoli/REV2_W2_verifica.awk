# Revisione W2 giro 2 - METODO 2 (awk): stessi conteggi con altro procedimento.
# (a) titoli 2018 = totale pratiche meno le righe che non sono titoli (W3015 r.90-111; nota: la somma delle righe 2018 e' 12.897, non 12.785).
# (b) spesa RTI = quota per regione separata e poi sommata, prezzo lordo IVA poi tolta l'IVA.
# (c) accordi scritti: crescita mensile media nei due periodi (12 mesi 2024; 10 mesi 2025).
BEGIN {
  non_titoli = 3651 + 0 + 213 + 560 + 32 + 500 + 22 + 760
  righe = non_titoli + 4526 + 95 + 2538
  printf "(a) somma righe 2018 = %d; titoli = somma - non titoli = %d; accessi/titolo = %.2f\n", righe, righe-non_titoli, 15919/(righe-non_titoli)
  er=68348; tos=51566
  printf "(b) Immodoc: ER %.1f + Tos %.1f = %.1f M EUR (netto)\n", er*490/1.22/1e6, tos*490/1.22/1e6, (er+tos)*490/1.22/1e6
  printf "(b) CRIF RTI lordo %.1f M EUR -> netto %.1f M EUR\n", (er+tos)*650*1.22/1e6, (er+tos)*650*1.22/1.22/1e6
  m24=(18173-11708)/12; m25=(21426-18173)/10
  printf "(c) accordi/mese 2024 = %.0f; 2025 = %.0f; rapporto = %.2f\n", m24, m25, m24/m25
  printf "(d) TEF ridotto: %.1f - %.1f M EUR\n", 4520*2300/1e6, 4840*2300/1e6
  for (a=11;a<=13;a++) printf "(e) %d anni: %.0f volte - %.0f volte\n", a, 1e6*a/(56000*0.9), 1420333*a/(56000*0.9)
}
