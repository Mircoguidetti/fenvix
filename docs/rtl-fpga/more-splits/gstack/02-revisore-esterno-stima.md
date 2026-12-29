# Revisore esterno sulla stima e sugli script (26/12/2026)

Istanza nuova di Claude, solo file e domande, prima di compilare una divisione nuova. **0 critici, 1 alto, 1 medio, 1 basso: non pulito.** Corretti tutti.

| Voto | Rilievo, con la prova | Correzione |
| --- | --- | --- |
| Alto | `lr10.sh` rifiutava ogni divisione `time`: il controllo degli argomenti conosceva solo tre pesi | aggiunto; provato |
| Medio | `table.py` dava l'esito anche quando il lavoro di controllo è diverso, contro la regola 2 | ora si ferma e non legge nessuna regola |
| Basso | il piano chiamava "istruzioni" due conti diversi, quelle compilate e quelle stimate | distinte nel testo; aggiunta la riga con quelle compilate (errore 43,2 e 44,7) |

**Che cosa ha rifatto da solo:** la stima con un suo programma (434,68 + 3,057 dentro + 1,925 fuori, errore 19,4 e 23,0: uguale); il rapporto 1,6 togliendo una divisione alla volta (1,56-1,62) e ricampionando (1,49-1,90); i file di `pool.py` contro `split.py` sul chip 3 × 3; le impronte delle 4 divisioni note di lr10; le regole di `table.py` su cinque casi inventati.
**Non ha provato:** `lr10.sh` per intero.
