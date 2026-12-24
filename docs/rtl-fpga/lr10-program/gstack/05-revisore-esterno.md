# Revisore esterno su codice e risultati, giro 2 (24/12/2026)

Un'altra istanza di Claude, nuova: solo i file, il lavoro da chiudere e la domanda. Riassunto, non il suo testo. Ha letto anche il codice corretto dopo i due passaggi di gstack.

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 4 bassi, tutti nel testo.

| Voto | Rilievo | Correzione |
| --- | --- | --- |
| MEDIO 1 | "le parti ferme le copre la prova da stati a caso": quella prova è su un altro programma compilato (172.138 registri e 20 uscite, qui 172.243 e 43) | scritto in "NON verificato", nel §3 e nel piano |
| BASSO 2 | il convertitore toglie 82 registri del 3x3 (ne ha guardati 74: fermi) | scritto |
| BASSO 3 | "un solo passaggio" non è vero: il log dice due passi e un seme | corretto |
| BASSO 4 | 7,2 GB è solo il passo di Verilator, non la compilazione C++ | corretto |
| BASSO 5 | 65 minuti senza i caricamenti, 72 con; velocità massima 146 e non 145 | corretto |

**Rifatto con programmi suoi:** tutti i 451.521 cicli di `mt-mm_32` su lr10 (0 differenze, 40 segnali, 19 si muovono), `mt-mm_2` su lr10, `mt-mm_4` e `mt-mm_32` sul 3x3 (0 differenze); la memoria finale; le 18 impronte. Ha provato i codici di uscita di tutti gli script con casi rotti: nessun verde falso.

**Non rifatto da lui:** Verilator, conversione e compilazione di lr10.
