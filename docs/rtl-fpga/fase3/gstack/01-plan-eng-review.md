# gstack `plan-eng-review` del piano della fase 3 (core RTL ISA v2 + N1), giro 1 (21/12/2026)

- **Piano rivisto (bersaglio fisso):** `docs/rtl-fpga/fase3/PROGETTO-fase3.md`, commit `c4c56f5e`, sha256 `a529a82eedb25df8`.
- **Chi:** un'istanza di Claude che esegue la skill `plan-eng-review` completa. Il revisore esterno (seconda opinione)
  è fatto a parte da un'altra istanza: qui non c'è (Codex non è installato, vedi "Voce esterna").
- **Come è girata la skill:** gli script di gstack funzionano su questa macchina (`gstack-skill-start` ha dato
  `SKILL_START_PROTO: 1`; `gstack-slug`, `gstack-plan-reality`, `gstack-review-read`, `gstack-config` rispondono). Non
  funzionano: il "brain" (`brain unreachable; no cache available`) e Aside (`NEEDS_ASIDE`): nessuna ricerca sul web, non
  serviva (tutto il piano si controlla sul repo). Ai punti dove la skill chiede una decisione all'utente ho scelto la
  raccomandazione: è scritto "deciso da Claude, da rivedere".
- **Niente è stato cambiato nel repo** tranne questo file. Prove fatte in `/tmp/rev-f3-eng/` (fuori dal repo).

## Esito: PULITO — 0 CRITICO, 0 ALTO, 5 MEDIO, 5 BASSO

Le tre domande principali, in breve:
1. **Tempi del core (§4) contro ISA §2-§5:** tornano per ogni programma valido (prova sotto, "Controllo dei tempi").
   Nessun controesempio trovato.
2. **Prova "ciclo per ciclo":** basta a trovare gli errori del core sui programmi validi; un errore di tempi che non si
   vede nella traccia non si vede nemmeno in un programma valido (prova sotto). I problemi sono di costo e di ordine
   (M1, M2), non di copertura.
3. **Trucco di P2 (`calendario._registri` sostituito nel proprio processo):** funziona e non cambia il calendario
   (`_calendario` gira prima di `_registri`, `calendario.py` r. 173-177). Le classi di valori del piano ("pipeline e
   padroni sotto 1.792; arrivi dei `SEND` e copie sopra") sono proprio quelle del codice. Su PicoRV32 i valori vivi
   stanno larghi (Pv 197, Nv 32, MISURATO qui con lo strumento di N4).

---

## Controllo dei tempi (§4 del piano contro ISA §2-§5)

Fatti di partenza (letti):
- Banco N4 (`rf_diviso_rete256_lutram.v` r. 7-10, 17-19): lettura sincrona, `rd <= m[ra]` con scrittura nello stesso
  `always`: una lettura data al ciclo c vede le scritture date fino a c − 1 (anche `tb_rete.sv` r. 47). 4 porte di
  lettura da 17 bit (V + C): bastano (`LUT` legge 4 registri, `ADDC`/`SUBB`/`MUX`/`LST` 3).
- ISA §2 punto 3 e 5: effetto al ciclo t + L, visibile dal ciclo t + L; letture vietate a t + 1 ... t + L − 1; per un
  invio vietate dal ciclo dopo l'emissione all'arrivo compreso; arrivo a t + L + h (§4).

| Effetto | Piano (§4) | Chi legge per primo in un programma valido | Vede il valore giusto? |
| --- | --- | --- | --- |
| registro della pipeline | scritto a t + L − 1 | chi è emesso a t + L | sì: lettura a t + L ≥ (t + L − 1) + 1 |
| arrivo di un `SEND` | scritto a t + L + h | chi è emesso a t + L + h + 1 | sì: stesso conto |
| `LST` | scritta a t + L − 1 | `LLD` emessa a t + L | sì |
| `LLD` letta a t + δ (non a t) | — | — | sì se δ ≤ L − 1 (sotto) |
| fine del Vcycle | ultima scrittura a VCPL − 1 (perché t + L ≤ VCPL, t + L + h + 1 ≤ VCPL) | host fra due Vcycle | sì: niente in volo |

`LLD` letta a t + δ: le `LST` che la memoria vede a t + δ e non a t sono quelle emesse fra t − L + 1 e t + δ − L; con
δ ≤ L − 1 sono tutte fra t − L + 1 e t − 1, cioè **in volo al ciclo t** (ISA §2 punto 5: errore se stesso indirizzo).
Una `LST` emessa dopo t scrive a ≥ t + L, dopo la lettura. Quindi il ragionamento del piano (r. 75-76) è giusto, con il
limite δ ≤ L − 1 (che il core rispetta comunque: il risultato di `LLD` va scritto a t + L − 1).

Perché la traccia basta: scrivere **prima** del ciclo giusto non si vede in nessun programma valido (le letture in
quei cicli sono vietate); leggere **più tardi** di t, fino a L − 1 cicli, nemmeno (un valore che cambia in quei cicli
è in volo al ciclo t). Scrivere **dopo** il ciclo giusto, perdere un effetto, scriverlo nel core o nel registro
sbagliato: compare nella traccia (se la traccia esce dai segnali veri di scrittura del core) e nello stato a fine
Vcycle. Quindi il confronto della traccia trova tutti gli errori che un programma valido può vedere.

Una nota sul modello C++ (non è un rilievo): il modo veloce applica ogni scrittura alla fine del ciclo di emissione,
non a t + L (`motore.cpp` r. 7-9 e r. 525: `for (auto &s : pend) { V[...] = s.val; ...}` dentro il giro del
ciclo). È giusto per i programmi validi, ma la traccia di P1 deve **calcolare** il ciclo visibile (t + L, t + L + h)
invece di prenderlo da quando il modello scrive.

---

## Rilievi

Formato di gstack accanto al voto del progetto: `[CRITICAL|INFORMATIONAL] (confidence: N/10)`.

### M1 (MEDIO) — Il confronto completo "a ogni Vcycle" costa molto più della corsa, e il piano non lo conta
`[INFORMATIONAL] (confidence: 9/10)` `PROGETTO-fase3.md` r. 32 e 36-37: "Due confronti, tutti e due a ogni corsa" e
"a fine Vcycle l'host legge con N1 **tutto** lo stato di ogni core (V e C dei 2.048 registri, le W parole di
memoria)"; r. 55: P5 su PicoRV32 "fino a "ok", 621.533 cicli" in 1 g.

Prova (programma `/tmp/rev-f3-eng/conti.py`, rifatto in due ordini): parole da leggere a ogni Vcycle contro i cicli
della corsa.

| Chip | Parole di registri per Vcycle | VCPL | Rapporto (una porta per FPGA) | Rapporto (una porta per core) | Con W = 16.384 per core |
| --- | --- | --- | --- | --- | --- |
| PicoRV32, k 4 | 8.192 | 635 | 12,9× | 3,2× | 116× (una porta) / 29× (per core) |
| Rocket piccolo, k 32 | 65.536 | 1.531 | 42,8× | 1,3× | 385× / 12× |

W è un parametro unico della macchina (ISA §1) e il compilatore lo mette almeno a 16.384 (`compila.py` r. 80-83,
`parole_per_core`). Su PicoRV32: 394,7 milioni di cicli di corsa contro 5,09 miliardi di cicli di sola lettura dei
registri con una porta per FPGA. La velocità di Verilator sul core non è misurata (non esiste il core), quindi il
tempo in ore non lo dichiaro; il rapporto sì. Il piano non dice se la porta legge un core alla volta o tutti insieme.
Anche la traccia è grande: 410 milioni di effetti sul Rocket piccolo (17.084 istruzioni per Vcycle × 24.000,
`fase2/risultati/modello-cpp.txt` §6) e fino a 1,58 miliardi su PicoRV32 (tetto 4 × 635 × 621.533); il piano non dice
se va su file (disco libero oggi: 57 GB, `df -h`) o si confronta in memoria.
**Correzione proposta:** confronto completo con N1 ogni N Vcycle (per esempio i primi 100 e poi uno ogni 1.000) più un
hash dello stato a ogni Vcycle; traccia confrontata nello stesso processo (modello C++ dentro il banco Verilator), non
su file; dire nel piano se la porta legge i core in parallelo.

### M2 (MEDIO) — N1 serve a P4 e P5, ma si costruisce in P6
`[INFORMATIONAL] (confidence: 9/10)` r. 36-37 ("l'host legge con N1 tutto lo stato ... Così N1 si prova insieme al
core"), r. 54 (P4 "carica il `.fnxp` con la porta dell'host ... legge lo stato"), r. 56 (P6 "N1: porta dell'host ...
su registri V e C, memoria locale, programma, tabella"), r. 66 ("Ordine: ... P4 → P5 → P6").
P4 e P5 usano la porta in lettura e scrittura, ma la porta è il lavoro di P6. O la lettura in P4/P5 non passa da N1
(e allora §2 punto 2 non prova N1), o la porta va fatta in P3/P4 e la stima di P6 (2,5 g) conta una seconda volta un
pezzo già fatto. **Correzione proposta:** spostare la porta dell'host (lettura e scrittura a motore fermo) in P3, e
lasciare in P6 solo le prove di N1, il comando a motore in corsa, la fotografia e i testi per ISA e `CL.md`; rifare la
stima di P6 (verso la parte bassa di `CONTROLLO.md` N1).

### M3 (MEDIO) — "Rocket piccolo k 8, toro 3×3" è un numero vecchio: oggi il compilatore sceglie k 32 (6×6)
`[INFORMATIONAL] (confidence: 9/10)` r. 25: "Rocket piccolo (k 8, toro 3×3, RIPORTATO da `fase2/risultati/m-gen.txt`)".
In `m-gen.txt` k 8 è nelle corse "prima di C0" e "dopo C0" (r. 4 e 16); dopo C5a e C5 (oggi di serie) il compilatore
sceglie **k = 32 (toro 6 × 6), VCPL 1.531** (r. 49), lo stesso usato nelle prove del modello C++ (`modello-cpp.txt` §6,
"compilazione: k = 32, VCPL 1531") e nel confronto con Verilator (`confronto-verilator.txt`, "piccolo: ... k = 32,
VCPL 1531"). Con k 8 il VCPL di oggi è 2.340 (`m-gen.txt` r. 49). Conta per P5 (un banco Verilator con 36 core invece
di 9) e per la prova di P2 "stesso VCPL di oggi" (quale "oggi"). **Correzione proposta:** scrivere k 32, toro 6×6,
VCPL 1.531 (o dire che si forza `--k 8` e perché), e rifare la stima di P5 con quel numero.

### M4 (MEDIO) — Il codice di prova del modello (P1) fa da riferimento a P3-P5 prima di essere rivisto
`[INFORMATIONAL] (confidence: 8/10)` r. 58 (P8: tutte le `review` alla fine) e r. 66 ("Ordine: P0 → ... → P7 → P8.
Dopo ogni parte: commit e push"). `CLAUDE.md` r. 53 e 55: "Ogni passo passa da gstack, sempre ... Un passo è ogni
lavoro: ... codice" e "Ogni passo passa anche dal revisore esterno ... prima di essere considerato finito".
Il rischio tecnico: la copia v2 del modello (P1) è l'oracolo con cui si prova il core (P4, P5). Un errore in P1 rivisto
solo in P8 fa provare il core contro un riferimento sbagliato, e il core verrebbe "corretto" per somigliargli.
**Correzione proposta:** un giro di `review` completa + revisore esterno alla fine di P1 e di P2 (prima di P4), e uno
alla fine di P3-P4; P8 resta per il giro finale. La stima totale delle revisioni può restare 2,5 g.

### M5 (MEDIO) — "Cosa esiste già" non vede `corsia-calendario/registri/` (ALU in Verilog e banco che confronta ogni scrittura con il suo ciclo)
`[INFORMATIONAL] (confidence: 8/10)` r. 15 ("cercato nel repo prima di proporre") e r. 28 ("Core RTL del motore:
**non esiste** (cercato: nessun `.v`/`.sv` del core in `lab/rtl-fpga/`)"). Esiste `lab/rtl-fpga/corsia-calendario/registri/corsia.v`
(213 righe): r. 2-3 "ALU con le operazioni della corsia di `contratti/isa.csv` (non LLD/LST), uscite per SEND/XSEND"; r.
170-188 `ADDC`, `GETC`, `MUL`/`MULH`, `FSHR`, `SLICE`, `LUT` con la tabella da 32 voci. Il suo banco (`tb_corsia.sv`,
`prova_corsia.py`) confronta "ogni scrittura e ogni `SEND` con il suo ciclo" con un modello dell'ISA in Verilator e ha 9
guasti messi apposta (`docs/rtl-fpga/corsia-calendario/registri/RISULTATI.md`, "Cosa ha verificato"). Non è il core
(lo dice r. 2: "Prova, non il core vero"; indirizzi da 12 bit, niente memoria), ma è proprio il pezzo "26 istruzioni"
di P3 e la forma della traccia di §2. **Correzione proposta:** aggiungere la riga in §1, dire cosa si riusa (ALU,
forma della traccia, guasti) e cosa no; la stima di P3/P4/P7 può scendere.

### B1 (BASSO) — Il totale delle stime è 17,0 g, non 17,5 g
`[INFORMATIONAL] (confidence: 10/10)` r. 59. Somma delle righe P0-P8: 0,5 + 1,5 + 1 + 4 + 3 + 1 + 2,5 + 1 + 2,5 = 17,0
(`conti.py`, due ordini di somma: 17,0 e 17,0).

### B2 (BASSO) — P0 "macchina nuova": gli strumenti ci sono già
`[INFORMATIONAL] (confidence: 9/10)` r. 50. Su questa macchina: `/home/claude/strumenti/inst/bin/verilator --version` →
"Verilator 5.054 2026-11-01 rev v5.054"; `firtool --version` (con `strumenti/ambiente.sh`) → "LLVM version 24.0.0git";
KaHyPar 1.3.7 nel venv (`kahypar-1.3.7.dist-info`); gstack c'è. Il file di Verilator è delle 12:15 di oggi, quindi può
averlo fatto proprio chi ha scritto il piano: allora P0 è già in parte fatto e va scritto così (stima e stato).

### B3 (BASSO) — O7 riportato come "lr10 sta in 64 KiB", ma la fonte dice "No, così com'è"
`[INFORMATIONAL] (confidence: 9/10)` r. 21. `N4-MEMORIA.md` r. 41: "**O7: No, così com'è la memoria più grande di lr10
non sta in 64 KiB: è di 128 KiB (4 URAM).**" e sta con la soluzione A (banco di prova a 64 KiB), "resta A3". La
conclusione del piano (W ≤ 32.768) è giusta; la frase va scritta "con la soluzione A".

### B4 (BASSO) — Il piano B di P1 perde la traccia ciclo per ciclo senza dirlo
`[INFORMATIONAL] (confidence: 8/10)` r. 51: piano B "il modello v1 originale esegue un programma v2 uguale ... si
confronta con quello". È vero per la semantica (il v1 accetta il file con `isa` riscritto e ignora `Rn`:
`modello_rif.py` r. 58-59 controlla solo `isa` = 1, le altre chiavi non le guarda), ma il modello v1 non ha la traccia
(è l'aggiunta di P1), quindi resta solo il confronto 2 di §2. Va scritto, perché la traccia è il confronto principale.

### B5 (BASSO) — Il generatore di programmi a caso di P4 c'è già in parte
`[INFORMATIONAL] (confidence: 8/10)` r. 54 ("generatore di programmi v2 a caso **validi** (filtrati dal modello v2)").
`lab/rtl-fpga/fase2/modello/test/test_fuzz.py` genera già programmi grezzi a caso su 1-12 core, F 1 o 2, con rete,
memoria, scambi, e li fa girare nei due modelli; su 20.000 programmi circa 3.000 passano senza errore
(`modello-cpp.txt` §3). Per la v2 va cambiata la scelta di `rd` (pipeline sotto 1.792, `SEND` sopra). Il piano lo
cita solo come "prove v1 ricopiate" (r. 51), non come base del generatore di P4.

### Cose controllate che tornano (nessun rilievo)
- `calendario._alloca` r. 278-320 e `_registri` r. 268-270: giusti. `pianifica` chiama `_registri` per nome del modulo
  (r. 177), quindi sostituirlo nel proprio processo funziona; lo fanno già `luce-giro4/corsia/corsia.py` r. 255-269,
  `luce-giro4/latenza/sweep_L.py` r. 29-41 e `fase2/analisi/attese.py` r. 91-101.
- Classi dei valori in `_alloca`: valori `op` (pipeline), padroni (scritti da `scrivi` = `OR`, pipeline, `compila.py`
  r. 72-73), arrivi `invio` (rete), copie dello stato (scritte da `SEND`, `compila.py` r. 74-75); costanti e ingressi li
  scrive l'host (parte qualsiasi). Tutti i registri del programma escono da `Pn.reg` (`compila.py` r. 56-75): nessun
  numero di registro scritto a mano.
- P2 su PicoRV32 (MISURATO qui, `registri_divisi.py /tmp/rev3/pico.fnx --F 1 --k 4`, FNX-IR sha256 42c73f1085104117):
  oggi tutti e 4 i core violano la v2 ("E>0: 4"), e i valori vivi sono Pv 197, Nv 32, Hv 59: stanno larghi in
  1.792 / 256. Per Rocket piccolo a k 32 non l'ho misurato (FNX-IR non presente in `/tmp`).
- Revisore di N4: un'allocazione v2 vera con lo stesso calendario dà gli stessi risultati su Gemmini (12 Vcycle) e
  sul 64 core (2 Vcycle) (`n4-memoria/gstack/revisore-esterno-isa-v2.md` r. 20-33). `rialloca.py` non è nel repo (era
  in `/tmp`): P2 va scritto, la stima di 1 g è ragionevole.
- Numeri citati e trovati uguali: 27 prove e 67 guasti (`ISA.md` r. 18); 799.992 letture (`rete-equivalenza.txt`);
  PicoRV32 k 4 VCPL 635 (`t8-pico-oggi.txt`); 621.533 cicli (`confronto-verilator.txt`); 24.000 cicli; 26 istruzioni
  (`isa.csv`, 26 righe); 10,5 g e ±30% (`PIANO-v4.md` r. 371 e 157); N1 2,5-4 g (`CONTROLLO.md` r. 188); "3 giorni ...
  circa 2,5 ore" (`RISULTATO-parole-strette.md` r. 58).
- Confini del lavoro: scrive solo in `lab/rtl-fpga/fase3/` e `docs/rtl-fpga/fase3/`, non tocca `n5-clock`, né il
  compilatore né i modelli originali, non rifà N4 né le parole strette: come chiesto dal coordinatore.

---

## Sezioni della skill

### Scope gate
Bersaglio dato per nome nel compito (eccezione 2 della skill): il file del piano. Nessuna domanda.

### Preamble, brain, design doc, learnings
- `gstack-skill-start`: `SESSION_KIND: interactive` (ma qui gira come istanza lanciata da un'altra: trattata come
  "spawned"), `LEARNINGS: 0`, `GSTACK_PLAN_MODE: inactive`. Blocco di istruzioni "feature-overlay" (stesso
  SESSION_ID): eseguito il `touch` richiesto.
- Brain: non raggiungibile, contesto freddo.
- Design doc / CEO plan: nessuno trovato (`gstack-design-doc-find`, `gstack-ceo-plan-find` vuoti).
- Offerta di `/office-hours`: saltata (istanza lanciata da un'altra), deciso da Claude, da rivedere.
- Learnings fra progetti: `cross_project_learnings` non impostato. La raccomandazione della skill (A, attivarlo)
  cambierebbe la configurazione di gstack sulla macchina, che rientra nel caso 4 di `CLAUDE.md` ("Autorizzazione"):
  **non deciso, lasciato com'è**, resta da chiedere a Mirco. Nessun effetto qui: zero learnings salvati.
- Storia (`git log` sui file citati): il piano ha un solo commit (`c4c56f5e`); nessun revert su `ISA.md` e
  `calendario.py`.

### Step 0: Scope Challenge

**A. Cosa esiste già, minimo, complessità.**
- Già esistente e riusato: banco N4, modelli fase 2 (copiati), compilatore (usato da fuori), banchi PicoRV32/Rocket,
  strumenti. Già esistente e **non** visto: `corsia.v` + `tb_corsia.sv` (M5), `test_fuzz.py` come generatore (B5),
  strumenti già installati (B2).
- Minimo per il risultato: core + banco + copia v2 dei modelli + programmi v2 + N1. Non vedo un pezzo da togliere: la
  copia dei modelli l'ha chiesta il coordinatore; P2 serve perché il compilatore di oggi viola la v2 in tutti i core di
  PicoRV32 (misurato sopra).
- Complessità (STIMATO, file proposti): RTL del core (fetch, decodifica, ALU, memoria, rete, XSEND, macchina NX×NY,
  porta dell'host) circa 6-9 file; copia dei modelli (Python e C++, prove) circa 8-10 file; P2 1-2; banco e generatore
  3-5; guasti 1-2. Più di 8 file e più di 2 moduli nuovi: il cancello della complessità scatta (B).
- Ricerca: c'è precedente nel repo per tutto (banco Verilator di N4 e della corsia, modello C++, sostituzione di
  `_registri`): niente ricerca sul web. [Layer 1] Verilator, nessuna libreria nuova.
- TODOS.md: non esiste nel repo; nessun incrocio.
- Distribuzione: niente da pubblicare; i file restano nel repo.

**Righe di realtà** (`gstack-plan-reality rows --phase eng`, tier 1):

Tabella delle premesse (`premise | claim | file:line | verdict`):

| Premessa | Affermazione del piano | Ricevuta | Esito |
| --- | --- | --- | --- |
| P-1 | modello, compilatore e riferimento all'ISA v1 | `ISA.md` r. 215-217; `modello_rif.py` r. 58-59; `compila.py` r. 173 | vero |
| P-2 | banco N4 4 RAMB36 + LUTRAM, 799.992 letture | `rete-equivalenza.txt`; `revisore-esterno-isa-v2.md` r. 34 | vero |
| P-3 | allocatore = una funzione, r. 278-320 | `calendario.py` r. 278-320 | vero |
| P-4 | la regola nuova non sposta il calendario | `calendario.py` r. 173-177 | vero |
| P-5 | PicoRV32 k 4, VCPL 635 | `t8-pico-oggi.txt` | vero |
| P-6 | Rocket piccolo k 8, toro 3×3 | `m-gen.txt` r. 49 (oggi k 32) | falso (M3) |
| P-7 | 621.533 cicli, 24.000 cicli | `confronto-verilator.txt` | vero |
| P-8 | O7: lr10 sta in 64 KiB | `N4-MEMORIA.md` r. 41 | vero solo con la soluzione A (B3) |
| P-9 | core RTL non esiste | `git ls-files '*.v'`: c'è `corsia.v` (non è il core) | vero, ma incompleto (M5) |
| P-10 | macchina nuova per P0 | `verilator --version` 5.054 | falso (B2) |
| P-11 | totale 17,5 g | somma 17,0 | falso (B1) |
| P-12 | il banco N4 legge il valore vecchio nello stesso ciclo | `rf_diviso_rete256_lutram.v` r. 7-10 | vero |
| P-13 | L = 14 basta a prodotto e URAM | nessuna (STIMATO nel piano) | non verificato |
| P-14 | Rn = 256 basta ai chip di P5 | PicoRV32 sì (misurato qui); Rocket k 32 non misurato | non verificato per Rocket |
| P-15 | 3 g stimati, 2,5 ore fatte | `RISULTATO-parole-strette.md` r. 58 | vero |

unverified=2

REALITY: premise-table finding 15 premesse, 3 false, 2 non verificate docs/rtl-fpga/fase3/PROGETTO-fase3.md:25
REALITY: already-done finding nessun lavoro della fase 3 su origin/claude/agenti dopo c4c56f5e; ma strumenti di P0 già installati (B2) docs/rtl-fpga/fase3/PROGETTO-fase3.md:50
REALITY: surface-check pass verilator 5.054, firtool, kahypar, installa.sh, verilator-veloce/ esistono lab/rtl-fpga/installa.sh:1
REALITY: binding-decisions pass gstack-decision-search vuoto; nessuna sezione Binding decisions; vincoli del coordinatore rispettati docs/rtl-fpga/fase3/PROGETTO-fase3.md:3
REALITY: numbers finding totale 17,5 contro 17,0 (B1); k 8 vecchio (M3) docs/rtl-fpga/fase3/PROGETTO-fase3.md:59
REALITY: deferred-asks pass richieste del coordinatore (copia v2 del modello, niente n5-clock, niente lavoro N4 rifatto) e di CONTROLLO.md N1 tutte coperte; parte 2 di PIANO-v4 rinviata con motivo docs/rtl-fpga/fase3/PROGETTO-fase3.md:91
REALITY: pr-count pass nessuna ship-policy; nessuna pull request, solo push sul ramo docs/rtl-fpga/fase3/PROGETTO-fase3.md:66

`gstack-plan-reality check --phase eng` su questo file: `PLAN_REALITY: phase=eng rows=7/7 missing=none verdict=complete`.

**B. Cancello della complessità** (8+ file): domanda di struttura `plan-eng-review-structure`.
- Tagli di funzioni: nessuno proposto (ogni parte serve al risultato chiesto).
- Struttura: "Original arrangement" (P0-P8 come nel piano, moduli RTL separati per fetch / ALU / memoria / rete / porta
  dell'host) contro "Smaller arrangement" (stesso contenuto con meno file, per esempio ALU e decodifica in un file solo).
  Raccomandazione: **Original arrangement**, perché i moduli separati si provano uno per uno (ALU con le prove dirette,
  rete con le sue) e i guasti di P7 si mettono per modulo. Pending remedies not decided here: R1-R10.
  **Deciso da Claude, da rivedere.**
- Record dello scopo: feature answers: nessun taglio (deciso da Claude); structure: A (Original arrangement, deciso da
  Claude); accepted scope: tutto il piano P0-P8; pending remedies: R1-R10 (decisi sotto, nel registro).

**C. Rilievi dello Scope Challenge:** M5, B2, B5 (cosa esiste già), M3 e B1 (numeri). Disposizioni nel registro sotto.
Risultato: **scope accepted as-is** (MODE: FULL_REVIEW).

### 1. Architettura

Confini: core RTL (nuovo) ← banco N4 (usato dal suo posto) ← programma `.fnxp` v2 (P2) ← compilatore v1 (da fuori).
Riferimento: copia v2 del modello C++ e Python (P1). Host: banco Verilator in C++ con N1.

```
  compilatore fase 2 (non toccato)
        │  pianifica(): _calendario  ──►  _registri  ◄── sostituito da P2 (due parti)
        ▼
  NOME.fnxp.json/.bin  (isa = 2, Rn = 256, stesso VCPL)
        │                                   │
        ▼                                   ▼
  copia v2 del modello (P1)          banco Verilator (P4) ──N1──► core RTL (P3)
  Python + C++, regola v2,                 │  carica, corre i Vcycle, legge lo stato
  traccia "ciclo visibile"                 │
        └──────── confronto 1: traccia riga per riga ────────┘
        └──────── confronto 2: stato completo a fine Vcycle ─┘  (M1: costo; M2: N1 fatta dopo)
```

Tempi del core (dal piano §4, verificati sopra):
```
ciclo:   t        t+1 ...            t+L-1           t+L             t+L+h          t+L+h+1
         emette   legge i registri   scrive il banco  SEND esce        arriva, scrive  il valore si legge
         (indir.) (dati da BRAM)     (pipeline, LST)  (collegamento x) parte rete
```

Rete (r. 77-79): un registro per collegamento x e y per nodo, un arrivo per ciclo: corrisponde a come il compilatore
conta i collegamenti (`calendario.py` r. 198-209 e 233-240: `(t + L + i, nodo, d)` e arrivo `t + L + len(via)`).
Nessun arbitro serve perché il compilatore non mette mai due messaggi sullo stesso collegamento nello stesso ciclo.

Un guasto realistico per ogni percorso nuovo: (a) programma P2 con `isa` = 1 rimasto nel JSON (`compila.py` r. 173 lo
scrive fisso): il modello v2 lo rifiuta → errore chiaro, non silenzioso; (b) messaggio sullo stesso collegamento:
asserzione del banco (r. 79); (c) un registro della pipeline nella parte della rete: il modello v2 lo ferma (P1).

Sicurezza: nessun dato esce dalla macchina, nessun segreto, niente soldi (niente sintesi: r. 6-7).

**Passaggio di mano (trace advisory):** (1) il file `.fnxp` v2 scritto da P2; (2) lo usano tutti e due il modello v2 e
il banco RTL; (3) se il JSON resta `isa` = 1 o senza `Rn`, i due lo leggono in modo diverso (il modello v2 lo tratta
come v1 senza regola nuova, il core lo esegue lo stesso) e un programma che viola la v2 passerebbe. Traccia: `compila.py`
r. 173 scrive `'isa': 1` → P2 deve riscriverlo a 2 e aggiungere `Rn` → il modello v2 (P1) deve rifiutare un file v2
senza `Rn` → il banco RTL deve leggere `Rn` dal file e fermarsi se non è 256 (il banco N4 ha Rn fisso: r. 25, `wan`
da 8 bit, e r. 38 `&ra[10:8]`). Questo è un punto da scrivere nel piano (task T9), non un rilievo con prova.

**Due forme (design-twice).** Il piano aggiunge moduli nuovi (core, banco, porta dell'host).
- Forma A (del piano): banco che scrive una traccia e legge tutto lo stato con N1 a ogni Vcycle; confronto dopo.
- Forma B: banco "a passo" nello stesso processo: il banco Verilator chiama la libreria del modello C++ v2
  (`fnxm_*` come oggi da `veloce.py`) ciclo per ciclo e confronta gli effetti in memoria; a ogni Vcycle un hash dello
  stato; lettura completa con N1 solo su Vcycle scelti e nelle prove di P6.
  ```
  int  banco_passo(Vcore *rtl, void *modello, int vcycle);   // not implemented
  bool confronta_effetti(const Effetto *rtl, const Effetto *mod, int n);  // not implemented
  uint64_t hash_stato_n1(Vcore *rtl);                         // not implemented
  ```
  Scelta: **B per le corse lunghe (P5), A per le prove brevi (P4)**: B nasconde dietro una sola chiamata il confronto e
  non scrive miliardi di righe (M1). Deciso da Claude, da rivedere.

Otto segnali rossi:
1. Modulo poco profondo: nessuno visto nel piano.
2. Informazione che perde: R = 2.048 e Rn = 256 sono fissi nel banco N4 (r. 25, 38) e scritti anche nel file del
   programma: il banco RTL deve controllare che il file dica gli stessi numeri (T9).
5. Proprietà divisa: due copie del modello C++ (fase 2 v1 e fase 3 v2). L'ha chiesto il coordinatore; un errore
   corretto in una non arriva all'altra. Fix: nel README della copia scrivere da quale sha256 viene e cosa cambia.
8. Lista copiata a mano: la decodifica RTL ripete `isa.csv` (anche `corsia.v` r. 46-49 ha le maschere a mano). Fix:
   una prova che codifica ogni riga di `isa.csv` con `isa.py` e la fa decodificare al core (le prove dirette di P4
   lo fanno se coprono tutte le 26 righe), o la tabella generata da `isa.csv`.
3, 4, 6, 7: non visti.

Rilievi dell'architettura: M1, M2 (sopra). Dispositions: R1 accepted, R2 accepted (registro).

### 2. Qualità del codice
- Struttura per moduli: va bene (cartelle solo in `fase3/`).
- Codice comune: il riuso possibile è `corsia.v` (M5) e `test_fuzz.py` (B5). Rubrica: chiamanti veri = `corsia.v`
  (r. 170-188, ALU) e il core proposto (ipotesi, non codice esistente); il risparmio non si può contare senza il core:
  stima 150-250 righe di ALU non riscritte (STIMATO), più il formato della traccia.
- Errori e casi limite che il piano deve scrivere: comando N1 a motore in corsa (c'è, r. 56); `isa`/`Rn` nel file
  (T9); L più piccolo della profondità vera della pipeline nelle prove a caso con "L diversi" (r. 54): il banco deve
  rifiutare L sotto il minimo del core; `LLD` con δ ≤ L − 1 (sopra).
- Nota per chi scrive P2 (non è un rilievo: non l'ho provato): l'allocatore v1 tiene occupato un valore mai letto solo
  fino al ciclo di emissione (`calendario.py` r. 293-294, `max(fine, z.t)`); per la regola "un effetto in volo per
  registro" un valore mai letto dovrebbe occupare il registro fino a t + L (pipeline) o all'arrivo (rete). La prova di
  P2 (modello v2 che accetta il programma) lo troverebbe; meglio scriverlo bene subito.

Dispositions: nessun rilievo nuovo oltre M5, B5.

### 3. Prove

Quadro delle prove: CLAUDE.md non ha una sezione "Testing"; nel repo 53 file di prova (Python, script a mano, nessun
framework unico). Il piano usa Verilator e script Python come la fase 2: va bene, nessun framework nuovo.

File di prova esistenti letti: `tb_rete.sv` (banco N4), `test_fuzz.py` (modelli), `motore.cpp` (modi controllato e
veloce). I componenti nuovi sono proposte: il diagramma sotto segna cosa serve.

```
PERCORSI DEL CODICE (proposti)                          FLUSSI DELL'UTENTE (host / banco)
[+] P3 core RTL                                          [+] carica → corri → leggi
  ├── fetch + coda + NOP #n                                ├── [GAP] carica .fnxp v2 con N1 (P4)
  │   ├── [GAP] NOP #65.535, programma < VCPL              ├── [GAP] Vcycle con ingressi del banco reattivo (P5)
  ├── ALU 24 istruzioni (+ LLD/LST)                        ├── [GAP] lettura completa dello stato (M1: quando)
  │   ├── [GAP] prove dirette per istruzione + limiti      └── [GAP] comando a motore in corsa → errore (P6)
  │   └── riuso possibile: corsia.v (M5)                 [+] stati d'errore
  ├── banco N4 (★★★ TESTED da solo: tb_rete.sv,            ├── [GAP] file isa = 1 o senza Rn (T9)
  │   799.992 letture, guasto preso)                       └── [GAP] asserzione: due messaggi su un collegamento
  │   └── [GAP] nel core: confine 1.791/1.792
  ├── memoria LLD/LST con predicato
  │   └── [GAP] LLD prima/dopo LST stesso indirizzo
  ├── rete del toro
  │   └── [GAP] h = 0, giro del toro, solo y, arrivo + lettura a t+L+h+1
  └── XSEND buffer → [GAP] due macchine nel banco
[+] P1 copia v2 dei modelli
  ├── regola v2 → [GAP] prova + guasto (rd ≥ R−Rn, SEND rd < R−Rn)
  └── traccia "ciclo visibile" → [GAP] calcolata, non presa dal modo veloce (nota sopra)
[+] P2 programmi v2 → [GAP] stesso VCPL + modello v2 = interprete (PicoRV32, Rocket k 32)

COVERAGE: 1/17 percorsi con prova (6%)  |  Codice: 1/12  |  Flussi: 0/5
QUALITY: ★★★:1 ★★:0 ★:0  |  GAPS: 16 (tutti previsti dal piano in P1, P4-P7 tranne T9 e M1)
Legend: ★★★ comportamento + limiti + errori | ★★ caso normale | ★ fumo
```

Le prove mancanti sono quasi tutte già nel piano (P4 dirette e a caso, P5 chip veri, P6 N1, P7 guasti). Da aggiungere:
- file `isa` = 1 o senza `Rn` rifiutato dal banco e dal modello v2 (T9);
  Value: protects=file v2 coerente fra modello e core; fails_when=P2 lascia isa 1; why_new=nessuna prova lo guarda; seam=none; no_claim=none beyond protects
- ogni riga di `isa.csv` decodificata dal core (segnale rosso 8);
  Value: protects=decodifica RTL = isa.csv; fails_when=un campo spostato a mano; why_new=le prove a caso non usano tutte le forme; seam=none; no_claim=istruzioni non in isa.csv
- regressione (REGOLA DI FERRO): i modelli originali della fase 2 non si toccano; la copia v2 deve passare le stesse 27
  prove + 67 guasti (Python) e 38 prove + 84 guasti (C++) di prima, più le nuove. È già nel piano (P1: "prove v1
  ricopiate su tutti e due"): contratto di regressione già approvato, riportato com'è.

Prove rese inutili da questo piano: nessuna.
Piano delle prove salvato: `/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261221-122721.md`.
Nessun LLM nel piano: niente eval.

Dispositions: T9 e la prova di `isa.csv` accettate come aggiunte (R9, deciso da Claude, da rivedere).

### 4. Prestazioni
- Memoria del banco Verilator: Rocket piccolo a 36 core, per core 4 × 2.048 × 17 + 4 × 256 × 17 bit di registri,
  4.096 × 64 di programma, fino a 16.384 × 16 di memoria: circa 3 MB in tutto (STIMATO): nessun problema.
- Tempo: M1 (confronto completo e traccia); la velocità di Verilator sul core non è misurata: il piano lo dice (P5,
  piano B "meno cicli, Verilator a più thread").
- Rilievi: M1. Dispositions: R1 accepted.

### Voce esterna
`CODEX_MODE: not_installed` (`codex` non c'è; `codex_reviews` non è "disabled"). Per il compito, la seconda opinione
indipendente la fa **un'altra istanza di Claude, a parte**: qui non è stata lanciata e i suoi rilievi non sono in
questo rapporto. outside_status: unavailable (in questo giro), da completare con il revisore esterno.

### Decisioni finali
TODOS.md: None (il file non esiste; nessun rinvio da tracciare).

---

## Registro delle decisioni

Ogni rimedio è una correzione del piano da fare **dal thread che possiede il piano** (questo rapporto non cambia il
piano). Opzioni: A) correggere come proposto; B) lasciare com'è. Raccomandazione sempre A. Tutte: **deciso da Claude,
da rivedere** (nessuna rientra nei casi 1-5 di `CLAUDE.md`: niente soldi, niente di irreversibile).

| ID | Rilievo | Valore di oggi nel piano | A (scelta) | B | Stato |
| --- | --- | --- | --- | --- | --- |
| R1 | M1 | confronto completo a ogni Vcycle, traccia senza dire dove | completo ogni N Vcycle + hash a ogni Vcycle; traccia in memoria nello stesso processo; dire se la porta è per core | com'è | approvato (Claude, da rivedere) |
| R2 | M2 | N1 in P6, usata da P4/P5 | porta in P3; P6 solo prove, comando in corsa, fotografia, testi; stima P6 rifatta | com'è | approvato (Claude, da rivedere) |
| R3 | M3 | Rocket piccolo k 8, 3×3 | k 32, 6×6, VCPL 1.531 (o `--k 8` con motivo); stima P5 rifatta | com'è | approvato (Claude, da rivedere) |
| R4 | M4 | review solo in P8 | giro review + revisore dopo P1-P2 e dopo P3-P4; P8 finale | com'è | approvato (Claude, da rivedere) |
| R5 | M5 | corsia.v non citata | riga in §1, cosa si riusa; stime P3/P4/P7 riviste | com'è | approvato (Claude, da rivedere) |
| R6 | B1 | 17,5 g | 17,0 g (o la riga mancante) | com'è | approvato (Claude, da rivedere) |
| R7 | B2 | P0 "macchina nuova" 0,5 g | P0 già in parte fatto, stima ridotta | com'è | approvato (Claude, da rivedere) |
| R8 | B3, B4, B5 | frasi incomplete | O7 "con la soluzione A"; piano B di P1 senza traccia scritto; `test_fuzz.py` base del generatore | com'è | approvato (Claude, da rivedere) |
| R9 | prove nuove | — | prova del file `isa`/`Rn` (T9) e di tutte le righe di `isa.csv` | non aggiungerle | approvato (Claude, da rivedere) |
| R10 | struttura | Original arrangement | Original arrangement | Smaller arrangement | approvato (Claude, da rivedere) |

Approval readiness: PASS (R1-R10, risposte: "deciso da Claude, da rivedere", autorizzato dal compito e da `CLAUDE.md`
"gstack e revisore esterno", ultimo punto).

## Cosa NON è in scopo (considerato e lasciato fuori)
- Sintesi, frequenza, shell F2: fase 3 a pagamento, serve il sì di Mirco (il piano lo dice, r. 90).
- Parte 2 del giro di N Vcycle: serve prima `isa` = 3 dal padrone (r. 91-92).
- Portare davvero il compilatore alla v2 (ISA §9): lavoro a parte; P2 è solo uno strumento di prova.
- Cruscotti o misure di velocità del core in Verilator: non chiesti.

## Cosa esiste già (riuso)
- Riusato dal piano: banco N4 (`rf_diviso_rete256_lutram.v`, dal suo posto), modelli fase 2 (copia), compilatore (da
  fuori, con la sostituzione di `_registri` già usata in 3 file), `prova_pico_cpp.py`, `prova_rocket_cpp.py`,
  `fase1/banco/`, strumenti.
- Da aggiungere al riuso: `corsia-calendario/registri/corsia.v`, `tb_corsia.sv`, `prova_corsia.py`, `guasti_corsia.py`
  (M5); `fase2/modello/test/test_fuzz.py` (B5); `n4-memoria/banco-diviso/registri_divisi.py` per contare i vivi prima
  di P2 (l'ho usato qui su PicoRV32).

## Modi di guasto

| Percorso nuovo | Guasto realistico | Coperto da prova? | Gestione dell'errore | Silenzioso? |
| --- | --- | --- | --- | --- |
| P2 → file v2 | `isa` resta 1, `Rn` assente | no (T9) | il modello v2 deve rifiutare | sì oggi → **da coprire con T9** (non è un buco critico: P1 può rifiutare, va solo scritto) |
| P2 allocatore | valore mai letto riusato prima di t + L | sì: il modello v2 lo ferma | errore del modello | no |
| core: latenza | scrittura un ciclo dopo | sì: traccia (P4) | — | no |
| rete | due messaggi su un collegamento | asserzione (r. 79) | ferma la simulazione | no |
| N1 | comando a motore in corsa | prova di P6 | errore leggibile | no |
| P5 corse lunghe | confronto completo troppo lento, traccia oltre il disco | no | piano B "meno cicli" | no (si vede), M1 |
| copia v2 del modello | errore nell'oracolo, rivisto tardi | review in P8 | — | sì fino a P8 → M4 |

Buchi critici (nessuna prova, nessuna gestione, silenzioso): **0** (il caso del file v2 ha una gestione possibile nel
modello v2 che il piano prevede in P1; va solo scritta e provata, T9).

## Lavoro in parallelo

| Passo | Moduli | Dipende da |
| --- | --- | --- |
| P1 copia v2 dei modelli | `lab/rtl-fpga/fase3/modello/` | — |
| P2 programmi v2 | `lab/rtl-fpga/fase3/programmi/` (compilatore solo letto) | — (prova finale con P1) |
| P3 core RTL + porta dell'host | `lab/rtl-fpga/fase3/rtl/` | — |
| P4 banco e prove | `lab/rtl-fpga/fase3/banco/` | P1, P3 |
| P5 chip veri | `banco/` | P2, P4 |
| P6 N1 (prove, fotografia, testi) | `rtl/`, `banco/`, `docs/rtl-fpga/fase3/` | P3, P4 |
| P7 guasti | `rtl/`, `banco/` | P4-P6 |

Corsie: A: P1 → (P4); B: P2; C: P3 → (P4). Esecuzione: A + B + C insieme, poi P4, poi P5 e P6 (cartelle in comune:
in fila), poi P7. Conflitti: `banco/` è di P4, P5, P6, P7: in fila. 3 corsie, 3 in parallelo / 4 in fila.

## Compiti

- [ ] **T1 (P2, umano: ~2h / CC: ~10min)** — piano §2 — confronto completo ogni N Vcycle + hash, traccia in memoria
  - Surfaced by: Prestazioni — M1 · Files: `PROGETTO-fase3.md` §2, §3 P4-P5 · Verify: nuova rilettura del piano
- [ ] **T2 (P2, ~1h / ~5min)** — piano §3 — porta dell'host in P3, P6 solo prove e testi, stima rifatta
  - Surfaced by: Architettura — M2 · Files: `PROGETTO-fase3.md` §3 · Verify: rilettura
- [ ] **T3 (P2, ~30min / ~5min)** — piano §1, §3 P5 — Rocket piccolo k 32, VCPL 1.531, stima P5
  - Surfaced by: Scope — M3 · Files: `PROGETTO-fase3.md` r. 25, 55 · Verify: `m-gen.txt` r. 49
- [ ] **T4 (P2, ~15min / ~2min)** — piano §3 Ordine — giri di review dopo P1-P2 e P3-P4
  - Surfaced by: Prove — M4 · Files: `PROGETTO-fase3.md` r. 58, 66 · Verify: rilettura
- [ ] **T5 (P2, ~1h / ~10min)** — piano §1 — riga per `corsia.v` e banco, riuso e stime
  - Surfaced by: Scope — M5 · Files: `PROGETTO-fase3.md` §1, §3 · Verify: rilettura
- [ ] **T6 (P3, ~5min / ~1min)** — totale 17,0 g · B1 · r. 59
- [ ] **T7 (P3, ~10min / ~2min)** — P0 già in parte fatto · B2 · r. 50
- [ ] **T8 (P3, ~15min / ~3min)** — frasi di O7, piano B di P1, `test_fuzz.py` · B3-B5 · r. 21, 51, 54
- [ ] **T9 (P2, ~2h / ~15min)** — P1/P4 — file `isa` = 2 con `Rn` controllato dal modello v2 e dal banco; prova di
  tutte le righe di `isa.csv` sul core · Surfaced by: Architettura (passaggio di mano), Prove · Verify: prove nuove in P4

Rapporto ore umane / CC: documenti ~10×, prove ~50× (ipotesi della skill).
Lista JSONL per `/autoplan`: **non salvata** (andrebbe in `.gstack/tmp/` dentro il repo, e il compito vieta di
scrivere altri file del repo); il contenuto è la lista qui sopra. `gstack-tasks prior`: `PRIOR_TASKS: none`.

## Decisioni non risolte
- `cross_project_learnings` di gstack: lasciato non impostato (caso 4 di `CLAUDE.md`, da chiedere a Mirco). Non tocca
  il piano.

## Riepilogo
- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 righe emesse (`PLAN_REALITY` sotto), 2 premesse non verificate
- Architecture Review: 2 issues found (M1, M2)
- Code Quality Review: 0 issues found (oltre M5, B5 dello Scope)
- Test Review: diagram produced, 16 gaps identified (15 già previsti dal piano in P1, P4-P7; 1 nuovo: T9)
- Performance Review: 1 issue found (M1, lo stesso dell'Architettura: nel totale contato una volta)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: None
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 1 (impostazione di gstack, fuori dal piano)
- Outside voice: Codex non installato; seconda opinione fatta a parte da un'altra istanza di Claude (non in questo rapporto)
- Parallelization: 3 lanes, 3 parallel / 4 sequential
- Lake Score: N/A (nessuna risposta con punteggio di completezza)

Conto dei rilievi del giro 1: CRITICO 0, ALTO 0, MEDIO 5, BASSO 5. Esito: **PULITO** (zero critici e zero alti
provati). I medi e i bassi vanno corretti o motivati, e la correzione ripassa da un revisore nuovo (regola di
`CLAUDE.md`).

## Rilievi tolti (sotto la soglia di prova)
- Rete: la frase "il collegamento y quello che ha finito x" (r. 78) non nomina i messaggi che arrivano da y − 1 o che
  partono con dx = 0; letta come "ha finito i salti in x" è giusta. Non è un errore provato.
- Piano B di P6 ("l'host usa le stesse porte del core con un selettore") è uguale al piano A di §4 r. 82-84: il vero
  piano B è il programma di scarico. Solo forma.
- Velocità di Verilator sul core: non misurabile senza il core; per questo M1 dà rapporti, non ore.

## Appendice: prove e comandi
- `python3 /tmp/rev-f3-eng/conti.py` → "totale stime (somma): 17.0", "totale stime (altro ordine): 17.0"; "pico parole di
  registri per Vcycle 8192 | rapporto con VCPL (porta unica): 12.9 | (una porta per core): 3.23"; "rocket_piccolo_k32
  parole di registri per Vcycle 65536 | rapporto ... 42.8 | ... 1.34"; "pico cicli di corsa 394673455 cicli di lettura
  (porta unica, solo registri) 5091598336"; "effetti Rocket piccolo ...: 410016000"; "effetti PicoRV32, tetto ...:
  1578693820". Il programma (dati presi da `PROGETTO-fase3.md` §3, `modello-cpp.txt` §6-7, `t8-pico-oggi.txt`,
  `m-gen.txt` r. 49, `ISA.md` §1):
  ```python
  stime = {'P0': 0.5, 'P1': 1.5, 'P2': 1, 'P3': 4, 'P4': 3, 'P5': 1, 'P6': 2.5, 'P7': 1, 'P8': 2.5}
  print('totale stime (somma):', sum(stime.values()))
  t = 0.0
  for k in sorted(stime, reverse=True):
      t += stime[k]
  print('totale stime (altro ordine):', t)
  R, W_URAM = 2048, 16384
  casi = {'pico': dict(k=4, vcpl=635, vcycle=621533), 'rocket_piccolo_k32': dict(k=32, vcpl=1531, vcycle=24000)}
  for n, c in casi.items():
      reg = c['k'] * R
      print(n, 'parole di registri per Vcycle', reg, '| rapporto con VCPL (porta unica):', round(reg / c['vcpl'], 1),
            '| (una porta per core):', round(R / c['vcpl'], 2))
      mem = c['k'] * W_URAM
      print(n, ' con W = 16.384 in ogni core: parole per Vcycle', reg + mem, 'rapporto', round((reg + mem) / c['vcpl'], 1),
            'per core', round((R + W_URAM) / c['vcpl'], 1))
      print(n, ' cicli di corsa', c['vcpl'] * c['vcycle'], ' cicli di lettura (porta unica, solo registri)', reg * c['vcycle'])
  print('effetti Rocket piccolo (17.084 istruzioni per Vcycle x 24.000):', 17084 * 24000)
  print('effetti PicoRV32, tetto (4 core x 635 cicli x 621.533):', 4 * 635 * 621533)
  ```
- `registri_divisi.py /tmp/rev3/pico.fnx --F 1 --k 4 -o /tmp/rev-f3-eng/pico-k4` → "massimo per core: P 215, N 48, H
  59, E 29, T 252"; "core che non stanno nel banco diviso: 4 su 4; motivi {'E>0': 4}"; "VALORI VIVI insieme, massimo
  per core: Pv 197, Nv 32, Hv 59; core che non stanno con un allocatore per metà: 0 su 4". (Il file `pico.fnx` era in
  `/tmp/rev3/`, lasciato da un'altra prova; sha256 42c73f1085104117; 1.987 operazioni come il PicoRV32 della fase 2:
  non l'ho rifatto da capo.)
- `/home/claude/strumenti/inst/bin/verilator --version` → "Verilator 5.054 2026-11-01 rev v5.054"; `firtool --version`
  → "LLVM version 24.0.0git"; `df -h /` → 57 GB liberi.
- `gstack-plan-reality rows --phase eng`, `gstack-decision-search --scope branch --recent 50` (vuoto),
  `gstack-tasks prior --phase eng-review` (`PRIOR_TASKS: none`), `gstack-review-read` (`NO_REVIEWS` prima di questo).

## Review Readiness Dashboard (da `gstack-review-read`, dopo il log di questo giro)

```
+====================================================================+
|                    REVIEW READINESS DASHBOARD                       |
+====================================================================+
| Review          | Runs | Last Run            | Status      | Required |
|-----------------|------|---------------------|-------------|----------|
| Eng Review      |  1   | 2026-12-21 12:31    | ISSUES OPEN | YES      |
| CEO Review      |  0   | —                   | —           | no       |
| Design Review   |  0   | —                   | —           | no       |
| Adversarial     |  0   | —                   | —           | no       |
| Outside Voice   |  1   | 2026-12-21 12:31    | unavailable | no       |
+--------------------------------------------------------------------+
| VERDICT: NOT CLEARED — Eng Review con rilievi aperti (5 MEDIO, 5    |
| BASSO); seconda opinione da un'altra istanza, a parte               |
+====================================================================+
```

Passo seguente (Review Chaining): non c'è interfaccia utente (niente `/plan-design-review`); `/plan-ceo-review` non
serve (nessun cambio di prodotto). Resta una sola strada: correggere il piano (T1-T9), poi revisore esterno nuovo.
Modello per l'implementazione: lo sceglie chi lancia il thread (qui non si cambia niente).

## Appendice: copia del piano rivisto
Invariata, dal commit `c4c56f5e` (sha256 `a529a82eedb25df8`), dentro un blocco di testo (i titoli del piano qui non
sono titoli di questo rapporto).

````text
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
| Memoria del core: O7 (lr10 sta in 64 KiB), O8 (memoria dati solo in 1 core su N, sì di Mirco 18/12), O5 (programma condiviso: no per ora) | `docs/rtl-fpga/n4-memoria/N4-MEMORIA.md`, `RISULTATI-A4-A2.md` | W resta ≤ 32.768 parole (2 URAM); memoria dati come parametro per core (O8), programma uno per core (O5 no) |
| Modello Python di riferimento v1 | `lab/rtl-fpga/fase2/motore/modello_rif.py`, `isa.py`, prove in `motore/test/` (27 prove, 67 guasti) | copia in `fase3/modello/` e porta alla v2 |
| Modello C++ v1 (controllato + veloce) | `lab/rtl-fpga/fase2/modello/motore.cpp`, `veloce.py`, `esporta.py`, `corri.cpp`, prove in `modello/test/` | copia in `fase3/modello/` e porta alla v2; aggiungo la traccia degli effetti ciclo per ciclo |
| Compilatore v1 (scrive `isa` = 1; sceglie i registri dei `SEND` senza guardare la parte) | `lab/rtl-fpga/fase2/compilatore/` (`calendario._alloca` r. 278-320) | usato da fuori, non cambiato: un file mio sostituisce, solo nel mio processo, la scelta dei registri con una a due parti (§3, P2) |
| Programmi veri e banchi | `fase2/modello/prova_pico_cpp.py`, `prova_rocket_cpp.py`, `fase1/banco/`, `installa.sh` | PicoRV32 (k 4, VCPL 635, RIPORTATO da `fase2/risultati/t8-pico-oggi.txt`) e Rocket piccolo (k 8, toro 3×3, RIPORTATO da `fase2/risultati/m-gen.txt`) |
| Parole strette (CPU, giro 5) | `docs/rtl-fpga/luce-giro5-ia/RISULTATO-parole-strette.md` | è un lavoro sulla CPU, non sul core FPGA: non lo rifaccio e non serve qui |
| N1 descritto | `docs/rtl-fpga/controllo-piano/CONTROLLO.md` §N1 (2,5-4 g) | lo faccio in questo thread |
| Core RTL del motore | **non esiste** (cercato: nessun `.v`/`.sv` del core in `lab/rtl-fpga/`, nessun `CL.md`) | lo scrivo |

## 2. Cosa vuol dire "stessi risultati del modello, ciclo per ciclo"

Due confronti, tutti e due a ogni corsa:
1. **Ogni ciclo del core:** il core RTL scrive una traccia di ogni effetto (registro della pipeline, arrivo di un
   `SEND`, scrittura in memoria, casella di `XSEND`) con il ciclo in cui diventa visibile; la copia v2 del modello C++
   scrive la stessa traccia. Devono essere uguali riga per riga, ciclo compreso.
2. **Ogni Vcycle:** a fine Vcycle l'host legge con N1 **tutto** lo stato di ogni core (V e C dei 2.048 registri, le W
   parole di memoria) e lo confronta con il modello. Così N1 si prova insieme al core.

Il core RTL non controlla le regole strette (ISA §2 punto 5): si provano solo programmi che il modello v2 accetta. Un
programma sbagliato lo ferma il modello, non il core.

## 3. Le parti del lavoro, stima da senior e piano B

Stime STIMATE, in giorni di lavoro di un ingegnere senior (come `PIANO-v4.md`). Il piano dava 10,5 g per "core in RTL
provato con Verilator" e 2,5-4 g per N1; la porta del modello alla v2 è nuova (non c'era perché il core doveva nascere
sulla v1).

| Parte | Cosa | Stima | Motivo | Piano B |
| --- | --- | --- | --- | --- |
| P0 | Strumenti da `installa.sh` (Verilator 5.054 da sorgente, CIRCT, KaHyPar), gstack | 0,5 g | macchina nuova (regola della sezione 5) | se una versione non si scarica: la stessa da un'altra fonte con lo sha256 fissato, chiedendo prima |
| P1 | Copia v2 dei modelli: `isa` = 2 e `Rn` nel file; regola v2 (pipeline solo sotto R − Rn, `SEND` solo sopra) nel Python e nel C++ (modo controllato); traccia degli effetti nel C++; prove v1 ricopiate su tutti e due + prove e guasti della regola nuova | 1,5 g | il cambio è piccolo (una regola, un parametro), il grosso sono le prove e il C++ in due modi | la v2 cambia solo una regola, non la semantica: il modello v1 originale esegue un programma v2 uguale; si confronta con quello (campo `isa` riscritto in una copia del file) e la regola v2 la controlla un programma a parte |
| P2 | Programmi v2 veri: file mio che usa il compilatore da fuori e sostituisce solo nel suo processo `calendario._registri` con una scansione lineare a due parti (valori della pipeline e padroni sotto 1.792; arrivi dei `SEND` e copie dello stato sopra); prova: stesso VCPL di oggi, modello v2 uguale all'interprete su PicoRV32 e Rocket piccolo | 1 g | l'allocatore di oggi è una funzione sola (`calendario.py` r. 278-320); la regola nuova non sposta il calendario | se un core non sta nelle due parti: k più alto; se no, programmi v1 riscritti da un rinomina-registri statico sul file (più lento da scrivere, +1 g) |
| P3 | Core RTL: lettura delle istruzioni con una piccola coda (per i `NOP #n`), decodifica, 26 istruzioni (somme e catene, prodotti, logica, spostamenti, fette, confronti, scelta, `LUT` con la tabella da 32 voci), memoria locale (`LLD`/`LST` con predicato), banco N4, uscita dei `SEND` al ciclo t + L, rete del toro senza code (il compilatore garantisce un messaggio per collegamento e un arrivo per core per ciclo), buffer degli `XSEND`, macchina NX × NY con il contatore del Vcycle | 4 g | un core in ordine senza salti e senza blocchi, con L fisso: semplice ma con molte istruzioni; la rete senza arbitri è piccola | se L = 14 non basta a qualche unità in simulazione (non succede: il prodotto e la URAM vogliono 3-4 stadi, STIMATO), L è un parametro; la frequenza si vede solo con la sintesi (fase 3 a pagamento) |
| P4 | Banco Verilator in C++: carica il `.fnxp` con la porta dell'host, corre i Vcycle, scrive la traccia, legge lo stato; confronto con la copia v2 del modello C++; prove dirette per ogni istruzione e valori limite; generatore di programmi v2 a caso **validi** (filtrati dal modello v2), da 1 a 16 core, L e toro diversi | 3 g | il banco è la parte che trova gli errori; programmi a caso validi coprono tempi e rete che le prove dirette non vedono | se il banco C++ è lento da scrivere, il primo giro passa da Python con `ctypes` (più lento, stesse prove) |
| P5 | Chip veri sul core RTL: PicoRV32 con il firmware intero (fino a "ok", 621.533 cicli RTL, RIPORTATO dalla fase 1) e Rocket piccolo (24.000 cicli come la fase 1, o quanti ne bastano in tempo); stato uguale al modello v2 e all'interprete | 1 g | i programmi veri hanno forme (catene lunghe, molti `SEND`) che il caso non genera | se Rocket è troppo lento in Verilator: meno cicli (dichiarato) e Verilator a più thread (`verilator-veloce/`) |
| P6 | N1: porta dell'host (fra due Vcycle, a motore fermo) su registri V e C, memoria locale, programma, tabella delle funzioni; un comando a motore in corsa non fa niente e accende un errore leggibile; prove: lettura di tutto lo stato uguale al modello, scrittura e rilettura, fotografia ripristinata e corsa uguale; testo della regola per l'ISA e bozza della voce in `CL.md` (in `docs/rtl-fpga/fase3/`, da passare al padrone) | 2,5 g | `CONTROLLO.md` §N1 stima 2,5-4 g; la parte bassa perché il caricamento del programma (P4) usa già la stessa porta | se la URAM non ha una porta libera: l'host usa le stesse porte del core con un selettore, solo a motore fermo (è già il progetto qui, nessuna porta in più); se anche questo non va, il programma di "scarico" con `XSEND` di `CONTROLLO.md` §N1 |
| P7 | Guasti messi apposta nel core RTL (uno per istruzione, rete, tempi, memoria, porta dell'host), tutti presi dalle prove | 1 g | regola del progetto: nessuna prova senza un errore che prenderebbe | se un guasto non è preso: prova nuova, poi di nuovo tutti |
| P8 | gstack (`plan-eng-review` su questo piano, `review` completa sul codice) e revisore esterno, giri fino a PULITO | 2,5 g | come `PIANO-v4.md` fase 3 | — |
| **Totale** | | **17,5 g, 0 €** (STIMATO) | | |

Il controllo delle stime (`PIANO-v4.md` §5, ±30%) vale parte per parte. Nei lavori di questo progetto fatti da Claude
la durata vera è stata molto più corta della stima da senior (per esempio 3 g stimati e 2,5 ore fatte,
`luce-giro5-ia/RISULTATO-parole-strette.md`, RIPORTATO): se succede anche qui, il codice si rivede da capo con la
`review` completa e il revisore esterno prima di chiuderlo, come dice la regola.

**Ordine:** P0 → P1 → P2 (in parallelo con l'inizio di P3) → P3 → P4 → P5 → P6 → P7 → P8. Dopo ogni parte: commit e push
su `claude/agenti`.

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
  parametro (O8: un core senza memoria non ha la URAM).

## 5. Cosa NON è in questo lavoro

- Sintesi (frequenza, LUT, BRAM veri), shell F2, DMA, simulazione con il kit AWS: fase 3 a pagamento, con il sì di Mirco.
- La "parte 2" del giro di N Vcycle nel core (`PIANO-v4.md` fase 3): serve prima la regola `isa` = 3 dal padrone
  dell'ISA. La propongo a Mirco alla fine, con il core pronto.
- Il compilatore portato alla v2 per davvero: lavoro a parte (ISA §9). Il file di P2 è uno strumento di prova, dichiarato.
- O8 nel compilatore e nell'ISA (W per core): il core lo regge come parametro, il resto è lavoro a parte.

## 6. Revisione

(qui la tabella dei giri: gstack `plan-eng-review` sul piano, poi `review` completa sul codice, revisore esterno
nuovo a ogni giro)
````

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | Codex (non installato); seconda opinione a parte da un'altra istanza di Claude | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN | 3 issues, 0 critical gaps (più 2 MEDIO e 5 BASSO dello Scope Challenge) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); la seconda opinione la fa a parte un'altra istanza di Claude, non contata qui.
- **VERDICT:** nessuna revisione CLEAR — eng review required (giro 1: 0 CRITICO, 0 ALTO, 5 MEDIO, 5 BASSO; PULITO per la regola del progetto, ma i medi e i bassi sono aperti).

**UNRESOLVED DECISIONS:**
- `cross_project_learnings` di gstack non impostato (caso 4 di `CLAUDE.md`: da chiedere a Mirco)
