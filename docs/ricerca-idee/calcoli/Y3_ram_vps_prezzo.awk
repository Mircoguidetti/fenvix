# Eseguire con: awk -f Y3_ram_vps_prezzo.awk < /dev/null
# Y3 - secondo modo indipendente: si ragiona in MODULI da 64 GB (non in $/GB) e si sommano gli anni uno per uno.
# Server 512 GB = 8 moduli da 64 GB. Risparmio s => moduli risparmiati = 8*s.
# Noi: 25% del prezzo dei moduli risparmiati. MEXT: somma anno per anno (5 anni) di 3,99 x GB.
BEGIN {
  np = split("1240 1364 1426 2488.00 2799.99", modulo, " ")   # $ per modulo 64 GB (1364=1240*1.10, 1426=1240*1.15)
  split("contratto_lug26 contratto_dic26_+10% contratto_dic26_+15% amazon_4800 amazon_5600", nome, " ")
  moduli_server = 512 / 64
  print "== A) provider: moduli installati e moduli comprati ogni anno (vita 5 anni => 1/5 della flotta all'anno) =="
  for (i = 1; i <= np; i++) {
    for (n = 100; n <= 1000; n *= 10) {
      moduli = n * moduli_server
      spesa = 0
      for (anno = 1; anno <= 5; anno++) spesa += (moduli / 5) * modulo[i]   # 5 anni di acquisti
      printf "%-22s N=%5d moduli=%6d stock=%12.0f $  spesa/anno=%11.0f $\n", nome[i], n, moduli, moduli*modulo[i], spesa/5
    }
  }
  print ""
  print "== B) un server 512 GB =="
  for (k = 1; k <= 3; k++) {
    s = k / 10
    mod_risp = moduli_server * s
    mextA = 0; mextB = 0
    for (anno = 1; anno <= 5; anno++) { mextA += 3.99 * 64 * moduli_server; mextB += 3.99 * 64 * mod_risp }
    printf "risparmio %d%%: moduli risparmiati %.2f | MEXT 5 anni caso A %.0f $ caso B %.0f $\n", k*10, mod_risp, mextA, mextB
    for (i = 1; i <= np; i++) {
      noi = 0.25 * mod_risp * modulo[i]
      printf "   %-22s noi una tantum %7.0f $ | MEXT_B/noi %.2fx | MEXT_A/noi %.2fx\n", nome[i], noi, mextB/noi, mextA/noi
    }
  }
}
END {
  print ""
  print "== D) anni di pareggio: si conta anno per anno finche' MEXT_B cumulato supera il nostro 25% (passo 0,01 anni) =="
  for (i = 1; i <= np; i++) {
    noi = 0.25 * modulo[i]; t = 0; cum = 0
    while (cum < noi) { t += 0.01; cum = 3.99 * 64 * t }
    printf "   %-22s %.2f anni\n", nome[i], t
  }
}
