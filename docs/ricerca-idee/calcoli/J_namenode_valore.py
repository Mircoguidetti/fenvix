# Cosa si conta: quanto vale in dollari la RAM che la JVM modificata libererebbe sulla NameNode
# piu' grande pubblicata (LinkedIn: heap 380 GB, 1,1 miliardi di oggetti [J15]).
# Modo 1: heap x quota liberabile misurata nel caso Yahoo (21,3% della RSS, lab/exp2b) -- usata come quota dell'heap.
# Prezzi del GB netti del costo NVMe da W1_valore_gb_v2 (acquisto 19,8-43,2 $/GB una tantum; noleggio 24,5-36,3 $/GB-anno).
heap_gb = 380.0
quota = 0.213
gb_liberi = heap_gb * quota
acq = (19.8, 43.2); nol = (24.5, 36.3)
nn = 2  # NameNode attiva + standby (HA)
print(f"GB liberati per NameNode: {gb_liberi:.1f}")
print(f"Acquisto, una tantum, coppia HA: {gb_liberi*acq[0]*nn:,.0f} - {gb_liberi*acq[1]*nn:,.0f} $")
print(f"Noleggio, all'anno, coppia HA: {gb_liberi*nol[0]*nn:,.0f} - {gb_liberi*nol[1]*nn:,.0f} $")
print(f"Nostra quota 30% (noleggio, anno): {0.3*gb_liberi*nol[0]*nn:,.0f} - {0.3*gb_liberi*nol[1]*nn:,.0f} $")
