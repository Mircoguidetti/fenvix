# 06. gstack review (full, --all-specialists) delle correzioni del giro 5 alla stima cocotb/UVM — 17/12/2026

- Skill: gstack `review` 1.111.7.0 (aggiornamento 1.112.1.0 disponibile e **non** fatto, come chiesto), "full review"
  con `--all-specialists`, letta per intero (`SKILL.md`, `sections/preamble.md`, `plan-completion.md`,
  `full-workflow.md`, `review-army.md`, `edge-case-audit.md`, `shared-code-reuse.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, e per lo Step 4 `qa/sections/exploratory.md` e
  `qa/sections/scope.md`). Modo non interattivo: a ogni domanda ho preso la raccomandazione, segnata **"deciso da
  Claude, da rivedere"**. Eccezioni, perché sono configurazioni persistenti o invii di dati fuori dalla macchina:
  domanda sulla telemetria **non** fatta (resta `off`), `cross_project_learnings` **non** cambiato (resta non
  impostato), flusso di aggiornamento **non** seguito.
- Bersaglio: diff `b2cb6b6..92aeb58` sul ramo `claude/agenti`, solo il testo di `STIMA.md` (il rapporto 05 nello stesso
  commit è il rapporto del giro prima, non è bersaglio, ma l'ho usato come fonte dei conteggi). Letto anche lo stato
  finale di `STIMA.md` nelle parti toccate e in quelle collegate (righe 1-30, 58-66, 85-98, 108-140, 225-275).
  Base del diff: `b2cb6b6` invece del merge-base (deciso da Claude, da rivedere: è il diff chiesto).
- Domanda: le correzioni dei tre bassi del giro 5 (uno del rapporto 05, due del revisore esterno) sono giuste contro
  `risultato_velocita.txt`, `PIANO-v3.md` e `fase2/NUMERI.md`, e il riepilogo dei giri torna con i rapporti 01-05?
- Prove solo in `/tmp/g6/` (`prove.txt`). Nessun file del repo toccato tranne questo rapporto.

## Avvio e passi della skill

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.1.0` (non fatto), `BRANCH:
  claude/agenti`, `TELEMETRY: off`, `LEARNINGS: 0`, `SESSION_ID: 530-1797508618-e4cee263`.
- `gstack-review-log --start review` e `--start edge-case-audit`: fatti (chiusi alla fine con `--finish`).
  `gstack-contributor-mode detect`: `off` (nessuna PR). `gstack-approval-classes`: non controllabile (base non su
  `origin`, `APPROVAL_SOURCE_UNAVAILABLE`). Greptile (Step 2.5): nessuna PR, niente da leggere.
- `gstack-review-precision select --diff-base b2cb6b6 --all-specialists`: `REVIEW_MODE: multi-agent`, 127 righe,
  "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting." Non ho lo strumento per lanciare agenti: **ho fatto io ogni
  specialista, uno dopo l'altro** (sotto). Edge-case audit: fatto da me, nel filo principale (stesso motivo).
- `gstack-gate-diff b2cb6b6`: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. `gstack-banned-terms`: none.
  Statistiche specialisti: 2 revisioni. Ricerca di segreti nel diff: niente (l'unica riga trovata è la frase del
  rapporto 05 "(chiavi, token, password, chiavi private): niente").
- Voce esterna (Step 4.8): `CODEX_MODE: not_installed`. Per la regola del CLAUDE.md il revisore esterno (un'altra
  istanza di Claude) lo lancia chi mi ha chiamato, a parte.
- Scope (Step 1.5): nessun piano legato al ramo; intento dal commit ("correzioni di testo del giro 5") e dal rapporto
  05. PR type: docs-only. QA esplorativa (Step 4.7): non applicabile, il diff è solo testo (nessun comportamento);
  le "prove" sono i conti qui sotto. Scope Check: CLEAN (diff letto per intero, 1 file di bersaglio, 4 blocchi).
  Undeclared behavior changes: un numero del riassunto cambia (1,3 → 1,25) mentre il testo dice "nessun numero
  cambia" (rilievo 2).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove** (`/tmp/g6/prove.txt`, conti fatti in due modi: Python e awk):
  - **Intervalli di velocità del riassunto (STIMA:24-26), rilievo del revisore esterno.** Su `risultato_velocita.txt`,
    righe cocotb "attivo a ogni ciclo" (banco 20, 114, 200 µs, N=1), viaggi 0/2/10 µs: min 1,25, max 2,28 (Python e
    awk uguali) → "1,25-2,3×". Con il criterio vecchio (solo viaggio 0) il minimo era 1,30: da qui il vecchio "1,3".
    coreblocks (banco attivo, N=1): 1,48 / 1,46 / 1,39 → "1,4-1,5×". UVM (s=20% e 50%): min 1,40, max 2,14 →
    "1,4-2,1×". Ogni 100 cicli, tutte le righe: 2,89-3,00 → "2,9-3,0×". Ora tutti gli intervalli sono presi su viaggi
    0-10 µs, come dice la frase nuova. **Giusta.** La riga "solo clock" (2,77) resta fuori come prima: è etichettata
    "pessimista" e non è "attivo"; non cambiata da questo diff.
  - **35,96 µs (STIMA:113), rilievo del revisore esterno.** `PIANO-v3.md:57` "ogni ciclo RTL ha 35,96 µs";
    `fase2/NUMERI.md:32` "f × (35,96 µs − t_x)"; `grep` su `PIANO-v4.md`: nessun 35,96. 107,87/3 = 35,957 → 35,96;
    `velocita.py:18` usa 1e6/27800 = 35,971 → 35,97. **Giusta.**
  - **STIMA:90, rilievo 1 del rapporto 05.** Ora "che nominano emulazione o prototipi", come la tabella (STIMA:85) e il
    riassunto. `grep "FPGA" | grep -iE "prototip|emulaz"`: resta solo STIMA:94 "Olix nomina prototipi su FPGA", che
    parla di Olix (vero per Olix) e nomina subito Ventana "prototyping platforms"; e la cronologia (STIMA:259), che
    cita il rilievo. **Giusta.**
  - **Conteggi per giro (STIMA:263)** contro i rapporti 01-05 e i revisori esterni come li riporta la cronologia:
    giro 1: rapporto 01:409 "CRITICO 0, ALTO 4, MEDIO 5, BASSO 5" + revisore 0/1/3/2 = 0/5/8/7; giro 2: rapporto
    02:207 "0 CRITICI, 1 ALTO, 4 MEDI, 7 [BASSI]" + revisore 0/0/2/1 = 0/1/6/8; giro 3: rapporto 03:153 0/0/0/2 +
    revisore 0/0/1/2 = 0/0/1/4; giro 4: rapporto 04:124 0/0/0/2 + revisore 0/0/0/1 = 0/0/0/3; giro 5: rapporto
    05:103 0/0/0/1 + revisore 0/0/0/2 = 0/0/0/3. **Tutti i conteggi tornano.** Ma la frase "puliti" accanto no
    (rilievo 1).
- **NON verificato:** i testi dei revisori esterni dei giri 1-5 (non sono nel repo): i loro conteggi li ho presi dalla
  cronologia di STIMA (righe 237-261), non da una fonte indipendente.

## Specialisti (fatti da me in sequenza, nessun agente)

| Specialista | Esito |
| --- | --- |
| security | NO FINDINGS: solo testo, nessun segreto |
| data-migration | NO FINDINGS: nessun dato o colonna cambiati |
| api-contract | NO FINDINGS: nessun programma cambiato |
| design | NO FINDINGS: nessuna interfaccia grafica |
| performance | NO FINDINGS: solo testo |
| state-machines | NO FINDINGS: nessuno stato |
| testing | NO FINDINGS: nessun programma; i numeri nuovi sono rifatti in due modi sopra |
| maintainability (consiglio) | NO FINDINGS |
| simplification (consiglio) | NO FINDINGS |
| cross-cutting | rilievi 1 e 2 (riepilogo dei giri contro i rapporti; "nessun numero cambia" contro il diff) |

EDGE-CASE AUDIT (inline): due casi trovati, sono i rilievi 1 e 2. Cercati e non trovati: un intervallo del punto 4 preso
ancora su un solo viaggio (no: tutti e quattro su 0-10 µs); 35,96 in PIANO-v4 (no); altre righe con "prototipi su
FPGA" riferite alle 14 aziende (no); conteggi per giro diversi dai rapporti (no); arrotondamento di 1,25 (lasciato con
due cifre: 1,25 a una cifra sarebbe ambiguo fra 1,2 e 1,3, scelta difendibile, non un errore).

## Rilievi (voto, prova)

1. **MEDIO — l'esito dice "giri 2, 3, 4 e 5 puliti sia per gstack sia per il revisore esterno", ma il giro 2 di gstack
   NON era pulito.**
   - Prova: STIMA:262 "giri 2, 3, 4 e 5 puliti sia per gstack sia per il revisore esterno". Rapporto
     `02-review-correzioni.md:209` "Esito: **NON PULITO** (1 ALTO)"; la cronologia stessa, STIMA:241, "Giro 2: gstack
     `review` completa ... NON PULITO, 0 critici, 1 alto"; e il conteggio nella stessa riga 263 dà "giro 2 0/1/6/8"
     (1 alto). La frase si contraddice con i dati accanto. È la riga che il CLAUDE.md chiede in ogni risultato ("numero
     di giri, rilievi per voto in ogni giro, esito dell'ultimo giro"): dichiara pulito un giro che non lo era. L'esito
     dell'ultimo giro non cambia (il giro 5 è pulito per tutti e due), per questo non è ALTO.
   - **Correzione:** "giri 3, 4 e 5 puliti sia per gstack sia per il revisore esterno; giro 2 pulito per il revisore
     esterno, non per gstack (1 alto)".
2. **BASSO — la cronologia dice "nessun numero cambia", ma il riassunto cambia 1,3 in 1,25.**
   - Prova: `git diff b2cb6b6..92aeb58 -- STIMA.md`: riga tolta "1,3-2,3× con cocotb", riga messa "1,25-2,3× con
     cocotb" (STIMA:25); STIMA:261 "Corretti tutti e tre nel testo, nessun numero cambia". Il numero nuovo è giusto
     (è il minimo della tabella, STIMA:120 "1,30 / 1,29 / 1,25"), quindi nessun dato della tabella cambia; ma un numero
     del riassunto sì, e chi legge la cronologia non lo sa.
   - **Correzione:** "Corretti tutti e tre nel testo; nella tabella nessun numero cambia, nel riassunto il minimo di
     cocotb passa da 1,3 a 1,25 (viaggio 10 µs)".

## Riepilogo

Pre-Landing Review: 2 issues (0 critical, 2 informational). Nella scala del progetto: 0 CRITICI, 0 ALTI, 1 MEDIO,
1 BASSO. Gate edits: none detected (0 listed, 0 read; patterns: RH-1, RH-3, RH-4, RH-12, RH-13, RH-14, RH-15, RH-16;
unlisted idioms: none). Precision gate non richiesto (0 CRITICAL). Voce esterna della skill: non disponibile (Codex
non installato). Esito della skill: **PULITO** per la regola del CLAUDE.md (zero critici o alti provati); il medio e il
basso sono da correggere (sono due frasi della cronologia) e la correzione va riletta da un revisore nuovo.

Le tre correzioni del giro 5 sono giuste: intervalli di velocità ora tutti su viaggi 0-10 µs (1,25-2,3 / 1,4-1,5 /
1,4-2,1 / 2,9-3,0, rifatti in Python e awk); 35,96 µs è in PIANO-v3:57 e NUMERI:32, non in PIANO-v4; STIMA:90 dice
"emulazione o prototipi". I conteggi per giro tornano con i rapporti 01-05; sbagliata solo la frase "giri 2-5 puliti"
(rilievo 1) e "nessun numero cambia" (rilievo 2).
