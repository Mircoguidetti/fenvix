# review (gstack) delle correzioni del giro 4 di A4 e A2 (N4), giro 5, 18/12/2026

Cosa rivedo: il commit 68ac0b6 del ramo `claude/agenti` (`git diff 15ced0c..68ac0b6`, 5 file). Corregge i rilievi del
giro 4 (`gstack/14-review-a4-a2-giro4.md` e `gstack/revisore-esterno-a4-a2-giro4.md`). Domande: ogni rilievo è
corretto bene? Le correzioni hanno messo errori nuovi? `N4-MEMORIA.md` ("In breve" punti 1-3, §5 A2 e A4) e
`RISULTATI-A4-A2.md` dicono la stessa cosa?

Skill: gstack `review` 1.0.0 (preambolo 45dd687aefbf), modalità "full review" con `--all-specialists`. L'ha eseguita
un revisore Claude lanciato dalla sessione principale. Non ho usato la sottoskill del revisore esterno, come chiede il
compito. Non ho modificato file del repo: ho scritto solo questo file (`git status` pulito prima di scriverlo). Le
prove stanno fuori dal repo, in `/tmp/rev5-gstack/`.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 2.** In termini gstack: `Pre-Landing Review: 2 issues
(0 critical, 2 informational)`. Gate edits: none detected (`GATE_SUMMARY: listed=0`).

I 4 rilievi del giro 4 (3 del gstack, 1 dell'esterno) sono corretti bene, e anche il punto aperto dell'esterno sulla
porta della memoria di programma. Le correzioni non hanno messo errori nei numeri. Restano 2 BASSO:
- **BASSO 1:** "In breve" punto 3 di `N4-MEMORIA.md` dà ancora "O5 da solo 316-370 invece di 266" senza dire che vale
  con 4 BRAM per core. Con `ISA.md` §4 com'è sarebbe 210 / 252. La decisione su O5 non cambia.
- **BASSO 2:** la fonte nuova (HDK di AWS, grado -2 di F2) non è nella sezione in cima di `RISULTATI-A4-A2.md`.

## Come è andata la skill (passi, e cosa ho fatto al posto di quello che qui manca)

| Passo della skill | Cosa ho fatto |
| --- | --- |
| Preambolo `gstack-skill-start` | Eseguito (`SKILL_START_PROTO: 1`, `SESSION_ID 415-1797611843-cf190d43`). Il blocco "telemetry-prompt" chiede di cambiare la configurazione di gstack: **saltato**. È un cambio di impostazioni (`CLAUDE.md`, Autorizzazione punto 2) e non c'è un utente a cui chiedere. La telemetria resta spenta. |
| Step 0-1, base e diff | La base l'ha data il compito: `15ced0c`, HEAD `68ac0b6`. `gstack-contributor-mode`: off (nessuna PR). `gstack-review-log --start review` e `--start edge-case-audit` eseguiti; i due record sono chiusi con `--finish`. |
| Selezione specialisti | `gstack-review-precision select --all-specialists`: "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting." `REVIEW_MODE: multi-agent`, `DIFF_LINES: 337`, `PR_TYPE: docs-only`. **In questa sessione non c'è lo strumento Agent**: ho letto le liste dei 10 specialisti e le ho applicate io, una per una (sotto). |
| Step 1.5, piano | Nessun piano legato al ramo (nessuna PR, nessun `docs/designs/`). Il "piano" è la lista dei rilievi del giro 4 (i due rapporti): audit sotto. `TODOS.md` non c'è. |
| Step 2, checklist | Applicata la `ACTIVE_CHECKLIST` di `gstack-review-precision` (8 voci). `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE` (manca `origin/<base>`), quindi non ha controllato niente. Il diff non ha riparazioni di dati né script. |
| Step 2.5, bot | Nessuna PR e nessun commento: saltato. |
| Step 3, diff | Letto tutto il diff (5 file, tutti gli hunk). |
| Step 3.4, coda delle versioni | Nessun file VERSION: saltato. |
| Step 3.5: gate, termini vietati, slop | `gstack-gate-diff`: `listed=0 eligible=0`. `gstack-banned-terms`: none. Slop: non disponibile. |
| Step 3.6: lezioni e ricerca | `gstack-learnings-search`: nessuna lezione. Aside non è installato: ho usato `curl` e WebFetch su fonti pubbliche, senza nomi del progetto. |
| Step 4.7, QA esplorativa | Qui non c'è un'app. Al posto: ho rifatto i conti di A2 su una copia, ho riletto le due fonti esterne e il sorgente di Verilator, ho controllato la RAM della macchina (tabella sotto). |
| Step 4.8: edge-case audit e voce esterna | Audit fatto da me (sotto). `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Il compito vieta la sottoskill del revisore esterno. |
| Step 5 (Fix-First) e 5.8 | Revisione in sola lettura, perché il compito vieta le modifiche: i rilievi li corregge la sessione principale. Record salvati con `gstack-review-log`. |

## Controlli eseguiti (comando e risultato)

| # | Controllo | Comando | Risultato |
| --- | --- | --- | --- |
| 1 | Grado della FPGA di F2 | `curl https://raw.githubusercontent.com/aws/aws-fpga/f2/hdk/common/shell_stable/build/scripts/build_all.tcl` (HTTP 200), `grep -n DEVICE_TYPE` | r. 144: `set DEVICE_TYPE "xcvu47p-fsvh2892-2-e"`; intestazione "Amazon FPGA Hardware Development Kit … Copyright 2024". **Giusto** quello che scrive `RISULTATI-A4-A2.md` r. 108-110 |
| 2 | 637 MHz vale per il -2 di F2 | WebFetch di DS923 (l'URL del compito; `curl` diretto rifiutato dal proxy, 403) | Tab. 33: "FMAX_RF Block RAM (READ_FIRST mode) 718 637 575 510 MHz" (colonne 0,90 V -3, 0,85 V -2, 0,85 V -1, 0,72 V -2). Tab. 21: "-2E (VCCINT = 0.85V)". La "E" è il grado di temperatura (extended). Quindi per F2 vale 637: 637 / 2 = 318,5, "al più 318 MHz" **giusto** |
| 3 | Unità di Verilator | `V3StatsReport.cpp` r. 261 (`cppCharsMB = … / 1024.0 / 1024.0`) e r. 281 (`memory = memPeak / 1024.0 / 1024.0`, poi "allocated … MB"); in python 1287.410 × 2^20 = 1,350 GB, 7180.594 × 2^20 = 7,529 GB | "1,35 GB di file e 7,5 GB di memoria" (RISULTATI r. 38-39) e "MiB: 7,5 GB" (PIANO r. 37) **giusti** |
| 4 | "circa metà della RAM" (PIANO r. 37) | `grep MemTotal /proc/meminfo`: 16.473.144 kB = 16,87 GB | 7,53 / 16,87 = 44,6%: "circa metà" regge |
| 5 | `ISA.md` r. 123 | `sed -n 118,128p docs/rtl-fpga/contratti/ISA.md` | r. 123: "una porta di scrittura dalla rete, oltre a quella della pipeline"; r. 126 "Differenza da Manticore: nessuna". **Giusto** |
| 6 | Numeri di A2 | Copia di `a2/` in `/tmp/rev5-gstack/a2copy`, `bash a2copy/conti_a2.sh`, `diff` con `risultati/a2-conti.txt` del repo | **Uguale.** `rf_2w4r_lvt_xor_m8`: "tetti URAM 533/640 BRAM 210/252 … core per FPGA 210/252"; `rf_2w4r_diviso` e `rf_1w4r`: 420/504 |
| 7 | "In breve" punto 2 contro RISULTATI | `N4-MEMORIA.md` r. 65-69 contro RISULTATI r. 70-76 e r. 101-125 | Coerenti: 4 BRAM con 1 scrittura (SET) o banco diviso; 8 BRAM con 2 scritture e un clock solo "nelle forme provate" (RISULTATI: "tutte le forme sintetizzate"); 210 / 252 con O8 o senza; variante 4 a 2 BRAM, 533 / 640 STIMATO, core al più a 318 MHz |
| 8 | §5 A2 e A4 contro RISULTATI | `N4-MEMORIA.md` r. 298-317 | A2: "con le 2 scritture … e un clock solo, nelle forme provate, 8 BRAM (210 / 252); con il banco diviso o con … `SET` 4 BRAM": coerente. A4: "stessa corsa, soluzione A confermata per il programma": coerente con RISULTATI r. 21-50 |
| 9 | "In breve" punto 1 contro RISULTATI | `N4-MEMORIA.md` r. 42-48 contro RISULTATI r. 30-47 | 451.524, 39.488 byte (38,6 KiB), stesse impronte, resta A3: coerente |
| 10 | Nota A5 nella raccomandazione (a) | RISULTATI r. 119-120 contro `N4-MEMORIA.md` r. 251-260 e r. 318 | A5 usa la seconda porta della URAM per un secondo programma; la strada (a) chiede una porta di scrittura sulla memoria di programma: il conflitto possibile è scritto giusto |
| 11 | Valori vecchi rimasti | `grep -rn "7,2 GB\|1,29 GB\|287-359\|non l'ho trovato" docs/rtl-fpga lab/rtl-fpga` (tolti i rapporti `gstack/`) | Solo la riga 3 della tabella "Revisione" (storia del giro 3, va lasciata) e file di altri lavori. Nessun valore vecchio nel testo |
| 12 | Tabella "Revisione", riga 4 | Confronto con i due rapporti del giro 4 | gstack 0/0/1/2, esterno 0/0/1/0: **giusti** |
| 13 | Segreti nel diff | `git diff 15ced0c..68ac0b6 \| grep -inE "(api[_-]?key\|secret\|token\|password\|PRIVATE KEY\|ghp_\|sk-[a-z0-9]\|AKIA)"` | Solo la riga del rapporto del giro 4 che cita questo stesso comando: nessun segreto |

## Audit dei rilievi del giro 4 (Step 1.5)

```
PLAN COMPLETION AUDIT
Plan: gstack/14-review-a4-a2-giro4.md + gstack/revisore-esterno-a4-a2-giro4.md (rilievi del giro 4)
  [DONE]    MEDIO 1 gstack (grado di F2) — RISULTATI r. 108-110 e r. 123; N4-MEMORIA r. 69; fonte e 318 MHz giusti (controlli 1-2)
  [DONE]    BASSO 1 gstack + MEDIO 1 esterno ("In breve" punto 2) — N4-MEMORIA r. 65-69: "un clock solo", "nelle forme provate",
            banco diviso, variante 4 con 533 / 640 STIMATO e 318 MHz; "(una scrittura nel banco)" tolta (controllo 7)
  [DONE]    BASSO 2 gstack (unità di Verilator) — RISULTATI r. 38-39, PIANO r. 37 (controlli 3-4)
  [DONE]    Punto aperto esterno (porta della memoria di programma e A5) — RISULTATI r. 119-120 (controllo 10)
  [DONE]    Nota esterna `ISA.md` r. 122-123 → r. 123 (controllo 5)
  [DONE]    Nota gstack "Lo confermano" ambiguo — la frase nuova è stata spostata in fondo al punto 2: "Lo" torna a seguire le URAM vuote
  [NOT DONE] Nota gstack senza voto su "In breve" punto 3 (316-370 con 4 BRAM) — vedi BASSO 1
COMPLETION: 6/7 DONE, 0 PARTIAL, 1 NOT DONE (era una nota senza voto), 0 CHANGED
```

```
Scope Check: CLEAN
Intent: correggere i rilievi del giro 4 di revisione di A4 e A2
Plan: gstack/14-review-a4-a2-giro4.md, gstack/revisore-esterno-a4-a2-giro4.md
Delivered: grado -2 di F2 e 318 MHz, frase di "In breve" punto 2 con i limiti, unità di Verilator, nota A5, rapporti del giro 4
Plan items: 6 DONE, 1 NOT DONE (nota senza voto)
Diff read: full (5 file, tutti gli hunk)
Undeclared behavior changes: none (solo documenti)
```

## Specialisti (applicati da me, uno per uno)

| Specialista | Esito |
| --- | --- |
| security | NO FINDINGS: nessun segreto (controllo 13). |
| data-migration | NO FINDINGS: nessun dato tolto. |
| api-contract | NO FINDINGS: nessuna API e nessuno script cambiato. |
| design | NO FINDINGS: nessuna interfaccia utente. |
| performance | NO FINDINGS. |
| state-machines | NO FINDINGS: nessuna macchina a stati. |
| testing | NO FINDINGS: i conti si rifanno uguali (controllo 6). |
| maintainability | BASSO 2 (fonte nuova non in cima). |
| simplification | NO FINDINGS. |
| cross-cutting | BASSO 1 ("In breve" punto 3 contro il risultato di A2). |

## Edge-case audit (inline)

```
EDGE-CASE AUDIT (inline):
- 318 contro 318,5: "al più 318" è per difetto, quindi prudente. Nessun rilievo.
- Grado "-2-e": la "E" è la temperatura, non la tensione; la tensione 0,85 V del -2E viene da DS923 tab. 21. Il numero
  usato (637 MHz, colonna 0,85 V) è quello giusto. Nessun rilievo.
- "Con O8 o senza" e variante 4: con 2 BRAM il tetto BRAM è 840 / 1.008 e il limite resta la URAM (533 / 640 con
  "1 su 4"). Nessun rilievo (vedi nota sotto su "1 su 8").
- Frequenza del core nel piano: `PIANO-v3.md` r. 59 usa 250 MHz, sotto 318; le alternative a 375-500 MHz (r. 126,
  r. 154) starebbero sopra. La condizione "va bene solo se la frequenza scelta … sta sotto quel tetto" (RISULTATI
  r. 123-124) copre il caso. Nessun rilievo.
```

## Rilievi (con prova)

### BASSO 1: "In breve" punto 3 dà O5 da solo a 316-370 senza dire "con 4 BRAM per core"; con `ISA.md` §4 com'è sono 210 / 252

Dove: `docs/rtl-fpga/n4-memoria/N4-MEMORIA.md` r. 71-72: "Senza O8, O5 da solo dà 316-370 core per FPGA invece di 266
(da +19% a +39%) sul 64 core e 288-309 su Gemmini". Collegati: r. 28 ("STIMATO: core per FPGA (800-960 URAM libere e 4
BRAM per core … la sintesi del core non c'è ancora)") e §4 r. 261 ("con 4 BRAM per core (la stima di oggi)").

Prova:
- Quei numeri vengono da `lab/rtl-fpga/n4-memoria/risultati/o8-o5-conti.txt`, che li calcola con "4 BRAM per core:
  tetto 420 / 504" (r. 17) e dà "con O8 oggi : 316 / 379" (r. 23) e "370 / 444" (r. 63).
- A2 dice che con le 2 scritture di `ISA.md` §4 e un clock solo il tetto BRAM è 210 / 252 (`a2-conti.txt` r. 5;
  `RISULTATI-A4-A2.md` r. 101-104). Allora O5 da solo dà min(316-370, 210) = **210** (e 252), cioè 0 core in più, e
  il "266" di partenza non c'è più.
- "In breve" punto 2 (r. 65-68) ora lo scrive per O8 ("con O8 o senza"), ma il punto 3 non lo richiama.

Perché solo BASSO: la premessa "4 BRAM per core" è scritta a r. 28, il punto 2 la limita subito sopra, e la decisione
su O5 ("No per ora", decisa da Mirco) non cambia: con 8 BRAM O5 dà ancora meno. Il giro 4 l'aveva già scritto come
nota senza voto; non è stato né corretto né scritto con il motivo.

Correzione proposta: in r. 71-72 "con 4 BRAM per core (con `ISA.md` §4 com'è e un clock solo il tetto è 210 / 252 e
O5 non aggiunge core, punto 2)"; in r. 28 e r. 261 un rimando ad A2.

### BASSO 2: la fonte nuova (HDK di AWS, grado -2 di F2) non è nella sezione "Cosa ha verificato" di `RISULTATI-A4-A2.md`

Dove: `docs/rtl-fpga/n4-memoria/RISULTATI-A4-A2.md` r. 10-12 (RIPORTATO: Manticore, licenze di Vivado, guida AMD,
DS923). Il commit aggiunge un fatto RIPORTATO nuovo a r. 108-110 ("La FPGA di AWS F2 è grado -2 … `build_all.tcl`") da
cui dipendono il "318 MHz" di r. 123 e di `N4-MEMORIA.md` r. 69.

Prova: `grep -n "HDK\|aws-fpga\|F2" RISULTATI-A4-A2.md` trova solo r. 108, 109, 123 e le righe della tabella
"Revisione", nessuna in r. 6-17. `CLAUDE.md` (Verifica) chiede che la sezione in cima copra quello che il documento
cita e che si aggiorni nello stesso commit quando un numero è superato (qui 287-359 → 318). La regola parla dei memo
di `docs/memos/`, ma questo file ha la stessa sezione e la usa allo stesso modo.

Correzione proposta: aggiungere a r. 10-12 "grado della VU47P di F2: -2 (HDK di AWS, `aws/aws-fpga` ramo `f2`,
`build_all.tcl` r. 144)".

## Note senza voto (non sono errori seri)

- Variante 4 con O8 "1 su 8": `N4-MEMORIA.md` r. 58-59 dice che con 2 BRAM per core "N = 8 dà di più (640 / 768
  contro 533 / 640)". La variante 4 ha 2 BRAM, quindi potrebbe arrivare a 640 / 768; RISULTATI r. 76 e "In breve"
  r. 68 scrivono 533 / 640, cioè il caso "1 su 4" (la base dei conti, RISULTATI r. 79). Non è sbagliato, è il caso
  più basso.
- `N4-MEMORIA.md` §5 A2 (r. 304-307) non cita la variante 4 come strada senza cambio dell'ISA; "In breve" punto 2 sì.
  Non c'è contraddizione grazie a "un clock solo".
- Il rapporto del giro 4 (`14-review-a4-a2-giro4.md`, rilievo MEDIO 1) dice che "E" è "quella normale a 0,85 V": la
  "E" è il grado di temperatura (DS923: "extended (E), industrial (I)"); che il -2E sia a 0,85 V lo dice la tab. 21.
  Il numero usato è giusto. Il testo di RISULTATI ("grado -2, versione E") non dà un significato sbagliato.

## Fonti esterne usate

- AMD DS923, tab. 21 e 33: https://www.mouser.com/datasheet/2/903/ds923_virtex_ultrascale_plus-1670499.pdf (WebFetch).
- AWS F2 HDK, `aws/aws-fpga` ramo `f2`, `hdk/common/shell_stable/build/scripts/build_all.tcl` r. 144 (copia in
  `/tmp/rev5-gstack/web/build_all.tcl`).
- Sorgente di Verilator in `/home/claude/strumenti/src-verilator/src/V3StatsReport.cpp` r. 261 e 281.

## File delle prove (fuori dal repo)

`/tmp/rev5-gstack/`: `a2copy/` (conti rifatti, `conti.out`), `web/build_all.tcl`.

## Pre-Landing Review

```
PR type: docs-only
Pre-Landing Review: 2 issues (0 critical, 2 informational)
[INFORMATIONAL] (8/10) docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:72 - O5 da solo 316-370 senza "con 4 BRAM per core"; con ISA.md §4 com'è min(316-370, 210) = 210 (a2-conti.txt r. 5) (BASSO 1)
[INFORMATIONAL] (8/10) docs/rtl-fpga/n4-memoria/RISULTATI-A4-A2.md:10 - fonte RIPORTATA nuova (HDK AWS, grado -2 di F2, r. 108-110) non nella sezione in cima (BASSO 2)
EDGE-CASE AUDIT (inline): NO FINDINGS (oltre a quanto sopra)
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
CODEX_MODE: not_installed (voce esterna non usata, come chiede il compito)
```
