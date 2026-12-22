# A2, risultati: correzioni dopo il giro 6 (22/12/2026)

Giro 6 sui risultati: **NON PULITO** per tutti e due, per lo stesso errore ALTO, mio, in un programma di prova
(non nei dati né nel verdetto). `19c-review-risultati.md` (gstack `review`, full, `--all-specialists`, specialisti
in linea) 1 ALTO e 1 BASSO; `19b-revisore-esterno-risultati.md` (revisore esterno) 1 ALTO. Tutti e due confermano
che il verdetto "A2 tiene" e tutti i numeri del documento non cambiano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `a2/mutanti_controllo.sh` corretto: copia con la forma del repo e con
  `fase2/numeri/dati.txt`, prova di base sulla copia non cambiata prima dei mutanti (si ferma se non passa), e ogni
  mutante deve cambiare il file. Prima della correzione dei casi dava 15 su 18 (gli stessi numeri dei due revisori);
  con i 3 casi nuovi di parità esatta in `a2/prova_controllo.sh` dà **18 su 18**
  (`lab/rtl-fpga/fase3a/risultati/a2-mutanti-controllo.txt`). Il conto del rumore su s2 e s3 (sotto) è rifatto dai
  file di `risultati/a2-ingresso-verdetto.txt` e `risultati/a2-misura-extra/`.
- **Cosa è successo, detto com'è:** dal giro 2 `prova_controllo.sh` chiama anche `verdetto.py`, che legge
  `fase2/numeri/dati.txt`. Le copie che usavo per i miei mutanti non avevano quel file, quindi la prova falliva
  sempre e ogni mutante sembrava preso. Per questo i conti dei mutanti scritti da me in `16-`, `17-`, `18-` e
  `19-correzioni-*.md` ("9 su 9", "5 su 5", "14", "18 su 18") **non valgono**. I mutanti fatti dai revisori dei giri
  3-5 sulle loro copie (con i loro numeri, scritti nei loro rapporti) restano validi. Ora la prova di base sulla
  copia non cambiata impedisce che succeda di nuovo.

## Rilievi e correzioni

| Rilievo | Voto | Correzione |
| --- | --- | --- |
| 19b, 19c ALTO 1: `mutanti_controllo.sh` non può dire che un mutante sfugge (manca `dati.txt` nella copia) | ALTO | copia con la forma del repo e `dati.txt`; prova di base sulla copia non cambiata; mutante che non cambia il file → non applicato; uscita rifatta |
| 19b, 19c: con la copia giusta sfuggono `>=`, `<=`, "a0 tolto dal minimo pesante" (solo a parità esatta) | — | 3 casi di parità esatta in `prova_controllo.sh` (`pari_a0` → piano B, `tocca` → piano B, `toccaleggero` → tiene), confrontati anche con `verdetto.py`: 18 su 18 |
| 19c BASSO 1: su s3 "il guadagno di margine sì" regge solo contando il rumore di A2 | BASSO | con il rumore d'ordine di tutti e due (A2 al peggiore, oggi al migliore): su s2 regge 4 su 4, su s3 1 su 4; scritto "su s3 probabile ma non provato" |
