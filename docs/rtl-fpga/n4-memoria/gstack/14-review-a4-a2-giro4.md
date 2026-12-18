# review (gstack) delle correzioni del giro 3 di A4 e A2 (N4), giro 4, 18/12/2026

Cosa rivedo: il commit 15ced0c del ramo `claude/agenti` (`git diff e3c2c54..15ced0c`, 11 file). Corregge i rilievi
del giro 3 (`gstack/13-review-a4-a2-giro3.md` e `gstack/revisore-esterno-a4-a2-giro3.md`). Domanda: ogni rilievo è
corretto bene? Le correzioni hanno messo errori nuovi? I numeri nuovi tornano con `a2-conti.txt` e con `CAPACITA.md`
r. 95-105?

Skill: gstack `review` 1.0.0 (preambolo 45dd687aefbf), modalità "full review" con `--all-specialists`. L'ha eseguita
un revisore Claude lanciato dalla sessione principale. Non ho usato la sottoskill del revisore esterno, come chiede il
compito. Non ho modificato file del repo: ho scritto solo questo file (`git status` pulito prima di scriverlo). Le
prove stanno fuori dal repo, in `/tmp/rev4-gstack/`.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 1, BASSO 2.** In termini gstack: `Pre-Landing Review: 3 issues
(0 critical, 3 informational)`. Gate edits: none detected (`GATE_SUMMARY: listed=0`).

I 3 rilievi del giro 3 sono corretti bene:
- MEDIO 1 del revisore esterno (210 / 252 contro 266 / 320): i numeri sono giusti.
- BASSO 1 (`a2-sintesi.txt`): ho rilanciato lo script e il file viene uguale.
- BASSO 2 (memoria o file di Verilator): la frase adesso separa i file dalla memoria.

Le correzioni però hanno portato 3 errori piccoli, tutti provati:
- **MEDIO 1:** il grado della FPGA di F2 si trova, ed è -2. Il documento scrive che non l'ha trovato.
- **BASSO 1:** in "In breve" di `N4-MEMORIA.md` manca "con un clock solo". Senza, la frase contraddice la variante 4.
- **BASSO 2:** i "GB" di Verilator sono contati male. Sono MiB di Verilator divisi per 1.000.

## Come è andata la skill (passi, e cosa ho fatto al posto di quello che qui manca)

| Passo della skill | Cosa ho fatto |
| --- | --- |
| Preambolo `gstack-skill-start` | Eseguito (`SKILL_START_PROTO: 1`, `SESSION_ID 415-1797611429-2b25bad6`). Il blocco "telemetry-prompt" chiede di cambiare la configurazione di gstack: **saltato**. È un cambio di impostazioni (`CLAUDE.md`, Autorizzazione punto 2) e non c'è un utente a cui chiedere. La telemetria resta spenta. |
| Step 0-1, base e diff | La base l'ha data il compito: `e3c2c54`. HEAD = `15ced0c`. `gstack-contributor-mode`: off (nessuna PR). `gstack-review-log --start review` e `--start edge-case-audit` eseguiti; i due record sono chiusi con `--finish` alla fine. |
| Selezione specialisti | `gstack-review-precision select --all-specialists`: "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting." `REVIEW_MODE: multi-agent`, `DIFF_LINES: 298`. **In questa sessione non c'è lo strumento Agent**: ho letto le liste dei 10 specialisti e le ho applicate io, una per una (sotto). `gstack-specialist-stats`: nessuno specialista escluso per le statistiche. |
| Step 1.5, piano | Il "piano" è la lista dei rilievi del giro 3 (i due rapporti): audit sotto. `TODOS.md` non c'è. |
| Step 2, checklist | Applicata la `ACTIVE_CHECKLIST` di `gstack-review-precision` (7 voci). `gstack-approval-classes` risponde `APPROVAL_SOURCE_UNAVAILABLE`, perché manca `origin/<base>`, quindi non ha controllato niente. Il diff non ha riparazioni di dati. |
| Step 2.5, bot | Nessuna PR e nessun commento: saltato. |
| Step 3, diff | Ho letto tutto il diff. I 6 log Yosys cambiano solo nei tempi (righe `time:` e `Time spent:`). |
| Step 3.4, coda delle versioni | Nessun file VERSION: saltato. |
| Step 3.5: gate, termini vietati, slop | `gstack-gate-diff`: `listed=0 eligible=0`. `gstack-banned-terms`: none. Slop: non disponibile. |
| Step 3.6: lezioni e ricerca | `gstack-learnings-search`: nessuna lezione. Aside non è installato: ho usato WebSearch, WebFetch e `curl` su fonti pubbliche, senza nomi del progetto. |
| Step 4.7, QA esplorativa | Qui non c'è un'app. Al posto ho rifatto le prove su copie fuori dal repo, ho misurato i file di Verilator rimasti in `/tmp/a4` e ho letto il sorgente di Verilator (tabella sotto). |
| Step 4.8: edge-case audit e voce esterna | Audit fatto da me (sotto). `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Il compito vieta la sottoskill del revisore esterno. |
| Step 5 (Fix-First) e 5.8 | Revisione in sola lettura, perché il compito vieta le modifiche: i rilievi li corregge la sessione principale. Record salvati con `gstack-review-log`. |

## Controlli eseguiti (comando e risultato)

| # | Controllo | Comando | Risultato |
| --- | --- | --- | --- |
| 1 | `a2-sintesi.txt` viene dallo script com'è adesso | Copia di `a2/` in `/tmp/rev4-gstack/a2copy`, poi `A2=/tmp/rev4-gstack/a2work bash a2copy/sintesi_a2.sh` (68 s, rc 0). Poi `diff` di `a2-sintesi.txt` e `cmp` dei 6 `.stat` con il repo | **Uguali**: `a2-sintesi.txt` e tutti e 6 i `.stat`. BASSO 1 del giro 3 corretto |
| 2 | I conti si rifanno | `bash a2copy/conti_a2.sh`, poi `diff` con `risultati/a2-conti.txt` del repo | **Uguale** |
| 3 | Numeri nuovi di A2 e di `N4-MEMORIA.md` contro `a2-conti.txt` e `CAPACITA.md` | `CAPACITA.md` r. 101: "2 URAM di dati + 1 di programma \| **266** \| **320**"; r. 103: BRAM "4 per core come Manticore, 2.016 BRAM … 800/960" → 420 / 504. `a2-conti.txt`, riga `rf_2w4r_lvt_xor_m8`: "BRAM 210/252 … core per FPGA 210/252". In python: 2.016 × 800 / 960 = 1.680; 1.680 / 8 = 210; 2.016 / 8 = 252; 210 / 266 − 1 = −21,05%; 252 / 320 − 1 = −21,25%; 420 / 266 − 1 = +57,9% | Tutto giusto: "−21%" ok, "+58%" ok, "il doppio di 210 / 252" = 420 / 504 ok. "Con O8 o senza" è giusto: senza O8 si prende il minimo fra URAM e BRAM, min(266, 210) = 210; con O8 min(533, 210) = 210 (`a2-conti.txt`: URAM 533/640) |
| 4 | Frequenze nuove | 510 / 2 = 255; 637 / 2 = 318,5; 718 / 2 = 359; 575 / 2 = 287,5 | Le metà sono giuste. Cifre DS923 rilette con WebFetch (tab. 33): F_MAX_RF 718 / 637 / 575 / 510, colonne -3, -2 e -1 (le ultime due a 0,85 V) e -2 a 0,72 V |
| 5 | Grado della VU47P di AWS F2 | `gh api "search/code?q=xcvu47p+repo:aws/aws-fpga"` → `hdk/common/shell_stable/build/scripts/build_all.tcl`; `curl https://raw.githubusercontent.com/aws/aws-fpga/f2/hdk/common/shell_stable/build/scripts/build_all.tcl` (HTTP 200) | r. 144: `set DEVICE_TYPE "xcvu47p-fsvh2892-2-e"`; intestazione "Amazon FPGA Hardware Development Kit … Copyright 2024". Stessa riga nel ramo `master`. Il README del ramo `f2` dice "F2 FPGA Development Kit". **Il grado si trova: -2 (E)** → MEDIO 1 |
| 6 | "660 file C++ da 1,29 GB" e "7,2 GB di memoria" | `verilator-s16384.txt`: "into 1287.410 MB in 660 C++ files", "allocated 7180.594 MB". Sorgente di Verilator 5.054, `src/V3StatsReport.cpp` r. 260-261 e 280-281: `cppCharsMB = … / 1024.0 / 1024.0`, `memory = memPeak / 1024.0 / 1024.0`. Misura vera: `find /tmp/a4/s16384/obj -maxdepth 1 \( -name '*.cpp' -o -name '*.h' \) -printf '%s\n'` | La somma è 1.349.947.113 byte = 1.287,41 MiB = **1,35 GB = 1,26 GiB**. La memoria: 7.180,594 MiB = **7,53 GB = 7,01 GiB** → BASSO 2 |
| 7 | 2d "5 delle 8 letture di ogni blocco usate" | `grep RAM64M8 rf_2w4r_lvt_xor_m8.v` r. 35-42 | Usate DOA-DOE; DOF, DOG e DOH sono vuote: **5 su 8, giusto** |
| 8 | "Le 4 BRAM valgono solo se cambia `ISA.md` §4" | `ISA.md` r. 122-123 ("una porta di scrittura dalla rete, oltre a quella della pipeline"); RISULTATI r. 114-121 (raccomandazione) | Il banco diviso (variante 3) è un cambio di §4, quindi la frase regge. Ma vedi BASSO 1, per la variante 4 |
| 9 | Segreti nel diff | `git diff e3c2c54..15ced0c \| grep -inE "(api[_-]?key\|secret\|token\|password\|PRIVATE KEY\|ghp_\|sk-[a-z0-9]\|AKIA)"` | Solo il rapporto del giro 3, che cita questo stesso comando: nessun segreto |
| 10 | Tabella "Revisione", riga 3 | Confronto con i due rapporti del giro 3 | Esiti e voti giusti (gstack 0/0/0/1, esterno 0/0/1/2) |

## Audit dei rilievi del giro 3 (Step 1.5)

```
PLAN COMPLETION AUDIT
Plan: gstack/13-review-a4-a2-giro3.md + gstack/revisore-esterno-a4-a2-giro3.md (rilievi del giro 3)
  [DONE]    MEDIO 1 esterno (210/252 contro 266/320) — RISULTATI r. 101-104; N4-MEMORIA r. 52-54; numeri giusti (controllo 3)
  [DONE]    BASSO 1 gstack ed esterno (a2-sintesi.txt) — rilanciato; uguale all'uscita dello script (controllo 1)
  [PARTIAL] BASSO 2 esterno (7,2 GB) — file e memoria ora separati, ma le unità sono sbagliate (controllo 6, BASSO 2 sotto)
  [DONE]    Nota gstack "5 delle 8 letture" — RISULTATI r. 74 (controllo 7)
  [DONE]    Nota gstack grado -2 a 0,72 V — RISULTATI r. 108 (cifra giusta, controllo 4)
  [PARTIAL] Nota gstack "grado di F2 non verificato" — scritto "non l'ho trovato", ma la fonte pubblica c'è (MEDIO 1 sotto)
COMPLETION: 4/6 DONE, 2 PARTIAL, 0 NOT DONE, 0 CHANGED
```

```
Scope Check: CLEAN
Intent: correggere i rilievi del giro 3 di revisione di A4 e A2
Plan: gstack/13-review-a4-a2-giro3.md, gstack/revisore-esterno-a4-a2-giro3.md
Delivered: testi su 210/252 contro 266/320, frasi su Verilator e frequenza, a2-sintesi.txt e log rifatti, rapporti del giro 3
Plan items: 4 DONE, 2 PARTIAL, 0 NOT DONE
Diff read: full (11 file, tutti gli hunk)
Undeclared behavior changes: none (i log Yosys cambiano solo nei tempi)
```

## Specialisti (applicati da me, uno per uno)

| Specialista | Esito |
| --- | --- |
| security | NO FINDINGS: nessun segreto (controllo 9). |
| data-migration | NO FINDINGS: nessun dato tolto. I `.stat` sono rimasti uguali byte per byte. |
| api-contract | NO FINDINGS: nessuna API e nessuno script cambiato. |
| design | NO FINDINGS: nessuna interfaccia utente. |
| performance | NO FINDINGS. |
| state-machines | NO FINDINGS: nessuna macchina a stati. |
| testing | NO FINDINGS: le prove si rifanno con gli stessi numeri (controlli 1-2). |
| maintainability | BASSO 1 (frase di "In breve" senza "con un clock solo"). Nota senza voto: in `N4-MEMORIA.md` r. 54-55, "Lo confermano i programmi veri" adesso viene dopo la frase sui BRAM. Il "Lo" si legge come se i programmi confermassero 210 / 252, ma parla delle URAM vuote. |
| simplification | NO FINDINGS. |
| cross-cutting | MEDIO 1 (grado di F2 che si trova); BASSO 2 (unità di Verilator). |

## Edge-case audit (inline)

```
EDGE-CASE AUDIT (inline):
- "con O8 o senza": i due casi limite (URAM 266/320 senza O8, 533/640 con O8) danno tutti e due min = 210/252. Nessun rilievo.
- "-21%": 210/266 = -21,05%, 252/320 = -21,25%; arrotondati danno -21%. Nessun rilievo.
- Tetto LUT o LUTRAM della 2d sotto 210/252? LUT 809/971, LUTRAM 978/1.174 (a2-conti.txt): no. Nessun rilievo.
- Variante 4 (2 BRAM, `ISA.md` com'è) contro la frase di "In breve" "con le 2 scritture di oggi … 210/252": vedi BASSO 1.
```

## Rilievi (con prova)

### MEDIO 1: il grado della VU47P di F2 si trova (-2), ma il documento scrive "non l'ho trovato"

Dove: `docs/rtl-fpga/n4-memoria/RISULTATI-A4-A2.md` r. 108-109 ("Il grado della VU47P di AWS F2 non l'ho trovato: la
guida dell'HDK di F2 … e AWS re:Post dicono solo 'VU47P'"). Si legano a questo anche la r. 121 ("con il core al più a
287-359 MHz (grado -1 / -3, sopra)") e la tabella "Revisione" r. 134 ("grado di F2 cercato e non trovato").

Prova:
- Lo script di build dell'HDK di F2 di AWS, `aws/aws-fpga`, ramo `f2`, file
  `hdk/common/shell_stable/build/scripts/build_all.tcl`, r. 144, dice: `set DEVICE_TYPE "xcvu47p-fsvh2892-2-e"`
  (controllo 5). Si scarica da https://raw.githubusercontent.com/aws/aws-fpga/f2/hdk/common/shell_stable/build/scripts/build_all.tcl
  e lo trova la ricerca di codice di GitHub su `xcvu47p` nel repository.
- Quindi il grado è -2, versione "E", cioè quella normale a 0,85 V: la versione a bassa tensione si scriverebbe "-2L".
- Con i numeri del DS923 tab. 33, già nel documento, i BRAM in READ_FIRST arrivano a 637 MHz. A frequenza doppia il
  core va al più a **318 MHz**: non l'intervallo 287-359 e non i 255 MHz della colonna a 0,72 V.

Perché conta:
- `CLAUDE.md` (Verifica) dice di non scrivere "non trovato" quando la verifica si poteva fare.
- La condizione della variante 4 nella raccomandazione (r. 121-122: "va bene solo se la frequenza scelta per il core
  nella fase 3 sta sotto quel tetto") ha un numero solo per la macchina che useremo davvero: 318 MHz. È un dato per
  la decisione di Mirco su `ISA.md` §4.

Correzione: scrivere "grado -2 (HDK di F2, `build_all.tcl` r. 144: `xcvu47p-fsvh2892-2-e`): i BRAM arrivano a 637 MHz
in READ_FIRST, quindi la variante 4 tiene il core al più a 318 MHz". Togliere "non l'ho trovato". La colonna a 0,72 V
resta solo come informazione, perché non vale per F2.

### BASSO 1: "In breve" punto 2 di `N4-MEMORIA.md` toglie "con un clock solo" e contraddice la variante 4

Dove: `docs/rtl-fpga/n4-memoria/N4-MEMORIA.md` r. 53-54: "con le 2 scritture di oggi il banco usa 8 BRAM e i core
scendono a 210 / 252, con O8 o senza".

Prova:
- Il documento citato dalla frase, `RISULTATI-A4-A2.md`, dice altro:
  - r. 76: "4. 2 copie a frequenza doppia … \| 2 \| 2 (STIMATO) … \| 533 / 640";
  - r. 120-121: "La variante 4 (2 BRAM, 2 scritture, `ISA.md` com'è) darebbe 533 / 640 senza cambiare il contratto";
  - r. 101: "Con il contratto di oggi (2 scritture) **e un clock solo**".
- Anche la nota di `N4-MEMORIA.md` r. 300 lo limita bene: "con le 2 scritture di `ISA.md` §4 e un clock solo, nelle
  forme provate, 8 BRAM".
- Il "In breve" invece toglie tutti e due i limiti. Così, per chi legge solo il riassunto, senza cambiare `ISA.md`
  §4 l'unico risultato è 210 / 252. Ma c'è anche la strada della variante 4: 533 / 640 STIMATI, con il core al più a
  318 MHz (MEDIO 1).

Correzione: "con le 2 scritture di oggi **e un clock solo** il banco usa 8 BRAM nelle forme provate e i core scendono
a 210 / 252, con O8 o senza; la doppia frequenza (variante 4, non sintetizzata) terrebbe 533 / 640 con il core al più
a 318 MHz".

### BASSO 2: i "GB" di Verilator sono MiB divisi per 1.000

Dove: `docs/rtl-fpga/n4-memoria/RISULTATI-A4-A2.md` r. 38-39: "660 file C++ da 1,29 GB in tutto; Verilator ha usato
7,2 GB di memoria".

Prova (controllo 6):
- Verilator 5.054 stampa i "MB" come byte / 1024 / 1024 (`src/V3StatsReport.cpp` r. 260-261 per i file, r. 280-281
  per la memoria). Quindi 1.287,410 "MB" sono MiB.
- Ho misurato i file veri rimasti in `/tmp/a4/s16384/obj` (660 `.cpp` + 4 `.h`): 1.349.947.113 byte = 1.287,41 MiB.
  Il conto torna esatto.
- Quindi i file sono **1,35 GB (1,26 GiB)**, non 1,29 GB.
- La memoria: 7.180,594 MiB = **7,53 GB (7,01 GiB)**, non 7,2 GB.

È lo stesso tipo di errore dei Mb binari del giro 2. Nessuna conclusione cambia.

Correzione: "660 file C++ da 1,35 GB (1,26 GiB); Verilator ha usato 7,5 GB (7,0 GiB) di memoria". In
`PIANO-A4-A2.md` r. 37 c'è lo stesso "7,2 GB", in un file che il commit non tocca.

## Note senza voto (non sono errori seri)

- `N4-MEMORIA.md` r. 54-55, "Lo confermano i programmi veri": dopo la frase nuova il "Lo" è ambiguo (vedi
  maintainability). Basta "Che le URAM siano vuote lo confermano i programmi veri".
- `N4-MEMORIA.md` r. 28 ("STIMATO: … 4 BRAM per core") e "In breve" punto 3 (r. 68-69: "Senza O8, O5 da solo dà
  316-370 core per FPGA invece di 266"): valgono con 4 BRAM per core. Con `ISA.md` §4 com'è anche lì il tetto è
  210 / 252 (min(316-370, 210)). La premessa delle 4 BRAM è scritta in r. 28 e O5 è già "No per ora", quindi la
  decisione non cambia. È però lo stesso punto del MEDIO 1 esterno del giro 3, rimasto in un punto vicino a quello
  corretto.

## Fonti esterne usate

- AMD DS923, tab. 33: https://www.mouser.com/datasheet/2/903/ds923_virtex_ultrascale_plus-1670499.pdf (WebFetch,
  copia del 16/12).
- AWS F2 HDK, `aws/aws-fpga` ramo `f2`, `hdk/common/shell_stable/build/scripts/build_all.tcl` r. 144:
  https://raw.githubusercontent.com/aws/aws-fpga/f2/hdk/common/shell_stable/build/scripts/build_all.tcl (copia in
  `/tmp/rev4-gstack/web/`).
- Sorgente di Verilator 5.054 in `/home/claude/strumenti/src-verilator/src/V3StatsReport.cpp`.

## File delle prove (fuori dal repo)

`/tmp/rev4-gstack/`: `a2copy/` e `a2work/` (sintesi e conti rifatti), `sintesi.out`, `conti.out`, `web/` (script
dell'HDK di F2).

## Pre-Landing Review

```
PR type: mixed (documenti + uscite di sintesi)
Pre-Landing Review: 3 issues (0 critical, 3 informational)
[INFORMATIONAL] (9/10) docs/rtl-fpga/n4-memoria/RISULTATI-A4-A2.md:108 - grado di F2 scritto "non trovato", ma è -2 (aws-fpga f2 build_all.tcl:144); variante 4 al più 318 MHz (MEDIO 1)
[INFORMATIONAL] (8/10) docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:53 - "con le 2 scritture di oggi … 210 / 252" senza "un clock solo", contro RISULTATI r. 120-121 (variante 4) (BASSO 1)
[INFORMATIONAL] (9/10) docs/rtl-fpga/n4-memoria/RISULTATI-A4-A2.md:38 - 1,29 GB / 7,2 GB sono MiB divisi per 1.000: 1,35 GB / 7,53 GB (BASSO 2)
EDGE-CASE AUDIT (inline): NO FINDINGS (oltre a quanto sopra)
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
CODEX_MODE: not_installed (voce esterna non usata, come chiede il compito)
```
