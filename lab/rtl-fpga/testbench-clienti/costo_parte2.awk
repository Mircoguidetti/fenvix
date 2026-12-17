# Secondo modo: legge il listino con awk. Uso: awk -F, -f costo_parte2.awk ../dati/listino-14-12/prezzi_price_list_api.csv
NR==1 { for (i=1;i<=NF;i++) { if ($i=="istanza") a=i; if ($i=="usd_ora") b=i } ; next }
$a=="m7i.4xlarge" { u=$b }
END { for (n=1;n<=2;n++) { v=u*16*n/1.0855*1.22; printf "parte2_sintesi_%d_eur,%.2f,tetto_con_la_voce_eur,%.2f\n", n, v, 3818.16+v } }
