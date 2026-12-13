# M2 - secondo modo (awk) per i numeri di M2_concorrenti.py. Formule riscritte: rapporto invece di perdita,
# moltiplicazioni per righe di tabella. Uso: awk -f M2_concorrenti.awk
BEGIN {
  # A, B: perdita = 1 - nuovo/base
  n = split("VMW_ModeB_1nodo:8.6:8.3,VMW_vSAN_ModeB:7.5:6.9,Lenovo_8GB:8.9:8.7,Lenovo_6GB:8.8:7.9", r, ",")
  for (i = 1; i <= n; i++) { split(r[i], f, ":"); printf "%s perdita %.1f%%\n", f[1], 100 * (1 - f[3] / f[2]) }
  # C: x = (nuovo/base) * (1/frazione)
  n = split("mixed50:3.921:3.910:2,mixed25:3.337:3.910:4,mtpillow50:15.94:17.78:2,mtpillow25:15.72:17.78:4", c, ",")
  for (i = 1; i <= n; i++) { split(c[i], f, ":"); printf "%s %.1f%% -> %.2fx\n", f[1], 100 * f[2] / f[3], f[2] / f[3] * f[4] }
  printf "brief EDA %.2fx\n", 0.87 * 2
  # D: dimensionamento MEXT su host da 512 GB
  m = 512 / 5; printf "MEXT default %.1f GB, NVMe min %.1f GB, consigliato %.1f GB\n", m, m * 7 / 4, m * 2
  ospiti = int(512 / 64); printf "ospiti da 64 GB %d, core al motore AI %d = %.1f%% di 128 core\n", ospiti, ospiti, ospiti * 100 / 128
  # E: WWT
  a = 40 * 2048; b = 41 * 1024; printf "WWT tutto DRAM %d, misto %d, differenza %d\n", a, b, a - b
  # F, G
  printf "Enfabrica %d M$; XCENA prima della B %d M$; Majestic %.1f volte\n", 115 + 125 + 50, 185 - 135, 600 / 100
  printf "RFE freddo %.0f%%; Optane DRAM %.0f%%; Return Infinity RAM %.0f%%\n", 100 * 4 / (4 + 1), 100 * 512 / 2048, 100 * 0.5
}
