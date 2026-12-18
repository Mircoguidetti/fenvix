# Revisore esterno, giro 1: controllo del piano v4 (18/12/2026)

Revisore: istanza di Claude nuova, con solo i file e la domanda. Nessun file toccato tranne questo.

Domanda: il controllo (`CONTROLLO.md`, sezione 11 di `PIANO-v4.md`, programmi in `lab/rtl-fpga/controllo-piano/`)
è vero e completo? Le citazioni dicono quello che il documento afferma? Manca qualche idea o decisione? Le
affermazioni forti sono provate? I numeri escono dai programmi?

## Esito: PULITO

Zero CRITICO, zero ALTO provati. 3 MEDIO, 3 BASSO.

## Cosa ho controllato, e regge

- **Numeri dai programmi.** Rifatti tutti:
  - `python3 conta_stati.py CONTROLLO.md` e `awk -f conta_stati.awk CONTROLLO.md` danno APERTO 3, FATTO 8, FUORI 17,
    MANCA 17, PIANO 9, SUPERATO 4, totale 58: uguale al testo e a `risultato_conta_stati*.txt`. (Senza argomento
    `conta_stati.py` si ferma con IndexError: va solo usato con il file.)
  - `python3 somma.py` dà 23,5 e 33,0, come `somma.awk`.
  - `calendario.py` e `calendario_awk.sh` danno fine 91,0 (caso alto) e 89,0 (`minimo/`); il piano di base
    (`lab/rtl-fpga/piano-v4/calendario.py`) dà 86,5. Spostamento 2,5-4,5: giusto. Il cammino critico passa da C1 e
    C6b, come scritto.
- **Esecuzione selettiva 1,00 su D: provata.** `esecuzione-selettiva/RISULTATO.md` r. 114 ("per D solo 1,00") e
  r. 132; in più r. 255: "il guadagno selettivo non vale per D, che non ha giri (misurato 1,0001)". Il compilatore
  della fase 2 è D: `fase2/FRA-FPGA.md` r. 85 ("Divisione fra FPGA con copia ... come RepCut"), ISA: `XSEND` una
  volta per Vcycle (`contratti/ISA.md` r. 110). Il controllo la etichetta STIMATO: è prudente, non sbagliato.
- **Debug A e B già provati in fase 2: provato.** `fase2/RISULTATI-fase2.md` r. 28 ("fatto (FST non riletta)");
  `lab/rtl-fpga/fase2/risultati/debug-b.txt` ha B1 e B2 passati (PicoRV32, valori diversi 0, guasti presi).
  `DEBUG-B.md` r. 19 dice "VCD identica byte per byte ... fili compresi".
- **Nessuna via per leggere lo stato dei core dall'host: regge.** `memo-debug-v4.md` r. 61-63: "nel piano non è
  scritto, va messo nel progetto del core (fase 3)". `PIANO-v4.md` r. 362 parla solo di "CL, DMA, caricamento delle
  istruzioni"; r. 467 e r. 471 dicono che su FPGA l'host scrive solo ingressi e scambi. `grep -n -i debug PIANO-v4.md`
  trova solo le righe nuove della sezione 11. L'ISA (§6) dice dove sta lo stato, non come l'host lo legge sulla FPGA.
- **Gemmini misurato prima del riparto dei registri: provato.** `git show -s` 35211c7 = 17/12 17:25, 9407c5b = 17/12
  19:17; `git merge-base --is-ancestor 35211c7 9407c5b` dà 1 (non antenato) e `git ls-tree -r 35211c7` non contiene
  `lab/rtl-fpga/fase2/compilatore/registri.py`, che c'è in 9407c5b.
- **Verilator a due stati: provato.** Scaricato `docs/guide/languages.rst` dal ramo master di verilator: r. 263
  "Verilator is mostly a two-state simulator, not a four-state simulator."
- **Copie in `/mnt/project-files/`:** confrontate con `diff`: tutte uguali al repo tranne `testbench-clienti/STIMA.md`
  (5 righe), come scritto.
- **Citazioni a campione** (circa 70 righe in 25 file: sovrapposizione, esecuzione-selettiva, idee-fable, verifica-fable,
  capacita, provider, vendita, concorrenti, aziende-ai, aziende-ai-revisione, testbench-clienti, fase1, fase2, PREZZI,
  PIANO-v4): dicono quello che il controllo afferma, salvo i punti sotto.

## Rilievi

### M1. MEDIO: O5 e O8 sono decisioni di Mirco, il controllo le fa decidere da una misura e non le elenca

- Fonte: `capacita/CAPACITA.md` r. 279 (O5, programma condiviso): colonna costo "decisione di Mirco"; r. 281 (O8,
  memoria dati diversa per core): "decisione di Mirco per il cambio".
- Il controllo, `CONTROLLO.md` r. 233: "Le tre scelte si decidono con queste misure (regola del progetto: i punti aperti
  si decidono con una misura)". La sezione 3 (D1-D4) non le contiene, e r. 36 conta "3 sono decisioni aperte di Mirco,
  più una quarta".
- Correzione: in C4 la misura resta, la scelta della forma del core (O5, O8) va fra le decisioni di Mirco in §3.

### M2. MEDIO: il risultato di Verilator sulle macchine GitHub è segnato "nessun lavoro di piano", ma ha due punti aperti e tocca il traguardo

- Fonte: `lab/rtl-fpga/verilator-veloce/RISULTATI.md` r. 35: sul Rocket a 64 core Verilator va 1,85 volte più veloce
  sulla EPYC di GitHub che sulla macchina vecchia (Rocket grande 1,62); r. 47-53 "Cosa resta aperto, con la soluzione":
  Verilator multithread (0 €) e CPU da banco (con il sì di Mirco).
- Il controllo, tabella r. 149 (riga 57): "FATTO ... nessun lavoro di piano".
- Perché conta: il traguardo del piano è 3 × 9,27 kHz = 27,8 kHz su lr10, Verilator multithread di Parendi su una
  macchina sua (`PIANO-v4.md` r. 41). Se il Verilator del cliente su una CPU nuova va più veloce, il 3× contro il
  cliente scende. Il controllo non lo dice e non mette i due punti aperti né in tabella né nel piano. (Un confronto
  con Verilator è già nella fase 4, r. 414, ma non su CPU nuove né con questa misura.)
- Correzione: riga 57 da FATTO a FUORI o MANCA con il motivo, e una riga per i due punti aperti.

### M3. MEDIO: "1,095 con programmi veri" dice più della fonte

- Il controllo, r. 58 e r. 80: "MISURATO 1,095 con programmi veri".
- Fonte: `idee-fable/RISULTATI-RISVEGLIO.md` r. 19: "NON verificato: una suite di test vera (per esempio i test ISA di
  RISC-V)"; r. 26: "Ogni programma che gira dalla RAM, come uno vero". I carichi C0-C8 sono programmi scritti per la
  prova che girano dalla RAM, non programmi veri.
- Conta perché è l'argomento del punto 4 ("da CEO non sono d'accordo"). Correzione: "con 11 carichi che girano dalla
  RAM come programmi veri (suite di test vera non provata)".

### B1. BASSO: la stima di C6 non torna con la sua tabella

- `CONTROLLO.md` r. 255 e `PIANO-v4.md` sezione 11: C6 "0,5-1,5 g". La tabella di C6 (r. 262-263): a 0,5 g + b 0,5-1 g
  = 1-1,5 g. `minimo/lavori.csv` ha C6a 0,5 + C6b 0,5 = 1,0.
- Le voci C1-C9 come sono scritte in testo, nel caso basso, fanno 2,5+5+1,5+1+8+0,5+2+1+1,5 = 23,0; il programma dà
  23,5 (con C6 = 1,0). Il totale del programma è giusto, la riga di C6 no. Correzione: "1-1,5 g".

### B2. BASSO: la prova gratuita del cliente non è nella tabella

- Fonte: `vendita/COME-VENDERE.md` r. 211 ("Nostro cloud (C) per la prova gratuita su design pubblici") e r. 227-232
  (la prova gratis del Marketplace c'è solo per i prodotti a ore; "La scelta è di Mirko insieme al prezzo").
- Nel controllo nessuna riga la nomina (`grep -n -i "prova grat" CONTROLLO.md` trova solo le righe del debug). In parte
  coperta da riga 51 e C0 (il prezzo), perché `studi/prezzi/PREZZI.md` r. 285-286 la richiama. Correzione: dirlo
  nella riga 51 o in C0 ("prezzo e prova gratuita").

### B3. BASSO: una citazione spostata di una riga

- `CONTROLLO.md` r. 100 e r. 192 citano `memo-debug-v4.md` r. 146: la riga 146 è vuota; "Le parti vere (FPGA, host,
  DPI) vanno stimate dentro le fasi 3-5" è alla r. 145.

## Cosa non ho verificato

- Non ho letto tutti i rapporti gstack delle cartelle, né tutte le righe di ogni file: le citazioni sono a campione
  (circa 70). Le durate C1-C9 sono stime, non controllabili con un programma.
- Non ho controllato le porte delle URAM (il controllo lo dichiara NON VERIFICATO) né i sorgenti di Lotus.
