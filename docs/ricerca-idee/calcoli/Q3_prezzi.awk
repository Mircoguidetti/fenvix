# Q3 - secondo modo indipendente di Q3_prezzi.py: dati riscritti a mano, formule riordinate
# (sconto = (normale-elastico)/normale; MB/s da DWPD x capacita'; M-C partendo dal valore per GB-mese).
BEGIN {
  print "== A) sconto"
  n=split("AWS:0.0832:0.096 Azure:0.0832:0.096 GCP:0.067:0.0971 netcup:8.26:12.93", r, " ")
  for (i=1;i<=n;i++) { split(r[i],x,":"); printf "%-8s sconto %5.1f%%\n", x[1], 100*(x[3]-x[2])/x[3] }
  printf "VirMach $/GB-mese: %.3f %.3f %.3f\n", 34/48, 40/64, 52/96
  print "== B) budget scrittura (DWPD x TB esposti)"
  n=split("RI7500PRO:3.84:1 MU7500MAX:3.2:3 P5520:7.68:1 P5620:6.4:3", d, " ")
  for (i=1;i<=n;i++) { split(d[i],x,":"); printf "%-10s %6.1f MB/s continui, TBW 5 anni %6.0f\n", x[1], x[2]*x[3]*1e6/86400, x[2]*x[3]*1825 }
  printf "GBP/TB scritto: P5520 %.3f  P5620 %.3f\n", 5256.22/(7.68*1825), 4388/(6.4*3*1825)
  printf "sovrapprezzo MU/TB: Solidigm %.1f%%  Kioxia %.1f%%\n", 100*((4388*7.68)/(5256.22*6.4)-1), 100*((3347.12*3.84)/(3513.29*3.2)-1)
  split("1 10 50", s, " ")
  for (i=1;i<=3;i++) { mb=s[i]; frac_ri=mb/(3.84*1e6/86400); frac_mu=mb/(3.2*3*1e6/86400)
    printf "%3d MB/s: %6.1f%% RI, %5.1f%% MU; usura/anno RI %4.0f MU %4.0f GBP\n", mb, 100*frac_ri, 100*frac_mu,
      mb*86400*365/1e6*5256.22/(7.68*1825), mb*86400*365/1e6*4388/(6.4*3*1825) }
  print "== C) software per host"
  printf "Proxmox %d-%d EUR; Datadog %d $; Tuxis %d EUR; Turbonomic %d $; VCF %d $; MEXT %d $\n", 2*120, 2*1100, 12*15, 12*45, 100*18.8*12, 64*350, 171*3.99
  print "== D) modelli (valore per GB-mese -> annuo)"
  n=split("Contabo:690 OVH:1462 Hetzner:2548 netcup:3435 DO:9320", v, " ")
  for (i=1;i<=n;i++) { split(v[i],x,":"); g=x[2]/12/171
    printf "%-8s %.2f EUR/GB-mese  M-C %5.0f  M-A %%valore %5.1f  M-B %%valore %5.1f  pilot %5.0f\n", x[1], g, g*171*12*0.25, 100*360/(g*171*12), 100*0.25/g, 10*0.25*0.25*g*171*12 }
  print "host per 1 milione EUR/anno: Contabo " int(1e6/(690/4)+0.5) "  DO " int(1e6/(9320/4)+0.5)
}
