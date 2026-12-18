# review (gstack) delle correzioni del giro 2 di A4 e A2 (N4), giro 3, 18/12/2026

Obiettivo (fisso): il commit e3c2c54 del ramo `claude/agenti` (`git diff fc939a8..e3c2c54`, 19 file), che corregge i
rilievi del giro 2 (`gstack/12-review-a4-a2-giro2.md` e `gstack/revisore-esterno-a4-a2-giro2.md`). Domanda: ogni
rilievo è corretto bene, e le correzioni non hanno messo errori nuovi?

Skill: gstack `review` 1.0.0 (preambolo 45dd687aefbf), modalità "full review" con `--all-specialists`. L'ha eseguita un
revisore Claude lanciato dalla sessione principale. Non ho usato la sottoskill del revisore esterno, come chiede il
compito. Non ho modificato file del repo: l'unico file scritto è questo. Le prove stanno fuori dal repo, in
`/tmp/rev3-gstack/`.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 1.** In termini gstack: `Pre-Landing Review: 1 issue
(0 critical, 1 informational)`. Gate edits: none detected (`GATE_SUMMARY: listed=0`).

Tutti i rilievi del giro 2 sono corretti: i 3 del revisore esterno, i 2 del revisore gstack e le note senza voto.
Sintesi, conti e simulazione si rifanno con gli stessi numeri. La variante nuova 2d è equivalente al modello nella
simulazione: la prova vede anche un errore messo apposta su una porta di lettura che il commit non prova (controllo 6).
Le cifre del DS923 sono giuste. L'unico BASSO riguarda il file `risultati/a2-sintesi.txt` del repo: non è l'uscita
dello script com'è adesso. Cambia solo una riga di commento, i numeri no.

## Come è andata la skill (passi, e cosa ho fatto al posto di quello che qui manca)

| Passo della skill | Cosa ho fatto |
| --- | --- |
| Preambolo `gstack-skill-start` | Eseguito (`SKILL_START_PROTO: 1`, `SESSION_ID 415-1797610944-acc940d2`). Il blocco "telemetry-prompt" chiede di cambiare la configurazione: **saltato** (è un cambio di impostazioni, `CLAUDE.md` Autorizzazione punto 2, e non c'è un utente a cui chiedere). La telemetria resta spenta. |
| Step 0-1, base e diff | Base data dal compito: `fc939a8`; HEAD = `e3c2c54`. `gstack-contributor-mode`: off (nessuna PR). `gstack-review-log --start review` e `--start edge-case-audit` eseguiti; i record sono chiusi con `--finish` alla fine. |
| Selezione specialisti | `gstack-review-precision select --all-specialists`: "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting." `REVIEW_MODE: multi-agent`, `DIFF_LINES: 2193`. **In questa sessione non c'è lo strumento Agent**: ho letto le liste dei 10 specialisti e le ho applicate io, una per una (sotto). `gstack-specialist-stats`: nessuno specialista escluso per le statistiche. |
| Step 1.5, piano | Il "piano" è la lista dei rilievi del giro 2 (i due rapporti): audit sotto. `TODOS.md` non c'è. |
| Step 2, checklist | `ACTIVE_CHECKLIST` di `gstack-review-precision` (8 voci) applicata. `gstack-approval-classes`: "APPROVAL_SOURCE_UNAVAILABLE" (manca `origin/<base>`), quindi niente controllato; il diff non ha riparazioni di dati. |
| Step 2.5, bot | Nessuna PR e nessun commento: saltato. |
| Step 3, diff | Letto tutto il diff tranne i log Yosys: un log nuovo da 1.611 righe, e 5 log cambiati di 4 righe ciascuno, solo i tempi. Li ho controllati rifacendo la sintesi (controllo 1). Per il log nuovo ho guardato gli avvisi (controllo 8). |
| Step 3.4, coda delle versioni | Nessun file VERSION: saltato. |
| Step 3.5: gate, termini vietati, slop | `gstack-gate-diff`: `listed=0 eligible=0`. `gstack-banned-terms`: none. Slop: non disponibile. |
| Step 3.6: lezioni e ricerca | `gstack-learnings-search`: 0 lezioni. Aside non è installato: ho cercato con WebFetch, senza nomi del progetto. |
| Step 4.7, QA esplorativa | Qui non c'è un'app. Al posto ho rifatto le prove su copie fuori dal repo e ho fatto 1 controprova con un errore messo apposta (tabella sotto). |
| Step 4.8: edge-case audit e voce esterna | Audit fatto da me (sotto). `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Il compito vieta la sottoskill del revisore esterno. |
| Step 5 (Fix-First) e 5.8 | Revisione in sola lettura, perché il compito vieta le modifiche: il rilievo lo corregge la sessione principale. Record salvato con `gstack-review-log`. |

## Controlli eseguiti (comando e risultato)

| # | Controllo | Comando | Risultato |
| --- | --- | --- | --- |
| 1 | Le sintesi si rifanno | Copia di `a2/` in `/tmp/rev3-gstack/a2copy`, poi `A2=/tmp/rev3-gstack/a2 bash sintesi_a2.sh` (66 s, rc 0). Poi `cmp` dei 6 `.stat` e `diff` di `a2-sintesi.txt` con il repo | **6 `.stat` uguali**. `a2-sintesi.txt` diverso solo nelle 6 righe di commento (BASSO 1) |
| 2 | I conti si rifanno | `bash conti_a2.sh` sulla copia, poi `diff` con `risultati/a2-conti.txt` | **Uguale**: python e awk danno gli stessi numeri, anche per `rf_2w4r_lvt_xor_m8` |
| 3 | Conti a mano (python) | 36,7 × 2^20 = 38.482.739 bit. 2c: / 163.840 = 234,9 → 234, × 800/960 → 195; LUT (545 + 2.872) → 317 / 381. 2d: LUT 1.303.640 / (545 + 797) → 809 / 971; LUTRAM / 32.768 → 978 / 1.174; BRAM 210 / 252. 2.016 × 36.864 / 2^20 = 70,875; 960 × 294.912 / 2^20 = 270,0 | Tutto giusto: il minimo della 2d è il BRAM, 210 / 252 |
| 4 | LUT della 2d | Righe di `a2-rf_2w4r_lvt_xor_m8.stat`: LUT2 4 + LUT3 76 + LUT4 21 + LUT5 122 + LUT6 62 = 285; 285 + 64 × 8 = 797 | Giusto (RISULTATI r. 73) |
| 5 | La simulazione si rifà | Copia, poi `A2EQ=/tmp/rev3-gstack/eq bash equivalenza_a2.sh` (17 s, rc 0) | "ok: ... 799996 cicli con errori: lvt 0 lvt_array 0 lvt_xor 0 lvt_xor_m8 0"; "rotto: ... lvt_xor 133216 lvt_xor_m8 133216": **uguale** al repo |
| 6 | La prova vede un errore della 2d diverso da quello dello script (la lettura incrociata fra le tabelle) | Nella 2d, `t0` letta per la scrittura della rete con `.ADDRE(wap[5:0])` al posto di `.ADDRE(wan[5:0])`; stessa build e stesso banco di prova, in `/tmp/rev3-gstack/mut/` | `lvt_xor_m8 131113` cicli con errori: **la prova vede l'errore** |
| 7 | Il modello di RAM64M8 usato nella simulazione scrive all'indirizzo H e legge in modo asincrono, come la RAM64M8 della 2d si aspetta | `grep` di `eq/ram64m8_yosys.v` (estratto da `cells_sim.v` di Yosys) | r. 48-55: `assign DOA = mem_a[ADDRA]` ... `DOH`; r. 57-64: `if (WE) mem_a[ADDRH] <= DIA` ...: giusto |
| 8 | La sintesi della 2d non ha avvisi nuovi | `grep -iE "warn\|blackbox\|not found"` sul log della 2d | Solo gli 8 avvisi `Resizing cell port copia_1r1w...` che hanno tutte le varianti e un avviso del lexer: nessuna cella sconosciuta |
| 9 | DS923 tab. 33 | WebFetch del PDF del compito | "Table 33: Block RAM and FIFO Switching Characteristics". F_MAX_WF_NC 825 / 737 / 645 (-3 0,90 V; -2 0,85 V; -1 0,85 V); F_MAX_RF 718 / 637 / 575. La XCVU47P è nel datasheet. **Cifre giuste**; le metà (359 / 318 / 287 e 412 / 368 / 322) sono giuste |
| 10 | "READ_FIRST, quello dei nostri banchi" (RISULTATI r. 105) | `synth_xilinx` di `rf_1w4r.v` con `write_verilog`, poi `grep WRITE_MODE` | `.WRITE_MODE_A("READ_FIRST")`, `.WRITE_MODE_B("READ_FIRST")`: vero |
| 11 | Numeri vecchi rimasti | `grep -rn "186 / 223\|2,3 volte\|36.7e6\|se i BRAM reggono"` in `docs` e `lab`, fuori da `gstack/` | Solo la tabella "Revisione" (r. 128-129: è storia, giusta) e il commento di `conti_a2.sh` r. 56 (è una condizione, giusta) |
| 12 | Segreti nel diff | `git diff fc939a8..e3c2c54 \| grep -inE "(api[_-]?key\|secret\|token\|password\|PRIVATE KEY\|ghp_\|sk-[a-z0-9]\|AKIA)"` | Solo il rapporto del giro 2, che cita il comando stesso: nessun segreto |
| 13 | La prova "rotta" della 2d cambia davvero il file | `equivalenza_a2.sh` r. 14-15: `sed` più `grep -q 'wen && wan\[0\] && wan'`; il modello: `grep -q '^module RAM64M8'` | I due `grep` stanno sotto `set -e`: se il `sed` non cambia niente, lo script si ferma. Nel controllo 5 non si è fermato e il conteggio "rotto" è 133.216 |

## Audit dei rilievi del giro 2 (Step 1.5)

```
PLAN COMPLETION AUDIT
Plan: gstack/12-review-a4-a2-giro2.md + gstack/revisore-esterno-a4-a2-giro2.md (rilievi del giro 2)
  [DONE] M1 esterno (186/223 è un effetto di Yosys) — variante 2d rf_2w4r_lvt_xor_m8.v, sintetizzata (8 RAMB36E2, 64 RAM64M8)
         e provata (controlli 1, 4-6); RISULTATI r. 73, r. 101; 2c scritta "messe da Yosys" (r. 72)
  [DONE] B1 esterno e BASSO 1 gstack (Mb binari) — conti_a2.sh r. 24 e r. 48 (36,7 × 2^20); 195 / 234 (controlli 2-3); RISULTATI r. 81
  [DONE] B2 esterno (DS923 per la variante 4) — RISULTATI r. 12, r. 103-106, r. 117-119; cifre giuste (controlli 9-10)
  [DONE] BASSO 2 gstack (LUTRAM libera fra i NON verificato) — RISULTATI r. 16-17; conti_a2.sh r. 16
  [DONE] Nota gstack (2b e 2c dal revisore gstack) — RISULTATI r. 90
  [DONE] Nota gstack ("controlli" ed "errori" per ciclo) — RISULTATI r. 87-89, tb_equivalenza.sv (display), a2-equivalenza.txt
  [DONE] Nota gstack (variabile `scontri` mai stampata) — tolta da tb_equivalenza.sv
  [DONE] Punto aperto esterno ("nelle forme provate") — N4-MEMORIA r. 300
  [DONE] Punto aperto esterno (prova sull'RTL, non sulla rete) — RISULTATI r. 14 e r. 89-90
COMPLETION: 9/9 DONE, 0 PARTIAL, 0 NOT DONE, 0 CHANGED
```

Gli altri due punti aperti del revisore esterno (il ritardo del `SET` nell'opzione (a), e i LUT di una LVT fatta a
mano) non erano rilievi: non cambiano nessun numero né la raccomandazione.

```
Scope Check: CLEAN
Intent: correggere i rilievi del giro 2 di revisione di A4 e A2
Plan: gstack/12-review-a4-a2-giro2.md, gstack/revisore-esterno-a4-a2-giro2.md
Delivered: variante 2d sintetizzata e simulata, Mb binari nei conti, frequenza dei BRAM dal DS923, testi aggiornati, rapporti del giro 2
Plan items: 9 DONE, 0 PARTIAL, 0 NOT DONE
Diff read: full (19 file; i log Yosys controllati rifacendo la sintesi)
Undeclared behavior changes: none (risultati/a2-sintesi.txt non è l'uscita dello script attuale: BASSO 1)
```

## Specialisti (applicati da me, uno per uno)

| Specialista | Esito |
| --- | --- |
| security | NO FINDINGS: nessun segreto (controllo 12). Gli script scrivono solo nella cartella di lavoro e in `risultati/`. |
| data-migration | NO FINDINGS. `rm -rf $D` resta solo sulla cartella di lavoro (`/tmp/a2eq` o `A2EQ`). |
| api-contract | NO FINDINGS: nessuna API. La porta del modulo `rf_2w4r_lvt_xor_m8` è uguale a quella delle altre varianti. |
| design | NO FINDINGS: nessuna interfaccia utente. |
| performance | NO FINDINGS (sintesi 66 s, simulazione 17 s). |
| state-machines | NO FINDINGS: nessuna macchina a stati. |
| testing | NO FINDINGS. La 2d ha il modello di riferimento, la prova "rotta" dello script e la mia controprova su un'altra porta (controlli 5-6). La prova "rotta" è controllata con `grep` sotto `set -e` (controllo 13). |
| maintainability | Nota senza voto: in RISULTATI r. 73, "(8 letture per blocco)" vuol dire le 8 uscite di RAM64M8; la 2d ne usa 5 (A-E). |
| simplification | NO FINDINGS. |
| cross-cutting | BASSO 1 (file dei risultati e script non allineati). |

## Edge-case audit (inline)

```
EDGE-CASE AUDIT (inline):
- equivalenza_a2.sh: modello di Yosys non trovato → `ls` fallisce dentro `CS=$(...)` sotto `set -e`, lo script si ferma;
  estratto vuoto → `grep -q '^module RAM64M8'` si ferma. Nessun rilievo.
- equivalenza_a2.sh: il sed della 2d "rotta" che non trova la riga → `grep -q` si ferma (controllo 13). Nessun rilievo.
- rf_2w4r_lvt_xor_m8.v: una scrittura della pipeline e una della rete nello stesso ciclo, sullo stesso blocco ma su un
  registro diverso. t0 si scrive solo con ADDRH = wap e t1 solo con ADDRH = wan; i dati (wt0, wt1) si leggono in modo
  asincrono prima del fronte, come `t0[wap] <= t1[wap]` nella 2c. La simulazione copre il caso, perché 3 indirizzi
  su 4 cadono in 16 registri dello stesso blocco: 0 errori. Nessun rilievo.
- Valori iniziali: la 2c ha un `initial` a 0; la 2d usa INIT = 0 di RAM64M8 (modello r. 31). Il riempimento del banco
  di prova scrive ogni registro dalla pipeline. Nessun rilievo.
```

## Rilievi (con prova)

### BASSO 1 — `risultati/a2-sintesi.txt` non è l'uscita dello script com'è adesso

Dove: `lab/rtl-fpga/n4-memoria/a2/risultati/a2-sintesi.txt` r. 8, 23, 36, 50, 64, 73, contro `sintesi_a2.sh` r. 20.

Prova: lo script scrive `echo "   RAMB; in rf_2w4r_lvt_xor e _xor_m8 la LUTRAM è voluta: sono le tabelle t0 e t1)"`
(r. 20). Il file del repo invece contiene `RAMB; in rf_2w4r_lvt_xor la LUTRAM è voluta: sono le due tabelle t0 e t1)`.
Ho rifatto lo script sulla copia (controllo 1): `diff` dà 6 righe diverse, tutte questa. I 6 `.stat` invece sono
uguali byte per byte. Quindi il file è stato scritto prima dell'ultima modifica allo script.

Effetto: nessun numero cambia. Però "rifacendo lo script si riottiene il file" non è vero alla lettera, e la nota
del file non nomina la 2d, che ha 64 RAM64M8 voluti. Correzione: rilanciare `sintesi_a2.sh`, oppure scrivere a mano
nel file la riga nuova.

## Note senza voto (non sono errori seri)

- RISULTATI r. 73, "(8 letture per blocco)": RAM64M8 ha 8 uscite, ma la 2d ne usa 5 (4 letture e la lettura
  incrociata). Meglio "fino a 8 letture per blocco, 5 usate".
- RISULTATI r. 103-106 e r. 117-118: i tetti di frequenza usano le colonne a tensione normale del DS923. La tab. 33
  ha anche la colonna -2 a 0,72 V (READ_FIRST 510 MHz, quindi un core a 255 MHz). Il documento dice "gradi -3 / -2 /
  -1" e i numeri di quelle colonne sono giusti. Non ho verificato quale grado e quale tensione usi la FPGA di AWS F2.
- I tetti di frequenza valgono per il solo BRAM. La logica della 2d (letture asincrone di RAM64M8, mux 32:1, XOR)
  non ha tempi verificati: il documento lo dice già (r. 16, "i tempi di tutte le varianti").

## Fonti esterne usate

- AMD DS923, Virtex UltraScale+ FPGA Data Sheet, tab. 33 "Block RAM and FIFO Switching Characteristics":
  https://www.mouser.com/datasheet/2/903/ds923_virtex_ultrascale_plus-1670499.pdf (copia letta con WebFetch).

## File delle prove (fuori dal repo)

`/tmp/rev3-gstack/`: `a2copy/` e `a2/` (sintesi e conti rifatti; `a2/out_1w4r.v` per WRITE_MODE), `a2eqcopy/` e `eq/`
(simulazione rifatta), `mut/` (2d con la lettura incrociata rotta), `sintesi.out`, `conti.out`.

## Pre-Landing Review

```
PR type: mixed (documenti + script di misura + Verilog)
Pre-Landing Review: 1 issue (0 critical, 1 informational)
[INFORMATIONAL] (9/10) lab/rtl-fpga/n4-memoria/a2/risultati/a2-sintesi.txt:8 - file scritto prima dell'ultima modifica di sintesi_a2.sh:20 (solo la riga di commento; .stat uguali) (BASSO 1)
EDGE-CASE AUDIT (inline): NO FINDINGS (oltre a quanto sopra)
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
CODEX_MODE: not_installed (voce esterna non usata, come chiede il compito)
```
