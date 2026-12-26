# Giro 2 sul codice: gstack `review`, commit 56415cf7 (25/12/2026)
Skill `review` completa in modo degradato, revisore nuovo. Riassunto del rapporto.

**PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 4 BASSO.** Tutti corretti nel commit che aggiunge questo file.

| Voto | Rilievo provato | Correzione |
| --- | --- | --- |
| MEDIO | La prova 2 si chiudeva anche con 0% dei bit confrontati | si pretende più di 0 e nomi mai confrontati meno dei registri; il limite (1-4%) va in `RISULTATI.md` |
| MEDIO | L'uscita di `genera.py` non era controllata; per il guscio buono la riga manca, perché `wrapper.sh` è stato cambiato mentre girava | `genera.py` stampa il resoconto solo a lavoro finito: si pretende che quello stampato sia uguale a quello nel file |
| BASSO | "registers never" conta registri, memorie e uscite insieme | scritto "names" |
| BASSO | La prova 5 non controllava agenti, seme e uscita | controllati |
| BASSO | Guasto 5 esentato dal traffico minimo senza motivo | tolto |
| BASSO | Operazioni buttate dal convertitore non controllate | si pretende 0 |

Provato e a posto: `defect.py` sul guscio vero cambia una sola riga; nelle prove 1a, 2b, 3, 4b, 4c nessun cambio di impronta, messaggi, cicli o verdetto passa inosservato.
