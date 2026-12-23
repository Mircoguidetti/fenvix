# Sintesi di prova, giro 20: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 2 BASSI. Istanza di Claude nuova, solo file e domanda, su `5cd5c826`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `raccogli.sh` e `regola.py` su 6 corse finte; `--prova`, `prova_rapporti.py`, `fai_aws.py --controlla`; nel kit AWS i nomi dei DCP e i codici d'uscita; i freni letti, nessun caso di macchina accesa oltre il tetto.
- NON verificato: Vivado e AWS veri, costi, prove lunghe.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il LEGGIMI non ha i comandi, e `lancia.sh` dice "lancia raccogli.sh" senza comando: dopo ore CloudShell ha dimenticato il commit | `lancia.sh` e `raccogli.sh` stampano il comando già pronto; nel LEGGIMI lancio, controllo e raccolta |
| B1 | come B1 di gstack | impronta |
| B2 | corsa mai partita e macchina spenta: "si rilancia raccogli.sh" senza fine | "se la macchina è già terminata decide Claude" |

Sospetto non provato: `raccogli.sh` spegne la macchina anche se i rapporti sono falliti, e il circuito buono si perde. È così anche in P10; resta così: tenerla accesa costerebbe 0,94 €/h in attesa di una persona.
