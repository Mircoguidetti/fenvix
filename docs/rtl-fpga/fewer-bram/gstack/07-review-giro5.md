# Revisione gstack delle correzioni, giro 5

Skill `review` completa, fatta da un'altra istanza di Claude su 74144466 (base 5bbe2b14). Rapporto accorciato senza cambiare i giudizi.

**NON PULITO: 0 critici, 1 alto, 0 medi, 2 bassi.**

| | Rilievo | Prova | Che cosa si è fatto |
| --- | --- | --- | --- |
| A1 alto | `core-v4-shell/aws/test_aws_finto.sh` è scritto da `fai_aws.py`: la riga 180 era stata corretta nel file, non nel programma. Le prove brevi finivano rosse, e al primo giro del programma la correzione si perdeva | `fai_aws.py --controlla`: `DIVERSO: test_aws_finto.sh`, rc 1 | corretto `fai_aws.py`; il file che scrive è lo stesso. Rilanciate tutte e 17 le prove brevi |
| B1 basso | i 190-198 MHz stanno nel paragrafo 1 dell'incarico, non nel 2 | riga 29 | corretto |
| B2 basso | il commento di `short_tests.sh` diceva che ci sono tutte le prove dei compilatori che usano il caricatore: ce ne sono tre | `collected()` in `test_batches.py` | corretto il commento |

**Rifatto e giusto:** `masks` con tre guasti suoi, visti; `sources.py check`; `lane-compiler/tests.py`, 47 su 47; la riga corretta da sola, 0 falsi allarmi su 4.000; i registri dei guasti contro l'albero di GitHub ricostruito; `programs`, `queues` e `check` del compilatore, 60 casi l'uno.

**Non rifatti:** le prove brevi intere, i guasti interi, `space.py`, le prove delle altre cartelle, `host-v4`. `specialists/` ha una sola passata, fatta dallo stesso revisore. Codex non è installato: c'è il revisore esterno ([07b](07b-revisore-esterno.md)).
