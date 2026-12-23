# gstack/61 — review della prova mirata, giro 3 (revisore indipendente)

Skill: gstack `review`, modalità "full review" con `--all-specialists`, eseguita a mano (gstack non è installato: letti
`/tmp/gstack/review/SKILL.md`, `sections/*.md`, `checklist.md`, `specialists/*.md`). Revisore: un'altra istanza di
Claude, con solo i file e la domanda. Data: 22/12/2026. Repo `/home/user/fenvix`, ramo `claude/agenti`, HEAD bd73b10c.
Lavoro in `/tmp/r61` (nessun file del repo cambiato tranne questo rapporto; nessun commit, nessun push).

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO, comandi e file in `/tmp/r61`):
- La patch `docs/rtl-fpga/n5-clock/correzione-prova-mirata.patch` si applica a HEAD (`git apply`) e dà gli stessi tre
  file di `/tmp/pm/fix` (`cmp`: uguali). Albero usato: `/tmp/r61/ramo_patch` (HEAD + patch); albero del ramo:
  `/tmp/r61/ramo` (`git archive HEAD lab/rtl-fpga`). Il convertitore non cambia fra 7065644b e HEAD
  (`git diff --stat 7065644b HEAD -- lab/rtl-fpga/fase1 lab/rtl-fpga/n5-clock/fnxir2`: vuoto).
- `test_converti2.py` sull'albero con la patch: 68 su 68, uscita 0.
- Domanda 1: 20 design nuovi provati con convertitore v2 + Verilator (stesso schema di `misura_prova_mirata.sh`:
  `prova2.prepara` + `prova2.corsa`, semi 3 e 5, modi v2 e v0, 200 tick; programma `/tmp/r61/corri.py`). Due forme
  passano con la correzione e danno un valore diverso da Verilator (rilievi 1 e 2). Le altre: 8 memorie piccole scritte
  a pezzi costruite per ingannare `_diviso_per_intero` (pezzo che tiene se stesso, pezzo costante solo in un ramo,
  pezzo misto dati/costante, bit singolo costante, pezzo scritto da un registro, intero + pezzo costante, due
  array): 4 accettate con 0 differenze, 4 fermate; NUL in un commento: fermato da circt-verilog; `` `include `` con
  un commento prima del nome: fermato da Verilator; memoria scritta da un task: fermata; array a due dimensioni:
  circt-verilog si rompe (fermato).
- Domanda 2: ogni numero delle sezioni 2, 3.1, 3.2, 4 e dell'intestazione confrontato con
  `fuzz/risultato_prova_mirata.txt` (tornano tutti, anche `bit` 134 = 405 accettati nel top − `reg` 134 − `logic` 137);
  i conti di gstack/59 e gstack/60 in sezione 6 tornano; tabella 3.3 confrontata con
  `controesempi/risultato_prova_mirata.txt` (rilievo 3); stato delle corse "rifatte dopo il giro 2" (rilievo 4).

NON verificato:
- Non ho rifatto le corse a caso (`vicine`, `mem`, `bersaglio`, `firmem`, `bersaglio2`): ho controllato i conti dagli
  esiti salvati, non gli esiti stessi.
- Gli specialisti della Review Army sono stati applicati da me in linea, non da sottoagenti separati: in questa
  sessione non c'è lo strumento per lanciarli. Codex non c'è (revisione esterna di secondo modello: non disponibile).
- D6 con macro (posizioni di una dichiarazione dentro una macro, diverse fra circt-verilog e Verilator): ragionato sul
  codice di `_sorgente_negedge` (nome + un solo modulo), non provato con un design.
- Memorie con `generate`, interface, più dimensioni accettate, lettura `$readmem`: non provate.
- Le prove di regressione della patch (fase 1, PicoRV32, Q5, giri 8-14, U5): lette in `/tmp/pm/val2` (uscite 0,
  .fnx 72a19ad2…cbeb), non rifatte.

## Rilievi

### Rilievo 1 — CRITICO: un registro costante passa in silenzio se un altro registro ha come nome la codifica di Verilator del suo nome (`k__x` e `k___05Fx`)

Dove: `lab/rtl-fpga/fase1/fnxir/converti.py` (con la patch), `stato_senza_iniziale` riga 984
`nome = n.get("origName", n.get("name", "?"))` e `registri_diversi_da_zero` riga 1376
`dove = [h for h in varianti if c["nome"] not in _registri_hw(moduli[h])]`.

Meccanismo: Verilator 5.054 scrive in `origName` il nome codificato (ogni `_` dopo un `_` diventa `__05F`): per la
variabile dell'utente `k__x` dà `name "k__x"`, `origName "k___05Fx"` (MISURATO, sotto). Il controllo "registro tolto da
circt-verilog" cerca `k___05Fx` fra i nomi dei registri del MLIR, dove ci sono i nomi veri. Se il design ha anche un
registro che si chiama davvero `k___05Fx`, il controllo lo trova e crede che `k__x` sia rimasto, mentre circt-verilog
l'ha sostituito con la costante 6. È la stessa radice del rilievo `__V` di gstack/59 e gstack/60 (nome di Verilator
confrontato con il nome di circt-verilog), in un'altra forma: la patch la corregge solo per il prefisso `__V`.

Prova (`/tmp/r61/casi/n1.v`):

```
module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [3:0] k__x;
  reg [3:0] k___05Fx = 4'd0;
  always @(posedge clka) begin if (we) k__x <= 4'd6; k___05Fx <= a[3:0]; end
  assign o0 = {k___05Fx, k__x};
  assign o1 = a;
endmodule
```

Nomi nell'albero di Verilator (`verilator --json-only` su n1.v): `k__x k___05Fx VAR` e `k___05Fx k___05F_05Fx VAR`
(colonne: name, origName, varType).

```
$ python3 -I /tmp/r61/corri.py /tmp/r61/ramo_patch/lab/rtl-fpga casi/n1.v q - clka=2      # con la correzione
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x6, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x6, verilator 0x0
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x6, verilator 0x0
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x6, verilator 0x0
```

Lo stesso con il convertitore del ramo (4 corse su 4 diverse, stessi valori). Controllo: senza il registro
`k___05Fx` (`/tmp/r61/casi/n1b.v`) la correzione si ferma: "registro senza valore iniziale tolto da circt-verilog:
q.k___05Fx". Quindi è la collisione dei nomi a farlo passare.

Nota sul voto: il nome `k___05Fx` è raro in un design scritto a mano (il nome `k__x` no). Per la regola del compito
(valore diverso da Verilator in silenzio con la correzione) è CRITICO. Correzione possibile: confrontare con il nome
come lo scrive circt-verilog (`name` di Verilator decodificato, o la posizione), oppure fermarsi se il nome
codificato è diverso dal nome nel testo e uno dei due compare fra i nomi del modulo.

### Rilievo 2 — CRITICO: il controllo del `\r` non legge un file incluso con un nome dato da una macro in una sottocartella, né un file incluso da una `-D`

Dove: `converti.py` (con la patch), `_file_del_design` righe 1589-1625: segue solo `` `include "nome" `` scritti nei
file; per un `` `include `` con macro aggiunge solo i file **direttamente** nelle cartelle di inclusione; non guarda
le `-D`. `righe_contate_diverse` (riga 1628) controlla le `-D` solo per un `\r` nel testo della definizione.

Prova A, `include con macro verso una sottocartella (`/tmp/r61/casi/cr_macro/`, `^M` = `\r` da solo):

```
--- q.v
`define F "sub/y.vh"
module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [7:0] d = 8'd0;
  always @(posedge clka) begin
`include `F
  end
  assign o0 = d;
  assign o1 = a;
endmodule
--- sub/y.vh (cat -A)
    d <= a; // nota^M d <= 8'd7;$
```

```
$ python3 -I /tmp/r61/corri.py /tmp/r61/ramo_patch/lab/rtl-fpga casi/cr_macro q - clka=2     # con la correzione
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): registro d diverso: interprete 0x7, verilator 0x97
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): registro d diverso: interprete 0x7, verilator 0x97
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): registro d diverso: interprete 0x7, verilator 0x41
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): registro d diverso: interprete 0x7, verilator 0x41
```

circt-verilog legge `d <= 8'd7;` dopo il `\r` come codice, Verilator come commento: due circuiti diversi, nessun
messaggio. Lo stesso nel ramo (4 su 4 diverse).

Prova B, `include in una `-D`, file nella stessa cartella (`/tmp/r61/casi/cr_def2/`: q.v ha solo `` `INC `` dentro
il blocco `always`, y.vh è lo stesso di sopra):

```
$ python3 -I /tmp/r61/corri.py /tmp/r61/ramo_patch/lab/rtl-fpga casi/cr_def2 q - clka=2 'INC=`include "y.vh"'
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): registro d diverso: interprete 0x7, verilator 0x97
  (le altre 3 corse: DIFFERENZA, stessi valori della prova A)
```

Uguale con y.vh in una sottocartella (`casi/cr_def`, `-D 'INC=`include "sub/y.vh"'`): 4 su 4 diverse.

Il documento (NON verificato) dice solo "un `` `include `` con il nome dato da una macro che punta fuori dalle cartelle
di inclusione". La prova A punta a una sottocartella della cartella del design, la prova B non usa una macro nel file
ma una `-D`, con il file nella stessa cartella: nessuna delle due è dichiarata, e tutte e due danno un valore sbagliato
in silenzio con la correzione. Correzione possibile: prendere l'elenco dei file letti da `circt-verilog -E` o dal
`meta.json` di Verilator (che li elenca tutti, anche quelli inclusi da macro o da `-D`) invece di cercarli con
un'espressione regolare, e fermarsi se il controllo non può leggerli tutti.

### Rilievo 3 — MEDIO: per 3 file la tabella 3.3 dice "DIFFERENZA" nel ramo, ma il file dei risultati dice "clock sbagliato"

Dove: `lab/rtl-fpga/n5-clock/prova-divisore/controesempi/misura_prova_mirata.sh`, righe della lista
`pm_cr_commento.v q - clk=2`, `pm_nome_V_array.v q - clk=2`, `pm_nome_V_registro.v q - clk=2`: questi tre moduli hanno
il clock `clka`, non `clk`. Nel file `risultato_prova_mirata.txt` (sezione del ramo) i tre casi danno
`ERRORE del convertitore: --clock clk: non è un ingresso di clock del modulo (clock: ['clka'])`, mentre
`PROVA-MIRATA.md` sezione 3.3 scrive "**DIFFERENZA**" per `pm_cr_commento.v`, `pm_nome_V_array.v`,
`pm_nome_V_registro.v`. Il dato del documento non viene dal file che cita.

Rifatti con `clka=2` (`/tmp/r61/out/ramo_clka.txt`), convertitore del ramo: le DIFFERENZE ci sono davvero
(`pm_cr_commento`: registro d, interprete 0x7, verilator 0x97 / 0x41; `pm_nome_V_array`: o0 0x5 contro 0x0;
`pm_nome_V_registro`: o0 0x6 contro 0x0; 4 corse su 4 ciascuno). Quindi la frase è vera, ma il programma della
prova è sbagliato e il file dei risultati non la sostiene; con la correzione i tre file si fermano per il motivo
giusto (il controllo nuovo scatta prima di quello del clock), ma con un clock sbagliato si sarebbero fermati anche
senza. Correzione: `clka=2` nelle tre righe, rifare il file dei risultati.

### Rilievo 4 — MEDIO: l'intestazione dà come fatte "200 `mem` rifatte dopo il giro 2", ma la corsa era in corso e non è nel repo

`PROVA-MIRATA.md`, NON verificato: "Le corse a caso con la correzione sono state fatte prima delle correzioni del
giro 2 (tranne 200 casi `bersaglio2` e 200 `mem` rifatti dopo, sezione 4)". Fatti:
- gli esiti nel repo (`fuzz/esiti/pm_fix_*.jsonl.xz`, ore 20:52) sono tutti di prima della patch del giro 2 (patch
  21:14-21:23); `pm_fix_mem` ha 300 casi, non 200; la sezione 4 non nomina queste corse rifatte;
- la corsa `prova_mirata.py mem 200` sull'albero corretto (`/tmp/pm/fix2_mem`, partita alle 22:04 da `val2.sh`)
  durante questa revisione aveva 25, poi 66 esiti su 200 (`wc -l /tmp/pm/fix2_mem/esiti.jsonl`), e
  `/tmp/pm/fix2_mem.txt` era vuoto;
- `bersaglio2` 200 rifatti (`/tmp/pm/fix2_b2.txt`: accettato_uguale 80, fermato 120, uguale a prima) è fuori dal repo.
Per la regola del progetto lo stato delle prove si legge nel file dei risultati: la frase va tolta o i due esiti
vanno salvati in `esiti/` e contati in `risultato_prova_mirata.txt`.

## Altre osservazioni (non rilievi: nessun valore sbagliato, già dichiarate o di prima della patch)

- Stessa radice del rilievo 1, senza collisione: un registro o una memoria senza valore iniziale con `__` nel nome
  (`k__x`) si ferma sempre ("q.k___05Fx" non trovato; `n1b.v` si ferma anche con dati). Fermata di troppo, già nel
  ramo, non causata dalla patch.
- Le fermate nuove della patch (ogni `` `include `` o ``` `` ``` con discesa o reset attivo basso, ogni `\r` da solo,
  `\v`, `\f`, anche in file della cartella non usati quando un `` `include `` usa una macro) sono scritte nella
  sezione 4: non sono fermate "senza motivo".
- `_diviso_per_intero`: con la regola "larghezza dichiarata = larghezza del registro" e "copertura esatta", la somma
  dei bit dei registri attribuiti è per forza d×w; un pezzo tolto da circt-verilog può restare nascosto solo se un
  registro di un'altra variabile finisce sul testo dell'array. Non ne ho trovato uno (8 design, sopra).

## Specialisti e audit (fatti in linea)

PR type: mixed (Python, shell, Markdown). Pass 1 (SQL, race, LLM, shell injection, enum, gate integrity): nessun
rilievo oltre ai 4 sopra; la patch non tocca test o soglie (gate integrity: nessuna relazione allentata; la patch
aggiunge fermate). Testing: il rilievo 3 è un difetto del programma di prova. Maintainability, performance,
security, API, data-migration, simplification, state-machines: nessun rilievo provato. Edge-case audit (caratteri
strani, include, nomi, macro): rilievi 1 e 2. Revisione esterna di secondo modello (Codex): non installata, non fatta.

## Esito

**Non pulito.** Giro 3: 2 CRITICI (rilievo 1: nomi codificati da Verilator che collidono; rilievo 2: `\r` in un file
incluso con macro verso una sottocartella o da una `-D`), 0 ALTI, 2 MEDI (rilievo 3: clock sbagliato per 3 file nella
misura dei casi scritti a mano; rilievo 4: corse "rifatte dopo il giro 2" date come fatte), 0 BASSI. Tutti e due i
CRITICI danno un valore diverso da Verilator in silenzio sia con la correzione sia nel ramo.

Risposta alla domanda 1: no, la correzione non ferma ogni forma che dà un valore diverso da Verilator (rilievi 1 e 2);
non ho trovato casi giusti che prima passavano e ora si fermano senza un motivo scritto. Domanda 2: i numeri tornano
con i file dei risultati; non tornano la tabella 3.3 per 3 file (rilievo 3) e la frase sulle corse rifatte (rilievo 4).
