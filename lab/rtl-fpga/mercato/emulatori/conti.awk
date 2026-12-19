# Secondo modo per conti.py (stessi ingressi, scritti di nuovo; uscita confrontata con diff)
BEGIN {
  print "# 1. Costo della sola capacita' di un emulatore da 1 miliardo di porte (STIMATO)"
  p = 1e9
  n[1]="ZeBu (ACL)"; l[1]=0.0025; h[1]=0.01
  n[2]="Veloce (ACL)"; l[2]=0.005; h[2]=0.02
  n[3]="Palladium (ACL)"; l[3]=0.02; h[3]=0.05
  n[4]="emulatore (Hogan 2013)"; l[4]=0.01; h[4]=0.05
  for (i=1;i<=4;i++) printf "%s: %.1f-%.1f M$\n", n[i], p*l[i]/1e6, p*h[i]/1e6
  printf "emulatore (Rizzatti, GSA 2023): sotto %.1f M$\n", p*0.01/1e6
  print "# 2. Costo per ora del solo software/manutenzione (SemiAnalysis: 2-5 M$/anno per sistema, RIPORTATO)"
  oa = 8760
  split("2 3 5", m, " ")
  for (i=1;i<=3;i++) printf "%d M$/anno / %d h = %.0f $/h (acceso 24 h su 24)\n", m[i], oa, m[i]*1e6/oa
  printf "rapporto con f2.48xlarge 15.84 $/h: %.1f-%.1f volte\n", 2e6/oa/15.84, 5e6/oa/15.84
  print "# 3. Accelerazione UVM misurata da Mentor (DVCon, tab. I, DICHIARATO): ricalcolo ore*3600/secondi"
  k=0
  t[++k]="Application Processor|151|3060|177"; t[++k]="Network Switch|16.5|240|245"
  t[++k]="Graphics Sub-System|86.5|635|491"; t[++k]="Mobile Display Processor|5|46|399"
  t[++k]="Memory Controller|5|308|60"; t[++k]="Face Recognition Engine|0.5|6.58|128"
  t[++k]="Wireless Multi-Media Sub-System|53|658|288"; t[++k]="Raid Engine Controller I|13|174|268"
  t[++k]="Raid Engine Controller II|15.5|327|171"
  for (i=1;i<=k;i++) { split(t[i], c, "|"); r[i]=c[2]*3600/c[3]; printf "%s: %.1fx (dichiarato %dx)\n", c[1], r[i], c[4] }
  # ordinamento semplice
  for (i=1;i<=k;i++) for (j=i+1;j<=k;j++) if (r[j]<r[i]) { x=r[i]; r[i]=r[j]; r[j]=x }
  printf "minimo %.1fx, mediana %.1fx, massimo %.1fx\n", r[1], r[int(k/2)+1], r[k]
  print "# 4. Amdahl: banco sulla CPU = frazione f del tempo di simulazione, chip infinitamente veloce"
  printf "f = 0.20: accelerazione massima %.0fx\n", 1/0.2
  printf "f = 0.10: accelerazione massima %.0fx\n", 1/0.1
  split("60 177 491", a, " ")
  for (i=1;i<=3;i++) printf "per %dx serve f <= %.2f%% del tempo di simulazione originale\n", a[i], 100/a[i]
  print "# 5. Etched (DICHIARATO da Synopsys): 16 ZeBu, 40 sviluppatori, 48 server (16 esecuzione, 32 costruzione)"
  printf "sviluppatori per emulatore: %.1f; server di costruzione per emulatore: %.0f\n", 40/16, 32/16
  print "# 6. Metrics 2018: 0,04 $/min per lavoro (RIPORTATO da un utente anonimo che lo valutava, deepchip ESNUG 580)"
  printf "%.2f $/h per lavoro\n", 0.04*60
}
