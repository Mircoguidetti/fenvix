# X2 - chi paga e quanto (metodo 2: awk, calcolo rifatto in altro ordine: prima per mese/minuto, poi aggregato)
BEGIN {
  # A: valore = 1M$ * (camion_sito/20) * (mesi/18)
  v = 1000000 * (20/20) * (20/18); r = 25000 + 0.10*v
  printf "A valore_sito=%.0f ricavo_sito=%.0f ricavo_anno_CA_oggi=%.0f\n", v, r, r*9
  # B: per kW liberato
  for (p = 150; p <= 210; p += 60) printf "B prezzo=%d usd_anno_per_MW=%.0f\n", p, 1000*0.40*0.25*p*12
  printf "B NoVA teorico usd_anno=%.0f\n", (2000-1200)*1000*150*12
  # C: minuti guadagnati per sala, poi per ospedale
  m = 0.05*8*60*250; printf "C minuti_per_sala=%.0f valore_anno=%.0f\n", m, m*36.5*20
  # D
  printf "D risparmio_anno=%.0f ricavo_anno=%.0f\n", 1000000*0.10, 1000000*0.10*0.25
}
