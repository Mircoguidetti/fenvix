# office-hours (gstack): qual è la nostra "luce"?

Data: 15/12/2026. Skill: gstack `office-hours`, fasi 3 (premesse) e 4 (alternative), commit `f0b7675`, sezioni lette e
seguite a mano (gstack non installato in questa sessione). Fonti: `docs/rtl-fpga/PIANO-v3.md`, `HANDOFF.md` (ramo
`claude/agenti`), e i tre documenti precedenti in questa cartella.

Domanda di Mirco (20:16): "Ma cosa ci permette di distinguerci? Per esempio Olix usa la luce."

## Premesse

1. **La "luce" di Olix** è un modo fisico diverso di fare il calcolo (chip fotonico, senza memoria HBM; RIPORTATO dal
   titolo [SiliconAngle](https://siliconangle.com/2026/02/11/photonic-ai-chip-startup-olix-nabs-220m-investment/) e da
   `docs/memos/idee-stile-olix-2026-12-10.md` riga 10). Fa la stessa cosa di Nvidia (inferenza) con un mezzo diverso.
2. **La nostra "luce" è già scritta nel piano:** invece di simulare il chip un pezzo dopo l'altro su una CPU
   (Verilator), o di copiarlo come circuito sulla FPGA (FireSim, VeriFire, emulatori), lo **compiliamo in un programma**
   per migliaia di piccoli processori nostri dentro FPGA affittate (`HANDOFF.md` sezione 2; `PIANO-v3.md` tabella
   "Cosa costruiamo"). Fa la stessa cosa degli emulatori con un mezzo diverso.
3. **Cosa ci dà questo mezzo, rispetto a ciascun concorrente** (tutto da dimostrare; fonte `PIANO-v3.md` "Concorrenti"):
   - contro Verilator: velocità. Obiettivo 3× il miglior Verilator multithread su lr10 = 27,8 kHz. Prova che il metodo
     funziona: Parendi, stesso metodo su chip Graphcore, 4,13× (RIPORTATO).
   - contro FireSim, VeriFire, emulatori: il chip del cliente cambia senza ricostruire l'FPGA, quindi compilazione in
     minuti invece di ore (STIMATO; Manticore, stesso metodo, compila in massimo 16 minuti, RIPORTATO).
   - contro Manticore (ricerca): chip più grandi di una FPGA, su 8 FPGA (da dimostrare in fase 4). **[SUPERATO dal giro
     1: Lotus lo fa già]**
   - contro GEM (NVIDIA, GPU, gratis): **non lo sappiamo.** Il piano lo chiama "il concorrente più pericoloso"; si
     confronta sugli stessi design in fase 4.
4. **[In parte SUPERATA dal giro 1, vedi in fondo]** **Differenza importante con Olix (giudizio, STIMATO).** La luce di Olix è un hardware loro, difficile da copiare. Il
   nostro metodo viene dalla ricerca pubblica (Manticore e Parendi, EPFL, codice aperto): chiunque può leggerlo. Quello
   che resta nostro è averlo fatto funzionare come prodotto: compilatore per chip grandi, 8 FPGA collegate tramite
   l'host (problema aperto, `PIANO-v3.md` "Vincolo F2"), servizio dentro la CI.

## Alternative

- **A. Tenere la "luce" del piano** (compilare il chip in un programma per processori su FPGA). Distingue su velocità e niente sintesi (contro Verilator ed emulatori; non contro Lotus, giro 1). Rischio: GEM su GPU fa lo stesso gratis su hardware che tutti hanno.
- **B. Cercare una "luce" nuova** (un'altra idea di fondo). Contro la regola "niente nuove ricerche su altre idee"
  senza la richiesta di Mirco. Si scarta salvo suo sì.
- **C. [SUPERATA dal giro 1: Lotus lo fa già su 8 FPGA] Rendere difendibile la luce attuale:** il pezzo che la ricerca non ha risolto e che noi risolveremmo per primi è
  **il chip grande su più FPGA affittate** (Manticore si ferma a 1 FPGA; Parendi usa hardware Graphcore). Se la fase 4
  lo dimostra, quello è il nostro vantaggio tecnico.

**[SUPERATA dal giro 1, vale l'esito corretto in fondo] ~~RACCOMANDAZIONE: A + C.~~** La luce c'è già ed è nel piano; il pezzo da rendere nostro è il chip grande su più FPGA, e
la verifica decisiva è il confronto con GEM in fase 4. *Deciso da Claude, da rivedere.*

## Revisore esterno, giro 1: NON PULITO (1 CRITICO, 1 ALTO, 1 MEDIO) e correzioni

1. **CRITICO, accettato dopo verifica.** Alternativa C e premessa 4 ("il chip grande su più FPGA è il pezzo che la
   ricerca non ha risolto") **SUPERATE**. **Lotus** (MIT, ISCA 2026, letto da me,
   [PDF](https://people.csail.mit.edu/sanchez/papers/2026.lotus.isca.pdf)) usa lo stesso metodo: 2.176 piccoli core su
   8 FPGA Alveo U55C, collegate direttamente con fibre ottiche (200 ns tra FPGA). RIPORTATO dalla tabella IV:
   - sui due design Verilog: 116 e 165 kHz contro 4,3 e 2,9 kHz di Verilator parallelo su un server da 128 core (miglior numero di thread per ogni test) (in media 39,4×);
   - contro un emulatore stimato dagli autori a 800 kHz (stima presa da FireAxe, non misurata) è più lento sui design Verilog (0,15× e 0,21×);
   - compila "in secondi" (detto nella conclusione, senza misure); il codice è aperto (lotus.csail.mit.edu); usa un Verilator **modificato** per leggere il Verilog;
   - sistema proprio da circa 86.000 $; nessuna forma d'onda.
   Anche **FireAxe** (Berkeley, ISCA 2024, RIPORTATO dal revisore) divide un chip grande su più FPGA anche in cloud, ma
   con il metodo FireSim (sintesi), non con il nostro.
2. **ALTO, accettato.** Lotus manca tra i concorrenti di `PIANO-v3.md`. Va aggiunto al confronto della fase 4 (decide
   Mirco: questo documento non cambia il piano).
3. **MEDIO, accettato.** FireAxe va aggiunto accanto a FireSim.
4. Olix descritta correttamente (fotonico, senza HBM): confermato dal revisore.
5. "Manticore compila in massimo 16 minuti": RIPORTATO in questa sessione da [arXiv 2301.09413](https://arxiv.org/pdf/2301.09413)
   (tabella 8), non dai file del repo.

## Esito corretto

- **La nostra "luce" non è nostra.** Il metodo (chip compilato in un programma per molti piccoli processori su FPGA) è
  ricerca pubblica e funziona: Manticore su 1 FPGA, Parendi su Graphcore, Lotus su 8 FPGA con 39,4× su Verilog.
  È una buona notizia per la tecnica (il metodo regge) e una cattiva per la difendibilità.
- **Cosa resta di diverso da Lotus (da dimostrare, STIMATO):** (a) FPGA **affittate** su AWS invece di un sistema da
  86.000 $, ma le F2 si parlano solo attraverso la memoria dell'host, molto più lenta dei 200 ns di Lotus; (b) strumenti
  esterni non modificati (Lotus modifica Verilator); (c) servizio pronto dentro la CI, con debug e prezzo chiaro.
- **Giudizio (STIMATO):** oggi la differenza è di prodotto e di accesso (affitto, CI, nessun hardware da comprare), non di
  tecnica.  Non è un motivo per
  chiudere l'idea, ma la domanda "perché il cliente non usa Lotus (codice gratis, ma serve un sistema da circa 86.000 $ con FPGA collegate da fibre)" va risposta con i numeri della fase 4.
- **RACCOMANDAZIONE:** A (tenere il metodo) e aggiungere Lotus e FireAxe al confronto della fase 4. *Deciso da Claude, da
  rivedere.* Se Mirco lo vuole, si può valutare Lotus come base di partenza (è aperto), ma è un cambio di piano: decide lui.

## Revisore esterno, giro 2: PULITO (2 MEDIO, 2 BASSO, corretti)

Manticore su 8 FPGA marcato superato; A limitata a Verilator ed emulatori; tolta l'analogia Neon/Postgres; costo hardware di Lotus; "in secondi" e 800 kHz etichettati.
