# UE3 - stessi conti di UE3_fse_mercato.py, rifatti in awk partendo dai dati grezzi (secondo modo indipendente).
# Uso: awk -f UE3_fse_mercato.awk
BEGIN {
  # A) ambulatori e laboratori: totale e quota privati accreditati (OASI 2024 tab. 4.7)
  split("Italia Lazio Campania Puglia", r, " ")
  n["Italia"]=9085; q["Italia"]=59; n["Lazio"]=776; q["Lazio"]=72; n["Campania"]=1471; q["Campania"]=83; n["Puglia"]=776; q["Puglia"]=55
  for (i=1;i<=4;i++){ k=r[i]; p[k]=int(n[k]*q[k]/100+0.5); printf "A %s %d\n", k, p[k] }
  t = p["Lazio"]+p["Campania"]+p["Puglia"]; printf "A tre_regioni %d\n", t
  # B) contributi lordi ATS Brescia -> netti, min/max/media
  split("18300 24400 12200 4880 9760 9760 9760", c, " ")
  min=1e12; max=0; s=0; lordo=0
  for (i=1;i<=7;i++){ v=c[i]/1.22; lordo+=c[i]; s+=v; if(v<min)min=v; if(v>max)max=v }
  printf "B netto min %.0f max %.0f media %.0f lordo_tot %d\n", min, max, s/7, lordo
  # C) una tantum
  printf "C Italia %.1f..%.1f Meuro\n", p["Italia"]*min/1e6, p["Italia"]*max/1e6
  printf "C tre_regioni %.1f..%.1f Meuro\n", t*min/1e6, t*max/1e6
  # D) fondi
  printf "D totale %.0f  quota_impegnata_lombardia %.1f%%\n", 5000000+5172287.27, 1175916.18/5000000*100
  printf "E %d %d\n", 45*12, 99*12
}
