# gstack `review` sul codice, giro 1 (24/12/2026)

gstack 1.114.1.0, commit 149f572, skill `review` intera con il lettore trasversale (l'unico specialista di questa versione), un'altra istanza di Claude. Gli script di gstack non sono installati: seguita a mano. Diff: solo file nuovi, a 52e7edcb. Riassunto. **Esito: NON PULITO, 0 critici, 1 alto, 1 medio, 2 bassi.** Tutti corretti prima di pubblicare un numero.

| Voto | Rilievo | Prova | Correzione |
| --- | --- | --- | --- |
| ALTO | `check_faults.sh`: un confronto non fatto non ferma lo script e il guasto conta come "non visto" | programma guastato che manca: `NO COMPARISON`, poi "0 of 1 seen", uscita 0 | si ferma con errore |
| MEDIO | `choose_size.sh`: se le impronte falliscono esce 0 | traccia tagliata: uscita 0 | si ferma; `bus_fingerprint.py --check` controlla che `expected.txt` sia intero prima delle prove lunghe |
| BASSO | le impronte del 3x3 promesse dal piano non le controlla nessuno script | `3x3-compile.txt` non ne ha | `build_3x3.sh` nuovo; quelle giuste sono in `3x3-convert.txt` |
| BASSO | workflow: `\| cut` nasconde un errore | manca `pipefail` | `shell: bash` per tutti i passi |

Gate edits: none.
