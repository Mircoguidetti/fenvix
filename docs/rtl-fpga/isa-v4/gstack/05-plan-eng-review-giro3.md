# plan-eng-review sul contratto ISA v4, giro 3 (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 3 BASSI, tutti provati. I 7 rilievi gstack e i 5 rilievi esterni del giro 2
sono corretti nel testo e nel modello.

I due medi sono regole che mancano nel testo, e si chiudono con una frase ciascuno più un controllo nel modello.

- **Bersaglio:** `docs/rtl-fpga/isa-v4/ISA-v4.md` (sha256 `85a141425ba8…`) e `isa-v4.csv` (`dfb52c4e6cca…`), commit
  `e6d46fec`, ramo `claude/agenti`. Il testo non è ricopiato qui: vale quel file a quel commit. Non l'ho modificato.
- **Skill:** gstack `plan-eng-review` 1.0.0, gstack 1.113.1.0, copia in `/home/claude/garrytan/gstack`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, in copie sotto `/tmp/rev3-plan`):**
  - `prove_v4.py` intero: 10 prove ok in 50,7 s, uscita identica a `risultati/prove.txt`; conti Python e awk identici a
    `risultati/conti.txt`;
  - i 72 guasti, rifatti tutti: 72 presi. Gli 84 controlli tolti uno alla volta, rifatti tutti: 77 visti, 7 no (r. 333,
    335, 412, 482, 515, 528, 620 del modello), come dice il testo;
  - semi nuovi: 597 programmi (semi 30000-30299) e 400 (31000-31199, F = 3, toro 4 × 2, L = 6), 0 errori;
  - la coda unica per mittente, che al giro 2 si bloccava: 800 programmi con F = 3, partenze sfalsate fino a 300 cicli,
    ritardi fino a 200 e fermate: 0 blocchi;
  - `derivati` scritti nel formato di §8 (passati da JSON) partendo dal **vero** `anticipa.py`: 349 circuiti, 1.037
    derivati ricalcolati, 0 sbagliati;
  - programmi del **vero** `compila.py` (k = 1, senza ingressi) nel modello v4 con V = 1: 300 circuiti (vedi P1);
  - da 7 a 38 operazioni, fino a 94 con le letture anticipate; righe citate di `PIANO-v4.md` (296-297, 302, 406, 409, 585,
    759); somme di §10 (13 g e 6 g): tornano.
- **NON verificato:**
  - il compilatore vero con k > 1 o F > 1: sulla macchina manca KaHyPar e non potevo installarlo;
  - le due fonti esterne (Manticore, Lotus): questa sessione rifiuta arxiv.org (403), l'altra non l'ho provata;
  - circuito, sintesi, chip veri, giorni di §10.
- I miei programmi stanno solo in `/tmp`; per ogni prova scrivo quanto basta a rifarla.
- Non ho aperto i rapporti `05b` e `06`, comparsi mentre lavoravo.

## Passi della skill

| Passo | Esito |
| --- | --- |
| Scope gate | bersaglio dato per nome: nessuna domanda |
| `gstack-skill-start`, telemetria, brain, learnings, registro | non eseguiti: scrivono fuori dal rapporto. A mano: storia git dei percorsi (3 commit, nessun ritorno indietro) |
| `gstack-plan-reality rows`, `gstack-tasks prior` | girati con lo stato in `/tmp`: nessun compito precedente |
| Aside e ricerca web | non fatti: nessun rilievo dipende da una fonte esterna |
| Design doc, offerta di `/office-hours` | nessuna ricerca fatta; scelta la raccomandazione: si salta |
| Scope Challenge, sezioni 1-4, uscite richieste | fatte, sotto |
| Outside Voice | **non fatta qui**: il mandato vieta altri agenti, la fa un'altra persona |
| Domande | non potevo chiedere: ogni rimedio è una mia raccomandazione, non una decisione presa |

## Step 0: Scope Challenge

- **Cosa c'è già:** codifica, modello v2, porta N1, `anticipa.py`, `impacchetta.py`: riusati. Giusto.
- **Complessità:** un contratto, una tabella, 5 file di prova, nessuna classe nuova dal giro 2. Ambito accettato com'è.
- **Due forme:** nessun modulo nuovo dal giro 2; il confronto è in §12. **TODOS.md:** non c'è. **Distribuzione:** niente da pubblicare.

REALITY: premise-table finding "Non rallenta nessuno se consegna e ritorno stanno insieme in Q periodi" è falso (P3), unverified=2 docs/rtl-fpga/isa-v4/ISA-v4.md:228
REALITY: already-done pass tre soli commit toccano questi file, nessun lavoro doppio docs/rtl-fpga/isa-v4/ISA-v4.md:3
REALITY: surface-check pass i comandi citati esistono e girano lab/rtl-fpga/isa-v4/LEGGIMI.md:1
REALITY: binding-decisions pass D4 rispettata: core v2 intatto, v4 in parallelo docs/rtl-fpga/PIANO-v4.md:759
REALITY: numbers finding 77 su 84 è giusto, ma l'uscita salvata non lo contiene (P4) lab/rtl-fpga/isa-v4/risultati/guasti.txt:73
REALITY: deferred-asks pass i punti che il piano lasciava alla v4 hanno una risposta in §11 docs/rtl-fpga/isa-v4/ISA-v4.md:364
REALITY: pr-count pass nessuna pull request prevista docs/rtl-fpga/isa-v4/ISA-v4.md:3

## Stato dei rilievi del giro 2

"Guasto" = guasto rifatto oggi e preso.

| Rilievo (03 = gstack, 03b = esterno) | Testo | Modello | Stato |
| --- | --- | --- | --- |
| 03 N1, 03b R1: arrivi non azzerati all'avvio | §2.6, elenco nuovo: raccolte, arrivi, due parole della fermata | `Fpga.avvia`; guasto "arrivi non azzerati all'avvio" | corretto |
| 03 N2: coda per mittente che si blocca | §5.2: da ferma i lotti vecchi si buttano; §5.1 e §5.4 riscritti | code `mittente` in `prova_code` e `prova_caso`; guasto "FPGA ferma che non butta i lotti"; miei 800 programmi | corretto |
| 03 N3: posti in comune rifiutati | §8 "Posti in comune" | due uscite uguali dal vero `compila.py` e copia completata col padrone: accettate, valori giusti | corretto; resta P1 per le costanti |
| 03 N4: valore che passa da un'uscita | §2.5 "da un posto di stato … Da un'uscita no" | "legge r600, non scritto in questo Vcycle" | corretto |
| 03 N5: costo di un Vcycle alla volta | §9 "almeno … senza contare i viaggi con l'host" | — | corretto |
| 03 N6, 03b R3: formato del file | §8: voci, `condizioni`, `derivati` con `nodi`; `cassette` tolto | i posti si ricavano dalle voci; mia prova del formato: 0 su 1.037 sbagliati | corretto |
| 03 N7: L > VCPL | §2.2 "In ogni programma L ≤ VCPL" | controllo e prova "L più lungo di VCPL" | corretto |
| 03b R2: che cosa guarda una condizione | §2.6 punto 3: i segnali durante k; da fermo si legge S(k + 1) | — | corretto |
| 03b R4: ritorno del credito | §5.4 e voce in §10 (3 g) | `ritorni` con ritardo a caso; guasto "credito che dimentica la corsa prima" | corretto; la frase sulla velocità è P3 |
| 03b R5: misura dei circuiti | "da 7 a 38 operazioni, fino a 94" | ricontati: 7, 38, 94 | corretto |

## Rilievi nuovi

### MEDI

**P1. Una costante che vale 0, e un'uscita costante, non hanno una regola: i programmi del compilatore di oggi non girano.**
`[INFORMATIONAL] (confidenza 9/10)` `ISA-v4.md:116`, `:119`, `:122`
> "un'uscita non ha un valore iniziale" … "una **costante** (un registro con un valore iniziale che non è un posto di
> architettura)" … "A motore fermo tutti gli altri registri non hanno un valore che conta."

In v2 tutti i registri partono da 0, e `compila.py` r. 149-155 mette in `init` solo i valori diversi da 0 (`if v:`). In v4
un registro fuori da `init` è un temporaneo, quindi la costante 0 non esiste più. In più, il compilatore di oggi tiene
un'uscita costante nel registro della costante, con il suo valore in `init`: il testo dice che un'uscita non ne ha uno,
mentre il modello la accetta e la tratta come costante.
- **Prova (vero `compila.py`, k = 1, `isa` = 4, V = 1, 4 corse da un Vcycle, `avvelena()` fra una e l'altra):**

  | `init` | giusti | rifiutati | uscita sbagliata senza errore |
  | --- | --- | --- | --- |
  | come lo scrive `compila.py` | 73 su 300 | 225 | **2** |
  | con dentro anche le costanti 0 | **300 su 300** | 0 | 0 |
- **Controesempio che si vede:** registro da 20 bit, r' = r + 1, `init` [[0, 3], [3, 1]]: "ADDC … legge r2, non scritto in
  questo Vcycle". La parola alta della costante 1 è 0 e non sta in `init`.
- **Controesempio in silenzio:** uscita `a` = costante 0: dopo `avvelena()` si legge 49673, 19281, 35328. Attesi 0, 0, 0.
- **Perché MEDIO:** quasi sempre l'errore si vede subito. È lo stesso caso di N3 del giro 2.
- **Raccomandazione:** in §2.5 e §8: "ogni costante sta in `init`, anche se vale 0. Un'uscita costante sta nel registro di
  una costante: ha un valore iniziale e nessuno la scrive". Più il controllo: un'uscita che nessuno scrive deve essere in `init`.

**P2. Un posto doppio che il programma non riscrive perde il valore un Vcycle su due, e il modello non dà errore.**
`[INFORMATIONAL] (confidenza 9/10)` `ISA-v4.md:96`; `modello_v4.py`, `fisso = base in p.costanti or base in p.posti_stato and base not in p.scritti`
> "S(k) e O(k) stanno nel registro fisico b + (k mod 2)."

In v2 un registro RTL che non cambia può restare com'è. In un posto singolo della v4 anche. In un posto doppio no: S(k + 1)
sta nell'altra copia, quindi va riscritto a ogni Vcycle. Il testo non lo dice. Il modello toglie apposta ogni
controllo sui posti di stato che nessuno scrive, mentre il testo (r. 26) e la testata del modello dichiarano una sola
regola non controllata, quella della `LUT`.
- **Prova:** registro q con r' = r, valore iniziale 7, letto e mandato fuori con un `XSEND`, 5 Vcycle:

  | Posto di q | Uscite, V = 1 e V = 2 | q letto dall'host alla fine |
  | --- | --- | --- |
  | singolo, r600 | 7, 7, 7, 7, 7 | 7 |
  | doppio, r10 | 7, **0**, 7, **0**, 7 | **0** |
- **A favore del testo:** la definizione di r. 96 lo implica, e il compilatore di oggi riscrive sempre ogni parola di stato
  (nodo `scrivi` di `calendario.py`). Per questo è MEDIO.
- **Raccomandazione:** in §2.4: "un posto doppio si scrive a ogni Vcycle, anche se il valore non cambia", e il rifiuto nel
  caricatore di un posto doppio di stato mai scritto.

### BASSI

- **P3.** `ISA-v4.md:228` "Non rallenta nessuno se consegna e ritorno stanno insieme in Q periodi": il limite vero è più corto.
  Il credito si guarda al **primo** `XSEND` del lotto, ma il lotto parte L cicli dopo l'**ultimo**. Il limite è (Q − 1) ·
  VCPL più i cicli fra la partenza di un lotto e il primo `XSEND` di quel lotto che viene dopo. **Prova** (VCPL 100, L 3, consegna uguale al ritorno, 50 Vcycle):

  | Q | `XSEND` ai cicli | Nessuna pausa fino a | Il testo dice | Al limite del testo (V = 1) |
  | --- | --- | --- | --- | --- |
  | 1 | 10 e 20 | 86 | 100 | 245 pause, 5.737 cicli invece di 5.002 |
  | 1 | 10 e 90 | 16 | 100 | 1.372 pause, 9.160 cicli |
  | 2 | 10 e 20 | 186 | 200 | 120 pause, 5.384 cicli |
  | 2 | 10 e 90 | 116 | 200 | 672 pause, 7.110 cicli |

  Il risultato resta giusto, cambia solo la velocità. Con Q = 2, il valore proposto, i numeri di §9 stanno dentro: due
  volte 7,51 µs sono meno di un periodo (17,8 µs). Con Q = 1 no.
  **Raccomandazione:** scrivere il limite vero e "con Q = 2 basta che stiano in un periodo".
- **P4.** `ISA-v4.md:14`, `:19-21` Il testo dice "uscite in `risultati/`", ma `risultati/guasti.txt` finisce a r. 73 con "72 presi su
  72": mancano gli 84 controlli tolti e l'elenco dei 7 non visti, che nel commit `7d00f185` c'erano. **Prova:** `grep controlli
  risultati/guasti.txt` non trova niente. Il numero è giusto (77 su 84, rifatto da me). **Raccomandazione:** salvare anche
  l'uscita di `--parte controlli`.
- **P5.** `ISA-v4.md:259-260` "Prima di caricare un programma nuovo l'host aspetta che il trasporto sia vuoto": niente dice come
  lo sa. "Ferma" (§2.6 punto 4) non guarda il trasporto e §6.1 non elenca niente da leggere. **Prova:** 60 programmi con F > 1, una
  corsa da 5: in **18** il motore è fermo con lotti verso una FPGA ancora in viaggio. L'host non vede quelli fra due
  FPGA. **Raccomandazione:** l'host legge in ogni FPGA quanti lotti mandati non hanno ancora il credito; il trasporto è vuoto
  quando sono tutti 0. Il contatore c'è già per §5.4.

## Sezioni 1-4

1. **Architettura: 1 rilievo** (P5). Code, apertura, credito, avvio e fermata reggono: nessun controesempio.
2. **Qualità del testo e del modello: 3 rilievi** (P1, P2, P4). Bandiera rossa: la stessa decisione (che cos'è una
   costante) sta nel testo, nel modello e nel compilatore di oggi in tre modi diversi.
3. **Prove: nessun rilievo in più**, 2 buchi sotto.
4. **Prestazioni: 1 rilievo** (P3).

Disposizione di tutti: raccomandazione scritta, in attesa del padrone dell'ISA.

```
CORSA                                            COPERTURA
avvio ── insieme e sfalsato                      [★★★] prova_caso, prova_rete
      └─ raccolte, arrivi, fermate azzerati      [★★★] prova_fra_corse, guasti
code ── per lotto, per coppia, per mittente      [★★★] prova_code
FPGA ferma ── butta i vecchi, aspetta i nuovi    [★★★] prova_fra_corse, guasti
credito ── Q, ritorno in ritardo, corsa prima    [★★★] prova_caso, guasti
host ── reattivo, sordo, flusso, fermi           [★★★] prova_host_bloccato, prova_code
stato ── deposito, pezzi, derivati, foto         [★★★] prova_caso, prova_larghezze
mappa ── posti in comune                         [★★]  prova_regole
      └─ costanti 0, uscite costanti             [GAP] P1
posto doppio ── scritto a ogni Vcycle            [★★★] prova_caso
             └─ mai scritto                      [GAP] P2
```
Coperti 9 percorsi su 11. Legenda: ★★★ con errori e limiti, ★★ caso normale.

## Failure modes

| Percorso | Guasto vero | Prova? | Si vede? |
| --- | --- | --- | --- |
| Costanti | la costante 0 non è nel file (P1) | no | quasi sempre: errore chiaro; per un'uscita costante 0, no |
| Posto doppio | un registro che non cambia non viene riscritto (P2) | no | no: **buco critico** nel modello |
| Caricamento | programma nuovo con lotti vecchi in viaggio (P5) | no | il numero di corsa li fa buttare; il credito resta da definire |

"Buco critico" è il termine della skill: niente prova, niente errore, silenzioso. Il voto del rilievo resta MEDIO.

## Prove da aggiungere

- Un programma del compilatore vero, con una costante 0 e un'uscita costante, nel modello v4. Value: protects=§2.5 costanti; fails_when=la costante 0 manca da init; why_new=il compilatore di prova mette ogni costante in init; seam=none; no_claim=k > 1
- Un registro con r' = r in un posto doppio mai scritto, da rifiutare. Value: protects=§2.4; fails_when=il caricatore lo accetta; why_new=il compilatore di prova riscrive ogni registro; seam=none; no_claim=compilatore vero

Prove da togliere: nessuna. File del Test Plan per `/qa`: **non salvato** (il mandato permette solo questo rapporto).

## Implementation Tasks

- [ ] **T1 (P2, umano ~2 h / CC ~10 min)** — testo §2.5 e §8, controllo nel modello — P1. Verifica: il file di `compila.py` con le costanti 0 passa, senza è rifiutato
- [ ] **T2 (P2, umano ~1 h / CC ~5 min)** — testo §2.4, controllo nel modello — P2. Verifica: il programma con r10 mai scritto è rifiutato
- [ ] **T3 (P3, umano ~1 h / CC ~5 min)** — testo §5.4 e §5.6, `risultati/guasti.txt` — P3, P4, P5

Lavoro in fila, niente da fare in parallelo: è un modulo solo.

## NOT in scope

- RTL, sintesi e schedule modulare: lavori dopo, già nel piano.
- La scelta di D4 (quante sintesi rifare): la decide Mirco.
- V > 2: esclusa dal contratto (§12.6).

## What already exists

Codifica (`fase2/motore/isa.py`), modello v2 della fase 3, porta N1 (`fnx_macchina.sv`), `anticipa.py` e `impacchetta.py`:
tutto riusato o citato dalla v4.

## Decision ledger

P1-P5: State: pending; Actual answer: unanswered (non potevo chiedere). Ogni riga è la mia raccomandazione, **non approvata**.

## Completion summary

- Step 0: ambito accettato com'è
- Reality rows: 7/7, 2 premesse non verificate (Manticore, Lotus)
- Architettura 1, qualità 3, prove 0 (e 2 buchi), prestazioni 1
- TODOS.md: nessuno (il file non c'è)
- Failure modes: 1 buco critico (P2, voto MEDIO)
- Decisioni in attesa: 5
- Outside voice: non fatta qui (altri agenti vietati dal mandato)
- Parallelo: 1 fila sola
- Lake Score: N/A

## Suppressed findings

- In `derivati` una costante si può scrivere in due modi: ["k", costante] senza larghezza, o un nodo `const` con la larghezza.
  Nessun caso trovato in cui dia un indirizzo sbagliato (3/10).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | un'altra persona, a parte | Independent 2nd opinion | 0 | skipped | altri agenti vietati dal mandato |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 | ISSUES OPEN (non salvato nel registro gstack) | 5 issues, 1 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** plan-review, skipped in questo rapporto: la voce esterna è affidata ad altri.
- **VERDICT:** PULITO secondo la regola del progetto (zero critici e zero alti). Per gstack restano 5 decisioni aperte: 2 medi e 3 bassi da correggere, o da scrivere con il motivo; le correzioni ripassano dal revisore.

**UNRESOLVED DECISIONS:**
- P1: costanti 0 e uscite costanti in `init`
- P2: un posto doppio si scrive a ogni Vcycle
- P3: limite vero del credito
- P4: uscita degli 84 controlli da salvare
- P5: come l'host sa che il trasporto è vuoto
