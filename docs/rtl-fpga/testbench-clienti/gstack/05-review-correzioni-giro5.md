# 05. gstack review (full, --all-specialists) delle correzioni del giro 4 alla stima cocotb/UVM — 17/12/2026

- Skill: gstack `review` 1.111.7.0 (commit c2a5f2a; aggiornamento 1.112.1.0 disponibile e **non** fatto, come chiesto),
  "full review" con `--all-specialists`, letta per intero (`SKILL.md`, `sections/preamble.md`, `plan-completion.md`,
  `full-workflow.md`, `review-army.md`, `edge-case-audit.md`, `shared-code-reuse.md`, `checklist.md`). Modo non
  interattivo: a ogni domanda ho preso la raccomandazione, segnata **"deciso da Claude, da rivedere"**. Due eccezioni,
  perché sono configurazioni persistenti o invii di dati fuori dalla macchina: domanda sulla telemetria **non** fatta
  (resta `off`), `cross_project_learnings` **non** cambiato.
- Bersaglio: diff `0a476a1..b2cb6b6` sul ramo `claude/agenti`, solo il testo di `STIMA.md` (il rapporto 04 nello
  stesso commit è il rapporto del giro prima, non è bersaglio). Letto anche lo stato finale intero di `STIMA.md`
  (270 righe). Base del diff: `0a476a1` invece del merge-base (deciso da Claude, da rivedere: è il diff chiesto).
- Domanda: le correzioni dei due bassi del rapporto 04 e del basso del revisore esterno del giro 4 sono giuste contro i
  dati, e non rompono la coerenza del documento?
- Contesto letto: `CLAUDE.md`, `gstack/04-review-correzioni-giro4.md`, `lab/rtl-fpga/testbench-clienti/aziende.csv`,
  `risultato_mappa.txt`, `PIANO-v4.md` (righe 85-95, 147-150, 240-246), `fase2/PROGETTO-fase2.md` (righe 222-233).
- Prove solo in `/tmp/g5/`. Nessun file del repo toccato tranne questo rapporto. Una pagina riaperta con WebFetch
  (blog di Antmicro, nessun nome del progetto nella richiesta).

## Avvio e passi della skill

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.1.0` (non fatto), `BRANCH:
  claude/agenti`, `TELEMETRY: off`, `LEARNINGS: 0`, `SESSION_ID: 530-1797508413-4b36e889`.
- `gstack-review-log --start review` e `--start edge-case-audit`: fatti. `gstack-contributor-mode detect`: `off`
  (autore non classificabile, nessuna PR). `gstack-approval-classes`: non controllabile (base non su `origin`),
  nessun file di classi nel repo.
- `gstack-review-precision select --diff-base 0a476a1 --all-specialists`: `REVIEW_MODE: multi-agent`, 161 righe,
  "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting." Non ho lo strumento per lanciare agenti: **ho fatto io ogni
  specialista, uno dopo l'altro** (sotto). Edge-case audit: fatto da me, nel filo principale (stesso motivo).
- `gstack-gate-diff 0a476a1`: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. Gate edits: none: il diff non
  ha file di test, CI o configurazione.
- `gstack-banned-terms`: none. Statistiche specialisti: 1 revisione. Learnings: 0. Ricerca di segreti nel diff
  (chiavi, token, password, chiavi private): niente.
- Voce esterna (Step 4.8): `CODEX_MODE: not_installed`. Nessuna voce esterna dentro la skill; per la regola del
  CLAUDE.md il revisore esterno (un'altra istanza di Claude) lo lancia chi mi ha chiamato, a parte.
- Scope (Step 1.5): nessun file di piano legato al ramo; intento dal commit (`correzioni di testo del giro 4`) e dal
  rapporto 04. PR type: docs-only. Scope Check: CLEAN (diff letto per intero, 1 file di bersaglio, 6 blocchi; nessun
  numero cambiato, come dice il commit).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove:**
  - frase nuova STIMA:39 "Dei 15 con UVM principale, 5 nominano un simulatore commerciale e nessuno Verilator",
    contata in due modi su `aziende.csv`:
    `awk -F';' 'NR>1 && $4 ~ /UVM/ {n++; s+=$9; v+=$8}'` → `UVM princ: 15 sim_comm: 5 verilator: 0`; Python
    (`csv.DictReader`) → `15 5 0`, quindi "gli altri" sono 10. I 5 sono Semidynamics, Lightmatter, Normal Computing,
    OpenAI, Neurophos: tutti con UVM principale, coerente con "5 nominano simulatori commerciali" su 19 (STIMA:38, 83).
    L'unico con Verilator (Fractile) ha `principale=cocotb`. **Giusta.**
  - "Verilator regge UVM solo in parte, Antmicro" (STIMA:40): la pagina di Antmicro dice che Verilator "can now
    elaborate upstream UVM 2017-1.0" e che la meta è "full UVM support, including complex testbenches"; coerente con
    STIMA:187 e 194. **Giusta**; la frase dice anche che il resto "l'annuncio non lo dice": il dato mancante è dichiarato.
  - fase 2 (STIMA:59-60) "26 g del piano più 7,5 g del progetto, 33,5 g, per circa 66 h": `PIANO-v4.md:93` "Fase 2 |
    22/12/2026 | 17/01/2027 | 26" e riga 244 "(26 giorni, 0 €)"; `PROGETTO-fase2.md:231` "**26 g + 7,5 g** | **circa
    66 h (circa 3-4 giorni di calendario)**"; 26 + 7,5 = 33,5. **Giusta.** I 7,5 g nel progetto hanno la nota "(memo)"
    (riga 228): "del progetto" vuol dire "scritti nel progetto", non sbagliato (guardato e lasciato). Stessa frase nella
    cronologia (STIMA:253-254): coerente.
  - "giorni di lavoro" nel §5 (STIMA:222, 225) e nelle righe 162, 191, 192: conti uguali a prima (42/8-67/8 =
    5,25-8,4; 26/8-43/8 = 3,25-5,4; 59/8-95/8 = 7,4-11,9 → "7,5-12"). I "g" rimasti senza etichetta (STIMA:6, 214-216:
    21,5 giorni, +14 g, +21 g) sono detti "PIANO-v4 fase 5", quindi giorni del piano: il simbolo non è più mescolato
    nella stessa tabella. **Giusta.**
  - etichetta della tabella (STIMA:84) "emulazione o prototipo nominato (FPGA, emulatore o "prototyping platforms"
    come Ventana)" e riassunto (STIMA:38-39) "emulazione o prototipi": **giusti** (14 su 19 invariato).
  - cronologia (STIMA:252-257): "2 bassi" e "1 basso" come nel rapporto 04; "nessun numero cambia": vero
    (`git diff 0a476a1..b2cb6b6` cambia solo parole).
- **NON verificato:** il testo del revisore esterno del giro 4 (non è nel repo): ho controllato il suo rilievo come lo
  riassume STIMA:255. La pagina di Antmicro WebFetch l'ha servita da copia salvata del 16/12.

## Specialisti (fatti da me in sequenza, nessun agente)

| Specialista | Esito |
| --- | --- |
| security | NO FINDINGS: solo testo, nessun segreto |
| data-migration | NO FINDINGS: nessun dato o colonna cambiati |
| api-contract | NO FINDINGS: nessun programma cambiato |
| design | NO FINDINGS: nessuna interfaccia grafica |
| performance | NO FINDINGS: solo testo |
| state-machines | NO FINDINGS: nessuno stato |
| testing | NO FINDINGS: nessun programma da provare; i conti nuovi sono rifatti in due modi sopra |
| maintainability (consiglio) | NO FINDINGS |
| simplification (consiglio) | NO FINDINGS |
| cross-cutting | rilievo 1 (coerenza di STIMA dopo le correzioni) |

EDGE-CASE AUDIT (inline): un solo caso trovato, è il rilievo 1. Cercati e non trovati: il "5" della frase nuova
contato fuori dai 15 (no: i 5 sono tutti dentro); Verilator dentro i 15 (no); somma 26 + 7,5 (giusta); etichetta "g"
rimasta ambigua dentro una tabella (no); altre copie della frase vecchia "quasi sempre con VCS" nel repo (`grep` su
`docs` e `lab`: solo nella cronologia, dove è citata come rilievo).

## Rilievi (voto, prova)

1. **BASSO — la correzione dell'etichetta "su FPGA" per Ventana è fatta a metà: il §1 dice ancora "prototipi su FPGA"
   per le 14 aziende, e la cronologia dice "Tutti e tre corretti".**
   - Prova: `grep -n "FPGA" STIMA.md | grep -iE "prototip|emulaz"` → STIMA:89 "che nominano emulazione o prototipi su
     FPGA hanno UVM principale in 13 su 14". Il rapporto 04, rilievo 2, chiedeva di cambiare proprio questa riga
     ("nella tabella e in STIMA:88"); il diff ha cambiato la tabella (STIMA:84) e il riassunto (STIMA:38-39) ma non
     questa. Fra le 14 c'è Ventana, che dice solo "prototyping platforms" (rapporto 04). La riga 93 lo ricorda subito
     dopo, quindi il lettore non è ingannato su un numero; ma l'etichetta resta diversa da quella della tabella e la
     cronologia (STIMA:255-256, "Tutti e tre corretti nel testo") non è vera per intero. Nessun numero cambia.
   - **Correzione:** STIMA:89 "che nominano emulazione o prototipi (Ventana senza dire FPGA)" o semplicemente
     "emulazione o prototipi", come a STIMA:38-39.

## Riepilogo

Pre-Landing Review: 1 issue (0 critical, 1 informational). Nella scala del progetto: 0 CRITICI, 0 ALTI, 0 MEDI,
1 BASSO. Gate edits: none detected (0 listed, 0 read; patterns: RH-1, RH-3, RH-4, RH-12, RH-13, RH-14, RH-15, RH-16;
unlisted idioms: none). Precision gate non richiesto (0 CRITICAL). Voce esterna della skill: non disponibile (Codex
non installato). Esito della skill: **PULITO** per la regola del CLAUDE.md (zero critici o alti provati); il basso è
da correggere o da scrivere con il motivo, e la correzione va riletta da un revisore nuovo.

Delle tre correzioni del giro 4: la frase sul simulatore commerciale (revisore esterno) è giusta e ora ha i dati
(15 / 5 / 0, contati in due modi); la fase 2 "26 g + 7,5 g = 33,5 g per circa 66 h" è giusta contro PIANO-v4 e
PROGETTO-fase2:231; i "giorni di lavoro" del §5 sono giusti; l'etichetta di Ventana è giusta nella tabella e nel
riassunto ma manca a STIMA:89 (rilievo 1).
