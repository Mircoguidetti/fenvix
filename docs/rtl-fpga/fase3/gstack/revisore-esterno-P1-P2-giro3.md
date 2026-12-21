# Revisore esterno, P1-P2, giro 3: rilettura delle correzioni del commit `f61eb465` (21/12/2026)

**Esito: PULITO.** 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (tutti e due provati, sotto).

Revisore: un'altra istanza di Claude, che ha ricevuto solo i file e la domanda. Non ho cambiato nessun file del repo
tranne questo (`git status` pulito dopo le prove). I guasti li ho messi su una copia (`git archive HEAD` di
`lab/rtl-fpga/fase2`, `fase3`, `docs/rtl-fpga/contratti`) in `/tmp/rev-est-f3-p1g3/copia/`. Script in
`/tmp/rev-est-f3-p1g3/script/`, uscite in `/tmp/rev-est-f3-p1g3/*.txt`. L'installazione in corso non l'ho toccata.

`python` = `/home/claude/strumenti/venv/bin/python`, dopo `source /home/claude/strumenti/ambiente.sh`, da
`lab/rtl-fpga/fase3/modello`.

## Prove del documento rifatte (MISURATO, questa macchina)

| Prova | Comando (come nel documento) | Risultato mio | Documento |
|---|---|---|---|
| test_modello v1 | `python test/test_modello.py` | 27 passate, uscita 0 | 27 |
| test_modello v2 | `FNX_ISA=2 python test/test_modello.py` | 20 passate | 20 |
| test_v2 | `python test/test_v2.py` | 26 passate | 26 |
| test_isa | `python test/test_isa.py` | 7 passate | 7 |
| test_doppio | `python test/test_doppio.py`, `FNX_ISA=2 …` | 38 e 31 | 38 e 31 |
| test_corri | `python test/test_corri.py` | passata (48 / 224 / 28) | passata |
| fuzz v2 | `python test/test_fuzz.py 3000 1` | 2.710 programmi, 515 senza errore, 0 differenze | uguale |
| fuzz v1 | `FNX_ISA=1 python test/test_fuzz.py 1000 2` | 1.000 programmi, 0 rifiutati, 0 differenze | 0 differenze |
| (controllo) | `python test/test_fuzz.py 1000 2` | 891 programmi, 109 rifiutati: è la v2, come dice ora la nota | — |
| guasti Python | `python test/test_guasti.py` | 80 su 80 presi | 80/80 |
| guasti C++ | `python test/test_guasti_cpp.py` | **101 su 101 presi, 0 facendo cadere la libreria**, 322 s | 101/101 |

Uscite in `/tmp/rev-est-f3-p1g3/tabella.txt` e `guasti_cpp.txt`. La corsa completa di PicoRV32 non l'ho rifatta: il
commit non tocca né `prova_v2.py` né il compilatore.

## Correzioni del giro 2: confermate (con prova)

- **G1 = M1 (MEDIO), comando "fuzz v1":** ora `FNX_ISA=1 python test/test_fuzz.py 1000 2` → 1.000 programmi,
  0 rifiutati (la v1 vera), 0 differenze. Risolto.
- **G2 = B3 (BASSO), nome del core nel C++:** `motore.cpp` r. 200 usa `fc_testo(p, e.core)`. È sicuro: tutti i core
  sono letti prima della sezione `E` e `e.core < nc` è controllato a r. 192, quindi `p.fc[e.core]` esiste. La prova
  nuova di `test_v2` **fallisce** sul `motore.cpp` di prima del commit (`git show f61eb465^:…`):
  `file .fnxm: core 1 ciclo 4: registro di un'emissione (ISA v2, parti) fuori dai limiti`
  e passa su quello nuovo. Il Python, sullo stesso programma, dice `core (0, 3) ciclo 4 ADD r1792, r5, r6: …`: stesso
  core, stesso ciclo. Risolto. L'unico altro lettore del testo è `test_v2` (r. 231 e 266), che cerca `ISA v2, parti`.
- **B1 (BASSO), guasto `Rn < R`:** il file con R = 24, Rn = 16 è rifiutato con `parametro Rn`; il guasto
  `v2: tetto Rn < R invece di R/2 nel lettore` è preso (giro intero). Risolto per quel guasto; restano altri bordi,
  vedi **N1**.
- **B2 (BASSO), numeri che coincidono nella prova del messaggio:** core rotto (0, 3) in posizione 1, ciclo 4, riga 2,
  campo a = 5. I guasti della lista (`e.a`, posizione) e i miei A2-A5 sotto sono presi. Restano due coincidenze
  artificiali (nota sotto), non le conto come rilievo.

## Guasti miei (diversi da quelli della lista)

Aggiunti alla lista della copia con `script/aggiungi.py`, ognuno lanciato con `python test/test_guasti_cpp.py NOME`
(stesso giro: test_doppio, test_v2, fuzz semi 11 e 12). Risultati in `/tmp/rev-est-f3-p1g3/mut.txt`:

| Guasto (riga cambiata in `motore.cpp`) | Esito |
|---|---|
| A1 messaggio: `fc_testo(p, nc - 1)` (ultimo core) | NON PRESO (il core rotto è anche l'ultimo del file) |
| A2 messaggio: `fc_testo(p, 0)` (primo core) | preso |
| A3 messaggio: `p.vcpl` al posto del ciclo | preso |
| A4 messaggio: `e.ciclo + p.L` | preso |
| A5 messaggio: `p.em.back().ciclo` (emissione prima) | preso (la libreria cade, segnale 11) |
| A6 messaggio: `ne + 1` | NON PRESO (ne = 3, quindi 4 = il ciclo) |
| B1 tetto: `p.Rn <= (p.R + 1) / 2` | **NON PRESO** |
| B2 tetto: `p.Rn < p.R / 2` | **NON PRESO** |
| B3 tetto: `p.Rn <= p.R / 2 + 1` | **NON PRESO** |
| B4 tetto: `p.Rn <= 1024` | preso |
| B5 tetto: `p.Rn <= p.R / 4` | **NON PRESO** |
| B6 tetto: `p.Rn <= p.R / 8` | preso |
| B8 tetto: `p.Rn <= p.R - 1` | preso |
| C1, C2: gli stessi guasti come `lettore` (solo `test_corri`) | non presi; non è un rilievo: è lo stesso sorgente, già provato come `cpp` |

## Rilievi (provati)

### N1 — BASSO: il tetto Rn ≤ R/2 nel lettore C++ ha ancora i due bordi senza prova

- **Dove:** `lab/rtl-fpga/fase3/modello/motore.cpp` r. 148; prove in `test_v2.prova_fnxm_fatto_a_mano`
  (R = 2.048 con Rn = 2.048; R = 24 con Rn = 16).
- **Prova:** i guasti B1, B2, B3, B5 sopra non sono presi da nessuna prova del giro. Non sono equivalenti:
  `script/tetto.py` carica lo stesso `.fnxm` (riga P cambiata) con il lettore giusto e con quelli guasti
  (`/tmp/rev-est-f3-p1g3/tetto.txt`):
  ```
  R=2048 Rn=1024 (ISA: legale): {'giusto': True, '< R/2': False, '(R+1)/2': True, 'R/2+1': True, 'R/4': False}
  R=32 Rn=16 (ISA: legale):     {'giusto': True, '< R/2': False, '(R+1)/2': True, 'R/2+1': True, 'R/4': False}
  R=31 Rn=16 (ISA: vietato):    {'giusto': False, '< R/2': False, '(R+1)/2': True, 'R/2+1': True, 'R/4': False}
  R=6 Rn=4 (ISA: vietato):      {'giusto': False, '< R/2': False, '(R+1)/2': False, 'R/2+1': True, 'R/4': False}
  ```
  Due cose mancano:
  1. nessuna prova fa caricare **al C++** un programma con Rn = R/2 (legale per ISA §1: "1 ≤ Rn ≤ R / 2"; ISA r. 31
     parla proprio di Rn = 1.024). Un lettore che rifiuta Rn = 1.024 con R = 2.048 (B2, B5) passa tutte le prove.
     `prova_parametro_rn` prova Rn = 1.024 solo nel `Programma` Python: con `veloce` non arriva al lettore C++
     (altrimenti B2 sarebbe preso). Il fuzz usa R = 16, Rn = 4 (= R/4), le altre prove R/8.
  2. nessuna prova usa R dispari: con R = 31 e Rn = 16 (Python: `R // 2` = 15, rifiuta) il lettore con
     arrotondamento in su (B1) accetta.
- **Perché BASSO:** come B1 del giro 2: il codice oggi è giusto (colonna "giusto"), manca solo la prova; il lettore è
  il secondo controllo dopo `modello_rif` e conta per file fatti a mano. Il caso 1 farebbe rifiutare un programma
  legale (errore chiaro, nessun risultato sbagliato).
- **Correzione proposta:** in `prova_fnxm_fatto_a_mano` aggiungere un file **accettato** con Rn = R/2 (per esempio
  R = 32, Rn = 16, oppure R = 2.048, Rn = 1.024) e uno **rifiutato** con R dispari (R = 31, Rn = 16); se serve, i guasti
  `< R/2` e `(R + 1)/2` nella lista.

### N2 — BASSO: la nota sulle cadute della libreria non dice quello che hanno misurato i giri 1-2

- **Dove:** `docs/rtl-fpga/fase3/P1-P2-modello-e-programmi-v2.md` r. 37: "il guasto … a volte è preso facendo cadere
  la libreria: 1 volta nei giri 1-2, 0 nel giro 3".
- **Prova (fonti nel repo):** giro 1, `04-review-P1-P2.md` r. 49: "97 su 97 presi, 0 cadute" (1 corsa). Giro 2,
  `05-review-P1-P2-giro2.md`: "la libreria cade (segnale 11), in 2 corse su 2"; `revisore-esterno-P1-P2-giro2.md`:
  "rifatto 3 volte: cade sempre". Quindi: 0 cadute nel giro 1, 5 cadute su 5 corse nel giro 2. La mia corsa di oggi:
  0 (`guasti_cpp.txt`: "101 guasti, tutti presi (0 facendo cadere la libreria)"). "1 volta" non è il numero delle
  volte; al più è il numero dei guasti che cadono in una corsa.
- **Perché BASSO:** il senso ("a volte cade, e conta come preso") è vero e non cambia nessun esito.
- **Correzione proposta:** "a volte cade (0 su 1 corsa nel giro 1, 5 su 5 nel giro 2, 0 su 1 nel giro 3); conta come
  preso".

## Note (non sono rilievi)

- **A1 e A6 non presi:** il core rotto (0, 3) è anche l'ultimo del file (`nc - 1` = 1), e il ciclo 4 è anche
  `ne + 1` (3 emissioni). Sono coincidenze vere, ma nessuno scrive `nc - 1` o `ne + 1` al posto del core o del ciclo:
  non le conto come errore. Se si vuole chiuderle, basta un terzo core dopo (0, 3) e un'emissione in più.
- **Commento sbagliato in `test_v2.py` r. 247-248:** dice "al ciclo 3", ma l'`ADD` rotto è al ciclo 4 (NOP 0-2,
  SET 3, ADD 4), come controllano le asserzioni subito sotto. Solo il commento.
- **Intestazione del documento:** "Cosa ha verificato" cita solo la revisione del giro 1 ("rilette dal giro 2") e non
  dice che il giro 2 c'è stato (PULITO, 1 MEDIO + 1 BASSO; PULITO, 1 MEDIO + 3 BASSO) né che le sue correzioni
  aspettano questo giro. I numeri della tabella sono comunque giusti.
- A5 fa cadere la libreria: `p.em.back()` su un vettore vuoto quando la prima emissione è già quella rotta. È solo il
  guasto mio, il codice vero non lo fa.
- Il tetto Rn è controllato (r. 148) prima che R sia controllato (r. 149-151): con R fuori dai limiti l'errore dice
  "parametro Rn" invece di "parametro"; il file è comunque rifiutato. Non cambiato da questo commit.

## Conteggio del giro

Giro 3: CRITICO 0, ALTO 0, MEDIO 0, BASSO 2 (N1, N2). Esito: **PULITO**. Le correzioni di N1 e N2, se fatte, vanno
rilette da un revisore nuovo.
