# review (gstack) delle correzioni del giro 1 di A4 e A2 (N4), giro 2, 18/12/2026

Obiettivo (fisso): il commit fc939a8 del ramo `claude/agenti` (`git diff 4fba9d1..fc939a8`, 20 file), che corregge i
rilievi del giro 1 (`gstack/11-review-a4-a2.md` e `gstack/revisore-esterno-a4-a2.md`). Domanda: ogni rilievo è
corretto bene, e le correzioni non hanno messo errori nuovi?

Skill: gstack `review` 1.0.0 (preambolo 45dd687aefbf), modalità "full review" con `--all-specialists`, eseguita da un
revisore Claude lanciato dalla sessione principale. Non ho usato la sottoskill del revisore esterno (lo chiede il
compito). Non ho modificato file del repo: l'unico file scritto è questo. Prove fuori dal repo, in `/tmp/rev2-gstack/`.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 2.** In termini gstack: `Pre-Landing Review: 2 issues
(0 critical, 2 informational)`. Gate edits: none detected (`GATE_SUMMARY: listed=0`).

Tutti e 6 i rilievi del giro 1 sono corretti, e le misure nuove si rifanno uguali (sintesi, conti, simulazione). I due
BASSO riguardano il tetto LUTRAM della variante 2c: un'unità di misura (Mb di AMD sono binari: 195 / 234, non
186 / 223) e un'ipotesi non dichiarata. Nessuno dei due cambia la raccomandazione né il tetto "al più 210 / 252".

## Come è andata la skill (passi, e cosa ho fatto al posto di quello che qui manca)

| Passo della skill | Cosa ho fatto |
| --- | --- |
| Preambolo `gstack-skill-start` | eseguito (`SKILL_START_PROTO: 1`, `SESSION_ID 415-1797610217-22d49cb3`). Il blocco "telemetry-prompt" chiede di cambiare la configurazione: **saltato** (cambio di impostazioni, `CLAUDE.md` Autorizzazione punto 2; nessun utente a cui chiedere). Telemetria resta spenta. |
| Step 0-1 base e diff | base data dal compito: `4fba9d1`. `gstack-contributor-mode`: off (nessuna PR). `gstack-review-log --start review` e `--start edge-case-audit` eseguiti; record chiusi con `--finish` alla fine. |
| Selezione specialisti | `gstack-review-precision select --all-specialists`: "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting." `REVIEW_MODE: multi-agent`. **Lo strumento Agent non c'è in questa sessione**: ho letto le liste degli specialisti e le ho applicate io, una per una (sotto). |
| Step 1.5 piano | il "piano" è la lista dei rilievi del giro 1 (i due rapporti): audit sotto. |
| Step 2 checklist | `ACTIVE_CHECKLIST` di `gstack-review-precision` (8 voci) applicata. |
| Step 2.5 bot | nessuna PR, nessun commento: saltato. |
| Step 3 diff | letto tutto il diff tranne i log Yosys (2 log nuovi da 1.938 e 9.884 righe e 3 log cambiati di 4 righe: solo tempi), che ho controllato rifacendo la sintesi. |
| Step 3.4 coda versioni | nessun file VERSION: saltato. |
| Step 3.5 gate, termini vietati, slop | `gstack-gate-diff`: `listed=0 eligible=0`. `gstack-banned-terms`: none. Slop: non disponibile. |
| Step 3.6 lezioni e ricerca | `gstack-learnings-search`: 0 lezioni. Aside non installato: ricerca con WebSearch/WebFetch, senza nomi del progetto. |
| Step 4.7 QA esplorativa | qui non c'è un'app: al posto ho rifatto le prove su copie fuori dal repo e scritto 3 controprove (tabella sotto). |
| Step 4.8 edge-case audit + voce esterna | audit fatto da me (sotto). `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Il compito vieta la sottoskill del revisore esterno. |
| Step 5 Fix-First, 5.8 | revisione in sola lettura (il compito vieta modifiche): rilievi da correggere dalla sessione principale. Record salvato con `gstack-review-log`. |

## Controlli eseguiti (comando e risultato)

| # | Controllo | Comando | Risultato |
| --- | --- | --- | --- |
| 1 | Le sintesi si rifanno | copia di `a2/` in `/tmp/rev2-gstack/a2copy`, `A2=/tmp/rev2-gstack/a2 bash sintesi_a2.sh` (59 s), poi `cmp` dei 5 `.stat` e `diff` di `a2-sintesi.txt` con il repo | rc 0; **5 `.stat` uguali**, `a2-sintesi.txt` uguale |
| 2 | I conti si rifanno | `bash conti_a2.sh` sulla copia, `diff` con `risultati/a2-conti.txt` | **uguale** (python e awk danno gli stessi numeri) |
| 3 | Conti a mano | 2: 1.303.640 / (545 + 10.836) = 114,5 → 114, × 800/960 = 95,4 → 95; 2b: 1.303.640 / 7.504 = 173,7 → 173, → 144; 2c: LUT 312 + 320 × 8 = 2.872 (somma delle righe LUT2-6 di `a2-rf_2w4r_lvt_xor.stat` r. 63-67: 90 + 84 + 21 + 51 + 66 = 312); doppia frequenza 1.680 / 2 = 840 > 533 | giusti per la formula scritta |
| 4 | La simulazione si rifà | copia, `A2EQ=/tmp/rev2-gstack/eq bash equivalenza_a2.sh` (13 s) | "ok: controlli 799996 errori lvt 0 lvt_array 0 lvt_xor 0"; "rotto: ... lvt_xor 133216": **uguale** al repo |
| 5 | La prova vede errori anche nella 2b (non solo nella 2c rotta dallo script) | 2b rotta a mano (`if (wen && wan[1]) lvt[wan] <= 1'b1;`), stessa build e stesso banco di prova | `errori lvt 0 lvt_array 132832 lvt_xor 0`: la prova vede l'errore |
| 6 | Il banco di prova esclude lo stesso registro dalle due porte nello stesso ciclo: è una regola vera? | `ISA.md` r. 123-125 | "Un invio e una scrittura della pipeline sullo stesso registro non possono essere in volo insieme (§2)": sì, l'esclusione è giusta |
| 7 | Correzione BASSO 1 gstack: `sintesi_a2.sh` si ferma senza statistiche | copia, `A2=/tmp/rev2-gstack/a2t YOSYS=/bin/true bash sintesi_a2.sh` | "ERRORE: rf_1w4r senza statistiche", **rc 1** (prima: rc 0 con numeri vecchi) |
| 8 | `equivalenza_a2.sh` si ferma se la build fallisce | copia, `VERILATOR=/bin/false bash equivalenza_a2.sh` | rc 1 (si ferma) |
| 9 | Il motivo scritto per non prendere lo XOR sui dati ("la sua prova teneva le due porte su registri diversi") | lettura di `/tmp/rev-est/a2/tb_xor.sv` del revisore esterno del giro 1 | `wap <= {cyc[3:0], 7'h00} \| ($random & 7'h3f); wan <= {cyc[3:0], 7'h40} \| ($random & 7'h3f);`: vero (0x00-0x3f e 0x40-0x7f di ogni blocco da 128) |
| 10 | Fonte di 1.303.640 (BASSO 1 esterno) | `CAPACITA.md` r. 104: "LUT (545 per core) / DSP (1 per core) \| 2.392 / 9.024"; 2.392 × 545 = 1.303.640 | giusta |
| 11 | Celle `INV` (BASSO 2 esterno) | `a2-conti.txt`: LVT 10.836 = 10.814 + 22 `INV` | contate |
| 12 | Guida AMD UltraScale+ (VU47P) | WebFetch della selection guide: "CLB LUTs (K) 1,304", "Max. Dist. RAM (Mb) 36.7", "Total Block RAM (Mb) 70.9" | le citazioni sono vere; vedi BASSO 1 per l'unità |
| 13 | Numeri vecchi rimasti nei documenti | `grep -n "95 / 114\|10.800\|10.814" docs/rtl-fpga/...` (fuori da `gstack/`) | solo la riga della variante 2 nella tabella, dove è giusta |
| 14 | Segreti nel diff | `git diff 4fba9d1..fc939a8 \| grep -inE "(api[_-]?key\|secret\|token\|password\|PRIVATE KEY\|ghp_\|sk-[a-z0-9]\|AKIA)"` | solo la riga 167 del rapporto del giro 1, che cita il comando stesso: nessun segreto |
| 15 | Controprova: una forma a 2 scritture con 4 BRAM che superi "al più 210 / 252" | `rf_2w4r_ibrido.v` in `/tmp/rev2-gstack/ibrido/`: banco della pipeline in 4 BRAM, banco della rete in LUTRAM (`ram_style = "distributed"`), LVT XOR; Yosys come lo script | 4 RAMB36E2, 1.347 LUT + 704 RAM64M8: tetto LUTRAM 106 core, peggio. **Non ho trovato** un controesempio al tetto 210 / 252 |

## Audit dei rilievi del giro 1 (Step 1.5)

```
PLAN COMPLETION AUDIT
Plan: gstack/11-review-a4-a2.md + gstack/revisore-esterno-a4-a2.md (rilievi del giro 1)
  [DONE]    MEDIO 1 gstack (95/114 dipende da come è scritta la LVT) — varianti 2b e 2c in a2/, tabella in RISULTATI r. 67-69, N4-MEMORIA r. 300-301
  [DONE]    MEDIO 2 gstack (doppia frequenza regge 2 scritture) — RISULTATI r. 71 (Scritture 2), r. 105-107; conti_a2.sh r. 50-52
  [DONE]    BASSO 1 gstack (.stat vecchi) — sintesi_a2.sh r. 12-14 (controllo 7)
  [CHANGED] MEDIO 1 esterno (XOR sui dati 168/201) — non presa, con i motivi (RISULTATI r. 86-90); i motivi sono veri (controllo 9) e 2c dà di più
  [DONE]    BASSO 1 esterno (fonte di 1.303.640) — RISULTATI r. 75-76, conti_a2.sh r. 10-11 (controllo 10)
  [DONE]    BASSO 2 esterno (INV) — conti_a2.sh r. 26 e r. 37 (controllo 11)
COMPLETION: 5/6 DONE, 1 CHANGED, 0 PARTIAL, 0 NOT DONE
```

```
Scope Check: CLEAN
Intent: correggere i rilievi del giro 1 di revisione di A4 e A2
Plan: gstack/11-review-a4-a2.md, gstack/revisore-esterno-a4-a2.md
Delivered: 2 varianti nuove sintetizzate e provate in simulazione, conti con LUTRAM e INV, doppia frequenza con 2 scritture, controllo nello script, testi aggiornati
Plan items: 5 DONE, 0 PARTIAL, 0 NOT DONE (1 CHANGED)
Diff read: full (20 file; i log Yosys controllati rifacendo la sintesi)
Undeclared behavior changes: none
```

## Specialisti (applicati da me, uno per uno)

| Specialista | Esito |
| --- | --- |
| security | NO FINDINGS: nessun segreto (controllo 14); gli script lavorano in `/tmp` e nel repo. |
| data-migration | NO FINDINGS. `equivalenza_a2.sh` fa `rm -rf $D` solo sulla cartella di lavoro (`/tmp/a2eq` o `A2EQ`). |
| api-contract | NO FINDINGS: nessuna API. |
| design | NO FINDINGS: nessuna interfaccia. |
| performance | NO FINDINGS (sintesi 59 s, simulazione 13 s). |
| state-machines | NO FINDINGS: nessuna macchina a stati. |
| testing | NO FINDINGS: la simulazione ha un modello di riferimento e una prova del banco rotta apposta (controlli 4-5); i due script si fermano sugli errori (controlli 7-8). |
| maintainability | nota senza voto: in `tb_equivalenza.sv` la variabile `scontri` è contata e mai stampata. |
| simplification | NO FINDINGS. |
| cross-cutting | BASSO 1 e BASSO 2 (tetto LUTRAM della 2c). |

## Edge-case audit (inline)

```
EDGE-CASE AUDIT (inline):
- sintesi_a2.sh: Yosys che non scrive statistiche → si ferma (controllo 7). Se si ferma a metà, risultati/a2-sintesi.txt
  resta tagliato nel repo: git lo ridà, e il codice di uscita 1 lo dice. Nessun rilievo.
- equivalenza_a2.sh: build fallita → rc 1 (controllo 8); la modifica "rotta" è controllata con grep (r. 11). Nessun rilievo.
- tb_equivalenza.sv: stesso registro dalle due porte nello stesso ciclo escluso; l'ISA lo vieta (controllo 6). Nessun rilievo.
- Lettura di un registro con una scrittura in volo: il banco di prova la fa (l'ISA la vieta), quindi prova più del necessario. Nessun rilievo.
```

## Rilievi (con prova)

### BASSO 1 — tetto LUTRAM con i Mb di AMD letti come decimali: la 2c dà 195 / 234, non 186 / 223

Dove: `lab/rtl-fpga/n4-memoria/a2/conti_a2.sh` r. 31 e r. 56 (`36.7e6`); i numeri che ne vengono in
`RISULTATI-A4-A2.md` r. 69 e r. 94-95 ("186 / 223", "circa 2,3 volte di più"), `N4-MEMORIA.md` r. 301, `a2-conti.txt`.

Prova:
- La guida AMD dà per la VU47P "Total Block RAM (Mb) 70.9" (WebFetch, controllo 12). Il repo usa 2.016 BRAM da 36 Kb
  (`conti_n4.py` r. 25): 2.016 × 36.864 bit = 74.317.824 bit = **70,9 × 2^20** (in decimale sarebbe 74,3). Quindi nella
  guida "Mb" vuol dire 2^20 bit (lo stesso vale per la VU9P: 2.160 × 36.864 = 75,9 × 2^20, "75.9" nella guida).
- Il progetto lo sa già: `lab/rtl-fpga/provider/fpga_confronto.py` r. 21, "`* 1048576  # Mb di AMD sono binari`".
- Calcolo (`python3`, `/tmp/rev2-gstack/`): 36,7 × 1.048.576 = 38.482.739 bit; / 163.840 bit per core (320 RAM64M8 ×
  512) = 234,9 → **234**; × 800/960 = 195,7 → **195**. Con `36.7e6`: 186 / 223.

Effetto: la forma migliore misurata (2c) dà 195 / 234 (+5%), sempre sotto il tetto BRAM 210 / 252; il rapporto con
420 / 504 è circa 2,15, non 2,3. La raccomandazione non cambia. Correzione: `36.7 * 1048576` nei due modi di
`conti_a2.sh`, poi i numeri nei tre documenti.

### BASSO 2 — il tetto LUTRAM della 2c suppone tutta la LUTRAM della FPGA libera, ma non è scritto fra i NON verificato

Dove: `RISULTATI-A4-A2.md` r. 14 ("NON verificato: i tempi ...; i LUT che darebbe Vivado") e r. 76-77 (LUTRAM con
36,7 Mb della VU47P).

Prova: il tetto della 2c è quello della LUTRAM (r. 69, "tetto LUTRAM"), calcolato come se tutti i 36,7 Mb di RAM
distribuita fossero liberi per le tabelle t0 e t1. Se il core di Manticore (545 LUT) ne usa già una parte, il tetto
scende. Il rapporto del giro 1 lo diceva ("Non verificato da me: ... se la LUTRAM serve già ad altro nel core",
`11-review-a4-a2.md` r. 134-135), ma `grep -n "LUTRAM" RISULTATI-A4-A2.md` non trova questa ipotesi in nessuna riga, e la
sezione in cima non la elenca. `CLAUDE.md` chiede che la sezione in cima dica cosa non è verificato. Correzione: una
riga in "NON verificato" (quanta LUTRAM usa già il core; anche che il conto in RAM64M8 è quello di Yosys, che ne usa
320 per 2 × 2.048 bit con 5 letture ciascuno).

## Note senza voto (non sono errori seri)

- `RISULTATI-A4-A2.md` r. 84: "Le varianti 2b e 2c vengono dai due revisori del giro 1". Tutte e due vengono dal
  revisore gstack (`11-review-a4-a2.md`, controlli 16 e 17; così dicono anche le prime righe dei due `.v`); il
  revisore esterno ha proposto lo XOR sui dati.
- `RISULTATI-A4-A2.md` r. 82-83: "0 errori su 799.996 controlli" e "133.216 errori": il banco di prova conta un
  errore per ciclo (con 4 letture per ciclo), non uno per controllo (`tb_equivalenza.sv`, `err3 = err3 + 1` una
  volta per ciclo). La conclusione ("la prova vede gli errori") non cambia.
- Yosys mette le tabelle t0 e t1 in 320 RAM64M8 (163.840 bit per 4.096 bit di dati). Un RAM64M8 ha 1 scrittura e
  fino a 8 letture per 64 voci, quindi con un mappatore migliore la 2c arriverebbe probabilmente al tetto BRAM
  210 / 252. Il documento dice già "al più 210 / 252"; non l'ho verificato con Vivado.
- "con le 2 scritture di `ISA.md` §4 e un clock solo 8 BRAM" (`N4-MEMORIA.md` r. 300): una forma con 4 BRAM e il banco
  della rete in LUTRAM esiste (controllo 15), ma con Yosys dà meno core (106). Il tetto "al più 210 / 252" resta senza
  controesempio.

## Fonti esterne usate

- AMD UltraScale+ FPGA product selection guide (VU47P: 1.304K LUT, 36,7 Mb di RAM distribuita, 70,9 Mb di Block RAM):
  https://www.mouser.lt/pdfDocs/ultrascale-plus-fpga-product-selection-guide.pdf

## File delle prove (fuori dal repo)

`/tmp/rev2-gstack/`: `a2copy/` e `a2/` (sintesi e conti rifatti), `a2eqcopy/` e `eq/` (simulazione rifatta; `eq/mut/`
con la 2b rotta), `a2true/` (prova del controllo con `YOSYS=/bin/true`), `a2eqfalse/` (prova con
`VERILATOR=/bin/false`), `ibrido/` (controprova a 4 BRAM), `conti.out`, `sintesi.out`.

## Pre-Landing Review

```
PR type: mixed (documenti + script di misura + Verilog)
Pre-Landing Review: 2 issues (0 critical, 2 informational)
[INFORMATIONAL] (9/10) lab/rtl-fpga/n4-memoria/a2/conti_a2.sh:31 - 36,7 Mb letti come 36,7e6 bit; AMD usa 2^20: la 2c dà 195/234, non 186/223 (BASSO 1)
[INFORMATIONAL] (8/10) docs/rtl-fpga/n4-memoria/RISULTATI-A4-A2.md:14 - il tetto LUTRAM suppone tutta la LUTRAM libera, non scritto fra i NON verificato (BASSO 2)
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
CODEX_MODE: not_installed (voce esterna: non usata, come da compito)
```
