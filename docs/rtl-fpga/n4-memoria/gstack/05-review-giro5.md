# N4, giro 5: gstack `review` (full review, `--all-specialists`) sul commit 2f360b7

Data: 18/12/2026, circa 11:19-11:24 UTC. Revisore: un'istanza di Claude che non ha scritto le correzioni.
Cosa si rivede: `git diff 3cd77da 2f360b7`, senza le aggiunte in `docs/rtl-fpga/n4-memoria/gstack/` (rapporti di altri
revisori: non letti). File: `N4-MEMORIA.md`, `conti_n4.py`, `conti_n4.awk`, `conti_extra.sh`, `risultati/o8-o5-conti.txt`,
`o8-o5-conti-awk.txt`, `conti-extra.txt`. Nessun file del repo cambiato tranne questo rapporto; nessun commit né push.

## Versione e skill

- gstack 1.113.0.0 (`~/.claude/skills/gstack/VERSION`), skill `review` (SKILL.md 1.0.0, preambolo condiviso
  45dd687aefbf), modalità "full review" con `--all-specialists`.
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`.
- Base del confronto: 3cd77da (non `origin/main`: il compito è il solo commit 2f360b7). HEAD = 2f360b7.

## Cosa ho fatto di ogni sezione

| Sezione della skill | Cosa ho fatto |
| --- | --- |
| Preambolo | eseguito; il blocco "telemetry-prompt" chiede un cambio di configurazione: **saltato** (deciso dal revisore: il compito vieta i cambi di configurazione). |
| Step 0 (base) | base fissata a 3cd77da dal compito; nessuna PR. |
| Step 1 | `gstack-contributor-mode detect`: off (nessuna PR). `gstack-review-log --start review` e `--start edge-case-audit`: token presi. `gstack-review-precision select --all-specialists`: `PR_TYPE: mixed`, `DIFF_LINES: 423`, `REVIEW_MODE: multi-agent`, 10 specialisti selezionati. `gstack-gate-diff 3cd77da`: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. |
| Step 1.5 (piano) | ricerca del piano: nessun `docs/designs/`, nessun piano legato al ramo. Intento preso dal messaggio del commit: A3 e A4 nel riassunto, O5 con il piano B "1 su 2", quote lette da file in `conti_extra.sh`, definizione di "parole" del programma. Tutti e quattro FATTI (righe 13-15, 46, 70-74, 121-122, 218-222, 257-262, 291-293 del documento; `conti_extra.sh` r. 15-16). Scope Check: CLEAN, nessuna modifica fuori dall'intento. |
| Step 2 (checklist) | `ACTIVE_CHECKLIST` del passo 1 e `checklist.md` letti e applicati (sotto). |
| Step 2.5 (bot) | non applicabile: nessuna PR, nessun commento. |
| Step 3 (diff) | letto tutto il diff dei 7 file e il resto del documento e degli script dove serve. Coda di versione (3.4): non applicabile (nessun VERSION). Termini vietati: `none`. Slop scan: non disponibile. Learnings: nessuno; la domanda su `cross_project_learnings` è un cambio di configurazione: **saltata** (deciso dal revisore). Ricerca web: Aside non c'è; non serviva (nessuna libreria o framework in gioco). |
| Step 4 (passata critica) | categorie della checklist su un diff "mixed" (doc + Python + awk + bash): SQL, concorrenza, LLM, Enum, Data repair: non applicabili (nessun DB, nessun LLM, nessun nuovo valore di enum fuori dagli script). Shell injection: `conti_extra.sh` mette in `python3 -c` numeri letti da file del repo; nessun input esterno: nessun rilievo. Gate Integrity: 0 hunk (nessun test o CI). Approval classes: nessun `.gstack/` nel repo. Controllo dei numeri: sotto. |
| Step 4.5 (specialisti) | la skill vuole un sotto-agente per specialista; **questa istanza non può lanciare sotto-agenti**, quindi li ho fatti in linea uno per uno: testing, maintainability, security, performance, data-migration, api-contract, design, simplification, state-machines, cross-cutting. Esito sotto. |
| Step 4.7 (QA esplorativa) | letti `qa/sections/exploratory.md`, `scope.md`, `system-functional.md`. Superficie: funzionale (script CLI). 3 prove registrate con `gstack-qa-evidence` in `/tmp/rev5g/qa/` (sotto). |
| Step 4.8 (edge-case audit) | fatto in linea (niente sotto-agenti), rubrica "defensive-security and chaos engineer". Codex: `CODEX_MODE: not_installed`, passata esterna saltata (Codex non installato). |
| Step 5 (Fix-First) | rapporto di sola lettura: nessuna correzione applicata (il compito vieta di cambiare file). Il rilievo resta aperto per l'autore. |
| Step 5.8 | `gstack-review-log` chiuso per `review` (issues_found, 0 critici, 1 informativo) e per `edge-case-audit` (clean, in-host). |
| Telemetria, PR | saltate (telemetria off; nessuna PR). |

## Controlli fatti (con prova)

1. **Passi 6-7 di `esegui.sh` rifatti** in `/tmp/rev5g/` (stessi comandi, uscite fuori da `risultati/`), poi
   `diff` senza le righe `#` contro `risultati/`: `o8-o5-conti.txt` uguale, `o8-o5-conti-awk.txt` uguale,
   `conti-extra.txt` uguale. Python e awk danno gli stessi numeri anche nelle righe nuove "1 su 2".
2. **Numeri nuovi del testo (r. 70-74 e 257-262)**, dalle righe "1 su 2" dei due file:
   - O8 "1 core su 2" da solo: 400 / 480 con 4, 3 e 2 BRAM. Giusto.
   - 3 BRAM, O5 + "1 su 2": 64 core 523, 560, 560, 526, 560, 560 / 628, 672, 672, 631, 672, 672 → "523-560 /
     628-672"; Gemmini 452 / 542, 491 / 590, 505 / 606 → "452-505 / 542-606". Percentuali: 452 / 400 = +13%,
     560 / 400 = +40%. Giusto.
   - A5 a 3 BRAM con "1 su 2": 533 / 640 (+33%). Giusto. 2 BRAM, 64 core: 523-688 / 628-826. Giusto.
   - 4 BRAM: O5 + "1 su 2" sempre 420 / 504, 420 / 400 = +5%. Giusto.
3. **`conti_extra.sh` legge le quote da `o5-quota.txt`**: righe "istruzioni FNX-W" 2, 3, 4 = 38,51%, 9,09%,
   47,60% → s 0,3851, 0,0909, 0,476 (riga `# dati` dell'uscita). Lanciato da un'altra cartella: stessa uscita.
   Con `o5-quota.txt` senza una riga si ferma con errore (`Q[3]: unbound variable`, uscita 1): nessun numero sbagliato
   in silenzio.
4. **Definizione di "parole" del programma (r. 13-15)**: 217.064 / (80 × 4.096) = 66,2%, uguale al "riempimento" di
   `o8-o5-conti.txt` (che usa 4.096 istruzioni per URAM, `conti_n4.py` r. 99); 4.096 × 64 bit = 32 KiB. Giusto.
5. **G del 64 core (r. 219-222, "7-9 copie per FPGA, un tile su due FPGA")**: rifatto da `c64-f8-k256.memorie.tsv`
   (tile `tile_prci_domain*` distinti per FPGA): FPGA 0 e 4 → 9, FPGA 3 → 7, le altre 8; `tile_prci_domain_15` ha
   memorie in FPGA 0 e 3. Giusto (contato sulle memorie, non su tutte le istruzioni).
6. **A2, seconda porta di scrittura per `SEND`**: `contratti/ISA.md` r. 99, "`SEND #core, #rd, a` manda V[a] al
   registro rd del core `core`": un core riceve scritture da altri core, quindi il punto ha senso. Scritto come "se
   serve": giusto.
7. **Riga del giro 2 rimessa com'era**: `git show 0c91836` ha "aperti P1-P3 in A1, A2, A4", come 2f360b7. Giusto.
   Orari del giro 3 ("fino alle 11:09"): commit 3cd77da alle 11:09:29. Orari del giro 4 (11:09-11:16): ora dei file
   dei due rapporti del giro 4, 11:15:38 e 11:16:27. Giusto.
8. `FnxRocket.scala` r. 47: `new WithFnxBootROM ++ new WithExtMemSize(0x10000) ++`. Giusto.

## Specialisti (in linea)

| Specialista | Esito |
| --- | --- |
| testing | NO FINDINGS: nessun framework di test nel repo per questi script; il controllo è il secondo modo (awk contro Python), rifatto e uguale. |
| maintainability | NO FINDINGS: commenti in testa a `conti_extra.sh` aggiornati con il codice (righe 2, 3, 4 della quota); nessun codice morto aggiunto. |
| security | NO FINDINGS: nessun input esterno, nessun segreto nel diff. |
| performance | NO FINDINGS: conti in meno di 0,1 s. |
| data-migration | NO FINDINGS: non applicabile (nessuno schema). |
| api-contract | NO FINDINGS: le righe di uscita cambiano solo aggiungendo "1 su 2"; nessun programma del repo legge questi file (`grep -rl o8-o5-conti` su `.py`, `.sh`, `.awk`: solo `esegui.sh`, che li scrive). |
| design | NO FINDINGS: non applicabile (nessuna interfaccia). |
| simplification | NO FINDINGS. |
| state-machines | NO FINDINGS: non applicabile. |
| cross-cutting | Il rilievo 1 qui sotto (coerenza fra il riassunto e i numeri). |

## QA esplorativa (`/tmp/rev5g/qa/`, verdetto dello strumento: fail, per la prova 003)

| Prova | Comando | Atteso | Esito |
| --- | --- | --- | --- |
| 001 | `bash conti_extra.sh` | 46,7 / 43,8 / 2,9 e 1,82 / 8,76, uguali in Python e awk | pass |
| 002 ([checkpoint 002](/tmp/rev5g/qa/exploration-002.json)) | `conti_extra.sh` con `o5-quota.txt` senza la riga delle corsie | errore, nessun numero | pass (uscita 1) |
| 003 ([checkpoint 003](/tmp/rev5g/qa/exploration-003.json)) | `conti_n4.py c64-f8-k256 --s 0.9452 --G 8 --bram 3` | r. 70: con O8 "1 su 4" e 3 BRAM O5 non aggiunge core | fail: 533 / 640 senza O5, 560 / 672 con O5 (rilievo 1) |

## Rilievi

### 1. BASSO: "In breve" dice che con O8 "1 su 4" e 3 BRAM O5 non aggiunge core; ne aggiunge il 5%

- Riga: `N4-MEMORIA.md` r. 70-71, testo nuovo di questo commit: "con O8 a "1 su 4" o "1 su 8" oggi non aggiunge core
  (con 3 BRAM per core nemmeno: O8 "1 su 8" arriva già al tetto, 560 / 672)".
- Prova: `risultati/o8-o5-conti.txt`, blocco 3 BRAM del 64 core (r. 119-126): "1 core su 4 con 2 URAM: ... core per
  FPGA 533 / 640"; nelle righe O5 dello stesso blocco "con O8 1 su 4 : 560 / 672" in tutti e sei i casi; Gemmini a 3
  BRAM uguale (533 / 640 contro 560 / 672). Prova 003 rifatta qui. Quindi con 3 BRAM e "1 su 4" O5 dà +27 / +32 core
  (+5%), non zero.
- Peso: basso. Con 3 BRAM il §3 sceglie N = 8 (dove O5 aggiunge davvero 0, r. 239), e il +5% è lo stesso ordine che il
  documento chiama "solo +5%" per 4 BRAM e "1 su 2"; la raccomandazione non cambia. Ma la frase, letta com'è, è
  sbagliata per un caso possibile (A1 che permette N = 4 e non N = 8, con 3 BRAM), e quel caso manca anche fra i "due
  casi" in cui O5 si riapre (r. 71-74 e 256-262).
- Correzione proposta: "con O8 a "1 su 4" (4 BRAM) o "1 su 8" (3 o 4 BRAM) non aggiunge core; con 3 BRAM e "1 su 4"
  aggiunge il 5% (533 / 640 → 560 / 672)".
- Etichetta gstack: INFORMATIONAL, confidenza 9/10 (docs).

Nessun altro rilievo provato.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.

Pre-Landing Review: 1 issue (0 critical, 1 informational).
`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:70 — con 3 BRAM e O8 "1 su 4" O5 aggiunge il 5%, il testo dice 0`
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
EDGE-CASE AUDIT (inline): NO FINDINGS (oltre al rilievo 1; `conti_extra.sh` si ferma con errore se manca una quota).
Codex: non installato; passata esterna non fatta. Revisore esterno separato: non fa parte di questo rapporto.
