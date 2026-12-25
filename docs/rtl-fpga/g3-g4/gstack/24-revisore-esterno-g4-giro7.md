# G4, revisore esterno, giro breve sulle ultime correzioni (commit 1504664a, diff da fa0a5099)

## Verdetto: PULITO per la regola del brief (0 CRITICO, 0 ALTO), con 1 MEDIO e 1 BASSO
**Il MEDIO è un difetto nuovo, portato da una correzione, e va corretto prima della corsa su GitHub.** Due casi con un guscio giusto, che su GitHub erano `stop_run`, ora sono `WRONG`: i lavori `comb 180:219` e `comb 220:259` finirebbero in errore. Non ho trovato un guscio sbagliato che passi per colpa del diff.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con comandi eseguiti (file in `/tmp/rev58/ext`):**
- **Fermata entro 10 unità dal `force`:** cercati banchi generati da `bench()` in cui il `force` mette il valore che l'uscita ha già. Provati poi sul guscio vero, con la classe di prima e quella di adesso.
- **Semi 190 e 235 interi** (`fuzz_comb.py` e `genera.py` di questo commit, su una copia): 1 `WRONG` e 3 `same` per seme, exit 1.
- **`prova_classi.py` 554:0:before**, rilanciato: 3 `WRONG`, exit 0. Tolto dal codice il controllo del tempo, oppure quello del motivo: `NOT AS EXPECTED`, exit 1. Quindi ora protegge tutte e due le condizioni.
- **`genera_class`:** i 380 messaggi `genera_stop` scritti nelle uscite in `/tmp/g3` restano tutti `genera_stop`. I guasti interni provati (`senza definizione nel modulo`, `dopo la pulizia`, `diverso dalle porte`, `è fallito (134)`) danno `PROOF_STOP`.
- **I numeri**, contati dalle uscite degli autori:
  - corse: 768 (filo) + 3 (`early`) + 1 (`stop`) + 6 (`before`) + 37 (`swap`) = **815**;
  - diverse: 59 + 3 + 1 + 6 + 37 = **106**, tutte `WRONG`;
  - 10 messaggi in `GENERA`; 5 gusci (193, 334, 522, 22, 554).
- **Limite 7:** in tutti i `chip_sync.sv` di `/tmp/g3/g4` ci sono 0 righe con `$readmem`, `$dist_`, `plusargs` o `$time`.

**NON verificato:**
- gli altri 11 difetti di `prova_classi.py`: letti dalle uscite, non rilanciati;
- quanti altri banchi dei semi 180-619 hanno il difetto del rilievo 1. Ne ho messi in lista 103 (`force` su un'uscita fino a 8 bit), ma la corsa è stata tagliata dal mio limite di 280 secondi: due trovati prima del taglio, possono essercene altri. Quelli su uscite più larghe non li ho guardati;
- la corsa su GitHub, i Rocket, `prova_pico.sh`, `rifai_g12.sh`;
- le prove di `--fnx` con `$readmem` e simili: mi baso sul giro 6.

Ho superato gli 8 minuti chiesti, per confermare il rilievo 1 sui semi di GitHub.

## Rilievi

### 1. MEDIO: un guscio giusto è chiamato `WRONG` se il `force` mette il valore che l'uscita ha già
**Causa:** `lab/rtl-fpga/g1-g2/fuzz_comb.py`, riga 329, `int(at[1]) - int(m[1]) <= 10`. Il guscio si ferma quando l'uscita forzata è **diversa** dal suo valore giusto. Se il `force` mette lo stesso valore, la differenza nasce solo quando il chip vorrebbe cambiarlo, anche più di un periodo dopo. Il `force` dura due giri del ciclo (da `k == 9` a `k == 11`, riga 287), che possono durare più di 10 unità.

**Prova sui semi di `github/jobs.txt`** (righe 5 e 6), corsa intera:
```
s190 v1 WRONG   96 force   [111] %Fatal: ... output o1 written by the bench (force) ...
s235 v1 WRONG   100 force  [125] %Fatal: ... l'uscita o2 e' stata scritta da fuori ...
WRONG 1 same 3   exit 1      (per tutti e due i semi)
```
Nelle uscite di GitHub in `/tmp/g3`, con il codice di prima, gli stessi due casi sono `s190 v1 stop_run` e `s235 v1 stop_run`.

**Altri tre banchi generati** (`conf.py`, `old.py`), con i gusci degli autori:

| Seme e banco | `force` | Fermata | Prima del diff | Adesso |
|---|---|---|---|---|
| 334, 1280 | 196 | 235 | `stop_run` | `WRONG` |
| 554, 186 | 96 | 125 | `stop_run` | `WRONG` |
| 554, 244 | 96 | 125 | `stop_run` | `WRONG` |

**Perché MEDIO:** è un falso allarme, non nasconde un guscio sbagliato. Però fa fallire due lavori di GitHub. I banchi provati nel giro 6 e in `stops2.out` non avevano questo caso.

**Correzione più piccola, provata su una copia** (`fix.py`): contare il periodo dalla fine del `force`, non dall'inizio.
- In `bench()`: `if (k == 11) begin $display("%0t release", $time); release dut.X; end`.
- In `classify()`: leggere l'istante di `release` nelle righe del **chip** (il guscio si può fermare prima) e chiedere fermata `<= release + 10`.
- In `prova_classi.py`, riga 111: spostare la fermata di 1000 invece che di 11.
- Correggere le frasi "within a period" in testa a `fuzz_comb.py`, il commento alle righe 325-326, "11 units later" in `prova_classi.py` e la riga del giro 6 in `RISULTATI-g4.md`.

Risultato con la correzione: semi 190 e 235 `same 3 stop_run 1`, exit 0; `554:0:before` ancora 3 `WRONG`, exit 0. Gli altri casi non li ho rifatti con la correzione.

### 2. BASSO: il commento di `EFFECTS` è spezzato
**Causa:** `lab/rtl-fpga/g1-g2/genera.py`, righe 828-831. Le due righe nuove sono entrate in mezzo alla frase. Ora si legge: "...sees those in another place / or is made by Verilator itself (CEXPR...)". L'ultima parte apparteneva a "without what only moves a value".

**Correzione più piccola:** spostare le due righe nuove dopo quella di `CEXPR`.

## Risposte alle domande
**1. Rilievi di 21 e 22**

| Rilievo | Stato |
|---|---|
| Guasti interni del convertitore in `genera_stop` (21 M1, 22 n. 2) | corretto; nessuna fermata legittima già vista diventa `PROOF_STOP` (380 su 380) |
| Motivo della fermata non provato (21 B2) | corretto, provato togliendo la condizione |
| Fermata in ritardo (22 n. 1) | corretto, ma il limite è troppo stretto: rilievo 1 |
| `$readmem`, `$dist_*`, plusargs, `$time` (21 B1, 22 n. 3) | scritto come limite, con il motivo; commento da riordinare: rilievo 2 |
| `swap` cambia le righe, non il guscio (precisazione di 21 e 22) | corretto nella riga di G3 |

Un guscio sbagliato che passa per colpa del diff: non trovato. Le due condizioni cambiate accettano solo meno casi di prima.

**2. Frasi cambiate**
- **`RISULTATI-g3.md`:** vera; 815, 106 e 10 tornano. Per la fermata con un altro motivo o in ritardo cambia solo il messaggio della fermata, e la frase lo dice ("nel testo").
- **`RISULTATI-g4.md`, limite 7:** vera per la parte sui Rocket, controllata nei file. Il resto si basa sulle prove del giro 6.
- **`RISULTATI-g4.md`, riga del giro 6:** "solo quattro motivi" è vera. "Deve arrivare entro un periodo" descrive il codice, ma come regola è sbagliata: rilievo 1.
- **`stops2.out`:** 11 banchi, 8 `stop_run`, 1 `same`, 2 `WRONG_BUILD` (seme 32, spiegato nel brief).

**Cartella rivista:** nessun file cambiato (`git status` vuoto).
