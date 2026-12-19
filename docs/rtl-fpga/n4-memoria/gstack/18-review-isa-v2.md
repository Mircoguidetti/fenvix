# Revisione gstack: contratto ISA v2 (banco dei registri diviso, Rn = 256), 19/12/2026

Skill: gstack `review` completa, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md`
e i file che richiama: `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`, `checklist.md`,
`references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`,
`sections/review-army.md`, `specialists/*.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`,
`../qa/sections/exploratory.md`, `../qa/sections/scope.md`, `../qa/sections/system-functional.md`,
`../qa/templates/functional-report-template.md`).
Revisore: un'istanza di Claude lanciata come revisore gstack. Non è il revisore esterno (sottoskill non usata, come
chiesto).

Da rivedere: commit `34f4103` (`git diff dbf4e7d..34f4103`, 29 file, +3.252 −8): `contratti/ISA.md` alla versione 2,
`n4-memoria/BANCO-DIVISO.md`, i programmi di `lab/rtl-fpga/n4-memoria/banco-diviso/` e due frasi in
`RISULTATI-A4-A2.md` e `N4-MEMORIA.md`.

Non ho modificato file del repo: ho scritto solo questo file. Le prove le ho fatte in `/tmp/rev-isa2-gstack/` (copie
degli script, tre programmi miei: `terzo.py`, `limite.py`, `colora2.py`, `orfani.py`).

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 6.** In termini gstack: `Pre-Landing Review: 6 issues (0 critical,
6 informational)`. Revisione segnata INCOMPLETA nel registro gstack solo perché gli specialisti e il controllo dei casi
limite non sono partiti come sottoagenti (qui non c'è lo strumento per lanciarli): li ho applicati io, vedi Step 4.5.

La parte che conta è giusta: il conto dei valori vivi rispetta le regole di tempo dell'ISA, i numeri di
`BANCO-DIVISO.md` vengono dai file di risultato, e li ho rifatti in un terzo modo su **tutti** i core (anche i 2.048 del
64 core, dove `vivi_b.py` ne aveva controllati 200): stessi Pv, Nv, Hv in ogni core. In più ho fatto un'allocazione vera
dei registri sul cerchio del Vcycle: con Rn = 256 stanno tutti i core dei due chip (controlli 2 e 3).

## Controlli fatti (con la prova)

1. **Regole di tempo nel conto dei valori vivi** (`registri_divisi.py` r. 66-68, `vivi_b.py` r. 54-56). Scrittura della
   pipeline emessa a t: occupa il registro da t + 1 (ISA §2 punto 5: in volo t + 1 ... t + L − 1, al ciclo t si legge
   ancora il vecchio), visibile a t + L (§2 punto 3). `SEND`: da t + 1, visibile a t + L + h + 1, h = (dx mod NX) +
   (dy mod NY) (§4 r. 136-138). Letture all'emissione. Letture dell'host a fine Vcycle = lettura al punto VCPL
   (`registri` padrone e copie, `uscite`, §6). Valori letti prima della prima scrittura = valore dell'ultima scrittura
   del Vcycle prima (stato che passa). Tutto uguale al modello di riferimento: `fase2/motore/modello_rif.py`
   `scrivi(..., ciclo + 1, vis, ...)` per la pipeline e `scrivi((f, v['core']), ..., ciclo + 1, c + 1, ...)` per il
   `SEND`, con c = ciclo + L + salti, e lo stesso calcolo dei salti. Corretto.
2. **Terzo modo, indipendente** (`/tmp/rev-isa2-gstack/terzo.py`: linea del tempo srotolata su tre Vcycle, ogni lettura
   presa dall'ultima scrittura visibile con una ricerca binaria). Risultato:
   - Gemmini: `core 80 diversi (conv. A, come registri_divisi) 0 diversi (conv. B) 0`, `Pv max 1187 Nv max 84`;
   - 64 core: `core 2048 diversi ... 0 ... 0`, `Pv max 350 Nv max 133`, e Hv uguale in ogni core.
   (conv. B = un valore mai letto occupa fino a vis − 1, come `vivi_b.py`: stessi massimi.)
3. **Il massimo dei vivi basta davvero?** `BANCO-DIVISO.md` lo dà come STIMATO (archi che girano intorno al Vcycle). Il
   limite certo ω + min dei vivi non basta a dirlo (Gemmini core 0:28: 1.187 + 997 = 2.184, `limite.py`). Allora ho
   fatto un'allocazione avida vera sul cerchio, con un controllo a parte che nessun registro abbia due valori nello
   stesso punto (`colora2.py`): Gemmini al più **1.504** registri della pipeline (core 0:79, ω 952) e 84 della rete; 64
   core al più 350 e **133**. Con gli Hv: core che non stanno con Rn = 256: **0 su 80** e **0 su 2.048** (con Rn =
   1.024: 4 su 80; con Rn = 128: 1 su 2.048). Quindi la scelta Rn = 256 regge anche con un'allocazione vera.
4. **Numeri del memo contro i file:** tabella e frasi di `BANCO-DIVISO.md` contro `gemmini16-k80.txt`, `c64-f8-k256.txt`,
   `*-vivi_b.txt`, `rete-parametro.txt`, `rete-sintesi.txt`, `rete-conti.txt`, `rete-equivalenza.txt` e i `.tsv`: tutti
   uguali (core 28, 30, 36 con 1.187, 1.149, 1.096; E al più 82; un solo core del 64 core senza E, il 6:48, che non
   riceve `SEND`; 540 = 88 + 68 + 8 × 48; 1.076 = 4 + 136 + 32 + 136 + 8 × 96; 24.576 = 48 × 512; 799.992 = 4 × 199.998
   cicli controllati). sha256 dei FNX-IR: `8c776d27000c6f7c` e `028ab908a756c89e` (`sha256sum`), VCPL 2.927 e 3.969.
   Formula dei core per FPGA uguale a `a2/conti_a2.sh` r. 8-14. Riga "metà e metà" uguale a `RISULTATI-A4-A2.md` r. 76.
5. **Rifatti su copie:** `sintesi_rete.sh` (Yosys 0.72: `rete-sintesi.txt` uguale), `equivalenza_rete.sh` (Verilator
   5.054: 0 errori e 31.292 nella rotta, uguale), `conti_rete.sh` e `rete_parametro.sh` (uguali), `vivi_b.py` su
   Gemmini (`core confrontati 80; diversi 0`).
6. **Verilog:** `&ra[10:8]` vale 1 esattamente per 1.792-2.047 (rete 256), `&ra[10:9]` per 1.536-2.047 (rete 512);
   la parte della rete usa `ra[7:0]` / `ra[8:0]` e `wan` = registro − base; la scelta è registrata come l'uscita
   della memoria (lettura sincrona). Il banco di prova legge al bordo t i valori scritti fino a t − 1 sia nel modello
   sia nel circuito (tutte assegnazioni non bloccanti), confronta al bordo dopo, insiste sul confine (1.760-1.823) e ha
   la prova di controllo che sbaglia. Corretto.
7. **Contratto v2, coerenza:** dalla `isa.csv` scrivono `rd` tutte le istruzioni tranne `NOP`, `LST`, `XSEND` (e
   `SEND`, il cui `rd` è del core di arrivo): uguale alla regola nuova di §2 punto 5. Nessun campo costante si chiama
   a, b, c, d (quindi le letture contate sono tutte registri). §1 (parti, Rn parametro senza campo), §2 punto 5, §4 e
   §8 (`isa` = 2, `Rn` fra i parametri) dicono la stessa cosa; il riporto `C` sta nei 17 bit di tutte e due le parti.
   Il "MISURATO" in cima a `ISA.md` (1.187, 133, 3 core su 80 a metà) torna con i file. Il compilatore scrive `isa` =
   1 (`doc['isa']` dei pickle), come dice la nota "Non ancora alla versione 2".
8. **"ISA v2" nel piano:** `PIANO-v4.md` chiama "ISA v2" lo scambio sovrapposto (r. 282-298), ma r. 396 dice già che
   "ISA v2" resta un nome e che un altro cambio può prendere il numero 2 ("che quando arriva prende il numero dopo"):
   non è un conflitto.

## Rilievi

| # | Voto | Dove | Rilievo | Prova |
| --- | --- | --- | --- | --- |
| B1 | BASSO | `contratti/ISA.md` r. 37-40 | "MISURATO ... con Rn = 256 stanno tutti i core": il memo da cui viene (`BANCO-DIVISO.md` r. 17-19) dice che la parte "un allocatore arriva al massimo dei vivi" è STIMATA. Il fatto è vero (controllo 3), ma l'etichetta non corrisponde alla fonte. Correzione: scrivere da dove viene ("valori vivi MISURATI; allocazione STIMATA") oppure aggiungere al memo l'allocazione vera. | `ISA.md` r. 37 "MISURATO per la versione 2" contro `BANCO-DIVISO.md` r. 17-18 "STIMATO: ... Che un allocatore per parti arrivi al massimo dei valori vivi" |
| B2 | BASSO | `registri_divisi.py` r. 70-92 e r. 94-131; `vivi_b.py` r. 68 | I registri letti e mai scritti (né pipeline, né rete, né host) non sono contati: valgono 0 dal caricamento (§2 punto 1) e occupano un registro per tutto il Vcycle. Sono 1 per core (Gemmini 79, 64 core 2.035; letti da `MUX`, `SEQ`, `ADDC`, `SUB`, `OR`). Nessun effetto sui risultati: il margine minimo 2.048 − Pv − Nv − Hv è 822 (Gemmini, core 0:28) e 796 (64 core, core 0:178). | `orfani.py` e `terzo.py`: "registri letti mai scritti ... totale 79 massimo per core 1" e "totale 2035 massimo per core 1"; margini dal `.tsv` con `awk` |
| B3 | BASSO | `RISULTATI-A4-A2.md` r. 64, 114, 120; `PIANO-v4.md` r. 283, 396 | Citazioni per numero di riga di `ISA.md` che il commit ha spostato. Oggi `ISA.md` r. 123 è `FSHR`/`SLICE` (era la porta della rete, ora r. 142); r. 126 non dice più "Differenza da Manticore: nessuna" (il testo è cambiato, ora r. 148); r. 54-56 sono i parametri (prima "al Vcycle dopo non resta niente in volo", ora r. 70-71); r. 135-136 sono il toro (prima la consegna dell'host, ora r. 158-159); r. 5 e r. 175 (prima `isa` nel JSON, ora r. 14 e r. 199). | `git show dbf4e7d:docs/rtl-fpga/contratti/ISA.md \| sed -n '5p;123,126p;175p'` contro `sed -n '5p;175p' ISA.md` |
| B4 | BASSO | `contratti/ISA.md` r. 3-15 | Regola dei contratti del piano (`PIANO-v4.md` r. 131-134): il thread che non è padrone "alza la versione, scrive il cambio in fondo al file e avvisa tutti i thread aperti". Il cambio è scritto in cima (r. 3-10), non in fondo; e r. 12-13 dice ancora "La versione 1 resta aperta finché nessun altro la usa: fino a quel momento si corregge sul posto", superato dalla v2. L'avviso ai thread non si vede dal commit (non l'ho verificato: non è nel repo). | `PIANO-v4.md` r. 133 "scrive il cambio in fondo al file"; `tail -5 ISA.md` (§8, nessun cambio in fondo) |
| B5 | BASSO | `N4-MEMORIA.md` r. 67-71 ("In breve" punto 2) | La sintesi in cima dice ancora "Con le 2 scritture di `ISA.md` §4 com'è ... Senza cambiare l'ISA resta la variante a frequenza doppia", senza la decisione del 19/12 (scritta solo a r. 310). Regola di `CLAUDE.md`: quando un dato del memo è superato, la sezione in cima si aggiorna nello stesso commit. | `sed -n 67,71p N4-MEMORIA.md`; `git show 34f4103 -- docs/rtl-fpga/n4-memoria/N4-MEMORIA.md` cambia solo r. 310 |
| B6 | BASSO | `registri_divisi.py` r. 1-2, 9-10, 17-18; `vivi_b.py` r. 6 | Testi dei programmi vecchi: `registri_divisi.py` descrive il banco diviso a metà (0..R/2−1 e R/2..R−1), non con Rn = 256 del contratto v2 (i conti per Rn stanno in `rete_parametro.sh`); `vivi_b.py` documenta `[--core fpga:core ...]`, che non esiste. | QA cattura 002: `vivi_b.py ... --core 0:28` esce con 2, "error: unrecognized arguments: --core 0:28" |

Nessun rilievo CRITICO, ALTO o MEDIO. Prima del via libera ho controllato le quattro classi che la skill chiede
(valori sentinella, effetti collaterali, ordine delle chiamate, condizioni allargate): nei programmi Python nessun
argomento di default mutabile e nessun errore ingoiato; negli script `set -euo pipefail` e il controllo
`grep -q 'wen && !wan\[0\]'` che ferma la prova se la variante rotta non è stata fatta.

## Passi della skill e cosa ho fatto

| Passo della skill | Cosa ho fatto |
| --- | --- |
| Preamble | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, `UPGRADE_AVAILABLE 1.113.0.0 1.113.1.0`. I blocchi di aggiornamento e di consenso alla telemetria chiedono `AskUserQuestion`, che qui non c'è (sono un revisore lanciato da un'altra istanza): non chiesti, niente aggiornato e nessun segno creato (restano per la prossima corsa). |
| Step 0 | Base: il padre del commit, `dbf4e7d` (= `origin/claude/agenti`). Nessuna PR. |
| Step 1 | Diff non vuoto (29 file). `BASE_REFRESH` non serve (base = commit). `gstack-contributor-mode detect`: `off`. `gstack-review-log --start review` e `--start edge-case-audit` (token presi prima di leggere il diff). `gstack-review-precision select --all-specialists`: `PR_TYPE: mixed`, `DIFF_LINES: 3260`, `REVIEW_MODE: multi-agent`, 10 specialisti scelti, `edgeCaseAuditMode: subagent`. |
| Step 1.5 + plan-completion | Nessun piano legato (nessuna PR, nessun file `docs/designs/`). Intenzione dal commit e dalla richiesta: contratto v2 con banco diviso (Mirco, 19/12) e misura di Rn. Scope Check sotto. |
| Step 2 | Letti `checklist.md`, `references/blocker-gate.md`, `secondary-flows.md`, `specialist-dispatch.md` e la lista attiva stampata da `select` (stato e dati, confini e contratti, enum e chiamanti, concorrenza, gate, classi di approvazione, python, script). |
| Step 2.5 | Nessuna PR, nessun commento di bot. |
| Step 3 | Letto tutto il diff (i due `.tsv` per righe, controllati con `awk` e con i miei conti). Nessun file non tracciato. |
| Step 3.4 | `gstack-next-version` non serve (nessun file VERSION nel repo). |
| Step 3.5 | `gstack-gate-diff`: `GATE_SUMMARY: listed=2 eligible=2 inspected=2 unread=0 tagged={RH-13:2}`: i due `# noqa: E402` sugli `import` dopo `sys.path.insert` (servono, non tolgono un controllo). `gstack-banned-terms`: nessuna lista. Slop scan: non c'è `bun run slop:diff` nel repo. |
| Step 3.6 | `gstack-learnings-search`: nessuna voce. `cross_project_learnings` non impostato: domanda non fatta (niente `AskUserQuestion`), lasciato com'è. Ricerca sul web: non serviva (fonti tutte nel repo: modello di riferimento, `isa.csv`, risultati). |
| Step 4 | Due passate della checklist sul diff e fuori dal diff (modello di riferimento, `isa.csv`, `a2/conti_a2.sh`, `RISULTATI-A4-A2.md`, `N4-MEMORIA.md`, `PIANO-v4.md`, `REGISTRI.md`). `gstack-approval-classes check --base claude/agenti`: nessuna classe. Riuso del codice: le due raccolte di letture e scritture in `registri_divisi.py` e `vivi_b.py` sono doppie apposta (secondo modo indipendente): nessuna proposta. Documenti vecchi: B3, B5. |
| Step 4.5 (specialisti) | La skill chiede un sottoagente per ognuno dei 10; qui non c'è lo strumento per lanciarli. Li ho applicati io, uno per uno: *api-contract* (il contratto ISA è l'interfaccia: versione alzata, `isa` = 2 nel JSON, compatibilità con `isa` = 1 scritta; citazioni rotte → B3, regola dei contratti → B4); *testing* (banco di prova con prova di controllo che sbaglia; conti con un secondo modo; il secondo modo sul 64 core copriva 200 core su 2.048 → coperti io tutti, controllo 2); *maintainability* (B6); *security* (nessun ingresso da fuori: pickle e FNX-IR locali; `rm -rf $D` solo su cartelle in `/tmp` scelte dallo script; nessun segreto); *performance* (`vivi_b.py` lento ma solo su campione, nessun rilievo); *data-migration*, *design*, *state-machines* (niente dati da migrare, niente interfaccia grafica, niente macchine a stati: non applicabili); *simplification* (nessuna struttura in più); *cross-cutting* (controlli 3 e 8, B2). `SPECIALIST REVIEW: 3 findings (0 critical, 3 informational)` (B3, B4, B6), `PR Quality Score: 8.5/10`. |
| Step 4.7 (QA) | Superficie funzionale (script a riga di comando), su copie in `/tmp/rev-isa2-gstack/`. Tre catture con `gstack-qa-evidence` in `/tmp/rev-isa2-gstack/qa/`: 001 `rete_parametro.sh` uguale (passa), 002 `vivi_b.py --core` (fallisce: B6), 003 `equivalenza_rete.sh` 0 / 31.292 (passa). `materialize`: esito `fail` per la sola 002. Fuori dalle catture, a mano: sintesi Yosys, conti e `vivi_b.py` su Gemmini (uguali). `registri_divisi.py` non rilanciato (compilazione di 34 minuti): conti rifatti dai pickle con tre programmi miei. |
| Step 4.8 (casi limite) | `CODEX_MODE: not_installed`: Codex non c'è, copertura esterna non disponibile. Il controllo dei casi limite Claude (in modalità sottoagente secondo `select`) l'ho fatto io in linea per lo stesso motivo del 4.5: archi che girano intorno al Vcycle (controllo 3), registri letti e mai scritti (B2), scritture della pipeline e della rete nello stesso ciclo e vicino al confine (banco di prova), Rn al limite (128 e 1.024). `EDGE-CASE AUDIT (inline):` B2 e il controllo 3 (nuovi rispetto allo Step 4). |
| Step 5 | Revisione in sola lettura: nessuna correzione (non devo modificare il repo). Tutti i rilievi restano aperti per chi ha fatto il lavoro. Nessuno scartato in passato (`gstack-review-read`: nessun salto per questi file). |
| Step 5.8 | Registro `gstack-review-log` scritto con `completed:false` (specialisti e casi limite non lanciati come sottoagenti), `status: issues_found`, 0 critici, 6 informativi. |

Scope Check: CLEAN (intento: contratto v2 con banco diviso e misura di Rn, decisione di Mirco del 19/12; consegnato:
contratto v2, memo, programmi e risultati; Diff read: full (29 file); cambi di comportamento non dichiarati: nessuno,
il commit cambia solo documenti e programmi nuovi; il compilatore e i modelli non cambiano, come scritto).

Gate edits: 2 listed, 2 read, 0 findings (i due RH-13 sono `# noqa: E402` necessari dopo `sys.path.insert`).

## Exploratory QA and Verification Results

| Campo | Valore |
|---|---|
| Data / ramo / revisione | 19/12/2026 / `claude/agenti` / `34f4103`, albero pulito |
| Chi / permessi / profondità | review; scritture solo in `/tmp/rev-isa2-gstack/`; prova breve (5 minuti, 3 catture) |
| Superfici | script di `banco-diviso/` (riga di comando) |
| Strumenti | Python del venv di fase 2, Yosys 0.72 WASM, Verilator 5.054 |
| Dati | copie in `/tmp/rev-isa2-gstack/banco-diviso`, pickle `/tmp/n4/*/prog.pkl` (solo letti) |
| Budget / tempo / fine | 300 s / circa 15 s / completo |

| Contratto e fonte | Prova | Atteso → visto | Esito |
|---|---|---|---|
| `rete_parametro.sh` rifà `rete-parametro.txt` | cattura 001 | uguale → uguale | pass |
| `vivi_b.py` r. 6 documenta `--core` | cattura 002 | accettato → uscita 2, "unrecognized arguments" | fail (B6) |
| `equivalenza_rete.sh` | cattura 003 | 0 e 31.292 → 0 e 31.292 | pass |

- [checkpoint 002](/tmp/rev-isa2-gstack/qa/exploration-002.json) — dopo la 001 passata, provo l'opzione scritta nel testo di `vivi_b.py`.
- [checkpoint 003](/tmp/rev-isa2-gstack/qa/exploration-003.json) — dopo la 002, il caso più rischioso del Verilog.

Limiti: sintesi, conti e `vivi_b.py` rifatti a mano fuori dalle catture (stessi file); `registri_divisi.py` non
rilanciato (34 minuti), sostituito dai miei conti sui pickle; i pickle li ha salvati lo stesso commit e li ho usati
così come sono (FNX-IR controllati con `sha256sum`).

## Da ricordare (per chi aggiorna)

- Il compilatore v2 dovrà fare un'allocazione sul cerchio del Vcycle: con un'allocazione avida semplice il core 0:79
  di Gemmini usa 1.504 registri della pipeline contro 952 valori vivi al massimo (sta comunque nei 1.792). "Qualche
  registro in più" di `BANCO-DIVISO.md` r. 18 può essere molto più di qualche, con un allocatore semplice; il limite
  vero di un allocatore migliore non l'ho misurato.
