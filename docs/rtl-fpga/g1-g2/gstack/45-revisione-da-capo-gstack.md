# G1-G2: revisione da capo (gstack `review`, full review con `--all-specialists`) — 23/12/2026

Revisore: un'istanza di Claude che non ha scritto il codice. Oggetto: tutto il codice di `lab/rtl-fpga/g1-g2/`
(`genera.py`, `confronto_casuale.py`, `programma.py`, `guscio_comune.cpp/.h`, `nomi.cpp/.h`, `prova_*.sh`,
`prova_nomi.py`, `rifai_g12.sh`), letto come nuovo, non come diff. Checkout: `6c0e3a98` (merge sopra `6db27969`; nessun
file di `lab/rtl-fpga/g1-g2` cambia fra i due: `git diff 6db27969 HEAD --stat -- lab/rtl-fpga/g1-g2` vuoto). Nessun file
del repository cambiato tranne questo rapporto; prove in `/home/claude/agw/rev-dacapo-gstack/`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, comandi qui sotto):** due modi in cui il guscio dà valori diversi dal chip senza fermarsi
  (R1, R2), con i numeri; la correzione di R1 provata senza cambiare file del repository (`--single-unit`); una
  fermata su un chip normale (R3) e il modo di aggirarla; 13 forme comuni che devono fermarsi o dare la traccia del chip
  (sezione "Confermati").
- **NON verificato:** `rifai_g12.sh` non rifatto (vietato dal compito; l'ultima corsa è in `/home/claude/agw/g22r1`);
  la correzione di R1 non è provata sui chip di `rifai_g12.sh` né su PicoRV32 (`--single-unit` può cambiare altri
  passi del convertitore che leggono i file uno per uno, per esempio `valori_iniziali_non_supportati` e
  `_lingua_begin_keywords` in `fase1/fnxir/converti.py`: non l'ho controllato); simulatori a 4 stati (non ce ne sono
  qui).

## Come ho usato la skill gstack

- Skill: `gstack` → `review` (`~/.claude/skills/gstack/review/SKILL.md`), letti `sections/full-workflow.md`,
  `sections/review-army.md`, `checklist.md`, `references/blocker-gate.md`, `sections/edge-case-audit.md` (inizio).
  `gstack-review-log --start review` e `--start edge-case-audit` fatti; `gstack-review-precision gate` fatto sui due
  rilievi gravi (esito: 2 CRITICAL, bloccanti); risultato registrato con `gstack-review-log --finish`.
- Non è un diff: la base è il codice intero. Il gate-scan (`gstack-gate-diff`) e i passi della coda di versione non
  si applicano (nessun diff, nessun test cambiato): "Gate edits: none: nessun diff da leggere".
- Specialisti (`--all-specialists`): in questa istanza non c'è lo strumento Agent, quindi gli specialisti non sono
  partiti come sotto-agenti: ho applicato io le loro liste (testing, maintainability, reliability, simplification,
  cross-cutting, security per la parte shell) dentro questo passo. Scritto perché sia visibile.
- Revisore esterno della skill: `gstack-codex-probe preflight` → `CODEX_MODE: not_installed`. Per la regola del
  progetto serve un'altra istanza di Claude con solo i file e la domanda: la deve lanciare chi mi ha chiamato.
- PR type: application (Python, C++, shell). Categorie del checklist senza oggetto qui (SQL, LLM, async, ORM, tempi,
  tastiera): non applicabili. Shell injection: `subprocess.run` sempre con liste di argomenti, mai `shell=True`.

## Domanda 1: la struttura regge, o è un insieme di toppe?

**Regge in gran parte; una parte no: quella delle macro e delle direttive.**

Come `genera.py` decide cosa accettare (in ordine):
1. il convertitore della fase 1 rifiuta molto da solo (provato qui sotto: negedge, due clock, fronte su un dato,
   ritardi, valori di serie sulle porte, `$readmemh`, divisione, cicli `for`, `=` in un blocco con fronte letto fuori);
2. `controlla_rapporto` (r. 322-338): avvisi H6/H6-ter e operazioni scartate con un effetto;
3. `controlla_albero` (r. 189-229) sull'albero di Verilator: indici che possono uscire, `unique`/`priority`;
4. `uscite_bloccanti` (r. 254-312): uscite che cambiano con `=`, e fermata su più fronti in un blocco;
5. il confronto a ingressi a caso (`confronto_casuale.py`): rete di sicurezza statistica;
6. `direttive_da_verilog` + `macro_controllate` (r. 391-634): `timescale`, direttive e macro ripetute o controllate
   nel guscio.

I punti 1-5 sono un impianto a strati coerente: ognuno ha un compito chiaro e il confronto prende quello che gli altri
non vedono (lo dimostrano i chip `tagliato`, `reset_*`, `timer`, `trappola`). La parte che lavora al fronte del
clock è solida: una batteria di 14 uscite larghe fino a 140 bit (moltiplicazioni, spostamenti, confronti con segno,
`$countones`) dà la traccia del chip per 4000 cicli (sotto).

La parte 6 è il punto debole: circa 250 righe che rifanno a mano, con espressioni regolari, il preprocessore di
Verilator (ordine dei file, guardie, `ifdef` nei corpi delle macro, `undef`), corrette in 5 giri di fila (18-22).
Soprattutto poggia su un modello sbagliato del convertitore: `macro_controllate` e `direttive_da_verilog` leggono i
file come un'unica unità di compilazione (come Verilator), ma il FNX-IR lo fa circt-verilog **un file per volta**
(`fase1/fnxir/converti.py` r. 66-70, nessun `--single-unit`). Le due cose si contraddicono, e R1 lo prova con un
valore sbagliato.

Sovrapposizioni, contraddizioni e pezzi morti trovati (non rilievi, salvo dove detto):
- **Morto:** in `uscite_bloccanti` il seguito di `assign porta = var` (`alias`, r. 296-299) e delle porte di istanza
  (`celle`, r. 300-303) non si raggiunge mai: il convertitore ferma prima ogni variabile scritta con `=` e nominata
  fuori dal suo blocco. Provato: `chip/al_a.v` (`assign q = t`), `al_b.v` (`t[7:0]`), `al_c.v` (`{t[7:4], t[3:0]}`) e
  `chip/cella.v` (`sub u(.y(q))`) si fermano tutti con "variabile ... scritta con '=' in un blocco con fronte e
  nominata anche fuori". `RISULTATI.md` lo dice già ("nessuna prova passa di lì").
- **Sovrapposizione voluta:** il controllo degli indici di `controlla_albero` è un pezzo di quello che fa il
  confronto; il controllo "più di un fronte" di G1 copre anche i registri interni, il convertitore solo i domini di
  clock. Nessuna delle due si contraddice.
- **Contraddizione di regola (scritta in `RISULTATI.md`, quindi non è un rilievo):** per gli avvisi del convertitore
  `genera.py` si ferma e serve `--accetta-rapporto`; per i `full_case`/`parallel_case` tenuti (PicoRV32,
  `attributi_case_tenuti`, r. 823-828) va avanti da solo con una riga "ATTENZIONE". Due regole diverse per la stessa
  cosa ("il convertitore traduce diverso da Verilator").
- **Prove:** nessuna prova di `rifai_g12.sh` dà più di un file a `--verilog` (tutte le chiamate in `prova_*.sh` hanno un
  solo file: `grep -n -- '--verilog' prova_*.sh`), quindi il ramo a più file (`nargs='+'`) non è mai provato: è la
  strada di R1.

## Domanda 2: c'è un elenco chiuso delle forme ammesse? Il guscio può accettare in silenzio una forma non provata?

**No, non c'è un elenco chiuso, tranne per le macro. Sì, il guscio può ancora accettare in silenzio forme non provate:
due esempi provati (R1, R2).**

Fuori dalle macro `genera.py` accetta tutto quello che accetta il convertitore, meno un elenco di cose vietate (avvisi
del rapporto, prefissi `verif.`/`sim.`/`sv.`, indici che possono uscire, `unique`/`priority`, più fronti), con il
confronto a ingressi a caso come rete. È un elenco di divieti, non di permessi: una forma nuova passa se il confronto
non la tocca. Che il confronto non sia una dimostrazione è già scritto fra i limiti (stati rari); R1 e R2 sono diversi:
non vengono da uno stato raro del chip, ma da come è costruito il chip (più file, cartelle degli header), e non sono
scritti.

Anche la strada "solo forme provate" delle macro ha un buco: la forma (a) ("una macro che il chip definisce fuori da
ogni `ifdef` prima di provarla: da lì il suo stato non dipende dal banco", `genera.py` r. 440-441) è vera per Verilator
ma non per il FNX-IR quando la definizione è in un file e la prova in un altro (R1).

## Domanda 3: quale parte non regge, perché, cosa rifarei

**Non regge la catena del preprocessore (macro, include, direttive); il resto regge.**

Perché: tre programmi leggono lo stesso chip con tre preprocessori diversi (Verilator per il chip, il confronto e
`direttive_da_verilog`; circt-verilog file per file per il FNX-IR; le espressioni regolari di `macro_controllate` per i
controlli), e il guscio dipende anche da come l'utente compila il chip (ordine dei file, `-I`, `+define+`), che
`genera.py` non vede.

Cosa rifarei, solo lì:
1. **Un solo modello di unità di compilazione per tutti.** Il minimo: `--single-unit` a circt-verilog (provato su R1:
   il FNX-IR passa da `const 8 #1` a `const 8 #2` e il guscio dà `q 42` come il chip). Meglio: un solo testo del chip
   dopo il preprocessore, fatto una volta, dato al convertitore, al confronto e ai controlli.
2. **Il guscio controlla il "build" dell'utente invece di indovinarlo.** Nel guscio, `include` degli stessi header
   (cercati con il percorso dell'utente) e, per ogni macro che il chip usa o prova, un controllo del suo stato e del
   suo valore rispetto a quelli con cui è fatto il guscio (fermata con messaggio se diversi). Così si coprono R2 e il
   limite aperto del `+define+` su una macro usata senza `ifdef`, e si possono togliere le regole (a)/(b) e i legami.
3. **Un'opzione `-I` di `genera.py`** (R3), usata da Verilator, dal convertitore e dalla ricerca degli header.
4. Una prova a più file e una con un header in un'altra cartella in `rifai_g12.sh`.

## Rilievi (giro unico di questa revisione da capo)

| # | Voto | Dove | Cosa |
| --- | --- | --- | --- |
| R1 | **ALTO** | `fase1/fnxir/converti.py` r. 66-70 (anche `genera.py` r. 916 e r. 440-441) | chip a più file: una macro definita nel primo file e provata con `ifdef` nel secondo. Verilator (chip, confronto, controlli delle macro) la vede definita, circt-verilog no (un file = un'unità). Il FNX-IR prende l'altro ramo; il confronto lo vede solo se lo stato si raggiunge a caso. Chip `q 42`, guscio `q 41`, senza avvisi |
| R2 | **MEDIO** | `genera.py` r. 78-80 e 452-463 (`_cartelle`, `trova`) | il guscio è fatto con gli header delle cartelle dei file del chip; se l'utente compila il chip con un `-I`/`+incdir+` davanti che ha un header con lo stesso nome, il chip cambia e il guscio no. Chip `q 45`, guscio `q 41`, senza avvisi. Non scritto fra i limiti |
| R3 | **BASSO** | `genera.py` r. 893-903 (nessuna opzione `-I`) | un chip con gli header in un'altra cartella (`rtl/` e `include/`, la forma comune) ferma `genera.py` con l'errore di Verilator; si aggira mettendo l'header nella lista `--verilog` (provato), ma non è scritto |

Totale: 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO. **Esito: NON PULITO.**
(In gstack: `Pre-Landing Review: 3 issues (2 critical, 1 informational)`; `gstack-review-precision gate`: R1 e R2
CRITICAL, bloccanti. Il voto del progetto per R2 è MEDIO perché serve un build che legge un header diverso da quello dato
a `genera.py`, la stessa famiglia del limite aperto del `+define+`.)

### R1 (ALTO): macro fra file diversi

Chip (scritto da me, `/home/claude/agw/rev-dacapo-gstack/chip/ordine/`):
- `def.v`: `` `define OR_VELOCE ``
- `or2.v`: `` `ifdef OR_VELOCE `` → `q <= (addr == 32'h4000_0010) ? d + 8'h02 : d;` `` `else `` → `... d + 8'h01 ...`

Comandi e risultati:
1. `genera.py --top oc --verilog def.v or2.v`: passa. Resoconto: "controlli del sorgente ... niente che vada diverso";
   "a caso: 8000 cicli uguali, 1 registri"; "macro controllate dal chip: nessuna". Nel FNX-IR `%5 = const 8 #1`
   (ramo `else`).
2. Banco `banco/tb_oc2.sv` (scrive `addr = 32'h4000_0010`, poi legge `q`), Verilator 5.054 `--binary`, stessi file
   nello stesso ordine: chip `tb q 42`, guscio `tb q 41`. Nessuna fermata, nessun avviso.
3. Lo stesso chip senza lo stato raro (`chip/ordine/or.v`): `genera.py` si ferma al confronto ("ciclo 0: registro q
   diverso: interprete 0x53, verilator 0x54"), quindi la differenza c'è sempre, la rete la prende solo se ci arriva.
4. Causa: `converti.py` r. 66-70 passa i file a circt-verilog senza `--single-unit` (`circt-verilog --help`:
   "--single-unit - Treat all input files as a single compilation unit"). Prova della correzione senza cambiare il
   repository (`unita_sola.py`, che aggiunge `--single-unit` da fuori): FNX-IR `const 8 #2`, guscio `tb q 42`, uguale
   al chip.

### R2 (MEDIO): header scelto dal percorso di include dell'utente

- `chip/inc_ip/ic.v` (`` `include "ic_cfg.vh" ``, `q <= d + `IC_PASSO`), accanto `ic_cfg.vh` con `8'h01`; in `proj/`
  un `ic_cfg.vh` con `8'h05`.
- `genera.py --top ic --verilog chip/inc_ip/ic.v`: passa, 0 macro controllate.
- Banco `tb_ic.sv` con `-Iproj -Ichip/inc_ip` (o solo `-Iproj`): chip `tb q 45`, guscio `tb q 41`. Con il solo
  `-Ichip/inc_ip`: tutti e due `q 41`. Senza `-I` il chip non si compila (Verilator non cerca nella cartella del file),
  quindi un `-I` l'utente lo dà sempre.
- `guscio_ic.sv` non include niente e ripete solo `` `define IC_PASSO 8'h01 `` dopo il modulo: non c'è modo che si
  accorga dell'header dell'utente.

### R3 (BASSO): nessuna opzione `-I`

- `chip/sep/rtl/ic.v` con l'header in `chip/sep/include/`: `genera.py --verilog chip/sep/rtl/ic.v` si ferma con
  "%Error: Exiting due to 1 error(s)" (Verilator `-E` non trova l'header).
- `genera.py --verilog chip/sep/include/ic_cfg.vh chip/sep/rtl/ic.v`: passa, confronto uguale. Il modo di aggirarlo
  non è scritto in `genera.py` né in `RISULTATI.md`.

## Confermati (provati, reggono)

| Chip (in `/home/claude/agw/rev-dacapo-gstack/chip/`) | Esito |
| --- | --- |
| `neg.v` (solo `negedge`), `mix.v` (posedge e negedge in due blocchi) | fermata: "il clock non è un ingresso del modulo" |
| `dueclk.v` (due clock), `flag.v` (`@(posedge go)` su un dato) | fermata: "due domini di clock" |
| `ritardo.v` (`q <= #1 d`) | fermata: "operazione sconosciuta llhd.prb" |
| `difetto.sv` (porta con valore di serie `input en = 1'b1`) | fermata: "valore iniziale su una porta" |
| `rom.v` (`$readmemh`) | fermata: "forma di array non riconosciuta" |
| `ops.v` con `/` e `%` | fermata: "divisione e resto non supportati in v1"; con `**`: "math.ipowi"; con `for`: "ciclo in un processo"; con `a[s % 70]`: fermata prudente di `controlla_albero` |
| `ops.v` (14 uscite, 6-140 bit: `*`, `<<`, `>>`, `>>>`, confronti con segno, `$countones`, sottrazioni larghe) | guscio = chip per 4000 cicli con il banco `tb_op.sv` |
| `sg1.v`-`sg4.v` (indici con segno su bit e pezzi) | confronto uguale: Verilator e FNX-IR fanno lo stesso |
| `al_a/b/c.v`, `cella.v` (uscita con `=` attraverso `assign` o istanza) | fermata del convertitore (vedi "Morto") |
| `+define+IC_PASSO=8'h05` su una macro che il chip definisce senza `ifdef` | chip `q 45`, guscio `q 41`, avviso `DEFOVERRIDE` di Verilator: il limite scritto in `RISULTATI.md` r. 50 ("vince la riga di comando") è vero |

## Aperti

- R1, R2, R3 da correggere (o, per R2, da scrivere fra i limiti con il motivo); le correzioni vanno a un revisore nuovo.
- Controllare se `--single-unit` cambia gli altri passi del convertitore che leggono i file uno per uno, e rifare
  `rifai_g12.sh` dopo la correzione.
- Revisore esterno: `CODEX_MODE: not_installed`; un'altra istanza di Claude la deve lanciare chi mi ha chiamato.
