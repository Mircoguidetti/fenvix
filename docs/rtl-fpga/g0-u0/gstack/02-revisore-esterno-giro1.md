# G0 e U0: revisore esterno, giro 1 (21/12/2026)

Cosa ho rivisto: `lab/rtl-fpga/g0-u0/` (commit `ae5fe100`), soprattutto `RISULTATI.md` e `risultati/`, contro
`docs/rtl-fpga/PIANO-v4.md` righe 453-475 (G0 e U0) e `lab/rtl-fpga/testbench-clienti/velocita.py`. Ho usato anche
la cartella già costruita `/home/claude/g0u0/lav` (solo lettura, i binari lanciati da `/tmp`). Le mie prove sono in
`/tmp/rev-g0u0-ext/` (fuori dal repo). Nessun file del repo cambiato, tranne questo.

## Esito: PULITO (0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO)

Le affermazioni principali reggono. Le ho controllate con le prove che seguono.

## Risposte alle domande

**(a) Il guscio dà lo stesso comportamento del chip: Sì.** Prove:
- Nei log di `/home/claude/g0u0/lav` tutte e 6 le corse (rtl e gus × base/uvm17/uvm20) e `solo_motore` danno
  `cicli 621533, accessi 153693, scritture 11075, testo "ok\n", fine 3331305460, impronta 68aff4b0567ced7e`
  (`grep -h impronta corsa-*-1.log`).
- L'impronta mescola `trap` e `mem_valid` a ogni ciclo dopo il reset, e poi `mem_addr`, `mem_wstrb` e i byte di
  `mem_wdata` abilitati a ogni richiesta nuova (`pico_pkg.sv` r. 117-124). Sono proprio i bit di
  `fase1/banco/banco_pico.py`, `usate()`.
- Il monitor legge anche `mem_instr` (r. 127), ma nessuno lo usa e non è nell'impronta. Ho rifatto il banco semplice
  aggiungendo `mem_instr` all'impronta (`/tmp/rev-g0u0-ext/tb_instr.sv`): rtl e gus danno tutti e due
  `82f09cdaa151ff0e` e `G0 base: OK`. Anche quel bit è uguale.
- La prova rotta: rilanciato `obj-rotto-base` → `G0 base: ERRORE: nessun trap in 1000000 cicli`. Nel log
  `rotto-rotto-uvm17.log`: `UVM_ERROR : 4`, impronta `7b7be821e2cf026e`. Le due prove dicono quello che è scritto.
  Il limite (vedi M1): il guasto è grosso, fa fallire il firmware. Nessuna prova mostra che l'impronta da sola
  prende un errore che lascia passare il firmware. Il confronto delle impronte si fa a mano: non c'è nessun programma
  che lo faccia.

**(b) Costo del banco: calcolato bene.** Il mio ricalcolo (`/tmp/rev-g0u0-ext/ricalcola.py`, terzo modo: somma dei
secondi diviso somma dei cicli) dà B = 8,988 / 9,955 µs (UVM 2017) e 11,479 / 12,397 µs (UVM 2020), uguale ad
`analisi.txt`. `risultati/misure.csv` è identico a quello della cartella di lavoro (`diff` vuoto). Tutte le 35 corse
sono OK con 621.533 cicli.
- I due modi sono davvero indipendenti come misura: il chip è diverso, le corse sono diverse e l'analisi è fatta da
  due programmi (media e mediana).
- I due modi però misurano la stessa cosa: il costo di UVM **in più** rispetto al banco semplice (vedi B2).
- Una frase è sbagliata: "scarto sotto il 2,5%" (vedi B1).

**(c) Velocità su lr10: segue dai dati.** È la formula di `velocita.py` con `rel(1, B, rt)`. La quota è
s = B/(T_VER+B), lo stesso modo di `velocita.py` (banco = s/(1-s)·T_VER). Ho rifatto i conti:
- 2,599 / 2,489 / 2,126 per UVM 2017 modo 1;
- 2,487 / 2,388 / 2,061 per UVM 2020 modo 2.
`velocita.py` di prima dà 1,40-2,14 (rilanciato). Le etichette sono giuste: T_VER è RIPORTATO (Parendi tab. 3,
lr10, 9,27 kHz), T_NOI e RT sono STIMATI, B è MISURATO solo su PicoRV32. Anche le frasi "2,2-3 volte" e "9-12 volte"
tornano: 26,97/12,40 = 2,18; 26,97/8,99 = 3,0; 107,87/12,40 = 8,7; 107,87/8,99 = 12,0. Il calo dal 3× è del 13-33%
(2,60/3 e 2,02/3). Vedi B4 per un'ipotesi che il file non scrive.

**(d) U0: fatto come scritto.**
- `diff` fra `tb.sv` di Antmicro (commit `e2c9b49a`, controllato) e `u0/tb_reg.sv`: cambiano solo le due interfacce,
  `reg_dut` e le tre righe di `config_db`.
- Le liste delle lunghezze dello scoreboard sono uguali una per una:
  - orig-17, rtl-17 e gus-17: `f 5 5 c 2 3 a b c` (9 confronti);
  - orig-20, rtl-20 e gus-20: `2 1 1 3 7 d 9 e d 9` (10 confronti).
- Rotto: `%Error: .../sig_scoreboard.svh:24: Null pointer dereferenced`, come scritto.
- Lo scoreboard confronta solo le lunghezze degli impulsi: non vede un ritardo sbagliato. `RISULTATI.md` lo dice già
  ("la prova seria del guscio è quella di G0").

**(e) Cosa manca rispetto al piano (r. 466-467):**
1. Il piano scrive "il banco della prova [di G0] è quello di U0 (UVM)". Il costo per ciclo è misurato su un banco
   UVM scritto da noi, non sull'esempio di Antmicro. È una scelta ragionevole (Antmicro non ha un chip da guidare),
   ma va scritta come differenza dal piano.
2. Nessuna prova rotta "fine": un guasto che lascia passare il firmware ma cambia l'impronta. E nessun controllo
   automatico delle impronte (M1).
3. Prova rotta con UVM 2020 non fatta (solo base e UVM 2017).
4. Già dichiarati in `RISULTATI.md`: banco con più agenti, uscite combinatorie (G3), X, più clock, Verilator
   multithread con il banco, FPGA.

## Errori trovati

**M1 — MEDIO. Le prove di (a) non sono nei file del repo, e l'uguaglianza delle impronte non la controlla nessun
programma.**
- `risultati/` non contiene nessuna impronta: `grep -rn 68aff4b0 lab/rtl-fpga/g0-u0/risultati` non trova niente.
- `misure.csv` non registra l'impronta.
- Non c'è nessun log delle prove rotte: `grep -rn 7b7be821` trova solo `RISULTATI.md` r. 127 nel repo; il log è in
  `/home/claude/g0u0/lav/rotto-rotto-uvm17.log`, fuori dal repo. Il log di `rotto-base` non c'è da nessuna parte.
- `misura.sh` scrive "OK" se il banco dice OK o se `UVM_ERROR : 0` (r. 19-21). Il banco controlla solo testo, fine e
  cicli (`pico_pkg.sv` r. 213-215, `tb_base.sv` r. 55). Quindi un guscio con impronta diversa ma firmware giusto
  avrebbe "OK" in `misure.csv`.
- Le affermazioni sono vere: le ho controllate nei log e rifatte (sopra). Ma i file del repo da soli non le mostrano.
- Correzione: salvare in `risultati/` le righe con l'impronta di ogni variante e le uscite delle prove rotte. Mettere
  in `misura.sh` o `analisi.py` il controllo "impronta = 68aff4b0567ced7e".

**B1 — BASSO. "Scarto fra le ripetizioni sotto il 2,5%" è falso per `rtl-base`.**
- Da `misure.csv`: min 0,394 s, max 0,413 s, media 0,4006 s. Lo scarto max-min è il 4,74% e lo scostamento massimo
  dalla media il 3,10% (`ricalcola.py`).
- Le altre varianti stanno sotto l'1,2%.
- Effetto su B: al massimo 0,03 µs. Il risultato non cambia.

**B2 — BASSO. B è il costo di UVM in più rispetto al banco semplice, non il costo di tutto il banco.**
- Nella formula di `velocita.py`, T_VER è il solo chip, quindi "banco" dovrebbe essere tutto il banco. Il banco
  semplice e l'orologio di Verilator sono dentro `rtl-base` (0,645 µs con il chip) e restano fuori da B.
- Tetto alto, prendendo B = t(rtl-uvm) intero: 2,577 / 2,468 / 2,113 (UVM 2017) e 2,495 / 2,395 / 2,066 (UVM 2020),
  contro 2,599 e 2,515 a RT 0.
- La forchetta 2,0-2,6× non cambia.

**B3 — BASSO. Il controllo negativo di P1 ("ne ha 5") non è nel repo.**
- Non ci sono né il sorgente della libreria né il log. `rifai.sh` fa solo il controllo positivo (r. 41-43).
- L'ho rifatto (`/tmp/rev-g0u0-ext/neg.cpp`, che chiama `Verilated::threadContextp()->time()`): 5 simboli, e 0 per
  `guscio_pico.cpp`. Il numero è giusto ma non riproducibile dai file.

**B4 — BASSO. B e T_VER sono misurati su macchine diverse, e `RISULTATI.md` non lo scrive.**
- B è misurato su questo contenitore (`lscpu`: Intel Xeon @ 2.30 GHz).
- T_VER è la colonna `verilator_mt_ix3_khz` di Parendi (`dati/parendi_tab3.csv`), su un'altra macchina.
- La quota 7,7-10,3% dipende dal rapporto di velocità fra le due macchine, che non è misurato.
- Sensibilità: con B più grande del 30% (12,40 → 16,1 µs), a RT 0 si ha 2,38×. È sempre sopra la stima di prima.
