# Revisore esterno indipendente, piano "radice", giro 5 (23/12/2026)

Letti: `PIANO.md`, `PROVA-MIRATA.md`, `converti.py`, `fnxir2/`, `fase1/banco/`, sonda `/tmp/p/`. Non letti: i rapporti
in `gstack/` e `/tmp/rev_*`. Nessun chip di `/tmp/pub` convertito: solo ricerca di testo nei sorgenti.

## Verdetto
**Non pulito: 1 CRITICO, 0 alti, 0 medi, 1 BASSO.** La strada regge e la correzione del critico è piccola e provata.

## C1 (CRITICO) — 17ª forma sbagliata in silenzio: `always @(*)` che non legge nessuna variabile
`always @(*) eop = 1'b1;` (anche `u = f(4'd3)`, `t = $clog2(9)`). Verilator **non esegue mai** il blocco (avviso
`ALWNEVER`, spento da `-Wno-lint` nel banco): il segnale resta 0. circt-verilog lo tratta come `always_comb` e mette la
costante. Con un parametro (`= P`) o con `always_comb` i due danno lo stesso valore.

Prova (`/tmp/rev_g5_est/c/ax.v`; `prova.py` e `run.sh` nella cartella sopra):
```
oggi   ax.v | DIFFERENZA tick attivo 0: registro last diverso: interprete 0x1, verilator 0x0
radice ax.v | DIFFERENZA tick attivo 0: registro last diverso: interprete 0x1, verilator 0x0
```
Lo stesso con `c/star2.sv` (uscita 0x6 contro 0x0, 4 corse su 4). Con funzione e `$clog2` (`c/star5.sv`) Verilator dà 0
e circt una costante: visto nei due strumenti, senza passare dal convertitore.

Perché le regole non lo fermano:
- R1-R5 sono rispettate: non c'è un registro né un fronte sbagliato. La Modifica 1 mette 0, poi circt lo copre.
- Nel formato `--ir-llhd` non si vede più: `always @(*) u = 6` e `always_comb v = 6` danno lo stesso `llhd.process`
  (`c/star3.sv`). Il passo 2 parte già dal valore sbagliato, quindi va deciso **prima**, sul testo (passo 1).

Perché il criterio può non vederlo: nessun file di `casi/forme` e nessuno dei `.v`/`.sv` controllati di `n5-clock` e
`fase1` (al massimo 150) fa scattare `ALWNEVER`. Nei 19 archivi pubblici una ricerca di testo trova la forma con un
valore diverso da 0 in 2 punti: `wb2axip/rtl/axisgfsm.v:716` (segnale `f_…`, di verifica formale) e
`wb2axip/rtl/axissafety.v:333`. Nel secondo, con i parametri di default, il segnale non arriva a nessun registro
(righe 396-397). Quindi 5.1, 5.2 e 5.3 possono risultare veri con la forma ancora sbagliata. Altri 11 punti scrivono 0:
lì i due sono uguali.

Correzione:
1. Passo 1: dal testo per circt si tolgono (spazi, stessa lunghezza, come `full_case`) i blocchi `always` che Verilator
   segnala con `ALWNEVER` sul testo unico, nella posizione dell'avviso. Provato a mano su `c/ax_fix.v`: "radice" dà
   0 uscite diverse in 300 tick. Se il blocco non si riconosce con certezza, ci si ferma.
   Non basta `--always-at-star-as-comb=false`: toglie anche questo blocco (`c/star2.sv`), ma cambia la lettura di tutti
   gli altri `always @(*)`; non l'ho provata su quelli.
2. 5.1, cartella `casi/aperte/`, fra quelli che devono **passare**: `ax.v`, `star2.sv`, `star5.sv`; più un caso vicino
   giusto (`always @(*) x = P;` e `always_comb`) che deve restare uguale.
3. Un guasto in più: blocco `ALWNEVER` lasciato nel testo → deve dare *diverso*.
4. Sezioni in cima e 1: scriverla come 17ª forma, anche nel convertitore di oggi.

## B1 (BASSO) — in 5.3 i due clock non salgono mai insieme
Con primo clock periodo 2 fase 0 e secondo periodo 6 fase 1, le salite cadono su tick pari e dispari: **0 salite
insieme in 6.000 tick** (calcolato). I moduli a due clock di 5.3 non provano mai due salite nello stesso tick, il caso
in cui conta l'ordine fra i due domini. Correzione: in un seme il secondo clock con periodo 4 o 6 e **fase 0**.

## Controllato e trovato giusto
- **Valori iniziali e reset**: 45 forme piccole (`k1/*.sv`) convertite con oggi e con la sonda. Accettate dalla sonda:
  il valore iniziale nel `.fnx` è quello del sorgente (12 con `posedge` di un filo negato, come dice R5). Per queste ho
  letto il `.fnx`, non fatto il confronto con Verilator. Quelle con più `initial`, valori non costanti, `iff`, doppio
  fronte o reset misto si fermano.
- **circt con il valore iniziale scritto (R1)**: `canonicalize` e `cse` non perdono il valore su 7 registri con reset e
  valore iniziale diversi (`c/fold.mlir`).
- **Pezzi sovrapposti da due `always`**: circt lascia i segnali `llhd.sig`, che il convertitore non accetta.
- **Confronti con X, `casex`/`casez`, fette fuori misura**: `c/m1.sv`, 11 uscite, 0 diverse. Porte logiche e
  `{<<{}}`: `c/m2b.sv`, 7 uscite, 0 diverse (convertitore di oggi).
- **`unique`/`priority case`**: circt non prende l'ultima voce come `full_case` (`c/uniq.sv`, letto nel formato).
- **Testo unico**: `translate_off` dà lo stesso testo e 0 differenze; `` `unconnected_drive `` e `supply1`/`tri1`: fermati.
- **16ª forma** rifatta con un file mio (`c/mra.sv`): il convertitore di oggi dà davvero valori diversi.
- **Controllo "morto" (5.3)**: un registro forzato con VPI arriva alla logica a valle e al registro dopo (`mf.cpp`:
  y=11, r2=11 attesi e avuti). Il metodo può funzionare.
- **Guasti 2 e 3 in 5.3**: nei sorgenti circa 147 moduli con un valore iniziale diverso da 0 e circa 323 con reset
  asincrono (conto sul testo): 10 moduli per guasto sono plausibili, non garantiti.
- **Dove gira**: scelta giusta. Un caso piccolo mio con un solo modello Verilator sta in 6-19 s qui; dividere su
  macchine che chiedono 5 minuti di installazione non conviene sotto i 90 minuti.

## Domande aperte (non sono rilievi)
- I 30 moduli sono raggiungibili? Non misurabile senza rompere la prova alla cieca. Lo dice la prima corsa.
- Ingressi di istanze lasciati scollegati si fermano (`c/ucd.sv`, provato con `` `unconnected_drive ``): la forma senza
  direttiva manca nella lista della sezione 4. Test: un'istanza con un ingresso scollegato.
- `supply1` e `tri1` valgono 1 senza assegnazioni: se le "forme in più" riscrivono i fili come segnali con valore 0,
  vanno esclusi. Test: `c/sup.sv` dopo quella modifica.

## Limiti di questa revisione
Sonda usata com'è, senza il secondo giro di `llhd-deseq` e senza la tabella di R5: R4 e la tabella le ho valutate solo
leggendo. Non ho rifatto i 27 file di 5.1 né la prova a caso.
