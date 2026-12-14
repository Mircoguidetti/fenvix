# Secondo modo: somma per azienda e per mese, coordinamento applicato al solo kWmax.
BEGIN { kc=2.29; km=3.57
  # hub 20x400: naturale (contratto 65%, kWmax 0,826) e coordinamento (kWmax 0,826->0,70)
  n=20; p=400; nat=0; co=0
  for(m=1;m<=12;m++) for(i=1;i<=n;i++){ nat += p*(1-0.65)*kc + p*(1-0.826)*km; co += p*(0.826-0.70)*km }
  printf "20x400 naturale=%.0f coord=%.0f fee25=%.0f\n", nat, co, co*0.25
  n=3800/480; nat=0; co=0
  for(m=1;m<=12;m++){ nat += n*400*(1-0.65)*kc + n*400*(1-0.826)*km; co += n*400*(0.826-0.70)*km }
  printf "7.92x400 naturale=%.0f coord=%.0f fee25=%.0f x500=%.0f\n", nat, co, co*0.25, co*0.25*500
}
