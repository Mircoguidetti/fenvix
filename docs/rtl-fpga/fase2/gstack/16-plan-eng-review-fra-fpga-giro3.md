# Revisione del piano FRA-FPGA (T7), giro 3 — plan-eng-review

- **Skill:** gstack `plan-eng-review` 1.0.0 (gstack 1.111.7.0; l'aggiornamento a 1.112.0.0 è stato offerto dal preambolo e ignorato, come chiesto). Letti per intero: SKILL.md, sections/preamble.md, sections/review-sections.md (1.788 righe), sections/checklist.md, sections/manifest.json.
- **Target:** `docs/rtl-fpga/fase2/FRA-FPGA.md`, repo `/home/claude/fenvix`, ramo `claude/agenti`, commit `c48d67d` (albero pulito). Rilettura delle correzioni del giro 2: `git diff 458397e c48d67d -- docs lab/rtl-fpga/fase2/analisi lab/rtl-fpga/fase2/risultati` (per il piano: `FRA-FPGA.md`, `misura_copia_64_scrivi.py`, `misura_copia_64_dividi.py`, `misura_copia_fpga.py`, `copia-fpga.txt`; gli altri file del diff sono di altri lavori: landing, lavoro comune). Giri precedenti: `gstack/14-…` e `gstack/15-…`.
- **Scope gate:** target nominato dall'utente (eccezione 2): piano B.
- **Modo:** nessuna persona davanti; a ogni punto di approvazione ho preso la raccomandazione: **deciso da Claude, da rivedere**. Nessun file del repo cambiato, niente commit né push, niente `git fetch`. Prove solo in `/tmp/per7c/` con `ulimit -v 4000000`. Processi fermati: nessuno (tutti finiti da soli).
- **Revisore esterno:** lo lancia la sessione principale (vedi "Voce esterna").

## Esito in breve

- **Le correzioni del giro 2 sono giuste.** Tutti i numeri nuovi del piano tornano:
  - I due programmi compatti del 64 core, girati sui Rocket piccolo e grande, danno **cifra per cifra** i numeri della tabella del piano (totali, FPGA più carica, parole scambiate, a F = 2, 4, 8). Quindi la forma compatta è la stessa regola del programma di riferimento, e le righe del 64 core in `copia-fpga.txt` sono uscite di quei programmi (formato identico a quello che stampano).
  - Il pozzo più grande: 4.365 operazioni delle 4.428 sul piccolo, 9.144 sul grande (MISURATO qui, `gruppo_max.py`).
  - Sul 64 core il vertice più grande, memorie comprese, è 39.525 operazioni (MISURATO qui, 141 s). 1.655.839 / 8 = 206.980, quindi "circa 207.000" è giusto. 229.629 / 189.714 = 1,210, quindi "1,21 volte" è giusto.
  - Le altre correzioni (prova delle due corse, guasto della costante della profondità, intestazione, voce B e C dei rischi, descrizione del modo `x0`) sono entrate.
- **Sono quasi complete.** Tre decisioni accettate nel giro 2 (D2, D3, D4-D5) sono entrate solo in parte (rilievi 2, 3, 4 sotto).
- **Rilievi: 0 CRITICI, 0 ALTI, 0 MEDI, 5 BASSI.** Ognuno ha una prova. Nessuno cambia la forma del piano né un numero. Dal mio lato il piano è **pulito** (zero critici e zero alti provati).

## Rilievi

### 1. BASSO — X1: la frase sulla costante della profondità non dice che anche `A*` va estesa alla stessa larghezza
- **Dove:** FRA-FPGA.md righe 67-69: "`… & (A* < profondità) …` (la costante `profondità` larga quanto serve a contenerla …), con `ind_p` e `A*` estesi con zeri alla larghezza più grande se sono diversi".
- **Fatto:** `ult` vuole due argomenti della stessa larghezza (`fnx.py:124-126`: `elif nome in ("eq", "ne", "ult", …): if w != 1 or ws[0] != ws[1]: raise ErroreFnx`). Con profondità 2^w e `A*` larga w bit, la costante ha w+1 bit: `A*` va estesa a w+1 bit solo per il confronto. La frase estende `A*` solo "alla larghezza più grande" fra `ind_p` e `A*`. Il prototipo lo fa giusto (`anticipa_prototipo.py:103-104`: `wm2 = max(larghezza di astar, prof.bit_length())`, `ult` su `est(astar, wm2)` e `const wm2`).
- **Perché è BASSO:** chi segue la frase alla lettera ottiene un `ErroreFnx` alla prima prova, non un errore silenzioso. Basta una parola.
- **Correzione:** "il confronto `A* < profondità` si fa con `A*` e la costante estese a max(larghezza di `A*`, bit della profondità)".

### 2. BASSO — X2: la guardia senza iperarchi è descritta male, e la prova 2 non ha il caso (D2 del giro 2 entrata a metà)
- **Dove:** FRA-FPGA.md righe 93-94: "senza iperarchi … si mettono i vertici in ordine, come fa già `dividi.py` (guardia esistente)". Prova 2 (righe 136-141): nessun caso "senza iperarchi" né "vertici ≤ F".
- **Fatto:** `dividi.py:196-203` non mette i vertici "in ordine": dà ogni vertice al pezzo meno carico per peso (`q = carico.index(min(carico)); carico[q] += p`). Ha anche un ramo a parte `nv <= k` (un vertice per pezzo). Il giro 2 aveva accettato (D2) "senza iperarchi si divide a mano per peso; con vertici ≤ F un vertice per FPGA", più un caso nella prova 2.
- **Prove eseguite (MISURATO, `/tmp/per7c/kh_small.py`, `kh_w.py`):** KaHyPar 1.3.7 con almeno un iperarco va bene anche con pochi vertici: (2, 2), (3, 4), (4, 8), (7, 8), (9, 8) vertici/blocchi, e con pesi molto diversi ((3, 2) pesi 100-1-1; (5, 8) un vertice di peso 1.000). Cade solo con 1 vertice (rc 139), ma con 1 vertice X2 non ha iperarchi (tutti gli iperarchi di X2 hanno almeno 2 pozzi), quindi la guardia del piano basta contro il crash. Il caso `nv ≤ F` non serve per non cadere.
- **Perché è BASSO:** nessun crash possibile con la guardia; "in ordine" alla lettera (un vertice dopo l'altro, a giro) dà solo una divisione meno bilanciata su circuiti piccoli. Il caso nella prova 2 manca, ma i circuiti a caso lo toccano (11 su 1.500 nel giro 2) se il generatore è lo stesso.
- **Correzione:** "come `dividi.py:196-203`: senza iperarchi ogni vertice va alla FPGA meno carica per peso", e nella prova 2 "un circuito senza iperarchi".

### 3. BASSO — X2: numpy del python3 di sistema, non fissato; il resto del compilatore gira nel venv (D3 del giro 2 non seguita)
- **Dove:** FRA-FPGA.md righe 95-98: "numpy del python3 di sistema, perché il venv con KaHyPar non ha numpy; la divisione gira nel venv in un secondo processo, come la misura".
- **Fatto (MISURATO):** il venv non ha numpy (`ModuleNotFoundError`), il python3 di sistema non ha kahypar (`ModuleNotFoundError`), numpy di sistema è 2.5.3 (versione non scritta nel piano). Il compilatore di oggi gira nel venv (`test_compila.py:5`: "Uso (KaHyPar è nel venv …): /home/claude/strumenti/venv/bin/python …"; `dividi.py:108` importa kahypar). X3 chiama `compila.compila`, che usa `dividi` e quindi KaHyPar: anche X3 gira nel venv. Quindi non è "la divisione nel venv in un secondo processo": è il contrario, tutto il compilatore nel venv e un secondo processo python3 di sistema solo per X1 + ipergrafo, con un file pickle fra i due. Il giro 2 aveva accettato (D3) "numpy fissato nel venv (o `array`)", che CLAUDE.md permette senza chiedere (pacchetti Python con versione fissata, solo già compilati).
- **Perché è BASSO:** la correttezza non cambia (le prove del piano lo vedrebbero), ma il piano descrive i processi al contrario e lascia una dipendenza senza versione.
- **Correzione:** o numpy con versione fissata nel venv (`--only-binary :all:`), o la frase giusta: "compilatore nel venv; X1 e l'ipergrafo in un processo python3 di sistema (numpy 2.5.3), passati con un file".

### 4. BASSO — X3: `esporta` deve passare anche da `compila()`, e la prova delle istruzioni con LUT non è entrata (D4-D5 del giro 2 entrate a metà)
- **Dove:** FRA-FPGA.md righe 105-110: "poi `compila.compila` (che fonde le LUT e chiama `compila_k` …), con due aggiunte piccole: `compila_k(..., esporta=…)`".
- **Fatto:** `compila.py:145`: `def compila(W, k=None, L=14, tab=None, disposizione='migliore', k_max=K_MAX, tolleranza=TOLLERANZA, lut=True)`: non ha `esporta`, e chiama `compila_k(W, k, L, tab, disposizione)` (`compila.py:150` e `:160`). L'aggiunta deve toccare anche `compila()`. Il giro 2 (rilievo 5, T5 e D5) chiedeva anche la prova "istruzioni per FPGA con F > 1 uguali a quelle che dà `compila()` sullo stesso FNX_g (LUT presente)": non c'è nelle prove 2-5. Controllato anche: `LUT.fondi` tiene gli stessi numeri delle parole di stato (`lut.py:161`: `W2.stato = copy.deepcopy(W.stato)`, e le istruzioni fuse tengono `rd`), quindi `esporta` costruito prima della LUT resta valido.
- **Perché è BASSO:** dimenticare `esporta` in `compila()` dà un `TypeError` subito. Ora che il piano dice `compila`, la LUT c'è per costruzione; la prova serve solo a fermare un ritorno a `compila_k`.
- **Correzione:** "`esporta` passa da `compila()` a `compila_k`"; nella prova 5 "numero di istruzioni per FPGA confrontato con `compila()` sullo stesso FNX".

### 5. BASSO — Intestazione: il 39.525 è citato come uscita dei programmi del repo, ma non c'è
- **Dove:** FRA-FPGA.md righe 18-21: "**Rocket a 64 core (MISURATO, stessi programmi in forma compatta, `misura_copia_64_scrivi.py` e `misura_copia_64_dividi.py`, stessa uscita):** … il vertice più grande, memorie comprese, è 39.525 operazioni".
- **Fatto:** `copia-fpga.txt` righe 9-14 non hanno il 39.525 (`grep 39525` non trova nulla), e `misura_copia_64_scrivi.py` non stampa la grandezza dei vertici (stampa solo "vertici, iperarchi a, iperarchi b, tempo, picco"). Prima veniva da `gruppo_tutti.py` del revisore del giro 1 (scratch).
- **Prova che il numero è giusto (MISURATO qui):** `/tmp/per7c/gruppo_max.py` (la parte di `misura_copia_64_scrivi.py` fino ai gruppi, più il massimo): "vertice piu grande 39525 pozzi 2 memorie 1", 141 s (`gruppo_max_64.txt`).
- **Perché è BASSO:** il numero è vero; manca solo la fonte nel file dei risultati (regola di CLAUDE.md: lo stato delle prove si legge nel file dei risultati).
- **Correzione:** far stampare a `misura_copia_64_scrivi.py` anche il vertice più grande e aggiungere la riga a `copia-fpga.txt`, oppure citarlo come "MISURATO dal revisore, giro 1 e giro 3 (scratch)".

### Non sono rilievi (controllati)
- "1,56 volte a F = 8 sui Rocket piccoli" (riga 164): il piccolo è 1,568 (1,57 in tabella), il grande 1,555. Arrotondamento, non cambia nulla.
- "MemoryError … corsa del 16/12 non tenuta nei risultati" (riga 36): la frase ora dice da sola che la prova non è nel repo; sotto il mio tetto di 4 GB non posso rifare la corsa a 8 GB. Il piano non dipende da questo numero (la forma compatta è misurata a 2,76 GB).
- Firme di 128 bit della forma compatta: una collisione unirebbe due iperarchi, cambiando solo i pesi di KaHyPar, non le operazioni di ogni FPGA (X3 le prende dai coni veri). Probabilità trascurabile, e la correttezza non dipende da questo.
- Etichetta "dopo X1" nella stampa del modo `x0` di `misura_copia_fpga.py:81`: cosmetica.

## Cosa ho verificato e come (prove in /tmp/per7c)

| Cosa | Programma | Risultato |
|---|---|---|
| Forma compatta = programma di riferimento | `misura_copia_64_scrivi.py` + `misura_copia_64_dividi.py` del repo sui FNX `/tmp/c0/rocket2/rocket.fnx` (sha 4041872d83d8be5f) e `/tmp/c0/grande.fnx` (1a8dfeee7b60d3bd), F = 2, 4, 8 | uguali cifra per cifra a `copia-fpga.txt:2-8`: piccolo 14.076/16.186/19.567, max 7.231/4.928/4.691, parole 177/682/1.253; grande 37.894/44.826/50.632, max 19.604/13.931/12.915, parole 863/2.065/3.490 (`dividi_*.txt`) |
| Vertice e pozzo più grandi | `gruppo_max.py` | piccolo 4.428 (4 memorie), pozzo 4.365; grande 12.847 (8 memorie), pozzo 9.144; 64 core (sha 0875822c8ec822c9) 39.525 |
| KaHyPar con pochi vertici | `kh_small.py`, `kh_w.py` | va bene con ≥ 2 vertici e un iperarco, anche nv < k e pesi sbilanciati; cade solo con 1 vertice (rc 139) |
| Interpreti | `import numpy` nel venv, `import kahypar` nel python3 | tutti e due `ModuleNotFoundError`; numpy di sistema 2.5.3 |
| Contratti | `fnx.py:109-110, 124-126`, `compila.py:77, 145-160`, `dividi.py:196-203`, `lut.py:159-193`, `anticipa_prototipo.py:91-104` | vedi rilievi 1-4 |

Le corse lunghe del 64 core (KaHyPar a F = 4 e 8) non le ho rifatte: come chiesto, le righe di `copia-fpga.txt` tornano con i programmi (stesso formato di stampa, stesso FNX per sha, e i programmi danno i numeri del riferimento sui due Rocket).

## Step 0 — Scope Challenge

**A. Valutazione**
- Cosa esiste già: `compila.compila`/`compila_k`/`scegli_k` (`compila.py:77,139,145`); `LUT.fondi` (`lut.py:133`); `dividi.py` con la guardia (`dividi.py:196-203`); prototipi `anticipa_prototipo.py`, `misura_copia_fpga.py` e ora i due programmi compatti.
- Lavoro minimo: X1-X4 servono tutti; X5 riusa `scegli_k`; X6 è un conto. Niente di nuovo rispetto al giro 2.
- Complessità: 3 file nuovi (`anticipa.py`, `dividi_fpga.py`, `compila_fpga.py`), 2 cambiati (`compila.py`, `calendario.py`), 2 prove nuove: 7 file e 3 moduli nuovi (STIMATO dal piano). La soglia (2 moduli nuovi) scatta.
- Ricerca sul web: Aside assente (`NEEDS_ASIDE: Linux`); nessuno schema nuovo rispetto ai giri 1-2. Search unavailable — proceeding with in-distribution knowledge only.
- TODOS.md: non esiste. Distribuzione: niente da pubblicare.
- Learnings: *Prior learning applied: ipergrafo-compatto-hash-per-operazione (confidence 8/10, from 2026-12-16)*: confermato, la forma compatta dà gli stessi numeri del riferimento sui due Rocket. *Prior learning applied: anticipata-serve-A-stella (confidence 9/10, from 2026-12-16)*: il piano la segue.
- Storia: `git log -- FRA-FPGA.md`: 9120769, 458397e, 2366b60; nessun revert.

**Reality rows**
- premise-table: 12 affermazioni nuove o cambiate controllate. Vere con prova: 64 core 1,124/1,169, 442.031/229.629, 379.428/189.714, 15.452/35.351, 3.548/2.919, 168 s, 2,76 GB, ~5 min (`copia-fpga.txt:9-14`); 1,21 volte (calcolo); 207.000 (calcolo); 39.525 (rifatto, ma fonte citata sbagliata: rilievo 5); 4.365 e 9.144 (rifatti); forma compatta = riferimento (rifatto). Incomplete: frase di `ult` (rilievo 1), guardia (rilievo 2), processi e numpy (rilievo 3), `compila()` senza `esporta` (rilievo 4). unverified=1 (MemoryError a 8 GB, dichiarato nel piano come non tenuto).
- already-done: `origin/claude/agenti` locale = `c48d67d`; `anticipa.py`, `dividi_fpga.py`, `compila_fpga.py` non esistono.
- surface-check: `compila()` non ha `esporta` (rilievo 4); KaHyPar `Hypergraph/Context/partition` usati e provati; numpy assente nel venv (rilievo 3).
- binding-decisions: decisioni del giro 2 (`gstack-decision-search`): D2, D3, D4-D5 entrate a metà (rilievi 2, 3, 4).
- numbers: tutti rifatti o ricalcolati (sopra); la stima resta [estimated].
- deferred-asks: nessuna issue collegata: pass.
- pr-count: niente `.gstack/ship-policy.json`; un ramo, nessuna PR.

```
REALITY: premise-table finding 12 affermazioni, 4 incomplete, 1 fonte sbagliata (39.525), unverified=1 docs/rtl-fpga/fase2/FRA-FPGA.md:20
REALITY: already-done pass nessun codice X1-X4, origin uguale a HEAD c48d67d docs/rtl-fpga/fase2/FRA-FPGA.md:58
REALITY: surface-check finding compila() senza esporta, numpy assente nel venv lab/rtl-fpga/fase2/compilatore/compila.py:145
REALITY: binding-decisions finding D2 D3 D4-D5 del giro 2 entrate a meta docs/rtl-fpga/fase2/FRA-FPGA.md:93
REALITY: numbers pass forma compatta uguale al riferimento, 64 core ricalcolato lab/rtl-fpga/fase2/risultati/copia-fpga.txt:9
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/fase2/FRA-FPGA.md:156
REALITY: pr-count pass un ramo claude/agenti, nessuna PR docs/rtl-fpga/fase2/FRA-FPGA.md:1
```

**B. Selettori di complessità** (decisi da Claude, da rivedere)
- Tagli: nessuno.
- Struttura (`plan-eng-review-structure`): A) disposizione originale (3 moduli) / B) più piccola (X1 dentro `dividi_fpga.py`). **A, deciso da Claude, da rivedere**: X1 è FNX-IR → FNX-IR e ha una prova sua. Pending remedies not decided here: R1-R5.
- Registro: `feature answers: nessun taglio (Claude); structure: A (Claude); accepted scope: X1-X6 come nel piano; pending remedies: R1-R5`.

**C. Rilievi dello scope:** rilievo 5 (fonte del 39.525). Esito: **scope accepted as-is**.

## 1. Architettura
- Confini: invariati dal giro 2 (X1 trasformazione, X2 divisione, X3 compilatore di oggi per FPGA, X4 unione).
- Flusso fra processi: rilievo 3 (il piano descrive i processi al contrario).
```
FNX-IR ──X1 anticipa──▶ FNX-IR' ──X2 ipergrafo (python3+numpy)──▶ pickle ──KaHyPar (venv)──▶ blocchi
   blocchi ──X3 per FPGA: FNX_g ─legalizza─bilancia─compila(esporta)[LUT→compila_k] (venv)──▶ prog_g
   prog_1..F ──X4 unione──▶ programma F>1 (scambi, registri, ingressi) ──▶ modello_rif / C++
```
- Due forme (design-twice): come nel giro 2, scelta A (riusa il compilatore). Segnale rosso n. 4 (*pass-through*): `esporta` attraversa `compila()` → `compila_k` (rilievo 4); accettabile.
- Guasto realistico per percorso nuovo: KaHyPar senza iperarchi (coperto dalla guardia, rilievo 2 solo sulla descrizione); interprete sbagliato per numpy (rilievo 3, visibile subito).
- Esito: rilievo 3 (BASSO). Dispositions: R3 accettato (D3, deciso da Claude, da rivedere).

## 2. Qualità del codice
- Rilievi 1, 2, 4 (frasi incomplete o imprecise). Codice comune: la guardia di `dividi.py:196-203` da riusare (già proposto nel giro 2).
- Dispositions: R1, R2, R4 accettati (D1, D2, D4, decisi da Claude, da rivedere).

## 3. Prove
Framework: CLAUDE.md non ha una sezione Testing; prove = script `test_*.py` in `compilatore/test/` (venv per KaHyPar).
```
PERCORSI DEL CODICE                                        FLUSSI
[+] anticipa.py (X1)                                       [+] compila con F > 1
  ├── anticipabile / catena    [★★★ PROTOTIPO] prova 1       ├── [GAP→prova 3] Rocket F=2,4,8 nel C++
  ├── bypass in ordine         [★★★] guasto in lista 4       ├── [GAP→prova 3] PicoRV32 F=2
  ├── eq con larghezze diverse [★★★] guasto in lista 4       └── [★★ MISURATO] 64 core F=4,8 (copie, parole)
  └── ult con la profondità    [★★★] guasto in lista 4 (aggiunto nel giro 2)
[+] dividi_fpga.py (X2)
  ├── 0 iperarchi              [GAP] caso non nominato in prova 2 (rilievo 2)
  ├── ordine fisso             [★★★] prova 2 "stesso sha256" (aggiunta)
  └── forma compatta           [★★★ RIFATTO] = riferimento sui due Rocket
[+] compila(esporta) + xinvio (X3)  [GAP] istruzioni con LUT non confrontate (rilievo 4)
[+] compila_fpga.py unione (X4)     [★★★ PROTOTIPO giro 1]
```
Prove da aggiungere:
- Prova 2: un circuito senza iperarchi. Value: protects=X2 non muore su circuiti piccoli; fails_when=KaHyPar chiamato senza iperarchi; why_new=non nominato in prova 2; seam=none; no_claim=qualità della divisione.
- Prova 5: istruzioni per FPGA confrontate con `compila()` sullo stesso FNX. Value: protects=numeri di T8 con LUT; fails_when=ritorno a `compila_k` senza LUT; why_new=la correttezza non lo vede; seam=none; no_claim=qualità della LUT.
Regola di regressione: F = 1 non cambia (piano §6), prova già esistente.
Test Plan: `/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261216-180903.md`.
Dispositions: prove accettate (D5, deciso da Claude, da rivedere).

## 4. Prestazioni
- 64 core (MISURATO nel repo): ipergrafo 168 s, 2,76 GB; KaHyPar 305 s (F = 4) e 334 s (F = 8). Il mio `gruppo_max.py` (solo la prima passata) 141 s sotto 4 GB virtuali.
- Le compilazioni per FPGA del 64 core (230.000-440.000 operazioni l'una) restano da misurare (prova 5; rischio già scritto, riga 156-157).
- Rilievi: nessuno nuovo.

## Voce esterna — Independent Plan Challenge
Codex non installato (`CODEX_MODE: not_installed`); l'agente Plan e TaskStop non sono offerti a questo sotto-agente, quindi il ripiego nativo non è disponibile qui. Outside voice unavailable: Codex non installato e agente Plan non offerto. Fix: il revisore esterno indipendente (un'altra istanza di Claude, solo file e domanda) lo lancia la sessione principale, come da CLAUDE.md. (OUTSIDE_VOICE_UNAVAILABLE)

## Decisione ledger (tutte "deciso da Claude, da rivedere"; nessuna nei casi 1-5 di "Autorizzazione": correzioni di un piano già concordato)
- D0 prerequisito `/office-hours` (nessun design doc): B, saltato (come giri 1-2).
- D0b learnings fra progetti (`cross_project_learnings` non impostato): non cambiato, perché toccherebbe la configurazione della macchina; ricerca solo nel progetto.
- D-struttura: A, disposizione originale.
- D1 (R1, BASSO 9/10, `FRA-FPGA.md:67-69`): A) completare la frase (`A*` e costante alla stessa larghezza) / B) lasciare. **A**.
- D2 (R2, BASSO 9/10, `FRA-FPGA.md:93-94`): A) descrizione come `dividi.py` + caso in prova 2 / B) lasciare. **A**.
- D3 (R3, BASSO 9/10, `FRA-FPGA.md:95-98`): A) numpy fissato nel venv / B) frase giusta sui processi con la versione di numpy / C) lasciare. **A** (più semplice: un interprete solo; gratis e annullabile per CLAUDE.md). B va bene uguale.
- D4 (R4, BASSO 9/10, `FRA-FPGA.md:105-110`): A) `esporta` anche in `compila()` + prova delle istruzioni / B) lasciare. **A**.
- D5 (prove): A) aggiungere i due casi della sezione 3 / B) no. **A**.
- D6 (R5, BASSO 9/10, `FRA-FPGA.md:20`): A) riga nel file dei risultati / B) citare come scratch / C) lasciare. **A**.
- TODOS.md: nessuna voce.
- Approval readiness: PASS per D0-D6 (decise da Claude per conto di Mirko, da rivedere).

## NOT in scope
- Scrivere X1-X6: dopo il sì sul piano.
- t_x: fase 3a.
- Compilazioni per FPGA del 64 core: prova 5.
- Rifare KaHyPar sul 64 core: non serve (programmi validati sui due Rocket, formato di uscita identico).

## What already exists
- `dividi.py:196-203` (guardia KaHyPar), `compila()` (LUT poi `compila_k`), `lut.py` (tiene i numeri delle parole di stato), `anticipa_prototipo.py` (estensione giusta per `ult`), `misura_copia_64_*.py` (forma compatta, validata qui).
- Miei programmi scratch in `/tmp/per7c`: `gruppo_max.py`, `kh_small.py`, `kh_w.py`; uscite `scrivi_*.txt`, `dividi_*.txt`, `gruppo_max_64.txt`.

## Modi di guasto
| Percorso | Guasto realistico | Prova | Visibile? |
|---|---|---|---|
| X1 ult | `A*` non estesa alla larghezza della costante | `ErroreFnx` alla costruzione | visibile |
| X2 KaHyPar | 0 iperarchi | guardia nel piano; caso in prova 2 da aggiungere | visibile (crash) se manca |
| X2 processi | numpy assente nel venv | `ModuleNotFoundError` | visibile |
| X3 esporta | `compila()` senza `esporta` | `TypeError` | visibile |
| X3 LUT | ritorno a `compila_k` senza LUT | prova 5 da aggiungere | silenzioso nei numeri di T8, non nella correttezza |
Lacune critiche (nessuna prova, nessun controllo, silenziose sulla correttezza): **0**.

## Parallelizzazione
Corsia A X1 → X2, corsia B X3, poi X4 (come giri 1-2). In pratica un solo Claude: in fila.

## Implementation Tasks
- [ ] **T1 (P3, umano ~10 min / CC ~2 min)**: piano, X1. `A*` e costante alla stessa larghezza. Da: rilievo 1.
- [ ] **T2 (P3, ~10 min / ~2 min)**: piano, X2 e prova 2. Guardia "alla FPGA meno carica per peso" e caso senza iperarchi. Da: rilievo 2.
- [ ] **T3 (P3, ~15 min / ~3 min)**: piano, X2. numpy fissato nel venv, o frase giusta sui processi con la versione. Da: rilievo 3.
- [ ] **T4 (P3, ~10 min / ~2 min)**: piano, X3 e prova 5. `esporta` da `compila()`; istruzioni confrontate con `compila()`. Da: rilievo 4.
- [ ] **T5 (P3, ~15 min / ~5 min)**: `misura_copia_64_scrivi.py` stampa il vertice più grande, riga in `copia-fpga.txt`. Da: rilievo 5.

## Completion summary
- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (PLAN_REALITY sotto), 1 unverified premise
- Architecture Review: 1 issue found
- Code Quality Review: 3 issues found
- Test Review: diagram produced, 2 gaps identified (sono parti dei rilievi 2 e 4)
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review (D0-D6 decise da Claude, da rivedere)
- Outside voice: codex not_installed; agente Plan non offerto → unavailable qui; il revisore esterno lo lancia la sessione principale
- Parallelization: 2 lanes, 2 parallel / 2 sequential
- Lake Score: 6/6

## Suppressed findings
- Nessuno.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`plan-eng-review` outside voice) | Independent 2nd opinion | 4 | unavailable | codex non installato; agente Plan non offerto; revisore esterno lanciato dalla sessione principale |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 4 | issues_open (this run, logged after Read-back) | 4 issues, 0 critical gaps (5 BASSI in tutto con lo Scope Challenge; 0 critici, 0 alti) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; agente Plan non offerto al sotto-agente). Il revisore esterno indipendente lo lancia la sessione principale.
- **VERDICT:** NOT CLEARED — eng review required (issues_open: 5 rilievi BASSI da correggere; per la regola del progetto il giro è pulito: zero critici e zero alti provati).

NO UNRESOLVED DECISIONS

## Revisore esterno (giro 3) e correzioni
- Revisore esterno nuovo (solo file e domanda): **PULITO**, 0 critici, 0 alti, 0 medi, 2 bassi. Ha rifatto la corsa
  intera del 64 core (numeri identici a `copia-fpga.txt`) e misurato da solo il vertice più grande (39.525).
  Rilievi: MB invece di MiB; "vertici in ordine" invece di "alla FPGA meno carica". Corretti.
- I 5 bassi di questa plan-eng-review: corretti nel piano (larghezza di `A*` nel confronto, guardia e sua prova,
  `array` invece di numpy nel compilatore, `esporta` anche in `compila`, prova F = 1 uguale, fonte del 39.525).
- Le correzioni sono solo di testo: si rileggono con la revisione del codice di T7 (giro 1 della review).
- Fine della revisione del piano: giri 2 e 3 puliti.
