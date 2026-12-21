# G0 e U0: revisore esterno, giro 2 (21/12/2026)

Cosa ho rivisto: `lab/rtl-fpga/g0-u0/` al commit `6724e0e4`, soprattutto `RISULTATI.md` e `risultati/`, contro
`docs/rtl-fpga/PIANO-v4.md` r. 453-475 (G0 e U0) e `lab/rtl-fpga/testbench-clienti/velocita.py`. Ho usato i binari
già costruiti in `/home/claude/g0u0-giro2` (solo lettura). Le mie prove sono in `/tmp/rev2/`, fuori dal repo. Nessun
file del repo è cambiato, tranne questo. Nessun commit.

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO)

Le affermazioni principali reggono. Le ho controllate con le prove qui sotto. Due prove nuove le rafforzano.

## Risposte alle domande

**(a) Il guscio si comporta come il chip, e i controlli fermano un guscio sbagliato: Sì.**
- L'impronta mescola gli stessi bit di `banco_pico.usate()`. A ogni ciclo dopo il reset: `trap` e `mem_valid`. A ogni
  accesso nuovo: indirizzo, `mem_wstrb` e i byte scritti di `mem_wdata` (`pico_pkg.sv` r. 115 e 125, `tb_base.sv`
  r. 315 e 329, `solo_motore.cpp` r. 39 e 45).
- **Prova nuova 1, più forte di quanto scritto.** Ho fatto un banco (`/tmp/rev2/tb_tutto.sv`, copia di `tb_base.sv`)
  che mescola **tutti** i bit delle 6 uscite a ogni ciclo dopo il reset, anche `mem_instr`, `mem_addr` e `mem_wdata`
  interi. Chip in Verilator e guscio danno la stessa impronta: `2ad52ee366997e52` tutti e due, e `G0 base: OK`. Le 6
  uscite sono quindi uguali in ogni bit e in ogni ciclo, non solo nei bit che il banco legge.
- **Prova nuova 2, un solo bit in un solo ciclo.** Guscio (`/tmp/rev2/guscio_una.cpp`) con `mem_valid` = 0 in un
  solo ciclo, il 50.000° ciclo di risposta. Il firmware finisce uguale (621533 cicli, `"ok\n"`, 3331305460). Ma
  l'impronta cambia (`34f2d2db5d038443`) e il banco esce con 1 (`G0 base: ERRORE`). Quindi anche l'errore più piccolo
  viene fermato.
- `prove_rotte.sh` con un guscio buono (`gus-base`) passato come "rotto" scrive `PASSA` ed esce con 1. Con
  `set -e`, `rifai.sh` si ferma.
- `misura.sh` sulle varianti `sottile-base` e `sottile-uvm17` scrive `ERRORE(uscita 1)` e `ERRORE`.
  `analisi.py` e `analisi.awk` sul file che ne esce si fermano con 1.
- Ho cambiato un solo carattere dell'impronta in una riga di `misure.csv`: `analisi.py` e `analisi.awk` escono tutti
  e due con 1. Stessa cosa con un esito cambiato in `ERRORE`.
- `analisi.py` e `analisi.awk` rilanciati su `risultati/misure.csv` danno file identici ad `analisi.txt` e
  `analisi_awk.txt` (`diff` vuoto).

**(b) Costo del banco: misurato e calcolato bene.**
- I conti tornano dalle 35 righe di `misure.csv`. Lo scarto fra la corsa più lenta e la più veloce va dall'1,20%
  (`gus-uvm20`) al 5,95% (`rtl-base`). Calcolato sulla media, il massimo è 5,71%, come scritto.
- Avvio del programma: un binario UVM senza firmware arriva alla `UVM_FATAL` di `build_phase` in 0,019-0,020 s. Diviso
  per 621533 cicli fa 0,03 µs per ciclo, trascurabile rispetto a B = 9-12,6 µs.
- Le tre corse in `storico/` e quella di oggi danno 8,99-12,40, 9,07-12,63 e 9,02-12,58 µs, come scritto.

**(c) Velocità su lr10: segue dai dati con la formula di `velocita.py`.**
- La formula è `rel(1, B, rt) = (T_VER + B) / (T_NOI + B + RT)`, uguale a `velocita.py` r. 22-23.
- Ricontrollo a mano: UVM 2017 modo 1 a RT 0 dà 116,89/44,99 = 2,60. UVM 2020 modo 2, con G e RT 10, dà
  120,45/59,38 = 2,03.
- Anche gli altri numeri tornano: 26,97/12,58 = 2,14 e 26,97/9,02 = 2,99 ("2,1-3 volte"); 107,87/12,58 = 8,6 e
  107,87/9,02 = 12,0; con il banco a 16,35 µs, 2,37.
- Etichette: B è MISURATO; T_VER è RIPORTATO (Parendi, su un'altra macchina); T_NOI e RT sono STIMATI; la quota e la
  velocità sono STIMATE. Il banco piccolo e le macchine diverse sono scritti nella parte "cosa NON ha verificato" e
  nella risposta in breve. Vedi B1 per un dettaglio.

**(d) U0: fatto come scritto.**
- Nei log di `/home/claude/g0u0-giro2`, rtl-17 contro gus-17 e rtl-20 contro gus-20 danno righe dello scoreboard
  identiche, **anche con i tempi**. Tutte e due le coppie hanno lo stesso numero di confronti di orig (9 per UVM 2017,
  10 per UVM 2020), con le stesse lunghezze.
- `size()` contro `used()`: corretto (`uvm_tlm_fifos.svh` r. 93 e 102).
- `rotto-17` e `rotto-20` escono con 1, come scritto.

**(e) Cosa manca rispetto al piano (r. 466-467).** Tutto questo è già dichiarato in `RISULTATI.md`:
- il banco di G0 è un banco nostro, non quello di U0;
- un solo agente;
- solo le 6 uscite che sono registri, e niente uscite combinatorie (G3);
- niente X, niente chip con più clock, niente Verilator multithread con il banco, niente FPGA.

In più, non scritto: gli ingressi `pcpi_*` e `irq` sono legati a 0 nei banchi (`tb.sv` r. 243, `tb_base.sv`
r. 289). Quindi la strada del guscio per quegli ingressi non è mai provata con valori diversi da 0. Il testo non
dice il contrario.

## Errori trovati (tutti BASSO)

**B1. La forchetta 2,03-2,60 usa lo stesso B su tutti e due i lati, anche se il testo dice che B cambia.**
- `RISULTATI.md` r. 116 dice: "il banco UVM costa un po' di più quando il chip è dietro il guscio". Se è così, il
  lato Verilator va col modo 1 e il nostro col modo 2.
- Conto con il modo 1 per Verilator e il modo 2 per noi: 2,52 al massimo (UVM 2017, RT 0) e 2,01 al minimo (UVM 2020,
  con G, RT 10), invece di 2,60 e 2,03.
- La formula di `velocita.py` usata così com'è dà davvero 2,03-2,60. La conclusione non cambia (circa 2-2,5×), ma la
  cima scende del 3%.
- Correzione: aggiungere una riga col conto misto, oppure scrivere che il modo 2 vale per il modello software e non
  si sa se vale sull'FPGA.

**B2. `prove_rotte.sh` conta come "fallisce come deve" anche una corsa che non è mai partita.**
- `bash prove_rotte.sh /tmp/rev2/lav non-esiste` scrive `non-esiste: fallisce come deve (uscita 127 ...)` ed esce
  con 0.
- In `rifai.sh` non succede, perché `costruisci.sh` con `set -e` si ferma prima. Ma lo script da solo accetta
  qualsiasi uscita diversa da 0 come prova riuscita.
- Correzione: chiedere il motivo atteso nel log (`G0 base: ERRORE` o `UVM_ERROR ... [G0]`) e rifiutare 126 e 127.

**B3. In U0 la colonna "confronti uguali" conta tutti i confronti, anche quelli diversi.**
- Lo scoreboard di Antmicro stampa "are the same" dopo l'`assert ... else`, sempre, anche quando le lunghezze sono
  diverse (`est/ex/sig_scoreboard.svh` r. 24-33).
- `esegui_u0.sh` r. 15 conta quelle righe come uguali.
- Il risultato resta giusto, perché "diversi 0" e `UVM_ERROR 0` sono controllati da `rifai.sh` r. 38. Ma il nome
  della colonna inganna.

**B4. "Uguali uno per uno" in U0 non lo controlla nessun programma, e la prova non è nel repo.**
- `rifai.sh` controlla solo `UVM_ERROR 0` e i conteggi.
- `risultati/u0.txt` ha solo i conteggi, non le liste.
- L'ho verificato a mano sui log di `/home/claude/g0u0-giro2`: le righe sono identiche anche con i tempi. È vero, ma
  dai soli file del repo non si vede.

**B5. Due problemi minori di testo e di script.**
- La risposta in breve (r. 34) dice "esattamente lo stesso comportamento del chip, bit per bit e ciclo per ciclo",
  senza limiti. Per le 6 uscite è vero (prova nuova 1). Per le altre uscite no: un'impronta di `mem_la_*`,
  `trace_valid`, `eoi` e `pcpi_valid` dà `4230fb5f68100858` col chip e `0273467278becd65` col guscio. Il resto del
  file lo dichiara (r. 61-64), ma la frase di sintesi dovrebbe dire "sulle 6 uscite che il banco usa".
- `analisi.awk` non si ferma se manca una variante. Senza le righe `gus-uvm20` esce con 0 e stampa
  `B -37.435 us, quota -53.1%`. In `rifai.sh` si ferma prima `analisi.py` (KeyError, uscita 1), quindi il danno è
  solo nel secondo modo usato da solo.

## Prove eseguite (in `/tmp/rev2/`)

| Prova | Comando | Risultato |
|---|---|---|
| tutte le 6 uscite, ogni bit, ogni ciclo | `obj-{rtl,gus}-tutto/Vtb` | `imp6 2ad52ee366997e52` uguale; `la` diversa |
| un bit in un ciclo | `obj-una/Vtb` | impronta `34f2d2db5d038443`, uscita 1 |
| guscio buono dato come rotto | `prove_rotte.sh lav gus-base` | `PASSA`, uscita 1 |
| variante inesistente | `prove_rotte.sh lav non-esiste` | "fallisce come deve", uscita 0 |
| misura delle varianti sottili | `misura.sh lav 1 sottile-base sottile-uvm17` | `ERRORE(uscita 1)`, `ERRORE`; analisi uscita 1 |
| impronta o esito cambiati nel CSV | `analisi.py`, `analisi.awk` | uscita 1 e 1 |
| variante mancante nel CSV | `analisi.py`, `analisi.awk` | uscita 1 e 0 (B5) |
| analisi rifatta | `diff` con `analisi.txt`, `analisi_awk.txt` | vuoto |
| avvio di UVM | binario senza firmware | 0,019-0,020 s |
| conto misto | Python e awk | 2,519 e 2,007 |
| ultimo tag di Verilator | `git ls-remote --tags` | v5.054 |
