# W1: stessi conti rifatti in un secondo modo (awk), partendo dalle ore e dai totali annui.
BEGIN {
  ore_anno = 8760
  # 1) prezzi per vCPU: annuo / 12
  printf "1) Granulate %.2f $/vCPU/mese (432000/50000)\n", 432000/50000
  printf "   Azul Prime %.2f $/vCPU/mese (0,075/2 * 8760 / 12)\n", 0.075/2*ore_anno/12
  printf "   Pepperdata %.2f $/vCPU/mese (0,02 * 8760 / 12)\n", 0.02*ore_anno/12
  # 2) Spot
  printf "2) Spot: da %d a %d M$\n", 70, 70+49
  # 3) OVH: prima la quota totale (prodotto dei fattori), poi per i ricavi
  fb = 0.40*0.50*0.15*0.20; fa = 0.70*0.80*0.30*0.30
  printf "3) OVH quota sui ricavi Public Cloud: %.4f-%.4f -> %.2f-%.2f M EUR/anno\n", fb, fa, 255.1*fb, 255.1*fa
  # 4) cluster esempio: vCPU-ore all'anno x prezzo orario
  v = 3200
  printf "4) Pepperdata %.0f k$/anno; Azul %.0f k$/anno; Granulate %.0f k$/anno\n", v*ore_anno*0.02/1000, v*ore_anno*0.075/2/1000, v*432000/50000*12/1000
}
