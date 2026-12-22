# plan-eng-review sul contratto ISA v4 (22/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 4 ALTI, 5 MEDI, 5 BASSI, tutti provati.
L'impianto regge: con le regole che il modello applica davvero, tutte le sue prove passano. Gli alti sono regole che il
modello segue ma il testo non scrive (A1, A2, A3), e una regola di §6 che non basta con il compilatore vero (A4).

- **Bersaglio:** `docs/rtl-fpga/isa-v4/ISA-v4.md` (sha256 `91933000a0cf…`) e `isa-v4.csv` (`dfb52c4e6cca…`), commit
  `9e43c2c3`, ramo `claude/agenti`. Il piano non è ricopiato qui: vale quel file a quel commit. Non l'ho modificato.
- **Skill:** gstack `plan-eng-review` 1.0.0, gstack 1.113.1.0, commit `db6adbd`. In `~/.claude/skills/gstack` non c'era:
  ho usato la copia in `/home/claude/garrytan/gstack`. Il registro del progetto cita la 1.111.7.0.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, in copie sotto `/tmp/rev-plan`):**
  - `prove_v4.py` rifatto: tutte le 7 prove ok in 30,6 s, stessi conteggi di `risultati/prove.txt`;
  - `conti_v4.py` e `conti_v4.awk` danno le stesse righe;
  - somme di §10 (12,5 g e 5,5 g), 17 g del core v2, 4 g di P4 e P7, 10,5 g del runtime, 12-20 h del "corri da solo",
    18 cicli su un toro 12 × 8: tornano;
  - le righe citate di `PIANO-v4.md` (296-297, 302, 406, 409, 585, 759) dicono quello che il testo riporta;
  - campi e codici del CSV: nessuna sovrapposizione con il bit `u`;
  - la pausa minima di §5.3: il ragionamento torna e la prova lo conferma;
  - "Lotus tiene due versioni": c'è la citazione in `verifica-fable/VERIFICA.md` r. 68.
- **NON verificato:**
  - che Manticore fermi tutto il clock (§5.3): la rete di questa sessione rifiuta arxiv.org e csail.mit.edu (403), e
    nel repo non c'è una citazione. Non è un rilievo;
  - la lista dei 38 guasti e dei 51 controlli: ho letto `risultati/guasti.txt`, non l'ho rifatta (dura più di 2 minuti);
  - circuito, sintesi e chip veri: come dice il contratto.
- I programmi delle mie prove stanno solo in `/tmp`; per ognuna scrivo cosa ho cambiato, così si rifà.

## Passi della skill

| Passo | Esito |
| --- | --- |
| Scope gate | bersaglio dato per nome: nessuna domanda |
| Preamble (`gstack-skill-start`) | girato da `/tmp` senza rete; telemetria spenta; stato in `/tmp/rev-plan/gstack-state` |
| Brain, learnings, compiti precedenti | nessuno |
| Aside e ricerca web | Aside non c'è; i due siti citati sono bloccati (sopra) |
| Design doc, offerta di `/office-hours` | nessun design doc; scelta la raccomandazione: si salta |
| Scope Challenge, sezioni 1-4 | fatte, sotto |
| Outside Voice | **non fatta**: il mandato vieta altri agenti e Codex non è installato. Serve un revisore a parte |
| Domande | non potevo chiedere: ogni rimedio è la mia raccomandazione, non una decisione presa |

## Step 0: Scope Challenge

- **Cosa c'è già:** tabella, codifica, modello v2, banco Verilator e porta N1 sono riusati. Giusto.
- **Complessità:** 1 contratto, 1 tabella, 5 file di prova. Una istruzione nuova. Ambito accettato com'è.
- **Due forme:** il contratto confronta già cassetta contro scrittura nei registri e bit che alterna contro due programmi
  (§12). La cassetta nasconde di più dietro un'interfaccia più piccola: la scelta è buona.
- **Distribuzione:** nessun prodotto da pubblicare.

REALITY: premise-table finding le frasi "non può bloccarsi" e "la corsa si bloccherebbe" sono false in casi provati, unverified=1 (Manticore) docs/rtl-fpga/isa-v4/ISA-v4.md:184
REALITY: already-done pass un solo commit tocca questi file, nessun lavoro doppio docs/rtl-fpga/isa-v4/ISA-v4.md:3
REALITY: surface-check pass i comandi citati (prove_v4.py, conti_v4.py, conti_v4.awk) esistono e girano lab/rtl-fpga/isa-v4/LEGGIMI.md:1
REALITY: binding-decisions pass D4 rispettata: core v2 intatto, v4 in parallelo docs/rtl-fpga/PIANO-v4.md:759
REALITY: numbers finding "almeno 29 XRCV" è 28 con le parole vere docs/rtl-fpga/isa-v4/ISA-v4.md:242
REALITY: deferred-asks finding il deposito chiesto da N1 non basta con le letture anticipate docs/rtl-fpga/isa-v4/ISA-v4.md:213
REALITY: pr-count pass nessuna pull request prevista docs/rtl-fpga/isa-v4/ISA-v4.md:3

## Rilievi

### ALTI

**A1. Fra due corse si perdono uscite valide.** `[CRITICAL] (confidenza 10/10)` `ISA-v4.md:202`
> "Un lotto con il numero di una corsa vecchia si butta. L'host avvia una corsa solo quando tutte le FPGA sono ferme."

"Ferma" (§2.6, r. 118) non chiede che le uscite siano arrivate all'host. Se la corsa dopo parte subito, le uscite buone
ancora in viaggio hanno il numero vecchio e si buttano. Il modello non sbaglia perché aspetta in un ciclo che il testo non
nomina (`modello_v4.py:491`, `while any(self.in_viaggio(i) ... 'uscita')`).
- **Prova:** tolta quell'attesa, corse da 5 Vcycle: con ritardo fino a 60 cicli **39 corse su 187** perdono uscite, fino a
  400 cicli **57 su 187** (63 Vcycle); con ritardo 1, zero.
- **Controesempio:** seme 0, V = 1, 3 FPGA: fermo a j = 5, due lotti di uscita del Vcycle 4 arrivano 2 e 34 cicli dopo.
- **Raccomandazione:** l'host avvia la corsa dopo solo quando ha tutte le uscite dei Vcycle < j.

**A2. Il testo non dice cosa fa una FPGA ferma con un lotto che arriva.** `[CRITICAL] (confidenza 9/10)` `ISA-v4.md:157`, `:202`
> "un `ingresso` di k [entra] dal periodo k − 1"

Il modello rifiuta ogni consegna a una FPGA ferma (`modello_v4.py:447`, `if g.stato == FERMO or not ...`). Il testo no.
1. **Errore in silenzio.** Dopo una fermata anticipata può arrivare in ritardo l'ingresso di j o j + 1. L'host ha già
   scritto gli ingressi fermi nelle due copie (§5.5) e il lotto ne copre una.
   **Prova:** se la FPGA ferma accetta i lotti aperti, **12 corse su 135** a ingressi fermi danno valori sbagliati, senza
   errore (8 con V = 1, 4 con V = 2; primo caso: seme 19, V = 2, 1 FPGA, fermo a j = 1). Con il rifiuto: 0 su 135.
2. **Partenza sfalsata.** Le FPGA non ricevono l'avvio nello stesso ciclo. Chi parte prima manda lotti con il numero nuovo
   a una FPGA ancora ferma. Il modello avvia tutte insieme (r. 463), quindi questo caso non è mai provato.
   **Prova**, FPGA 1 avviata 300 cicli dopo, 77 programmi: se butta i lotti con numero diverso dal suo, 77 su 77 si
   rompono; se li prende e azzera i contatori all'avvio, 77 su 77 si rompono; se il lotto aspetta l'avvio, 77 su 77 giusti.
- **Raccomandazione:** "a una FPGA ferma non entra nessun lotto; un lotto di una corsa più nuova aspetta che la FPGA parta;
  uno di una corsa più vecchia si butta". Più una prova con avvii sfalsati.

**A3. "Non può bloccarsi" è falso con una sola coda di arrivo per FPGA.** `[CRITICAL] (confidenza 9/10)` `ISA-v4.md:151`, `:184`
> "I lotti con lo stesso indice arrivano nell'ordine in cui sono partiti." … "Non può bloccarsi"

Il testo chiede l'ordine solo fra lotti uguali e dice che un lotto non aperto "aspetta nel trasporto". Se aspetta in testa a
una coda comune, ferma quelli dietro. Il modello ha una coda per ogni lotto e non lo vede.
- **Prova** (Q rispettato, solo lotti fra FPGA, ingressi fermi): una coda di arrivo per FPGA **blocca 9 programmi su 83**;
  una coda FIFO per coppia di FPGA ne blocca 0 su 83. Con gli ingressi a flusso nella stessa coda: 78 su 83 bloccati.
- **Controesempio:** seme 5, V = 1, 2 FPGA, VCPL 91, Q = 1. La FPGA 0 è alla fine del periodo 4, la FPGA 1 alla fine
  del 3 e aspetta la fermata 3. Nella sua coda c'è prima lo `stato` del Vcycle 4, che si apre al periodo 4, e dietro la
  fermata 3. Nessuna delle due va avanti.
- **Raccomandazione:** aggiungere "un lotto che aspetta l'apertura non ferma i lotti di altri mittenti", e il caso alle prove.

**A4. Il deposito di §6.3 dà valori sbagliati con le letture anticipate.** `[CRITICAL] (confidenza 9/10)` `ISA-v4.md:213`
> "si scrivono il padrone, tutte le copie e tutti i posti di cassetta di quel registro … La mappa dei nomi li elenca tutti."

Con più FPGA il compilatore vero crea registri `D` che tengono una lettura di memoria già fatta per il Vcycle dopo
(`fase2/compilatore/anticipa.py:3-12`). Sono 258 nel chip a 64 core con 8 FPGA (`t8-64core-k96-sposta.txt:5`). Se l'host
cambia il registro dell'indirizzo, o la memoria (§6.1), `D` resta vecchio. Il compilatore di prova non ha letture
anticipate, quindi il modello non lo vede.
- **Prova minima:** `ind = 0`, memoria [8, 9, 10, 11], uscita `m[ind]`. Deposito `ind = 3`: il chip dà **11**, il programma
  con la lettura anticipata dà **8**.
- **A caso** (circuiti di `test_anticipa.py`, 1.280 con almeno una lettura anticipata): dopo un deposito di registro
  27 diversi, dopo una scrittura di memoria 161 diversi. Prima del deposito erano tutti uguali.
- **Raccomandazione:** la mappa dice per ogni registro e memoria quali `D` ne dipendono, e l'host li ricalcola dopo il
  deposito. In alternativa il deposito su quei nomi si rifiuta con un messaggio.

### MEDI

**M1. `LUT` nell'ultimo stadio: due regole si contraddicono.** `[INFORMATIONAL] (confidenza 9/10)` `ISA-v4.md:67`, `:82`
"Per le regole qui sotto conta come stadio 0", ma la regola dei nomi (n XOR s XOR s') vuole lo stadio vero.
**Prova:** compilatore di prova con le `LUT` nominate come stadio 0: su 189 programmi, 14 sbagliati in silenzio e 8 in errore.
E una `LUT` dell'ultimo stadio che scrive uno stato doppio con il nome della tabella di §2.4 (`b`) è rifiutata.
**Raccomandazione:** "conta come stadio 0 solo per i controlli (§2.2, §2.5, §2.6); per i nomi vale lo stadio vero; quindi
non può scrivere un posto di architettura dall'ultimo stadio".

**M2. Una costante nella zona doppia è accettata e sbagliata.** `[INFORMATIONAL] (confidenza 10/10)` `ISA-v4.md:105`
§2.5 non lo vieta; solo §12 dice che le costanti restano singole. **Prova:** costante 21 in r10 (Rd = 512), r10 + r10 a
ogni periodo dà 42, 0, 42, 0, 42 senza errori. Una `SET` sul nome 11 riscrive la costante (V[10] = 99), senza errori,
perché `modello_v4.py:94` confronta i nomi e non i registri fisici.
**Raccomandazione:** vietarlo in §2.5 e aggiungere il controllo.

**M3. La raccolta dei lotti non è descritta.** `[INFORMATIONAL] (confidenza 9/10)` `ISA-v4.md:150`
Con V = 2 un lotto può avere caselle nei due stadi. **Prova** su 1.108 programmi: in 5 lo stesso lotto ha due raccolte
aperte insieme; in 9 il motore si ferma con un lotto a metà. Se la metà resta lì, la corsa dopo si rompe in 9 casi su 9
("casella scritta due volte"). Il modello azzera a ogni avvio (`modello_v4.py:461`), il testo non lo dice.
**Raccomandazione:** "due raccolte per lotto; all'avvio si azzerano".

**M4. La regola dell'host reattivo è sbagliata.** `[INFORMATIONAL] (confidenza 10/10)` `ISA-v4.md:195`
"Se non vale, la corsa si bloccherebbe". **Prova:** su 119 programmi rifiutati, **77 non si bloccano** (24 su 24 con V = 1,
53 su 95 con V = 2). Il blocco segue un'altra regola, giusta 119 volte su 119: si blocca solo se l'ultimo `XSEND` delle
uscite non viene prima di VCPL + la prima scadenza degli ingressi. Così si mandano a corse da N = 1 (1,41-1,70 volte più
lente, §9) programmi che andrebbero. **Raccomandazione:** usare quella regola per il blocco. Per la velocità servono due
scambi, andata e ritorno, non uno.

**M5. Le 16 condizioni della fermata devono nascere tutte in una FPGA: il testo non lo dice.** `[INFORMATIONAL] (confidenza 8/10)` `ISA-v4.md:114`, `:148`
**Prova:** con due FPGA che mandano ognuna la sua fermata, il modello rifiuta: "la fermata va a ogni FPGA, una volta". E un
valore calcolato in un'altra FPGA nel Vcycle k arriva solo per k + 1 (§5.1). Quindi il compilatore deve copiare lì la
logica di ogni condizione. **Raccomandazione:** scriverlo e contarne il costo, oppure un lotto di fermata per ogni FPGA
che ha condizioni, con le parole in OR.

### BASSI

- **B1.** `ISA-v4.md:242` "almeno 29" `XRCV` per core: il conto usa 5.632 byte, arrotondati a blocchi da 64. Le parole vere
  del lettore più carico, dalla matrice di `RISULTATI-A2.md` §2, sono 2.666: 27,8 per core, quindi **almeno 28**. Lo 0,6 %
  resta.
- **B2.** `ISA-v4.md:215` Il ripristino non dice di scrivere j, né che va scritto prima dei depositi (che usano la copia di
  j). E dopo un ripristino O(j − 1) non è più quella: diversa in 164 casi su 187. §2.6 e §6.2 la danno per leggibile.
- **B3.** `ISA-v4.md:110`, `:192` Mancano i dati dell'avvio: oltre a N e maschera servono "ingressi fermi sì o no" (§5.5) e
  il numero di corsa (§5.1). Il modello li tiene in variabili globali (r. 459-461).
- **B4.** `ISA-v4.md:158` Con V = 2 possono servire due parole di fermata insieme: successo in 43 programmi su 77. Il testo
  non dice quante tenerne.
- **B5.** `ISA-v4.md:186` Q non è definito per l'host, che non ha `XSEND`. Nel modello l'host supera Q in 115 lotti di
  ingresso su 115, fino a 12 in più.

## Sezioni 1-4

1. **Architettura: 6 rilievi** (A1, A2, A3, A4, M3, M5).
2. **Qualità del testo e del modello: 6 rilievi** (M1, M2, M4, B2, B3, B5). Bandiera rossa: decisioni che stanno solo nel
   modello (attesa delle uscite, rifiuto da fermo, azzeramento delle raccolte).
3. **Prove: 1 rilievo in più** (B4) e 7 buchi, sotto.
4. **Prestazioni: 1 rilievo** (B1). I conti di §9 tornano. M4 toglie velocità senza motivo.

Disposizione di tutti: raccomandazione scritta, in attesa del padrone dell'ISA.

```
CORSA                                        COPERTURA
avvio ── tutte insieme                       [★★★] prova_caso
      └─ sfalsato                            [GAP] A2
periodo ── ultimo stadio annullato           [★★★] guasti
        ├─ pausa minima, Q                   [★★★] prova_pausa_minima, guasti
        ├─ coda di arrivo comune             [GAP] A3
        └─ LUT nei due stadi, nomi           [★★]  compilatore; regola del testo [GAP] M1
fermata ── maschera, N, Vcycle buttato       [★★★] prova_caso
        ├─ condizioni in più FPGA            [GAP] M5
        ├─ lotti in ritardo da fermo         [GAP] A2
        └─ uscite ancora in viaggio          [GAP] A1
stato ── veleno, deposito, fotografia        [★★★] prova_caso
      ├─ deposito con lettura anticipata     [GAP] A4
      └─ costante in zona doppia             [GAP] M2
```
Coperti 6 percorsi su 13; 7 buchi. Legenda: ★★★ con errori e limiti, ★★ caso normale.

## Failure modes

| Percorso | Guasto vero | Prova? | Si vede? |
| --- | --- | --- | --- |
| Corsa dopo corsa | uscite buttate (A1) | no | no: **buco critico** |
| Ingressi fermi dopo una fermata | copia coperta da un lotto vecchio (A2) | no | no: **buco critico** |
| Deposito | `D` vecchio (A4) | no | no: **buco critico** |
| Costante in zona doppia | valore 0 nei periodi dispari (M2) | no | no: **buco critico** |
| Coda comune | motore bloccato (A3) | no | sì, non finisce |

## Prove da aggiungere

- Avvii sfalsati e lotti in ritardo a motore fermo. Value: protects=stato giusto fra due corse; fails_when=una FPGA ferma accetta o butta il lotto sbagliato; why_new=il modello avvia tutte insieme; seam=none; no_claim=tempi del PCIe vero
- Avvio della corsa dopo con uscite in viaggio. Value: protects=uscite di ogni Vcycle chiuso; fails_when=l'host non aspetta; why_new=l'attesa è nascosta nel modello; seam=none; no_claim=DMA vero
- Trasporto con una coda di arrivo per FPGA. Value: protects=assenza di blocchi; fails_when=un lotto chiuso ferma gli altri; why_new=il modello ha solo code per lotto; seam=none; no_claim=trasporto vero
- Deposito su un programma con letture anticipate. Value: protects=valore dopo un deposito; fails_when=D resta vecchio; why_new=il generatore non anticipa; seam=none; no_claim=chip veri
- Costante in zona doppia rifiutata, in `prova_regole`. Value: protects=costanti; fails_when=manca il controllo; why_new=nessun caso; seam=none; no_claim=none beyond protects

Prove da togliere: nessuna.

## Implementation Tasks

- [ ] **T1 (P1, umano ~2 h / CC ~10 min)** — testo §2.6, §5.2, §5.6 — A1, A2, M3: uscite arrivate, FPGA ferma, raccolte. Verifica: prove nuove sopra
- [ ] **T2 (P1, umano ~4 h / CC ~15 min)** — testo §5.1, §5.4 e modello — A3: indipendenza fra mittenti
- [ ] **T3 (P1, umano ~1 g / CC ~30 min)** — testo §6.3 e mappa §8 — A4: registri `D`
- [ ] **T4 (P2, umano ~3 h / CC ~15 min)** — M1, M2, M4: testo e controlli in `modello_v4.py`
- [ ] **T5 (P2, umano ~1 h / CC ~5 min)** — M5, B1-B5: testo e conti

Lavoro in fila, niente da fare in parallelo: è un modulo solo.

## NOT in scope

- RTL, sintesi e schedule modulare: lavori dopo, già nel piano.
- La scelta di D4 (quante sintesi rifare): la decide Mirco.
- V > 2: esclusa dal contratto (§12.6).

## What already exists

Codifica (`fase2/motore/isa.py`), ALU confrontata con il modello della fase 3, porta N1 (`fnx_macchina.sv`) e trasformazione
delle letture anticipate (`anticipa.py`, che la v4 non cita): tutto da riusare.

## Decision ledger

Ogni riga è la mia raccomandazione, **non approvata**. A1-A4 e M1-M5: State: pending; Actual answer: unanswered (non potevo
chiedere). B1-B5: correzioni di testo.
Approval readiness: non passata per A1-A4 e M1-M5, che restano in attesa.

## Completion summary

- Step 0: ambito accettato com'è
- Reality rows: 7/7, 1 premessa non verificata
- Architettura 6, qualità 6, prove 1 (e 7 buchi), prestazioni 1
- TODOS.md: nessuno (il file non c'è)
- Failure modes: 4 buchi critici
- Decisioni in attesa: 9
- Outside voice: non disponibile (altri agenti vietati dal mandato, Codex non installato)
- Parallelo: 1 fila sola
- Lake Score: N/A

## Suppressed findings

- **Ritirato da me:** avevo un blocco anche con una coda per coppia di FPGA. La mia coda ordinava per arrivo e mescolava i
  lotti; con una FIFO vera il blocco non c'è (83 su 83 giusti). Resta solo A3.
- Pausa di almeno hmax anche fra due periodi con V = 1 (§5.3): forse troppo severa, non provata (3/10).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex | Independent 2nd opinion | 0 | unavailable | altri agenti vietati dal mandato |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN | 14 issues, 4 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable: nessun revisore esterno ha girato.
- **VERDICT:** NOT CLEARED: 4 rilievi alti aperti; eng review required dopo le correzioni.

**UNRESOLVED DECISIONS:**
- A1: aspettare le uscite prima della corsa dopo
- A2: regola dei lotti per una FPGA ferma
- A3: indipendenza fra lotti di mittenti diversi
- A4: registri `D` nel deposito (ricalcolo o rifiuto)
- M1: `LUT` nell'ultimo stadio
- M2: costanti fuori dalla zona doppia
- M3: due raccolte per lotto, azzerate all'avvio
- M4: regola giusta per l'host reattivo
- M5: condizioni della fermata in una FPGA o in tutte
