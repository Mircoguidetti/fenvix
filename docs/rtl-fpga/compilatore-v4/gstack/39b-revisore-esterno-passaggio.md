# Revisione esterna: PASSAGGIO.md e differenza f4dad01c..a71b540d

**Verdetto: PULITO.** CRITICO 0, ALTO 0, MEDIO 1, BASSO 7.

Con il foglio A3 si può cominciare e finire. Nessuna chiave e nessun dato privato trovato. Codice uguale: in `batches.py` cambia solo la descrizione.

## MEDIO
**M1. `quota-scambio/scambio.py` va bene solo per 8 FPGA; il foglio dice "da usare e non riscrivere" e "non si cambiano".**
- Dove: §3 del foglio. Il §5 chiede 2-8 FPGA e il consiglio del §4 è di partire con 2.
- Codice: `F = 8` fisso, e `calendari(..., quali=range(F))` fissato quando si carica il file. `controlla.py` e `insieme.py` prendono lo stesso `F`; anche `L = 14` è fisso in `rete.py`.
- Prova (`/tmp/x24-w/scambio2.py`, grafi piccoli finti): con 8 FPGA `periodo 114`; con `scambio.F = 2` si ferma: `IndexError: list index out of range`. Cambiando da fuori anche il valore di serie di `calendari` torna 114.
- Non è ALTO: si ferma subito, non dà numeri sbagliati, e il rimedio è una riga.
- Correzione: scriverlo nella tabella del §3 ("8 FPGA e L 14 fissi: per 2-7 si cambia da fuori anche il valore di serie, o si riscrive quel pezzo").

## BASSO
**B1. Il piano dei lotti non segue la prova cambiata.** `PIANO-lotti-invii.md:65` (L4) dice "in un caso su 40 da 20 a 40" e "stesso numero di lotti". Ora `test_batches.py:431` è `s % 40 in (6, 21)`, cioè 2 su 40, e con costo 0 si contano i gruppi (`n if cost else len(at)`). Il §2.5 è stato corretto, L4 no: lo chiedeva `gstack/38b`.

**B2. "`lane-compiler`: se cambiano, le sue prove si fermano" non è vero.** Nessuna prova legge `sources.txt`: `git grep sources` nei `.py` di quella cartella trova solo `sources.py`. Se ne accorge solo `python sources.py check`, da lanciare a mano. Oggi dice già "changed since the proofs" per 9 file nostri, prima che A3 tocchi niente. Chi fa A3 deve lanciarlo e saperlo.

**B3. L'elenco dei file dell'innesto A è corto.** Il §2 ne dice 4. `ported/2-compiler.patch` cambia nella nostra cartella anche `documento.py`, `prove.py`, `rules_batches.txt` e `test_batches.py`. Conta se A3 parte prima dell'innesto: `documento.py` è il file del formato.

**B4. Una frase vecchia in un documento da leggere.** `RISULTATI-lotti-invii.md:115`: `XRCV` e formato v4 "aspettano il risultato della sintesi di prova". Il foglio e `CONTROLLO-24-12-sintesi.md` dicono che la scelta è fatta. Stessa frase in `PIANO-lotti-invii.md:7`.

**B5. Con costo 0 le prove dei tagli non vanno oltre K = 4.** Messo `min(most, 4)` in `cut_long`: `cuts` dà 3.000 su 3.000, `ALL GOOD`. `38b` chiedeva K fino a 7. Il codice di oggi lì è giusto: è un buco della prova.

**B6. Mancanze piccole del foglio.**
- Limiti: manca la **consegna**, al più 4.096 passi (`NCON` in `carica4.py`, che rifiuta). Oggi il compilatore non la controlla, e il §5 vuole che rifiuti lui.
- Ambiente: manca `installa-rocket.sh`, che serve a `rocket_piccolo.py`.
- GitHub Actions: `CLAUDE.md` chiede un sì di Mirco per i suoi minuti. Il foglio dice di lanciare e non ne parla. La regola del 24/12 che lo permette è citata solo in altri documenti (`PIANO-compilatore-v4.md` §4, `CONTROLLO-25-12-memorie.md`).

**B7. Due dettagli.** "Revisioni in `gstack/`, da 10 a 38b": un file 10 non c'è, dopo `06b` viene `11`. "250 posti su 256, si è già vicini al bordo": 250 è il tetto messo apposta in `scambio.py` (`posti[c] >= 250`, poi si sceglie un altro core), non una misura libera.

## Domanda 2: prove nuove e limite
- **Le prove nuove provano quello che dicono.** `cuts`: 3.000 su 3.000, 41 casi con tanti cicli e costo 0, numeri uguali al log. I guasti dei due revisori (un taglio solo oltre 16 cicli; oltre 10) prima passavano: ora 41 casi sbagliati ciascuno.
- **Guasti:** 90 su 90 presi due volte. `rules`: 88 guasti nel piano dei lotti, come scritto. `golden.py`: `ALL GOOD`.
- **Il limite è vero.** Rifatto sui tagli: 8.200 parole più 6 × 1.344 dà 1.032 righe con K 2, 3 e 7, e 257 righe in un lotto con K 1: rifiutato sempre. (1.030 nel rapporto: lì le parole escono in un altro ordine.)
- **"Circa il 98 %" è giusto:** su 500 casi a caso il rifiuto più basso è al 98,13 %; il conto a mano dà 97,5 % come minimo possibile con 8 FPGA.

## Controllato e giusto
- Tutti i percorsi citati esistono. Limiti uguali a `carica4.py`: 1.024 righe con Q = 2, 64 lotti (contano anche quelli dell'host), 255 righe, 4.096 passi, coda 512, cassetta 256.
- Regola dei tempi, posti in comune, costanti a 0, tipi di lotto e campi: uguali a `ISA-v4.md` e a `modello_v4.py`. Oggi nel file dei lotti c'è solo `stato`, senza `scadenza`, con [core, registro].
- Numeri: 229,9 MHz, 5 giorni e L1 dopo, 3.713-4.031 e 2.666, 1,7-3,6 %, 221 su 400, 250 e 252, 687 MB (questo solo letto nei documenti).
- Workflow: un ramo solo, parte solo con `run.txt`, una corsa nuova cancella quella in corso da qualunque ramo, nessun file da scaricare.
- L'innesto A non è ancora nel ramo. Le modifiche 1, 2, 3 e 5 riportate entrano ancora su questo commit; con 1-3 dentro `rules` e `cuts` passano.
- Segreti: cercati chiavi, token, password e indirizzi email nel foglio e nella differenza: niente.

## Non controllato
- La corsa intera dei cambiamenti a macchina e quella su GitHub Actions; "quasi 5 minuti l'uno".
- Il chip intero del limite (solo tagli e righe); le altre parti di `test_batches.py` (solo `cuts` e `faults`); `prove.py`.
- Rocket a 64 core e lr10; `prove4.py`, `rtl4.py`, `chip4.py` lanciati davvero.
- Le regole del progetto che non sono nel repository, e lo stato degli altri lavori.
