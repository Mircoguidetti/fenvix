# 07. gstack review (full, --all-specialists) delle correzioni del giro 6 alla stima cocotb/UVM — 17/12/2026

- Skill: gstack `review` 1.111.7.0 (aggiornamento 1.112.1.0 disponibile e **non** fatto, come chiesto), "full review"
  con `--all-specialists`, letta per intero (`SKILL.md`, `sections/preamble.md`, `plan-completion.md`,
  `full-workflow.md`, `review-army.md`, `edge-case-audit.md`, `shared-code-reuse.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, l'inizio di `greptile-triage.md` per lo Step 2.5,
  le liste dei 9 specialisti in `specialists/`, e per lo Step 4 `qa/sections/exploratory.md` e
  `qa/sections/scope.md`). Modo non interattivo: a ogni domanda ho preso la raccomandazione, segnata **"deciso da
  Claude, da rivedere"**. Eccezioni, perché sono configurazioni persistenti o invii di dati fuori dalla macchina:
  domanda sulla telemetria **non** fatta (resta `off`), `cross_project_learnings` **non** cambiato (resta non
  impostato), flusso di aggiornamento **non** seguito.
- Bersaglio: diff `92aeb58..c3a61e8` sul ramo `claude/agenti`, solo il testo di `STIMA.md` (il rapporto 06 nello stesso
  commit è il rapporto del giro prima, non è bersaglio, ma l'ho usato come fonte dei conteggi). Letto anche lo stato
  finale di `STIMA.md` nelle parti toccate e in quelle collegate (righe 1-40, 100-140, 225-283).
  Base del diff: `92aeb58` invece del merge-base (deciso da Claude, da rivedere: è il diff chiesto).
- Domanda: le correzioni del giro 6 (riga di esito sbagliata sul giro 2, rimando "sotto" senza seguito, scenario
  "solo clock" fuori dall'intervallo del riassunto) sono giuste contro `risultato_velocita.txt` e i rapporti 01-06, e il
  documento resta coerente?
- Prove solo in `/tmp/g7/` (`prove.txt`). Nessun file del repo toccato tranne questo rapporto.

## Avvio e passi della skill

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.1.0` (non fatto), `BRANCH:
  claude/agenti`, `TELEMETRY: off`, `LEARNINGS: 0`, `SESSION_ID: 530-1797508817-1973f73b`.
- `gstack-review-log --start review` e `--start edge-case-audit`: fatti. **Chiusura con `--finish`: non fatta.** La
  scrittura del registro è stata bloccata dal controllo automatico dei permessi della sessione, perché il record
  segnava i 10 specialisti come `"dispatched": true` mentre li ho fatti io in sequenza, senza agenti. Non ho riprovato
  in un altro modo; i due token restano aperti. Il risultato vero è in questo rapporto.
- `gstack-contributor-mode detect`: `off` (nessuna PR). `gstack-approval-classes`: non controllabile (base non su
  `origin`, `APPROVAL_SOURCE_UNAVAILABLE`). Greptile (Step 2.5): `REVIEW_BOTS: skip (gh not logged in)`, nessuna PR.
- `gstack-review-precision select --diff-base 92aeb58 --all-specialists`: `REVIEW_MODE: multi-agent`, 134 righe,
  "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting." Non ho lo strumento per lanciare agenti: **ho fatto io ogni
  specialista, uno dopo l'altro** (sotto). Edge-case audit: fatto da me, nel filo principale (stesso motivo).
- `gstack-gate-diff 92aeb58`: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. `gstack-banned-terms`: none.
  `gstack-diff-scope`: solo `SCOPE_DOCS=true`. Statistiche specialisti: 3 revisioni. Ricerca di segreti nel diff:
  niente (l'unica riga trovata è la frase del rapporto 05 citata nel 06 "(chiavi, token, password, chiavi private):
  niente").
- Voce esterna (Step 4.8): `CODEX_MODE: not_installed`. Per la regola del CLAUDE.md il revisore esterno (un'altra
  istanza di Claude) lo lancia chi mi ha chiamato, a parte.
- Scope (Step 1.5): nessun piano legato al ramo; intento dal commit ("correzioni del giro 6 (riepilogo dei giri)") e
  dal rapporto 06. PR type: docs-only. QA esplorativa (Step 4.7): non applicabile, il diff è solo testo (nessun
  comportamento); le "prove" sono i conti qui sotto. Scope Check: CLEAN (diff letto per intero, 1 file di bersaglio,
  2 blocchi). Undeclared behavior changes: none (la cronologia stessa dice che cambia "una mezza riga del riassunto").

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove** (`/tmp/g7/prove.txt`, conti fatti in due modi: Python e awk):
  - **Scenario "solo clock" nel riassunto (STIMA:26).** `risultato_velocita.txt` riga "solo clock N= 1: 2.77 / 2.64 /
    2.22": min 2,22, max 2,77 (Python e awk uguali) → "2,2-2,8×", come scritto. È anche la riga della tabella
    (STIMA:123). Lo scenario è davvero fuori dall'intervallo cocotb "1,25-2,3×" (righe cocotb attive N=1, viaggi
    0-10 µs: min 1,25, max 2,28, rifatto). **Giusta.**
  - **Riga di esito (STIMA:263-265).** "giri 3, 4, 5 e 6 puliti sia per gstack sia per il revisore esterno": rapporti
    03:156, 04:127, 05:106, 06:112 dicono "PULITO"; i revisori esterni 3-6 sono "PULITO" nella cronologia (STIMA:249,
    255, 259, 268). "giro 2 pulito per il revisore esterno, non per gstack (1 alto)": rapporto 02:209 "NON PULITO
    (1 ALTO)", cronologia STIMA:245 "Revisore esterno giro 2: PULITO". Giro 1 non nominato: era non pulito per tutti e
    due (01:409, STIMA:237), quindi giusto lasciarlo fuori. **Giusta.**
  - **Conteggio del giro 6 "0/0/2/3".** Rapporto 06:109 "0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO" + revisore come lo riporta
    STIMA:268 (0/0/1/2) = 0/0/2/3 (rifatto). Gli altri cinque conteggi non sono cambiati e il rapporto 06 li aveva già
    controllati contro 01-05. **Giusto.**
  - **Rimando "sotto".** La frase "La rilettura dei tre bassi del giro 5: sotto." è tolta; nella sezione Revisione
    l'unico "sotto" rimasto è quello che cita il rilievo (STIMA:268). **Giusta.**
  - **Frase del giro 5 (STIMA:261-262)** "nel riassunto cocotb passa da 1,3-2,3× a 1,25-2,3× (il minimo della tabella con
    viaggio 10 µs), la tabella non cambia": il diff `b2cb6b6..92aeb58` toglie "1,3-2,3× con cocotb" e mette
    "1,25-2,3×"; 1,25 è STIMA:120 a 10 µs. **Giusta** (è la correzione del rilievo 2 del rapporto 06).
  - **Riga del giro 6 (STIMA:266-270)** contro il rapporto 06: "PULITO, 1 medio, 1 basso" e i due temi (riga di esito,
    "nessun numero cambia") tornano con 06:83-106. "Corretti tutti: sono frasi di questa cronologia e una mezza riga del
    riassunto" torna col diff (2 blocchi: STIMA:26 e STIMA:261-270).
  - **Altri punti del documento:** nessun altro posto dice ancora "1,3-2,3", "5 giri" o un esito vecchio (`grep` su
    STIMA e su `docs/`; `MAPPA-REPO.md` non nomina questo lavoro).
- **NON verificato:** i testi dei revisori esterni dei giri 1-6 (non sono nel repo): i loro conteggi ed esiti li ho presi
  dalla cronologia di STIMA, non da una fonte indipendente.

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
| maintainability (consiglio) | NO FINDINGS: nessuna frase rimasta vecchia dopo le correzioni (cercato "1,3-", "sotto", "5 giri") |
| simplification (consiglio) | NO FINDINGS |
| cross-cutting | NO FINDINGS: riassunto, tabella, cronologia e rapporti 01-06 coerenti fra loro |

EDGE-CASE AUDIT (inline): NO FINDINGS. Cercati e non trovati: "2,2-2,8" arrotondato male (no: 2,22 e 2,77); un altro
scenario "a ogni ciclo" della tabella fuori dagli intervalli del riassunto e non detto (no: restano fuori solo le righe
"ogni 10 cicli" e "runtime in C", che non sono "a ogni ciclo con banco"); un giro detto pulito che non lo era (no);
conteggio del giro 6 diverso dalla somma (no); rimandi senza seguito (no).

Note che **non** sono rilievi (nessun errore provato, solo lettura):
- La voce "Giro 6" viene dopo la riga "Esito" (STIMA:263-270), mentre prima l'esito era l'ultima voce. Si legge lo stesso.
- Nel conteggio "gstack + revisore" il medio del giro 6 è contato due volte (gstack e revisore hanno trovato lo
  stesso): è la regola della somma scritta nella riga stessa, usata in tutti i giri; i rilievi diversi sono 1 medio e
  3 bassi.
- "2 bassi (lo stesso rimando "sotto" ...)": "lo stesso" vuol dire "nella stessa riga di esito", non "trovato anche da
  gstack" (il rapporto 06 non lo ha trovato). Frase un po' ambigua, non sbagliata.

## Rilievi (voto, prova)

Nessun rilievo provato: 0 CRITICI, 0 ALTI, 0 MEDI, 0 BASSI.

## Riepilogo

Pre-Landing Review: No issues found. Nella scala del progetto: 0 CRITICI, 0 ALTI, 0 MEDI, 0 BASSI. Gate edits: none
detected (0 listed, 0 read; patterns: RH-1, RH-3, RH-4, RH-12, RH-13, RH-14, RH-15, RH-16; unlisted idioms: none).
Precision gate non richiesto (0 CRITICAL). Voce esterna della skill: non disponibile (Codex non installato). Registro
gstack (`--finish`): non scritto, vedi sopra. Esito della skill: **PULITO** per la regola del CLAUDE.md.

Le tre correzioni del giro 6 sono giuste: l'esito ora dice giri 3-6 puliti per tutti e due e giro 2 pulito solo per il
revisore esterno (come 02:209 e STIMA:245); il conteggio del giro 6 0/0/2/3 è la somma di 06 e del revisore; il
rimando "sotto" è tolto; lo scenario "solo clock" 2,2-2,8× è giusto (2,22-2,77) e sta davvero fuori da 1,25-2,3×.
