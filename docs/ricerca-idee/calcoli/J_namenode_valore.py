# Cosa si conta: valore in $ della RAM che la JVM modificata libererebbe su TUTTE le NameNode del cluster Hadoop
# piu' grande pubblicato (LinkedIn, fine 2020) [J15]. Caso generoso, per vedere il massimo.
# Dati: NameNode piu' grande = heap 380 GB per 1,1e9 oggetti (J15 r.42); cluster = 3 volumi, 1,6e9 oggetti in tutto
# (J15 r.28); ogni volume con attiva + standby + 1 observer (IPOTESI: J15 non dice quanti observer); un cluster satellite
# con NameNode "della stessa dimensione" del primario (J15 r.66), anch'esso con 3 nodi (IPOTESI).
# Quota liberabile: 21,3% (caso Yahoo, lab/exp2b, ramo memo-e-laboratorio), applicata all'heap (approssimazione).
# Prezzi (modo 1): noleggio Hetzner 24,5-36,3 $/GB-anno; acquisto 19,8-43,2 $/GB una tantum (W1_valore_gb_v2.out, ramo festive).
heap_per_oggetto = 380.0 / 1.1e9            # GB per oggetto
heap_primario = 1.6e9 * heap_per_oggetto     # GB, somma dei 3 volumi, un nodo per volume
nodi_per_volume = 3
heap_tot = heap_primario * nodi_per_volume + 380.0 * nodi_per_volume
gb = heap_tot * 0.213
print(f"Heap totale NameNode (tutti i nodi): {heap_tot:,.0f} GB; GB liberabili: {gb:,.0f}")
print(f"Acquisto, una tantum: {gb*19.8:,.0f} - {gb*43.2:,.0f} $")
print(f"Noleggio, all'anno: {gb*24.5:,.0f} - {gb*36.3:,.0f} $ ; nostra quota 30%: {0.3*gb*24.5:,.0f} - {0.3*gb*36.3:,.0f} $")
print(f"Con la quota fredda raddoppiata, nostra quota massima: {2*0.3*gb*36.3:,.0f} $")
