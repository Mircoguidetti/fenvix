# Rifatto in awk (stessi dati di W2_fv.py): 2,5 M casi FAERS x ore x costo orario, prima e dopo (0,5 h).
BEGIN{split("4 8",o," ");split("30 60",c," ");for(i=1;i<=2;i++)for(j=1;j<=2;j++)printf "%d h %d EUR: %.0f M -> %.0f M\n",o[i],c[j],2.5e6*o[i]*c[j]/1e6,2.5e6*0.5*c[j]/1e6}
