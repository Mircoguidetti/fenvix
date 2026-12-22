# A2, correzioni dopo il giro 12 (22/12/2026)

Il giro 12 è **PULITO** per tutti e due i revisori: `12c-review-correzioni.md` (gstack `review`, full,
`--all-specialists`, specialisti in linea perché lì non c'è lo strumento Agent) 3 BASSI; `12b-revisore-esterno.md`
(revisore esterno) 1 MEDIO e 4 BASSI. Il MEDIO è sulla prova, non sul codice: il codice di oggi si ferma già.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `conto/prova_otto.sh` OK; 7 mutanti nuovi presi: controllo delle righe doppie senza
  `vcpl`/`vcpl_senza_sposta` (awk sulla matrice, awk sul file vcpl-da, python), awk senza togliere gli spazi in testa,
  messaggio di awk senza il nome del file vcpl-da, messaggio di awk sulla riga doppia senza il nome della matrice,
  python con `isdigit()` da solo (cifra `²`). `a2/prova_misura.py` OK.
- **NON verificato:** gawk (qui c'è solo mawk 1.3.4; installarlo è un pacchetto di sistema); `mutanti_verdetto.py`
  intero ancora in corso; le 22 compilazioni ancora in corso.

## Rilievi e correzioni

| Rilievo | Voto | Correzione | Prova |
| --- | --- | --- | --- |
| 12b M1, 12c B1: la prova non ha righe `vcpl`/`vcpl_senza_sposta` doppie; nome del file non controllato per VCPL 0 e matrice doppia | MEDIO | casi `vdop`, `vsdop`, `zero` (file vcpl-da) e `mvdop`, `msdop` (matrice); il nome del file si controlla nei messaggi di python e awk anche per la matrice | 4 mutanti presi |
| 12b B1, 12c B2 (spazio in testa): awk non vede ` coppie_da_2` o ` vcpl 100` doppie | BASSO | awk toglie gli spazi in testa prima di dividere la riga, come `split()` di python | casi `spazio`, `mspazio`; mutante preso |
| 12b B4: cifra Unicode (`²`) in `coppie_da_`: python esce con 1 e una traccia | BASSO | `isascii() and isdigit()`: `MANCA`, uscita 2 | caso `municode`; mutante preso |
| 12c B3: docstring di `prova_misura.py` dice "se c'è"; percorso scritto a mano nel messaggio | BASSO | docstring: "se manca la prova FALLISCE"; il messaggio usa `py` | testo |
| 12c B2, il resto: riga `vcpl_senza_sposta` senza numero (python 0, awk 2), due righe `coppie_da_9` (python 2, awk 0) | BASSO | non corretto: nessun numero sbagliato esce, solo chi si ferma; `misura.py` scrive ogni chiave una volta con il suo numero, e mai `coppie_da_` oltre 7 | motivo scritto (verificato dal revisore sulle 7 uscite vere) |
| 12b B2: `--solo M1,M1` (misura ripetuta): python prende la prima, awk l'ultima | BASSO | non corretto: c'era già prima di A2 e nessuno script del repo ripete una misura (`righe.py` non usa `--solo`) | motivo scritto |
| 12b aperto: gawk | aperto | resta aperto: serve un pacchetto di sistema, che vuole il sì di Mirco; i numeri veri passano da `otto.py` (`righe.py`), awk è il secondo modo indipendente | — |

## Giro 13 (rilettura di queste correzioni)

**PULITO, senza nessun rilievo** per tutti e due: `13c-review-correzioni.md` (gstack `review`, full,
`--all-specialists`, specialisti in linea) 0 rilievi e 3 note; `13b-revisore-esterno.md` (revisore esterno) 0 rilievi e
5 note. Tutti e due hanno provato le 8 uscite vere di `risultati/a2-misura/`: numeri uguali prima e dopo, python e awk
uguali. Le note (tab in testa, `isdecimal`, `\v`, cifre non ASCII nei VCPL, spazio in coda nella riga FNX) non danno
numeri sbagliati su file che `misura.py` o `misura.c` scrivono: restano scritte qui e non si correggono. Il codice
del passo A2 è chiuso; i giri successivi sono sui risultati. `mutanti_verdetto.py` intero: **63 su 63** (MISURATO,
`risultati/a2-mutanti-verdetto.txt`).
