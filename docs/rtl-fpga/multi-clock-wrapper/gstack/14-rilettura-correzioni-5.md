# Revisione breve 6, commit bbe5599f. Esito: PULITO (0 critici, 0 alti, 0 medi, 4 bassi)
Prove in `/tmp/rev-short-6` (python = `venv/bin/python -I`). Repository non modificato (`git status` vuoto).

## 1. Il messaggio nuovo è vero e il consiglio funziona? Sì, con due imprecisioni
`python -I t1.py` → `t1.out`: `mix.v`, chip contro guscio, 4 banchi (rst dichiarato 0 o 1; due ordini dei blocchi), primo fronte a 0 o a 5, 13 forme di reset: 104 corse, 0 differenze (dove il guscio si ferma, fino alla fermata).
- Dichiarato a 1: STOP, vero. `rst = 1` nell'istante del primo fronte (a 0 e a 5): STOP, vero. Impulso 1..2 prima del fronte a 5: STOP, vero.
- Consiglio vecchio (`rst=0; rst=1;`) con il fronte a 0: STOP. Consiglio nuovo (dichiarato 0, `#1 rst=1`, tenuto fino a 22): uguale al chip fino in fondo, con il fronte a 0 e a 5.
- C++ (`m.cpp`): rst a 1 prima del primo `eval`, o nello stesso `eval` del fronte: STOP con questo messaggio, vero. rst alzato in un `eval` suo prima del fronte: 16 righe uguali su 16.

**BASSO 1.** Reset tolto con `=` proprio sul primo fronte: `rst=0; #1 rst=1; #4 rst=0;`, fronte a 5.
`decl=0 order=0 clk@5 [0, 1 at 1, = 0 at 5] ... STOP@5 the asynchronous reset rst is 1 from its declaration, or ...`
Nessuna delle tre cause lo dice: è tolto *nello stesso istante*, non "before it". E "keep it until then" è quello che il banco fa già. Con `<=` a 5 passa ed è uguale. Correzione: "keep it until after that edge (or take it away with `<=`)".

**BASSO 2.** Se il primo fronte è al tempo 0, "before that edge (for example after #1)" si contraddice: `#1` viene dopo quel fronte. L'esempio funziona, ma il reset va tenuto fino al fronte *seguente*. Seguendo alla lettera "until then":
`decl=0 order=0 clk@0 [0, pulse 1..2] ... STOP@2 the asynchronous reset rst changes twice between two active edges`
Si ferma con un messaggio chiaro, nessun valore sbagliato.

## 2. I testi di FAULTS ci sono una volta sola? Sì
`python -I faults.py` → `23 faults 32 texts 0 bad`. Contati nel file di partenza e anche dopo le sostituzioni precedenti dello stesso guasto; numero di testi vecchi e nuovi uguale.
Non ho lanciato i guasti: che ognuno faccia fallire la sua prova qui NON è verificato.

## 3. Le frasi cambiate di PIANO.md sono vere? Sì, con due imprecisioni
- Reset attivo alto al tempo 0: vero (STOP con il fronte a 0; con `#1`, o con il primo fronte a 5, uguale al chip). Passa anche `rst <= 1`, che la frase non dice.

**BASSO 3.** "Al tempo 0 passano i valori dati negli `initial`, tranne un reset attivo alto ... che sale": non è l'unica eccezione. Con un fronte al tempo 0 si ferma anche un reset che *scende* in un `initial`:
`decl=0 order=0 clk@0 [rst 0, rst_n falls at 0] ... STOP@0 the input rst_n changes with = at the same instant as an edge` (`rst_n` dichiarato 1, poi 0)
`decl=1 order=0 clk@0 [0, #1 1, kept to 22] ... STOP@0 the input rst changes with =` (`rst` dichiarato 1, poi 0)
Correzione: "tranne un reset che cambia nello stesso istante del primo fronte, se il suo valore di reset è diverso da quello iniziale".

**BASSO 4.** Uscita vecchia di Verilator "vista una volta": è un solo banco, ma non un caso solo. `python -I old5.py` sui risultati già salvati in `/tmp/rev-ext-5/b` (banchi non rilanciati):
`f_clkblk: intervals different 63, max length ns 9` · `v_noin: 71, max 4` · `v_pf` (`--public-flat-rw`), `v_O0`, `v_skew0` (`output #0`): 0
Il resto della frase è confermato: pochi nanosecondi, solo con l'ingresso lontano dal fronte, sparisce con le due opzioni. Correzione: "visto in un banco solo, decine di volte".

## 4. Altro che cambia il comportamento? No
- Guscio di `mix` fatto con il commit prima (`old/`, `gold/`) e con questo: `.cpp` identico; `.sv` identico tolti il testo del messaggio e il percorso della cartella; `.fnxm` con lo stesso sha256. La condizione dell'`if` non cambia nel diff.
- In `lab` cambiano solo `multi_clock.py` (il testo) e `prova_faults.py` (i testi dei guasti, più un guasto nuovo).

**PULITO**
