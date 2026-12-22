# Revisore esterno, giro 1: misura con 1, 2, 4 e 8 agenti e ricognizione U5 (21/12/2026)

Revisore indipendente (un'altra istanza di Claude). Ha ricevuto solo i file e la domanda, non le conclusioni di chi
ha fatto il lavoro. File guardati: commit `dd3df4ed`, `lab/rtl-fpga/g0-u0/agenti/` (codice, script, `RISULTATI.md`,
`risultati/`) e `lab/rtl-fpga/g0-u0/u5/RICOGNIZIONE.md`; come contesto `uvm-pico/pico_pkg.sv`, `../RISULTATI.md`,
`testbench-clienti/velocita.py`, `PIANO-v4.md` r. 75, 77, 465-485, 550.

## Esito: PULITO

0 CRITICO, 0 ALTO, 2 MEDIO, 5 BASSO. Le misure e i conti su lr10 seguono dal codice e dai dati; i rilievi riguardano
frasi di contorno, non i numeri della tabella in cima.

## Cosa ho controllato e cosa è risultato giusto

- **I conti si rifanno uguali.** `python3 -I analisi_agenti.py risultati/misure_agenti.csv` e
  `awk -F, -f analisi_agenti.awk risultati/misure_agenti.csv` danno, con `diff`, esattamente `analisi_agenti.txt` e
  `analisi_agenti_awk.txt`. Il CSV del repo è identico byte per byte (`cmp`) a `/home/claude/agw/lav/misure_agenti.csv`.
  Le mediane, rifatte da me con un terzo programma Python, danno gli stessi B: uvm17 rtl 11,29 / 14,60 / 26,42 / 42,89,
  uvm20 rtl 14,41 / 18,37 / 28,98 / 46,26, pendenze 4,51 e 4,55 µs.
- **Ogni numero di `RISULTATI.md` controllato contro i file:** tabella in cima (B, quote, velocità), 4,74 e 4,42 dalla
  retta, "fino a 1,5 µs" fra medie e mediane (massimo 1,47), agenti per il 20% (3,6-4,5) e per il 50% (21,4-22,4),
  1,50 e 1,40 alla quota 50%, tabella delle medie, 389 s contro 341-343 s, 377-422 s contro 309-312 s, il rapporto
  1,6-2,5 di UVM 2020, 153.693 accessi in 621.533 cicli (log `n1/corsa-rtl-uvm17-1.log`), VCPL 575/596/638/627 (le
  `mappa_multi.h`), G0 VCPL 587 e 0,62 µs (`../RISULTATI.md`), uvm-core al commit 78c06547 (`git log` nella cartella).
- **La formula su lr10** è quella di `velocita.py` (`rel(1, banco, rt)`, quota `s = B/(T_VER+B)`, 20% → 26,97 µs,
  50% → 107,87 µs). La quota usata in `RISULTATI.md` è la stessa definizione.
- **Le 156 corse sono valide:** 156 log; tutti i log UVM hanno `UVM_ERROR : 0` e `UVM_FATAL : 0`, tutti i log base hanno
  `G0 base: OK`.
- **I controlli prendono gli errori (provato):** riga con l'impronta di N=1 messa su N=2 → Python "corse non valide",
  awk esce con 1; esito `ERRORE` → Python e awk escono con 1; una variante tolta → tutti e due la segnalano.
  `misura_agenti.sh` lanciato da me su `rotto-base` e `rotto-uvm17` (N=1, cartella in /tmp con collegamenti agli
  eseguibili) scrive `ERRORE(uscita 1)` e `ERRORE` (5 `UVM_ERROR`), mentre `rtl-base` e `rtl-uvm17` danno `OK`.
- **L'avvio non pesa:** gli eseguibili N=8 senza `+FIRMWARE` si fermano dopo l'avvio di UVM in 0,015 s (base),
  0,027 s (UVM 2017), 0,058 s (UVM 2020), contro 2,5-400 s delle corse.
- **Le misure si ripetono:** 36 corse rifatte da me (rtl-base, rtl-uvm17, rtl-uvm20, N = 1, 2, 4, 8, 3 volte), tutte OK;
  per esempio N=8 rtl-uvm17 42,4-48,1 µs contro 41,5-58,0 del CSV, rtl-base 3,7-4,5 contro 4,0-5,6; N=1 rtl-uvm17
  11,8-12,2 contro 11,1-15,6. Stesso ordine di grandezza del costo per agente.
- **`RICOGNIZIONE.md`, fonti:** tutti i commit scritti sono la cima dei repository (`git log -1`: 589d1af, 933d67d sul
  ramo `verilator`, f6afd72, 41aed9f, b0847b7, f3bbd35 sul ramo `tt-mmu-fixes`, che è anche il sottomodulo fissato da
  tt-riscv-mmu-tb, fd11c3d, e2c9b49). Giuste: `design.sv` di mem-tb (`always @(posedge reset) ... mem[i] = 8'hFF`),
  `axi_tb_top.sv` senza chip, Cookbook 21 passati e 12 falliti su 33 il 2025-09-12 con il Verilator `master`, lo script
  che prende i sorgenti da `UVM_COOKBOOK`, regfile 16×8 con `always_ff @(posedge vif.clk, negedge vif.rst_n)`, licenza
  MIT, "5.055 devel", uvm-verilator della CHIPS Alliance, adder con `always_ff @(posedge clk or negedge rst_n)`, MMU:
  `ct_mmu_iplru.v` r. 396, `.gitmodules` "the repo is still private", README "Verilator (default simulator)",
  `VERILATOR_VERSION v5.050`, `mmu_base_test` "no stimulus", `gated_clk_cell` con `assign clk_out = clk_in`.
  Ho rifatto i tre passaggi dal convertitore della fase 1: adder → "reset asincrono non preso direttamente da un
  ingresso ... (S8c-bis)", memory → Q5, regfile → "Unsupported: Interfaced port on top level module": come scritto.
  Righe del piano citate (75, 77, 479, 550) giuste.

## Rilievi

### MEDIO 1: Verilator 5.054 esegue i covergroup (`agenti/RISULTATI.md`, "NON verificato")

Il file dice: "i covergroup (Verilator li analizza ma non li esegue, RIPORTATO dal blog di Antmicro del 10/2025),
quindi un banco con copertura funzionale costerebbe di più su un simulatore che la esegue". Per il Verilator usato qui
non è vero.

Prova:
- `src-verilator/Changes`, sezione "Verilator 5.050 2026-07-01" (r. 555): "Support covergroups, coverpoints, and bins
  (#784) (#7117) (#7728)"; nella 5.052 e nella 5.054 altre righe "Support ... covergroup".
- `docs/guide/languages.rst` della 5.054: "Verilator partially supports SystemVerilog functional coverage with
  covergroup, coverpoint, bins, cross coverage, and transition bins."
- Prova mia con Verilator 5.054 (`verilator --binary`): un covergroup con 4 bin su `x`, campionato con x = 0 e 1,
  stampa `copertura 50.0`. Quindi conta davvero i campioni a tempo di esecuzione.

Conseguenza: il costo di un banco con copertura funzionale non è "fuori da Verilator": si può misurare oggi con lo
stesso Verilator (il banco di G0 non ha covergroup). I numeri misurati non cambiano. Correzione: togliere la frase o
scrivere "il banco non ha covergroup; Verilator 5.054 li esegue (Changes 5.050), il loro costo non è misurato".

### MEDIO 2: l'esempio di Antmicro non ha un chip; `reg_dut` è nostro (`u5/RICOGNIZIONE.md`)

La tabella dà all'esempio Antmicro al commit e2c9b49a il chip "registro (`reg_dut`)" e dice "niente" a fermarlo per
U5; "Risultato in breve" dice "3 dei 5 chip con RTL vera" e "nessuno ... oltre all'esempio di Antmicro".

Prova: `git ls-tree -r --name-only e2c9b49` di `antmicro/verilator-uvm-example` dà solo `sig_*.svh`, `sig_if.sv`,
`sig_pkg.sv`, `tb.sv`, README, LICENSE e il workflow: nessun file di chip. `../RISULTATI.md` r. 183-184: "l'esempio
Antmicro **non ha un chip** ... ho messo un registro (`u0/reg_dut.v`)"; il file è `lab/rtl-fpga/g0-u0/u0/reg_dut.v` del
nostro repo.

Conseguenza: i chip pubblici con RTL vera fra quelli guardati sono 4 (memory, regfile, adder, MMU), non 5, e il
reset asincrono ne ferma 3 su 4. L'esempio Antmicro con un chip scritto da noi non è "un banco UVM pubblico su un chip"
come chiede U5 (piano r. 479), quindi oggi i banchi pubblici usabili per U5 sono zero, non uno. La conclusione (U5
dopo N5 e G1-G4) non cambia, ma il conto dei candidati sì.

### BASSO 1: il rumore arriva al 52%, non al 40% (`agenti/RISULTATI.md`, "Rumore della macchina")

Il file dice "cambia fino al 40% (per esempio rtl-uvm17 con 8 agenti: da 41,5 a 58,0)". Dal CSV (massimo/minimo dei
secondi per variante): N=1 rtl-uvm20 14,292 → 21,783 µs = +52%; N=1 rtl-base 0,763 → 1,115 = +46%. La tabella in
cima usa le mediane di 10 corse, quindi i numeri reggono; va corretta solo la cifra.

### BASSO 2: con le mediane, a N = 2 UVM 2017 ha lo stesso rapporto di UVM 2020 ("Punto aperto")

Il file dice: "Con UVM 2020 e il chip dietro il guscio, da 2 copie in su, il banco costa 1,6-2,5 volte di più ...;
con UVM 2017 no." Rapporto modo 2 / modo 1 con le mediane (calcolato dal CSV): UVM 2017 1,44 / 1,57 / 1,32 / 1,16 per
N = 1, 2, 4, 8; UVM 2020 0,88 / 1,57 / 1,79 / 2,53. A N = 2 sono uguali (1,57), e anche UVM 2017 costa sempre di più
nel modo 2. La differenza propria di UVM 2020 si vede solo a N = 4 e 8. Conta per la prova proposta con cachegrind
(che va fatta a N = 8, come già scritto), non per i numeri su lr10, che usano il modo 1.

### BASSO 3: Ibex_dv non ha ancora il banco UVM (`u5/RICOGNIZIONE.md`)

La riga dice "Gira in Verilator: sì (DICHIARATO)". Il README al commit fd11c3d, sezione "Status": "[x] Ibex builds and
runs a program in Verilator", ma "[ ] UVM environment, coverage model, random baseline curve". Gira Ibex, non il banco
(pyuvm), che non è ancora fatto. La conclusione (non serve per U5) non cambia.

### BASSO 4: `rifai_agenti.sh` non rifà lo stesso disegno di corse (`agenti/RISULTATI.md`, "Versioni")

`RISULTATI.md` dice che `rifai_agenti.sh CARTELLA_NUOVA` "rifà tutto da zero". Lo script passa un solo `RIPETIZIONI`
(default 3) a `misura_agenti.sh` per tutte e sei le varianti: con il default dà 3 corse anche alle varianti rtl, che
nel CSV ne hanno 10; con 10 farebbe 10 corse anche dietro il guscio (circa 27 min per ripetizione, dai secondi del
CSV). Le 10 + 3 del CSV si ottengono solo con due lanci a mano (con `PRIMA`). Da scrivere nello script o nel file.

### BASSO 5: l'agente non ha sequencer, e il file non lo dice fra i limiti

Ogni log UVM ha un `UVM_WARNING ... [DRVCONNECT]` per ogni agente (per esempio 8 in `n8/corsa-rtl-uvm20-1.log`:
"seq_item_port ... has not been connected"): il driver di G0 risponde da solo, senza sequencer né sequenze. Il "costo
di un agente" misurato è quindi quello di un agente reattivo senza il passaggio delle transazioni dal sequencer, che
in molti agenti c'è. Va aggiunto alla lista "NON verificato" accanto al bus più attivo.

## Cosa non ho verificato

- Che durante le corse non girasse altro sulla macchina (non si vede dai file).
- La causa del costo più alto di UVM 2020 dietro il guscio (punto aperto del file; non ho rifatto le corse con il
  guscio, che durano 5-7 minuti l'una).
- Il testo dei due blog di Antmicro (le affermazioni che ne dipendono le ho controllate sui repository e sul sorgente di
  Verilator).

Prove fatte in `/tmp/rev18`, cancellata alla fine. Nessun file del repo, di `/home/claude/agw` o di `/home/claude/g0u0*`
toccato; nessun commit.
