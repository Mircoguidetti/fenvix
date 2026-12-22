# A2, correzioni dopo il giro 11 (22/12/2026)

Il giro 11 è **PULITO** per tutti e due i revisori: `11c-review-correzioni.md` (gstack `review`, full,
`--all-specialists`, specialisti in linea perché lì non c'è lo strumento Agent) 2 BASSI; `11b-revisore-esterno.md`
(revisore esterno) 1 MEDIO e 5 BASSI.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `conto/prova_otto.sh` OK; mutanti nuovi presi: `na < 1` al posto di `na != 8`, `nc == 9`
  tolto, `except FileNotFoundError` al posto di `(OSError, UnicodeDecodeError)`, messaggio di python senza il nome del
  file, controllo delle righe doppie tolto (in awk sui due file, in python). `a2/prova_misura.py` OK.
- **NON verificato:** `mutanti_verdetto.py` intero ancora in corso; le 22 compilazioni ancora in corso.

## Rilievi e correzioni

| Rilievo | Voto | Correzione | Prova |
| --- | --- | --- | --- |
| 11b MEDIO: righe `coppie_da_` doppie: awk somma, python tiene l'ultima, numeri sbagliati con uscita 0 | MEDIO | python e awk si fermano con 2 se una riga `coppie_da_<o>`, `vcpl` o `vcpl_senza_sposta` c'è due volte, nella matrice e nel file vcpl-da | `prova_otto.sh`: matrice `mdop` (0 doppia, senza 7) e `mdop2` (3 doppia); vcpl-da `doppia` e `dop7` |
| 11c B1, 11b B4: mutanti `na < 1`, senza `nc == 9`, `FileNotFoundError`, messaggio python senza nome, VCPL 0 | BASSO | casi nuovi: vcpl-da con 7 righe (`sette`), con `coppie_da_7` di 7 numeri (`corta`), una cartella; il nome del file si controlla anche nel messaggio di python | mutanti presi (vedi sopra) |
| 11b BASSO: una cartella come file vcpl-da: awk esce con 2 con il messaggio di mawk ("read error (Is a directory)") | BASSO | non corretto: mawk si ferma da solo con 2 prima che il programma possa scrivere; l'uscita è giusta. La prova controlla l'uscita 2 e, per python, il nome | motivo scritto |
| 11b BASSO: `prova_misura.py` dice OK se manca il python di KaHyPar | BASSO | ora è `ERRATO` e `FALLITA` | testo |
| 11c B2, 11b BASSO: con `--vcpl-da` python ferma file che awk accetta (coppia non numerica, matrice senza VCPL), CRLF, `6_000`, `06000` | BASSO | non corretto: i numeri non cambiano (awk prende dal file vcpl-da solo i due VCPL e li controlla); `misura.py` scrive interi ASCII senza zeri davanti con `\n`; `righe.py` si ferma su ogni uscita di `otto.py` diversa da 0 | motivo scritto |
| 11b aperto: `otto.py` non guarda la riga `ATTENZIONE` | aperto → chiuso | `a2/righe.py` si ferma con 2 se l'uscita di misura ha `ATTENZIONE` (r. 46-47 nella versione di oggi) | riga del codice |
