# Z4 - rifacimento indipendente dei calcoli di Z4_calcoli.py, in un secondo modo.
# Date: giorno giuliano con formula di Fliegel-Van Flandern (non la libreria Python).
# Spesa OpenRouter: ricavo x 20 (1/0,05) invece di divisione; ARR per PR: prima ARR settimanale, poi /PR.
function jd(y, m, d,   a) {
  a = int((m - 14) / 12)
  return d - 32075 + int(1461 * (y + 4800 + a) / 4) + int(367 * (m - 2 - 12 * a) / 12) - int(3 * int((y + 4900 + a) / 100) / 4)
}
BEGIN {
  print "== 1. Tempo di copia (secondo modo) =="
  dd = jd(2025, 4, 17) - jd(2025, 2, 1)
  printf "Daytona: giorni giuliani 17/4/2025 - 1/2/2025 = %d giorni; + 50 = meno di %d giorni a 1 M$ ARR\n", dd, dd + 50
  printf "OrcaRouter: 10 settimane x 7 = %d giorni; OpenRouter: 40 mesi x 365,25/12 = %d giorni\n", 10 * 7, 40 * 365.25 / 12
  printf "Rapporto: OpenRouter ha impiegato circa %.0f volte il tempo di OrcaRouter per arrivare alla vendita (numeri non confrontabili in tutto: vendita contro 10 M$)\n", (40 * 365.25 / 12) / 70

  print "\n== 2. Numeri derivati (secondo modo) =="
  printf "OpenRouter: 160 M$ x 20 = %.1f G$ di spesa in token l'anno\n", 160 * 20 / 1000
  sett = 100e6 / 52
  printf "CodeRabbit: ARR settimanale %.0f $ / 3.000.000 PR = %.2f $ per PR\n", sett, sett / 3e6
  printf "CodeRabbit: 100.000.000 / 20.000 clienti = %.0f $ per cliente l'anno\n", 100e6 / 20000
  printf "LangChain: multipli %.0f-%.0f volte (1250/16 e 1250/12)\n", 1250 / 16, 1250 / 12
  printf "E2B: crescita %.0f volte; LiteLLM un anno prima circa %.1f M$\n", 120 / 8, 25 / 6

  print "\n== 3. CodeRabbit self-hosted (secondo modo: posti x prezzo annuo) =="
  n = split("288 576 864", annuo, " ")   # 24, 48, 72 $/mese x 12
  for (i = 1; i <= n; i++) printf "500 x %d $/anno = %d $ l'anno\n", annuo[i], 500 * annuo[i]

  print "\n== 4. ACN =="
  printf "Istruttoria: %d giorni + decisione %d = %d giorni\n", 60, 15, 60 + 15

  print "\n== 5. ISTAT (somma delle due voci citate, IVA esclusa) =="
  printf "924.490,88 + 1.647.754,26 = %.2f EUR\n", 924490.88 + 1647754.26
}
