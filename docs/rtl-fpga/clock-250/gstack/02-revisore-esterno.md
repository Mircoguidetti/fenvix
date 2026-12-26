# Revisore esterno del piano (altre istanze di Claude, solo i file e la domanda), 26/12/2026

| Giro | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- |
| 1 | 0 | 2 | 1 | 1 | non pulito |
| 2 | 0 | 1 | 3 | 1 | non pulito |

**Giro 1.** Alti: il traguardo della parte B non diceva con quale filo e non si poteva misurare a 324 core; la prova "a 5 stadi" lasciava programmi figli a 4. Medio: mancavano i file che cercano righe esatte. Basso: la regola del nodo sulla porta y. Corretti nel piano (§2 e §3).
**Giro 2.** Alto: 306 core sono 18 colonne × 17 righe, non 17 × 18 (`multi-fpga/github/lr10.sh:16`; il caricatore rifiuta la griglia girata). Medi: la copia del lotto letta un ciclo prima sbaglia con due passi di fila dello stesso lotto; nessuna prova con DT = 2 e più di 16 core; mancava un percorso lento (memoria del core, 235,4 MHz). Basso: i 2.022 casi non sono tutti a 14 stadi. Corretti nel piano, in `forms.py` e in `space_large.py`.
Provato e trovato giusto dal revisore: +2 cicli sulle righe (94 casi) e sui crediti (28 casi), un credito ogni due cicli, il reset, il nodo, i conti dei guasti.
