# Secondo modo: indipendente dal primo nei prezzi e nel peso per oggetto, NON nella misura dei byte freddi
# (il 21,3% del modo 1 e' la stessa misura di byte freddi divisa per la RSS).
# Quantita': byte freddi liberabili PER OGGETTO del catalogo, misurati da noi sulla NameNode (lab/exp2b-namenode-20,
# ramo memo-e-laboratorio, caso Yahoo 8M file): 1.121.310.856 byte freddi (README r.114) su 8.000.000 file +
# 12.000.000 blocchi (README r.107) + ~84.000 cartelle (IPOTESI: il doppio delle 42.021 del caso 4M, r.16).
# Non usa l'heap di LinkedIn (380 GB); la quota fredda e' la stessa del modo 1 (stessa misura).
# Oggetti: LinkedIn conta cartelle, file e blocchi come "oggetti" (J15 r.28). Nodi: come nel modo 1 (struttura del
# cluster, IPOTESI sugli observer): primario 1,6e9 oggetti x 3 nodi; satellite "della stessa dimensione" del
# NameNode primario (J15 r.66) = 1,1e9 oggetti x 3 nodi.
# Prezzi: listino AWS (W1_valore_gb_v2.out r.32-36, metodo C, lordi del costo NVMe): on-demand 2,74-2,87 $/GiB-mese,
# riservata 3 anni 1,23-1,32 $/GiB-mese.
BEGIN {
  per_ogg = 1121310856 / (8000000 + 12000000 + 84000)
  ogg = 1.6e9 * 3 + 1.1e9 * 3
  gib = ogg * per_ogg / 1073741824
  printf "Byte liberabili per oggetto: %.1f; oggetti contati: %.2e; GiB liberabili: %.0f\n", per_ogg, ogg, gib
  printf "AWS on-demand, all'anno: %.0f - %.0f $\n", gib*2.74*12, gib*2.87*12
  printf "AWS riservata 3 anni, all'anno: %.0f - %.0f $\n", gib*1.23*12, gib*1.32*12
  printf "Nostra quota 30%%, intervallo totale: %.0f - %.0f $/anno\n", 0.3*gib*1.23*12, 0.3*gib*2.87*12
  printf "Con la quota fredda raddoppiata, nostra quota massima: %.0f $/anno\n", 2*0.3*gib*2.87*12
}
