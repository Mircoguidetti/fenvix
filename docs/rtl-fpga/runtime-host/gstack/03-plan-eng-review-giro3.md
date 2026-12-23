# gstack `plan-eng-review` sul piano, giro 3 (23/12/2026)

**0 critici / 0 alti / 3 medi / 3 bassi. PULITO.** Eseguita da un'altra istanza di Claude, sul commit 2d54067b, con un prototipo in Python delle regole di §3. Rapporto accorciato da Claude: i rilievi ci sono tutti.

| | Rilievo | Prova | Esito |
| --- | --- | --- | --- |
| M1 | "l'errore lo dà la corsa dopo, senza partire" fa dipendere l'esito dall'anticipo della macchina | 502 casi su 43.680 diversi dal riferimento; senza quella frase 0 | corretto, §3 |
| M2 | due errori del banco nello stesso pezzo: il piano dice due cose | "vince il primo arrivato" dà 4 o 6 cicli secondo l'anticipo; "vince il ciclo più basso" 0 differenze su 216.320 casi | corretto, §3 e §7 |
| M3 | il banco che chiama la libreria dalle sue funzioni non è previsto | 744 letture sbagliate senza errore su 4.130 | corretto, §3 e §7 |
| B1 | a flusso l'elenco delle chiamate dipende dall'anticipo anche con una libreria giusta | fermata a 4: chieste 0-4, 0-7 o 0-9 | corretto, §7 |
| B2 | memoria finita dopo che il banco ha dato il gruppo: si perde | prototipo | corretto, §7 |
| B3 | costante più larga dell'operazione | `ops.py`: `or` a 8 bit con 300 dà 301 | corretto, §5 |

**Trovato giusto (MISURATO sui prototipi):** mai uno stato dichiarato buono che non lo è; fotografia con la coda, 1.402 ripristini per ognuno di 4 anticipi, 0 falliti, e la prova si accorge se la coda si toglie; i rilievi del
giro 2 sono corretti, tranne uno a metà (M1 qui sopra). **Non controllato:** macchina vera, tempi della libreria C, JSON di lr10, GitHub Actions.
