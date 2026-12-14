# Secondo modo (awk), stessi dati, calcolo scritto diversamente (prima per giorno, poi moltiplicato)
BEGIN {
  tot=207.2e9; punt=81.5; t=10.40
  rit = tot*(100-punt)/100
  printf "(1) importo fatture PA 2024 pagato oltre il termine: %.2f mld EUR\n", rit/1e9
  giornaliero = rit*t/100/365
  split("15 30 60", g, " ")
  for (i=1;i<=3;i++) printf "    mora maturata se il ritardo medio di quelle fatture fosse %d gg (IPOTESI): %.0f M EUR/anno\n", g[i], giornaliero*g[i]/1e6
  printf "    forfait 40 EUR per fattura in ritardo (IPOTESI quota numero = quota importo): %.0f M EUR\n", 30.4e6*(100-punt)/100*40/1e6
  f=2e6; q=(100-punt)/100
  m = f*q*(t/100/365)*45; fo = (f*q/10000)*40
  printf "(2) fornitore tipo: mora %.0f EUR + forfait %.0f EUR = %.0f EUR/anno; a noi 25%% = %.0f EUR/anno\n", m, fo, m+fo, (m+fo)/4
  printf "(3) Peppol AP: primo anno %d EUR, anni dopo %d EUR\n", 1050+1850+1500, 1850+1500
  printf "(4) BILL: commissioni sulle transazioni / ricavi totali = %.1f%%  ; float = %.1f%%\n", 100*1028.7/1462.6, 100*161.8/1462.6
}
