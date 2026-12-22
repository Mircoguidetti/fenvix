# Revisione gstack `review` (full review, `--all-specialists`) di U5 proposta 2, i tre banchi UVM: giro 6 (22/12/2026)

## Bersaglio

- `git diff 0e2a96f1 61b94a63 -- lab/rtl-fpga/g0-u0/u5`: le correzioni del giro 5. Sono 8 file, 263 righe aggiunte e
  21 tolte: `banchi/RISULTATI.md`, `RICOGNIZIONE.md`, la cartella nuova `banchi/prove-d6/` (`COME.md`, `rifai.sh`,
  `fpga_ram_varianti1-3.v`) e `banchi/risultati/prove-d6.txt`. `HEAD` è 61b94a63. Nell'albero di lavoro `u5/`,
  `n5-clock/` e `fase1/` non cambiano (`git status`: niente; cambiano solo file di `g1-g2/`, di un altro lavoro).
- Rapporti del giro 5 letti: `41-review-u5-banchi-giro5.md` e `42-revisore-esterno-u5-banchi-giro5.md`; prove di quel
  revisore in `/home/claude/agw/rev-u5-est5/`, solo lette.
- Le mie prove sono in `/home/claude/agw/rev-u5-gstack6/` (`rifai/`, `sonda/`, `sram/`, `albero/`, `qa/`). Non ho
  rifatto la conversione intera della MMU. Nessun file del repository cambiato tranne questo rapporto.

## Domande

1. Ogni rilievo del giro 5 è corretto con un testo vero?
2. Le affermazioni nuove sono vere?
3. Ci sono errori nuovi?

## Esito: PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 2 |
| BASSO | 3 |

Formato gstack: `Pre-Landing Review: 5 issues (0 critical, 5 informational)`. Nessun CRITICAL, quindi
`gstack-review-precision gate` non serviva. Nessun rilievo cambia un numero misurato o la conclusione di U5 (oggi si
fa solo con l'adder; per la MMU servono correzioni del convertitore di N5 o una copia riscritta). I due MEDI toccano la
"soluzione concreta" per la MMU: cosa dire al padrone di N5 e quante fermate sono già note.

## Rilievi (tutti provati)

### R1 (MEDIO): la causa scritta della fermata su `fpga_ram.mem` è solo metà: manca il `read_port` contato come memoria, che spiega perché 2 varianti passano e che da solo fa passare in silenzio una memoria sostituita con costanti

Dove: `RISULTATI.md` r. 117-122 ("la sonda dà una voce dell'array per ogni variante e il controllo di ogni variante le
conta tutte"; "la correzione (contare per ogni variante solo le voci della sonda di quella variante)") e
`prove-d6/rifai.sh` r. 3.

Il revisore esterno del giro 5 (R1 punto 3) aveva scritto due cause: le voci doppie della sonda **e** `memorie` che
conta 2 per variante, perché l'espressione di `converti.py` r. 1518
(`(seq\.firreg|seq\.compreg|seq\.firmem)\b`) prende anche `%2 = seq.firmem.read_port`. Il testo corretto riporta solo
la prima. Prove (`rev-u5-gstack6/sonda/spia.py`, che stampa quello che riceve `memorie_tolte`, nessun file cambiato):

- `fpga_ram_varianti3.v`: 3 voci della sonda, e per ognuna delle 3 varianti (`fpga_ram`, `fpga_ram_0`, `fpga_ram_1`)
  "contate come memorie 2": `%mem = seq.firmem ...` e `%2 = seq.firmem.read_port ...`. 3 > 2: si ferma. Con 2
  varianti, 2 > 2 è falso: passa. Con la sola causa scritta nel testo (voci doppie) anche 2 varianti si fermerebbero;
  il testo dice che passano (vero) ma non dice perché.
- Il `read_port` contato da solo nasconde una memoria persa. `sonda/maschera2.v`: nello stesso modulo una memoria che
  circt-verilog tiene (`m1`, come `fpga_ram`) e un array con un elemento sempre scritto con una costante (`m2`).
  `m2` da solo (top `sola2`) si ferma: "memoria senza valore iniziale che circt-verilog non tiene come memoria:
  sola2.m2", uscita 2. Accanto a `m1` (top `maschera2`) passa: uscita 0, "8 operazioni, 2 registri, 1 memorie", e il
  modello ha `%12 = const 8 #5` per `m2[0]` dal tick 0, dove Verilator dà X. Prova salvata anche con lo strumento di
  gstack (`qa/.qa-evidence/002/`, uscita 0).
- Le 3 voci della sonda sono identiche in ogni campo (`sonda/voci-v3.txt`: `'modulo': 'fpga_ram', 'nome': 'mem',
  'testo': 'mem', 'loc': 'e,16:23,16:26', 'tipo': 'UNPACKARRAYDTYPE', 'modo': 'initial', 'elementi': 256`, tre volte):
  "le voci della sonda di quella variante" non si distinguono. Si può invece tenere una voce per (modulo, nome,
  posizione) e non contare il `read_port`: con queste due modifiche, solo in memoria (`sram/togli_doppie.py`),
  `fpga_ram_varianti3.v` passa ("12 operazioni, 3 registri, 3 memorie") e `maschera2.v` si ferma.

Perché è MEDIO e non ALTO: per la MMU non cambia niente. Il suo unico array unpacked è `fpga_ram.mem`
(`grep` delle dichiarazioni `reg [...] nome [...]` in `mmu_unico.v`: solo r. 693), quindi la memoria persa nascosta di
`maschera2.v` lì non c'è, e la correzione scritta basta per la MMU. Ma il testo è proprio quello che si passa al padrone
di N5, e la metà che manca è un errore che fa un modello sbagliato senza fermarsi.

Correzione proposta: in r. 117-122 e in `rifai.sh` r. 3 scrivere le due cause (voci doppie della sonda; `read_port`
contato come memoria a r. 1518, che fa passare 2 varianti e da solo nasconde una memoria persa, `maschera2.v`) e come
correzione "una voce per (modulo, nome, posizione) e non contare `seq.firmem.read_port`". Conviene mettere
`maschera2.v` in `prove-d6/` con il suo esito.

### R2 (MEDIO): due fermate già misurate sulle RAM della MMU, dopo le fermate sui registri, non sono scritte

Dove: `RISULTATI.md` r. 158-164 ("si ferma su ... (S8c-bis) ...: una quarta correzione ... STIMATO 2-3 h in tutto per
le riscritture e i 5 test, e la conversione si può fermare ancora su altro") e r. 176 ("con il conteggio del punto 1
corretto la copia con lo 0 non serve più").

Il revisore esterno del giro 5 ha misurato, con i soli moduli delle SRAM della MMU (`fpga_ram`,
`ct_f_spsram_256x196`, `ct_f_spsram_256x84`, `ct_spsram_*`, non cambiati), altre due fermate, e le ha scritte fra gli
"Aperti". Le ho rifatte (`rev-u5-gstack6/sram/`, file copiati da `rev-u5-est5/`):

- con la RAM a 0, la strada della copia (`sram_init0.v`): `ERRORE: forma di array non riconosciuta: llhd.prb alla riga
  278 (S3)`, uscita 2 (anche in `qa/.qa-evidence/003/`);
- con il conteggio corretto e senza lo 0 (`sram_vere.v` con `togli_doppie.py`): `ERRORE: rete
  "s1/x_ct_f_spsram_256x196/Q" (riga MLIR 18): uso llhd.net.extract non previsto (Q1)`.

Perché contano anche per la MMU intera: nel convertitore i registri si controllano prima degli array e delle reti.
`converti.py` r. 2295-2331: `converti()` chiama prima `self._stato()` (registri: S8c-bis a r. 1772 e r. 1835-1847),
poi legge gli array (S3 a r. 1977) e le reti (Q1 a r. 2025-2039). Le conversioni intere della MMU si sono fermate
tutte sui registri (D6, D6, S8c-bis), quindi non sono mai arrivate alla parte dove i moduli delle SRAM, da soli, si
fermano. Che nella MMU intera la forma sia la stessa non è provato (serve una conversione intera, che non ho rifatto).

Il testo invece dice "una quarta correzione" e "STIMATO 2-3 h in tutto", e al punto 3 che con il conteggio corretto la
copia con lo 0 "non serve più", senza dire che anche quella strada si ferma (Q1). `grep -n "S3\|Q1\|net.extract"
RISULTATI.md prove-d6/*`: nessuna riga.

Perché è MEDIO e non ALTO: nessun numero misurato cambia, la conclusione di U5 resta, e il testo dice già "si può
fermare ancora su altro". Cambia la lista delle correzioni e la stima che legge chi decide.

Correzione proposta: in r. 158-164 aggiungere le due fermate misurate sui moduli delle SRAM (S3 con lo 0, Q1 con il
conteggio corretto), che vengono dopo i registri nell'ordine del convertitore, e togliere "in tutto" dalla stima; al
punto 3, "non serve più" per la memoria, ma la strada senza lo 0 si ferma su Q1 (moduli delle SRAM).

### R3 (BASSO): `COME.md` dice che `rifai.sh` esce con 0 "solo se ogni esito è quello della tabella", ma lo script guarda solo il codice di uscita

Dove: `prove-d6/COME.md` r. 3; `prove-d6/rifai.sh` r. 15-19.

La tabella di `COME.md` dà anche il messaggio ("si ferma, D6", "passa, 1 memoria", "si ferma: memoria senza valore
iniziale ..."). `rifai.sh` confronta solo l'uscita (0 o 2). Prova (`rev-u5-gstack6/albero/`, copia della cartella con
`n5-clock` e `fase1` collegati, solo letti): con `fpga_ram_varianti3.v` cambiato in modo da fermarsi per un'altra
ragione, la riga è `uscita 2, atteso; ERRORE: ... (scrittura con indice variabile fuori misura, H6-bis ...)` e
`esito: 0`. Il resto funziona: con un esito atteso sbagliato (`fpga_ram_varianti3 cima 0`) esce con 1, senza
argomento esce con 1 con il messaggio d'uso, e nella cartella vera dà le stesse 8 righe di `risultati/prove-d6.txt`
(`diff`: uguali; uscita 0, 4,4 s).

Perché è BASSO: oggi gli esiti sono quelli giusti (li ho rifatti, sotto) e il riassunto mostra il messaggio. Ma chi usa
lo script per controllare il convertitore dopo un cambio può prendere un'altra fermata per quella attesa.

Correzione proposta: in `rifai.sh` controllare anche una parola del messaggio (per esempio `D6`, `1 memorie`, `non
tiene come memoria`), oppure in `COME.md` scrivere "esce con 0 se ogni codice di uscita è quello atteso".

### R4 (BASSO): la sezione in cima non dice che anche la copia con la RAM a 0 non è mai stata controllata con i 5 test

Dove: `RISULTATI.md` r. 30-32, riga aggiunta in questo giro: "le copie della MMU riscritte (clock della cella e uscite
su due righe): ... **mai controllate con i 5 test in Verilator**".

La copia con la RAM a 0 (`mmu_init0.v`, scritta da `prova_mmu_init0.sh`) è anche lei un chip cambiato, e il punto 1
dice che "la prova lo deve controllare (chip con 0 contro chip senza 0, ... stesso esito dei 5 test)". Non è stato
fatto: `prova_mmu_init0.sh` (18 righe) non fa girare nessun test (`grep -c "make\|obj_dir\|_test"`: 0) e
`risultati/mmu-init0.txt` ha solo la conversione. La riga in cima nomina solo le riscritture dei clock e delle uscite.

Correzione proposta: "le copie della MMU cambiate (RAM a 0, clock della cella, uscite su due righe) ... mai controllate
con i 5 test in Verilator".

### R5 (BASSO): nel punto 1 è rimasta la lista vecchia "almeno tre cose ... la memoria senza valore iniziale"

Dove: `RISULTATI.md` r. 139-142: "Quindi per la MMU servono almeno tre cose nel convertitore di N5 ...: la memoria
senza valore iniziale, il clock che passa da una cella ... e l'uscita dichiarata su due righe".

Con la diagnosi nuova (r. 115-122) la prima cosa non è "accettare la memoria senza valore iniziale" ma correggere il
conteggio di `memorie_tolte`, e dopo S8c-bis (r. 158-162) le cose sono almeno quattro. Il resto del punto lo dice
bene; questa frase, letta da sola, dice ancora la diagnosi del giro 4.

Correzione proposta: "almeno quattro cose: il conteggio delle memorie di `memorie_tolte`, il clock ..., l'uscita su due
righe e il valore di reset scritto a pezzi (S8c-bis)".

## Corretti (rilievi del giro 5, controllati con la prova)

- **Esterno R1 (ALTO), la fermata della MMU non è circt-verilog: corretto**, con la metà della causa che manca (R1
  qui sopra). Controllato pezzo per pezzo:
  - punto 1 (r. 114-122), "Risultato in breve" (r. 49-54), tabella (riga della MMU) e `RICOGNIZIONE.md` r. 33-35 ora
    dicono che circt-verilog tiene la memoria come `seq.firmem` e che la fermata viene dal conteggio. Vero:
    `spia.py` su `fpga_ram_varianti3.v` mostra `seq.firmem` in tutte e tre le varianti e
    `TOLTE: ['fpga_ram.mem (e,16:23,16:26)']`;
  - "`memorie_tolte` (`converti.py` r. 1497-1535, usato da `converti2.py`)": vero. `def memorie_tolte` è a r. 1497,
    l'ultima riga (`return sorted(tolte)`) a r. 1535; è chiamata a r. 882 dentro `mlir_da_verilog`, che
    `converti2.py` usa (`import converti as C`, r. 25; `C.mlir_da_verilog`, r. 451);
  - "`fpga_ram` così com'è in `mmu_unico.v`": vero. Le prime 52 righe di `fpga_ram_varianti3.v` sono uguali a
    `u5r/mmu_unico.v` r. 672-723 (`diff`: niente). Le tre larghezze della MMU sono 4 e 48
    (`ct_f_spsram_256x196`, `WRAP_SIZE_1 = 4`, `WRAP_SIZE_2 = 48`, r. 843-871) e 42 (`ct_f_spsram_256x84`,
    `WRAP_SIZE = 42`, r. 973-980);
  - punto 2 (regfile): "non è la correzione della MMU" e "qui la regola è giusta: circt-verilog dà un `llhd.sig` con
    un aggregato di zeri e nessuna `seq.firmem`". Vero: `circt-verilog --ir-hw` su `regfile_riscritto.sv` dà
    `%mem = llhd.sig : <!hw.array<16xi8>>` e `%0 = hw.aggregate_constant [0 : i8, ...]`, nessuna `seq.firmem`; la
    spia dà "contate come memorie 0" e la fermata. Il contratto (`FNX-IR-v2.md` r. 128-133) accetta solo
    `seq.firmem`, registro-array o un registro per elemento, quindi la fermata del regfile è voluta;
  - punto 1: "Il regfile ha lo stesso problema" tolto; punto 3 legato alla copia con lo 0 (ma vedi R2).
- **Esterno R2 e gstack R1 (BASSI), 162 blocchi `always`, 136 con fronte, e la spiegazione del 137: corretti**
  (r. 148-150). Rifatto: `grep -cE "^\s*always\b"` dà 162; `grep -cE "always\s*@\s*\(\s*(posedge|negedge)"` dà 142,
  di cui 6 commenti, quindi 136; `grep -c "always @(posedge"` dà 137 = 131 + 6 commenti, e i 5 `always@(` mancano.
  `rev-u5-est5/conta.py` rifatto: `con fronte 136 combinatori 26 {'porta': 5, 'cella_clkin_porta': 131}`.
- **gstack R2 (BASSO), la sezione in cima: corretto** (r. 30-32), con una copia che manca (R4).
- **gstack R3 (BASSO), comandi, top e log di `prove-d6/`: corretto.** `COME.md` ha il comando, i top e gli esiti;
  `rifai.sh` li rifà (vedi R3 per il limite del controllo); i due log fuori dal repository esistono
  (`rev-u5-est4/conv-mmu-clk.log`, `rev-u5-est5/conv-mmu-i0-r2.log`).
- **Tabella "Revisioni", riga 5:** gstack PULITO 0/0/0/3 (`41-`) ed esterno NON PULITO 0/1/0/1 (`42-`): tornano.

## Confermati (affermazioni nuove, con la prova)

- `bash lab/rtl-fpga/g0-u0/u5/banchi/prove-d6/rifai.sh /home/claude/agw/rev-u5-gstack6/rifai`: uscita 0, 4,4 s,
  `riassunto.txt` uguale byte per byte a `risultati/prove-d6.txt` (`diff`: niente). `fpga_ram_varianti1` passa con 1
  memoria, `varianti2` con 2, `varianti3` si ferma con "memoria senza valore iniziale che circt-verilog non tiene come
  memoria"; `filo` e `v95` D6, `sotto` (top `cima`) e `v01` passano. Rifatto anche con lo strumento di gstack
  (`qa/.qa-evidence/001/`, uscita 0).
- Numeri del revisore esterno del giro 5, con i suoi file: `rev-u5-est5/conv-mmu-i0-r2.log` r. 1 `ERRORE: registro
  x_ct_mmu_ptw/lsu_data_flop: valore di reset asincrono non costante: non supportato (S8c-bis)` e r. 2 `MEMORIA:
  uscita 2, 152.6 s, massimo RSS 4912 MiB`; `mmu_i0_r2.v` r. 11346-11364: `lsu_data_flop[58:0]` e
  `lsu_data_flop[63:59]` in due blocchi `always @(posedge forever_cpuclk or negedge cpurst_b)` ("scritto a pezzi da due
  blocchi con reset asincrono": vero); la copia ha la RAM a 0 (`initial mem[fnx_i]` a r. 694) e 4 `output reg` in più
  di `u5r/mmu_init0.v` (4 contro 0: "4 uscite unite" vero). 162/136/131/5: sopra.
- Numeri vecchi rimasti nella riga della MMU della tabella: "153 s e 3.983 MiB" = `u5b/conv/mmu.log` (`153.3 s,
  massimo RSS 3983 MiB`).

## Come ho seguito la skill (gstack `review`, modalità full con `--all-specialists`)

- Letti per intero `review/SKILL.md`, `sections/preamble.md`, `full-workflow.md`, `review-army.md`,
  `edge-case-audit.md`, `plan-completion.md` (parte), `shared-code-reuse.md`, `references/*`, le liste degli
  specialisti `cross-cutting.md` e `testing.md` (parte), e `qa/sections/exploratory.md`.
- `gstack-review-log --start review` e `--start edge-case-audit`: fatti, record chiusi alla fine
  (`issues_found`, 0 critici, 5 informativi; `completed:false`, sotto il perché).
- Gate scan (`gstack-gate-diff 0e2a96f1`): `listed=0 eligible=0`; quindi `Gate edits: none detected (0 listed, 0 read;
  patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: c,cpp)`. Termini vietati: nessuna lista
  nel repository. Learnings del progetto: nessuno trovato. Nessun piano legato al ramo (Step 1.5: non fatto, nessun
  `docs/designs/`).
- `gstack-review-precision select --all-specialists` ha scelto 10 specialisti (contava 2.697 righe perché da 0e2a96f1
  a HEAD ci sono anche i commit dell'ISA v4; il bersaglio vero sono 284 righe di testo, 3 moduli `.v` e uno script di
  24 righe). **In questa sessione non c'è lo strumento per lanciare altri agenti** (manca `Agent`): gli specialisti e
  l'edge-case audit in modalità subagente non sono partiti. Ho applicato io, in linea, le liste che toccano questi file
  (testing e cross-cutting su `rifai.sh`: da qui R3; security, data-migration, api-contract, design, performance,
  state-machines: niente da guardare in un file di testo e uno script che legge e scrive solo nella sua cartella).
  Per la regola della skill questo rende la revisione `completed:false`: lo scrivo come copertura che manca, non come
  pulito della skill. Il revisore esterno indipendente lo lancia chi mi ha lanciato.
- Edge-case audit in linea (`EDGE-CASE AUDIT (inline):`): su `rifai.sh`, cartella con spazi (citata), `ambiente.sh`
  o `python` mancanti (uscita diversa da quella attesa, quindi "NON ATTESO" ed esito 1), `e=1` dentro la pipeline
  perso ma ripreso dal `grep` finale (provato: esce con 1). Rilievo nuovo: nessuno oltre a R3.
- Codex: `CODEX_MODE: not_installed` (outside voice non disponibile, come dice CLAUDE.md).
- Domande della skill che non potevo fare (telemetria, learnings fra progetti): non fatte, lasciate come sono
  (telemetria spenta).
- Prove di QA: 3 catture con `gstack-qa-evidence` (`qa/.qa-evidence/001-003`), le altre con comandi semplici e uscite
  salvate nelle cartelle sopra.
