# gstack plan-ceo-review: piano della pagina Simulation v2 (23/12/2026)

Modo: HOLD SCOPE, senza domande (scelte segnate "deciso da Claude, da rivedere"). Rivisto: `PIANO.md`, ramo `claude/agenti` a
`06f84c77`. Skill letta dai file, non installata. "Non ancora costruito" non è contato come difetto: la pagina descrive il prodotto finito.

## Le due risposte

**1. Può partire adesso? Sì.** Nessuna collisione. 0 critici, 2 alti: riguardano la figura e si correggono nel piano prima di disegnarla.
**2. Risponde a quello che ha chiesto Mirco? Sì nella struttura** (niente hero, niente bottoni in apertura, un visual che
spiega). **Ma la figura contraddice i documenti in due punti:** lo scambio dopo il lavoro (A1) e il testbench a ogni ciclo (A2).

## Controllo di partenza

| Controllo | Esito |
|---|---|
| `git fetch`, poi `git log -1 origin/claude/agenti` | `06f84c77`, 16:43:59 UTC: uguale al worktree, niente da unire |
| `git ls-tree origin/claude/agenti docs/rtl-fpga/vendita/landing/` | `simulation-v2` non c'è: cartella nuova. Zero anche negli altri 7 rami remoti |
| Home letta a `2a69735a` | è ancora l'ultimo commit su `home-v3-opus/`; nessuna differenza fra quel commit e la punta del ramo |
| Chi altro scrive in `landing/` | `home-v3-opus/` (ultimo 16:29) e `simulation/` (ultimo 16:36, bozza bocciata). Nessuno tocca `simulation-v2/` |
| `fenvix-landing`, `origin/main` | ultimo commit `f12e1f1` del 16/12; il piano non lo tocca |
| Workflow | filtrano solo file di `lab/rtl-fpga/` e `verilator-veloce.yml`: il push della pagina non li fa partire |

Non verificato: modifiche non ancora caricate in altre sessioni; il sì di Mirco al passo, che il piano non riporta (lo conferma il coordinatore).

## Rilievi
**A1. ALTO. La figura mette lo scambio dopo il lavoro; il motore scelto lo fa durante.**
- Prova: `PIANO.md:15` "Poi lo scambio dei valori fra le FPGA". `PIANO-v4.md:400`: il core v4 "manda e riceve mentre calcola".
  Calcolare e poi scambiare è la strada A, non scelta (`PIANO-v4.md:462-463`). È la figura principale.
- Correzione: i valori partono dalle righe mentre lavorano, passano dalla memoria della macchina e arrivano alle altre fasce.
  Niente colonna "scambio" separata; alla fine una linea sola: tutti hanno finito, comincia il ciclo dopo.
  Il passaggio dalla memoria della macchina è giusto (`PIANO-v4.md:55`).

**A2. ALTO. Il testbench interviene a ogni ciclo: è il caso lento, mostrato come normale accanto a 5,5x.**
- Prova: `PIANO.md:13-16` apre e chiude ogni ciclo con il testbench sulla CPU. `PIANO-v4.md:58`: la velocità vale se "il banco di prova
  non interviene a ogni ciclo". `PIANO-v4.md:538-539`: con il banco a ogni ciclo si scende a 1,25-2,3x (cocotb) e 1,4-2,1x (UVM), STIMATO.
- Correzione: il testbench scrive gli ingressi, il chip corre da solo per molti cicli, il testbench rientra quando serve. La
  figura ingrandisce **uno** di quei cicli. Nella sezione 6 del piano: più il testbench interviene, meno si guadagna.

**M1. MEDIO. "Una riga è un processore", ma le righe sono decine e i processori centinaia.**
- Prova: `PIANO.md:14` contro `PIANO.md:19` ("centinaia di processori per FPGA, in scala di numero"); 266 per FPGA in `PIANO-v4.md:49`,
  cioè 2.128 su 8. Non ci stanno in una schermata alta 900 px.
- Correzione: scrivere nella figura che è un campione dei processori di ogni FPGA. La scala vera sta solo nella sezione 4.

**M2. MEDIO. "Pochi thread di una CPU" non è vero, e la scala da sola inganna.**
- Prova: `PIANO.md:19`; il miglior Verilator su lr10 usa 28 thread (`TESTI.md:55`, RIPORTATO). 2.128 / 28 = 76: chi guarda
  si aspetta 76x e legge 5,5x.
- Correzione: disegnare 28 thread e dire accanto che ogni processore è molto più semplice e lento di un core di CPU.

**M3. MEDIO. Manca il disegno per il telefono.**
- Prova: `PIANO.md:13,16` tempo in orizzontale e testo nella stessa colonna; `PIANO.md:47` 360 px senza scorrimento laterale.
  Con 4 parti e margini di 16 px restano (360 - 32) / 4 = 82 px a colonna: il testo non è leggibile.
- Correzione: sotto 768 px il tempo va dall'alto in basso, con il testo accanto o sotto ogni parte (deciso da Claude, da rivedere).

**M4. MEDIO. Tabella e uscita del comando non hanno contenuto né fonti: è dove si può scrivere una cosa falsa.**
- Prova: `PIANO.md:18,20,21` danno solo i titoli. Esempio che manca: i registri che non arrivano a nessuna uscita si tolgono e
  "non si possono più guardare nel debug" (`PIANO-v4.md:54`). Nessuna prova in `PIANO.md:45-54` controlla le affermazioni.
- Correzione: elencare le righe della tabella con file e riga. L'uscita di `fenvix run` è un esempio e i suoi numeri devono tornare con 5,5x.
  La velocità si scrive come nella home: circa 5,5x, SoC grandi, contro il miglior Verilator multithread (`home-v3-opus/index.html:69,129`).

**M5. MEDIO. "Ogni collegamento ha una destinazione", ma non dice quale.**
- Prova: `PIANO.md:21,52`. Le altre pagine non esistono; il menu copiato usa ancore della home (`#compiler`, `#ci`,
  `home-v3-opus/index.html:45-57`) che in questa pagina non ci sono.
- Correzione: puntare alle stesse sezioni della pagina privata della home, come diceva `simulation/PIANO.md` §1 (deciso da Claude, da rivedere).

**B1. BASSO. Nessun limite all'altezza della figura.** Mirco: il visual non deve prendere tutta la prima schermata; `PIANO.md:48` chiede solo che si
veda tutto. Correzione: figura al massimo circa metà dell'altezza a 1440x900 (deciso da Claude, da rivedere).
**B2. BASSO. "Get started" resta nel menu copiato** (`home-v3-opus/index.html:57`), quindi si vede in apertura. Correzione: tenerlo,
il menu è uguale in tutto il sito, e dirlo a Mirco mostrando la bozza (deciso da Claude, da rivedere).
**B3. BASSO. Il contatore dei cicli c'è già nella home** (`home-v3-opus/js/track.js:45`), quindi `PIANO.md:24` "nessuno si ripete" non è esatto.
Correzione: toglierlo; basta la luce che passa.
**B4. BASSO. Mancano due prove:** testo alternativo della figura (il canvas non si legge con uno screen reader) e fluidità
su telefono (c'era in `simulation/PIANO.md` §4: sotto 20 ms con CPU rallentata 4 volte). Correzione: aggiungerle alla sezione 4.

## Ordine di lettura della pagina
Titolo e 3 righe → figura con spiegazioni → comando e uscita → perché è più veloce → uguale / diverso → quando usarlo → altre pagine.
L'ordine funziona: prima cosa succede, poi come si usa, poi perché, poi i limiti. Ambito tenuto com'è: niente aggiunto né tolto.
Non si applicano: errori e recupero, dati, sicurezza (salvo i segreti nel diff, già previsto), osservabilità, rilascio (pagina statica privata).

**Verdetto: PUÒ PARTIRE**, correggendo A1 e A2 prima di disegnare la figura e M1-M5 nello stesso passaggio. 0 critici, 2 alti, 5 medi, 4 bassi.
