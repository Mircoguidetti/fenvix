# Secondo modo: stessi conti in awk, tariffe scritte come prezzo per secondo o per ora a mano.
BEGIN {
  g=4
  n[1]="E2B"; t[1]=0.0162
  n[2]="Vercel"; t[2]=0.0212
  n[3]="Cloudflare"; t[3]=0.009
  n[4]="Modal"; t[4]=0.024
  n[5]="Sprites"; t[5]=0.021875
  n[6]="Blaxel"; t[6]=41.4/1000        # 0.0000115*3600 fatto a mano = 0.0414
  n[7]="GitHub"; t[7]=10.8/1000        # 0.000003*3600 = 0.0108
  for(i=1;i<=7;i++){ s=t[i]*g*60*60; o=s/3600; printf "%-12s 4GiB/ora %.4f  15%% %.4f  26%% %.4f  1000x730h 26%% %.0f\n", n[i], o, o*15/100, o*26/100, o*26/100*730000 }
  c=0.128/60*2*0.1*5; m=0.0212/60*4*5; printf "Vercel quota memoria %.1f%%\n", 100*m/(m+c)
  printf "E2B 4GiB pausa+ripresa %d s\n", 4*4+1
  printf "Google risparmio nodi %.1f%%\n", 100*(1-9/16)
}
