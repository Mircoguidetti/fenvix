#!/bin/sh
# Secondo modo per costi_v4.py: prezzi letti con awk dal CSV, ore scritte come totali per istanza (non per formula).
awk -F, 'NR>1{p[$1]=$2} END{ p["f2.12xlarge"]=3.96; k=1.22/1.0855
 # stimato (sintesi 11 h): ore totali per istanza e fase
 s3a=(8*p["m7i.4xlarge"]+4*p["f2.48xlarge"])*k
 s3=(340*p["m7i.4xlarge"]+60*p["f2.6xlarge"])*k
 s4=(220*p["m7i.4xlarge"]+30*p["f2.48xlarge"]+60*p["r7i.8xlarge"])*k
 s5=(40*p["f2.6xlarge"]+5*p["f2.48xlarge"])*k; s6=10*p["f2.48xlarge"]*k
 # tetti (sintesi 16 h, resto x1,5, +10%)
 t3a=(12*p["m7i.4xlarge"]+6*p["f2.48xlarge"])*k*1.1
 t3=(495*p["m7i.4xlarge"]+90*p["f2.6xlarge"])*k*1.1
 t4=(320*p["m7i.4xlarge"]+45*p["f2.48xlarge"]+90*p["r7i.8xlarge"])*k*1.1
 ts=s3a+s3+s4+s5+s6; t5=s5*1.5*1.1; t6=s6*1.5*1.1; tt=t3a+t3+t4+t5+t6
 r=(10*p["r7i.8xlarge"]+4*p["f2.6xlarge"]+8*p["f2.12xlarge"]+320*p["m7i.4xlarge"]+25*p["f2.48xlarge"]+45*p["f2.6xlarge"]+29)*k
 printf "3a,%.2f,%.2f\n3,%.2f,%.2f\n4,%.2f,%.2f\n5,%.2f,%.2f\n6,%.2f,%.2f\n",s3a,t3a,s3,t3,s4,t4,s5,t5,s6,t6
 printf "totale_stimato_eur,%.2f\nriserva_catene_eur,%.2f\ntetto_totale_eur,%.2f\n",ts,r,tt+15.51+r
 e=ts/1.22; for(i=1;i<=3;i++){c=(i==1?100:(i==2?200:1200)); x=e-c/1.0855; if(x<0)x=0; printf "crediti_%d,%.2f\n",c,x+(ts-e)}
}' "$(dirname "$0")/../dati/listino-14-12/prezzi_price_list_api.csv"
