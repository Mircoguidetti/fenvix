Esito: PULITO. 0 / 0 / 1 / 3

# gstack review completa, giro 4 del codice, su `lab/rtl-fpga/lane-compiler/` (24/12/2026)

Voti: critici / alti / medi / bassi. "Pulito" secondo la regola del progetto: zero critici e zero alti. Il medio va corretto o motivato, e la correzione va riletta.
Skill `review` con tutti gli specialisti, applicati da me uno dopo l'altro (compito: nessun altro agente). Gli script di gstack non sono stati usati: niente telemetria, niente registro, niente `gstack-gate-diff`.
Prove mie in `/tmp/rv4a/`, un processo alla volta. MISURATO = programma eseguito; LETTO = solo file e riga.

**Risposta alle domande**
- **Scrive un programma che calcola una cosa diversa dal chip?** Non ho trovato nessun caso.
- **I controlli dicono giusto un programma sbagliato?** Non ho trovato nessun caso.
- **Rifiuta un chip che potrebbe compilare?** Solo in un caso molto raro, con più di 4.100 parole di uscita (rilievo 2). L'ho provato in scala ridotta. Il rifiuto del giro 3 (tante uscite, periodo corto) è risolto.
- **Il rapporto dice qualcosa di falso?** I numeri scritti sono veri. È falso il significato di un vuoto (rilievo 1).

## Cosa ho verificato (MISURATO, salvo dove è scritto LETTO)
- **Letti:** tutte le differenze dal giro 3; per intero `compile_lane.py`, `search.py`, `emit_v5.py`, `lane_registers.py`, `verify_program.py`, `graph.py`, `schedule.py`, `schedule.cpp`, `mutations.py`, `equal_changes.txt`; `carica4.py`, `modello_v5.py`, il piano, la bozza, i due rapporti del giro 3. Di `proofs.py` la prima metà, di `tests.py` le parti cambiate.
- **`tests.py`:** 39 su 39. **`sources.py check`:** 71 file uguali. In git di nuovo ci sono solo le due cartelle.
- **P1** 40 circuiti, **P2** 80, **P5** 30, da 930.000: 0 falliti. **P3** 25 circuiti: 0 falliti. Lì il programma scrive "non passa" solo perché con 25 circuiti una situazione non capita.
- **Chip a caso di tre generatori, spesso con molte uscite in più** (`fuzz4.py`, con e senza corsia): 838 programmi, 0 diversi, 0 rifiutati. In 89 il VCPL è stato alzato per la raccolta. L'altro VCPL del rapporto è sempre uguale a quello di una compilazione vera dello stesso seme.
- **Ripiego forzato** (`forced.py`, `finish` che dice "non sta" a caso): 169 programmi, 133 usciti dopo un rifiuto, 0 diversi, rapporti coerenti.
- **Programmi rovinati** (`spoil4.py`): 51 programmi, 1.955 guasti, 341 accettati ed eseguiti, 0 sbagliati. Altri 2 accettati dicono `F` = 2 con la seconda FPGA vuota: `fast_run` non li esegue e il compilatore non li scrive mai.
- **I due chip ricompilati** (8 × 8, semi 1 2 3): i tre file di tutti e due uguali byte per byte a `/tmp/work`. PicoRV32 13 s e 73 MB, Rocket 90 s e 246 MB, con la corsa di P4 accesa.
- **Il nuovo limite di attesa in `schedule.cpp`:** su 2.748 grafi (560 bloccati) stessi risultati di un limite di 100.000 cicli. Quindi non si ferma mai troppo presto, su questi grafi.
- **VCPL alzato alla raccolta:** i passi non sono mai più delle caselle (LETTO, `carica4.py`: ogni passo ne prende almeno una), quindi la condizione di `compile_lane.py` r. 79 basta. Su 16 calendari la coda degli XSEND non cambia con un periodo più lungo: alzare ancora non serve.

## Cosa NON ho verificato
- P7 e P8 non li ho rifatti. P6 dell'autore non l'ho rilanciato.
- P4 è in corso: ho letto 572 risultati, non giudico il suo esito.
- P1 sui due chip, più di una FPGA, lr10, sintesi, circuito vero, i numeri fra @ nella bozza.
- Il rilievo 2 con 4.096 parole vere e un chip che si potrebbe compilare: provato solo in scala ridotta.

## Rilievi

### 1. MEDIO. Il rapporto lascia vuoto il VCPL con la corsia, che vuol dire "nessun programma sta", ma i programmi ci sono e stanno (MISURATO)
- **Dove:** `compile_lane.py` r. 131-132 ("None when there is no such program that fits") e r. 170-171; piano §3 punto 8 ("vuoto se da quella parte nessuno sta").
- **Perché succede:** se la ricerca non trova niente di più corto, il "migliore con la corsia" è il calendario senza corsia. `cycles` guarda le istruzioni nella corsia, che sono zero, e lascia il vuoto.
- **Prova** (`none.py`: 128 registri, 16 ingressi, 8 × 8, opzioni normali): il rapporto dice `vcpl_without_lane` 252, `vcpl_with_lane` **null**. Nella riga del seme `schedule_with_lane` è 252, con 0 istruzioni nella corsia, e `do_not_fit` manca. Ho finito e controllato i calendari con la corsia già trovati: **stanno tutti**, 252 cicli con 16, 32, … 128 istruzioni.
- **Quanto pesa:** poco. Il programma è giusto e la corsia lì non serve. Nei chip a caso il ripiego sul programma senza corsia è capitato 17 volte. È medio perché la scala dice "rapporto falso". I due chip veri non ci arrivano.
- **Correzione:** dire i due casi separati. Per esempio, una riga `lane: "no gain"` quando la ricerca torna il calendario senza corsia e `do_not_fit` è vuoto. Cambiare anche la frase della funzione e quella del piano. Un test con questo chip.

### 2. BASSO. Con più di 4.100 uscite un programma troppo lungo diventa "difetto del compilatore", ferma gli altri semi e può buttare un programma già buono (MISURATO)
- **Dove:** `compile_lane.py` r. 79-83. `load` viene chiamato **prima** del controllo sulle 4.096 parole. Il contratto rifiuta per primo, con `CheckFailed`, che `first_that_fits` non prende. È nuovo di questo giro.
- **Prova 1** (`order.fnx`: 4.200 uscite su un registro e 300 su un altro, `--torus 2x1 --seeds 1 2 3`): `CheckFailed: the contract refuses the program: K3: posto 0: 4202 parole`, dopo il solo seme 1. Il codice del giro 3 diceva giusto: `no seed fits: seed 1: a program of 4202 words, more than the 4096 of a core`.
- **Prova 2, in scala ridotta** (`small3.py`: 80 registri, 320 uscite, 2 × 1, parole per core abbassate a 284): il programma con la corsia sta (273 parole), quello senza no (285). Il compilatore finisce il primo, poi prova l'altro solo per il rapporto (r. 169), e tutto si ferma con `CheckFailed`. Con le due righe scambiate: compilato, 320 cicli, rapporto `None/320`.
- **Effetto vero:** servono più di 4.100 parole di uscita **e** un core con più di 4.096 parole. Non è un chip ordinario.
- **Correzione:** spostare le r. 79-80 dopo il controllo di r. 81-83. Provato in una copia (`/tmp/rv4a/fix`): in scala ridotta il chip della prova 2 si compila. Sul chip della prova 1 torna il motivo giusto, per tutti e tre i semi. Aggiungere il caso a `tests.py`.

### 3. BASSO. Con molte uscite si prende il primo calendario, anche se nella lista del ripiego c'è un programma molto più corto (MISURATO)
- **Dove:** `compile_lane.py` r. 112-123 (il primo che sta) e `search.py` r. 52-64. Prima un calendario troppo corto per la raccolta si rifiutava e si arrivava agli altri; adesso si allunga e ci si ferma lì.
- **Prova** (`limagain.py`, opzioni normali, tutti i programmi finiti e controllati):

| Chip | Preso, semi 1 / 2 / 3 | Il più corto della stessa lista | Senza corsia |
| --- | --- | --- | --- |
| quello del giro 3 (200 registri, 2 × 2) | 154 / 150 / 155 | **128 / 122 / 121** | 214 |
| 400 registri, 4 × 4 | 139 / 139 / 139 | **113 / 108 / 104** | 114 |
| 300 registri, 4 × 4 | 118 / 118 / 117 | **84 / 82 / 86** | 90 |

  Nel primo il giro 3 aveva misurato 133 cicli con il ripiego, seme 1: ora ne escono 154.
- **Effetto:** il programma è giusto. Però negli ultimi due il rapporto avvisa che con la corsia è più lungo, mentre un programma con la corsia più corto era a portata di mano. Sul PicoRV32 questo non succede: 187 cicli con la corsia intera, almeno 389 con le parti più piccole (`parts.py`). Il Rocket non l'ho provato.
- **Correzione:** quando il VCPL è stato alzato, o la corsia non batte il programma senza, finire anche gli altri della lista e tenere il più corto. Se no, scriverlo fra i limiti.

### 4. BASSO. In `equal_changes.txt` il motivo sull'attesa è ancora falso, e un cambio dichiarato uguale non lo è (MISURATO)
- **Dove:** `equal_changes.txt` r. 4 e r. 94-96: "far more than the longest wait of a node, one more or half of them changes nothing". Da questo giro il limite **è** l'attesa più lunga, non molto di più.
- **Prova** (`idle.py`): `idle + 2` cambia il risultato in 3 grafi su 2.748 (primo: circuito 940.028). Lo vedono anche due test (`idle2.py`), e P4 stessa: `ours gets stuck, the reference does not`.
- **Effetto oggi:** nessuno, perché le prove lo vedono e P4 lo conta come visto. Ma se un giorno smettessero di vederlo, passerebbe come "uguale".
- **Correzione:** togliere la riga `idle + 2`. Per le due che restano (`idle = 1`, provate uguali) scrivere il motivo vero: dopo l'attesa più lunga tutto è arrivato, e un ciclo in meno basta ancora. Togliere anche le due righe di `compile_lane.py` che non esistono più (`sorted(made…`, `seeds=tried`: `orphans.py`).

**Consigli, non contati**
- P4 finora ha 7 cambi non visti e non ancora dichiarati: `compile_lane.py` r. 79, 167, 174, 175, `schedule.cpp` r. 92, 197, 199. Li ho guardati: non cambiano i risultati, vanno scritti con il motivo. Per la r. 197 l'ho misurato su 2.748 grafi, gli altri li ho solo letti.
- A r. 175 `p.candidate.instructions and` non serve: senza istruzioni nella corsia i due numeri sono lo stesso.

## Rilievi del giro 3, uno per uno
| Rilievo | Stato |
| --- | --- |
| `05` 1, `05b` M1: seme buttato quando non entra nel core costruito; tante uscite | **Risolto.** Il chip di allora si compila con i tre semi (150 cicli) ed è uguale all'interprete; anche 300 uscite da 1 bit, con e senza corsia. Resta la lunghezza: rilievo 3 |
| `05` 2: priorità di `--no-lane` non guardate | **Risolto.** Test nuovo e guasto in `RULES`, visto da P4 |
| `05` 3: guasto che non si compila contato come visto | **Risolto.** Il guasto nuovo dà valori sbagliati (`register r2`), e i cambi che non si compilano si contano a parte |
| `05` 4, `05b` B1: una catena lunga riempie due posti | **Risolto nel testo:** limite scritto nella bozza |
| `05` 5: frasi non vere su "il più corto" | **Risolto** nel piano, nella bozza e nel codice |
| `05b` B2: VCPL di un programma che non esiste | **Risolto.** I due numeri sono di programmi finiti e controllati (838 confronti). Resta il vuoto con un significato falso: rilievo 1 |
| `05b` B3: nessuna prova sul ripiego dai calendari trovati | **Risolto.** Il cambio in `search.py` r. 48 ora è visto da P4 |
| `05b` B4: attesa fissa di 2.000 cicli | **Risolto nel codice:** il toro 2.047 × 1 passa e ha il suo test. **A metà nel testo:** rilievo 4 |

## Piano contro codice
| Punto | Stato |
| --- | --- |
| §3 passi 0-9 | FATTO; punto 8 con il limite del rilievo 1 |
| P1, P2, P3, P5, P6 | FATTO nel codice; numeri finali non ancora scritti |
| P4 | A METÀ: corsa in corso, rilievo 4 |
| P7, P8 | FATTO nel codice; non rifatti qui. I programmi dei due chip non sono cambiati |
| Fuori dal piano | niente |

## Specialisti
| Specialista | Esito |
| --- | --- |
| api-contract | rilievo 1 (significato del vuoto), rilievo 2 (tipo di errore sbagliato) |
| cross-cutting | rilievo 2: un conto fatto solo per il rapporto può buttare un programma già buono. Nessun danno che non si annulla, niente rete, niente spese |
| data-migration | non applicabile |
| maintainability | rilievo 4 (motivi vecchi), rilievo 1 (frase della funzione) |
| performance | nessun rilievo: 90 s e 246 MB sul Rocket con tre semi |
| reliability | rilievo 2 |
| security | nessun rilievo: niente `shell=True`, niente segreti, cartella delle librerie controllata |
| simplification | solo il consiglio su r. 175 |
| state-machines | non applicabile |
| targeted | "gate": rilievo 4. Soldi, accessi, segreti: niente |
| testing | mancano i casi dei rilievi 1 e 2 |
| testing-reliability | nessun rilievo: i test nuovi possono fallire, e P4 lo mostra |

## Pre-Landing Review
PR type: application

Pre-Landing Review: 4 issues (0 critical, 4 informational)

- [INFORMATIONAL] (9/10) `compile_lane.py:131` - il vuoto dice "nessun programma sta", ma ce ne sono
- [INFORMATIONAL] (10/10) `compile_lane.py:79` - `load` prima del controllo sulle parole: errore sbagliato e niente ripiego
- [INFORMATIONAL] (10/10) `compile_lane.py:112` - preso il primo che sta, non il più corto della lista
- [INFORMATIONAL] (10/10) `equal_changes.txt:94` - motivo falso, e `idle + 2` non è uguale

**AUTO-FIXED:** niente, revisione in sola lettura.
**NEEDS INPUT:** niente di bloccante.
**Gate edits:** `gstack-gate-diff` non usato, letto a mano. Una voce di `equal_changes.txt` non regge (rilievo 4).
**Voce esterna:** non lanciata da qui (compito: nessun altro agente).
**VERDICT:** pulito, zero critici e zero alti. Prima di chiudere: il significato del vuoto nel rapporto e le due righe scambiate in `finish`, ognuno con il suo test.
