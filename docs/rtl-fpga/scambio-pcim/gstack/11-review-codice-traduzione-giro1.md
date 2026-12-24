# Codice della traduzione, giro 1: gstack `review` completa e revisore esterno (24/12/2026)

**Esito: PULITO per tutti e due.** Voti critici / alti / medi / bassi: gstack 0 / 0 / 1 / 1, esterno 0 / 0 / 2 / 3. Due istanze di Claude separate e nuove, solo file e domanda; riassunto dei loro rapporti, voti e prove sono i loro.

## gstack `review` (1.114.1.0), con la lettura trasversale degli specialisti
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | `compare.py` diceva "0 problems" anche con certi testi sbagliati: di 25 cambiamenti messi apposta ne vedeva 16. Il peggiore, eseguito con i core veri: `'no rst'` rimesso in italiano in `tests/cores.py` faceva cadere il gruppo in `inputs`, che passa. **Nel codice quel difetto non c'era** | ogni testo che cambia sta in `changed_texts.txt`, script compresi; un testo fuori lista è un errore. I suoi 25 cambiamenti sono `compare_tries.py`: visti 25 su 25 |
| B1 | guasto 120, "più lungo della coda" tradotto `queue`: è `tail` | corretto |

**Fatto da lui:** stesse corse sul codice vecchio e sul nuovo con i valori di partenza a caso: 36 corse di 7 famiglie, 43 casi diretti, `duration`, 7 gruppi di core veri, 4 guasti: numeri identici.
**Passi della skill non eseguiti:** programmi `gstack-*` (non installati), secondo modello (Codex non c'è: lo sostituisce il revisore esterno qui sotto). Gate edits: none.

## Revisore esterno: tutti i commenti e i testi, fianco a fianco
Nel contratto (`fnxs_host.h` e RTL): nessun "non" perso, nessun numero o unità cambiati, nessun obbligo diventato facoltativo.

| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | come B1 qui sopra | corretto |
| M2 | `SCAMBIO.md` cita ancora file, modulo e campo con i nomi vecchi (`tutte` è proprio il campo della regola 7) | aggiornato, con la tabella delle parole in testa |
| B1 | guasti: "tratto" e "sguardo" tradotti `stretch` e `look`, nel codice sono `span` e `poll` | corretti |
| B2 | `Lot::channels` è un canale solo | `channel` |
| B3 | `a` (= verso) rimasto come nome di campo in `Lot` e `Raw` | `to`, `loc_to` |
