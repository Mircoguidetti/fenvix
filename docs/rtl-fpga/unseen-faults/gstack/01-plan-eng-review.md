# gstack `plan-eng-review` sul piano (25/12/2026)

gstack 1.114.1.0, commit c06a105e0. Skill e sezioni seguite a mano da un'altra istanza di Claude (script di gstack non eseguiti, Codex non installato), sul piano a f7217a9a. Riassunto. **Esito: PULITO, 0 critici, 0 alti, 1 medio, 4 bassi.** Tutti corretti nel piano.

| Voto | Rilievo | Prova | Correzione |
| --- | --- | --- | --- |
| MEDIO | manca la regola per i guasti che si vedono solo con le memorie piene | seme 2 numero 16: "EFFECT" con memorie qualunque, "NO EFFECT" con le memorie a zero, ed è già visto dalle prove | "non cambia niente" si chiede sempre con memorie qualunque |
| BASSO | i guasti doppi fra i gruppi: non dice da quale si tolgono | sorteggio rifatto: uno sta nell'esame e nell'allenamento | si toglie dall'allenamento |
| BASSO | "l'interprete è il freno" è vero a metà | 921 s l'interprete, 990 s il modello | corretto |
| BASSO | il conto del 90 % non ha un programma né un secondo modo | `CLAUDE.md`, "Calcoli" | due programmi |
| BASSO | nessuno guarda perché sfuggono i 19 | C, prova 4 | aggiunto |

Nota: la bozza di `chip.h` si fermava sul 3x3 (spostamenti e confronti con segno oltre 64 bit): aggiunti, e controllati contro l'interprete Python. Consiglio accolto: aggiungere alla formula la lettura di una parola con una scrittura in viaggio.
