# Revisore esterno nuovo: rilettura delle correzioni del giro 5 (18/12/2026)

Revisore: istanza di Claude nuova. Ha avuto solo i file e la domanda.
Bersaglio: ramo `claude/agenti`, `git diff e793ea1 1d44607`. Il diff tocca 5 file, non 2: oltre a
`docs/rtl-fpga/n5-clock/PROVA-DIVISORE.md` e `lab/rtl-fpga/n5-clock/prova-divisore/controesempi/misura_q5.sh` ci sono
i rapporti nuovi `gstack/09`, `10` e `11`. Dei rapporti ho controllato solo le cose che il documento ne riporta.
Strumenti: Verilator 5.054 (`source /home/claude/strumenti/ambiente.sh`). Prove dei guasti su copie in `/tmp/rev12/`
(copia di `controesempi/` e di `fase1/fnxir/`, programma che le prepara: `/tmp/rev12/scripts/prepara.sh`). Nel repo
non ho cambiato niente tranne questo file. Nessun commit. Ho cancellato solo le 4 cartelle `/tmp/n5_q5.*` lasciate dai
miei avvii con guasto; `/tmp/n5_q5`, che c'era già, l'ho lasciata.

## Esito: **pulito** (0 critici, 0 alti, 1 medio, 1 basso)

La correzione del medio del rapporto 11 è fatta solo in parte: con il convertitore **inesistente** lo script scrive
ancora "FERMATO" 10 volte ed esce con **0**. Era proprio uno dei tre casi di prova del rapporto 11.

## (1) Le frasi nuove del documento sono vere?

- **"Nei giri 2, 3 e 4 ogni giro ha trovato almeno un buco nuovo (4 revisori su 8 in tutto)"**: **vera.** Controllato
  con `grep -n` di `q.v|q2.v|qf.v|qc.v|qvf.v|Q5` e con i titoli dei rilievi in `gstack/01-08`:
  - giro 1 (01, 02): nessuna riga su Q5; i rilievi parlano del divisore e del reset (02 r. 47: `g.v`, reset).
  - giro 2: 03 nessun buco ("fermati da Q5", r. 123); **04** trova `q.v` (r. 123-126).
  - giro 3: **05** trova `q2.v` con `always @*` (r. 112); **06** trova `qf.v`, `qc.v`, `qi.v` porta (r. 97-101).
  - giro 4: 07 nessuna forma nuova (rilievi 1-4 su descrizioni e file già noti); **08** trova `qvf.v` (r. 38).
  - Quindi 4 rapporti su 8 (04, 05, 06, 08), almeno uno per ognuno dei giri 2, 3 e 4.
- **Piano B** (r. 145-146, ora "direttamente o in una funzione o un task chiamati da lì"): vero, è la stessa portata
  della regola principale (r. 136-137).
- **Voce "Giro 5"**: vera. 09 dà pulito con 3 bassi e la corsa fra due misure successa davvero (09, rilievo 2); 10 dà
  pulito con 1 basso, la stessa frase. Lo script ora usa una cartella nuova a ogni avvio (`mktemp -d`, r. 7) e scrive
  ERRORE con uscita 1 se Verilator o la misura falliscono (provato sotto).
- **Voce "Rilettura"**: in parte **non vera**. "2 = rifiuto vero" non vale: vedi rilievo 1. Il resto è vero: 11 dà
  pulito con 1 medio (11 r. 12), a misura riuscita la cartella è cancellata (provato sotto), e la parte 2 del
  rapporto 11 l'ha fatta la stessa istanza (11 r. 176).

## (2) Avvio normale dalla radice del repo

`cd /home/user/fenvix; source /home/claude/strumenti/ambiente.sh; bash lab/rtl-fpga/n5-clock/prova-divisore/controesempi/misura_q5.sh`:
62 s, **uscita 0**, stderr vuoto, `diff` con `risultato_q5.txt`: **nessuna differenza**. Nessuna cartella
`/tmp/n5_q5.*` rimasta. Giusto.

## (3) Guasti (copie in `/tmp/rev12/`)

| Guasto | Uscita dello script | Codice | Giusto? |
|---|---|---|---|
| A. convertitore inesistente (`converti.py` tolto) | 10 × "FERMATO dal convertitore: python3: can't open file '.../converti.py'" | **0** | **No** (rilievo 1) |
| B. convertitore che va in errore Python (`raise RuntimeError` all'inizio di `main`) | 10 × "ERRORE del convertitore (uscita 1): RuntimeError: guasto finto del revisore" | 1 | Sì |
| G. convertitore con errore di sintassi Python | 10 × "ERRORE del convertitore (uscita 1): SyntaxError: invalid syntax" | 1 | Sì |
| C. banco inesistente (`banco_q.cpp` tolto) | 10 × "ERRORE di Verilator" | 1 | Sì |
| D. `prova_q.py` inesistente | 10 × "ERRORE nella misura ()" | 1 | Sì |
| E. rifiuto vero (`q.v` con una porta `inout z`) | 2 × "FERMATO dal convertitore: ERRORE: ingresso z di tipo !llhd.net<i1> non supportato", le altre 8 righe uguali a `risultato_q5.txt` | 0 | Sì |
| F. strumento rotto dentro il convertitore (`FNX_STRUMENTI` finto con `circt-verilog` che esce con 1) | 10 × "FERMATO dal convertitore: ERRORE: circt-verilog è fallito (1):" | **0** | **No** (rilievo 2) |

## (4) Due avvii insieme

Due avvii dalla radice del repo partiti nello stesso istante: cartelle diverse (`/tmp/n5_q5.XXXXXX`), tutti e due
**uscita 0**, stderr vuoto, righe **identiche** a `risultato_q5.txt`; a fine corsa le loro cartelle sono cancellate.
Giusto. (Anche i 7 avvii con guasto sono girati insieme senza disturbarsi.)

## Rilievi

### 1. MEDIO — `misura_q5.sh` r. 15-17: convertitore inesistente scritto "FERMATO" con uscita 0

Causa: quando `python3` non trova il file da lanciare esce con codice **2**, lo stesso che `converti.py` usa per un
rifiuto vero. Lo script guarda solo il codice (r. 17: `if [ $cod -eq 2 ]`), quindi lo prende per un rifiuto.

Prova:

```
python3 -I /tmp/non_esiste.py; echo "uscita $?"
  -> python3: can't open file '/tmp/non_esiste.py': [Errno 2] No such file or directory
  -> uscita 2
cd /tmp/rev12/A_conv_assente && bash lab/rtl-fpga/n5-clock/prova-divisore/controesempi/misura_q5.sh; echo $?
  -> 10 righe "FERMATO dal convertitore: python3: can't open file ..."; uscita 0
```

Anche un errore negli argomenti di `converti.py` esce con 2 (`argparse`; provato: senza `--top` dà "error: la strada
verilog vuole --top", uscita 2).

Perché conta: è proprio il caso `CONV=` a un file che non c'è della tabella del rilievo 1 del rapporto 11, che doveva
dare ERRORE e uscita 1. La voce "Rilettura" del documento dice "2 = rifiuto vero, altro = ERRORE con uscita 1", e non
è vero. Il prossimo passo atteso è "FERMATO" su tutte e 10 le righe: un convertitore spostato o rinominato darebbe
esattamente quel risultato, con uscita 0.

Perché MEDIO e non ALTO: stesso voto del rapporto 11 per lo stesso tipo di guasto. Nessun numero del documento è
sbagliato (prova 2) e il guasto si legge dopo i due punti ("can't open file").

Correzione proposta: controllare che `$CONV` esista prima del ciclo (`[ -f "$CONV" ] || { echo ERRORE ...; exit 1; }`)
e scrivere "FERMATO" solo se il codice è 2 **e** la prima riga del log comincia con `ERRORE: ` (come proponeva il
rapporto 11). Prova: il caso A deve dare ERRORE e uscita 1.

### 2. BASSO — un guasto degli strumenti dentro il convertitore è scritto "FERMATO" con uscita 0

Causa: `converti.py` r. 41-42 trasforma ogni strumento che esce con codice diverso da 0 (`circt-verilog`,
`circt-opt`, Verilator) in `ErroreConversione`, quindi in uscita 2. Prova: caso F della tabella (10 × "FERMATO ...
circt-verilog è fallito (1)", uscita 0).

Perché solo BASSO: `circt-verilog` fallisce anche per un sorgente Verilog sbagliato, che è un rifiuto vero; lo script
da solo non può sempre distinguere. Il messaggio "è fallito" si vede nella riga. Correzione possibile: trattare come
ERRORE anche le righe con "è fallito", oppure scrivere nel documento che "FERMATO" comprende anche i guasti degli
strumenti.

## Note senza voto

- "4 revisori su 8 in tutto": "in tutto" vale per i giri 1-4 (rapporti 01-08). Con i giri dopo (09-11) i rapporti
  sono di più; si capisce dal contesto.

## Cosa NON ho verificato

- I numeri e le frasi del documento fuori dal diff.
- I rapporti 09, 10, 11 per intero: solo le frasi che il documento ne riporta.
- Il caso "file `.v` mancante" non l'ho provato da solo (la r. 14 ora mette `errori=1`; solo letto).
