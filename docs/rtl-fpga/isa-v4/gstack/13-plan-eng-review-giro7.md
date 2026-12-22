# plan-eng-review sul contratto ISA v4, giro 7 (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO, provato. I nove rilievi del giro 6 (rapporti 11, 11b, 12; alcuni sono lo stesso) sono tutti corretti, nel
testo e nel modello, e le correzioni non hanno portato errori nuovi. Il solo rilievo è sulle prove: tre casi delle regole corrette non sono coperti.

- **Bersaglio:** `docs/rtl-fpga/isa-v4/ISA-v4.md` (sha256 `10e5ad61dadc…`) e `isa-v4.csv` (`dfb52c4e6cca…`), commit `3eef0dac`, ramo
  `claude/agenti`. Il testo non è ricopiato qui. Non l'ho modificato.
- **Skill:** gstack `plan-eng-review` 1.0.0 (gstack 1.113.1.0).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, in copia sotto `/tmp/rev7-plan`; i programmi sono in `mio/`, fuori dal repo: i casi sono descritti qui):**
  - `prove_v4.py` intero: 17 prove ok, 63 s, uscita identica a `risultati/prove.txt`; conti Python identici a `conti.txt`; 131 guasti nel codice, 131
    righe "PRESO", stessi nomi e stesso ordine; 99 controlli = 90 + 2 + 7;
  - **un interprete scritto da me** (un Vcycle alla volta, istruzioni nell'ordine nominale) contro il modello, su programmi a caso fatti istruzione per
    istruzione, con V = 1 e 2, `SEND`, memorie, fermata, fotografie e veleno: 1.473 programmi, 16.865 Vcycle, 1.663 fermate, **0** differenze.
    In 1.097 programmi un'uscita è scritta più volte (in 681 è doppia): è la regola corretta in questo giro;
  - **compilatore vero con gli ingressi** (`compila_v2.py`, 1 FPGA, k = 1, 2, 4, V = 1): 1.320 programmi, tutti accettati, tutti uguali all'interprete della
    fase 1. Il giro 6 li aveva provati solo senza ingressi o con ingressi fermi;
  - **compilatore vero con più FPGA** (`compila_fpga.py`, da 2 a 8 FPGA, V = 1, scambi portati in lotti `stato`): 1.700 programmi, 1.176 con scambi e 446 con letture
    anticipate, tutti accettati e giusti. Il giro 6 non lo aveva verificato;
  - i 6 guasti nuovi del giro 6, rifatti: 6 presi. 7 guasti miei: 4 presi, 3 no (B1);
  - l'host che smette di mandare per 20.000 cicli e poi riprende: 78 corse su 78 finiscono giuste;
  - righe citate di `PIANO-v4.md` (296-297, 302, 406, 409, 585, 759) e di `compila.py` (149-155, 173).
- **Come ho portato i programmi veri alla v4:** `XRCV` in testa e `XSEND` delle uscite in coda, il resto spostato in avanti tutto insieme, zeri scritti in `init`. Il VCPL
  si allunga: queste prove dicono che le regole reggono, non quanto si guadagna. La divisione fra i core è a caso (KaHyPar qui manca) e i circuiti sono piccoli.
- **NON verificato:** `guasti_v4.py` intero (chiesto dal mandato); compilatore vero con V = 2 (non sa fare i due stadi); chip veri, RTL, sintesi, giorni di §10; le due fonti
  esterne (Manticore, Lotus), non aperte.
- Non ho aperto i rapporti degli altri revisori di questo giro.

## Rilievi

### BASSI

**B1. Tre casi delle regole corrette nel giro 6 si possono rompere e nessuna prova se ne accorge.** `[INFORMATIONAL] (confidenza 9/10)` `prove_v4.py`, `prova_una_parola_sola` e `prova_parola_vecchia`
> §2.4: "Il registro di un'uscita può fare prima da temporaneo" — §5.5: "**Alla fine di ogni corsa**, per la fermata o per N, l'host butta le uscite **e le parole della fermata**"

Provate tutte le prove, `prova_caso` con 60 circuiti. Il modello di oggi è giusto in tutti e tre i casi.

| Regola | Guasto non preso | Prova che lo prende (eseguita: passa sul sano, fallisce sul guasto) |
| --- | --- | --- |
| §2.4, uscita come temporaneo | un'uscita **doppia** scritta due volte torna rifiutata | V = 2, uscita in r10: `ADD r11 = r11 + 1` al ciclo 5 con `u` = 1, `SET r10 = 40` al ciclo 12: deve valere 41 |
| §2.4, uscita come temporaneo | un'uscita scritta due volte da due **`SEND`** torna rifiutata | V = 1, uscita in r2000 del core 1: due `SEND` dal core 0 ai cicli 1 e 9: accettata |
| §5.5, parole vecchie | le parole si buttano solo se la corsa è finita per N, non se è finita **per la fermata** | qui sotto |

- **Il terzo conta di più**, perché il danno è silenzioso. Programma: V = 2, 2 FPGA, VCPL 40, X 30; registro q che cresce di 1 a ogni Vcycle; parola della fermata = (q = 5), mandata
  dallo stadio 0; uscita costante dall'altra FPGA; la FPGA 0 manda con ritardo 30. Corsa da 20 con maschera 1 (si ferma con j = 6), deposito q = 5, altra corsa da 20:

  | L'host butta le parole ≥ j | Ultima uscita vista dal banco (giusta: O(6)) |
  | --- | --- |
  | sempre (come testo e modello) | O(6), 40 su 40 |
  | solo se la corsa è finita per N | O(6) 20 volte, **O(7) 20 volte**, senza errore |
- **Ho provato a smentirlo:** forse li prende un'altra prova. No: ho fatto girare tutte e 17 su ognuno dei tre guasti. `prova_parola_vecchia` ha solo la corsa che finisce per N.
- **Perché BASSO:** testo e modello sono giusti; manca solo la rete per chi li cambierà.
- **Correzione:** i primi due casi in `prova_una_parola_sola`, il terzo in `prova_parola_vecchia`, i tre guasti in `guasti_v4.py`.

### Provati e smentiti (non sono rilievi)

- **"Una fermata tarda può costare più di (VCPL + scambio) / VCPL", se X è più corto dello scambio vero.** No. VCPL 4.450, X 890, scambio vero 1.878: 734.374 cicli contro 550.330, 1,33 volte, sotto
  1,42: anche la corsa con la maschera a 0 rallenta. Con X uguale allo scambio: 1,41 su 100 Vcycle con 1.878, 1,19 con 890 (la formula dà 1,42 e 1,20).
- **"Con la scrittura doppia ammessa, O(j − 1) può essere un valore provvisorio da fermo".** No: la copia di O(j − 1) la tocca solo il Vcycle j − 1, già chiuso, e un'uscita singola si scrive solo
  nell'ultimo stadio. 0 differenze sui 1.097 programmi di sopra.

## Verifica dei rilievi del giro 6

| Rilievo | Testo | Modello e prove | Stato |
| --- | --- | --- | --- |
| 11 M1 e 12 M1 (MEDIO): "una volta sola" anche per le uscite | §2.4: "Un posto di **stato** …", l'uscita può fare da temporaneo | `modello_v4.py` r. 239; prova con r620 = 41, V = 1 e 2; guasto preso. 3.020 programmi del compilatore vero: 0 rifiutati | corretto; due varianti senza prova, B1 |
| 11 B1 e 12 B1: parole vecchie anche a fine per N | §5.5: "Alla fine di ogni corsa, per la fermata o per N" | il modello lo faceva già; guasto "tenute dopo N" preso | corretto; l'altra metà senza prova, B1 |
| 11 B2: "si recupera solo ricaricando" | §2.6: "lo aspetta, e riparte giusto quando arriva il gruppo che manca" | 78 corse su 78 | corretto |
| 11 B3: 1,39 era di una corsa corta | §5.5: (VCPL + scambio) / VCPL, 1,42 | rifatto, qui sopra | corretto |
| 11 B4: `LST` di un altro core, due `SEND` allo stesso stato | — | due prove, due guasti presi | corretto |
| 11b B1: ordine delle parole e numero del lotto | §5.1: ordine di `voci`, una parola da 16 bit per voce; numero del lotto, tranne con una coda per lotto | il modello fa così; mio guasto (parole al contrario) preso da `prova_larghezze` | corretto |
| 12 B2: cinque regole senza prova | — | cinque prove, cinque guasti presi | corretto |
| 12, note: `prova_stimoli` a vuoto; messaggio dei 300 s | — | ora esige più di n / 2 casi; il messaggio non dice più un numero | corretto |

**Errori nuovi portati dalle correzioni:** nessuno. Il diff di `3eef0dac` è letto riga per riga. Le frasi nuove vanno d'accordo con quelle vicine: §2.5 (lo stadio 0 non scrive un posto singolo, quindi con V = 2
il temporaneo in un'uscita singola sta nell'ultimo stadio: provato), §2.2 (`LUT`), §5.6 (parole aspettate fino a j − 1), §13 (ordine delle parole nel lotto). I numeri 131 e 164 e la riga del giro 6 in §14 tornano.

## Passi della skill

| Passo | Esito |
| --- | --- |
| Scope gate | bersaglio dato per nome: nessuna domanda |
| `gstack-skill-start`, telemetria, brain, learnings, registro, cruscotto | non eseguiti: vietati dal mandato o scrivono fuori dal rapporto |
| `gstack-plan-reality rows` e `check` | eseguiti con lo stato in `/tmp`, righe sotto |
| Storia (`git log`, `--grep=revert`) | 8 commit, nessun ritorno indietro |
| Design doc, offerta di `/office-hours` | saltati (deciso da Claude, da rivedere) |
| Aside e ricerca web | non fatti: nessun rilievo dipende da una fonte esterna |
| Outside Voice | **non fatta qui: il revisore esterno gira a parte** |
| Domande | non potevo chiedere: il rimedio è una raccomandazione, "deciso da Claude, da rivedere" |

## Step 0: Scope Challenge

- **Cosa c'è già:** codifica, modello v2, porta N1, `anticipa.py`, `impacchetta.py`: riusati. **Ambito:** accettato com'è.
- **Complessità:** 2 file di contratto e 5 di prova, nessun servizio nuovo: sotto la soglia.
- **TODOS.md:** non c'è. **Distribuzione:** niente da pubblicare.
- Rilievi dello Step 0: nessuno.

REALITY: premise-table pass le premesse cambiate nel giro 6 sono provate; unverified=2 (Manticore, Lotus) docs/rtl-fpga/isa-v4/ISA-v4.md:105
REALITY: already-done pass nessun lavoro doppio nella storia di questi file (senza git fetch) docs/rtl-fpga/isa-v4/ISA-v4.md:3
REALITY: surface-check pass i comandi citati esistono e girano lab/rtl-fpga/isa-v4/LEGGIMI.md:1
REALITY: binding-decisions pass D4 rispettata, core v2 intatto docs/rtl-fpga/PIANO-v4.md:759
REALITY: numbers pass prove e conti rifatti e identici docs/rtl-fpga/isa-v4/ISA-v4.md:23
REALITY: deferred-asks pass i punti lasciati alla v4 hanno una risposta in §11 docs/rtl-fpga/isa-v4/ISA-v4.md:441
REALITY: pr-count pass nessuna pull request prevista docs/rtl-fpga/isa-v4/ISA-v4.md:3

## Sezioni 1-4

1. **Architettura: nessun rilievo.** Passaggio seguito a mano, la parola della fermata fra due corse (V = 2):

```
corsa 1: si ferma su k-1 --> j = k    parola di k gia' dall'host (Vcycle buttato)
    |                                     |
    |-- a fine corsa: parole >= j buttate +--> ok
    |-- deposito: cambia S(k)
corsa 2: rifa' k --> parola nuova di k --> O(k+1) al banco solo adesso
         se resta quella vecchia, O(k+1) passa prima e il banco vede un Vcycle buttato (B1, terzo caso)
```

   Nessun modulo nuovo: il confronto fra due forme è in §12. Nessuna delle otto bandiere rosse.
2. **Qualità del testo e del modello: nessun rilievo.**
3. **Prove: 1 rilievo** (B1).
4. **Prestazioni: nessun rilievo.** La formula del costo della fermata tarda è rifatta sopra.

Disposizione di B1: raccomandazione scritta, in attesa del padrone dell'ISA.

```
CORSA                                              COPERTURA
caricamento -- posti, copie, fermata, uscite       [★★★] prova_regole, prova_una_parola_sola
            |- uscita singola usata da temporaneo  [★★★] prova_una_parola_sola
            `- uscita doppia, o da SEND            [GAP] B1
code, credito, pausa, clock fermo                  [★★★] prova_code, prova_pausa_minima, prova_caso
host -- flusso, fermi, sordo, reattivo             [★★★] prova_code, prova_fermi, prova_host_bloccato
     |- banco con memoria, fermata, deposito       [★★★] prova_banco, prova_stimoli
     |- parola vecchia, corsa finita per N         [★★★] prova_parola_vecchia
     |- parola vecchia, corsa finita per fermata   [GAP] B1
     |- finire prima di N                          [★★★] prova_basta
     `- velocità con la maschera                   [★★]  prova_rallenta
stato -- deposito, pezzi, derivati, fotografia     [★★★] prova_larghezze, prova_caso
```
Coperti 9 percorsi su 11. Legenda: ★★★ con errori e limiti, ★★ caso normale.

## Failure modes

| Percorso | Guasto vero | Prova? | Si vede? |
| --- | --- | --- | --- |
| Uscita doppia, o da `SEND`, usata da temporaneo | il caricatore rifiuta il programma giusto | no (B1) | sì, errore chiaro al caricamento |
| Parole vecchie dopo una fermata e un deposito | il runtime non le butta | no (B1) | no, ma la regola è scritta in §5.5 e il modello la segue |
| Host in ritardo | il motore aspetta e riparte | provato qui, 78 su 78 | sì |

Buchi critici secondo la skill (niente prova, niente gestione, silenzioso): **0**. Il secondo caso è gestito dalla regola: manca solo la prova.

## Prove da aggiungere

- Le prime due righe di B1. Value: protects=un'uscita può riusare un registro in ogni zona; fails_when=la regola torna su uscite doppie o SEND; why_new=oggi si prova solo r620; seam=none; no_claim=chip veri
- La terza. Value: protects=il banco non vede un Vcycle buttato; fails_when=le parole restano dopo una fermata; why_new=la prova di oggi finisce per N; seam=none; no_claim=runtime vero

Prove da togliere: nessuna. File del Test Plan per `/qa` e JSONL dei compiti: **non salvati** (il mandato permette solo questo rapporto).

## Implementation Tasks

- [ ] **T1 (P3, umano ~1 h / CC ~3 min)** — `prove_v4.py`, `guasti_v4.py` — B1: tre prove e tre guasti. Verifica: i tre guasti sono presi, `prove_v4.py` passa

Lavoro in fila, niente da fare in parallelo: è un modulo solo.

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
- Reality rows: 7/7, 2 premesse non verificate (Manticore, Lotus)
- Architettura 0, qualità 0, prove 1 (2 percorsi scoperti), prestazioni 0
- TODOS.md: nessuno (il file non c'è)
- Failure modes: 0 buchi critici
- Decisioni in attesa: 1
- Outside voice: non fatta qui, gira a parte
- Parallelo: 1 fila sola
- Lake Score: N/A

## Suppressed findings

- §2.6, "si ricaricano le FPGA": un programma nuovo si carica solo a motore fermo (§5.6, §6.1), quindi qui si intende l'immagine della FPGA. Il testo non lo dice, ma la lettura naturale è quella (4/10).
- §5.1 dà la larghezza dei numeri di Vcycle e di corsa ma non di quello del lotto: è un dettaglio della consegna, che §13 lascia aperta (3/10).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | un'altra istanza, a parte | Independent 2nd opinion | 0 | skipped | gira a parte |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 7 | ISSUES OPEN (non salvato nel registro gstack) | 1 issue, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** plan-review, skipped in questo rapporto: il revisore esterno gira a parte.
- **VERDICT:** PULITO secondo la regola del progetto (zero critici e zero alti). Per gstack resta 1 decisione aperta, un basso sulle prove: si corregge, o si scrive con il motivo.

**UNRESOLVED DECISIONS:**
- B1: tre prove in più e i loro guasti
