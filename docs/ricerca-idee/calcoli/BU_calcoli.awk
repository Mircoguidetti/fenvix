# Secondo modo, indipendente: conti per rapporto di quote e per costo al minuto per vCPU.
BEGIN {
  arr = 50000000
  # §1: prima la quota di Blacksmith per punto percentuale di adozione, poi per ogni piattaforma
  per_punto_org = arr / 47; per_punto_dev = arr / 38.1
  printf "§1 ADO %.1f/%.1f M$  Bitbucket %.1f/%.1f M$  Jenkins %.1f/%.1f M$ (org/dev)\n", \
    15*per_punto_org/1e6, 11.7*per_punto_dev/1e6, 6*per_punto_org/1e6, 4.2*per_punto_dev/1e6, 28*per_punto_org/1e6, 37*per_punto_dev/1e6
  # §2: costo per minuto-core del job Microsoft (2 core) contro Blacksmith (0,002 $ per vCPU-min)
  printf "§2 MS 8h: %.5f $/core-min, 24h: %.5f $/core-min; Blacksmith 0.00200 $/vCPU-min\n", 40/(10560*2), 40/(43200*2)
  printf "   soglia slot: %.0f min/mese; caso BU006: %.0f $/anno\n", 25/0.004, (20-1)*40*12
  # §3: pareggio come minuti-vCPU da vendere per coprire la macchina
  costo = (259*24 + 129) / 24 * 1.0820
  vcpu_min_mese = 32 * 43200
  printf "§3 costo %.1f $/mese; pareggio %.1f%% (minuti-vCPU venduti a 0,002 $)\n", costo, 100*costo/(vcpu_min_mese*0.002)
}
