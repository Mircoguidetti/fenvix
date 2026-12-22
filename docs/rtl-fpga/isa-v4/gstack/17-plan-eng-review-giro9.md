# plan-eng-review sul contratto ISA v4, giro 9 (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO, provato. I rilievi del giro 8 sono corretti tutti; le correzioni non hanno portato errori nuovi né frasi in
contrasto. Il basso è una frase incompleta nella sezione "Verificato" del contratto: non viene dal giro 8.

- **Bersaglio:** `docs/rtl-fpga/isa-v4/ISA-v4.md` (sha256 `1827ac1e4821…`) e `isa-v4.csv` (`dfb52c4e6cca…`), commit `84d1838f` (file di `151437a0`). Non modificati.
- **Skill:** gstack `plan-eng-review` 1.0.0 (gstack 1.113.1.0).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, in copia sotto `/tmp/rev9-plan`; i miei programmi sono in `mio/`, fuori dal repo):**
  - **un interprete mio "a Vcycle isolato"**, scritto dal testo: esegue ogni Vcycle **da solo**, da S(k) e dagli ingressi, con i temporanei "velenosi" (leggerli prima di scriverli è un errore). È quello
    che il contratto promette (§2.5): il risultato non dipende dal Vcycle accanto. L'ho confrontato con il modello su programmi del compilatore di prova, intatti o con 1-3 cambi a caso (registri, `u`, cicli,
    scadenze, zone doppie), da 1 a 3 FPGA, con lotti di stato e fermata, che il giro 8 (rapporto 16) non copriva. Ogni programma gira in tre divisioni in corse diverse, con ritardi, pause e code a caso:
    - senza `LUT`: 3.558 programmi accettati, **0 differenze**;
    - con le `LUT`: 103 programmi cambiati sbagliati in silenzio, tutti con V = 2. È il buco che il contratto dichiara, descritto a metà: **B1**. Programmi intatti: 0 differenze;
    - in tutto 20.504 programmi generati, 159.692 Vcycle controllati;
  - **il verso opposto:** 10.735 programmi cambiati che il mio interprete dà per buoni. Il modello ne rifiuta una parte per 22 motivi diversi: ognuno è una regola scritta nel contratto o nella v2;
  - **registri larghi:** 1.090 programmi (26.023 Vcycle) con i registri RTL messi a coppie in registri da 32 bit con i `pacchi`, copie con parole del padrone, lotti di stato con la parola 1, 1.340 depositi e
    1.317 fotografie: 0 differenze. Il generatore del progetto fa solo valori da 16 bit;
  - `prove_v4.py` intero: uscita identica a `risultati/prove.txt`, 71 s; conti in Python e in awk identici a `conti.txt`;
  - i 23 guasti nuovi del giro 8, rifatti: 23 presi. `guasti.txt`: 164 "PRESO", 101 controlli = 92 + 2 + 7;
  - i numeri del testo contro le uscite; somme di §10 (13 g e 6 g); righe citate di `PIANO-v4.md` (296-297, 302, 406, 409, 585, 759) e di `compila.py` (149-155, 173);
  - a mano, frase per frase: nomi e copie di §2.3-§2.4 per V = 1 e 2, apertura e scadenza (§5.2), dimostrazione di §5.4, regole dell'host di §5.5, ripartenza (§2.6, §5.6), deposito e ripristino (§6).
- **NON verificato:** `guasti_v4.py` intero (chiesto dal mandato); il compilatore vero (provato nei giri 6 e 7); le due fonti esterne, Manticore e Lotus (lette nel giro 8, non riaperte); le uscite da più di 16 bit
  su programmi a caso (solo le prove del progetto); chip veri, RTL, sintesi; i giorni di §10.
- Non ho aperto i rapporti `17b` e `18` di questo giro.

## Rilievi

### BASSI

**B1. Il buco della `LUT` è più largo di come lo scrive il testo: vale anche per chi legge il risultato di una `LUT`.** `[INFORMATIONAL] (confidenza 9/10)` `ISA-v4.md` r. 32-34
> "Se una `LUT` legge un temporaneo del Vcycle accanto, il modello non dà errore: lo vede solo il confronto con l'RTL."

**Prova** (un core, V = 2, VCPL 20, L 3; q in r600 vale 0, 1, 2, 3...). Nello stadio 0, al ciclo 10, una istruzione scrive r700 = q. Nell'ultimo stadio un `OR` copia r700 nell'uscita. Al ciclo 3 legge il valore del
suo Vcycle; al ciclo 14 legge quello del Vcycle dopo, ed è vietato:

| Chi scrive r700 | `OR` al ciclo 3 | `OR` al ciclo 14 |
| --- | --- | --- |
| `OR` | O = 0, 1, 2, 3 (giusto) | errore: "legge r700, non scritto in questo Vcycle" |
| `LUT` | O = 0, 1, 2, 3 (giusto) | **nessun errore, O = 1, 2, 3, 4** |

Qui la `LUT` non legge niente di sbagliato: sbaglia l'`OR`. Capita anche nei programmi a caso: basta girare il bit `u` di una istruzione che legge il risultato di una `LUT` (seme 2.000.406: memoria sbagliata, nessun errore).

- **Ho provato a smentirlo.** Il modello lo dice (r. 8-9: "per i valori che legge **e scrive** il modello accetta tutti e due i Vcycle"), il contratto no: chi legge solo il contratto crede che un `OR` sia sempre controllato.
- **Perché BASSO:** le regole da seguire (§2.2, §2.3) sono giuste e chi le segue non sbaglia. Ci vuole un errore del compilatore, e il confronto con l'RTL lo trova, come dice già la frase.
- **Correzione**, al posto della frase citata:
  "Se una `LUT` legge un temporaneo del Vcycle accanto, o un'altra istruzione legge il risultato di una `LUT` del Vcycle accanto, il modello non dà errore: lo vede solo il confronto con l'RTL."

### Provati e smentiti (non sono rilievi)

- **"Il controllo nuovo a ogni Vcycle rifiuta programmi giusti."** No: 0 rifiuti sui programmi intatti, anche a clock fermo, con copie che usano parole del padrone, con uno stato scritto all'ultimo ciclo (L = VCPL).
- **"Il controllo a fine periodo legge una copia già riscritta dal Vcycle dopo."** No: a fine periodo k + 1 lo stadio 0 ha scritto S(k + 2) e O(k + 1), che stanno nell'altra copia.
- **"X al posto di L + X rende stretta la dimostrazione dell'host."** No: basta X ≥ 1, che §5.4 chiede.
- **"Con la maschera accesa la regola dell'host reattivo deve contare anche la fermata."** Per non bloccarsi no: la parola di k − 1 parte entro 2 · VCPL − X dall'inizio di k − 1, il gruppo di k + 1 serve da 2 · VCPL in poi.
- **"Con Q = 1 un lotto con le caselle nei due stadi si blocca da solo."** No: per la FPGA più indietro, al periodo j, i lotti in viaggio sono di Vcycle ≤ j, già aperti per tutti.

## Verifica dei rilievi del giro 8

| Rilievo | Correzione | Stato |
| --- | --- | --- |
| 15 B1 (BASSO) e 16 M1 (MEDIO): uscite e stato confrontati solo nell'ultimo Vcycle | `Fpga._chiudi` e `Macchina.vale`, a ogni Vcycle; copie e larghezza comprese | corretto: il programma del rapporto 15 con N = 2, 3, 4, 5, 6 e V = 1 e 2 dà **10 errori su 10** (prima, con N = 3 e 5, nessuno) |
| 16 M1: la prova che mandava un valore diverso dal registro | valori iniziali giusti, e il caso sbagliato ora è una prova | corretto |
| 15b B1 (BASSO): "L + X" è X | §5.5 r. 310: "almeno X cicli prima" | corretto: con VCPL 20, L 3, X 5 l'`XSEND` al ciclo 12 passa, al 13 è rifiutato |
| 16 B1 (BASSO): 17 regole senza prova | `prova_ogni_vcycle`, `prova_limiti`, 23 guasti | corretto: 23 presi su 23 |

**Errori nuovi o frasi in contrasto:** nessuno. Diff di `151437a0` letto riga per riga. Tornano 164 = 142 − 1 + 23, 183, 101 = 92 + 2 + 7 e la riga 8 di §14.

## Passi della skill

| Passo | Esito |
| --- | --- |
| Scope gate | bersaglio dato per nome: nessuna domanda |
| `gstack-skill-start`, telemetria, brain, registro, cruscotto | non eseguiti: vietati dal mandato o scrivono fuori dal rapporto |
| `gstack-learnings-search`, `gstack-plan-reality rows` e `check` | eseguiti con lo stato in `/tmp`; nessun learning |
| Storia (`git log`, `--grep=revert`) | 10 commit, nessun ritorno indietro |
| Design doc, offerta di `/office-hours` | saltati (deciso da Claude, da rivedere) |
| Aside e ricerca web | non usati: nessun rilievo dipende da una fonte esterna |
| Outside Voice | **non fatta qui: il revisore esterno gira a parte** |
| Domande | non potevo chiedere: il rimedio è una raccomandazione, "deciso da Claude, da rivedere" |

## Step 0: Scope Challenge

- **Cosa c'è già:** codifica, modello v2, porta N1, `anticipa.py`, `impacchetta.py`: riusati. **Ambito:** accettato com'è.
- **Complessità:** 2 file di contratto e 5 di prova, nessun servizio nuovo: sotto la soglia.
- **TODOS.md:** non c'è. **Distribuzione:** niente da pubblicare. Rilievi dello Step 0: nessuno.

REALITY: premise-table pass premesse provate con un interprete isolato; fonti esterne non riaperte, unverified=2 docs/rtl-fpga/isa-v4/ISA-v4.md:248
REALITY: already-done pass nessun lavoro doppio nella storia di questi file (senza git fetch) docs/rtl-fpga/isa-v4/ISA-v4.md:3
REALITY: surface-check pass i comandi citati esistono e girano lab/rtl-fpga/isa-v4/LEGGIMI.md:1
REALITY: binding-decisions pass D4 rispettata, core v2 intatto docs/rtl-fpga/PIANO-v4.md:759
REALITY: numbers pass prove e conti rifatti e identici docs/rtl-fpga/isa-v4/ISA-v4.md:23
REALITY: deferred-asks pass i punti lasciati alla v4 hanno una risposta in §11 docs/rtl-fpga/isa-v4/ISA-v4.md:441
REALITY: pr-count pass nessuna pull request prevista docs/rtl-fpga/isa-v4/ISA-v4.md:3

## Sezioni 1-4

1. **Architettura: nessun rilievo.** Passaggio seguito a mano, un valore di stato da un Vcycle al successivo:

```
Vcycle k scrive S(k+1) --> padrone e copie --(fine del Vcycle k)--> confronto a ogni Vcycle
        |                                                               ^
        `--> XSEND --> lotto --> cassetta (copia k+1) --> XRCV di k+1   |
                          `---------------------------------------------'
Se il motore si ferma qui: il Vcycle a metà si butta, S(j) resta nella sua copia, i lotti vecchi si buttano.
```

   Nessun modulo nuovo: il confronto fra due forme è in §12 del contratto. Nessuna delle otto bandiere rosse.
2. **Qualità del testo e del modello: 1 rilievo** (B1).
3. **Prove: nessun rilievo.** Il limite della `LUT` non si può chiudere con una prova: l'istruzione non dice il suo stadio.
4. **Prestazioni: nessun rilievo.** Il confronto a ogni Vcycle non allunga le prove in modo visibile (71 s con altri due revisori sulla macchina).

Disposizione di B1: raccomandazione scritta, in attesa del padrone dell'ISA.

```
CORSA                                               COPERTURA
caricamento -- posti, copie, valori ai limiti       [★★★] prova_regole, prova_limiti
uscita e stato -- ogni Vcycle, ogni parola, copie   [★★★] prova_ogni_vcycle
code, credito, pausa, clock fermo                   [★★★] prova_code, prova_pausa_minima, prova_caso
host       -- sordo, reattivo, fermi, basta         [★★★] prova_code, prova_host_bloccato, prova_fermi, prova_basta
           `- parole vecchie, per N e per fermata   [★★★] prova_parola_vecchia
stato      -- deposito, pezzi, derivati, fotografia [★★★] prova_larghezze, prova_caso
LUT        -- stadio sbagliato                      [★★]  prova_caso, solo con il confronto con l'RTL (dichiarato, B1)
```
Coperti 7 percorsi su 7. Legenda: ★★★ con errori e limiti, ★★ caso normale.

## Failure modes

| Percorso | Guasto vero | Prova? | Si vede? |
| --- | --- | --- | --- |
| Risultato di una `LUT` letto nel Vcycle sbagliato | il compilatore sbaglia nome o ciclo | sì, guasto "LUT nominata come nello stadio 0" | non dal modello, sì dal confronto con l'RTL |
| Uscita o stato mandato prima dell'ultima scrittura | `XSEND` troppo presto | sì, a ogni Vcycle | sì, errore |
| FPGA in ritardo, code piene | scambio più lento di X | sì | va più piano, giusto |

Buchi critici secondo la skill (niente prova, niente gestione, silenzioso): **0**.

## Prove da aggiungere

Nessuna. Prove da togliere: nessuna. File del Test Plan per `/qa` e JSONL dei compiti: **non salvati** (il mandato permette solo questo rapporto).

## Implementation Tasks

- [ ] **T1 (P3, umano ~5 min / CC ~1 min)** — `docs/rtl-fpga/isa-v4/ISA-v4.md` r. 33-34 — B1: la frase corretta qui sopra. Verifica: rilettura

Lavoro in fila, niente da fare in parallelo.

## NOT in scope

- RTL, sintesi, runtime e schedule modulare: lavori dopo, già nel piano.
- La scelta di D4 (quante sintesi rifare): la decide Mirco.
- §14: si completa a revisione finita.

## What already exists

Codifica (`fase2/motore/isa.py`), modello v2 della fase 3, porta N1, `anticipa.py`, `impacchetta.py`: tutto riusato o citato dalla v4.

## Decision ledger

B1: State: pending; Actual answer: unanswered (non potevo chiedere). La correzione è una mia raccomandazione, **non approvata**.

## Completion summary

- Step 0: ambito accettato com'è
- Reality rows: 7/7, 2 premesse non verificate (le due fonti esterne, lette nel giro 8)
- Architettura 0, qualità 1, prove 0, prestazioni 0
- TODOS.md: nessuno (il file non c'è)
- Failure modes: 0 buchi critici
- Decisioni in attesa: 1
- Outside voice: non fatta qui, gira a parte
- Parallelo: 1 fila sola
- Lake Score: N/A

## Suppressed findings

Nessuno.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | un'altra istanza, a parte | Independent 2nd opinion | 0 | skipped | gira a parte |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 9 | ISSUES OPEN (non salvato nel registro gstack) | 1 issue, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** plan-review, skipped in questo rapporto: il revisore esterno gira a parte.
- **VERDICT:** PULITO secondo la regola del progetto (zero critici e zero alti). Per gstack resta 1 decisione aperta, un basso sul testo: si corregge, o si scrive con il motivo.

**UNRESOLVED DECISIONS:**
- B1: completare la frase sul limite della `LUT` (contratto r. 32-34)
