# Secondo modo (awk, scritto da capo): costo per campione con e senza recupero, poi differenza all'ora.
# Uso: awk -f J5_latenza_rl.awk
BEGIN {
  G=72; split("256 360",R," "); split("3.99 10.85",P," ");
  ramM=0.00000667*3600; ramF=0.000001235*3600;
  split("0.16 0.055 0",X," "); split("ScaleOps-like segnali ideale",XN," ");
  for (i=1;i<=2;i++) for (j=1;j<=2;j++) for (k=1;k<=3;k++) for (m=1;m<=2;m++) {
    ram=(m==1)?ramM:ramF; nome=(m==1)?"Modal":"Fargate";
    # campioni all'ora di base = 1 (unita'); con rallentamento x servono (1+x) ore di cluster
    base = G*P[j] + R[i]*4*ram;
    for (t=1;t<=2;t++) { s=(t==1)?0.81*0.9:0.72*0.6;
      con = (1+X[k])*(G*P[j] + R[i]*4*ram*(1-s));
      d[t]=con-base }
    printf "r=%d 4GiB GPU %.2f RAM %-7s %-10s netto %+7.1f .. %+7.1f $/h\n", R[i], P[j], nome, XN[k], d[1], d[2]
  }
}
