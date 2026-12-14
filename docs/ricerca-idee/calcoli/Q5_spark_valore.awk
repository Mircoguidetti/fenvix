# Q5 - secondo modo, indipendente da Q5_spark_valore.py.
# COSA SI CONTA: solo la spesa di CALCOLO (macchine + tariffa EMR) dei lavori Spark di un'azienda che gestisce Spark
# da sola (non Databricks) e la parte che sparisce se una quota dei lavori gira col motore veloce; a noi il 25%.
# Formule scritte in modo diverso dal modo 1:
#  - prezzo per vCPU-ora = prezzo istanza * 0.0625 (1/16);
#  - risparmio = spesa_prima - spesa_dopo, con spesa_dopo = spesa*(1-q) + spesa*q/s  (non spesa*q*(1-1/s));
#  - spesa da core-ore = core-ore * prezzo, con le core-ore di M2 come 1000 core * 24 h * 365 giorni;
#  - fee a noi = risparmio / 4.
# Fonti come nel modo 1: Q5042, Q5041, Q5012, Q5008, Q5002, Q5013, Q5038/Q1038, Q1025, Q5018, Q5014, Q5021,
# Q5023, Q5020, Q5024.
function risp(sp, q, s,   dopo) { dopo = sp*(1-q) + sp*q/s; return sp - dopo }
BEGIN {
  pe = 1.152 * 0.0625; pm = (1.152 + 0.27) * 0.0625
  printf "P1. prezzo vCPU-ora solo EC2 r5d.4xlarge: %.6f $\n", pe
  printf "P2. prezzo vCPU-ora EC2+EMR r5d.4xlarge: %.6f $\n", pm
  printf "P3. sovrapprezzo EMR sulle macchine: %.1f%%\n", (pm/pe - 1)*100
  m1 = 38000000/6            # 3,8M / 0,6 scritto come 38M/6
  m2 = 1000*24*365
  g1h = 20000*8760
  printf "S0. core-ore/anno M1 = %.0f, M2 = %.0f, G1 = %.0f\n", m1, m2, g1h
  n = 0
  nome[++n] = "M1 aerea (Onehouse), EC2";            sp[n] = m1*pe
  nome[++n] = "M1 aerea (Onehouse), EC2+EMR";        sp[n] = m1*pm
  nome[++n] = "M2 1000 core (Acceldata), EC2";       sp[n] = m2*pe
  nome[++n] = "M2 1000 core (Acceldata), EC2+EMR";   sp[n] = m2*pm
  nome[++n] = "M3 fintech (Onehouse), IPOTESI 45%";  sp[n] = 80000000/45
  nome[++n] = "G1 SF Tech 20000 core, EC2";          sp[n] = g1h*pe
  nome[++n] = "G2 Onehouse decine di M$ (minimo)";   sp[n] = 1e7
  for (i = 1; i <= n; i++) printf "S. %s: spesa %.0f $/anno\n", nome[i], sp[i]
  printf "X1. Acceldata: %.0f $ / (%d core-ore/giorno * 365) = %.4f $/core-ora\n", 150000, 8000, 150000/8000/365
  printf "X1. Acceldata: %.0f $ / (%d core-ore/giorno * 365) = %.4f $/core-ora\n", 300000, 12000, 300000/12000/365
  ns = split("1.57 1.63", s, " "); split("0.5 0.9", q, " ")
  for (j = 1; j <= ns; j++) printf "A1. speedup %.2f -> ore risparmiate sul lavoro accelerato %.2f%%\n", s[j], 100*risp(1, 1, s[j])
  print "V. valore per cliente: segmento | quota | speedup | risparmio $/anno | a noi 25% $/anno"
  for (i = 1; i <= n; i++) for (k = 1; k <= 2; k++) for (j = 1; j <= ns; j++) {
    r = risp(sp[i], q[k], s[j])
    printf "V. %s | %.0f%% | %.2f | %.0f | %.0f\n", nome[i], q[k]*100, s[j], r, r/4
  }
  for (k = 1; k <= 2; k++) for (j = 1; j <= ns; j++) {
    f = risp(pe, q[k], s[j]) / 4
    printf "C1. nostra fee per vCPU-ora di partenza (EC2), quota %.0f%%, speedup %.2f: %.5f $ = %.2f volte Lightning\n", q[k]*100, s[j], f, f*400
  }
  printf "C2. Dataproc serverless premium/standard = %.4f\n", 89/60
  c3 = 1 + 600*(2.9-1)/(598+600)
  printf "C3. Photon (IPOTESI 2,9X anche su Jobs): costo orario x %.4f -> speedup minimo %.4f\n", c3, c3
  printf "C4. DataPelago listino Marketplace: %.0f $/anno (quantita' di vCPU-ore inclusa non scritta)\n", 12*100000
  printf "C5. EMR 7.1 contro Spark 3.5.1 (AWS, TPC-DS 3TB): costo %.4f volte, tempo 0,51 h contro 1,76 h = %.4f x\n", 1829/654, 176/51
  printf "C6. tempo: 4,5 / 1,63 = %.4f ; 3,451 / 1,63 = %.4f ; costo: 2,797 / 1,63 = %.4f (setup diversi: solo indicazione)\n", 450/163, 17600/(51*163), 182900/(654*163)
  printf "N0. quota clienti Databricks sopra 1 M$/anno: %.2f%%\n", 100/20
  split("EMR Enlyft|EMR Sumble|EMR 6sense|Dataproc 6sense|Cloudera 6sense", nn, "|"); split("3525 9660 9813 2648 8677", cc, " ")
  for (i = 1; i <= 5; i++) printf "N. %s: %d aziende -> se vale la stessa quota (IPOTESI): %.0f sopra 1 M$/anno\n", nn[i], cc[i], cc[i]/20
}
