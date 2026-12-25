# Revisore esterno sul piano (24/12/2026)

Un'altra istanza di Claude, nuova: solo i file e la domanda. Riassunto. **Esito: PULITO, 0 critici, 0 alti, 1 medio, 5 bassi.** Tutti corretti nel piano.

| Voto | Rilievo | Prova |
| --- | --- | --- |
| MEDIO 1 | la regola della velocità può tacere un cambio visto in tutte le coppie | A = 1,00 1,00 1,30 1,30 e B = 0,80 0,80 1,04 1,04: rapporti 0,80 su 4, scarto 30%, nessun avviso |
| BASSO 1 | prova 5, reset a caso: solo 3-9 cicli su 60 senza un reset dall'ultimo stato a caso | formula di `esegui_grande.py`, semi 1-8 |
| BASSO 2 | manca `fetch-depth: 0` | `compile.sh:12`, `convert.sh:9` |
| BASSO 3 | la prova 1 su lr10 non dice dove gira e decide i giri | §4 contro §2 |
| BASSO 4 | la FPU parte spenta | `CSRFile.sv:473` |
| BASSO 5 | con lo stesso seme le prime 12 scelte su 100 sono le 12 di P | provato |

Controllati e a posto: mappa e gruppi della cache, scrittura finale con `sd`, risultati attesi che non dipendono dall'ordine fra i core, tempi sotto le 6 ore.
