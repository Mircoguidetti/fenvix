# Revisore esterno (seconda opinione): opzione pacchi, codice, prove e risultati (22/12/2026)

Commit 501830a8, ramo claude/agenti. Ho ricevuto solo i file e la domanda. Non ho letto niente in `gstack/`.

**Esito: PULITO.** Zero CRITICO, zero ALTO. Ci sono 1 MEDIO e 1 BASSO, tutti e due sulle prove: 4 mutanti
realistici sfuggono a `prova_pacchi`. Non ho trovato nessun programma sbagliato e nessun errore fuori dai casi descritti.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito su questa macchina, Python del venv con `-I`, temporanei in `/tmp/rev08b.6XPt/`):**
  - letti `compila_pacchi.py`, `prova_pacchi.py`, `mutanti_pacchi.py`, `prova_c64.py`, `RISULTATI-PACCHI.md`. Letti
    anche i file che usano: `a2/impacchetta.py`, `a2/misura.py` (`padroni_pacchi`, `fissa_per`) e, della fase 2,
    `anticipa.py`, `catene_mux.py`, `dividi_fpga.py`, `compila_fpga.py` e `fnx.py`;
  - `prova_pacchi.py 30`: `PROVA PACCHI: OK` (58 s);
  - 8 mutanti miei di `compila_pacchi.py`, ognuno con tutta `prova_pacchi` a N = 150. Ne prende 4, 4 sfuggono
    (sotto);
  - casi validi che la prova non genera, sul codice com'è: contatore `interno`, indice con zeri davanti, indice
    doppio (`count` e `count_0`), nome fuori regola. 35 circuiti per caso: tutti compilano e sono giusti;
  - fuzz su 800 circuiti, con parametri fuori da quelli della prova: F da 2 a 8 (anche 3, 5, 6, 7), alfa 0,25, 1
    o 3, i casi del punto prima mescolati ai "cattivi" di `circuito_con_contatori`, catene e `solo_tagliate` a
    caso, divisione KaHyPar, funzione o oggetto. Ho fatto tutti i controlli della prova: d0 attesa,
    `esegui` contro l'interprete, `fpga_giusta`. Risultato: **800 giusti, nessun errore**;
  - le prove di A2 passano: `a2/prova_impacchetta.py`, `a2/prova_misura.py` e `a2/prova_controllo.sh` dicono OK;
  - i numeri del documento coincidono con le uscite salvate: `prova-pacchi.txt`, `mutanti-pacchi.txt`,
    `c64-k96.txt` e `c64-k80.txt`. Coincidono anche con `risultati/a2-misura/A2-k96-a-a0.txt` e
    `A2-k80-a-a0.txt`: VCPL 4.605 e 5.266, km1 114.519, parole 20.165, 140 registri nuovi, 603 s.
- **NON verificato:**
  - `prova_c64.py`: non l'ho rifatta, come chiesto. Ho solo confrontato le uscite salvate;
  - `prova_pacchi.py 1000` e `mutanti_pacchi.py 150` non li ho rifatti per intero. Ho rifatto
    `prova_pacchi.py 30`, e tutta la prova a N = 150 sotto ognuno dei miei 8 mutanti. I 4 mutanti sfuggiti
    passano, quindi anche la prova passa a N = 150;
  - il modello C++ e chip veri diversi dal 64 core.

## Rilievi

### MEDIO 1: 3 mutanti realistici sfuggono. La prova non genera mai contatori interni, indici con zeri o nomi fuori regola

`circuito_con_contatori` crea solo nomi `b<n>/tl2axi4/count` e `b<n>/tl2axi4/count_<k>`, senza `interno`. Ho contato
i circuiti dei semi di `prova_contatori` (10.000-10.999) e di `casi_apposta` (50.000-50.299): 39.439 contatori,
**0 fuori regola, 0 con zeri davanti, 0 interni, 0 indici doppi**.

Il docstring di `prova_pacchi.py`, alle righe 15 e 269, dice che `casi_apposta` prova anche un "nome fuori regola".
Non è vero. Il solo nome fuori regola della prova è `x/tl2axi4/count_pacco_0`, nel caso dei nomi riservati, dove
`ErrorePacchi` è atteso comunque.

Prova: ho cambiato `compila_pacchi.py` nel processo e lanciato tutta `prova_pacchi` (`prova_spenta`,
`prova_contatori`, `casi_apposta`) a N = 150:

| mutante | cambio | esito della prova | effetto su circuiti validi (10 circuiti per caso) |
| --- | --- | --- | --- |
| zeri | in `bus_ignorati`: `if zeri or len(set(idx))` → `if False or len(set(idx))` | **SFUGGE** (200 s) | 9 su 9 si fermano: `ErrorePacchi: impacchettamento: b0/tl2axi4/count_01: indice con zeri davanti` |
| fuori regola | in `bus_ignorati`: `ign.add(n); continue` → `continue` | **SFUGGE** (205 s) | 9 su 9 si fermano: `ErrorePacchi: ... b0/tl2axi4/countX: contiene tl2axi4/count ma non segue la regola dei nomi` |
| interno | in `non_accettati`: `no = {i for i in ids if f.regs[i]['interno']}` → `no = set()` | **SFUGGE** (203 s) | 6 su 9 si fermano: `ErrorePacchi: ... b0/tl2axi4/count_1: contatore interno` |

Senza mutanti, gli stessi circuiti compilano e sono giusti (35 su 35 per caso). Il codice com'è quindi è giusto:
manca la prova. Con uno di questi errori, l'opzione si fermerebbe con `ErrorePacchi` su circuiti validi, fuori dai
due casi di nomi riservati che il documento descrive. La prova direbbe comunque OK.

Voto MEDIO e non ALTO: non c'è un programma sbagliato. L'errore si vedrebbe subito, perché l'opzione si ferma e
si usa `pacchi=False`. Il 64 core non ha nessuno di questi nomi: `bus_ignorati 0`, `non_accettati 0`.

Correzione suggerita: in `circuito_con_contatori` con `cattivi=True`, a volte un contatore `interno`, un indice
`_0<k>`, un doppio `count` più `count_0` e un nome fuori regola. Poi il controllo che ognuno di questi casi sia
comparso almeno una volta, e i 3 mutanti in `mutanti_pacchi.py`. Il mutante del controllo dei doppi
(`len(set(idx)) != len(idx)`) invece è equivalente: un doppio rende già `sorted(idx) != list(range(len(idx)))`.

### BASSO 1: alfa non si prova mai, e il mutante che lo ignora sfugge

`prova_pacchi` non passa mai `alfa`. Ho provato questo mutante: in `compila_fpga_pacchi`, `kw.get('alfa', 1.0)` →
`1.0`. Risultato: **SFUGGE** (201 s, N = 150).

Effetto, su 30 circuiti con contatori e `alfa=0.25`:

- codice com'è: d0 uguale a `dividi_fpga(anticipa(catene_mux(f)), F, alfa=0.25)` in 30 su 30;
- con il mutante: d0 diversa in **14 su 30**.

Con il mutante, l'opzione non dividerebbe più "come lo dividerebbe `compila_fpga`" (docstring, passo 1). Lo
farebbe in silenzio, senza errore. `alfa` si usa nella fase 2 (`fase2/analisi/misura_fra_fpga.py:36`).

Voto BASSO: il codice com'è è giusto (anche nel mio fuzz con alfa 0,25 e 3), il valore di difetto è 1 e il 64 core
non cambia. Correzione suggerita: in `prova_contatori`, a volte alfa ≠ 1 e il confronto con
`dividi_fpga(g0, F, alfa=alfa)`.

## Punti

**Confermati:**

- `pacchi=False` chiama solo `compila_fpga`. La prova 1 lo controlla, e il mutante "spenta con catene spente" è preso.
- Il codice è giusto anche fuori dai parametri della prova: nessun programma sbagliato, nessun errore che non sia
  `ErrorePacchi`, nessun `ErrorePacchi` fuori dai nomi riservati. Su 800 circuiti fuzz, d0 è sempre quella attesa e
  l'esecuzione è uguale all'interprete. Ragionamento sul perché regge:
  - i coni di `dividi_fpga` si fermano ai registri: impacchettare cambia solo i coni dei registri nuovi, che
    restano nella FPGA dei loro contatori, e quelli dei next dei registri `anticipa/` che passano per un contatore
    (A* legge il next di tutto il pacco). Questi ultimi sono esclusi da `nell_indirizzo`;
  - l'ordine delle letture anticipate resta lo stesso fra `catene_mux(f)` e `catene_mux(h)`, perché gli extract
    vanno prima delle operazioni e i concat dopo.
- Altri 4 mutanti miei sono presi:
  - `anticipa/<n>` ordinati come stringa: `ErroreDividiFpga`;
  - controllo dei nomi riservati solo sui registri: `Sbagliato: nome riservato anticipa/22`;
  - scritture controllate solo sul dato: `ErrorePacchi`;
  - `nell_indirizzo` solo sul registro diretto, senza seguire il cono: `ErroreDividiFpga`.
- Tutti i numeri del documento (prova 1000, mutanti 16 su 16, tabella del 64 core, tempi e memoria) coincidono con
  i file salvati.
- Le prove di A2 passano.

**Corretti:** nessuno. Come chiesto, non ho cambiato file del repo.

**Aperti:** MEDIO 1 e BASSO 1, tutti e due nelle prove. Il codice di `compila_pacchi.py` non va cambiato.

## Comandi

```
/home/claude/strumenti/venv/bin/python -I lab/rtl-fpga/fase3a/pacchi/prova_pacchi.py 30     # PROVA PACCHI: OK
/home/claude/strumenti/venv/bin/python -I /tmp/rev08b.6XPt/mut.py <mutante> 150             # tabella sopra
/home/claude/strumenti/venv/bin/python -I /tmp/rev08b.6XPt/effetto.py <mutante>             # effetto sui circuiti
/home/claude/strumenti/venv/bin/python -I /tmp/rev08b.6XPt/casi.py                          # codice com'è: 35/35 x 4
/home/claude/strumenti/venv/bin/python -I /tmp/rev08b.6XPt/fuzz.py 0 800                    # 800 giusti
/home/claude/strumenti/venv/bin/python -I /tmp/rev08b.6XPt/conta.py                         # 0 interni/zeri/fuori regola
```

I mutanti di `mut.py` sono sostituzioni di testo nella sorgente di una funzione di `compila_pacchi`, ricompilata
nel processo. Non cambia nessun file. Le sostituzioni sono quelle scritte nella tabella e nel testo sopra.
