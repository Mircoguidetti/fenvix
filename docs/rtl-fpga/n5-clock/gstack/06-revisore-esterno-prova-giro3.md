# Revisore esterno, giro 3: `PROVA-DIVISORE.md` (18/12/2026)

Revisore: istanza di Claude nuova, solo i file e la domanda. Non ho letto gli altri file di `gstack/`. Nessun file del
repo cambiato tranne questo. Tutto compilato e provato in `/tmp/rev3` (Verilator 5.054, CIRCT 1.165 da
`/home/claude/strumenti/ambiente.sh`).

## Cosa ho verificato

1. **I programmi misurano quello che dice il documento.** Letti `prova.py`, `prova_rs.py`, `controesempi/prova_g.py`,
   `prova_rs0.py`, `prova_q.py` e i banchi C++. I modelli V/N e lo schema S8c-bis (lettura `mux(r, v, q)`,
   `next = mux(r, v, dato)`) sono scritti come descritto. Confronto con il codice del convertitore
   (`converti.py` righe 943-948 e 1462-1465): è proprio lo schema che il convertitore genera.
2. **I numeri escono uguali rifacendo le prove** (tutti ricompilati da zero in `/tmp/rev3`):
   - `div.v`: V 9.954 / 9.966 / 9.946, N 0 (semi 5, 11, 23). Uguale.
   - `div_bloccante.v`: V 0, N 9.954 / 9.966 / 9.946. Uguale.
   - `rs.v`: 492 cambi, 5.267 cicli con r2 alto, 1 differenza al ciclo 0. Uguale.
   - `g.v`: 1.904 / 1.146 / 1.505. Uguale.
   - `rsC.v` (con `prova_rs0.py`): 4.973 / 5.578 / 4.913; stessa cosa con `<=` (mia variante con `sed`): 0 / 0 / 0. Uguale.
   - `q.v` (convertitore vero + interprete vero): 5.061 / 5.092 / 5.006. Uguale.
   - MLIR di `circt-verilog`: `div.v` e `div_bloccante.v` identici (`diff` vuoto); `rsC.v` e la sua versione con
     `<=` identici. Vero.
   - Messaggi del convertitore di oggi: `div.v` "clock non è un ingresso del modulo ... riga 16"; `rs.v`, `rsC.v`,
     `g.v` "reset asincrono non preso direttamente da un ingresso di 1 bit ... (S8c-bis)". Veri.
3. **arcilator su `div.v`**: rifatto io (circt-verilog → arcilator → llc, banco C con gli offset dello state file):
   V 0 differenze, N 9.954 / 9.966 / 9.946. La frase del documento è vera.
4. **Q5 guarda solo i corpi dei blocchi**: vero, `bloccanti_letti_da_altri_blocchi` (riga 310) legge solo
   `stmtsp` dei blocchi con fronte.
5. **Contratto FNX-IR §5**: il titolo è "la conversione si ferma con un errore, mai un risultato sbagliato in
   silenzio" (`docs/rtl-fpga/contratti/FNX-IR.md` r. 126). La citazione è giusta.
6. **Sincronizzatore classico** (asserzione dalla porta con valore 1, rilascio sincrono): rifatto con una copia del
   convertitore in `/tmp` con il controllo S8c-bis tolto e l'interprete vero: 0 / 0 / 0. La frase RIPORTATA è vera.

## Cosa NON ho verificato

- Il testo di IEEE 1800, la bozza Accellera e l'articolo arXiv: la rete blocca `accellera.org` e `arxiv.org`
  (proxy 403). Il giudizio sotto sullo standard è fatto a memoria sull'algoritmo di §4.5-4.7, **non l'ho verificato
  sul testo**.
- La Strada v2 (scegliere V o N dall'albero di Verilator): solo letta, non provata.
- Le durate (09:31-09:33, 4 minuti di installazione).
- arcilator sui casi di reset: arcilator 1.165 non li simula (`'seq.firreg' op only synchronous resets are currently
  supported`, provato su un mio file), quindi lì c'è solo Verilator.

## Rilievi

### R1 — ALTO: la "Regola da portare nel progetto" accetta un caso che dà un risultato diverso da Verilator

La regola accetta un registro R come reset asincrono se R è su un clock da fuori, **ha reset asincrono da una
porta**, non parte attivo ed è scritto solo con `<=`. Controesempio che rispetta tutte e quattro le condizioni: R ha
il reset dalla porta con valore **0** (il valore che *non* resetta x), cioè un "reset software" cancellato dal reset
generale.

```verilog
module rs(input clk, input arst, input [7:0] d, output [7:0] x_o, output [7:0] y_o, output r_o);
  reg       s = 1'b0;            // R: parte 0 (non attivo)
  reg [7:0] x = 8'd0;
  reg [7:0] y = 8'd0;
  always @(posedge clk or posedge arst)       // clock da fuori, reset asincrono da una porta
    if (arst) s <= 1'b0; else s <= d[0];      // scritto solo con <=
  always @(posedge clk or posedge s)
    if (s) x <= 8'd5; else x <= x + d;
  always @(posedge clk) y <= x;
  assign x_o = x; assign y_o = y; assign r_o = s;
endmodule
```

Prova, in due modi indipendenti, con il banco `banco_rs.cpp` del documento e gli ingressi di `prova_g.py`
(arst cambia col 5%, d casuale):

| Modo | Seme 7 | Seme 11 | Seme 23 |
|---|---|---|---|
| Modello Python dello schema S8c-bis composto (come `prova_g.py`) | 1.409 | 1.214 | 1.797 |
| Copia del convertitore in `/tmp` con il controllo S8c-bis tolto (`if False:` al posto del controllo sull'ingresso, riga 996) + interprete FNX-IR vero | 1.409 | 1.214 | 1.797 |

Differenze su 10.000 cicli, uguali nei due modi. Primo caso (seme 7): al fronte 11 `s` sale (d=113 dispari),
Verilator mette `x=5`; al ciclo 12 `arst=1` porta `s` a 0 subito. Verilator: `x` resta 5 (nessun evento su x), poi
al fronte `x = 5 + 68 = 73`. FNX-IR: quando `s` scende la lettura `mux(s, 5, xq)` mostra `xq`, che era stato
calcolato al fronte 11 con `s` vecchio = 0, e dà 21. Da lì divergono.

Perché: lo schema S8c-bis è giusto solo se ogni volta che il reset è alto c'è un fronte di clock in cui il modello lo
vede alto (allora `xq` diventa 5). Con un registro senza reset suo, o con reset da porta che lo porta **a 1**, è
così (0 differenze, vedi verificato punto 6 e `rsC.v` con `<=`). Con un reset da porta che lo porta **a 0**, R sale a
un fronte e scende fra due fronti: il modello non vede mai R alto a un fronte. Qui non è una corsa dello standard: x
non ha eventi, quindi tiene 5 per qualsiasi simulatore che segue IEEE 1800, e anche nell'hardware (flip-flop con
reset asincrono tiene il valore di reset quando il reset scende).

Correzione proposta: nella regola, "non ha reset asincrono oppure ce l'ha da una porta **con valore di reset uguale
al livello attivo del reset che pilota** (asserzione asincrona, come il sincronizzatore classico)". Va aggiunto anche
questo controesempio ai test.

### R2 — ALTO: la soluzione proposta per Q5 ("fili e liste di sensibilità") non basta; lascia altri risultati sbagliati in silenzio

La parte del documento sul buco di oggi è **vera**: il convertitore accetta `q.v` senza errore e l'interprete dà
5.061 / 5.092 / 5.006 differenze (rifatto). Ma la soluzione proposta copre solo `assign`/`wire` e liste di
sensibilità. Ho provato tre altre strade per leggere `r2` scritto con `=` da un altro blocco; il convertitore di oggi
le accetta tutte, e nessuna è un filo o una lista di sensibilità:

| File (in `/tmp/rev3/v`) | Come `r2` arriva a `y` | Convertitore di oggi | Differenze semi 7 / 11 |
|---|---|---|---|
| `qf.v` | funzione `leggi()` che legge `r2` del modulo; `y <= leggi()` | accettato | 5.061 / 5.092 |
| `qc.v` | `always @* t = r2;` poi `y <= t` | accettato | 5.061 / 5.092 |
| `qi.v` | `r2` passato alla porta di un sotto-modulo che lo registra | accettato | 5.061 / 5.092 |
| `qs.v` (controllo) | `r2 = r1` e `y <= r2` nei corpi | **fermato** (Q5) | — |

Comandi: `python3 -I lab/rtl-fpga/fase1/fnxir/converti.py verilog /tmp/rev3/v/qf.v --top q -o /tmp/rev3/v/qf.fnx`
(stampa "q: 0 operazioni, 3 registri ...", nessun errore), poi `controesempi/prova_q.py` con il banco `banco_q.cpp`.

Lo stesso buco rompe anche la regola di N5 (R1) anche se il registro del reset è scritto solo con `<=`: `rf.v` con
`r1 = arst` in un blocco suo, `r2 <= leggi()` (funzione che legge `r1`), x con reset da `r2`: la copia del
convertitore con il controllo S8c-bis tolto lo accetta e dà 5.199 / 5.795 / 5.162 differenze (semi 7, 11, 23).

Soluzione più sicura (STIMATO, da passare da plan-eng-review): rovesciare il controllo. Una variabile scritta con
`=` in un blocco con fronte si accetta solo se **non è nominata in nessun altro posto** del design (nessun altro
blocco, funzione chiamata da altri blocchi, `assign`, `always @*`, porta di istanza); altrimenti si ferma. E i test
su `q.v` e `rsC.v` vanno allargati almeno a `qf.v`, `qc.v`, `qi.v`.

### R3 — BASSO: frase fuori posto nella sezione "Buco trovato"

L'ultima frase della sezione ("Il convertitore di oggi ferma tutti questi casi (MISURATO: `reset asincrono non preso
direttamente ...`)") viene subito dopo aver detto che `q.v` è accettato. "Tutti questi casi" può essere letto come se
includesse `q.v`, che invece **non** è fermato (provato sopra). Vale solo per `rs.v`, `g.v`, `rsC.v`: scriverlo.

## Standard IEEE 1800 e arcilator (punto 5)

- arcilator su `div.v`: vero (rifatto, vedi sopra).
- Standard: la frase "gli eventi della regione attiva si eseguono in un ordine qualsiasi, quindi `posedge dv` può
  leggere `a` vecchio o nuovo" mi sembra giusta per questo `div.v`, **non verificata sul testo** (rete bloccata). A
  memoria: §4.7 lascia libero l'ordine degli eventi attivi; §4.6 obbliga solo a fare gli aggiornamenti NBA dello
  stesso blocco nell'ordine delle istruzioni. In `div.v` `dv <= ~dv` viene prima di `a <= a + d`, quindi dv si
  aggiorna prima di a e il processo di `b` può partire prima o dopo l'aggiornamento di a: tutti e due i risultati
  sono permessi. Nota (non rilievo): se le due righe fossero invertite, per §4.6 `a` si aggiornerebbe prima di `dv` e
  il risultato sarebbe solo N; la frase "lo standard permette tutti e due i risultati" vale per questo `div.v`, non
  per ogni divisore.

## Esito

**Non pulito**: 2 rilievi ALTI provati (R1 controesempio alla regola del reset da registro, R2 soluzione di Q5
incompleta), 1 BASSO. I numeri del documento sono tutti giusti e i programmi misurano quello che dice. Il buco di
`q.v` è vero. Le frasi su arcilator sono vere; quella sullo standard è plausibile ma non verificata sul testo.
