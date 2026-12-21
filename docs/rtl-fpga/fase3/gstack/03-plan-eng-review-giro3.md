# gstack `plan-eng-review` del piano della fase 3 (core RTL ISA v2 + N1), giro 3 (21/12/2026)

- **Piano rivisto (bersaglio fisso):** `docs/rtl-fpga/fase3/PROGETTO-fase3.md`, commit `594d4141`, sha256
  `39dd9be239e1d2aa` (129 righe; le correzioni dei giri 1 e 2 sono nella tabella del §6). Copia del piano
  in fondo, prima del rapporto finale.
- **Domande del giro:** (1) le correzioni del giro 2 sono giuste e complete, senza errori nuovi? (2) il piano intero
  regge contro `contratti/ISA.md` v2 e il codice citato?
- **Chi:** un'istanza di Claude che esegue la skill `plan-eng-review` completa (gstack in `~/.claude/skills/gstack`,
  `SKILL.md` e `sections/review-sections.md` letti per intero). La seconda opinione esterna è fatta a parte da un'altra
  istanza (Codex non è installato).
- **Come è girata la skill:** gli script funzionano (`gstack-skill-start` → `SKILL_START_PROTO: 1`, `SESSION_KIND:
  interactive`; `gstack-slug`, `gstack-plan-reality`, `gstack-review-read`, `gstack-learnings-search`,
  `gstack-decision-search`, `gstack-tasks` rispondono; `gstack-brain-cache`: "brain unreachable", contesto freddo).
  Le domande all'utente della skill (menu del bersaglio, offerta di `/office-hours`, "learnings" fra progetti,
  messaggi di benvenuto, scelta finale del passo dopo) non le ho fatte: sono un'istanza lanciata da un'altra, il
  bersaglio è nominato nella richiesta, e ai punti di decisione ho scelto la raccomandazione, scritto "deciso da
  Claude, da rivedere". Nessuna ricerca sul web: tutto si controlla sul repo.
- **Niente è cambiato nel repo** tranne questo file. Prove e conti in `/tmp/rev-f3-eng3/conti3.py` (fuori dal repo);
  rifatta la compilazione di PicoRV32 del giro 2 (`/tmp/rev-f3-eng2/vcpl_pico.py`). Fuori dal repo la skill ha scritto
  il suo piano delle prove (`~/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261221-125911.md`)
  e la riga del registro delle revisioni.

## Esito: PULITO — 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO

In breve:
1. **Correzioni del giro 2:** tutte e 9 (5 di gstack, 4 del revisore esterno) sono giuste. Una ha un numero che
   non segue la correzione accanto: il costo della lettura con N1 (§2) è ancora fatto con Rocket a k 32, mentre il §1,
   corretto nello stesso giro, cita Rocket a k 64; con k 64 la regola del 10% scritta nel §2 non si può rispettare
   (**B1**).
2. **Errori nuovi:** solo B1.
3. **Piano intero contro ISA v2 e codice:** i tempi del §4, la rete, il banco N4, il trucco di P2 (con padroni,
   copie e arrivi del compilatore vero), la traccia per insiemi e il modello di riferimento tornano. Niente di grave.

---

## Controllo delle correzioni del giro 2 (una per una)

| Rilievo del giro 2 | Correzione nel piano | Giusta e completa? | Prova |
| --- | --- | --- | --- |
| M1 gstack (numeri di PicoRV32 e Rocket non di oggi; "stesso VCPL" senza punto fisso) | r. 25: numeri della fase 2 dichiarati vecchi, quelli di oggi di PicoRV32 citati, sha256 del FNX-IR, k e VCPL scritti a ogni corsa; r. 73 (P2): stesso processo, stesso FNX-IR, k fissato, `_registri` originale e a due parti → stesso VCPL e calendario | **Giusta.** Il commit del convertitore chiesto dal giro 2 non c'è, ma lo sha256 del FNX-IR fissa già l'ingresso | rifatto oggi: `sha256 FNX-IR 42c73f1085104117`, `operazioni FNX-IR 1991`, `k None -> k 8 vcpl 587`, `k 4 -> vcpl 638` (uguale al giro 2); Rocket k 64 VCPL 1.232 in `confronto-verilator-oggi.txt` r. 13; `pianifica` chiama `_calendario` (r. 173) prima di `_registri` (r. 177) |
| B1 gstack (rapporto della lettura N1 solo per i registri; porta non detta) | r. 44-48: "porta una per FPGA, un core alla volta, una parola per ciclo ... 116-385 volte un Vcycle"; N scelto perché N1 costi al più il 10% | **Giusta per la porta, numero vecchio** (B1 sotto) | `conti3.py`: Rocket k 64 VCPL 1.232 → 957,5 Vcycle per lettura |
| B2 gstack (P3 e P6 non rifatti) | P3 5 g, P6 1,5 g, totale 17 g | **Giusta** | 0,5 + 1,5 + 1 + 5 + 3 + 1 + 1,5 + 1 + 2,5 = 17,0 (`conti3.py`); `CONTROLLO.md` r. 196-200: porta 1-2 g, prove 1 g, testi 0,5 g, scrittura 0-0,5 g |
| B3 gstack / B1 esterno (ordine della traccia) | r. 36-41: insieme degli effetti per ciclo, ordinato per (ciclo visibile, core, tipo, registro o indirizzo), coda di L + h_max + 1 cicli | **Giusta** | chiavi uniche per ciclo in un programma valido (ISA §2 punto 5: un effetto in volo per registro; un'istruzione per ciclo per core; casella una volta per Vcycle); il modello di riferimento mette gli effetti al ciclo visibile (`modello_rif.py` r. 462: `scrivi(..., ciclo + 1, c + 1, chi)` per `SEND`; r. 439 `effetti[vis]` per `LST` solo se il predicato è 1) |
| B4 gstack / B2 esterno (O8 non provabile) | r. 107-110: tutti i core con memoria nelle prove; il banco rifiuta `LLD`/`LST` in un core senza memoria, con una prova; O8 vero dopo | **Giusta** | `modello_rif.py` dà W a ogni core (r. 258); il compilatore scrive un solo `W` (`compila.py` r. 173) |
| M1 esterno (generatore filtrato senza istruzioni in volo) | r. 75 (P4): generatore costruito valido e denso, ricontrollato dal modello; soglie di copertura contate dal banco per L 6, 8, 14 | **Giusta** | le soglie si possono raggiungere: con un'istruzione per ciclo, al ciclo t sono in volo quelle emesse da t − L + 1 a t − 1, cioè L − 1 (ISA §2 punto 5), quindi "almeno L − 1 in volo" è il pieno ed è valido con 1.792 registri della pipeline |
| M2 esterno (Rocket k 32 VCPL 1.531 non di oggi) | r. 25 e r. 76: Rocket k 64 VCPL 1.232 dichiarato vecchio, k e VCPL misurati nella corsa | **Giusta** | `confronto-verilator-oggi.txt` r. 13 |

## Controllo del piano intero contro ISA v2 e il codice

- **Tempi (§4).** Banco N4 con lettura sincrona e valore vecchio nello stesso ciclo della scrittura
  (`rf_diviso_rete256_lutram.v` r. 8-9 e 17-18: `if (we) m[wa] <= wd; rd <= m[ra];`, anche nella parte in LUTRAM).
  Pipeline scritta a t + L − 1 → letta nuova da t + L (ISA §1 r. 52-53, §2 r. 63-64); `SEND` scritto a t + L + h →
  visibile da t + L + h + 1 (ISA §4 r. 131-133), e la finestra in volo t + 1 ... t + L + h (ISA §2 r. 72-73) copre
  proprio il ciclo della scrittura; `LST` a t + L − 1 e `LLD` (conto del revisore esterno del giro 2, rifatto: un
  `LST` emesso a s cambia la lettura solo se è in volo a t). Fine del Vcycle: con t + L ≤ VCPL e t + L + h + 1 ≤ VCPL
  ogni scrittura del core cade entro VCPL − 1. Tornano.
- **Parte della rete.** Il banco seleziona la parte della rete con `&ra[10:8]` (r. 38-43), cioè indirizzo ≥ 1.792 =
  R − Rn: uguale all'ISA v2 (ISA §1 r. 43-45). La porta dell'host del §4 (pipeline 0-1.791, rete 1.792-2.047) usa
  `wep`/`wap` e `wen`/`wan` (r. 24-25). Torna.
- **P2 con il compilatore vero.** Il compilatore scrive il padrone di una parola di stato con un nodo `scrivi` (`OR`
  della pipeline, `calendario.py` r. 4 e r. 141-143) nel core del padrone, e le copie con un nodo `copia`, che è un
  `SEND` (r. 5, r. 147-150) verso un registro fisso del core della copia (`_alloca` r. 285-288); gli arrivi sono i
  nodi `invio` (r. 295-296), il registro del `SEND` è `Pn.reg[(z.dest, z.x)]` (`compila.py` r. 75). Quindi la regola
  del piano "padroni e valori della pipeline sotto 1.792, arrivi e copie sopra" è proprio quella che serve all'ISA v2
  (§2 r. 87-88). Costanti e ingressi li scrive l'host (permesso in tutte e due le parti, ISA r. 88-89). Torna.
- **Modello di riferimento.** Il v1 rifiuta `isa` ≠ 1 (`modello_rif.py` r. 59-60): le copie devono cambiare quel
  controllo, e il piano lo dice (P1). La prova citata da riscrivere esiste: `test_modello.py` r. 187 manda un `SEND` a
  `rd=5`, errore in v2. Torna.
- **Numeri citati e trovati uguali:** 26 istruzioni (`isa.csv`, 26 righe); 621.533 cicli e `ok`
  (`confronto-verilator-oggi.txt` r. 6-7); 24.000 cicli di Rocket piccolo, uguali anche all'hash della fase 1 (r. 14
  e 18); 10,5 g e ±30% (`PIANO-v4.md` r. 371 e r. 157); 3 g / 2,5 ore (`RISULTATO-parole-strette.md` r. 58); 799.992
  letture (`BANCO-DIVISO.md` r. 80); O7, O8, O5 (`N4-MEMORIA.md` r. 41, 53-59, 90-91; A4 a 64 KiB,
  `RISULTATI-A4-A2.md` r. 20-22). Verilator 5.054 e firtool ci sono (`verilator --version` → `Verilator 5.054
  2026-11-01`); `installa-rocket.sh` fa anche i FIRRTL di Rocket piccolo (r. 6, r. 73).
- **Confini:** il piano scrive solo in `lab/rtl-fpga/fase3/` e `docs/rtl-fpga/fase3/`; non tocca `n5-clock`,
  compilatore, modelli originali, `PIANO-v4.md`; non rifà il lavoro sul core (N4) né le parole strette. Dopo il
  commit `594d4141` sul ramo remoto è arrivato solo `ae5fe100` (G0 e U0, `lab/rtl-fpga/g0-u0/`), che non tocca file
  del piano.

## Rilievi

Formato di gstack accanto al voto del progetto: `[CRITICAL|INFORMATIONAL] (confidence: N/10) file:riga`.

### B1 (BASSO) — Il costo della lettura con N1 è fatto con Rocket a k 32; con il k 64 citato nel §1 le letture fisse da sole costano il 16% della corsa e la regola del 10% non si può rispettare

`[INFORMATIONAL] (confidence: 9/10)` `PROGETTO-fase3.md` r. 44-48: "La porta è una per FPGA e legge un core alla
volta (una parola per ciclo): leggere tutto, registri e W parole di memoria, costa 116-385 volte un Vcycle (RIPORTATO,
`gstack/02-plan-eng-review-giro2.md` B1). N si sceglie per ogni chip perché le letture con N1 costino al più il 10%
della corsa (STIMATO: per Rocket N di qualche migliaio)"; r. 43-44: letture "ai Vcycle 0, 1, 2, all'ultimo e ogni
N"; r. 25: "Rocket k 64 VCPL 1.232"; r. 76 (P5): Rocket "24.000 cicli come la fase 1".

Il 385 del giro 2 è Rocket a k 32 con VCPL 1.531 (`02-plan-eng-review-giro2.md` r. 135: "rocket k32: ... tutto lo
stato, una porta 385.3x"), un numero che il piano stesso, dopo la correzione M2 del revisore esterno, dichiara vecchio.
Conto (`/tmp/rev-f3-eng3/conti3.py`, rifatto con `awk`): una lettura costa k · (R + W) / VCPL Vcycle, con R = 2.048
(V e C in una parola da 17 bit del banco N4) e W ≥ 16.384 (`compila.py` r. 80-83).

```
pico k8 VCPL 587 (oggi): una lettura = 251.2 Vcycle; 4 letture fisse = 0.2% di 621533 Vcycle
rocket k32 VCPL 1531 (16/12): una lettura = 385.3 Vcycle; 4 letture fisse = 6.4% di 24000 Vcycle; N minimo per il 10%: 12000
rocket k64 VCPL 1232 (18/12): una lettura = 957.5 Vcycle; 4 letture fisse = 16.0% di 24000 Vcycle; N minimo per il 10%: impossibile
```

Quindi: (a) con il k che il piano cita per Rocket, una lettura costa circa 958 Vcycle, fuori dal "116-385"; (b) le
quattro letture fisse (Vcycle 0, 1, 2, ultimo) costano 4 × 957,5 = 3.830 Vcycle su 24.000, il 16%, sopra il 10% prima
ancora di scegliere N; (c) anche a k 32 "N di qualche migliaio" non basta: con le quattro fisse (6,4%) resta posto per
due letture, cioè N ≥ 12.000. PicoRV32 non ha il problema (0,2%).

Perché è solo BASSO: il conto si rifà con k e VCPL misurati nella corsa (il piano lo scrive), il danno è qualche
minuto di simulazione in più su Rocket, e nessuna prova perde forza (il confronto completo a ogni Vcycle resta per
lettura diretta). Ma come è scritta, la regola del 10% su Rocket a k 64 non si può rispettare, e chi esegue deve
cambiarla senza una regola scritta.

**Correzione proposta (deciso da Claude, da rivedere):** nel §2 scrivere la formula del costo, k · (R + W) / VCPL
Vcycle per lettura, con i numeri della corsa; letture fisse al più tre (dopo il Vcycle 0, dopo il Vcycle 1, all'ultimo);
il 10% vale per le letture ogni N; se le letture fisse da sole passano il 10%, si scrive la quota vera con la corsa e
non si aggiungono letture ogni N. Togliere "116-385" e "N di qualche migliaio", o scriverli con il k da cui vengono.

## Cose controllate che tornano (nessun rilievo)
Elencate sopra in "Controllo del piano intero". In più:
- Il nome usato in r. 24 (`calendario._alloca` r. 278-320) e in r. 73 (`calendario._registri`) non è una
  contraddizione: `_registri` (r. 268-270) chiama `_alloca(P, W, True)`; sostituire `_registri` basta, perché
  `_conta_registri` (l'altra chiamata di `_alloca`) serve solo al riparto (`registri.py` r. 8), che parte solo con
  `ErroreRegistri` (`compila.py` r. 100-103).
- Il riparto e lo spostamento di alberi (`compila_spostando`) prendono `ErroreRegistri` come errore
  (`ErroreRegistri(ErroreCalendario)`, `calendario.py` r. 25): se la parte della rete si riempie in una prova di
  divisione, la prova di P2 "stesso VCPL" fallisce in modo visibile, non in silenzio; il piano B di P2 ("k più alto")
  lo copre.

---

## Sezioni della skill

### Scope gate
Bersaglio nominato nella richiesta (percorso del piano): eccezione 2, nessun menu. Bersaglio fisso:
`PROGETTO-fase3.md` al commit `594d4141`.

### Preamble, brain, design doc, learnings
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `BRANCH: claude/agenti`, `SESSION_KIND: interactive`,
  `GSTACK_PLAN_MODE: inactive`, `LEARNINGS: 1 entries loaded`. Due blocchi di benvenuto (lake-intro, first-loop-tip):
  marcatore `.completeness-intro-seen` scritto, nessun link aperto.
- Brain: "brain unreachable; no cache available" → contesto freddo, nessuna domanda (istanza lanciata).
- Design doc e piano CEO: nessuno trovato; offerta di `/office-hours` saltata (bersaglio nominato, istanza lanciata).
- Learnings: 1. **Prior learning applied: modello-cpp-veloce-scrive-subito (confidence 9/10, from 2026-12-21)** —
  usato per controllare che la traccia del modo veloce porti il ciclo calcolato (r. 53-55 del piano: lo fa).
- `cross_project_learnings`: `false`, nessuna domanda.
- Storia (`git log -- <file citati>`): il piano ha 3 commit (`c4c56f5e`, `1b7ba910`, `594d4141`); nessun revert.

### Step 0: Scope Challenge

**A. Valutazione.**
- *Cosa risolve già ogni pezzo:* banco N4 (riuso diretto), ALU di `corsia.v` (riuso delle espressioni), modelli v1
  (copiati e portati alla v2), compilatore v1 (usato da fuori), `test_fuzz.py` (base del generatore), banchi della
  fase 1-2 per PicoRV32 e Rocket. Il piano li elenca nel §1 con il modo d'uso.
- *Lavoro minimo:* il core non esiste; le copie dei modelli sono chieste dal coordinatore (non toccare gli
  originali). Non vedo pezzi da togliere senza perdere la prova "ciclo per ciclo".
- *Complessità:* file nuovi STIMATI ≥ 8 (copie di modello Python e C++, file di P2, core RTL in più moduli, banco
  C++, generatore, guasti, testi di N1) e ≥ 2 moduli nuovi (core, banco). La porta B scatta.
- *Ricerca:* precedenti del repo bastano (Verilator, ctypes, banchi della fase 1-2); nessuna ricerca sul web.
- *TODOS.md:* non esiste nel repo; niente da incrociare.
- *Completezza e distribuzione:* nessun artefatto da pubblicare; tutto resta in `lab/` e `docs/`.

**Righe di realtà** (`gstack-plan-reality rows --phase eng`, tier 1; tier 2: nessuna scope rilevata):

| Premessa | Affermazione | Prova (file:riga) | Esito |
| --- | --- | --- | --- |
| ISA v2 divide i registri a 1.792 | pipeline 0 ... R − Rn − 1, rete sopra | `ISA.md` r. 43-45, 87-88 | vera |
| Compilatore e modelli ancora v1 | scrivono / vogliono `isa` = 1 | `compila.py` r. 173; `modello_rif.py` r. 59-60; `ISA.md` r. 215-217 | vera |
| Banco N4 a lettura sincrona, 4 letture, parte rete a 1.792 | — | `rf_diviso_rete256_lutram.v` r. 8-9, 17-18, 24-26, 38-43 | vera |
| Calendario fatto prima dei registri | — | `calendario.py` r. 173-177 | vera |
| Modo veloce scrive alla fine del ciclo di emissione | — | `motore.cpp` r. 7-9 | vera |
| PicoRV32 oggi 1.991 operazioni, k 8, VCPL 587 | — | rifatto oggi, appendice | vera |
| Rocket k 64 VCPL 1.232, 24.000 cicli | — | `confronto-verilator-oggi.txt` r. 13-14 | vera (fase 2, dichiarata vecchia) |
| Lettura N1 "116-385 volte un Vcycle" | — | `02-plan-eng-review-giro2.md` r. 135 (k 32) contro r. 25 del piano (k 64) | **rilievo B1** |
| N1 2,5-4 g, porta 1-2 g | — | `CONTROLLO.md` r. 188, 197 | vera |

```
REALITY: premise-table finding 9 premesse, 8 vere, 1 rilievo (B1), unverified=0 docs/rtl-fpga/fase3/PROGETTO-fase3.md:46
REALITY: already-done pass dopo 594d4141 sul remoto solo ae5fe100 (lab/rtl-fpga/g0-u0), nessun file del piano; nessun core RTL esistente docs/rtl-fpga/fase3/PROGETTO-fase3.md:30
REALITY: surface-check pass --all-specialists esiste (review/SKILL.md r. 124, giro 2); verilator --version 5.054; installa-rocket.sh fa i FIRRTL (r. 6, 73) docs/rtl-fpga/fase3/PROGETTO-fase3.md:71
REALITY: binding-decisions pass decisioni registrate: giri 1 e 2 (FULL_REVIEW); decisioni del coordinatore (copia del modello in fase3, niente n5-clock) rispettate docs/rtl-fpga/fase3/PROGETTO-fase3.md:4
REALITY: numbers finding conti rifatti in due modi (conti3.py e awk): totale 17,0 g giusto; costo N1 con k 64 = 957,5 Vcycle, fuori dal 116-385 docs/rtl-fpga/fase3/PROGETTO-fase3.md:46
REALITY: deferred-asks pass nessuna issue collegata; le richieste del coordinatore (copia v2 del modello C++, non toccare n5-clock, niente lavoro sul core gia fatto) sono tutte nel piano docs/rtl-fpga/fase3/PROGETTO-fase3.md:3
REALITY: pr-count pass nessuna PR: commit e push su claude/agenti dopo ogni parte, nessuna .gstack/ship-policy.json docs/rtl-fpga/fase3/PROGETTO-fase3.md:89
```

**B. Complessità.** ≥ 8 file e ≥ 2 moduli nuovi: domanda di struttura `plan-eng-review-structure`. Disposizione
originale: copie dei modelli in `fase3/modello/`, file di P2, core RTL (core, rete, porta host, macchina NX × NY), banco
C++, generatore, guasti. Disposizione più piccola che tiene tutte le promesse: nessuna (la copia dei modelli è chiesta,
il core e il banco servono, la porta dell'host è già dentro le porte del core). **Scelta: disposizione originale
(deciso da Claude, da rivedere).** Registro: `feature answers: nessun taglio proposto; structure: A (originale,
deciso da Claude); accepted scope: piano com'è; pending remedies: R1`.

**C. Rilievi dello Scope Challenge:** nessuno oltre a B1 (che è anche un rilievo di prestazioni, sotto). Esito:
**scope accepted as-is**.

### 1. Architettura
- Confini: core RTL ↔ banco (porta dell'host, segnali di scrittura per la traccia), banco ↔ copia v2 del modello C++
  (stesso processo), compilatore v1 ↔ file di P2 (sostituzione nel solo processo). Nessuna dipendenza nuova fuori dal
  repo; nessun segreto, nessun invio fuori.
- Flusso dei dati (diagramma sotto) e punto singolo di guasto: la porta N1 è una per FPGA (scelta scritta, B1 ne
  rifà il costo).
- *Due forme (design-twice).* Forma scelta: porta dell'host che usa le porte del core a motore fermo (§4). Seconda
  forma: porta dedicata con porte in più sulle memorie (nessuna porta libera sulla URAM, `CONTROLLO.md` r. 29: NON
  VERIFICATO) o il programma di "scarico" con `XSEND` (`CONTROLLO.md` r. 203-206). La scelta nasconde di più dietro
  meno: nessuna porta nuova, una sola regola ("solo a motore fermo"). Giusta.
- *Otto segnali rossi:* (8) "lista tenuta a mano": il decodificatore del core RTL non è detto fatto da `isa.csv`, come
  chiede l'ISA per assemblatore e modelli (`ISA.md` r. 9-10); le prove dirette di ogni istruzione con programmi
  codificati dall'assemblatore lo prendono, quindi non è un rilievo (appendice, rilievi tolti). (5) "due padroni": due
  copie del modello (v1 originale e v2 in `fase3/`) — voluto dal coordinatore, con il piano B scritto. Nessun altro.
- Rilievi: nessuno. **Dispositions:** nessuna.

### 2. Qualità del codice
- Organizzazione: tutto in `lab/rtl-fpga/fase3/`, ALU ripresa da `corsia.v` (citata), banco N4 usato dal suo posto.
- Codice comune: l'ALU di `corsia.v` (r. 163-190) e quella del core sono due chiamanti veri delle stesse espressioni;
  il piano le "riprende" invece di farne un modulo comune. Va bene: `corsia.v` è un percorso di prova con indirizzi da
  12 bit e `SET` a 16 bit nei campi a, b (r. 168), contratti diversi; un modulo comune legherebbe due progetti senza
  risparmio provato.
- Casi limite e errori: L < 6, parametri diversi, `LLD`/`LST` in core senza memoria, comando a motore in corsa: tutti
  rifiutati con prova (§2, §4, P6).
- Rilievi: nessuno. **Dispositions:** nessuna.

### 3. Prove
Quadro di gstack (cartelle di prova esistenti: `fase2/motore/test/`, `fase2/modello/test/`, `corsia-calendario/`;
il core non esiste, i rami sono proposte):

```
CODE PATHS (proposti)                                   USER FLOWS
[+] fase3/modello (copie v2)                            [+] Chip veri sul core RTL
  ├── [★★★ PIANO] regola v2 + prove v1 riscritte + guasti  ├── [★★★ PIANO] PicoRV32 fino a "ok" — P5
  └── [★★  PIANO] traccia del modo veloce (ciclo calcolato)└── [★★  PIANO] Rocket piccolo 24.000 cicli — P5
[+] file di P2 (registri a due parti)                   [+] Porta dell'host (N1)
  └── [★★  PIANO] stesso VCPL/calendario + modello = interprete ├── [★★★ PIANO] lettura = modello, scrittura e rilettura, fotografia — P6
[+] core RTL                                               └── [★★  PIANO] comando a motore in corsa → errore — P6
  ├── [★★★ PIANO] 26 istruzioni, valori limite — P4
  ├── [★★★ PIANO] tempi t + L, t + L + h + 1, L − 1 in volo, LLD dopo LST — P4 (soglie)
  ├── [★★★ PIANO] rete x, y, giro del toro, asserzione sugli scontri — P4
  ├── [★★  PIANO] rifiuto di parametri, L < 6, LLD/LST senza memoria — P4
  └── [★★  PIANO] guasti apposta, tutti presi — P7
[GAP→piccolo] costo delle letture N1 non legato a k e VCPL misurati (B1)

COVERAGE: 13/14 rami con una prova nel piano | GAP: 1 (B1, prestazioni, non correttezza)
```
- Regola di regressione: i modelli v1, il compilatore e gli interpreti originali non si toccano, quindi nessun
  comportamento esistente è a rischio; le prove v1 si ricopiano.
- Prove nuove da aggiungere: nessuna (B1 è un conto da scrivere con la corsa, non una prova).
- Prove rese inutili: nessuna.
- Piano delle prove di gstack scritto in `~/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261221-125911.md`.
- **Dispositions:** nessun rilievo nuovo.

### 4. Prestazioni
- B1 (sopra): scala 957,5 Vcycle per lettura N1 su Rocket a k 64 (1,18 milioni di cicli del motore per lettura).
- Confronto completo a ogni Vcycle per lettura diretta: PicoRV32 a k 8 = 8 × 18.432 = 147.456 parole per Vcycle,
  621.533 Vcycle → circa 9,2 · 10^10 parole confrontate (STIMATO, conto); Rocket a k 64: 1,18 milioni di parole per
  Vcycle × 24.000. Sono confronti di memoria in memoria nello stesso processo; la velocità vera di Verilator su questo
  core non è misurata (non esiste ancora): nessun numero inventato. Il piano B di P5 (meno cicli, Verilator a più
  thread) copre il caso lento.
- Traccia: niente file (34 GB evitati, r. 50-51). Giusto.
- **Dispositions:** B1 → R1, deciso da Claude, da rivedere.

### Voce esterna
Codex non è installato. La seconda opinione indipendente la fa un'altra istanza di Claude, lanciata a parte con solo i
file e la domanda (regola di `CLAUDE.md`); non è in questo rapporto. Stato qui: **unavailable (codex non
installato), fatta a parte**.

### Decisioni finali
TODOS.md: None (il repo non ha `TODOS.md`; B1 è una correzione del piano, non un rinvio).

## Registro delle decisioni

### R1: come scrivere il costo e la regola delle letture N1 (§2)
Finding: B1, BASSO / INFORMATIONAL, confidence 9/10, `PROGETTO-fase3.md` r. 44-48, gstack giro 3
Plan baseline: "116-385 volte un Vcycle"; letture ai Vcycle 0, 1, 2, ultimo e ogni N; N per il 10% (correzione del giro 2)
Runtime evidence: `conti3.py` e `awk`: Rocket k 64 VCPL 1.232 → 957,5 Vcycle per lettura; 4 fisse = 16,0% di 24.000
Comparison grid:

| Scelta | Ora | A | B |
| --- | --- | --- | --- |
| R1 costo e regola N1 | numero fisso 116-385, 4 letture fisse, N per il 10% | formula k · (R + W) / VCPL con i numeri della corsa; al più 3 letture fisse; 10% per le letture ogni N; se le fisse passano il 10% si scrive la quota vera e niente letture ogni N | lasciare il testo com'è |

Question D1: Il costo della lettura N1 nel §2 è fatto con Rocket a k 32; con k 64 la regola del 10% non si può
rispettare. Raccomandazione: A, perché lega il numero alla corsa vera e toglie una regola impossibile, con 3 righe di
testo. Pro di A: regola sempre rispettabile, numero giusto per ogni k. Contro di A: nessuno visibile. Pro di B: niente
da scrivere. Contro di B: chi esegue P5 su Rocket a k 64 deve rompere una regola scritta.
Header: Costo letture N1
Options:
A) Formula e regola nuova (recommended)
Formula del costo con i numeri della corsa, al più 3 letture fisse, 10% sulle letture ogni N, quota vera scritta se le fisse passano il 10%. Lavoro: 3 righe nel §2; rischio nullo.
B) Lasciare com'è
Testo invariato; il conto si rifà nella corsa. Rischio: regola del 10% impossibile su Rocket a k 64.

State: approved
Actual answer: A — deciso da Claude, da rivedere (istanza lanciata, regola di `CLAUDE.md` sui punti di approvazione)
Accepted scope: la correzione del §2 di B1, da fare da chi possiede il piano (questo rapporto non modifica il piano)
History: nessuna

Approval readiness: PASS (R1: A, deciso da Claude, da rivedere)

## Cosa NON è in scopo (considerato e lasciato fuori)
- Misura della velocità di Verilator sul core: il core non esiste; la misura viene con P4-P5.
- Un modulo comune fra l'ALU di `corsia.v` e quella del core: contratti diversi (sezione 2).
- Rifare il FNX-IR di Rocket per un k di oggi: il piano lo misura nella corsa (P0, P5).

## Cosa esiste già (riuso)
Tabella del §1 del piano, controllata riga per riga (sezione "Controllo del piano intero"): banco N4 usato dal suo
posto; ALU di `corsia.v` ripresa; modelli v1 copiati; compilatore v1 usato da fuori; `test_fuzz.py` come base;
banchi della fase 1-2. Nessuna ricostruzione di qualcosa che esiste.

## Diagramma

```
 FNX-IR (sha256) ──> compilatore v1 + _registri a due parti (P2) ──> .fnxp (isa 2, Rn 256)
                                                                       │
                       ┌───────────────────────────────────────────────┴──────────────┐
                       v                                                              v
         banco Verilator (P4)                                            copia v2 del modello C++ (P1)
   porta host N1 (a motore fermo): carica, ingressi                   modo controllato (Vcycle 0) / veloce
                       │                                                              │
                       v                                                              v
     core RTL NX × NY (P3): pipeline L, banco N4, rete, URAM          effetti con ciclo visibile calcolato
     segnali di scrittura (wep/wen, memoria, caselle)                                 │
                       │                                                              │
                       └──────> confronto per ciclo: insiemi ordinati (ciclo, core, tipo, reg/ind) <──┘
                       └──────> fine Vcycle: stato completo per lettura diretta == modello
                       └──────> Vcycle fissi e ogni N: stato letto con N1 == modello   (costo: B1)
```

## Modi di guasto

| Percorso | Guasto realistico | Coperto da | Visibile? |
| --- | --- | --- | --- |
| P2, registri a due parti | la parte della rete si riempie (copie + arrivi > 256) | `ErroreRegistri` → errore; piano B k più alto | sì, errore |
| Copia v2 del modello | la copia importa ancora il v1 originale | il v1 rifiuta `isa` = 2 (`modello_rif.py` r. 59-60) | sì, errore |
| Traccia del modo veloce | ciclo preso dal modello invece che calcolato | confronto per ciclo con il core: differenza su ogni scrittura | sì |
| Core RTL, tempi | scrittura un ciclo prima o dopo | traccia per ciclo + soglie di copertura a L 6, 8, 14 | sì |
| Rete | due messaggi sullo stesso collegamento | asserzione del banco (§4) + modello | sì |
| Porta N1 | comando a motore in corsa | errore leggibile, prova in P6 | sì |
| Letture N1 | durata della corsa di Rocket oltre il previsto | B1 (conto da scrivere) | sì, tempo |

Buchi critici (senza prova, senza errore e in silenzio): **0**.

## Lavoro in parallelo

| Passo | Moduli | Dipende da |
| --- | --- | --- |
| P1 copie dei modelli | `fase3/modello/` | P0 |
| P2 programmi v2 | `fase3/` (file di P2) | P1 |
| P3 core RTL | `fase3/` (RTL) | P0 |
| P4 banco | `fase3/` (banco) | P1, P3 |
| P5 chip veri | banco | P2, P4 |
| P6 N1, P7 guasti | RTL e banco | P4 |

Corsia A: P1 → P2. Corsia B: P3 (indipendente fino a P4). Poi P4 → P5 → P6 → P7 → P8 in fila. Nessun modulo comune
fra A e B. Il piano li fa in fila (una revisione per parte): è una scelta lecita, solo più lunga.

## Compiti

## Implementation Tasks
Synthesized from this review's findings. Each task derives from a specific
finding above. Run with Claude Code or Codex; checkbox as you ship.

- [ ] **T1 (P3, human: ~15min / CC: ~3min)** — piano §2 — scrivere la formula del costo N1 e la regola nuova delle letture
  - Surfaced by: Prestazioni — B1 (r. 44-48)
  - Files: `docs/rtl-fpga/fase3/PROGETTO-fase3.md`
  - Verify: rileggere il §2; il conto k · (R + W) / VCPL con k 64, VCPL 1.232 dà 957,5

_No new tasks from Architettura, Qualità del codice, Prove._

## Decisioni non risolte
Nessuna (R1 deciso da Claude, da rivedere).

## Riepilogo
- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 righe applicabili scritte (`PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=0 verdict=complete`), 0 premesse non verificate
- Architecture Review: 0 issues found
- Code Quality Review: 0 issues found
- Test Review: diagramma fatto, 1 gap (B1)
- Performance Review: 1 issue found (B1)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: None
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (non installato); seconda opinione fatta a parte da un'altra istanza di Claude
- Parallelization: 2 corsie, 2 in parallelo / 5 in fila
- Lake Score: 1/1

Rilievi per voto in questo giro: **0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO**. Giri: 3 (giro 1: 0/0/5/5; giro 2:
0/0/1/4; giro 3: 0/0/0/1). Esito del giro 3: **PULITO**.

## Rilievi tolti (sotto la soglia di prova)
- (confidence 4/10) Il decodificatore del core RTL non è detto fatto da `isa.csv` (`ISA.md` r. 9-10 lo chiede per
  assemblatore e modelli, non per il core). Le prove dirette di ogni istruzione, codificate dall'assemblatore, prendono
  ogni differenza: nessun danno provato.
- (confidence 4/10) Nelle prove a caso di P4 (pochi Vcycle, VCPL piccoli) le letture N1 fisse costano molte volte la
  corsa (per esempio 16 core, VCPL 100: 16 × 18.432 / 100 ≈ 2.949 Vcycle per lettura). La regola del 10% è scritta
  "per ogni chip", W si può costruire piccolo per i banchi di P4, e il tempo vero non è misurato: nessun danno provato.
- (confidence 3/10) Il push su `claude/agenti`, ramo condiviso, non dice "git pull prima, fermarsi se c'è un conflitto"
  (condizione 3 del coordinatore, per i file comuni). Il piano non scrive in file comuni, quindi l'unione è sempre
  pulita: nessun danno provato.

## Appendice: prove e comandi
```
$ cd /tmp && /home/claude/strumenti/venv/bin/python /tmp/rev-f3-eng2/vcpl_pico.py      (FNX-IR di oggi, 12:18)
sha256 FNX-IR 42c73f1085104117
operazioni FNX-IR 1991
k richiesto None -> k 8 vcpl 587 W 16384
k richiesto 4 -> k 4 vcpl 638 W 16384
$ python3 -I /tmp/rev-f3-eng3/conti3.py
pico k4 VCPL 635 (17/12): una lettura = 116.1 Vcycle; 4 letture fisse = 0.1% di 621533 Vcycle; N minimo per il 10%: 1170
pico k4 VCPL 638 (oggi): una lettura = 115.6 Vcycle; 4 letture fisse = 0.1% di 621533 Vcycle; N minimo per il 10%: 1166
pico k8 VCPL 587 (oggi): una lettura = 251.2 Vcycle; 4 letture fisse = 0.2% di 621533 Vcycle; N minimo per il 10%: 2558
rocket k32 VCPL 1531 (16/12): una lettura = 385.3 Vcycle; 4 letture fisse = 6.4% di 24000 Vcycle; N minimo per il 10%: 12000
rocket k32 VCPL 1493 (17/12): una lettura = 395.1 Vcycle; 4 letture fisse = 6.6% di 24000 Vcycle; N minimo per il 10%: 12000
rocket k64 VCPL 1232 (18/12): una lettura = 957.5 Vcycle; 4 letture fisse = 16.0% di 24000 Vcycle; N minimo per il 10%: impossibile
totale stime: 17.0
$ awk (secondo modo, k · 18.432 / VCPL)
k 32 VCPL 1531: 385.3 Vcycle per lettura, 4 fisse 6.42% della corsa
k 64 VCPL 1232: 957.5 Vcycle per lettura, 4 fisse 15.96% della corsa
$ verilator --version (con ambiente.sh)   → Verilator 5.054 2026-11-01 rev v5.054
$ git fetch origin claude/agenti; git log 594d4141..origin/claude/agenti --stat   → solo ae5fe100 (lab/rtl-fpga/g0-u0/)
$ tail -n +2 contratti/isa.csv | wc -l   → 26
```

## Copia del piano rivisto (commit 594d4141, invariata)

```markdown
# Fase 3, parte gratis: core del motore in RTL (ISA v2) provato con Verilator, più N1 (21/12/2026)

Richiesta: Mirco, 21/12 12:07 UTC, nel progetto ("Sì, i due thread non si sovrappongono... Puoi farli partire"), con
il punto da chiarire che il modello C++, il compilatore e il modello di riferimento sono ancora all'ISA v1: il modello
si porta alla v2 **con una copia in `lab/rtl-fpga/fase3/`**, senza toccare l'originale. Costo 0 €, su questa macchina
(4 core, 15 GB). Niente sintesi (se serve, mi fermo e chiedo). Scrivo solo in `lab/rtl-fpga/fase3/` e
`docs/rtl-fpga/fase3/`; non tocco `n5-clock`, né i file di motore, compilatore o interprete.

**Cosa vendiamo e a chi (`PIANO-v4.md` §2):** ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup
di chip (RISC-V, IA) che usano Verilator e non comprano emulatori. Qui non ci sono numeri di mercato: solo il core.

Etichette: MISURATO (misurato da noi), STIMATO (calcolo o giudizio nostro), RIPORTATO (altro file del repo o fonte
terza), DICHIARATO (detto da un venditore o da una macchina, non controllato).

## 1. Cosa esiste già (cercato nel repo prima di proporre)

| Cosa | File | Come lo uso |
| --- | --- | --- |
| Contratto ISA v2 (banco diviso, Rn = 256) | `docs/rtl-fpga/contratti/ISA.md`, `isa.csv` | il core lo esegue; non lo cambio (padrone: fase 2, cambio v2 fatto da N4) |
| Banco dei registri diviso, scelto e provato | `lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v` (4 RAMB36 + rete in LUTRAM, 799.992 letture uguali al modello, RIPORTATO da `n4-memoria/BANCO-DIVISO.md`) | lo uso così com'è, dal suo posto, senza copiarlo né cambiarlo |
| Memoria del core: O7 (lr10 così com'è non sta in 64 KiB; ci sta con la soluzione A, banco di prova a 64 KiB, confermata dalla corsa A4), O8 (memoria dati solo in 1 core su N, sì di Mirco 18/12), O5 (programma condiviso: no per ora) | `docs/rtl-fpga/n4-memoria/N4-MEMORIA.md`, `RISULTATI-A4-A2.md` | W resta ≤ 32.768 parole (2 URAM); memoria dati come parametro per core (O8), programma uno per core (O5 no) |
| Modello Python di riferimento v1 | `lab/rtl-fpga/fase2/motore/modello_rif.py`, `isa.py`, prove in `motore/test/` (27 prove, 67 guasti) | copia in `fase3/modello/` e porta alla v2 |
| Modello C++ v1 (controllato + veloce) | `lab/rtl-fpga/fase2/modello/motore.cpp`, `veloce.py`, `esporta.py`, `corri.cpp`, prove in `modello/test/` | copia in `fase3/modello/` e porta alla v2; aggiungo la traccia degli effetti ciclo per ciclo |
| Compilatore v1 (scrive `isa` = 1; sceglie i registri dei `SEND` senza guardare la parte) | `lab/rtl-fpga/fase2/compilatore/` (`calendario._alloca` r. 278-320) | usato da fuori, non cambiato: un file mio sostituisce, solo nel mio processo, la scelta dei registri con una a due parti (§3, P2) |
| Programmi veri e banchi | `fase2/modello/prova_pico_cpp.py`, `prova_rocket_cpp.py`, `fase1/banco/`, `installa.sh`, `installa-rocket.sh` | PicoRV32 e Rocket piccolo. I numeri dei file della fase 2 (PicoRV32 k 4 VCPL 635; Rocket k 64 VCPL 1.232, RIPORTATO da `t8-pico-oggi.txt` e `confronto-verilator-oggi.txt`) non valgono più per oggi: il convertitore lo sta cambiando il thread N5 (oggi PicoRV32 dà 1.991 operazioni, k 8, VCPL 587, RIPORTATO da `gstack/02-plan-eng-review-giro2.md` M1). In P2 e P5 scrivo per ogni corsa lo sha256 del FNX-IR, k e VCPL misurati |
| ALU dell'ISA in Verilog, con banco che confronta ogni scrittura e il suo ciclo e 9 guasti | `lab/rtl-fpga/corsia-calendario/registri/corsia.v`, `tb_corsia.sv`, `guasti_corsia.py` | è un percorso dei dati di prova per la corsia veloce (non il core: niente `LLD`/`LST`, indirizzi da 12 bit); riprendo le espressioni della sua ALU (r. 160-185) nel core e lo cito |
| Generatore di programmi a caso | `lab/rtl-fpga/fase2/modello/test/test_fuzz.py` | base del generatore di P4: lo copio e lo cambio per avere programmi v2 validi |
| Parole strette (CPU, giro 5) | `docs/rtl-fpga/luce-giro5-ia/RISULTATO-parole-strette.md` | è un lavoro sulla CPU, non sul core FPGA: non lo rifaccio e non serve qui |
| N1 descritto | `docs/rtl-fpga/controllo-piano/CONTROLLO.md` §N1 (2,5-4 g) | lo faccio in questo thread |
| Core RTL del motore | **non esiste** (cercato: nessun `.v`/`.sv` del core in `lab/rtl-fpga/`, a parte la corsia sopra; nessun `CL.md`) | lo scrivo |

## 2. Cosa vuol dire "stessi risultati del modello, ciclo per ciclo"

Due confronti, tutti e due a ogni corsa:
1. **Ogni ciclo del core:** il core RTL scrive una traccia di ogni effetto (registro della pipeline, arrivo di un
   `SEND`, scrittura in memoria, casella di `XSEND`) con il ciclo in cui diventa visibile; la copia v2 del modello C++
   scrive la stessa traccia. Per ogni ciclo l'insieme degli effetti deve essere uguale, ordinato per (ciclo visibile,
   core, tipo, registro o indirizzo): l'ordine dentro un ciclo non conta, perché il modo veloce del modello li produce
   in ordine di emissione e il core in ordine di arrivo (un `SEND` con h = 3 al ciclo 0 e un `ADD` al ciclo 1 escono
   rovesciati, RIPORTATO dai rapporti del giro 2). Il banco tiene gli effetti del modello in una coda di L + h_max + 1
   cicli.
2. **Ogni Vcycle:** a fine Vcycle il banco confronta **tutto** lo stato di ogni core (V e C dei 2.048 registri, le W
   parole di memoria) con il modello, leggendolo direttamente dalle memorie simulate (accesso del simulatore, senza
   cicli). In più, ai Vcycle 0, 1, 2, all'ultimo e ogni N, lo stesso stato si legge con la porta dell'host N1 e deve
   essere uguale. La porta è una per FPGA e legge un core alla volta (una parola per ciclo): leggere tutto, registri
   e W parole di memoria, costa 116-385 volte un Vcycle (RIPORTATO, `gstack/02-plan-eng-review-giro2.md` B1). N si
   sceglie per ogni chip perché le letture con N1 costino al più il 10% della corsa (STIMATO: per Rocket N di
   qualche migliaio), e si scrive con la corsa.

La traccia non va su file: il banco la confronta nello stesso processo, ciclo per ciclo, mentre la produce (su
PicoRV32 sarebbero circa 34 GB per corsa, RIPORTATO da `gstack/revisore-esterno-piano-giro1.md` R4). La traccia del
core esce dai segnali veri di scrittura del banco dei registri, della memoria e dei buffer, non da segnali fatti
apposta. Nel modello C++ il modo veloce applica le scritture alla fine del ciclo di emissione (`motore.cpp` r. 7-9):
lì la traccia porta il ciclo vero, calcolato dal programma (t + L per pipeline, memoria e caselle, t + L + h + 1 per un
`SEND`, con h dal toro); il modo controllato la porta già dal suo ciclo.

Il core RTL non controlla le regole strette (ISA §2 punto 5): si provano solo programmi che il modello v2 accetta. Un
programma sbagliato lo ferma il modello, non il core. Il core è costruito con parametri fissi (R, Rn, L, W, NX, NY):
il banco rifiuta un programma con parametri diversi da quelli del core, e il core vuole L ≥ 6 (lettura del banco 1
ciclo, prodotto e memoria 3-4 stadi; il modello accetta L ≥ 1 e le prove v1 usano L 2-3). Le prove a caso girano con
il core costruito a L = 6, 8 e 14.

## 3. Le parti del lavoro, stima da senior e piano B

Stime STIMATE, in giorni di lavoro di un ingegnere senior (come `PIANO-v4.md`). Il piano dava 10,5 g per "core in RTL
provato con Verilator" e 2,5-4 g per N1; la porta del modello alla v2 è nuova (non c'era perché il core doveva nascere
sulla v1).

| Parte | Cosa | Stima | Motivo | Piano B |
| --- | --- | --- | --- | --- |
| P0 | Strumenti da `installa.sh` (Verilator 5.054 da sorgente, CIRCT, KaHyPar) e `installa-rocket.sh` (JDK, rocket-chip, FIRRTL di Rocket piccolo per P5), gstack | 0,5 g | macchina nuova (regola della sezione 5); `installa.sh` finito oggi in questo thread (MISURATO: Verilator 5.054, CIRCT firtool-1.165.0, KaHyPar ok) | se una versione non si scarica: la stessa da un'altra fonte con lo sha256 fissato, chiedendo prima |
| P1 | Copia v2 dei modelli: `isa` = 2 e `Rn` nel file; regola v2 (pipeline solo sotto R − Rn, `SEND` solo sopra) nel Python e nel C++ (modo controllato); traccia degli effetti nel C++; prove v1 ricopiate su tutti e due e **riscritte** dove serve (in `test_modello.py` i `SEND` vanno a registri sotto 1.792, che in v2 sono errori: per esempio r. 187) + prove e guasti della regola nuova; poi revisione gstack e revisore esterno **prima** di usarla come riferimento | 1,5 g | il cambio è piccolo (una regola, un parametro), il grosso sono le prove e il C++ in due modi | la v2 cambia solo una regola, non la semantica: il modello v1 originale esegue un programma v2 uguale (campo `isa` riscritto in una copia del file) e la regola v2 la controlla un programma a parte. Il v1 originale non ha la traccia e non si cambia: in questo piano B la traccia ciclo per ciclo la dà la copia del modello **Python** (lenta: solo programmi piccoli e a caso), e sui chip veri resta il confronto a ogni Vcycle |
| P2 | Programmi v2 veri: file mio che usa il compilatore da fuori e sostituisce solo nel suo processo `calendario._registri` con una scansione lineare a due parti (valori della pipeline e padroni sotto 1.792; arrivi dei `SEND` e copie dello stato sopra); prova: nello stesso processo e sullo stesso FNX-IR (sha256 scritto), con k fissato, `_registri` originale e quello a due parti danno lo stesso VCPL e lo stesso calendario; modello v2 uguale all'interprete su PicoRV32 e Rocket piccolo | 1 g | l'allocatore di oggi è una funzione sola (`calendario.py` r. 278-320); la regola nuova non sposta il calendario | se un core non sta nelle due parti: k più alto; se no, programmi v1 riscritti da un rinomina-registri statico sul file (più lento da scrivere, +1 g) |
| P3 | Core RTL (con la porta dell'host di base: caricamento, scrittura e lettura di registri e memoria, che servono già a P4 e P5): lettura delle istruzioni con una piccola coda (per i `NOP #n`), decodifica, 26 istruzioni (somme e catene, prodotti, logica, spostamenti, fette, confronti, scelta, `LUT` con la tabella da 32 voci), memoria locale (`LLD`/`LST` con predicato), banco N4, uscita dei `SEND` al ciclo t + L, rete del toro senza code (il compilatore garantisce un messaggio per collegamento e un arrivo per core per ciclo), buffer degli `XSEND`, macchina NX × NY con il contatore del Vcycle; ALU dalle espressioni di `corsia.v` | 5 g | 4 g il core: in ordine senza salti e senza blocchi, con L fisso, semplice ma con molte istruzioni; la rete senza arbitri è piccola. 1 g la porta di base dell'host, presa dalla stima di N1 (`CONTROLLO.md` §N1: 1-2 g di porta RTL) | se L = 14 non basta a qualche unità in simulazione (non succede: il prodotto e la URAM vogliono 3-4 stadi, STIMATO), L è un parametro; la frequenza si vede solo con la sintesi (fase 3 a pagamento) |
| P4 | Banco Verilator in C++: carica il `.fnxp` con la porta dell'host, corre i Vcycle, scrive la traccia, legge lo stato; confronto con la copia v2 del modello C++; prove dirette per ogni istruzione e valori limite; generatore di programmi v2 a caso **validi e densi**, costruiti già validi (tiene conto di registri in volo, collegamenti e arrivi, finestre delle `LST`) invece di filtrare `test_fuzz.py` (filtrato, solo 4-5 programmi su 2.000 hanno due istruzioni in volo nello stesso core e nessuno legge un valore proprio a t + L: RIPORTATO, `gstack/revisore-esterno-piano-giro2.md` M1); il modello v2 li ricontrolla tutti. Soglia di copertura, contata dal banco e scritta con la corsa, per ognuno dei tre L: ognuna delle 26 istruzioni, letture proprio a t + L e a t + L + h + 1, almeno L − 1 istruzioni in volo nello stesso core, `LLD` a t + L dopo una `LST` dello stesso indirizzo, collegamenti x e y e giro del toro, registri 1.791 e 1.792, ognuna almeno 1.000 volte; da 1 a 16 core, toro diversi, core costruito a L 6, 8 e 14 | 3 g | il banco è la parte che trova gli errori; programmi a caso validi coprono tempi e rete che le prove dirette non vedono | se il banco C++ è lento da scrivere, il primo giro passa da Python con `ctypes` (più lento, stesse prove) |
| P5 | Chip veri sul core RTL: PicoRV32 con il firmware intero (fino a "ok", 621.533 cicli RTL, RIPORTATO dalla fase 1) e Rocket piccolo (k e VCPL misurati nella corsa; 24.000 cicli come la fase 1, o quanti ne bastano in tempo); stato uguale al modello v2 e all'interprete | 1 g | i programmi veri hanno forme (catene lunghe, molti `SEND`) che il caso non genera | se Rocket è troppo lento in Verilator: meno cicli (dichiarato) e Verilator a più thread (`verilator-veloce/`) |
| P6 | N1 completo: porta dell'host (fra due Vcycle, a motore fermo) su registri V e C, memoria locale, programma, tabella delle funzioni; un comando a motore in corsa non fa niente e accende un errore leggibile; prove: lettura di tutto lo stato uguale al modello, scrittura e rilettura, fotografia ripristinata e corsa uguale; testo della regola per l'ISA e bozza della voce in `CL.md` (in `docs/rtl-fpga/fase3/`, da passare al padrone) | 1,5 g | `CONTROLLO.md` §N1 stima 2,5-4 g, di cui 1-2 g di porta RTL; qui 1 g di porta è già in P3: restano 0,5 g di testi, 1 g di prove | se la URAM non ha una porta libera: l'host usa le stesse porte del core con un selettore, solo a motore fermo (è già il progetto qui, nessuna porta in più); se anche questo non va, il programma di "scarico" con `XSEND` di `CONTROLLO.md` §N1 |
| P7 | Guasti messi apposta nel core RTL (uno per istruzione, rete, tempi, memoria, porta dell'host), tutti presi dalle prove | 1 g | regola del progetto: nessuna prova senza un errore che prenderebbe | se un guasto non è preso: prova nuova, poi di nuovo tutti |
| P8 | gstack (`plan-eng-review` su questo piano, `review` completa sul codice) e revisore esterno, giri fino a PULITO | 2,5 g | come `PIANO-v4.md` fase 3 | — |
| **Totale** | | **17 g, 0 €** (STIMATO) | | |

Il controllo delle stime (`PIANO-v4.md` §5, ±30%) vale parte per parte. Nei lavori di questo progetto fatti da Claude
la durata vera è stata molto più corta della stima da senior (per esempio 3 g stimati e 2,5 ore fatte,
`luce-giro5-ia/RISULTATO-parole-strette.md`, RIPORTATO): se succede anche qui, il codice si rivede da capo con la
`review` completa e il revisore esterno prima di chiuderlo, come dice la regola.

**Ordine:** P0 → P1 → P2 → P3 → P4 → P5 → P6 → P7 → P8. Ogni parte passa da gstack (`review` completa con
`--all-specialists` sui file della parte) e dal revisore esterno prima della parte dopo (regola di `CLAUDE.md`); P8 è
la revisione finale da capo di tutto il codice. Dopo ogni parte: commit e push su `claude/agenti`.

## 4. Scelte del core (deciso da Claude, da rivedere)

- **Tempi uguali all'ISA, senza blocchi.** Un'istruzione emessa al ciclo t legge i registri al ciclo t; il risultato
  entra nel banco al ciclo t + L − 1, quindi è visibile dal ciclo t + L (il banco N4 legge il valore vecchio nello
  stesso ciclo della scrittura). Un `SEND` esce dal core al ciclo t + L e fa un salto per ciclo: arriva al ciclo
  t + L + h e scrive la parte della rete in quel ciclo, visibile da t + L + h + 1. `LST` scrive al ciclo t + L − 1.
  `LLD` legge la memoria qualche ciclo dopo t: con un programma valido è lo stesso valore (una `LST` che cambiasse
  quell'indirizzo in quei cicli sarebbe in volo al ciclo t, che è un errore per ISA §2).
- **Rete senza code né arbitri:** in ogni nodo il collegamento x prende il messaggio nuovo o quello che arriva da x − 1
  e deve ancora andare in x; il collegamento y quello che ha finito x; l'arrivo al più uno. Il compilatore garantisce
  che non ci siano scontri (ISA §4); il banco lo controlla in simulazione con un'asserzione.
- **`XSEND`:** ogni core mette i suoi valori in un buffer in ordine di emissione; l'host li legge fra due Vcycle e sa
  dal programma a quale casella va ognuno. Con 1 FPGA (fase 3) non ce ne sono; si provano con due macchine nel banco.
- **Porta dell'host (N1):** a motore fermo l'host usa le porte che il core ha già (scrittura della pipeline per i
  registri 0-1.791, scrittura della rete per 1.792-2.047, una porta di lettura, le porte della memoria e del programma).
  Nessuna porta in più sulle URAM.
- **Parametri:** R = 2.048, Rn = 256, L = 14, W, P = 4.096, NX, NY come nel contratto; la memoria dati per core è un
  parametro (O8: un core senza memoria non ha la URAM). Nell'ISA v2 W è uno solo e il modello dà la memoria a ogni core:
  nelle prove di questo lavoro tutti i core hanno la memoria; il banco rifiuta un programma con `LLD`/`LST` in un core
  costruito senza memoria (una prova lo controlla). La forma O8 vera si prova quando ISA e compilatore hanno W per core.

## 5. Cosa NON è in questo lavoro

- Sintesi (frequenza, LUT, BRAM veri), shell F2, DMA, simulazione con il kit AWS: fase 3 a pagamento, con il sì di Mirco.
- La "parte 2" del giro di N Vcycle nel core (`PIANO-v4.md` fase 3): serve prima la regola `isa` = 3 dal padrone
  dell'ISA. La propongo a Mirco alla fine, con il core pronto.
- Il compilatore portato alla v2 per davvero: lavoro a parte (ISA §9). Il file di P2 è uno strumento di prova, dichiarato.
- O8 nel compilatore e nell'ISA (W per core): il core lo regge come parametro, il resto è lavoro a parte.

## 6. Revisione

Skill: gstack 1.113.1.0 (clonato oggi da github.com/garrytan/gstack in `~/.claude/skills/gstack`, commit `814dd5a`,
non modificato), `plan-eng-review` completa, eseguita da un'altra istanza di Claude. Revisore esterno: a ogni giro
un'istanza di Claude nuova con solo i file e la domanda (Codex non è installato).

| Giro | gstack `plan-eng-review` | Revisore esterno | Correzioni |
| --- | --- | --- | --- |
| 1 | PULITO: 0 CRITICO, 0 ALTO, 5 MEDIO (lettura di tutto lo stato con N1 a ogni Vcycle troppo cara; N1 serve già a P4-P5 ma nasceva in P6; Rocket piccolo con k vecchio; copia del modello rivista solo alla fine; `corsia.v` non citato), 5 BASSO (totale 17,0 non 17,5; strumenti; O7 scritto male; piano B di P1 senza traccia; `test_fuzz.py` non usato) — `gstack/01-plan-eng-review.md` | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO (L minimo del core e parametri del programma non controllati; piano B di P1 senza traccia), 4 BASSO (`installa-rocket.sh` mancante; volumi di traccia e lettura; ciclo della traccia nel modo veloce; prove v1 da riscrivere per i `SEND`) — `gstack/revisore-esterno-piano-giro1.md` | tutte: §2 (lettura diretta a ogni Vcycle e con N1 ogni N, traccia confrontata nello stesso processo, ciclo vero nel modo veloce, L ≥ 6 e parametri controllati), §1 (O7, Rocket k 32, `corsia.v`, `test_fuzz.py`), §3 (P0, P1 con prove riscritte e revisione subito, piano B con la traccia del Python, porta di base in P3, totale 17 g, revisione dopo ogni parte) |
| 2 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (numeri di PicoRV32 e Rocket vecchi: il convertitore cambia con N5; "stesso VCPL" da fissare su FNX-IR e k), 4 BASSO (lettura con N1 contata senza la memoria e senza dire com'è la porta; 1 g di porta contato in P6 invece che in P3; ordine della traccia dentro un ciclo; O8 non provabile) — `gstack/02-plan-eng-review-giro2.md` | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO (generatore filtrato quasi senza istruzioni in volo; Rocket k 32 VCPL 1.531 non è di oggi), 2 BASSO (ordine della traccia; O8 nel banco) — `gstack/revisore-esterno-piano-giro2.md` | tutte: numeri della fase 2 dichiarati vecchi, sha256 del FNX-IR, k e VCPL scritti a ogni corsa, prova di P2 sullo stesso FNX-IR e k; porta N1 una per FPGA, un core alla volta, N scelto per il 10%; P3 5 g e P6 1,5 g (totale 17 g); traccia confrontata per insiemi ordinati per ciclo; generatore costruito valido con soglie di copertura; O8: tutti i core con memoria e rifiuto nel banco |
```

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`/codex` in plan-eng-review) | Independent 2nd opinion | 3 | unavailable | codex non installato; seconda opinione fatta a parte da un'altra istanza di Claude |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 | ISSUES OPEN | 1 issues, 0 critical gaps (B1, BASSO) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); la seconda opinione esterna è un'altra
  istanza di Claude, fuori da questo rapporto.
- **VERDICT:** nessuna revisione CLEAR — eng review required (giro 3: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO; PULITO
  per la regola del progetto, con B1 aperto da correggere).

NO UNRESOLVED DECISIONS
