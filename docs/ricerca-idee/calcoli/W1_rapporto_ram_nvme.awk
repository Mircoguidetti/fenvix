# W1 giro 2 - secondo modo per W1_rapporto_ram_nvme.py: invece dei moltiplicatori, si sommano i LOGARITMI
# delle variazioni (variazione composta = exp(somma log)), e per VDURA si concatenano le variazioni trimestre su
# trimestre invece di dividere per il 3Q25. Stessi dati di partenza (fonti nel .py).
BEGIN {
  # TrendForce DRAM e NAND 2Q..4Q26 (estremi bassi e alti)
  split("0.58 0.13 0.10", dl, " "); split("0.63 0.18 0.15", dh, " ")
  split("0.70 0.10 0.08", nl, " "); split("0.75 0.15 0.13", nh, " ")
  for (i = 1; i <= 3; i++) { sdl += log(1+dl[i]); sdh += log(1+dh[i]); snl += log(1+nl[i]); snh += log(1+nh[i]) }
  printf "TrendForce DRAM x%.2f..x%.2f, NAND (4Q rivisto) x%.2f..x%.2f, DRAM/NAND %.2f..%.2f\n", exp(sdl), exp(sdh), exp(snl), exp(snh), exp(sdl-snh), exp(sdh-snl)
  # VDURA: catena trimestre su trimestre
  split("3460 7765 17500 18900 22600", p, " "); c = 1
  for (i = 2; i <= 5; i++) { c *= p[i]/p[i-1]; printf "VDURA trimestre %d: x%.2f sul 3Q25\n", i, c }
  # OVH: confronto in logaritmi
  printf "OVH RAM/SSD indice: %.2f ; RAM/NVMe testo: %.2f\n", exp(log(6.04)-log(3.23)), exp(log(6.04)-log(7))
  # Catena da OVH x6,04 (giugno) a settembre e inizio 2027
  printf "OVH settembre x%.1f..x%.1f ; inizio 2027 x%.1f..x%.1f\n", exp(log(6.04)+log(1.13)), exp(log(6.04)+log(1.18)), exp(log(6.04)+log(1.13)+log(1.10)+log(1.03)), exp(log(6.04)+log(1.18)+log(1.15)+log(1.08))
}
