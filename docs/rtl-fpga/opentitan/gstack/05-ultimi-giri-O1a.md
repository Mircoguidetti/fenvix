# O1a, giri 3 e 4 (24/12/2026)

Revisori: altre istanze di Claude, nuove, con solo i file e la domanda (Codex non è installato).

**Giro 3, revisore esterno, sulle correzioni del giro 2.** PULITO: 0 critici, 0 alti, 0 medi, 4 bassi, tutti corretti.
- `PIANO.md` §8 diceva ancora che O1a può partire.
- Il file 04 mandava al giro sbagliato.
- La tabella dei giri non diceva che `measure.sh` si era fermato su GitHub con gawk (corsa 6).
- Il commento del workflow dava per uguali macchine che cambiano CPU.

**Giro 4, sui numeri della terza macchina e sull'unione con `claude/agenti`.**
- gstack `review` completa: PULITO, 0 / 0 / 0 / 3. Mancavano in `github-7.txt` le due corse strumentate; `others` arriva a 0,5% sulla terza macchina; il numero in evidenza non diceva "4 thread su 2 core". Questa copia di gstack ha una sola lista di controlli. Saltati avvio, telemetria e registro.
- Revisore esterno: PULITO, 0 / 0 / 0 / 1 (le stesse due corse). Ha rifatto l'unione: niente dell'altro ramo si perde.

Tutti corretti.
