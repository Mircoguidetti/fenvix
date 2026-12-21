# A2, correzioni dopo il giro 10 (22/12/2026)

Il giro 10 è **PULITO** per tutti e due i revisori, con soli BASSI: `10c-review-correzioni.md` (gstack `review`, full,
`--all-specialists`, specialisti fatti in linea perché lì non c'era lo strumento Agent) 3 BASSI;
`10b-revisore-esterno.md` (revisore esterno) 6 BASSI. Tre giri di fila (8, 9, 10) senza CRITICI, ALTI e MEDI.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `conto/prova_otto.sh` OK con i casi nuovi; 4 mutanti nuovi di `otto.awk`/`otto.py`
  presi (non azzerare `mv1`, non azzerare `mv2`, non contare le `coppie_da_` del file vcpl_da, non prendere il file
  che non c'è); `a2/prova_misura.py` OK, e con un `misura.py` che fallisce su (b) dà `ERRATO` e `FALLITA`, esce con 1
  e non lascia cartelle temporanee (43 prima, 43 dopo).
- **NON verificato:** `mutanti_verdetto.py` intero è ancora in corso (CPU divisa con le compilazioni); le 22
  compilazioni sono in corso.

## Rilievi e correzioni

| Rilievo | Voto | Correzione | Prova |
| --- | --- | --- | --- |
| 10b B1, 10c B3 (file che non c'è): `otto.py` esce con 1 e una traccia | BASSO | `matrice()` legge il file in un `try`: `MANCA: non si legge il file`, uscita 2 | `prova_otto.sh`: `--matrice` e `--vcpl-da` di un file che non c'è → 2 in python e awk |
| 10b B2: awk nomina il file della matrice quando il VCPL sbagliato è nel file vcpl_da | BASSO | controllo a parte sul file vcpl_da, con il suo nome | `prova_otto.sh` controlla il nome nel messaggio |
| 10b B3, 10c B3 (solo righe `vcpl`): vcpl-da senza `coppie_da_` ferma python ma non awk | BASSO | awk vuole 8 righe `coppie_da_` anche nel file vcpl_da | caso `senzac` → 2; mutante preso |
| 10b B4, 10c B2: non azzerare `mv1`/`mv2` sfugge | BASSO | casi vcpl_da senza `vcpl` e senza `vcpl_senza_sposta` | due mutanti presi |
| 10b B5: "VCPL dell'altra" non dice quale file | BASSO | la riga dice "VCPL di <nome del file>" (python e awk) | `prova_otto.sh` cerca "VCPL di altro.txt" |
| 10b B6, 10c B1: se una misura fallisce la prova si rompe su `pickle.load` e lascia la cartella | BASSO | la prova controlla che il file ci sia; ogni rottura diventa `ERRATO`; le cartelle si tolgono sempre (`finally`) | mutante di `misura.py` che fallisce su (b) |
| 10c B3, il resto: `coppie_da_3` due volte, `vcpl 04000`, cifra araba | BASSO | non corretto: `misura.py` scrive ogni riga una volta, interi ASCII senza zeri davanti; `righe.py` si ferma su ogni uscita diversa da 0. Il motivo era già in `10-correzioni-giro9.md` | motivo scritto |
| 10b aperto 1: A2 (a) con i registri rinominati non provato dall'inizio alla fine sul caso a mano | aperto | lo decide la corsa vera: A2 k96 a a1 e a2 sul 64 core sono finite con uscita 0 (`risultati/a2-misura/`) | misura |
| 10b aperto 2: un nome `anticipa/<n>_` romperebbe `int()` | aperto | non succede: le corse (a) sul 64 core sono finite; se succede l'uscita è diversa da 0 e `corse.sh` si ferma | misura |
| 10c aperti (seme di (b), `corse.sh` in corso, mutanti) | aperto | si chiudono a fine serie: `km1` e `coppie_da_` di s1-s3, `corse.log` senza `FALLITA`, file dei mutanti | misura |
