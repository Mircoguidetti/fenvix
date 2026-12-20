# Giro 2 delle revisioni dei risultati (commit 7b43e49f, 19/12/2026)

## gstack `review` (full review, tutti gli specialisti, un'istanza di Claude, specialisti uno dopo l'altro)

Esito: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 3 BASSI.

- **BASSO** il registro di destinazione dei `SEND` non è controllato: un guasto che lo azzera passa le prove (`rd` dei
  `SEND` a 0 nelle prove, `corsia.v` porta fuori solo il core).
- **BASSO** incroci contati a 26 bit: partenze 28 (valido, `rd` 11, dato 16), arrivi 25 (C = 0): 55.397 LUT invece di
  54.807, conclusioni uguali.
- **BASSO** manca il piano B (due gruppi da 4) sulla corsa corta del Rocket a 6 core, senza motivo scritto.
- Verificati: contratto di tempo di Lf 4, `SEND` a t + Lf con C = 0, prove rifatte (0 differenze), 9 guasti su 9 e 4
  guasti suoi trovati, prova da capo a fondo rifatta (file identici), sintesi e conti dei LUT, costo (`costo.py` =
  `costo.sh`), file Vivado (test passa, senza `< /dev/null` fallisce, user-data 12.137 byte, tetto 97 < 100 min, costo
  1,42 / 1,82 €), rilievi del giro 1 tutti corretti. Nota: il `timeout` di GNU ferma tutto il gruppo di processi
  (la nota del giro 1 non era esatta; `exec` resta innocuo).
- Saltati: telemetria, log di revisione, binari di gate e precisione (controllo a mano), passi di PR, Fix-First.

## Revisore esterno (istanza nuova di Claude, solo file e domanda)

Esito: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 3 BASSI.

- **BASSO** §5: "con Lf 4 la LUTRAM da sola in t": anche l'OR degli indirizzi è in t.
- **BASSO** commento di `corsia.v`: "Lf-2 registri dopo l'ALU", sono Lf − 1.
- **BASSO** docstring di `guasti_corsia.py`: promette un guasto "scritture un ciclo dopo" che non c'è.
- Verificati: prove Verilator rifatte (stessi numeri), 3 guasti suoi trovati, prova da capo a fondo m1 e sr1 Lf 4
  rifatte (file identici), tabelle §2 e §3, rapporti, LUT, costo, ISA contro `corsia.v` con Lf 2 e Lf 4, lint, file
  Vivado (test, user-data, tetto, costo, sicurezza).

## Correzioni (vanno al giro 3)

Tutte e sei: `SEND` (scritto nel documento con il motivo: `rd` va con l'incrocio delle partenze, non in `corsia.v`);
incroci a 25 e 28 bit in `costo.py`, `costo.sh` e §5; piano B sulla corsa corta del Rocket a 6 core (fatto); testo del
§5; commento di `corsia.v`; docstring di `guasti_corsia.py`. La corsa di Vivado usa il commit 7b43e49f, pulito per
tutti e due: le correzioni non toccano `vivado/` e in `corsia.v` cambiano solo un commento.
