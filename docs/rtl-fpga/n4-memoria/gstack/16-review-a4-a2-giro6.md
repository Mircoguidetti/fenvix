# Revisione gstack, giro 6: correzioni del giro 5 su A4 e A2 (N4), 18/12/2026

Skill: gstack `review` completa, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md`
e i file che richiama: `sections/preamble.md`, `sections/full-workflow.md`, `sections/plan-completion.md`,
`sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `checklist.md`,
`references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`).
Revisore: un'istanza di Claude lanciata come revisore gstack. Non è il revisore esterno (sottoskill non usata, come
chiesto).

Da rivedere: commit `69b65b8` (`git diff 68ac0b6..69b65b8`), che corregge i rilievi del giro 5
(`gstack/15-review-a4-a2-giro5.md` e `gstack/revisore-esterno-a4-a2-giro5.md`). Domande: ogni rilievo è corretto bene?
Le correzioni hanno messo errori? `N4-MEMORIA.md` ("In breve") e `RISULTATI-A4-A2.md` (A2) sono coerenti? In
particolare: (1) la variante 4 può stare in NO_CHANGE con letture e scritture in cicli del BRAM diversi, e 737 / 2 =
368 MHz è il tetto giusto per il grado -2? (2) 640 / 768 con O8 "1 su 8" e 2 BRAM è giusto con le formule di
`conti_a2.sh` e `conti_n4.py`?

Non ho modificato file del repo: ho scritto solo questo file. Gli script li ho rilanciati in una copia
(`/tmp/rev6-gstack/n4`).

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 1.** In termini gstack: `Pre-Landing Review: 1 issue (0 critical,
1 informational)`.

I tre rilievi del giro 5 (MEDIO 1 esterno, BASSO 1 e BASSO 2 di tutti e due) sono corretti bene e i numeri nuovi
tornano: 368 MHz (DS923 tab. 33 riletta: 737 MHz in WRITE_FIRST / NO_CHANGE per il grado -2 a 0,85 V) e 640 / 768
(rifatto con `conti_n4.py --bram 2`). Resta 1 BASSO: la sezione in cima di `N4-MEMORIA.md` non dice da dove viene il
tetto di frequenza che "In breve" punto 2 ora dà (368 MHz).

## Passi della skill e cosa ho fatto

| Passo della skill | Cosa ho fatto |
| --- | --- |
| Preamble | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`. Il blocco di consenso per la telemetria chiede `AskUserQuestion`, che qui non c'è (sono un revisore lanciato da un'altra istanza): non chiesto, rinviato (la skill dice che resta per la prossima corsa). |
| Step 0-1 (base e diff) | Base = `68ac0b6` (il commit da rivedere è uno solo; non c'è PR). `gstack-review-log --start review` e `--start edge-case-audit` eseguiti. Diff: 4 file, 313 righe, tutti Markdown in `docs/`. `git status` pulito, nessun file non tracciato. |
| Step 1.5 (scopo e piano) | Nessun piano legato al ramo (nessuna PR). Fonte dell'intento: messaggio del commit e rapporti del giro 5. Scope Check sotto. |
| Step 2 (checklist) | `gstack-review-precision select --all-specialists`: `PR_TYPE: docs-only`, checklist attiva = gate-integrity, approval-classes, shell-injection, forced-critical-sideways, completeness-gaps, distribution-ci, repo-conventions. Le altre categorie: non applicabili (docs-only). |
| Step 2.5 (commenti dei bot) | Nessuna PR, nessun commento. |
| Step 3.5 (scansioni) | `gstack-gate-diff 68ac0b6`: `GATE_SUMMARY: listed=0 eligible=0`. `gstack-banned-terms`: nessuna lista. `gstack-approval-classes`: non controllabile (nessun `origin`; `APPROVAL_SOURCE_UNAVAILABLE`), e il diff non tocca dati. Slop scan: non c'è `bun run slop:diff` per questo repo. |
| Step 3.6 (contesto) | Learnings: nessuno. Aside: `NEEDS_ASIDE`; ricerca fatta con WebFetch (DS923). |
| Step 4 (passata critica) | Fatta, con i controlli 1-8 sotto. QA esplorativa (Step 4.7): non c'è un programma da far girare; le "prove" sono i conti rilanciati in copia (controlli 5-6). |
| Step 4.5 (specialisti) | La selezione dice `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting.` In questa istanza non c'è lo strumento Agent: non posso lanciare sottoagenti. Ho applicato le 10 liste io, in sequenza (tabella sotto). È una copertura ridotta rispetto a 10 letture indipendenti: lo scrivo qui. |
| Step 4.8 (casi limite) | Codex: `CODEX_MODE: not_installed`. Audit dei casi limite fatto in linea (sotto), non da un sottoagente (stesso motivo). |
| Step 5 (correzioni) | Revisione in sola lettura, come chiesto: nessuna correzione applicata. |
| Step 5.8 (registro) | `gstack-review-log --finish` con `completed:true`, `status:issues_found` (1 informativo). |

## Controlli (con comandi e risultati)

1. **Variante 4 in NO_CHANGE: sì, funziona.** Ogni copia del banco (2.048 × 18 in un RAMB36E2 a porta doppia, 2 porte
   × 2 cicli del BRAM = 4 accessi per ciclo del core) deve fare 2 letture (le 4 letture divise fra 2 copie) e le 2
   scritture (le copie sono uguali). Schema: ciclo 0 del BRAM, porte A e B leggono; ciclo 1, porta A scrive il dato
   della pipeline e porta B quello della rete. In nessun ciclo del BRAM c'è una lettura insieme a una scrittura, quindi
   READ_FIRST non serve; in NO_CHANGE l'uscita tiene il dato letto anche nel ciclo della scrittura. Le due scritture
   dello stesso ciclo vanno su registri diversi: `ISA.md` r. 124-125 ("Un invio e una scrittura della pipeline sullo
   stesso registro non possono essere in volo insieme (§2)") e r. 65 ("un registro ha al più un effetto in volo alla
   volta"), quindi nessuna collisione fra le due porte. La lettura del ciclo k vede le scritture del ciclo k-1 (fatte
   nel ciclo 1 del BRAM di k-1) e non quelle del ciclo k: è la regola di `ISA.md` r. 117-119 ("visibile dal ciclo
   t + L + h + 1"), come nei banchi sintetizzati. Quanto scritto in `RISULTATI-A4-A2.md` r. 111-114 è giusto.
2. **737 / 2 = 368 MHz è il tetto giusto per F2.** DS923 v1.19 (23/6/2021), tab. 33, letta con WebFetch dal link di
   Mouser: "FMAX_WF_NC Block RAM (WRITE_FIRST and NO_CHANGE modes) 825 737 645 585 MHz", "FMAX_RF Block RAM
   (READ_FIRST mode) 718 637 575 510 MHz", colonne -3 (0,90 V), -2 e -1 (0,85 V), -2 (0,72 V). La VU47P di F2 è
   `xcvu47p-fsvh2892-2-e` (HDK di AWS, citato in `RISULTATI-A4-A2.md` r. 110-111; controllato dal giro 4 e dal revisore
   esterno del giro 5): -2, 0,85 V → 737 MHz; 737 / 2 = 368,5, "al più 368" è per difetto. In più (non nel documento,
   non serve correggere): il clock a 737 MHz passa dalla rete dei clock globali, che per -2 a 0,85 V arriva a 775 MHz
   (DS923 tab. 37, "FMAX Maximum frequency of a global clock tree (BUFG) 891 775 667 725 MHz"): non è un tetto più
   basso. Il "318 MHz se il BRAM legge e scrive nello stesso ciclo suo" (`N4-MEMORIA.md` r. 69-70) è 637 / 2 = 318,5:
   giusto.
3. **Scrivere 368 è prudente nel modo giusto:** il documento dice "tetti del solo BRAM" (r. 115) e "STIMATO, non
   sintetizzata" (r. 114), e la tabella in cima mette la variante a doppia frequenza fra gli STIMATO (r. 14). I LUT
   dei multiplexer e il secondo clock non sono contati (lo diceva già il revisore esterno del giro 5 fra i punti
   aperti): resta scritto come stima.
4. **Coerenza fra i due documenti sulla frequenza:** `N4-MEMORIA.md` r. 69-70 e `RISULTATI-A4-A2.md` r. 111-114 e
   r. 128 dicono tutti 368 MHz (318 in READ_FIRST). `grep -rn "318 MHz\|al più a 318" docs/ --include=*.md` fuori da
   `gstack/`: resta solo `RISULTATI-A4-A2.md` r. 111 ("318 MHz in READ_FIRST", giusto) e la riga del giro 4 nella
   tabella "Revisione" (storia, giusta). Nessun 318 rimasto come tetto della variante 4.
5. **640 / 768 con "1 su 8" e 2 BRAM: giusto.** Copia in `/tmp/rev6-gstack/n4`, `python3 -I conti_n4.py
   risultati/c64-f8-k256 --bram 2` e lo stesso per `gemmini16-k80`: "1 core su 8 con 2 URAM: ... servono insieme al più
   10 (basta) ... core per FPGA 640 / 768" (64 core) e "servono insieme al più 14 (basta) ... 640 / 768" (Gemmini);
   tetto BRAM 840 / 1008. A mano: URAM per core 1 + 2/8 = 1,25; 800 / 1,25 = 640, 960 / 1,25 = 768; BRAM 1.680 / 2 =
   840, 2.016 / 2 = 1.008; LUT (formula di `conti_a2.sh`, 0 LUT in più per la variante 4) 1.303.640 × 800/960 / 545 =
   1.993 e 1.303.640 / 545 = 2.392. Minimo 640 / 768. Con "1 su 4" la stessa formula dà 533 / 640 (URAM 1,5 per
   core), il numero di `conti_a2.sh` (che usa solo "1 su 4", ed è scritto a r. 79-80). "Al posto" (memorie dove le
   mette il compilatore di oggi) non basta con "1 su 8", ma "In breve" punto 2 (r. 59-62) dice già che serve il cambio
   del compilatore che mette le memorie insieme, per ogni N.
6. **"O5 si riapre" (RISULTATI r. 127-128) è coerente col punto 3:** con 2 BRAM e "1 su 8" O5 dà 785-840 / 942-1.008
   (`o8-o5-conti.txt` r. 300: "con O8 1 su 8 : 785 / 942"; `conti_n4.py --bram 2 --s 0.9583 --G 2`: 840 / 1008).
7. **BASSO 1 del giro 5 (gstack):** "In breve" punto 3 ora dice "(con 4 BRAM per core) 316-370" (r. 73), e il punto 2
   subito sopra dice quando le 4 BRAM ci sono. La proposta del giro 5 chiedeva anche un rimando ad A2 in r. 28 e
   r. 261: non fatto, ma r. 33-34 (NON verificato) rimanda già ad A2 e r. 261 è condizionale ("con 4 BRAM per core"),
   quindi resta vera. Nessun rilievo.
8. **BASSO 2 del giro 5:** `RISULTATI-A4-A2.md` r. 12-13 ora ha l'HDK di AWS fra i RIPORTATO, con file e riga.
   Corretto. La riga 5 della tabella "Revisione" riporta bene esiti e correzioni dei due rapporti del giro 5
   (confrontati con `15-review-a4-a2-giro5.md` r. 15-22 e `revisore-esterno-a4-a2-giro5.md` r. 10).

## Specialisti (fatti in linea, senza sottoagenti)

| Specialista | Esito |
| --- | --- |
| security | Nessun rilievo: solo Markdown, nessun segreto (`git diff 68ac0b6..69b65b8 \| grep -iE "api[_-]?key\|token\|secret\|password"`: una sola riga, quella del rapporto del giro 5 che cita lo stesso comando). |
| data-migration | Non applicabile (nessuno schema o dato). |
| api-contract | Il "contratto" qui è `ISA.md`: le citazioni r. 123-125 sono giuste (controllo 1). Nessun rilievo. |
| design | Non applicabile (nessuna interfaccia). |
| performance | I tetti di frequenza: controlli 1-3. Nessun rilievo. |
| state-machines | Ordine letture / scritture nel ciclo del core contro la regola di visibilità di `ISA.md`: controllo 1. Nessun rilievo. |
| testing | I conti rilanciati in copia (controllo 5) danno gli stessi numeri. Nessun rilievo. |
| maintainability | BASSO 1 (sotto). |
| simplification | Nessun rilievo. |
| cross-cutting | BASSO 1 (stesso problema del BASSO 2 del giro 5, nell'altro documento). |

## Audit dei casi limite (in linea)

- Scritture sullo stesso registro nello stesso ciclo: escluse dall'ISA (controllo 1).
- Lettura dello stesso registro scritto nello stesso ciclo del core: l'ISA lo vieta ("leggere un registro che ha una
  scrittura in volo è un errore", `ISA.md` r. 60), e lo schema dà comunque il valore vecchio.
- Clock a 737 MHz: sotto i 775 MHz della rete dei clock (controllo 2).
- Nessun rilievo nuovo oltre al BASSO 1.

## Scope Check

```
Scope Check: CLEAN
Intent: correggere i rilievi del giro 5 (368 MHz, 640 / 768 con "1 su 8", "con 4 BRAM per core", HDK fra i RIPORTATO) e salvare i rapporti del giro 5
Plan: nessun piano legato (fonte: messaggio del commit 69b65b8 e rapporti del giro 5)
Delivered: le quattro correzioni in N4-MEMORIA.md e RISULTATI-A4-A2.md, riga 5 della tabella "Revisione", i due rapporti del giro 5
Plan items: 4 DONE, 0 PARTIAL, 0 NOT DONE
Diff read: full (4 file, 7 blocchi)
Undeclared behavior changes: none
```

## Rilievi (con prova)

### BASSO 1: la sezione in cima di `N4-MEMORIA.md` non copre il tetto di frequenza che "In breve" punto 2 ora dà (368 MHz)

Dove: `docs/rtl-fpga/n4-memoria/N4-MEMORIA.md` r. 69-70 ("con il core al più a 368 MHz sulla FPGA di F2 (318 MHz se il
BRAM legge e scrive nello stesso ciclo suo)") contro la sezione "Cosa ha verificato / cosa NON ha verificato",
r. 17-35.

Prova:
- `sed -n 17,35p docs/rtl-fpga/n4-memoria/N4-MEMORIA.md | grep -i "DS923\|HDK\|MHz\|frequenza\|F2"`: nessuna riga
  (exit 1). Fra i RIPORTATO ci sono solo le fonti di lr10; fra gli STIMATO non c'è la frequenza.
- Il numero è cambiato in questo commit (318 → 368, `git diff 68ac0b6..69b65b8`), ed è un numero nuovo fatto di una
  fonte (DS923, HDK di AWS) e di una stima (lo schema "prima le letture, poi le scritture", non sintetizzato).
  `CLAUDE.md`: "Quando un numero citato da un memo viene superato, la sua sezione in cima si aggiorna nello stesso
  commit". Il giro 5 ha chiesto la stessa cosa per `RISULTATI-A4-A2.md` (BASSO 2), ed è stata fatta solo lì.
- Il frammento era già senza fonte in cima dal giro 4 (318 MHz, commit `68ac0b6`): il problema non è nuovo, ma questo
  commit ha cambiato il numero senza aggiornare la sezione.

Perché solo BASSO: il paragrafo comincia con "(prova A2 del 18/12, `RISULTATI-A4-A2.md`)", e lì le fonti e l'etichetta
STIMATO ci sono (r. 12-14, r. 110-114). Chi legge trova la fonte con un passo in più. Nessun numero è sbagliato.

Correzione proposta: in `N4-MEMORIA.md` r. 28-30 (STIMATO) aggiungere "il tetto di frequenza della variante a doppia
frequenza (368 MHz su F2, non sintetizzata; fonti DS923 tab. 33 e HDK di AWS in `RISULTATI-A4-A2.md`)".

## Riepilogo nel formato gstack

```
Pre-Landing Review: 1 issue (0 critical, 1 informational)
[INFORMATIONAL] (8/10) docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:69 - 368 MHz in "In breve" senza fonte né etichetta nella sezione in cima (r. 17-35) (BASSO 1)
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
EDGE-CASE AUDIT (inline): NO FINDINGS
Codex: not installed; outside coverage unavailable (il revisore esterno è un passo a parte, non fatto qui come chiesto)
Specialisti: 10 selezionati, applicati in linea (strumento Agent non disponibile in questa istanza)
```
