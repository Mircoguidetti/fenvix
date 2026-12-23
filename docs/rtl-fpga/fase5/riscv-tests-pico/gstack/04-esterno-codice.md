# Revisore esterno su codice e risultati, giro 2 (23/12/2026)

Un'altra istanza di Claude con solo i file e la domanda. Esito: **PULITO**, 0 critici, 0 alti, 0 medi, 2 bassi. Con la
review gstack dello stesso giro (`03-review-codice.md`: PULITO, 1 medio, 4 bassi) c'è un medio, quindi si corregge e si
rifà il giro.

| Voto | Rilievo | Cosa è cambiato |
| --- | --- | --- |
| BASSO | "il solo testo ne vede 22" sono 19 dal testo e 3 fermate del modello | contati a parte in `guasti.py` e nei risultati |
| BASSO | "seconda conversione" va detto del PicoRV32, non del motore (Rocket è già convertito) | frase corretta |

Prove sue in più (RIPORTATO dal suo rapporto):
- tre errori veri messi nel Verilog (segno in `mulhsu`, `<` in `div`, `sra` senza segno): messi in tutti e due i
  simulatori il programma scrive `ERROR`; messi solo nel modello il confronto li ferma con il registro giusto;
- il PicoRV32 con `ENABLE_FAST_MUL=1` ed `ENABLE_DIV=1` dentro il core, corso sul solo modello, dà sui 45 programmi lo
  stesso testo, gli stessi cicli e la stessa memoria di `chip_muldiv.v`;
- 142 registri su 142 e 168 su 168 confrontati.
