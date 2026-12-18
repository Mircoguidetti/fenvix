# N4-memoria, giro 2: gstack `review` (full, --all-specialists) (18/12/2026)

Oggetto: commit `ca32cfd` + `d0ca4d2` insieme, diff contro `95f13e0` (ramo `claude/agenti`):
`docs/rtl-fpga/n4-memoria/N4-MEMORIA.md` e `lab/rtl-fpga/n4-memoria/` (programmi e risultati). Ho giudicato lo stato di
adesso dei file, da capo. Skill gstack `review` 1.113.0.0, letta da `/root/.claude/skills/gstack/review/SKILL.md` e dalle
sue sezioni (`preamble`, `full-workflow`, `review-army`), non modificata. Non ho corretto nessun file del lavoro: c'è solo
questo rapporto. I programmi li ho rilanciati in `/tmp/rev2`, fuori dal repo. Non ho rifatto la compilazione del 64 core.

## Come è stata fatta

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `BRANCH: claude/agenti`, `SESSION_ID 513-1797590559-f88ee918`.
  L'avvio ha chiesto la telemetria. Non l'ho chiesta all'utente e non l'ho cambiata: resta `off` (deciso da Claude, da rivedere).
- `gstack-review-precision select --all-specialists`: `DIFF_LINES: 4772`, `PR_TYPE: mixed`, `REVIEW_MODE: multi-agent`,
  `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting.` **Qui non posso lanciare sotto-agenti** (non ho lo strumento Agent):
  ho fatto i 10 specialisti **in linea**, uno dopo l'altro. L'esito di ognuno è in fondo.
- Codex: **non installato** (`which codex`: assente; `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`).
  Quindi non c'è una voce esterna (Step 4.8). `EDGE-CASE AUDIT (inline):` l'ho fatto in linea (in fondo).
- Gate scan (`gstack-gate-diff 95f13e0`): `GATE_SUMMARY: listed=2 eligible=2 inspected=2 unread=0 tagged={RH-13:2}`.
  Sono i due `# noqa: E402` di `compila_e_misura.py` e `quota_ripetuta.py`: gli import vengono dopo `sys.path.insert`,
  quindi la soppressione è giustificata. Il `.tsv.gz` è binario e non è stato letto dallo strumento. **Gate edits: none**:
  non c'è nessuna soglia o prova allentata. `gstack-banned-terms`: `none` (il repo non ha un elenco).
- Punti di approvazione della skill (learnings fra progetti, Fix-First): ho scelto la raccomandazione, cioè un rapporto
  senza correzioni. **Deciso da Claude, da rivedere.** `gstack-review-precision gate` non serve, perché CRITICO = 0.

## Cosa ho rifatto (comando e risultato)

| Controllo | Comando (in `/tmp/rev2`) | Risultato |
| --- | --- | --- |
| Fonte di lr10 | `git log -1` in `/tmp/ext/parendi-paperspace-demo` | `46cb8a77c078…`, 15/02/2024, come nel documento; 1.568 file, 70 MB |
| O7, primo modo | `N4_LISTA=… python3 -I memorie_verilog.py $V --quante 15` | uguale a `o7-lr10.txt` (diff vuoto); lista uguale a `o7-lr10-lista.tsv.gz` |
| O7, secondo modo e punto 6 | `bash memorie_verilog.sh $V mt-mm_32.dump mt-mm_32.hex` | uguale a `o7-lr10-awk.txt` (diff vuoto) |
| O7, dump e `crt.S` | `sed -n 85,100p mt-mm_32.dump`, `sed -n 118,135p crt.S` | r. 89-95: `auipc tp`…`bgeu a0,a1,8000010e` verso se stessa; `crt.S` r. 123-125 "assume only 1 core", r. 127-131 pila da 16 KiB: tutto come scritto |
| O7, il programma finisce con un core | dump: `_start` passa `a1 = 1` a `_init` → `thread_entry(cid, nc)` → `barrier(nc)` | con `nc = 1` la barriera non aspetta gli altri core: la corsa non si blocca con 96 core fermi |
| O7, memoria toccata | `_end+0x3f = 0x80005a7f`, `tp = 0x80005a40`, pila fino a `0x80009a40`; `_tbss_end = 0x80005ac4` | 39.488 byte, sotto 64 KiB; `malloc`/`sbrk`: 0; `.hex` 8.192 righe da 16 cifre esadecimali, l'ultima non zero è la 2.368 |
| O7, Makefile | `large/rocket/Makefile`, `medium/rocket/Makefile` r. 28 | `DIMS 10x10`, `ROCKET_SIZE Big`, `BINARY_PATH …mt-mm_32.hex`, `make build_ipu` |
| O7, `SimTLRAM.sv` r. 318 | `sed -n 310,330p` | `.SIZE(16384)` alla r. 318 |
| O7, contratti | `isa.csv` r. 23-24, `ISA.md` r. 38-40 e §7 | in `LLD` sono liberi i bit 36-15, in `LST` i bit 58-48; W ≤ 32.768 vuol dire una nuova ISA: tutto come scritto |
| O7, il nostro 64 core | `FnxRocket.scala` r. 42/47 `WithExtMemSize(0x10000)`; `memorie.tsv` `mem/srams/mem` 8.192 × 64 | 64 KiB, come scritto |
| O8, primo modo | `conti_n4.py` con gli stessi argomenti, `--bram 4` e `2` | uguale a `o8-o5-conti.txt` (diff vuoto, righe di commento escluse) |
| O8, secondo modo | `awk -f conti_n4.awk` con gli stessi S, G, BR | uguale a `o8-o5-conti-awk.txt` (diff vuoto, a parte le righe vuote) |
| O8, coerenza degli ingressi | somma di `memorie.tsv` per core contro la colonna `parole_memoria` di `core.tsv` | uguali per tutti i core |
| O5, primo modo | `quota_ripetuta.py` sui 4 blocchi (64 core con `--scrivi-w`) | uguale a `o5-quota.txt`; l'elenco W rifatto è uguale byte per byte a `/tmp/n4/c64/w.tsv` e `/tmp/n4/gem/w.tsv` |
| O5, secondo modo | `quota_ripetuta.sh` (jq) e `quota_w.sh` (jq + awk) | uguale a `o5-quota-jq.txt`, in tutte le righe |
| Programmi rifatti | `sha256sum` dei FNX-IR; `sposta-64core-cpp.txt` r. 2; `compilatore-corsa.txt` r. 3 e 27 | sha `8c776d27000c6f7c` e `028ab908a756c89e`; VCPL 2.927 e 1.470.854 operazioni; Gemmini 123.145 op, 161 memorie, vcpl 3.969, 217.064, 2.951: tutto come scritto |
| Riferimenti a righe | `PIANO-v4.md` r. 36-38, `CAPACITA.md` r. 276-282, 279, 281, §0 (r. 31-32), §1 (r. 65), §2, §6 (r. 205, 214), `legalizza.py` r. 452, `compila.py` r. 81-83, `costo.py` r. 6, `catene-mux.txt` r. 74, `CONTROLLO.md` N4 (r. 248-263) | tutti al posto giusto |
| Numeri del testo | a mano sui file rifatti: 518 core con memoria, uncore 80.582, +19/+39%, +8/+16%, +18/+58%, 2.713/332 ≈ 8,2, costi 3-4 g e 8-11,5 g, durata 0,9 h | giusti |

## Rilievi provati

### M1. MEDIO: il controllo "al posto … basta" della forma "1 core su N" conta le URAM, non i core con memoria (`conti_n4.py` r. 113-119, `conti_n4.awk` r. 44-46; `N4-MEMORIA.md` r. 177-179)

Il codice confronta il totale delle URAM che servono "al posto" con il totale delle URAM che ci sono:
`'basta' if max(serve_posto) <= min(disp)`, con `disp = core // N * 2`. L'awk fa lo stesso: `(mxp <= mi ? "basta" : …)`.
Ma nella forma proposta le URAM di dati stanno a coppie, in `core/N` core fissi. "Al posto" vuol dire che le memorie
restano nei core scelti dal compilatore di oggi, e lì servono tanti core con memoria quanti sono i core che oggi hanno
memorie. Il conto mostra che non bastano:

```
awk -F'\t' 'NR>1 && $4>0{n[$1]++} END{...}' risultati/c64-f8-k256.core.tsv
FPGA 0: 66   FPGA 1: 60   FPGA 2: 63   FPGA 3: 66   FPGA 4: 66   FPGA 5: 61   FPGA 6: 68   FPGA 7: 68
```

Con "1 core su 4" ci sono 256 / 4 = **64** core con memoria per FPGA. In 5 FPGA su 8 i core con memoria sono di più
(66, 66, 66, 68, 68). Eppure `o8-o5-conti.txt` stampa "1 core su 4 con 2 URAM: … al_posto al più 72 (basta)", e
`N4-MEMORIA.md` r. 178 scrive "bastano per il 64 core (servono 10 insieme, 72 al posto)". Su Gemmini lo stesso errore
c'è nella riga "1 core su 2 … al_posto al più 69 (basta)": i core con memoria sarebbero 80 / 2 = 40, ma oggi i core con
memorie sono 62. In più, i core con memoria della proposta sono in posti fissi (uno ogni N), quindi "al posto" vale solo
se coincidono con quelli scelti dal compilatore.

Peso: la raccomandazione (r. 52) e il costo (§5, "memorie solo nei core con memoria, messe insieme") usano già
"insieme", e lì il controllo è giusto: 10 e 14 URAM, che stanno in 5 e 7 core. La conclusione su O8 quindi non cambia.
Sono sbagliati la frase della r. 178 (il 64 core non va bene "al posto" nella forma 1 su 4, quindi anche per lui
serve il compilatore che mette insieme) e le righe "basta" stampate dai due programmi. I due modi indipendenti usano lo
stesso criterio sbagliato, quindi il secondo modo non poteva trovarlo. Confidenza 9/10.

### M2. MEDIO: un orario futuro etichettato MISURATO, di nuovo (`N4-MEMORIA.md` r. 267-270)

Il testo dice: "**Durata vera (MISURATA dagli orari):** … giro 1 di revisione 10:20-10:31, correzioni fino alle
11:00 circa". Ma quella riga è entrata nel commit `d0ca4d2` alle **10:42:13 UTC**
(`git log --format='%cI' -1 d0ca4d2` → `2026-12-18T10:42:13+00:00`, e
`git show d0ca4d2:…/N4-MEMORIA.md | grep -n 11:00` → r. 270). Quando ho controllato erano le 10:49 UTC (`date -u`).
Le 11:00 sono quindi una previsione, non una misura. È lo stesso tipo di rilievo M2 del giro 1, che era stato corretto
solo per il primo orario. Il resto della durata è giusto: 09:26 → 10:19 fa circa 0,9 h. Confidenza 10/10.

### B1. BASSO: "Tutte le altre (5.497)" è sbagliato: sono 5.502, e nessun programma stampa quel numero (`N4-MEMORIA.md` r. 94)

Le righe della tabella sono: 1 banco di prova, 4 `cc_banks`, 97 `data_arrays_0`, 1 `cc_dir`. Quindi le altre sono
5.605 − 1 − 4 − 97 − 1 = **5.502**. Lo conferma la lista del programma (`o7-lr10-lista.tsv.gz`):
`awk -F'\t' '$1<=4096' lista.tsv | wc -l` → **5502**. La distribuzione è: 1 × 65.536, 101 × 8.192, 1 × 6.656, poi
194 × 4.096 e il resto più piccolo. Nessun file in `risultati/` stampa 5.497. Il resto della tabella e la frase della r. 37
("le altre 5.604 … in 16 KiB o meno") sono giusti.

### B2. BASSO: `esegui.sh` e le intestazioni dei risultati non rifanno tutti i comandi scritti (`esegui.sh` r. 15-16 e r. 31; `o5-quota-jq.txt` r. 1)

- `esegui.sh` r. 15 lancia `memorie_verilog.py` senza `N4_LISTA`, quindi non riscrive `o7-lr10-lista.tsv.gz`.
  La r. 16 lancia `bash $QUI/memorie_verilog.sh $V` senza il `.dump` e il `.hex`, quindi **non fa il punto 6**: è la
  lettura del dump che regge la soluzione A di O7. L'intestazione di `o7-lr10-awk.txt` invece scrive il comando con
  `$B/mt-mm_32.dump $B/mt-mm_32.hex`. Lo script dice di sé "tutti i passi, in ordine, come sono stati fatti", e qui non è vero.
- `esegui.sh` r. 31 rimanda per il passo 5 ai "comandi in testa ai file di risultati/". Ma `o5-quota-jq.txt` non scrive
  i comandi di `quota_w.sh` (espressione e `DA_TOGLIERE`), né il `DA_TOGLIERE` di `quota_ripetuta.sh` per le corsie.
  E l'argomento cambia il risultato: senza `DA_TOGLIERE` le corsie escono come "copie 48 … 15 x 791 1 x 813 16 x 295
  16 x 166" invece di "copie 16 … 1 x 1274 15 x 1252" (l'ho provato). La percentuale invece non cambia (9,09%).
  Quindi i numeri del documento sono giusti, ma per rifarli bisogna indovinare gli argomenti.

## Controllati e senza rilievo

- O7: i numeri della tabella e delle note (65.536 / 8.192 / 6.656; 97 core; 5.605 memorie; 1.914.345 e 1.848.809
  parole; 116,84 e 112,84 URAM; 4.423 sotto 64 parole; 131.072 bit = `catene-mux.txt` r. 74). La soluzione A (64 KiB
  = 32.768 parole = 2 URAM, cioè `W_MAX`) e la soluzione B (i bit liberi di `LLD`/`LST`) tornano.
- O8: tutte le celle delle due tabelle del §3 e i numeri di "In breve" punto 2 coincidono con i due programmi. Il
  first-fit dà già l'ottimo: ceil(somma / 16.384) = 10 e 14.
- O5: tutte le celle della tabella delle quote e di quella del guadagno; 316-370, 288-309, 630-840 / 756-1.008; la
  variante "due programmi in una URAM": il più pieno è 1.407 nel 64 core, in Gemmini il più piccolo è 2.386.
- Etichette: MISURATO per le misure (posto, quote, memorie, dump); STIMATO per "insieme", "una a testa", core per
  FPGA, G, costi; RIPORTATO per la fonte di lr10 e per UG573/UG974. Non ho trovato un numero con l'etichetta sbagliata,
  a parte M2.
- Una frase ambigua, che quindi non è un rilievo: "G = 8 … sotto 1 URAM di differenza su 80" (r. 205). Se vuol dire
  G = 8 contro G = 16 per le sole corsie, la differenza è 0,45 URAM ed è giusta. Se vuol dire "tutto a G = 8" contro
  "PE a 32 e corsie a 8", la differenza è 46,7 − 43,8 = 2,9 URAM. Non si può provare quale delle due intendesse.
- `CAPACITA.md` §6 ha ancora il 99,3% STIMATO, che qui è superato dal 94,5% MISURATO. `CAPACITA.md` non è in
  `docs/memos/`, quindi la regola "aggiornare la sezione in cima nello stesso commit" non lo copre, e il documento N4
  scrive chiaramente il nuovo numero. Non è un rilievo, ma è da tenere presente.

## Specialisti (in linea) e audit dei casi limite

| Specialista | Esito |
| --- | --- |
| security | nessun rilievo. `valuta()` usa `eval`, ma con i builtins vuoti e i caratteri limitati da `fullmatch`; gli ingressi sono file locali |
| data-migration | non si applica: niente schema né dati persistenti; i risultati sono file nuovi |
| api-contract | nessun rilievo: le uscite e gli usi scritti nelle docstring corrispondono; l'uso di `conti_n4.py` funziona (rifatto) |
| design | non si applica: niente interfaccia |
| performance | nessun rilievo: il 64 core in `quota_ripetuta.py` gira sotto `ulimit -v 12 GB` e finisce |
| state-machines | non si applica (`SCOPE_STATE_MACHINE=false`) |
| testing | M1: due modi "indipendenti" con lo stesso criterio sbagliato non si controllano a vicenda; B2: riproducibilità |
| maintainability (consiglio) | B2 |
| simplification (consiglio) | niente da segnalare che cambi i numeri |
| cross-cutting | M1 (il documento e i due programmi), M2 (lo stesso rilievo del giro 1 è tornato) |

`EDGE-CASE AUDIT (inline):`
- `conti_n4.awk` non svuota `lib[]` fra una FPGA e l'altra, ma `nb` riparte da 0 e si leggono solo le caselle appena
  scritte: è giusto.
- `--s/--G` di numero diverso: `zip` tronca senza dirlo. Con gli usi scritti non succede: non è un rilievo.
- `memorie_verilog.sh` scrive `/tmp/n4_ext.txt` e `/tmp/n4_split.txt` con un nome fisso: due corse insieme si pestano i
  piedi, ma non è successo e i numeri sono rifatti. Non è un rilievo.
- Memorie più grandi di una URAM nel first-fit: sono trattate a parte da tutti e due i programmi (il 64 core ne ha una da
  32.768: è il motivo di "una a testa" 126 su 125 memorie nella FPGA 3).

## Pre-Landing Review: 4 rilievi (0 CRITICO, 4 informativi)

- [INFORMATIONAL] (9/10) `lab/rtl-fpga/n4-memoria/conti_n4.py:119` e `conti_n4.awk:46`, `N4-MEMORIA.md:178`: il
  controllo "al posto basta" conta le URAM e non i core con memoria (M1, MEDIO).
- [INFORMATIONAL] (10/10) `docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:270`: un orario futuro etichettato MISURATO (M2, MEDIO).
- [INFORMATIONAL] (10/10) `docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:94`: 5.497 invece di 5.502 (B1, BASSO).
- [INFORMATIONAL] (9/10) `lab/rtl-fpga/n4-memoria/esegui.sh:16`: il passo 6 e gli argomenti di `quota_w.sh` non sono
  rifatti né scritti (B2, BASSO).

Gate edits: none: nessuna prova o soglia allentata (2 parti RH-13 giustificate).
Codex: non installato (`CODEX_MODE: not_installed`), quindi non c'è una voce esterna in questa skill.

## Verdetto

**PULITO**: zero CRITICO e zero ALTO provati.
Conteggio: CRITICO 0, ALTO 0, MEDIO 2 (M1, M2), BASSO 2 (B1, B2).
