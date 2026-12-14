# W1 - secondo modo indipendente (awk) per il valore di 1 GB di RAM.
# Metodo 1 rifatto per SERVER intero: un server con 16 moduli da 64 GB (1 TB), costo della sola RAM,
#   diviso per GB-mesi di vita (60 o 36 mesi). Strada diversa: prima il totale server, poi la divisione.
# Metodo 2 rifatto con REGRESSIONE lineare su 3 istanze AWS (c7i 8 GiB, m7i 16 GiB, r7i 32 GiB, 4 vCPU)
#   invece della sola differenza r7i - m7i: la pendenza = $ per GiB-ora.
BEGIN {
  n = split("1364 1426 2560 2488 2799.99", mod, " ")   # $ per modulo 64 GB: 1240*1.10, 1240*1.15, 40*64, Amazon x2
  for (i = 1; i <= n; i++) {
    server = mod[i] * 16
    printf "modulo %8.2f $ -> RAM server 1 TB %9.0f $ -> %5.3f $/GB-mese (60m) %5.3f (36m)\n", mod[i], server, server/1024/60, server/1024/36
  }
  # regressione: x = GiB, y = $/ora on-demand
  x[1]=8;  y[1]=0.1785; x[2]=16; y[2]=0.2016; x[3]=32; y[3]=0.2646
  for (i=1;i<=3;i++){sx+=x[i]; sy+=y[i]; sxx+=x[i]*x[i]; sxy+=x[i]*y[i]}
  b = (3*sxy - sx*sy) / (3*sxx - sx*sx)
  printf "regressione on-demand: %.6f $/GiB-ora = %.2f $/GiB-mese = %.2f $/GiB-anno\n", b, b*730, b*8760
  x[1]=8;  y[1]=0.079; x[2]=16; y[2]=0.091; x[3]=32; y[3]=0.120
  sx=sy=sxx=sxy=0
  for (i=1;i<=3;i++){sx+=x[i]; sy+=y[i]; sxx+=x[i]*x[i]; sxy+=x[i]*y[i]}
  b = (3*sxy - sx*sy) / (3*sxx - sx*sx)
  printf "regressione riservata 3 anni: %.6f $/GiB-ora = %.2f $/GiB-mese = %.2f $/GiB-anno\n", b, b*730, b*8760
}
