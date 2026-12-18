# review (gstack) dei risultati A4 e A2 (N4), 18/12/2026

Obiettivo (fisso): commit 9321112, 0ca8135, 4fba9d1 del ramo `claude/agenti` (`git diff ba5ece1..4fba9d1`, 25 file,
6.193 righe): `PIANO-A4-A2.md`, `RISULTATI-A4-A2.md`, le modifiche a `N4-MEMORIA.md`, `lab/rtl-fpga/n4-memoria/a4/` e
`lab/rtl-fpga/n4-memoria/a2/`; più il controllo che le correzioni chieste da `10-plan-eng-review-a4-a2.md` e da
`revisore-esterno-piano-a4-a2.md` siano fatte.

Skill: gstack `review` 1.0.0 (preambolo 45dd687aefbf), modalità "full review" con `--all-specialists`, eseguita da
un revisore Claude lanciato dalla sessione principale. Non ho modificato file del repo (unico file scritto: questo).
Prove fuori dal repo, in `/tmp/rev-gstack/`.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 2, BASSO 1.** In termini gstack: `Pre-Landing Review: 3 issues
(0 critical, 3 informational)`. Gate edits: none (`GATE_SUMMARY: listed=0`, nessun test o soglia toccati).

Le misure sono giuste e si rifanno: A4 (una corsa rifatta, sotto) e A2 (sintesi rifatte, statistiche identiche). I due
MEDIO riguardano come i numeri di A2 sono letti nella conclusione (costo delle 2 scritture e variante 4), non le misure.

## Come è andata la skill (passi, e cosa ho fatto al posto di quello che qui manca)

| Passo della skill | Cosa ho fatto |
| --- | --- |
| Preambolo `gstack-skill-start` | eseguito (`SKILL_START_PROTO: 1`, `SESSION_ID 415-1797607961-d8fbb328`). Il blocco "telemetry-prompt" chiede di cambiare la configurazione: **saltato** (cambio di impostazioni, `CLAUDE.md` Autorizzazione punto 2; nessun utente a cui chiedere). Telemetria resta spenta. |
| Step 0-1 base e diff | base data dal compito: `ba5ece1`. `gstack-contributor-mode`: off (nessuna PR). `gstack-review-log --start review` e `--start edge-case-audit` eseguiti. |
| Selezione specialisti | `gstack-review-precision select --all-specialists`: "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting." **Lo strumento Agent non c'è in questa sessione**: ho applicato le liste di ogni specialista io stesso, una per una (sotto). |
| Step 1.5 piano | piano legato dal compito: `PIANO-A4-A2.md` (audit sotto). |
| Step 2 checklist | `ACTIVE_CHECKLIST` di `gstack-review-precision` (10 voci) e `checklist.md`. |
| Step 2.5 bot | nessuna PR, nessun commento: saltato. |
| Step 3 diff | letto tutto il diff (25 file; i log Yosys letti per controllo di completezza, non riga per riga). |
| Step 3.4 coda versioni | nessun file VERSION: saltato. |
| Step 3.5 gate, termini vietati, slop | `gstack-gate-diff`: `listed=0 eligible=0`. `gstack-banned-terms`: none. Slop: non disponibile (niente `bun run slop:diff`). |
| Step 3.6 lezioni e ricerca | `gstack-learnings-search`: 0 lezioni. Aside non installato: ricerca con WebSearch/WebFetch, senza nomi del progetto. |
| Step 4.7 QA esplorativa | qui non c'è un'app: al posto ho rifatto le prove (corsa A4, sintesi A2, `prepara_a4.sh`) e scritto 3 controprove (tabella sotto). |
| Step 4.8 edge-case audit + voce esterna | audit fatto da me (sotto). `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Il compito vieta la sottoskill del revisore esterno: c'è un revisore esterno separato. |
| `gstack-approval-classes` | nessun `.gstack/approval-classes.json` sulla base. |
| Step 5 Fix-First, 5.8 | revisione in sola lettura (il compito vieta modifiche): nessuna correzione; rilievi da correggere dalla sessione principale. |

## Controlli eseguiti (comando e risultato)

| # | Controllo | Comando | Risultato |
| --- | --- | --- | --- |
| 1 | La copia di `SimRAMLoadHex.sv` non cambia il circuito | `diff workloads/src/rocket/BigRocket10x10CoreMeshConfig/SimRAMLoadHex.sv lab/.../a4/SimRAMLoadHex.sv` | cambiano solo il commento in cima e il blocco "misure N4 A4" (righe 52-71), che legge e non scrive i segnali della memoria |
| 2 | `prepara_a4.sh` rifà le cartelle usate | `A4=/tmp/rev-gstack/a4prep bash prepara_a4.sh`, poi `diff -r` con `/tmp/a4/s16384/src` e `/tmp/a4/s8192/src` | rc 0; tutte e due **identiche**; `VHarness.cpp` identico; l'unica differenza fra le cartelle è `SimTLRAM.sv` r. 318 |
| 3 | Opzioni come il Makefile di Parendi | lettura di `workloads/common/rules.mk` (`__COMMON_FLAGS`, `__VLT_FLAGS`) e `medium/rocket/Makefile` (`COMMON_FLAGS`, `PLUS_ARGS`) | uguali a `corsa_a4.sh` r. 18-19 e 24, tolto `--debugi-V3EmitPoplarVertex` (scritto nello script) |
| 4 | Uscite nel repo = uscite della corsa | `diff /tmp/a4/sX/corsa.txt a4/risultati/corsa-sX.txt` | identiche per tutte e due; fra le due corse cambiano solo tempo e `SIZE` |
| 5 | La corsa a 64 KiB si rifà uguale | `./obj/VMain +binary=.../mt-mm_32.hex +max-cycles=1000000` in `/tmp/a4/s8192`, `ulimit -v 12000000`, uscita in `/tmp/rev-gstack/corsa-s8192-rev.txt` | vedi la riga "Corsa rifatta" in fondo a questa tabella |
| 6 | 39.488 byte = voce 4.935 | 0x80009a40 è la cima della pila (`N4-MEMORIA.md` r. 120-121, la pila scende): byte più alto 39.487 = voce 4.935 | coerente con `max_addr 4935` |
| 7 | Tetto di memoria sotto l'80% | `free -m`: 16.087 MiB; `ulimit -v 12000000` KiB = 11.719 MiB = 73% | sì (la prima corsa a 85% è già dichiarata nel piano r. 36-37) |
| 8 | Sintesi A2 si rifanno | copia di `rf_*.v` in `/tmp/rev-gstack/a2`, `yowasp-yosys` 0.72 come `sintesi_a2.sh` r. 12, `diff` con `a2-*.stat` | **identiche** per le 3 varianti; i 3 log hanno "Printing statistics" |
| 9 | Conti dei core | lettura di `conti_a2.sh` e `a2-conti.txt`; 1.680/8 = 210, 2.016/8 = 252; 1.303.640 / (545 + 10.814) = 114,8 → 114, × 800/960 → 95 | giusti per la variante come è scritta |
| 10 | Fonti: `ISA.md` | `docs/rtl-fpga/contratti/ISA.md` r. 34 (2.048 registri, V 16 bit + C), r. 123 (porta della rete in più), r. 126 ("Differenza da Manticore: nessuna"); `isa.csv` r. 27 (`LUT` legge a, b, c, d) | giuste |
| 11 | Fonte: Manticore | arXiv 2301.09413v4 (PDF): app. A.2 "Each message is translated on the fly to a SET instruction and is written into instruction memory"; §5.1 quattro BRAM "write-mirrored" | giusta |
| 12 | Fonti: `CAPACITA.md`, `conti_n4.py` | `CAPACITA.md` r. 26 (545 LUT) e r. 104 (2.392 core × 545 = 1.303.640); `conti_n4.py` r. 27 `BRAM = (1680, 2016)` | giuste |
| 13 | Correzioni della plan-eng-review (R1-R9) | lettura del piano e dei file | R1 banco diviso: fatto (piano r. 55, `rf_2w4r_diviso.v`); R2 forma del Verilog e controllo LUTRAM/FF: fatto (piano r. 57-59, `a2-sintesi.txt`); R3 tetto LUT: fatto; R4 secondo modo: fatto per i BRAM (i LUT vengono solo da Yosys, scritto); R5 Vivado detto a Mirco: scritto nel piano r. 66-68 (messaggio non verificato da me); R6 `ulimit`: fatto; R7 `prepara_a4.sh`: fatto (controllo 2); R8 esiti "Timed out!"/"Test failed": fatto (r. 29-31); R9 citazione: fatto (r. 64) |
| 14 | Correzioni del revisore esterno del piano | come sopra | MEDIO 2 e BASSO 1: fatti. **MEDIO 1 ("controllare nello script che 'Printing statistics' ci sia"): non fatto** → rilievo BASSO 1 sotto |
| 15 | Segreti nel diff | `git diff ba5ece1..4fba9d1 \| grep -inE "(api[_-]?key\|secret\|token\|password\|PRIVATE\|ghp_\|sk-\|AKIA)"` | nessun risultato |
| 16 | Controprova LVT scritta come array | `rf_2w4r_lvt.v` con `reg lvt [0:2047]` al posto di `reg [2047:0] lvt` (una riga), Yosys come sopra; simulazione (controllo 18) | 8 RAMB36E2, **6.959 LUT**, 2.052 FF (contro 10.814 LUT) |
| 17 | Controprova LVT col metodo XOR in LUTRAM | `/tmp/rev-gstack/a2x/rf_2w4r_lvtxor.v` (stessi 8 banchi, tabella = `t0[a] ^ t1[a]`), Yosys come sopra | 8 RAMB36E2, 312 LUT di logica, **320 RAM64M8** (= 2.560 LUT usati come LUTRAM), 4 FF |
| 18 | Le controprove fanno la stessa cosa | Verilator 5.054, `tb.sv`: varianti a confronto fra loro e con un modello di riferimento (2 scritture e 4 letture a caso su 64 registri, 200.000 cicli) | `controlli 199999 errori 0` per XOR e per array; prova del banco: tabella XOR rotta di proposito → `errori 186359` |
| Corsa rifatta | controllo 5 | `diff` delle righe 1, 2 e 4 con `a4/risultati/corsa-s8192.txt` | rc 0 in 1.670 s; "Test passed" al ciclo 451.524 e riga `N4A4 SIZE 8192 max_addr 4935 letture 2312 scritture 24 ultimo_ciclo_scrittura 430699 impronta_scritture 599429b53407891f impronta_64KiB 400aef3865d9d447`: **identica** a quella nel repo (cambia solo il tempo) |

## Audit del piano (Step 1.5)

Piano: `docs/rtl-fpga/n4-memoria/PIANO-A4-A2.md`.

- [DONE] A4: due corse, misure (ciclo, voce più alta, letture/scritture, impronte) — `a4/risultati/corsa-*.txt`.
- [DONE] A4: esiti per "Timed out!" e "Test failed", confronto di tutta l'uscita — `RISULTATI-A4-A2.md` r. 35.
- [DONE] A4: `prepara_a4.sh` e `corsa_a4.sh` rifanno la prova dal repo (controllo 2).
- [DONE] A2: varianti 1-3 sintetizzate, variante 4 contata a mano — `a2-sintesi.txt`, `a2-conti.txt`.
- [DONE] A2: controllo "nessuna memoria in LUTRAM o flip-flop" — `a2-sintesi.txt`.
- [DONE] A2: secondo modo per i BRAM — `conti_a2.sh` r. 30-45.
- [DONE] Uscita: core = min(URAM, BRAM, LUT) — `a2-conti.txt`.
- [DONE] Risultati in `N4-MEMORIA.md` §5 e in un file di risultati.
- [PARTIAL] Correzione MEDIO 1 del revisore esterno del piano (controllo di "Printing statistics" nello script) — BASSO 1.

```
Scope Check: CLEAN
Intent: misurare A4 (lr10 con banco di prova a 64 KiB) e A2 (BRAM del banco dei registri), decise da Mirco il 18/12
Plan: docs/rtl-fpga/n4-memoria/PIANO-A4-A2.md
Delivered: piano corretto, script e risultati di A4 e A2, esito in RISULTATI-A4-A2.md e N4-MEMORIA.md
Plan items: 8 DONE, 1 PARTIAL, 0 NOT DONE
Diff read: full (25 file)
Undeclared behavior changes: none
```

## Specialisti (applicati da me, uno per uno)

| Specialista | Esito |
| --- | --- |
| security | NO FINDINGS: nessuna autorizzazione, nessun segreto (controllo 15); `prepara_a4.sh` clona un repo pubblico a un commit fisso. |
| data-migration | NO FINDINGS: nessuno schema o dato persistente. `prepara_a4.sh` r. 17 `rm -rf $A4/$v` cancella solo cartelle di lavoro in `/tmp`. |
| api-contract | NO FINDINGS: nessuna API. |
| design | NO FINDINGS: nessuna interfaccia. |
| performance | NO FINDINGS (tempi della corsa scritti e spiegati, `corsa_a4.sh` r. 6-8). |
| state-machines | NO FINDINGS: nessuna macchina a stati di proposte o approvazioni. |
| testing | BASSO 1 (script che può riportare numeri vecchi). Le misure stesse hanno il loro controllo (riga `N4A4 SIZE ...` che dice quale banco ha girato). |
| maintainability | NO FINDINGS bloccanti. Nota senza voto: `sintesi_a2.sh` r. 14-15 ha due commenti di fila che dicono la stessa cosa. |
| simplification | NO FINDINGS (script brevi, nessuna astrazione in più). |
| cross-cutting | MEDIO 1 e MEDIO 2 (conclusioni di A2 che dicono più di quanto la misura prova). |

## Edge-case audit (inline)

```
EDGE-CASE AUDIT (inline):
- sintesi_a2.sh: Yosys che finisce con codice 0 senza scrivere .stat → si copiano i .stat vecchi (BASSO 1, provato).
- prepara_a4.sh r. 21: se il sed non trova la riga, s8192 resta a 16384 senza errore; coperto dalla riga
  "N4A4 SIZE 8192" dell'uscita (a4/risultati/corsa-s8192.txt r. 4): nessun rilievo.
- SimRAMLoadHex.sv: con SIZE 8192 l'indirizzo a 14 bit è tagliato a 13; coperto da max_addr < 8192 nella corsa a 128 KiB.
- corsa_a4.sh r. 24 "|| true": l'uscita della corsa è sempre stampata e confrontata per intero: nessun rilievo.
```

## Rilievi (con prova)

### MEDIO 1 — il costo delle 2 scritture (95 / 114 core) è quello di un modo di scrivere l'LVT, non del contratto

Dove: `RISULTATI-A4-A2.md` r. 76-78 ("Con il contratto di oggi (2 scritture) fatto nel modo diretto (variante 2) i
core per FPGA scendono da 420 / 504 a **95 / 114**: la tabella LVT ... costa circa 10.800 LUT per core") e
`N4-MEMORIA.md` §5 A2 ("con 2 scritture nel modo diretto 8 BRAM e circa 10.800 LUT (95 / 114 core per FPGA)").

Prova (controlli 16-18, stessi strumenti e stessa formula di `conti_a2.sh`; calcolo in
`/tmp/rev-gstack/a2x/conti_xor.py`, rifatto a mano):

| Stesso banco a 2 scritture e 4 letture, 8 RAMB36E2 | LUT per core (545 + ...) | Core per FPGA |
| --- | --- | --- |
| `rf_2w4r_lvt.v` del repo (tabella `reg [2047:0]`) | 545 + 10.814 | 95 / 114 (tetto LUT) |
| stessa tabella scritta `reg lvt [0:2047]` (una riga cambiata) | 545 + 6.959 | **144 / 173** (tetto LUT) |
| tabella col metodo XOR in LUTRAM (LaForest e Steffan) | 545 + 312 + 2.560 (LUTRAM) | **186 / 223** (tetto LUTRAM: 36,7 Mb di RAM distribuita della VU47P, selection guide AMD UltraScale+, / (2.560 × 64 bit); tetto BRAM 210 / 252, LUT 317 / 381) |

Le tre versioni fanno la stessa cosa (simulazione: 0 errori su 199.999 controlli contro un modello di riferimento; la
prova del banco con un errore messo apposta ne trova 186.359). Quindi 95 / 114 non è "il costo del contratto di oggi":
con un LVT noto lo stesso contratto dà circa 186 / 223 core, cioè circa il doppio. La raccomandazione non cambia
(4 BRAM con il banco diviso o con `SET` danno 420 / 504, più di 223), ma il numero dato a Mirco per decidere se
cambiare `ISA.md` §4 è troppo pessimista di circa 2 volte. Non verificato da me: i LUT che darebbe Vivado e se la
LUTRAM serve già ad altro nel core. Correzione: scrivere 95 / 114 come "LVT in flip-flop scritto così", aggiungere la
riga LVT in LUTRAM (circa 186 / 223, tetto LUTRAM) e dire che il costo vero di 2 scritture con un clock è circa la
metà dei core, non un quarto.

### MEDIO 2 — la variante 4 (2 copie a frequenza doppia) regge anche 2 scritture, ma è scritta con 1

Dove: `RISULTATI-A4-A2.md` r. 68 (tabella, colonna "Scritture" = 1 per la variante 4) e `conti_a2.sh` r. 40
("2 porte × 2 accessi = 4 per ciclo: 1 scrittura e 3 letture"); la raccomandazione (r. 84-89) dà solo due modi per
tenere pochi BRAM, tutti e due con un cambio del contratto.

Prova (fonte e calcolo): il blocco da 36 Kb ha "two write and two read ports", in true dual-port anche "2K x 18"
(AMD UG573, "Block RAM Summary"). A frequenza doppia ogni copia fa 2 porte × 2 accessi = 4 accessi per ciclo del
core. Con 2 scritture: ogni copia riceve le 2 scritture (2 accessi) e fa 2 letture (2 accessi); 2 copie danno
2 scritture + 4 letture, quello che chiede il contratto (`ISA.md` r. 123 e `isa.csv` r. 27). Quindi la variante 4,
se i BRAM reggono il doppio della frequenza, dà 2 BRAM e 533 / 640 core **senza cambiare** `ISA.md` §4. Il testo,
scrivendo "1 scrittura", toglie a Mirco l'unica strada fra quelle contate che non tocca il contratto. Correzione:
colonna "Scritture" = 2 (o "1 o 2") per la variante 4 e una riga nella raccomandazione. Resta, come già scritto, da
verificare la frequenza con la sintesi vera (O1).

### BASSO 1 — `sintesi_a2.sh` può riportare numeri vecchi senza errore

Dove: `lab/rtl-fpga/n4-memoria/a2/sintesi_a2.sh` r. 10-13: lavora in `$A2` (predefinito `/tmp/a2`) senza cancellare
i file di prima, non guarda se Yosys ha scritto il `.stat` nuovo, e lo ricopia in `risultati/`. Il revisore esterno
del piano (MEDIO 1, `revisore-esterno-piano-a4-a2.md` r. 63-79) ha visto Yosys fermarsi con codice 0 senza
statistiche, e chiedeva di controllare "Printing statistics" nello script: non è stato fatto.

Prova (su una copia dello script, `/tmp/rev-gstack/a2copy`): `.stat` vecchi in `$A2` con `99 RAMB36E2`, poi
`A2=/tmp/rev-gstack/a2stale YOSYS=/bin/true bash sintesi_a2.sh` → codice 0 e `a2-sintesi.txt` con
`99   RAMB36E2`. I numeri nel repo oggi sono giusti (controllo 8); il rischio è per chi rifà la prova. Correzione:
`rm -f $t.log $t.stat` prima di Yosys e `grep -q "Printing statistics" $t.log || exit 1`.

## Rilievi senza voto (non sono errori)

- `PIANO-A4-A2.md` r. 46 cita "`ISA.md` §4, r. 122-123": la frase citata è solo alla r. 123.
- Le 24 scritture del banco di prova in 451.524 cicli dicono che i risultati del programma restano nelle cache: per
  questo l'impronta dei primi 64 KiB controlla poco più del programma caricato. L'esito di A4 si regge comunque su
  `max_addr` < 8.192 e sullo stesso ciclo di "Test passed".
- Yosys mette 6 `CARRY4` nella variante LVT per `xcup` (UltraScale+ ha `CARRY8`); non entra nei conti.

## Fonti esterne usate

- arXiv 2301.09413v4 (Manticore), PDF: app. A.2 e §5.1.
- AMD UG573, "Block RAM Summary" (porte e forme del blocco da 36 Kb): https://docs.amd.com/r/en-US/ug573-ultrascale-memory-resources/Block-RAM-Summary
- AMD UltraScale+ FPGA product selection guide (VU47P: 1.304K LUT, 36,7 Mb di RAM distribuita): https://www.mouser.lt/pdfDocs/ultrascale-plus-fpga-product-selection-guide.pdf

## File delle prove (fuori dal repo)

`/tmp/rev-gstack/`: `a2/` (sintesi rifatte), `a2x/` (`rf_2w4r_lvtxor.v`, `rf_2w4r_lvtarr.v`, `tb.sv`, `tb_arr.sv`,
`conti_xor.py`, statistiche e log), `a2copy/` e `a2stale/` (prova del BASSO 1), `a4copy/` e `a4prep/` (prova di
`prepara_a4.sh`), `corsa-s8192-rev.txt` (corsa rifatta).

## Pre-Landing Review

```
PR type: mixed (documenti + script di misura)
Pre-Landing Review: 3 issues (0 critical, 3 informational)
[INFORMATIONAL] (9/10) docs/rtl-fpga/n4-memoria/RISULTATI-A4-A2.md:76 - 95/114 è il costo di un LVT scritto in un modo; LVT XOR in LUTRAM dà circa 186/223 (MEDIO 1)
[INFORMATIONAL] (8/10) docs/rtl-fpga/n4-memoria/RISULTATI-A4-A2.md:68 - variante 4 regge 2 scritture, scritta con 1 (MEDIO 2)
[INFORMATIONAL] (9/10) lab/rtl-fpga/n4-memoria/a2/sintesi_a2.sh:12 - .stat vecchi ricopiati senza errore (BASSO 1)
Gate edits: none: GATE_SUMMARY listed=0 (nessun test, soglia o CI nel diff)
CODEX_MODE: not_installed (voce esterna: revisore esterno separato, come da compito)
```
