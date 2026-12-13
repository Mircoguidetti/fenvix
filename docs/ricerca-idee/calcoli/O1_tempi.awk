# O1 - stesso calcolo di O1_tempi.py, secondo modo: giorni giuliani calcolati a mano (formula di Fliegel-Van Flandern), niente librerie di date.
function jd(y,m,d,  a){ a=int((14-m)/12); y=y+4800-a; m=m+12*a-3; return d+int((153*m+2)/5)+365*y+int(y/4)-int(y/100)+int(y/400)-32045 }
function gg(s1,s2,  a,b){ split(s1,a,"-"); split(s2,b,"-"); return jd(b[1]+0,b[2]+0,b[3]+0)-jd(a[1]+0,a[2]+0,a[3]+0) }
function fromjd(j,  a,b,c,d,e,m,D,M,Y){ a=j+32044; b=int((4*a+3)/146097); c=a-int(146097*b/4); d=int((4*c+3)/1461); e=c-int(1461*d/4); m=int((5*e+2)/153); D=e-int((153*m+2)/5)+1; M=m+3-12*int(m/10); Y=100*b+d-4800+int(m/10); return sprintf("%04d-%02d-%02d",Y,M,D) }
function add(s,n,  a){ split(s,a,"-"); return fromjd(jd(a[1]+0,a[2]+0,a[3]+0)+n) }
BEGIN{
 oggi="2026-12-13"
 print "A) durate (giorni)"
 print "  RFE-8136:", gg("2025-09-09",oggi)
 print "  swap tiers v1->v12:", gg("2025-11-09","2026-12-02")
 print "  talk->oggi senza patch:", gg("2026-11-12",oggi)
 print "  VIRTSTRAT-440:", gg("2024-09-30","2026-02-27")
 print "  VIRTSTRAT-492:", gg("2025-06-25","2026-07-03")
 r1=gg("2026-04-21","2026-05-21"); r2=gg("2026-08-11","2026-11-25")
 print "B) ritardo QEMU->PVE:", r1, r2
 print "C) QEMU 11.0->11.1:", gg("2026-04-21","2026-08-11")
 n=split("2026-02-12 2026-06-16 2026-11-03 2027-02-25 2027-06-08",c," "); s=0
 for(i=2;i<=n;i++){ p=gg(c[i-1],c[i]); s+=p; print "  CNV passo", p }
 m=s/(n-1); printf "  media %.1f\n", m
 mr=int(m+0.5); d53=add(c[n],mr); print "  CNV 5.3 ~", d53, " 5.4 ~", add(d53,mr)
 print "D) scenari"
 o=add("2027-04-21",r1); printf "  ottimista %s  mesi %.1f\n", o, gg(oggi,o)/30.4375
 ce=add("2027-08-11",r2); printf "  centrale %s  mesi %.1f\n", ce, gg(oggi,ce)/30.4375
 l=add("2027-12-15",r2+182); printf "  lento %s  mesi %.1f\n", l, gg(oggi,l)/30.4375
}
