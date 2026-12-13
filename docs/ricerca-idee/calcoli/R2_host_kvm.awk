# R2 secondo modo: stesso conto rifatto in awk. I totali Eurostat (fatturato e imprese per classe 20-49 e 50-249)
# sono scritti a mano dal JSON; il .py li legge dal JSON, quindi i due modi si controllano a vicenda.
# Modo A per fascia, sommando provider per provider-tipo invece che con la media pesata.
BEGIN {
  fat2049=10500.0; fat50249=28753.23; imp2049=1663; imp50249=969
  # Modo A: si dividono i provider nelle due fasce e si sommano gli host
  for (s=0; s<2; s++) {
    N = (s==0) ? 250 : 380
    srv1 = (s==0) ? 75 : 150; srv2 = (s==0) ? 300 : 1000; k = (s==0) ? 0.30 : 0.60
    n1 = N*16/33; n2 = N*17/33
    A[s] = (n1*srv1 + n2*srv2)*k
  }
  printf "Modo A (flotta, somma per fascia): %d - %d host\n", A[0], A[1]
  # Modo B: fatturato per classe separata, poi somma (non la media)
  for (s=0; s<2; s++) {
    N = (s==0) ? 250 : 380; q = (s==0) ? 0.15 : 0.35; p = (s==0) ? 3.00 : 1.50
    quota_prov = N/(imp2049+imp50249)
    fat_prov = (fat2049 + fat50249)*1e6*quota_prov
    ric_host = 512*0.85*p*12
    B[s] = fat_prov*q/ric_host
  }
  printf "Modo B (ricavi, per classe): %d - %d host\n", B[0], B[1]
  lo = (A[0]>B[0])?A[0]:B[0]; hi=(A[1]<B[1])?A[1]:B[1]
  printf "Sovrapposizione: %d - %d host\n", lo, hi
  printf "Valore a tappeto: %.1f - %.1f M EUR/anno\n", lo*637/1e6, hi*1911/1e6
}
