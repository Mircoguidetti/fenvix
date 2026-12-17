# plan-eng-review: docs/rtl-fpga/fase2/REGISTRI.md (T3 passo 5, registri oltre 2.048), 17/12/2026

Target fisso: `docs/rtl-fpga/fase2/REGISTRI.md` (piano, non ancora codice). Skill gstack `plan-eng-review` completa
(preamble, preflight, Scope Challenge, sezioni 1-4, outside voice, uscite richieste). Nessun file del repo toccato;
scritto solo in `/tmp/rev_reg2/`. Compilatore a HEAD uguale a fba3cd5 (`git diff --stat fba3cd5 HEAD --
lab/rtl-fpga/fase2/compilatore lab/rtl-fpga/fase1/fnxir` vuoto); FNX del 64 core sha cc58e7341675cf68, come
nell'intestazione della misura.

Decisioni di procedura (deciso da Claude, da rivedere): aggiornamento gstack 1.111.7 -> 1.112.1 saltato (istruzione del
chiamante); learnings solo di progetto, config non cambiata; offerta `/office-hours` saltata (nessun design doc, piano
già scritto); scritture nello stato gstack (`~/.gstack`: test plan, review log) non fatte perché il chiamante permette
solo `/tmp` -> esito "Report-back" (vedi in fondo). Ogni rimedio proposto sotto è "deciso da Claude, da rivedere".

## Prove eseguite (comandi in /tmp/rev_reg2/)
| # | Cosa | Comando | Risultato |
|---|---|---|---|
| P1 | lo script conta come `calendario._registri` | `conta.py`: 300 circuiti a caso (`T.circuito_a_caso`, k 1/2/4/8, L 1/14, LUT sì/no), per ogni core `misura` contro `P.registri_usati` | **1.026 core confrontati, 0 differenze** |
| P2 | caso (a) della prova §3.1 | `/tmp/rev_reg/albero2.py 2500 4 1200` | `ErroreCalendario core 1: 3526 registri` (riprodotto) |
| P3 | composizione del caso (a) | `comp.py 2500 4 1200` | core 1: stato 2, costanti 0, **ingressi 2.500, temporanei 1.024** |
| P4 | l'albero del Rocket | `awk` sul FNX: `mux` con due operandi fra `%1440` (count) e `%3487` (count_2047) | **1.024 foglie, 1 solo selettore** (`%86458`); es. riga 87427 `%86459 = mux 1 %86458 %3487 %3486` |
| P5 | circuito di `prova_scelta_di_k` oggi | `sk.py` | scartati: k 1 (parole), **k 2 `core 0: 3301 registri`**; provati {4: 1103, 8: 553, 16: 278}; scelto k 16 |
| P6 | chi prende oggi il guasto "limite dei registri largo" | `g1.py` (guasto di `test_guasti_compila.py` riga 74 caricato, prove di `test_compila.py` una per una) | solo `prova_scelta_di_k`, con `ErroreISA XOR: registro rd = 2200 fuori 0-2047` |
| P7 | albero da solo (citato nel piano) | `/tmp/rev_reg/albero.py` | compila già oggi (es. k 2 LUT: {0: 1524, 1: 1600}) |

## Risposte alle domande
1. **Diagnosi provata? Sì.** Lo script conta come il compilatore (P1, e 2.604 uguale al messaggio del compilatore sul
   core 28). Le 2.048 parole sono lette dalle foglie di un albero di `mux` (P4). Il §1 regge con un conto: al ciclo 0
   sono vivi insieme tutti gli ingressi (l'host li scrive prima del ciclo 0, ISA §2 passo 4), lo stato e le costanti:
   2.049 + 188 + 29 = 2.266 > 2.048, quindi nessuna allocazione, neanche togliendo tutti i temporanei o con i buchi
   anche sugli ingressi, sta nel core 28 così com'è. Che ingressi e costanti non facciano iperarchi è nel codice
   (`dividi.py`: iperarchi solo per valori con `src in prod`, gli ingressi non hanno produttore).
2. **Piano A corretto rispetto a ISA e codice? Sì, con un rilievo BASSO (R5).** ISA §6 permette lo stesso ingresso in
   più posti; `calendario.serve` (riga 89-90) mette l'ingresso nel core di chi lo legge; il padrone segue il `next`
   (righe 128-135); le righe citate (`sposta.py` 26, 87-89, 97, 130; `compila_fpga.py` 173; `compila.py` 97) sono
   giuste. **Risolve il caso misurato? Non provato, ed è scritto come NON verificato nel piano.** Conto a favore: 1.024
   foglie, ognuna legge 2 contatori diversi (P4): un sottoalbero di 127 nodi (64 foglie, il padre ne ha 255 > S) toglie
   128 ingressi; ne servono 5 (640 ≥ 2.604 − 1.984 = 620) dei 16 possibili, se l'albero sta tutto nel core 28 (non
   verificato: lo dirà la prima corsa, come dice il piano).
3. **Le prove fanno partire il codice nuovo e prendono gli errori? In parte: R1 (MEDIO).**
4. **Differenze volute dichiarate? Quasi: R3 e R4 (BASSI).**
5. **Stima e catena sensate? Sì; R6 (BASSO) sulle ore delle corse.** Catena A2-E in ordine di costo, A2 da misurare
   insieme ad A (giusto: lo scambio dei 2.048 contatori resta), D è l'unica che tocca il contratto.

## Rilievi provati
**R1 — MEDIO. Le prove del §3 non passano mai dal punto di chiamata con lo spostamento, quindi 2-3 guasti del §3.4 non
possono essere presi.**
- Prova: il caso (a) è `sposta=False` (REGISTRI.md riga 72); con `sposta=False` `compila_k` va diretto a
  `_compila_divisione` (`compila.py` righe 87-89): la posizione del riparto rispetto al ramo `sposta` non cambia
  niente, quindi il guasto "riparto fatto dopo lo spostamento invece che prima" (riga 85) passa. I casi (b) e (c)
  usano una `Divisione` fatta a mano, ma `compila_k` fa sempre `dividi` da sé (`compila.py` riga 86): non c'è modo di
  dargli la divisione, quindi (b) e (c) proveranno `registri.py` chiamato a mano, non la chiamata in `compila_k`.
  "`info['div']` non riparata" si vede solo dove `info['div']` viene riusata: `compila(k=None, sposta=True)` (riga
  200) con il k scelto riparato, o F > 1 con `sposta_piu_lente` (`compila_fpga.py` righe 171-174). Nessuna prova del
  §3 è così: in `prova_scelta_di_k` il k riparato (k 2, P5) non è quello scelto (k 16, VCPL 278 contro circa 1.100 o
  più a k 2).
- Rimedio: aggiungere (a) anche con `sposta=True`, un caso `compila(k=None, sposta=True)` dove il k scelto è uno
  riparato, e un caso `compila_fpga` con F = 2 dove una FPGA va riparata; scrivere da dove entrano (b) e (c).

**R2 — BASSO. Come si capisce "pianifica dà l'errore dei registri" nel ramo con lo spostamento non è scritto, e il modo
ovvio raddoppia il calendario quando non c'è errore.**
- Prova: con `sposta=True` il primo `pianifica` è dentro `SP.sposta` (`sposta.py` riga 130); per decidere "prima dello
  spostamento" servirebbe un `_compila_divisione` in più a ogni compilazione con spostamento (F = 1 con k dato, e ogni
  ricompilazione di `sposta_piu_lente`), anche senza errore. Inoltre `ErroreCalendario` ha 4 cause (righe 162, 183,
  252, 299): l'unica differenza è il testo.
- Rimedio: un'eccezione figlia (es. `ErroreRegistri(ErroreCalendario)` con il Piano senza tetto) e "prova, se
  `ErroreRegistri` ripara e riprova", così senza errore il costo resta quello di oggi.

**R3 — BASSO. §2 punto 7 cita la lista sbagliata per F_LARGO.**
- Prova: `SALTATI_ATTESI` (`test_casi_fase1.py` riga 28) riguarda l'ordinatore in fila (`in_fila.ErroreInFila`, righe
  76-80), che il riparto non tocca. La lista che cambia è `non_stanno` di `test_compila_fase1.py` (righe 40-43,
  stampata in `risultati/compilatore.txt` riga 368), che non ha un'asserzione sulla lista (solo `casi_mai`, riga 73).
  Effetto da dichiarare: se F_LARGO ora sta in k ≤ 8, il giro k 16/32/64 (riga 56) per F_LARGO non parte più; la
  copertura di VCPL > 65.535 resta in `test_compila.py` riga 392.

**R4 — BASSO. Il guasto esistente "limite dei registri largo" va riscritto e non è nella lista delle prove da
aggiornare.**
- Prova: il guasto cerca il testo `if n > 2048:` (`test_guasti_compila.py` riga 74); con `tetto` quella riga di
  `calendario.py` (298) cambia, e `carica` si ferma se il testo non c'è una volta sola (righe 151-152). Oggi lo prende
  solo `prova_scelta_di_k` con `ErroreISA` (P6): quando si aggiorna quella prova (§2 punto 7) bisogna tenere un
  controllo che lo prenda ancora.

**R5 — BASSO. Il guadagno conta male le parole di stato (e un caso degli ingressi).**
- Prova: il piano conta "parole di stato lette dal candidato e da nessun altro nodo del core" (riga 45). Ma una parola
  resta nel core se il core è il suo padrone, cioè se lì si calcola il `next`, chiunque la legga (`calendario.py`
  righe 128-130 e 267-268); e se il candidato porta via il `next` mentre altri nodi del core la leggono, nel core
  resta come copia (riga 136). Così pure un ingresso che è anche un'uscita, o che nessuno legge, resta in `c0` (righe
  151-165). Effetto: stima troppo ottimista, più giri (al più 8), nessun programma sbagliato.
- Rimedio: parola di stato tolta solo se nessun altro nodo del core la legge **e** il padrone dopo lo spostamento non è
  il core; ingressi di uscita e non letti esclusi dal guadagno se il core è `c0`.

**R6 — BASSO. Le ore delle corse vere sono sotto il conto.**
- Conto: §3.5 chiede 4 corse (k 80 e k 96, con e senza spostamento) più il C++ a k 80 (50 min). Con il tempo citato
  dal piano, 2.058-2.440 s, cioè 34-41 min a corsa: 4 × 34-41 = 137-163 min, più 50 = 3,1-3,6 h contro le 2,5 h della
  tabella (righe 117). Totale circa 13 h invece di 12: resta dentro la regola 6-24 h. I giri del riparto sul 64 core
  aggiungono calendari non stimati.

Nessun CRITICO, nessun ALTO.

## Scope Challenge
- Già esistente e riusabile: `sposta.taglia` (sottoalberi, gruppi, memoria mai), `dividi.Grafo` (gruppi),
  `calendario._registri` (conto vero), `test_sposta.vecchio_compila` (bit per bit contro un commit), schema dei guasti
  in `test_guasti_sposta.py`. Lavoro minimo: un modulo nuovo, un argomento in `calendario`, una chiamata in `compila_k`.
- Complessità: 3 file cambiati (`calendario.py`, `compila.py`, più eventuali stampe in `mgen.py`,
  `analisi/misura_fra_fpga.py`), 1 modulo nuovo, 2 file di prova: sotto 8 file e 1 sola classe/modulo nuovo -> B
  saltato. Esito: **scope accettato com'è**.
- Ricerca web: non serve (nessun componente nuovo standard); Aside non installato.
- TODOS.md: non esiste nel repo.
- Reality rows:
  - REALITY: premise-table pass 9 premesse controllate (righe citate dal piano, conto del core 28, albero, misura), unverified=2 (piano A basta sul Rocket; causa uguale a F 4 k 256 e k 96: già scritte NON verificato) REGISTRI.md:23-25
  - REALITY: already-done pass nessun `registri.py` né `test_registri.py`; compilatore invariato da fba3cd5 lab/rtl-fpga/fase2/compilatore/compila.py:82
  - REALITY: surface-check pass `pianifica`, `taglia`, `sposta`, `compila_k`, `sposta_piu_lente` esistono con le firme usate dal piano calendario.py:52
  - REALITY: binding-decisions pass il piano non contraddice le decisioni registrate (voce C spostamento, T7) sposta.py:25
  - REALITY: numbers finding ore delle corse sotto il conto (R6); gli altri numeri rifatti (2.604, 2.266, 620, 640) REGISTRI.md:117
  - REALITY: deferred-asks pass nessuna issue collegata; PROGETTO-fase2 T3 passo 5 coperto con la catena (E = salvataggio in memoria) PROGETTO-fase2.md:131
  - REALITY: pr-count pass nessun PR (lavoro su `claude/agenti`, ship-policy assente) REGISTRI.md:1

## 1. Architettura
- Due forme (modulo nuovo): (A) `registri.py` separato che ripara la divisione prima dello spostamento (piano);
  (B) dare a KaHyPar il peso degli ingressi (voce C). A tiene il bit per bit dove non serve, B cambia tutte le
  divisioni: A è la scelta giusta come primo passo; B resta nella catena.
- Segnali: "due modi per una cosa" (taglio in sottoalberi in `sposta.taglia` e in `registri.py`): il piano dice
  "riusa i sottoalberi di `taglia`" ma `taglia` prende solo il pezzo più grande; serve una funzione comune dei
  sottoalberi o una copia dichiarata. Conto dei registri in tre posti (calendario, `analisi/registri.py`, stima in
  `registri.py`): la verità resta il ricalcolo con `pianifica` a ogni giro, quindi va bene. Non sono rilievi provati.
- Flusso:
```
compila(k=None) / compila_fpga(F>1) -> compila_k(W,k)
   dividi -> div
   [nuovo] _compila_divisione(div)  --ErroreRegistri--> registri.ripara(W,div) (<=8 giri: pianifica(tetto=None),
            |                                              candidati, arrivo, nuova Divisione) -> div'
            v                                              --non basta--> ErroreCalendario("riparto dei registri ...")
   sposta? -> compila_spostando(div')  (prova(div') non fallisce più sui registri)
   info['div'] = div'  -> compila(sposta) riga 200 / sposta_piu_lente riga 173 (core_dividi == div'.core)
```
- Guasto realistico in produzione: riparto non deterministico -> `sposta_piu_lente` si ferma con "divisione rifatta
  ... non è quella della scansione" (errore chiaro, non silenzioso).

## 2. Qualità del codice
R2, R5. Errori: i nuovi casi di fallimento hanno un messaggio (piano §2 punto 5).

## 3. Prove
```
CODE PATHS (proposti)                               PROVE DEL PIANO
registri.ripara
  ├── guadagno > 0, scende sotto 2048-M             [a] albero+catene k4, [b] divisione a mano, [c] lettori singoli
  ├── nessun guadagno -> stop                        [GAP] nessun caso dichiarato (F_LARGO solo indiretto)
  ├── 8 giri senza riuscire -> ErroreCalendario      k = 1 (§3.1) ok
  ├── gruppi interi / memoria mai                    §3.3
compila_k: riparto solo con errore, prima di sposta [GAP] sposta=True mai (R1)
info['div'] riparata riusata                         [GAP] k=None con k riparato scelto, F>1 (R1)
nessun errore -> bit per bit                         §3.2 (300 casuali + fase 1)
```
Copertura proposta: 6/9 rami; GAP: 3 (R1, e il caso "nessun guadagno" diretto).
Test plan (non salvato in `~/.gstack`, vedi in fondo):
- Critical: caso (a) con `sposta=True` e con `compila(k=None, sposta=True)` dove il k scelto è riparato.
  Value: protects=riparto prima dello spostamento e info['div'] riparata; fails_when=riparto dopo sposta o div vecchia
  in info; why_new=(a) è sposta=False; seam=none; no_claim=Rocket vero.
- Critical: `compila_fpga` F = 2 con una FPGA da riparare (e `sposta=True`). Value: protects=core_dividi uguale in
  sposta_piu_lente; fails_when=riparto non deterministico o assente nel secondo giro; why_new=nessuna prova F>1;
  seam=none; no_claim=F = 8.
- Edge: candidato senza guadagno (solo temporanei) -> stop al primo giro con il messaggio nuovo. Value: protects=stop
  subito; fails_when=giri inutili o ciclo; why_new=F_LARGO non è asserito; seam=none; no_claim=none beyond protects.
- Tests to retire: nessuna; da aggiornare: `prova_scelta_di_k` (riga 709), guasto `limite dei registri largo` (R4).

## 4. Prestazioni
R2 (calendario raddoppiato se il rilevamento si fa con una chiamata in più), R6. Scala: sul 64 core una corsa
k 80 che si ferma alla FPGA 0 dura 749 s (misura del piano); ogni giro del riparto rifà un `pianifica` di quella FPGA.

## Outside voice
Codex non installato (`CODEX_MODE: not_installed`); la riserva nativa della skill (agente `Plan` in background con
TaskStop) non è disponibile in questa sessione (nessuno strumento Agent). Esito: **outside voice unavailable**
(OUTSIDE_VOICE_UNAVAILABLE). Per CLAUDE.md il revisore esterno (altra istanza di Claude, solo file e domanda) va
lanciato dal chiamante.

## NOT in scope
A2 (albero nella FPGA dei contatori), B, C, D, E: rinviati dal piano con motivo; corse a 64 core: non fatte qui
(divieto del chiamante).

## What already exists
`sposta.taglia`/`sposta.sposta`, `dividi.Grafo`, `calendario._registri`, `test_sposta.vecchio_compila`,
`test_guasti_sposta.py`, `analisi/registri.py` (misura).

## Failure modes
Riparto che non converge (errore chiaro); core d'arrivo oltre P_MAX (ErroreCompila, k saltato o errore); riparto non
deterministico (errore chiaro in `sposta_piu_lente`); ingresso non portato nel core nuovo (preso dal modello contro
l'interprete). Nessun gap critico (nessun guasto silenzioso senza prova).

## Parallelizzazione
Sequential implementation, no parallelization opportunity.

## Implementation Tasks
- [ ] T1 (P2) prove — aggiungere i casi con spostamento, k=None con k riparato, F=2 (R1)
- [ ] T2 (P2) compila — `ErroreRegistri` figlia e prova-ripara-riprova (R2)
- [ ] T3 (P3) piano §2.7 — citare `test_compila_fase1.non_stanno` invece di `SALTATI_ATTESI`; aggiungere guasto R4 (R3, R4)
- [ ] T4 (P3) registri.py — guadagno con padrone e copie (R5)
- [ ] T5 (P3) stima — ore delle corse 3,1-3,6 h (R6)

## Completion summary
- Step 0: scope accepted as-is
- Reality rows: 7/7 (PLAN_REALITY non eseguito: richiede il file nello stato gstack), 2 premesse non verificate (già dichiarate nel piano)
- Architettura 0, Qualità 2 (R2, R5), Prove 3 gap (R1 + caso senza guadagno), Prestazioni 2 (R2, R6; R2 contato una volta)
- TODOS.md: 0 proposte (file assente)
- Failure modes: 0 gap critici
- Outside voice: unavailable (codex non installato, nessun agente Plan)
- Unresolved decisions: 0 (rimedi decisi da Claude, da rivedere)

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (plan-eng-review) | Independent 2nd opinion | 1 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (not persisted) | issues_open | 6 issues (1 MEDIO, 5 BASSI), 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; riserva nativa non disponibile).
- **VERDICT:** 0 CRITICO, 0 ALTO -> PULITO secondo la regola del progetto; eng review non CLEAR per gstack (rilievi medi e bassi aperti).
- PERSISTED: no. PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-17T16:45:00Z","status":"issues_open","unresolved":0,"critical_gaps":0,"issues_found":6,"mode":"FULL_REVIEW","commit":"9f8a84a"}'`

NO UNRESOLVED DECISIONS
