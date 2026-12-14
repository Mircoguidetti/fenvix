# Z6 - rifacimento indipendente in awk dei calcoli di Z6_calcoli.py (stessi dati, altro modo di contare).
# Le date diventano giorni giuliani a mano, i mesi = giorni/30.4375.
function jd(y,m,d,  a,yy,mm){ a=int((14-m)/12); yy=y+4800-a; mm=m+12*a-3;
  return d+int((153*mm+2)/5)+365*yy+int(yy/4)-int(yy/100)+int(yy/400)-32045 }
function mesi(y1,m1,d1,y2,m2,d2){ return (jd(y2,m2,d2)-jd(y1,m1,d1))/30.4375 }
BEGIN{
  printf "§1 somma = %d M$; Modal maggio > %d M$\n", 120+100+300, 300/3
  printf "§2 x%.1f in %.1f mesi; x%.1f in %.1f mesi\n", 120/8.5, mesi(2025,10,31,2026,10,31), 120/16, mesi(2025,12,31,2026,10,31)
  printf "§3 Daytona rilancio->100M: %.1f mesi; nascita->100M: %.1f mesi; CVE: 1 ogni %d mesi\n", mesi(2025,4,17,2026,10,10), mesi(2023,9,1,2026,10,10), 24/4
  lo=0; hi=0; n=split("5 1.25 6 1.40",v," ")
  lo=189000*v[2]*v[1]; hi=189000*v[4]*v[3]
  h=0.000014*3600 + 2*0.0000045*3600
  printf "§4 in casa %.2f-%.2f M$/anno; sandbox %.4f $/h; %d-%d sandbox sempre accese; Lovable -%.1f%%\n", lo/1e6, hi/1e6, h, int(lo/h/8760+0.5), int(hi/h/8760+0.5), (15000-700)/15000*100
  printf "§5 x%.2f Northflank; Modal x%.2f; Sprites x%.2f\n", 0.0504/0.01667, 0.1419/2/0.0504, 0.03825/0.0504
  printf "§6 Europa 2027 > %.1f G$; E2B+13%% = %.4f (x%.2f Northflank)\n", 6.9*3, 0.0504*1.13, 0.0504*1.13/0.01667
  printf "§7 264h/8h = x%d; 264h/24h = x%d; 264h/1h = x%d\n", 264/8, 264/24, 264/1
}
