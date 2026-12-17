# Secondo modo per fisher.py: somma su tutte le tabelle 2x2 con gli stessi margini, coefficienti binomiali con log-gamma
# Uso: awk -f fisher.awk
function lc(n,k){ return lgam(n+1)-lgam(k+1)-lgam(n-k+1) }
function lgam(x,  s,i){ s=0; for(i=2;i<x;i++) s+=log(i); return s }   # log((x-1)!) per x intero
BEGIN { a=11;b=2;c=34;d=14; n=a+b+c+d; r1=a+b; c1=a+c
  p0=exp(lc(r1,a)+lc(n-r1,c1-a)-lc(n,c1)); t=0
  for(x=0;x<=r1;x++){ if(c1-x<0||c1-x>n-r1) continue; px=exp(lc(r1,x)+lc(n-r1,c1-x)-lc(n,c1)); if(px<=p0*(1+1e-9)) t+=px }
  printf "13 contro nuove: 11/13 contro 34/48, p = %.3f\n", t }
