# A2, correzioni dopo il giro 9 (22/12/2026)

Il giro 9 è **PULITO** per tutti e due i revisori, con soli BASSI: `09c-review-correzioni.md` (gstack `review`, full,
`--all-specialists`) 4 BASSI; `09b-revisore-esterno.md` (revisore esterno) 6 BASSI. Due giri di fila (8 e 9) senza
CRITICI, ALTI e MEDI.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `prova_misura.py` OK, e prende 3 mutanti nuovi di `misura.py` (ordine degli anticipa
  come testo, controllo dell'impronta tolto in (b), registro nuovo rinominato cercato con il nome nuovo);
  `prova_otto.sh` OK con i casi nuovi; `mutanti_verdetto.py` intero rilanciato (63 mutanti: l'uscita è in
  `lab/rtl-fpga/fase3a/risultati/a2-mutanti-verdetto.txt`).
- **NON verificato:** le 22 compilazioni sono ancora in corso.

## Rilievi e correzioni

| Rilievo | Voto | Correzione | Prova |
| --- | --- | --- | --- |
| 09b B2: in (b) l'impronta è del file, non del FNX-IR diviso | BASSO | la divisione salvata porta anche `DF.impronta(g)` e si riusa solo se è uguale | `prova_misura.py`: impronta cambiata → `MISURA SI FERMA`, uscita 2; mutante senza controllo preso |
| 09c B3, 09b B1: in (b) l'arresto è una traccia con uscita 1 | BASSO | `ErroreMisura` dentro `compila_fpga` → `MISURA SI FERMA`, uscita 2 | stesso caso |
| 09c B1, 09b B3: la prova non vede l'ordine per testo degli anticipa né il registro nuovo rinominato | BASSO | prova con `anticipa/9` e `anticipa/10`; caso del registro nuovo con `_r1` | due mutanti presi |
| 09c B2: con `--vcpl-da` la riga sembra una compilazione vera | BASSO | la riga dice "byte di questa compilazione, VCPL dell'altra" (python e awk) | `prova_otto.sh` (4b) |
| 09c B4, 09b B5 (in parte): awk accetta `vcpl_da` senza `matrice` | BASSO | uscita 2 con `MANCA` | `prova_otto.sh` (4b) |
| 09b B4: la prova di `--vcpl-da` guarda una riga sola e non un VCPL 0 | BASSO | anche la riga senza spostamento (1,45-1,61 a mano) e VCPL 0 → 2 | `prova_otto.sh` (4b) |
| 09b B5, il resto: python e awk diversi su ingressi che `misura.py` non scrive mai (riga doppia, `05135`, cifre non ASCII, file mancante) | BASSO | non corretto: `misura.py` scrive sempre 8 righe una volta, interi ASCII senza zeri davanti; `righe.py` si ferma su ogni uscita diversa da 0 | motivo scritto |
| 09b B6: la serie in corso usa il `corse.sh` di prima, che non si ferma | BASSO | si controlla `corse.log` per `FALLITA` prima del risultato | da fare a fine serie |
| 09c aperto 2: il file dei mutanti dice 62 | aperto → corretto | rilanciato intero | file dei mutanti |
| 09c aperto 3: "si scrive l'errore nel file dei risultati" | aperto → corretto | piano: l'errore resta nel `.log` della compilazione e va in `RISULTATI-A2.md` | testo |
| 09c aperto 4: `prova_misura.py` lascia la cartella temporanea | aperto → corretto | `shutil.rmtree` in fondo | — |
| 09b aperto: semi diversi in (b) non provati | aperto | lo dicono `km1` e `coppie_da_` di s1, s2, s3 a fine serie | misura |
