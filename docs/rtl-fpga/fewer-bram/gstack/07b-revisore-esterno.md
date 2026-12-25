# Revisore esterno delle correzioni, giro 5

Un'altra istanza di Claude, nuova, con solo i file e la domanda, su 74144466 (base 5bbe2b14). Rapporto accorciato senza cambiare i giudizi.

**PULITO: 0 critici, 0 alti, 0 medi, 2 bassi.**

| | Rilievo | Prova | Che cosa si è fatto |
| --- | --- | --- | --- |
| B1 basso | anche la copia vecchia del compilatore (`compilatore-v4/unfinished/part2`) si ferma nella prova `masks`, e non era scritto | `AttributeError: 'Caricatore' object has no attribute 'picco'` | scritto in `RISULTATI.md`: `PASSAGGIO.md` dice di non usarla |
| B2 basso | i 190-198 MHz stanno nel paragrafo 1 dell'incarico | righe 29 e 47-49 | corretto |

**Rifatto, prima e dopo la patch, stesso esito:** `test_batches.py` (`queues`, `stopped`, `check`, `command`, `masks`); `coverage_check.py rules`; `prove_modello.py`; `prove_v5.py --veloce`; il lint della shell e dell'orologio; `equivalenze.py`, `costo.py`, `reset_length.sh`; i testi dei 267 guasti dell'orologio. Tre controlli erano già rossi prima, con gli stessi errori: `same_as_e2.py` senza `--at`, `check_paths.py`, `opening.py --scan`.

**Non finito o non rifatto:** `memory_mask_check.py` e `prove_ponte.py` interi, `scambio_a2.py`, `test_batches.py faults`, `space.py`, i guasti interi, `host-v4`, i conti di Rocket, lr10 e PicoRV32.
