# 04. gstack review (full, --all-specialists) delle correzioni del giro 3 alla stima cocotb/UVM — 17/12/2026

- Skill: gstack `review` 1.111.7.0 (commit c2a5f2a; aggiornamento 1.112.1.0 disponibile e **non** fatto, come chiesto),
  "full review" con `--all-specialists`, letta per intero (`SKILL.md`, `sections/preamble.md`, `full-workflow.md`,
  `review-army.md`, `edge-case-audit.md`). Modo non interattivo: a ogni domanda ho preso la raccomandazione, segnata
  **"deciso da Claude, da rivedere"**. Due eccezioni, perché sono configurazioni persistenti o invii di dati fuori
  dalla macchina: domanda sulla telemetria **non** fatta (resta `off`), `cross_project_learnings` **non** cambiato.
- Bersaglio: diff `3dd72b4..0a476a1` sul ramo `claude/agenti`, 9 file, 271 righe: `STIMA.md`,
  `gstack/03-review-correzioni-giro3.md`, e in `lab/rtl-fpga/testbench-clienti/` `aziende.csv`, `mappa.py`,
  `mappa.awk`, `velocita.py`, `velocita.awk`, `risultato_mappa.txt`, `risultato_mappa_awk.txt`. Letto anche lo stato
  finale intero di `STIMA.md` (264 righe).
- Domanda: i rilievi del rapporto 03 e del revisore esterno del giro 3 sono corretti davvero? La colonna nuova
  `banco_c` è codificata giusta contro gli annunci? Le correzioni hanno rotto altro?
- Contesto letto: `CLAUDE.md`, `PIANO-v4.md` (righe 87-93, 149, 244), `fase2/PROGETTO-fase2.md` (righe 213-233),
  `docs/memos/rtl-fpga-verifica-14-12.md` (titoli, righe 35 e 155), `gstack/03-review-correzioni-giro3.md`.
- Prove solo in `/tmp/g4/`. Nessun file del repo toccato tranne questo rapporto. 19 annunci riaperti con WebFetch dai
  link di `aziende.csv` (nessun nome del progetto nelle richieste).

## Avvio e passi della skill

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.1.0` (non fatto), `BRANCH:
  claude/agenti`, `TELEMETRY: off`, `LEARNINGS: 0`, `SESSION_ID: 530-1797508133-a6e94727`.
- `gstack-review-log --start review` e `--start edge-case-audit`: fatti. `gstack-contributor-mode detect`: `off`
  (nessuna PR aperta).
- `gstack-review-precision select --diff-base 3dd72b4 --all-specialists`: `REVIEW_MODE: multi-agent`, 271 righe,
  "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting." Non ho lo strumento per lanciare agenti: **ho fatto io ogni
  specialista, uno dopo l'altro** (sotto). Edge-case audit: fatto da me, nel filo principale (stesso motivo).
- `gstack-gate-diff 3dd72b4`: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. Gate edits: none: il diff non
  ha file di test, CI o configurazione.
- `gstack-banned-terms`: none. Statistiche specialisti: 1 revisione. Learnings: 0. Ricerca di segreti nel diff: niente.
- Voce esterna (Step 4.8): `CODEX_MODE: not_installed`. Nessuna voce esterna dentro la skill; per la regola del
  CLAUDE.md il revisore esterno (un'altra istanza di Claude) lo lancia chi mi ha chiamato, a parte.
- Scope (Step 1.5): nessun file di piano legato al ramo; intento dal commit (`correzioni del giro 3`) e dal rapporto 03.
  Nessun file fuori dalle due cartelle. Scope Check: CLEAN.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove:**
  - i 4 programmi rieseguiti (Python 3, mawk 1.3.4): `python3 mappa.py`, `awk -f mappa.awk aziende.csv`,
    `python3 velocita.py`, `awk -f velocita.awk`, ciascuno con `diff` contro il suo `risultato_*.txt`: **tutti
    vuoti**; py e awk di `mappa` uguali fra loro. Tutte le 20 righe del CSV hanno 12 campi;
  - la colonna `banco_c` contro gli annunci, **tutte e 19 le righe** riaperte oggi:
    - `banco_c=1` giusti: Axelera ("Proficiency in SystemVerilog and C/C++ or Python for designing and implementing
      testbenches"), Cerebras ("Deep knowledge of SystemVerilog testbench, DPI and UVM"; niente C/C++, quindi
      `cpp=0`, `banco_c=1` coerente con "o DPI"), Neurophos ("SystemVerilog and C-based directed testing", banchi
      in C nelle responsabilità);
    - `banco_c=0` giusti: Tenstorrent, MatX, d-Matrix ("C/C++ and SystemC (a big plus!)"), Fractile ("Python (or
      another object oriented language e.g C++)"), Codasip (C++ in un elenco di linguaggi): C/C++ solo come
      linguaggio; Olix, Etched, Groq, SiFive, Semidynamics, Ventana, Lightmatter, Rivos, Normal Computing, SiMa.ai,
      OpenAI: nessun C, C++ o DPI nella pagina;
    - quindi anche `cpp` (7 su 19) è confermato;
  - numeri nuovi di `STIMA.md` contro le uscite: 3/19 = 15,8%; gruppo con emulazione 2 su 14 (Cerebras, Neurophos);
    gruppo senza: 1 su 5 (Axelera), C/C++ 5 su 5: **giusti**;
  - "Ventana 'prototyping platforms'" (STIMA:92): la pagina dice "Debug designs in simulation, prototyping
    platforms, and silicon", niente "FPGA" né "emulation": la frase è giusta; Olix dice "FPGA prototyping": giusto;
  - giorni: 42/8-67/8 = 5,25-8,4 → "5-8,5"; 26-43 h → 3,25-5,4 → "3-5,5"; 52-87 h → 6,5-10,9 → "6,5-11": giusti.
    "giorni di calendario di PIANO-v4": `PIANO-v4.md:149` "Tutte le durate sono STIMATE, in giorni di calendario":
    giusto;
  - rilievi del rapporto 03: rimando "§5bis" (memo: `## 5bis.` alla riga 135, citazione alla riga 155): corretto;
    "ipotesi nostra" in `velocita.py:11`: corretto; `%.0f` in `velocita.awk:20`:
    `awk 'BEGIN{printf "%.0f", 0.29*100}'` → `29` (prima `%d` dava `28`): corretto; frase "5 su 5" del riassunto:
    sostituita da una più prudente (STIMA:17-18), nessun altro file la ripete (`grep` su tutto il repo);
  - casi limite (sotto).
- **NON verificato:** il testo del revisore esterno del giro 3 (non è nel repo): ho controllato i suoi tre rilievi
  come li riassume STIMA:247-249, non il suo rapporto. Diverse pagine (fra cui MatX, Ventana, OpenAI) WebFetch le
  ha servite da copia salvata senza data: il testo può essere diverso da quello letto il 17/12 dal primo autore.

## Specialisti (fatti da me in sequenza, nessun agente)

| Specialista | Esito |
| --- | --- |
| security | NO FINDINGS: nessun segreto, nessuna rete, i programmi leggono solo un CSV locale |
| data-migration | NO FINDINGS: la colonna nuova è inserita alla posizione 7; `mappa.awk` sposta i numeri di colonna 7-9 → 8-10, e l'uguaglianza delle due uscite lo prova |
| api-contract | NO FINDINGS: etichette di uscita cambiate insieme nei due programmi e nei due file salvati |
| design | NO FINDINGS: nessuna interfaccia grafica |
| performance | NO FINDINGS: 19 righe |
| state-machines | NO FINDINGS: nessuno stato |
| testing | NO FINDINGS (casi limite sotto) |
| maintainability (consiglio) | NO FINDINGS |
| simplification (consiglio) | NO FINDINGS |
| cross-cutting | rilievi 1 e 2 (coerenza di STIMA dopo le correzioni) |

EDGE-CASE AUDIT (inline), prove in `/tmp/g4/`:
- fine riga CRLF; riga vuota e riga di soli `;` in fondo: tutti e due i modi danno le uscite salvate, codice 0;
- solo intestazione: tutti e due escono con codice 1 e "nessuna azienda nel file";
- CSV vecchio (senza `banco_c`, da `3dd72b4`) con i programmi nuovi: Python si ferma (`KeyError: 'banco_c'`), awk
  conta colonne sbagliate senza errore (Verilator 5, simulatore commerciale 14). Le uscite dei due modi differiscono,
  quindi il `diff` fra i due lo prende: non è un rilievo (è proprio il motivo del secondo modo).

Cercati e non trovati (con prova): errori nei 4 programmi; codifica di `banco_c` e `cpp` su 19 annunci; numeri e
percentuali nuovi; somme di giorni; rimando al memo; etichette dei due programmi. Guardato e lasciato: MatX scrive
"C/C++, Bluespec and similar ... languages for verification and silicon modeling": C/C++ "per la verifica" ma non
"banchi" detti esplicitamente; `banco_c=0` è coerente con la regola scritta in `mappa.py:3` ("non solo C/C++ come
linguaggio"). Se la regola si allargasse a "C/C++ per la verifica", MatX passerebbe a 1 (4 su 19, gruppo con
emulazione 3 su 14; il gruppo senza non cambia): non cambia nessuna frase di STIMA.

## Rilievi (voto, prova)

1. **BASSO — la correzione "giorni di lavoro diversi dai giorni del piano" è fatta a metà: nella tabella del §5 lo
   stesso simbolo "g" vuol dire due cose a due righe di distanza.**
   - Prova: STIMA:214-215 "C traduttore DPI (+14 g)", "D ... (+21 g, 100,14 €)" sono giorni di calendario di
     PIANO-v4 (`PIANO-v4.md:149`); STIMA:221 "42-67 h (5-8,5 g)" e STIMA:224 "26-43 h (3-5,5 g)" sono giorni di
     lavoro da 8 h. In più, STIMA:58 dice "33,5 g del piano per circa 66 h nella fase 2", ma la fase 2 di PIANO-v4 è
     di 26 giorni (`PIANO-v4.md:93` "Fase 2 | 22/12/2026 | 17/01/2027 | 26" e riga 244 "(26 giorni, 0 €)"); i 33,5 g
     sono la somma di `PROGETTO-fase2.md:231` "26 g + 7,5 g", dove i 7,5 g vengono da un memo ("7,5 g (memo)",
     riga 228), non dal piano. Le righe 161, 190, 191 dicono "giorni" senza "di lavoro", coperte però dalla
     definizione di STIMA:57.
   - **Correzione:** a STIMA:221 e 224 scrivere "(5-8,5 g di lavoro)" e "(3-5,5 g di lavoro)" (o togliere i giorni e
     lasciare le ore); a STIMA:58 "per esempio 26 g del piano più 7,5 g di un memo (33,5 g) per circa 66 h nella
     fase 2, `fase2/PROGETTO-fase2.md`".

2. **BASSO — Ventana è contata sotto l'etichetta "prototipo su FPGA", ma l'annuncio non dice FPGA.**
   - Prova: la pagina di Ventana dice solo "prototyping platforms" (niente "FPGA", niente "emulation"); la frase del
     §1 (STIMA:91-92) ora lo dice, ma l'etichetta della tabella STIMA:83 ("emulazione o prototipo su FPGA
     nominato | 14 su 19"), STIMA:88 ("che nominano emulazione o prototipi su FPGA") e le uscite dei programmi
     ("emulazione o prototipo FPGA") contano Ventana lì dentro. Nessun numero cambia (Ventana resta nel gruppo, i
     prototipi di una CPU sono quasi sempre su FPGA, ma è una deduzione).
   - **Correzione:** etichetta "emulazione o prototipi (su FPGA, o "prototyping platforms" per Ventana)" nella
     tabella e in STIMA:88, oppure una nota sotto la tabella; i programmi possono restare come sono.

## Riepilogo

Pre-Landing Review: 2 issues (0 critical, 2 informational). Nella scala del progetto: 0 CRITICI, 0 ALTI, 0 MEDI,
2 BASSI. Gate edits: none detected (0 listed, 0 read; patterns: RH-1, RH-3, RH-4, RH-12, RH-13, RH-14, RH-15, RH-16;
unlisted idioms: none). Precision gate non richiesto (0 CRITICAL). Voce esterna della skill: non disponibile (Codex
non installato). Esito della skill: **PULITO** per la regola del CLAUDE.md (zero critici o alti provati); i due bassi
sono da correggere o da scrivere con il motivo, e la correzione va riletta da un revisore nuovo.

I rilievi del revisore esterno del giro 3 sono giusti: il medio (colonna C/C++) è corretto bene, con `banco_c`
codificata giusta su tutte le 19 righe; dei due bassi, Ventana è corretto nella frase ma non nell'etichetta
(rilievo 2), i giorni sono corretti nel riassunto e nella proposta ma non nella tabella del §5 (rilievo 1). I due
bassi del rapporto 03 sono corretti per intero. Programmi e uscite tornano.
