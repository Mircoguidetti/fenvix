# 03. gstack review (full, --all-specialists) delle correzioni del giro 2 alla stima cocotb/UVM — 17/12/2026

- Skill: gstack `review` 1.111.7.0 (commit c2a5f2a; aggiornamento 1.112.1.0 disponibile e **non** fatto, come chiesto),
  "full review" con `--all-specialists`, letta per intero (`SKILL.md`, `sections/preamble.md`, `plan-completion.md`,
  `full-workflow.md`, `review-army.md`, `edge-case-audit.md`, `checklist.md`, `references/blocker-gate.md`,
  `references/secondary-flows.md`). Modo non interattivo: a ogni domanda ho preso la raccomandazione, segnata
  **"deciso da Claude, da rivedere"**. Due eccezioni, perché sono configurazioni persistenti o invii di dati fuori
  dalla macchina: domanda sulla telemetria **non** fatta (resta `off`), `cross_project_learnings` **non** cambiato.
- Bersaglio: diff `d96d7ef..3dd72b4` sul ramo `claude/agenti`, 8 file, 470 righe: `STIMA.md`,
  `gstack/02-review-correzioni.md`, e in `lab/rtl-fpga/testbench-clienti/` `aziende.csv`, `mappa.py`, `mappa.awk`,
  `velocita.py`, `risultato_mappa.txt`, `risultato_mappa_awk.txt`. Letto anche lo stato finale intero di `STIMA.md`.
- Domanda: ogni rilievo del rapporto 02 e del revisore esterno del giro 2 era giusto, ed è corretto davvero? Le
  correzioni hanno rotto altro?
- Contesto letto: `CLAUDE.md`, `PIANO-v4.md` (fase 5 righe 390-404, sintesi righe 150, 358-366), `PIANO.md:26`,
  `HANDOFF.md:28-29`, `contratti/FNX-IR.md`, `docs/memos/rtl-fpga-verifica-14-12.md` (titoli e riga 155),
  `gstack/01-plan-ceo-review-stima.md`, `gstack/02-review-correzioni.md`.
- Prove solo in `/tmp/g3/`. Nessun file del repo toccato tranne questo rapporto. Fonti web aperte con WebFetch e
  WebSearch (nessun nome del progetto nelle richieste).

## Avvio e passi della skill

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.1.0` (non fatto), `BRANCH:
  claude/agenti`, `TELEMETRY: off`, `LEARNINGS: 0`, `SESSION_ID: 530-1797507682-f45f0861`.
- `gstack-review-log --start review` e `--start edge-case-audit`: fatti. `gstack-contributor-mode detect`: `off`
  (nessuna PR aperta). `gstack-approval-classes`: non letto (la base non è un ramo remoto), nessuna classe dichiarata.
- `gstack-review-precision select --diff-base d96d7ef --all-specialists`: `REVIEW_MODE: multi-agent`, 470 righe,
  "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting." Non ho lo strumento per lanciare agenti: **ho fatto io ogni
  specialista, uno dopo l'altro** (sotto). Edge-case audit: fatto da me, nel filo principale (stesso motivo).
- `gstack-gate-diff d96d7ef`: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. Gate edits: none: il diff non
  ha file di test, CI o configurazione.
- `gstack-banned-terms`: none. Statistiche specialisti: 0 revisioni. Learnings: 0.
- Voce esterna (Step 4.8): `CODEX_MODE: not_installed`. Nessuna voce esterna dentro la skill; per la regola del
  CLAUDE.md il revisore esterno (un'altra istanza di Claude) lo lancia chi mi ha chiamato, a parte.
- Scope (Step 1.5): nessun file di piano legato al ramo; intento dal commit (`testbench-clienti: correzioni del giro 2`)
  e dai rapporti 02 e del revisore. Diff letto per intero (8 file). Nessun file fuori dalle due cartelle. Scope Check:
  CLEAN.
- PR type: mixed (Markdown + Python/awk + dati). Pass 1 (SQL, concorrenza, LLM, shell injection): non applicabile, il
  diff non ha basi di dati, rete, `subprocess` né `eval`. Enum completeness: il valore `nessuno` di `principale` ora
  vale anche per Groq; i consumatori (`mappa.py`, `mappa.awk`, tabella §1) lo trattano già (riga "nessun metodo").

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove:**
  - i 4 programmi rieseguiti (Python 3, mawk 1.3.4) danno esattamente le uscite salvate: `python3 mappa.py`,
    `awk -f mappa.awk aziende.csv`, `python3 velocita.py`, `awk -f velocita.awk`, ciascuno con `diff` contro il suo
    `risultato_*.txt`: tutti vuoti; le coppie py/awk sono uguali fra loro;
  - i numeri nuovi di `STIMA.md` contro le uscite: 15/19 = 78,9%, 3/19 = 15,8%, 7/19 = 36,8%; gruppo con emulazione
    13 su 14 UVM principale; gruppo senza (Tenstorrent, d-Matrix, Fractile, Axelera, Codasip, controllato sul CSV)
    2 UVM, 1 cocotb, 2 nessuno, C/C++ 5 su 5: **tutti giusti**. Riassunto velocità "1,3-2,3× cocotb": dalla tabella
    1,25 (`rel(1,200,10)` = 1,2517) - 2,28: giusto; "1,4-1,5× con il banco di coreblocks" = 1,39-1,48: giusto;
    "1,4-2,1× UVM" = 1,40-2,14: giusto;
  - ore e giorni: 42-67 + 10-20 = 52-87 h = 6,5-10,9 giorni → "+6,5-11 giorni": giusto. C6: 100,14 € / 45 h
    (`PIANO-v4.md:402`) × 5-10 h = 11,13-22,25 €; 72,51 € / 5 sintesi (`PIANO-v4.md:366`) = 14,50 € → 14,50-29 €:
    giusto. 107,87 / 35,971 = 2,9988 → "2,999": giusto;
  - **rilievi del revisore esterno del giro 2, tutti e tre giusti** (annunci riaperti oggi):
    - Groq: UVM sta sotto il titolo "Highly valued, not required:" ("Good familiarity with SystemVerilog and UVM");
      l'emulazione sta nelle responsabilità ("simulation, emulation and silicon"); C/C++ non c'è. Codifica nuova
      (`uvm=1`, `principale=nessuno`, `emulazione=1`, `cpp=0`) **coerente** con le regole del §1;
    - Neurophos: "targeted SystemVerilog C-based testbenches used for HW/SW co-design" (responsabilità) e "Strong C
      coding skills ... to support firmware-driven verification" (qualifiche): `cpp=1` **giusto**;
    - U3: nel sorgente di UVM 1800.2-2017-1.0 (`src/dpi/uvm_dpi.svh`) `UVM_NO_DPI` definisce `UVM_HDL_NO_DPI`,
      `UVM_REGEX_NO_DPI`, `UVM_CMDLINE_NO_DPI`; in `uvm_hdl.svh` con `UVM_HDL_NO_DPI` le `uvm_hdl_*` diventano funzioni
      che chiamano `uvm_report_fatal` ("uvm_hdl DPI routines are compiled off"). Quindi con `UVM_NO_DPI` le funzioni
      nostre non si possono dare: il rilievo era giusto. La correzione (senza `UVM_NO_DPI`, con le sole
      `UVM_REGEX_NO_DPI` e `UVM_CMDLINE_NO_DPI`, e le 6 `import "DPI-C"` di `uvm_hdl.svh` scritte da noi in C) è
      **coerente con il sorgente**: le import di `uvm_svcmd_dpi.svh` e `uvm_regex.svh` stanno tutte dentro le loro
      guardie, quindi spegnendo quelle due restano da fornire solo le funzioni `uvm_hdl_*`. Che Verilator la accetti
      resta NON VERIFICATO, come scritto;
  - **la regola "metodo principale" applicata alle altre righe**, per vedere se c'erano altri casi come Groq. Riaperti
    oggi: Olix ("Skills & Experience"), Etched ("You may be a good fit if you have"), MatX ("Who You Are"), SiFive
    ("Minimum Qualifications"), Cerebras ("Skills and Qualifications"), d-Matrix ("Minimum:"), Lightmatter
    ("Qualifications"), Rivos (nelle responsabilità: "detto in uso"), Neurophos (qualifiche). In tutti UVM è chiesto
    come requisito o detto in uso: **nessun altro caso come Groq** fra i 10 controllati (Groq compreso);
  - rilievi del rapporto 02, uno per uno (tabella sotto);
  - casi limite dei programmi (sotto, edge-case audit).
- **NON verificato:** le altre 9 righe del CSV per la regola "metodo principale" (Tenstorrent: il link oggi apre un
  indice, rapporto 02; Semidynamics, Ventana, Axelera, Codasip, Normal Computing, SiMa.ai, OpenAI, Fractile non
  riaperti oggi); che il simulatore della tab. I di DVCon sia commerciale (il testo non lo nomina, vedi sotto).

## Controllo dei rilievi del rapporto 02

| Rilievo 02 | Giusto? | Corretto? (prova) |
| --- | --- | --- |
| 1 ALTO mappa per gruppo | sì | sì: `mappa.py`/`mappa.awk` contano i due gruppi; STIMA:17-18 e 84-89 con i numeri delle uscite. Resta una frase più forte dei dati (rilievo 2 sotto) |
| 2 MEDIO un clock anche per cocotb | sì (`FNX-IR.md` §1) | sì: STIMA:21 e riga §5:217 |
| 3 MEDIO giorni senza C6 | sì | sì: STIMA:223 "+6,5-11 giorni con C6: 52-87 h" |
| 4 MEDIO sintesi di C6 | sì | sì, scelta (a): STIMA:158 (nessuna sintesi sua, comando nel core dalla fase 3; +14,50-29 € se aggiunto dopo) e §5:216, coerenti con §2:135-137 e il piano B di §3:169 |
| 5 MEDIO riassunto cocotb | sì | sì: STIMA:25 |
| 6 BASSO rimando al memo | sì (il memo ha §5, §5bis, §6) | **a metà**: STIMA:32 corretto, Fonti STIMA:254 dice ancora "§5.3" (rilievo 1 sotto) |
| 7 BASSO ipotesi dei 1,2·10^8 cicli | sì | **a metà**: STIMA:128-130 corretto, `velocita.py:10-11` dice ancora "cicli calcolati da noi" (rilievo 1 sotto) |
| 8 BASSO 2,999 e 35,96/35,97 | sì | sì: `velocita.py:4`, STIMA:107 |
| 9 BASSO casi limite | sì | **a metà**: `mappa.*` sistemati (prove sotto), `velocita.awk:20` stampa ancora la quota con `%d` (rilievo 1 sotto) |
| 10 BASSO secondo modo uguale | sì | sì: STIMA:47-49, `velocita.py:5` |
| 11 BASSO Verilator e 60-491× | sì | sì: STIMA:144, 194 |
| 12 BASSO righe cambiate non nominate | sì | sì: STIMA:233-234; i numeri tornano (emulazione 11 → 14 = Olix, Groq, Ventana; UVM nominato 16 → 17 = Fractile, come nel rapporto 01 riga 65) |

## Specialisti (fatti da me in sequenza, nessun agente)

| Specialista | Esito |
| --- | --- |
| security | NO FINDINGS: nessun segreto, nessuna rete, i programmi leggono solo un CSV locale |
| data-migration | NO FINDINGS: nessuno schema; il cambio di 2 righe del CSV è tracciato da git e dalle uscite rifatte |
| api-contract | NO FINDINGS: il formato di uscita cambia (gruppi, rientri) ma i due modi e i file salvati sono aggiornati insieme |
| design | NO FINDINGS: nessuna interfaccia grafica |
| performance | NO FINDINGS: 19 righe |
| state-machines | NO FINDINGS: nessuno stato |
| testing | rilievo 1 (parte `velocita.awk`); casi limite sotto |
| maintainability (consiglio) | rilievo 1 (parte `velocita.py`) |
| simplification (consiglio) | NO FINDINGS: `aggiungi()` e `conti()` sono la forma minima per tre gruppi |
| cross-cutting | rilievi 1 (Fonti) e 2 (riassunto contro §1) |

EDGE-CASE AUDIT (inline), prove in `/tmp/g3/`:
- riga vuota in fondo, riga di soli `;`, fine riga CRLF: i due modi danno le stesse uscite delle 19 aziende (sistemato);
- solo intestazione: tutti e due escono con codice 1 e "nessuna azienda nel file" (sistemato);
- valore strano nella colonna emulazione (` 1`, `2`, vuoto): Python mette la riga in nessuno dei due gruppi (o si ferma
  con `int('')`), awk la mette in "non la nominano". Le uscite dei due modi differiscono, quindi il `diff` fra i due lo
  prende: non è un rilievo (con i dati di oggi i valori sono solo 0 e 1, controllato);
- `velocita.awk`: `awk 'BEGIN{printf "%d %.0f", 0.29*100, 0.29*100}'` → `28 29`: il `%d` è ancora lì (rilievo 1).

Cercati e non trovati (con prova): errori nei 4 programmi (`diff` vuoti); percentuali e numeri nuovi di STIMA; somme di
ore, giorni ed euro; codifica di Groq e Neurophos; U3 contro il sorgente di UVM 2017; regola "metodo principale" su 10
annunci; coerenza fra In breve, §1, §3, §5 e Revisione per 15/19, 79%, 1,3-2,3×, 52-87 h, C6. Due cose guardate e
lasciate: (a) "contro un simulatore commerciale" (STIMA:194): il PDF di DVCon non nomina il simulatore della tab. I, ma
nel periodo dell'articolo un banco UVM intero girava solo su simulatori commerciali (UVM in Verilator arriva nel 2025,
Antmicro): deduzione ragionevole, non un errore provato; (b) la riga "cocotb che dà solo il clock" (2,77) è fuori da
"1,3-2,3×" di STIMA:25, ma è uno scenario senza banco che lavora, già segnato pessimista: non contraddice la frase.

## Rilievi (voto, prova)

1. **BASSO — tre correzioni del giro 2 fatte solo a metà, mentre STIMA:238-240 dice "tutti corretti in questa
   versione".**
   - Fonti, STIMA:254: "`docs/memos/rtl-fpga-verifica-14-12.md` §5.3". Prova: `grep -n "^#"` sul memo dà solo
     `## 5.` (riga 91), `## 5bis.` (135), `## 6.` (161); la citazione è alla riga 155, in §5bis. STIMA:32 è già giusto.
   - `velocita.py:10-11`: "cicli calcolati da noi da "10 s a 12 MHz"". Il rapporto 02 (rilievo 7, che citava proprio
     `velocita.py:10-11`) ha mostrato che è un'ipotesi; STIMA:128-130 lo dice, il programma no.
   - `velocita.awk:20`: `printf "  s=%d%% ...", S[j]*100`. Prova: `awk 'BEGIN{printf "%d", 0.29*100}'` → `28`
     (Python dà 29%). Oggi s = 0,2 e 0,5: nessun effetto sulle uscite salvate.
   **Correzione:** "§5bis (Parendi sez. 5.3)" in Fonti; "ipotesi: stessa durata della prova Icarus" in `velocita.py`;
   `%.0f` in `velocita.awk` (le uscite non cambiano: va rifatto il `diff`).

2. **BASSO — il punto 1 di "In breve" dice più dei dati (STIMA:17-18).** "C/C++ è nominato da 5 su 5: lì contano di
   più i banchi C/DPI". Prova dalle citazioni in `aziende.csv`: solo Axelera dice C/C++ "for designing and implementing
   testbenches"; Tenstorrent ("Proficient in SystemVerilog/UVM, Python, and C/C++") e Codasip ("SystemVerilog, Python,
   C++, Rust, or Go") li elencano come linguaggi; Fractile nomina C++ solo come alternativa a Python (rapporto 02,
   rilievo 1: "4 su 5 se Fractile conta 0"), e quella precisazione non è passata in STIMA. Il §1 (STIMA:87-89) è già
   più prudente ("indica che ... pesa almeno quanto UVM", "troppo poche per una percentuale").
   **Correzione:** "C/C++ è nominato da 5 su 5 (4 senza Fractile, che lo nomina solo in alternativa a Python):
   lì la strada C/DPI della fase 5 pesa almeno quanto UVM (campione di 5)".

## Riepilogo

Pre-Landing Review: 2 issues (0 critical, 2 informational). Nella scala del progetto: 0 CRITICI, 0 ALTI, 0 MEDI,
2 BASSI. Gate edits: none detected (0 listed, 0 read; patterns: RH-1, RH-3, RH-4, RH-12, RH-13, RH-14, RH-15, RH-16;
unlisted idioms: none). Precision gate non richiesto (0 CRITICAL). Voce esterna della skill: non disponibile (Codex
non installato). Esito della skill: **PULITO** per la regola del CLAUDE.md (zero critici o alti provati); i due bassi
sono da correggere o da scrivere con il motivo, e la correzione va riletta da un revisore nuovo.

I tre rilievi del revisore esterno del giro 2 sono giusti e corretti bene (Groq, U3, Neurophos, provati sulle fonti).
Dei 12 rilievi del rapporto 02, 9 sono corretti per intero e 3 a metà (rilievo 1). Le correzioni non hanno rotto
altro: programmi, uscite e numeri di STIMA tornano.
