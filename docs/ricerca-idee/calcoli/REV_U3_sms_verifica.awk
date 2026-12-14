# Secondo modo: somma mese per mese in centesimi, solo canone SMS (0,83 c) senza tariffa Verify [U3015 r.439]
BEGIN{s=0.83; for(i=1;i<=2;i++){o=(i==1)?1000000:10000000; r=0; for(m=1;m<=12;m++) r+=o*s/100; printf "%d: raw=%.0f inc=%.0f nostro=%.0f\n", o, r, r*0.2, r*0.2*0.2}}
