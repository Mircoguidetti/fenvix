# Revisore esterno sul piano, giro 3 (23/12/2026)

**0 critici / 0 alti / 3 medi / 3 bassi. PULITO.** Un'altra istanza di Claude, solo i file e la domanda. Rapporto accorciato da Claude: i rilievi ci sono tutti.

| | Rilievo | Prova | Esito |
| --- | --- | --- | --- |
| M1 | le regole sull'errore del banco si contraddicono sulla corsa dopo | errore a 6, fermata a 2, seconda corsa di 2: riuscita con anticipo 0-3, errore con 4-64 | corretto, §3 |
| M2 | ingressi fermi con una funzione per le uscite: non è detto quanto è lungo il pezzo | 2^32 cicli a 27,8 kHz sono 42,9 ore prima che un errore torni | corretto, §3 |
| M3 | nessuna prova con n oltre 2^32 | il guasto `(uint32_t)n` non si vede in nessuna prova del piano | corretto, §7 |
| B1 | costante più larga dell'operazione | `ops.py`: `or` a 8 bit con 511 dà 511 | corretto, §5 |
| B2 | "`ctypes` torna 0" è falso: torna un numero qualunque | 1.000 ritorni su 1.000 diversi da 0 (il giro 2 aveva visto 0) | corretto, §6 |
| B3 | la durata dei guasti vale solo se ci si ferma al primo fallimento | conto | corretto, §8 |

**Trovato giusto:** contratto, posti della porta, operazioni, derivati (100 circuiti per 300 cicli), contenitore, stima. **Non controllato:** GitHub Actions, JSON di lr10, strada B vera.
