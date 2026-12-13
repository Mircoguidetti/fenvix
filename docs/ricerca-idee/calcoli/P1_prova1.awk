# P1 - secondo modo (awk) per gli stessi numeri di P1_prova1.py, scritto da capo.
# Uso: awk -f P1_prova1.awk
function c(t, tetto, h,   x) { if (t < 0) return tetto; x = t*h; if (tetto > 0 && x > tetto) x = tetto; return x }
BEGIN {
  n = split("Hetzner_AX41;0.0945;59|Hetzner_Auction;-1;86.70|Scaleway_EM;0.077;0|Vultr_BM;0.275;185|Cherry_5315Y;0.298;174.33|pNAP_s1_128GB;0.24;0|pNAP_s4_128GB;0.57;0|pNAP_d2_512GB;1.10;0|pNAP_d3_1TB;2.24;0|OVH_Small_AUD;0.78;0|OVH_Medium_AUD;1.33;0|OVH_Large_AUD;2.26;0|AWS_i4i_OD;10.982;0|AWS_i4i_spot;2.831;0", R, "|")
  print "(A) costo 72h 120h 168h"
  for (i = 1; i <= n; i++) { split(R[i], f, ";"); printf "%-16s %9.2f %9.2f %9.2f\n", f[1], c(f[2]+0,f[3]+0,72), c(f[2]+0,f[3]+0,120), c(f[2]+0,f[3]+0,168) }
  print "(B) densita' = 1/(1-liberata)"
  m = split("VMware_1:1;0.50|DAOS_auto_min;0.2473|DAOS_auto_max;0.2510|DAOS_prcl;0.3710|TMO_min;0.20|TMO_max;0.32|TMO_app_max;0.19", M, "|")
  for (i = 1; i <= m; i++) { split(M[i], f, ";"); d[f[1]] = 1/(1-f[2]); printf "%-14s %.2fx\n", f[1], d[f[1]] }
  printf "gap VMware-DAOS_prcl %.2fx ; gap VMware-DAOS_auto_max %.2fx\n", d["VMware_1:1"]-d["DAOS_prcl"], d["VMware_1:1"]-d["DAOS_auto_max"]
  print "(C) rapporti prezzo"
  printf "ScaleSwap %.1fx\n", 4.22/0.16
  printf "Hetzner DDR5/NVMe1TB %.1fx DDR5/NVMeDC %.1fx DDR4/NVMeDC %.1fx\n", (119/64)/(38/1000), (119/64)/(153/3840), (64/64)/(153/3840)
  print "(D) VMware"
  printf "CPU +%.1f punti +%.1f%% ; vMotion %.2fx\n", 74-63.5, 100*(74-63.5)/63.5, 82/23.5
  print "(E) scritture"
  split("0.96 1.92 3.84", T, " ")
  for (i = 1; i <= 3; i++) printf "%.2f TB 3 DWPD: %.2f TB/g %.0f MB/s\n", T[i], 3*T[i], 3*T[i]*1e6/86400
  printf "TMO 1 MB/s = %.1f GB/g\n", 86400/1000
}
