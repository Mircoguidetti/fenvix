# Modo 2 (dati diversi): RAM minima del catalogo stimata dagli oggetti, non dall'heap configurato.
# 1,1e9 oggetti x ~150 byte per oggetto [W1044/W1045, regola Cloudera] = byte vivi; x 21,3% liberabile.
BEGIN {
  vivi_gb = 1.1e9 * 150 / 1e9
  gb = vivi_gb * 0.213
  printf "GB vivi stimati: %.1f; GB liberati: %.1f\n", vivi_gb, gb
  printf "Acquisto, una tantum, coppia HA: %.0f - %.0f $\n", gb*19.8*2, gb*43.2*2
  printf "Noleggio, all'anno, coppia HA: %.0f - %.0f $\n", gb*24.5*2, gb*36.3*2
  printf "Nostra quota 30%% (noleggio, anno): %.0f - %.0f $\n", 0.3*gb*24.5*2, 0.3*gb*36.3*2
}
