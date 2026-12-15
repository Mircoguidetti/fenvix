#!/bin/sh
# Secondo modo: stesso conto in awk, a partire dall'IVA invece che dall'imponibile.
awk 'BEGIN{c=1548.48; iva=c*0.22/1.22; imp=c-iva; usd=imp*1.0855; cr=1200;
 cov=(cr<usd)?cr:usd; r=(usd-cov)/1.0855+iva;
 printf "imponibile %.2f EUR = %.2f USD; IVA %.2f EUR\ncrediti %.2f USD, coperti %.2f USD\nda pagare con i crediti: %.2f EUR (di cui IVA %.2f)\n",imp,usd,iva,cr,cov,r,iva}'
