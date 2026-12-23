# Revisore esterno sul piano, giro 1 (23/12/2026)

Un'altra istanza di Claude con solo i file e la domanda (Codex non è installato). Esito: **NON PULITO**, 0 critici, 1 alto,
0 medi, 3 bassi.

| Voto | Rilievo | Prova | Cosa è cambiato |
| --- | --- | --- | --- |
| ALTO | `muldiv` come scritto non arriva a 45 programmi: `ENABLE_MUL` ferma il convertitore (H6-bis), `ENABLE_FAST_MUL` + `ENABLE_DIV` ferma `confronta` (nomi dentro un `generate`) | 4 configurazioni provate | S3: `chip_muldiv.v` con i moduli PCPI fuori dal core, provato dal revisore 45 su 45 |
| BASSO | guasti sulle istruzioni: mancava `ErroreModello` e la soglia era troppo bassa | rifatto: 23 / 3 / 14 su 40 | §2.4: tre esiti, soglia 16 |
| BASSO | `chip_muldiv.v` senza `timescale` ferma circt-verilog | errore riportato | prima riga del file |
| BASSO | `simple` non controlla nessuna istruzione | `tests/simple.S` | scritto nei risultati |

La plan-eng-review dello stesso giro (`01-plan-eng-review.md`) ha trovato lo stesso alto e proponeva di leggere i nomi
mancanti con una nostra sottoclasse del banco. Scelta la strada del revisore esterno (deciso da Claude, da rivedere): così il
confronto resta quello della fase 1 senza codice nostro in più.
