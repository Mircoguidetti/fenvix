# U2 - varianti a software, versione 4 (giro 3: M2, M3). Rifà U2_mercato_software.py con altri procedimenti:
# - pratiche CBP ricavate dalle ORE dichiarate (29.652 ore / 35 minuti a pratica) [U6015:151-165], non dal prodotto
#   dichiaranti x pratiche; pratiche GAO per MESI (18 mesi, 24/2/2018-23/8/2019) invece che per giorni [U2024:165];
# - riesportazioni nette con la QUOTA FTZ 2023 (148,8 / 329,063) applicata al 2025 [U6008:388; U4023:2315], in M$.
# - (versione 4) V1a: clienti dal numero dei PICCOLI (200 = 69% dei 290, RM003:3327-3329) invece che dal 5% dei
#   richiedenti elettronici; prezzo da DUE fonti diverse: costo CBP per adeguare un sistema proprio (90.000 $ una
#   volta / 10 anni, RM003:3332-3334) e listino di un venditore (25-150 k$, U4026:107). Niente tetto con i broker.
# - (versione 4) GAO in dollari per mesi: 2 mld $ in 18 mesi, contro il chiesto 2018 (U4022:139).
# Cosa si conta: soldi pagati a noi (pratiche x prezzo; clienti x canone). Il non chiesto solo come limite basso.
BEGIN {
  ore = 29652; minuti = 35
  cbp = ore * 60 / minuti
  gao = 35000 / 18 * 12
  printf "Pratiche/anno: CBP dalle ore %.0f; GAO per mesi %.0f\n", cbp, gao
  split("9.95 100 1000", p, " ")
  for (i = 1; i <= 3; i++)
    printf "V2 prezzo %7.2f $: %6.2f - %6.2f M$/anno\n", p[i], gao * p[i] / 1e6, cbp * p[i] / 1e6
  printf "GAO dollari per mesi: %.3f mld$/anno = %.0f%% del chiesto 2018; stima CBP/GAO = %.2f\n", 2.0/18*12, 2.0/18*12/1.250507327*100, cbp/gao
  cli = 200 / 0.69
  printf "V1a clienti (200 piccoli / 0,69) %.0f; prezzo CBP %.0f $/anno -> %.2f M$/anno; prezzo venditore -> %.2f-%.2f M$/anno\n", cli, 90000/10, cli*9000/1e6, cli*25000/1e6, cli*150000/1e6
  printf "V1a esempio 10 clienti (non stima): %.2f-%.2f M$/anno; cliente 150 k$: costo CBP %.1f%%\n", 10*25000/1e6, 10*150000/1e6, 9000/150000*100
  quota_ftz = 148800 / 329063
  netto = 420840 * (1 - quota_ftz) - 51688
  tetto = 7491.73482879
  base[1] = 105000; nome[1] = "con 232"; base[2] = 75500; nome[2] = "senza 232"
  for (i = 1; i <= 2; i++) {
    t = base[i] / 3414511
    lo = netto * t * 0.99 * 0.5 - tetto; hi1 = netto * t * 0.99 - tetto
    alto = 420840 * t * 0.99 - base[i] * 1250.507327 / 41300
    m1lo = base[i] * 3 / 41.3 / 1000; m1hi = base[i] * 4 / 41.3 / 1000
    printf "%-9s netto %.0f M$; M2 basso k=0,5 %+.0f, k=1 %+.0f M$; M2 alto %.0f M$; M1 %.0f-%.0f M$; comune %.0f-%.0f M$\n", nome[i], netto, lo, hi1, alto, m1lo*1000, m1hi*1000, (m1lo*1000 > 0 ? m1lo*1000 : 0), (m1hi*1000 < alto ? m1hi*1000 : alto)
  }
}
