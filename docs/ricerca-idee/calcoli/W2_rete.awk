# Rifatto in awk (stessi dati di W2_rete.py): MW per pratica, EUR per MW, penali FERC su 60 giorni, risparmio E.ON.
BEGIN{printf "MW/pratica %.1f\n", 341000/6097; printf "EUR/MW %.0f\n", 100e9/830000; n=split("1000 2000 2000 2500",p," "); for(i=1;i<=n;i++) printf "penale 60g: %d\n", p[i]*60; printf "EON MT %.1f%%\n",(480-30)/480*100}
