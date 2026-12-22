# A2, correzioni dopo il giro 8 (21-22/12/2026)

Il giro 8 è **PULITO** per tutti e tre i revisori, con soli rilievi BASSI:
- `08a-plan-eng-review.md` (gstack `plan-eng-review`): 0 MEDI, 2 BASSI;
- `08b-revisore-esterno.md` (revisore esterno): 0 MEDI, 1 BASSO;
- `08c-review-codice.md` (gstack `review`, full, `--all-specialists`): 0 MEDI, 4 BASSI (uno, B1, uguale a 08a BASSO 2).

I bassi si correggono qui e la correzione va a revisori nuovi (giro 9).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito, MISURATO):** `prova_verdetto.sh` OK; il mutante nuovo M17i (A2 (b) con il rumore d'ordine di
  oggi) fa fallire la prova (caso 20, "16.61 %"); `prova_impacchetta.py` OK con 3 casi di stop nuovi e 2 mutanti
  nuovi; `prova_otto.sh` OK con i casi nuovi; `prova_misura.py` OK (nuova); `prova_righe.sh` OK.
- **NON verificato:** `mutanti_verdetto.py` intero non è stato rilanciato (solo M17i, il mutante nuovo); le 22
  compilazioni sono in corso.

## Rilievi e correzioni

| Rilievo | Voto | Correzione | Prova |
| --- | --- | --- | --- |
| 08b BASSO 1: `uguali.py` non confronta clock e modulo | BASSO | `struttura` li confronta | `prova_impacchetta.py`: mutanti "nome del clock" e "nome del modulo" presi |
| 08a BASSO 1: "il tempo per ciclo si stampa", ma nessuno lo stampa | BASSO | frase tolta dal piano | testo |
| 08a BASSO 2, 08c B1: caso 20 largo, sfugge un mutante | BASSO | caso 20 con il valore esatto "16.61 %"; mutante M17i in `mutanti_verdetto.py` | M17i preso |
| 08c B2: `otto.py --matrice` senza VCPL o con un numero non valido esce con 1 | BASSO | `MANCA` e uscita 2, in `otto.py` e in `otto.awk` | `prova_otto.sh` (4b) |
| 08c B3: `corse.sh` va avanti dopo una compilazione fallita | BASSO | si ferma con 1 (piano, sez. 4) | testo; la serie in corso usa ancora la versione di prima, che ha la stessa uscita quando non fallisce niente |
| 08c B4: manca un capo dei margini di lr10 con A2 | BASSO | `otto.py --vcpl-da` (e `-v vcpl_da=` in `otto.awk`): byte di oggi con il VCPL di A2; piano sez. 3 | `prova_otto.sh` (4b): 1,47-1,65 a mano, nei due modi |
| 08c aperto: divisioni salvate riusate senza controllo | aperto → corretto | le divisioni salvate portano lo sha256 del file FNX-IR; con uno diverso la misura si ferma | `prova_misura.py` parte 4 e 5 |
| 08c aperto: `fissa_per`, `rimescola`, VCPL senza spostamento senza prova | aperto → corretto | `prova_misura.py` (nuova), `vcpl_senza` in una funzione | parti 1-3 |
| 08c aperto: 3 controlli di `impacchetta.py` senza caso | aperto → corretto | casi "nome", "zeri", "esiste" | si fermano |
| 08a aperto: a0 = oggi (b) seme 1 a k 80 | aperto | lo dice la corsa `oggi-k80-a-a0` | misura |
| 08b aperto 1: ordine delle letture anticipate sul 64 core | aperto → chiuso da 08c | 08c: 1.457 letture su 1.457 abbinate, stessa memoria e stesso cono | 08c |
| 08b aperto 2, 07b aperto 1: "fra p² e p" per i due k | aperto | 08a lo conferma nel modello; resta STIMATO | testo |
