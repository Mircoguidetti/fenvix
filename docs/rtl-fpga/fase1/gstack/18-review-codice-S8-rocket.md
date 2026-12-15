# gstack review (completa, --all-specialists): codice S8c-bis, S8d, S8e, S8f, S8g e prova Rocket piccolo

- Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`, 15/12/2026. Bersaglio:
  `git diff 83a5672 HEAD` dopo il commit "codice S8c-bis ... (prima della review)": 9 file, 787 righe aggiunte,
  34 tolte (MISURATO con `git diff --stat`). Decisioni dietro il codice: `17-plan-eng-review-S8-rocket.md`.
- Revisore esterno della skill (Codex): non installato; seconda opinione = altra istanza di Claude (registro).

Dispatching 11 specialists: testing, maintainability, security, performance, data-migration, api-contract, design,
simplification, state-machines, audit dei casi limite, cross-cutting (dopo gli altri).

| specialista | esito | rilievi |
|---|---|---|
| security (test letti in sola sintesi), performance, data-migration, design, state-machines, audit casi limite, cross-cutting | NO FINDINGS | 0 |
| testing | 2 INFO | `firrtl_reset_asincrono_non_costante` con testo atteso vuoto (lo ferma firtool, il controllo nostro sulla strada FIRRTL non è provato); il ramo "registro-array con reset asincrono" non si raggiunge (prima scatta "valore non costante") |
| maintainability | 3 INFO | lo stesso test con testo vuoto; totale dei casi con `+ 7` scritto a mano; riga di comando di firtool ricostruita in 4 posti (le opzioni potrebbero divergere, S8d) |
| api-contract | 1 INFO | `PROGETTO-fase1.md` dice ancora che il reset asincrono ferma sempre (G4); l'uso da riga di comando di `converti.py` non nomina le opzioni nuove |
| simplification | 1 INFO (consiglio) | `classi_annotazioni` può usare `collections.Counter` |

Giudizio del capo: nessun rilievo critico; nessun rilievo scartato, tutti corretti.

## Correzioni

1. `converti.py`: il reset asincrono su un registro-array si ferma per primo con il suo messaggio ("registro-array");
   `classi_annotazioni` con `Counter`; nuova `comando_firtool` con le opzioni comuni, usata da `mlir_da_firrtl`,
   `prova_rocket.py`, `banco/nomi_firtool.py` e `test_memorie.firtool_sv`; uso da riga di comando aggiornato.
2. `test_errori.py`: `firrtl_reset_asincrono_non_costante` aspetta il messaggio di firtool ("not driven with a constant
   value"); due casi nuovi sulla strada FIRRTL con il MLIR di firtool cambiato a mano (valore non costante, reset
   che non è una porta) che arrivano al controllo S8c-bis; `reset_asincrono_su_array` aspetta "registro-array";
   il totale si conta dalle righe scritte. Esito: 61 su 61 (MISURATO).
3. `PROGETTO-fase1.md`: la riga G4 rimanda a S8c-bis e al contratto.

## Prove dopo le correzioni (MISURATO, 15/12)
- test_errori 61/61; test_lettore 24/24; test_operazioni ok (2000 cicli, larghezza 128); test_banco 8 guasti visti
  su 8; test_memorie: tutti i casi (vedi registro).
- Rocket piccolo (`prova_rocket.py`, 300 cicli): uguale a Verilator, 702 registri e 41 memorie confrontati.
- test_memorie dopo le correzioni: 38 righe "cicli uguali" (19 casi × 2 modi) e 4 fermate H5 attese, `FINE 0`.

## Revisore esterno (giro 8)
**PULITO**, 0 rilievi. Ha rifatto test_errori (61/61), test_memorie completo e Rocket piccolo (200 cicli uguali),
più prove sue: tabella di tipo non piatto (si ferma, S8e), registro Vec di FIRRTL con indice variabile (firtool lo
divide, nomi tradotti), nomi di F_PAROLE letti a mano. Nota sua, non un errore: su Rocket in 200 cicli solo l'1,5%
dei bit-ciclo è stretto (632.886 contro 41.446.314 dipendenti da X, regola P1): con la memoria vuota il core legge
X. Il passo dopo (programma vero in memoria) serve proprio a questo.
