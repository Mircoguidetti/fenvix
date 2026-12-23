# Giro 2, revisore esterno: la corsia nell'interprete (C3), 23/12/2026

Revisore indipendente: ha avuto solo i file e la domanda. Non ha letto gli altri pareri di questa cartella.
Rivisti: `PIANO.md`, `RISULTATI.md`, `lab/rtl-fpga/corsia-v4/` (commit `036f3ed6`), le due righe cambiate in `CORSIA-v4.md`.

## Conteggio ed esito
| Critici | Alti | Medi | Bassi |
| --- | --- | --- | --- |
| 0 | 0 | 2 | 3 |

**PULITO**: nessun errore critico o alto provato. L'interprete esegue e controlla i programmi `isa` = 5 come dice il contratto in tutti i casi che ho provato, tranne il caso raro del B2.
I due medi non riguardano i risultati dell'interprete: uno è la memoria nelle corse lunghe, l'altro è P8 che promette più di quello che prova.

## Rilievi

### M1 (MEDIO): 200 Vcycle in una corsa sola non stanno in memoria, e P7 non lo vede
`RISULTATI.md` r. 16 mette fra i MISURATO "200 cicli in 7,4 minuti". P7 ne gira **5** e moltiplica (`prove_v5.py`, `p7`: `n = 5`, poi `200 * un`).
`Fpga.colleg` (di `modello_v4.py`, r. 564, usato anche da `_veloce`) tiene ogni collegamento usato da ogni messaggio fino alla fine della corsa.

Prova, stesso circuito di P7 (14.252 operazioni, 324 core), `corsa(40)`:

| Vcycle | Memoria del processo | Voci in `colleg` |
| --- | --- | --- |
| 0 | 154 MB | 0 |
| 10 | 1.035 MB | 4.026.220 |
| 20 | 1.870 MB | 8.052.440 |
| 40 | 3.540 MB | 16.104.880 |

- Sono circa 85 MB per Vcycle: a 200 fanno circa 17 GB (STIMATO in linea retta, non l'ho fatto girare). La macchina ne ha 16.
- `PIANO.md`, "Dove gira", dice "sotto 1 GB": è già falso a 10 Vcycle.
- Gli stessi 40 Vcycle fatti con 8 corse da 5: **639 MB fissi**, 127 s contro 192 s della corsa unica (macchina divisa: conta la differenza, non il tempo).

Non è alto: i valori restano giusti, e basta fare corse corte. Ma C5a, che deve fare 200 cicli, ci sbatte.

**Correzione:** in `modello_v5.Fpga`, a ogni periodo nuovo, togliere da `colleg` le voci con ciclo vero minore di `n` (e da `letti`, `xsend`, `caselle` quelle dei periodi passati).
In P7 girare almeno 20 Vcycle in una corsa e mettere un tetto alla memoria. Finché non si fa: scrivere "corse da 5-10 Vcycle" in `LEGGIMI.md`, e "STIMATO da 5 Vcycle" accanto ai 200.

### M2 (MEDIO): P8 non copre "ogni regola nuova"; quattro regole vere si possono rompere e tutte le prove passano
`PIANO.md`, P8: "ogni regola nuova di `modello_v5.py` [...] tolta o sbagliata una alla volta: le altre prove se ne accorgono sempre". I 77 cambi della lista sono visti, ma la lista è incompleta.
Ho dato a `guasti_v5._corri` altri cambi. Questi **sfuggono**, e cambiano davvero una risposta (originale contro cambiato, programmi a mano):

| Regola rotta | Programma a mano | Originale | Cambiato |
| --- | --- | --- | --- |
| `_statico`: tolto `v['a'] < self.R` | R = 1.024, `SEND #6, #3, r1500` | rifiutato (giusto) | **accettato** |
| `_effetto`: `autore` tiene solo l'ultima scrittura (tolto `self.autore.get((c, r), [])[-1:] +`) | due `SEND` allo stesso arrivo r256 ai cicli 0 e 30; al ciclo 30 la corsia legge r256 | legge 11 (giusto) | **rifiutato**, "non scritto" |
| uguale, per il riporto | `ADD` a 0 e `SET` a 10 su r2048; `GETC` di r2048 al ciclo 10 da un altro posto | 1 (giusto) | **rifiutato**, K10 |
| `avvia`: `caselle` non azzerata | fotografia a j = 1, tre Vcycle, ripristino nella **stessa** macchina, tre Vcycle | j = 4 (giusto) | **rifiutato**, K12 |
| `_leggi`: tolto `Sc` o `Pc` dalla lista dei parametri interi | `Sc` = 4.0 o `Pc` = 4096.0 | K1 (giusto) | **accettato** |

Il secondo cambio passa anche con le prove **intere**: P1 (11 s), P4 (173 s), P2 (99 s), tutte verdi. Il codice di oggi è giusto in tutti e cinque i casi: manca la prova.

**Correzione:** aggiungere i cinque programmi a mano a P3 o P6, e i cambi della tabella a `GUASTI`. Poi aggiornare il numero 77 in `RISULTATI.md` e `LEGGIMI.md`.

### B1 (BASSO): i numeri di P7 non sono quelli dell'uscita salvata
`RISULTATI.md` r. 16: "2,2 s per Vcycle, 200 cicli in 7,4 minuti". `risultati/prove.txt`, riga P7: "2.29 s per Vcycle, 200 Vcycle in 7.6 minuti". Sono di un'altra corsa.
**Correzione:** copiare 2,3 s e 7,6 minuti, o rifare la corsa insieme a M1.

### B2 (BASSO): un valore non intero nel file di un core normale passa
Il K13 finisce con "tutti numeri interi". Per la corsia è controllato, per i core normali no (`modello_v4.py` guarda solo l'intervallo). Prova, dai tre file veri:
- `init` di un core con `[1, 7.5]` e un `SEND` alla corsia: accettato, e nel registro 300 della corsia arriva **7.5**;
- lo stesso valore letto da un `OR`: accettato, poi `TypeError` di Python invece di un errore del modello;
- `tabella` di un core con `0.5`: accettata.

Il testo del K13 parla soprattutto del file della corsia, e un compilatore normale non scrive decimali: per questo è basso.
**Correzione:** in `Programma._leggi` (v5) chiedere `type(x) is int` per `init`, `tabella`, `cassetta` e `Rd` di ogni core (oggi `Rd` = 0.0 passa), con `K.esige(..., 13, ...)`.

### B3 (BASSO): `Programma.strada` è codice che nessuno usa
La aggiunta per b ≥ base non si raggiunge: `strada` si chiama solo in `modello_v4.py` r. 223 e 563, e per la corsia `_statico` ed `_esegui` di v5 passano prima. Tolta, tutte le prove veloci passano.
`PIANO.md` ("Dove va esteso") la dà come punto necessario. **Correzione:** toglierla, e correggere la riga della tabella.

## Cosa ho controllato ed è giusto

**Controllore e simulatore scritti da zero** dal contratto, senza usare `corsia_isa.controlla` né `genera_v5.py` (`/tmp/c3-esterno-2/caso.py`, `rotti.py`). Programmi con istruzioni a caso, non compilati da un circuito:
registri riusati e riscritti, letture nel ciclo esatto in cui si può, NX 1-4, NY 1-3, L 3-14, Lf da 2 a L − 1, Sc fino a 200, R 1.024 e 2.048, Rn 64-512, pause a caso, stato in tutti i tipi di banco, tutte le istruzioni tranne `LLD`, `LST` e `XRCV`.

| Prova mia | Programmi | Esito |
| --- | --- | --- |
| giusti o con molti errori | 4.400 | 3.275 eseguiti per 3 Vcycle: **valore e riporto di ogni registro** e ogni uscita uguali. Gli altri rifiutati, o fermati mentre girano per le regole della v4, sempre a ragione |
| giusti, rotti in un punto | 18.618 | 0 vietati accettati, 0 permessi rifiutati. In 12 il mio controllore non diceva niente e il modello sì: aveva ragione il modello (uscita riscritta dopo il suo `XSEND`, ISA v4 §5.1) |

I numeri dei controlli scattati da soli nei programmi rotti: K4, K5, K6, K7, K8, K9, K10, K11, K12.

**A mano** (`mano.py`):
- K1: Lf 1, 13, 14; Sc 0, 255, 256; Pc 4.096 e 4.097; `voli` 2, `Rnd` 2, `Rd` 2. NX · NY = 2.047 gira, con `SEND` nei due versi;
- K2: codici 21, 22, 25, 26, 29, 31 rifiutati nella corsia. K3: 4.096 parole sì, 4.097 no; un `NOP` finale fino a VCPL sì, un ciclo oltre no;
- `XSEND` della corsia che finisce giusto a VCPL (s + Lf = VCPL): accettato, arriva nel Vcycle giusto per 5 Vcycle;
- riporto di uno stato letto prima della sua scrittura: K10. Uscita riletta il Vcycle dopo: rifiutata. Costante riscritta da un `SEND`: K11;
- una FPGA con la sola corsia e nessun core normale: gira;
- file: JSON rotto, chiave ripetuta, `core` mancante, parola in più nel `.fnxc.bin`: tutti rifiutati con un errore del modello.

**Prove del repo:** `prove_v5.py --veloce --processi 2` passa tutta (38 s). La corsa intera non l'ho rifatta sul codice originale. `guasti.txt` ha 77 righe PRESO su 77. Le impronte dei file di fuori sono uguali a quelle in `prove.txt`, e `isa-v4/`, `core-v4/` e `corsia-v4/prova/` non sono cambiati dal commit `1928850c`.
Gli altri numeri di `RISULTATI.md` (P1-P6, P8, P9) corrispondono alle uscite salvate.
**"A clock fermo" in P2** non è a vuoto: `a_clock_fermo` azzera `g.pausa`, quindi funziona anche con la pausa nuova.
**`CORSIA-v4.md`, due righe cambiate:** giuste. `banco4.cpp` r. 30 e r. 209 accetta davvero ogni pausa da max(1, hmax) in su.

## Cosa NON ho controllato
- Il circuito vero (`corsia.v`): Verilator non rilanciato.
- `guasti_v5.py` intero: ho letto solo l'uscita salvata, come chiesto.
- I miei programmi a caso hanno una FPGA sola, senza memorie né ingressi: lotti di stato fra FPGA e fermata li ho visti solo attraverso P2.
