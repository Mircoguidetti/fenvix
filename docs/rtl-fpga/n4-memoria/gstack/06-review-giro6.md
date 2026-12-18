# Giro 6: gstack `review` (full review, `--all-specialists`) sul commit 01cea1e

Data: 18/12/2026, revisione 11:24-11:30 UTC circa. Revisore: un'istanza di Claude diversa da chi ha scritto il documento.
Nessun file del repo è stato modificato, a parte questo rapporto. Nessun commit, nessun push.

**Cosa ho rivisto:** `git diff 2f360b7 01cea1e -- docs/rtl-fpga/n4-memoria/N4-MEMORIA.md`: le frasi su O5 (programma
condiviso) in "In breve" punto 3, in §4 (paragrafo sotto la tabella del guadagno e "Perché la raccomandazione è No per
ora"), più la riga 4 cambiata e la riga 5 nuova della tabella dei giri. Non ho letto i file in
`docs/rtl-fpga/n4-memoria/gstack/` (come chiesto).

## Esito: PULITO

0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO.

## Rilievi

**B1 (BASSO) - Riga 234: un intervallo è ancora scritto "x / y".** Il commit dice "intervalli scritti da x a y" e
corregge tre punti (righe 65, 239, 258-259 di prima), ma nella tabella del guadagno di §4 resta
`| Gemmini, PE (s 23,9-38,5%) | 32 | 80 → 50-61 (-23% / -37%) | 288-304 / 346-365 | ...`. Qui "-23% / -37%" è un
intervallo (s 23,9% → 61 URAM, -23,2%; s 38,5% → 50 URAM, -37,3%, righe "O5, s 0.2391, G 32" e "O5, s 0.3851, G 32" di
`o8-o5-conti.txt`), e nella stessa riga, colonna accanto, la "/" vuol dire prudente / tetto (288-304 / 346-365). È
lo stesso tipo del BASSO del giro 5. Prova:
`grep -n -E '[-+][0-9]+% / [-+][0-9]+%' docs/rtl-fpga/n4-memoria/N4-MEMORIA.md` → riga 177 (`+58% / +57%`, giusta:
prudente / tetto), riga 234 (`-23% / -37%`, intervallo), riga 331 (citazione nella tabella dei giri). Correzione:
"(da -23% a -37%)".

**B2 (BASSO) - Riga 331: la tabella rimanda a un "giro 6, sotto" che non c'è.** La riga 5 dice "correzioni dalle
11:23 (rilette dal giro 6, sotto)", ma nel documento del commit 01cea1e non c'è una riga del giro 6. Prova:
`grep -c '^| 6 |' docs/rtl-fpga/n4-memoria/N4-MEMORIA.md` → `0`. Si sistema aggiungendo la riga del giro 6 quando
il giro è finito. È lo stesso tipo del BASSO del giro 3 ("orari promessi nella tabella e non scritti").

## Controllo dei numeri (tutti tornano)

Fonti: `lab/rtl-fpga/n4-memoria/risultati/o8-o5-conti.txt` (Python) e `o8-o5-conti-awk.txt` (awk), sezioni con 4, 3 e
2 BRAM per core; valori "prudente / tetto". Percentuali rifatte con `python3`.

| Frase del diff | Dato nei file (stesso in tutti e due) | Calcolo | Esito |
| --- | --- | --- | --- |
| "1 su 4" o "1 su 8" con 4 BRAM: O5 non aggiunge core | 4 BRAM: O8 "1 su 4" 420/504, "1 su 8" 420/504; con O5 in tutti i casi 420/504 (64 core e Gemmini) | +0% | giusto |
| 3 BRAM, "1 su 4": da 533 / 640 a 560 / 672, +5% | 3 BRAM: O8 "1 su 4" 533/640 (64 core e Gemmini); con O5 "1 su 4" 560/672 in tutti i 9 casi (6 del 64 core, 3 di Gemmini) | 560/533 = +5,07%; 672/640 = +5,00% | giusto |
| 3 BRAM, "1 su 8" già al tetto 560 / 672, O5 aggiunge 0 | 3 BRAM: tetto 560/672; O8 "1 su 8" 560/672; con O5 560/672 | +0% | giusto |
| "1 su 8" ci arriva senza O5 (riga 260-261) | come sopra | 560/672 = 560/672 | giusto |
| O5 da solo: 316-370 invece di 266, da +19% a +39% | "con O8 oggi" 316 ... 370 (64 core) | 316/266 = +18,8%; 370/266 = +39,1% | giusto |
| Gemmini 288-309, da +8% a +16% | "con O8 oggi" 288, 304, 309 | 288/266 = +8,3%; 309/266 = +16,2% | giusto |
| 2 BRAM, "1 su 8": da 640 / 768 a 785-840 / 942-1.008, da +23% a +31% | O8 "1 su 8" 640/768; con O5 785/942 (Gemmini G 32 s 0,2391), gli altri 840/1008 | 785/640 = 942/768 = +22,7%; 840/640 = 1008/768 = +31,25% | giusto |
| da +19% a +39% contro +57-58% (riga 254) | O8 da solo 420/504 su 266/320 | +57,9% e +57,5% | giusto |

Le frasi dicono "aggiunge il 5%" senza dire il chip: vale per tutti e due (Gemmini a 3 BRAM ha gli stessi 533/640 e
560/672). Ho anche **rifatto i due file** con i comandi di `esegui.sh` passo 6 (righe 51-60) in una cartella temporanea
mia: `diff` con i file salvati, tolte le righe di commento, è vuoto per tutti e due. Cartella temporanea poi cancellata.

## Coerenza con il resto del documento

- "In breve" punto 3 e §4 dicono la stessa cosa sul caso 3 BRAM (righe 70-71, 240, 260-261).
- Riga 189 ("con 3 BRAM 533 / 640 e 560 / 672") e riga 198 ("con 3 BRAM N = 8 dà 560 / 672 contro 533 / 640") tornano
  con il nuovo +5%.
- I casi in cui O5 "si riapre" (2 BRAM o meno; piano B "1 su 2") non cambiano: con 3 BRAM e "1 su 4" il guadagno è
  il 5%, e la stessa cifra si ha con O8 "1 su 8" senza O5, quindi la raccomandazione "No per ora" resta coerente.
- Nessun altro punto del documento dice ancora "nemmeno" per il caso 3 BRAM (`grep -n nemmeno` → solo riga 331, la tabella dei giri che cita il vecchio testo).

## Orari della tabella (tutti tornano)

| Riga | Testo | Prova | Esito |
| --- | --- | --- | --- |
| Giro 4 | "correzioni fino alle 11:18" | commit 2f360b7 alle 11:18:05 UTC (`git log --format='%h %ci'`) | giusto |
| Giro 5 | "revisione 11:18-11:23" | inizio: log di gstack `started_at` 11:18:46 (review) e 11:18:46 (edge-case-audit); fine: ora dei due rapporti del giro 5, 11:22:48 e 11:23:01 (`ls --time-style=full-iso`) | giusto |
| Giro 5 | "correzioni dalle 11:23" | `N4-MEMORIA.md` modificato alle 11:23:40, commit 01cea1e alle 11:23:43 | giusto |

I commit sono in UTC (`+0000`). Non ho controllato i conteggi dei rilievi del giro 5 scritti nella riga 5 (1 BASSO
gstack, 2 BASSO e 2 aperti del revisore esterno), perché sono nei file di `gstack/` che non dovevo leggere. Ho
controllato solo che le correzioni scritte nella colonna "Correzioni" ("caso 3 BRAM '1 su 4' (+5%) in 'In breve' e
§4; intervalli scritti 'da +x% a +y%'") ci siano nel diff: ci sono, a parte l'intervallo di riga 234 (B1).

## Come ho eseguito la skill gstack `review`

Skill: `~/.claude/skills/gstack/review/SKILL.md`, modalità "full review" con `--all-specialists`, letta con
`sections/preamble.md`, `sections/full-workflow.md`, `sections/review-army.md`, `sections/edge-case-audit.md`,
`sections/plan-completion.md` (inizio) e `qa/sections/scope.md`.

- **Start:** `gstack-skill-start` (SKILL_START_PROTO 1, SESSION_KIND interactive). `gstack-review-log --start review`
  e `--start edge-case-audit` eseguiti. Base del diff: `2f360b7` (il commit prima di quello da rivedere).
- **Selezione:** `gstack-review-precision select --all-specialists`: PR_TYPE docs-only, DIFF_LINES 227 (il conto
  include i due file di `gstack/` del commit, che non ho letto), "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting". **Specialisti fatti in linea da me:** non posso lanciare sotto-agenti (questa istanza non ha lo
  strumento Agent). Esito per specialista: security (nessun segreto né codice nel diff: `grep -iE
  'key|token|secret|password'` sulle righe aggiunte → niente), data-migration, api-contract, performance,
  state-machines, design: non si applicano (solo testo); testing: i numeri sono stati rifatti con i due programmi
  (smoke, sopra); maintainability e simplification: nessun rilievo (le righe 240 e 260 sono più lunghe delle altre, è
  solo stile, scartato); cross-cutting (ricerca dello stesso errore nel resto del file): ha trovato B1.
- **Gate scan:** `gstack-gate-diff 2f360b7` → `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. Gate edits:
  none detected (0 listed, 0 read).
- **Altri controlli:** `gstack-banned-terms` → nessuna lista; prior learnings → nessuno; `TODOS.md` assente;
  `gstack-approval-classes` non eseguibile (vuole `origin/<base>`, base locale): saltato, non serve a un diff di
  solo testo.
- **Edge-case audit:** fatto in linea (niente sotto-agenti): casi limite dei numeri (arrotondamento del 5%: 5,07% e
  5,00%; vale per tutti e due i chip; vale per tutti i valori di s e G). Nessun rilievo in più oltre a B1 e B2.
- **Codex:** non installato (`command -v codex` → niente): CODEX_MODE not_installed, revisione esterna di Codex non
  fatta (il revisore esterno di questo giro è un'altra istanza di Claude, lanciata da chi ha chiesto il giro).
- **Saltati e perché:** domanda sulla telemetria e su cross-project learnings (cambi di configurazione, vietati dal
  compito); Step 3.4 (versione e coda, non c'è una PR); Step 2.5 (commenti di bot su PR: non c'è una PR); Step 5
  Fix-First (il compito vieta di modificare il documento: i rilievi restano aperti per chi l'ha scritto).
- **Punti di approvazione:** nessuna domanda posta; dove la skill chiede (Fix-First), "deciso dal revisore": i due
  BASSO restano aperti e si correggono dall'autore.

Pre-Landing Review: 2 issues (0 critical, 2 informational)
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:234 - intervallo "-23% / -37%" scritto con la "/" di prudente / tetto (B1)
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:331 - rimando a una riga del giro 6 che non c'è (B2)

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
