# Secondo modo: al mese, poi all'anno.
BEGIN{
 n=split("549 2340 4200",a," "); blo=150*50/12; bhi=495*50/12
 for(i=1;i<=n;i++) printf "A GitHub %d $/anno -> B/A %.1f-%.1f\n", a[i], blo*12/a[i], bhi*12/a[i]
 printf "B %d-%d $/anno\n", blo*12, bhi*12
 printf "intervallo intero %.1f-%.1f\n", blo*12/a[3], bhi*12/a[1]
 printf "clienti per 1M: A GitHub %d-%d, B %d-%d\n", int(1e6/a[3]+0.5), int(1e6/a[1]+0.5), int(1e6/(bhi*12)+0.5), int(1e6/(blo*12)+0.5)
}
BEGIN{ split("549 2340 4200",c," "); printf "B 20 host %d-%d $/anno\n", 20*150, 20*495; for(i=1;i<=3;i++) printf "  20 host vs %d: %.2f-%.2f\n", c[i], 3000/c[i], 9900/c[i] }
