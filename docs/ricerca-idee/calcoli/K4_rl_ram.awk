# Secondo modo, scritto da capo: rifaccio la quota memoria di Sandman dai dati grezzi (K4024 App. B)
# sandbox-ore per GPU-ora 3,30-3,75; 8 GiB per sandbox; c5d.24xlarge 4,752 $/h per 192 GiB (tutto il nodo
# attribuito alla memoria, come fanno gli autori nella variante "allocato per memoria"); B200 160,645/8 $/h.
BEGIN {
  gpu = 160.645/8; gib_h = 4.752/192;
  for (i = 0; i < 2; i++) { sb = (i == 0) ? 3.30 : 3.75;
    q = sb*8*gib_h/gpu;
    printf "sandbox-ore/GPU-ora %.2f -> memoria = %.2f%% del costo GPU; recupero in attesa 74%%-91%%: %.2f%%-%.2f%%\n", sb, 100*q, 100*q*0.74, 100*q*0.91 }
  # Caso centrale metodo B rifatto: 4 sandbox/GPU, 8 GiB, 0,0125 $/GiB-h (Prime), B200 e H200
  printf "B centrale B200: %.2f%%  H200: %.2f%%\n", 100*4*8*0.0125/gpu, 100*4*8*0.0125/3.99
}
