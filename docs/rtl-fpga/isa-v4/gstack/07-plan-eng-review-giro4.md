# plan-eng-review sul contratto ISA v4, giro 4 (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 3 BASSI, tutti provati. I 19 rilievi del giro 3 (rapporti 05, 05b, 06) sono
corretti nel testo e nel modello; di uno (06 B4) restano due regole senza prova, contate in R3. Il medio non nasce dalle
correzioni: c'era già.

- **Bersaglio:** `docs/rtl-fpga/isa-v4/ISA-v4.md` (sha256 `c40b0e26c4bf…`) e `isa-v4.csv` (`dfb52c4e6cca…`), corretti nel commit
  `64cee8a2`, ramo `claude/agenti`. Il testo non è ricopiato qui. Non l'ho modificato.
- **Skill:** gstack `plan-eng-review` 1.0.0, gstack 1.113.1.0.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, in copia sotto `/tmp/rev4-plan`; programmi miei in `mio/`, fuori dal repo):**
  - `prove_v4.py` intero: 11 prove ok in 49,6 s, uscita identica a `risultati/prove.txt`; conti Python e awk identici a `conti.txt`;
  - gli 11 guasti nuovi del giro 3, rifatti: 11 presi. In `risultati/guasti.txt` ci sono 83 righe "PRESO" e l'elenco dei 7
    controlli non visti, con i numeri di riga giusti;
  - semi nuovi (700000-700159, 5 forme di macchina, fino a 8 FPGA e toro 5 × 3 con L = 7): 799 programmi, 15.781 Vcycle, 0 errori;
  - il **vero** `compila.py` (k = 1, senza ingressi) nel modello di oggi, V = 1: vedi la riga P1 più sotto;
  - il limite nuovo del credito (§5.4), su 5 casi;
  - righe citate di `PIANO-v4.md` (296-297, 302, 406, 409, 585, 759) e di `compila.py` (149-155); somme di §10 (13 g e 6 g).
- **NON verificato:**
  - gli altri 72 guasti e gli 88 controlli tolti: ho letto l'uscita salvata, non li ho rifatti (chiesto dal mandato);
  - le due fonti esterne (Manticore, Lotus): non le ho aperte;
  - il compilatore vero con k > 1 o F > 1; circuito, sintesi, chip veri, giorni di §10.

## Rilievi

### MEDIO

**R1. Con il clock fermo (la strada che §5.3 permette) la regola dell'host reattivo non basta: la macchina si blocca.**
`[INFORMATIONAL] (confidenza 9/10)` `ISA-v4.md:217`, `:351`, `:392`; regola in §5.5; `modello_v4.py`, `self.reattivo = …`
> §5.3: "Vale anche fermare tutto il clock dei core" … §5.5: "la corsa non si blocca se l'ultimo `XSEND` delle uscite viene
> **prima** di VCPL + la prima scadenza degli ingressi"

La regola guarda quando l'`XSEND` **parte**. Con la pausa dell'emissione basta: quello che è partito arriva anche in pausa. Con il
clock fermo no: se la FPGA si ferma alla scadenza meno di L cicli dopo l'`XSEND`, l'uscita resta nella pipeline, l'host
non la riceve, non manda l'ingresso, e il clock non riparte più.
- **Caso minimo** (1 FPGA, VCPL 20, L 3, `XRCV` al ciclo 0, scadenza 0, host reattivo, 4 Vcycle). Il caricatore accetta tutti:

  | Ciclo dell'`XSEND` | Pausa dell'emissione | Clock fermo |
  | --- | --- | --- |
  | 15, 16, 17 | finisce | finisce |
  | 18, 19 | finisce | **macchina bloccata** |
- **Programmi a caso** (semi 0-59 di `prova_host_bloccato`): dei 98 che la regola accetta, con la pausa 0 bloccati, con il clock
  fermo **2** (semi 27 e 36, V = 2: `XSEND` 42, L 3, VCPL 43, scadenza 0). In 5 programmi s + L arriva a VCPL + scadenza o
  oltre; i 2 bloccati sono fra questi, gli altri 93 finiscono tutti.
- **Ho provato a smentirlo:** le regole di §5.4 contano già L (s + L + X) e reggono anche così. Con il clock fermo, 116 vite
  intere su 118 (`un_programma`) sono giuste; le 2 che si bloccano sono le stesse.
- **Perché MEDIO:** il clock fermo è il piano B, non la scelta. Ma lì l'errore è un blocco e il modello non lo vede.
- **Correzione:** in §5.5 e nel modello: "s + L ≤ VCPL + la prima scadenza degli ingressi". Vale per tutte e due le strade, perché
  L ≥ 1, e costa pochi programmi. Oppure in §5.3: "con il clock fermo la regola di §5.5 diventa s + L ≤ VCPL + scadenza". Più il
  caso minimo qui sopra fra le prove, con il clock fermo.

### BASSI

**R2. "Il compilatore di oggi segue la versione 2" non è vero.** `[INFORMATIONAL] (confidenza 9/10)` `ISA-v4.md:3-4`
> "Il core, il modello C++ e il compilatore di oggi seguono la versione 2"
- **Prova:** `compila.py:173` e `compila_fpga.py:147` scrivono `'isa': 1`. `contratti/ISA.md` §9: "Non ancora alla versione 2: il
  compilatore …; aggiornarli è un lavoro a parte". `fase3/programmi/compila_v2.py` scrive `isa` = 2, ma dice di sé "uno strumento
  di prova della fase 3, non il compilatore v2" e "Solo F = 1".
- **Conta poco, ma conta:** chi stima il passaggio alla v4 crede che il banco diviso con più FPGA sia già nel compilatore.
- **Correzione:** "Il core e il modello C++ della fase 3 seguono la versione 2; il compilatore scrive ancora la 1, e la 2 solo con lo
  strumento di prova `compila_v2.py` (F = 1)". Metterlo fra i lavori prima dello schedule modulare.

**R3. Tre regole si possono rompere e nessuna prova se ne accorge.** `[INFORMATIONAL] (confidenza 9/10)` `prove_v4.py`

| Regola | Guasto | Esito su tutte le prove |
| --- | --- | --- |
| §5.5, l'`XSEND` viene "**prima**" di VCPL + scadenza | `<=` al posto di `<` | non preso (al giro 2 lo era, per fortuna dei semi) |
| §6.1, `passa` a motore acceso | controllo tolto | non preso (residuo di 06 B4) |
| §6.1, `ripristina` a motore acceso | controllo tolto | non preso (residuo di 06 B4) |

- La regola è giusta: con la scadenza a 24, un `XSEND` a 23 finisce, a 24 si blocca (provato a mano, `mio/mini2.py`).
- **Correzione:** una prova con l'`XSEND` a VCPL + scadenza − 1 (accettata) e a VCPL + scadenza (rifiutata); `m.ripristina(...)` e
  `m.passa(1)` nell'elenco dei comandi a motore non fermo di `prova_regole`; i tre guasti in `guasti_v4.py`.

**R4. Una copia che nessuna istruzione scrive passa il caricamento, e chi la legge ha il valore vecchio.**
`[INFORMATIONAL] (confidenza 9/10)` `modello_v4.py`, `esige(q in self.scritti or not self.doppio(*q) and (q in self.posti_stato …`
- **Prova:** q parte da 5 e cresce di 1; padrone r600, copia r602 mai scritta; l'uscita legge la copia. Programma accettato con V = 1 e
  V = 2: uscite **5, 5, 5, 5, 5** invece di 5, 6, 7, 8, 9, senza errore durante la corsa.
- **Perché BASSO:** l'errore esce appena l'host legge q per nome ("una copia non vale come il padrone"). Chi guarda solo le uscite non lo vede.
- **Correzione:** al caricamento, se il padrone di una parola è scritto, ogni sua copia dev'essere scritta; se non lo è, nemmeno le copie.

## Verifica dei rilievi del giro 3

"Guasto" = guasto rifatto oggi e preso.

| Rilievo | Testo | Modello e prove | Stato |
| --- | --- | --- | --- |
| 05 P1: costanti 0 e uscite costanti | §2.5, due punti nuovi | vero `compila.py`, 150 circuiti, veleno fra le corse: con gli zeri in `init` **150 giusti**; senza, 19 giusti, 131 rifiutati, **0 sbagliati in silenzio** | corretto |
| 05 P2, 05b 3, 06 M2 (primo caso): posto doppio mai riscritto | §2.4 "riscrive a **ogni** Vcycle" | rifiutato al caricamento; guasto mio (controllo tolto) preso | corretto |
| 05 P3, 06 M5: frase sul credito | §5.4 riscritta | limite del testo e misura: 87 e 86, 17 e 16, 117 e 116 (Q 1, 1, 2; V = 1). Con le caselle nei due stadi il testo è prudente: 70 contro 170 | corretto |
| 05 P4, 05b 5, 06 B1: uscita dei controlli | — | `risultati/guasti.txt` finisce con "81 visti da una prova su 88" e i 7 non visti | corretto |
| 05 P5: trasporto vuoto | §5.6 e §6.1 (conti del credito) | solo testo; il conto è quello di §5.4 | corretto |
| 05b 1 (ALTO): numero di corsa | §5.6, §6.1, §6.4 | `_numero_di_corsa` al caricamento e al ripristino; `prova_numero_di_corsa`; i programmi a caso partono anche da 32.767 e 40.000; 2 guasti | corretto |
| 05b 2: j = 0 al caricamento | §5.6, elenco del caricamento | j = 0 nel costruttore | corretto |
| 05b 4: due numeri sbagliati | 398, 458, 457 | uguali a `prove.txt` rifatto | corretto |
| 06 M1: quattro regole senza prova | §5.3 e r. 23 (tori 3 × 2 e 4 × 3) | 4 prove nuove, 4 guasti | corretto |
| 06 M2: copie e cassette con un iniziale diverso | §5.6 | controllo alla costruzione, due prove | corretto; caso vicino in R4 |
| 06 M3: scontro nascosto da una pausa | §4 "lo controlla il caricatore" | `_statico` conta modulo VCPL; guasto | corretto |
| 06 M4: Rn non potenza di 2 | — (vale la v2) | generatore 256 o 512; controllo dei limiti | corretto |
| 06 B2: documenti malformati | — | limiti, tabella da 32, core assente, capi dei lotti: provati | corretto |
| 06 B3: `Programma` cambia il documento | — | `copy.deepcopy(doc)` | corretto |
| 06 B4: sei regole minori | — | 4 su 6 con prova e guasto. Dell'apertura un periodo dopo non chiedo niente: rallenta e basta. I comandi a motore acceso no | in parte: R3 |

**Errori nuovi portati dalle correzioni:** nessuno trovato. Il controllo statico della rete non rifiuta programmi buoni: 0 su 799 nuovi.

## Passi della skill

| Passo | Esito |
| --- | --- |
| Scope gate | bersaglio dato per nome: nessuna domanda |
| `gstack-skill-start`, telemetria, brain, learnings, registro, cruscotto | non eseguiti: vietati dal mandato o scrivono fuori dal rapporto |
| `gstack-plan-reality rows` | eseguito, righe sotto |
| Design doc, offerta di `/office-hours` | saltati (deciso da Claude, da rivedere) |
| Aside e ricerca web | non fatti: nessun rilievo dipende da una fonte esterna |
| Outside Voice | **non fatta qui: il revisore esterno gira a parte** |
| Domande | non potevo chiedere: ogni rimedio è una raccomandazione, "deciso da Claude, da rivedere" |

## Step 0: Scope Challenge

- **Cosa c'è già:** codifica, modello v2, porta N1, `anticipa.py`, `impacchetta.py`: riusati. **Ambito:** accettato com'è.
- **Complessità:** 2 file di contratto e 5 di prova, nessuna classe nuova dal giro 3: sotto la soglia.
- **TODOS.md:** non c'è. **Distribuzione:** niente da pubblicare.

REALITY: premise-table finding "il compilatore di oggi segue la versione 2" è falso (R2), unverified=2 docs/rtl-fpga/isa-v4/ISA-v4.md:3
REALITY: already-done pass nessun lavoro doppio nei commit di questi file docs/rtl-fpga/isa-v4/ISA-v4.md:3
REALITY: surface-check pass i comandi citati esistono e girano lab/rtl-fpga/isa-v4/LEGGIMI.md:1
REALITY: binding-decisions pass D4 rispettata, core v2 intatto docs/rtl-fpga/PIANO-v4.md:759
REALITY: numbers pass prove e conti rifatti, identici alle uscite salvate lab/rtl-fpga/isa-v4/risultati/prove.txt:1
REALITY: deferred-asks pass i punti lasciati alla v4 hanno una risposta in §11 docs/rtl-fpga/isa-v4/ISA-v4.md:374
REALITY: pr-count pass nessuna pull request prevista docs/rtl-fpga/isa-v4/ISA-v4.md:3

## Sezioni 1-4

1. **Architettura: 1 rilievo** (R1). Rifatti a mano, senza controesempi: due copie della cassetta, aperture, due posti della
   fermata, scarto del Vcycle a metà, prova di §5.4, numeri di corsa, pausa di hmax. Nessun modulo nuovo: il confronto fra due forme è in §12.
2. **Qualità del testo e del modello: 2 rilievi** (R2, R4).
3. **Prove: 1 rilievo** (R3).
4. **Prestazioni: nessun rilievo.** Il limite del credito ora è giusto.

Disposizione di tutti: raccomandazione scritta, in attesa del padrone dell'ISA.

```
CORSA                                              COPERTURA
caricamento ── numero di corsa, j, S(0), limiti    [★★★] prova_numero_di_corsa, prova_regole
            └─ copia mai scritta                   [GAP] R4
avvio ── sfalsato, raccolte e arrivi azzerati      [★★★] prova_caso, prova_fra_corse
code ── per lotto, per coppia, per mittente        [★★★] prova_code
credito ── Q, ritorno in ritardo, corsa prima      [★★★] prova_caso, guasti
pausa ── hmax su 3 × 2 e 4 × 3, anche fermata      [★★★] prova_pausa_minima
      └─ clock fermo (piano B)                     [GAP] R1
host ── flusso, fermi, sordo                       [★★★] prova_code, prova_caso
     └─ reattivo                                   [★★]  prova_host_bloccato; bordo della regola: R3
stato ── deposito, pezzi, derivati, fotografia     [★★★] prova_larghezze, prova_caso
      └─ passa e ripristina a motore acceso        [GAP] R3
```
Coperti 8 percorsi su 11. Legenda: ★★★ con errori e limiti, ★★ caso normale.

## Failure modes

| Percorso | Guasto vero | Prova? | Si vede? |
| --- | --- | --- | --- |
| Clock fermo | programma accettato come reattivo che si blocca (R1) | no | sì: la macchina non risponde, ma senza dire perché |
| Copia mai scritta | il compilatore nuovo dimentica un `SEND` (R4) | no | solo se l'host legge quel registro per nome |
| Ripristino a motore acceso | l'host sbaglia l'ordine dei comandi (R3) | no | sì: il modello dà errore, il contratto lo chiede al core |

Buchi critici (niente prova, niente errore, silenzioso): 0.

## Prove da aggiungere

- Host reattivo con il clock fermo, `XSEND` a 17 e a 18 (VCPL 20, L 3). Value: protects=§5.5 con il piano B; fails_when=la regola ignora L; why_new=il modello prova solo la pausa dell'emissione; seam=none; no_claim=RTL
- `XSEND` a VCPL + scadenza − 1 e a VCPL + scadenza. Value: protects=il "prima" di §5.5; fails_when=`<` diventa `<=`; why_new=i semi di oggi non toccano il bordo; seam=none; no_claim=RTL
- `ripristina` e `passa` nell'elenco dei comandi a motore acceso. Value: protects=§6.1; fails_when=il controllo sparisce; why_new=l'elenco li salta; seam=none; no_claim=RTL
- Copia mai scritta con il padrone scritto. Value: protects=copie uguali al padrone; fails_when=il caricatore la accetta; why_new=il compilatore di prova scrive ogni copia; seam=none; no_claim=compilatore vero

Prove da togliere: nessuna. File del Test Plan per `/qa` e JSONL dei compiti: **non salvati** (il mandato permette solo questo rapporto).

## Implementation Tasks

- [ ] **T1 (P2, umano ~2 h / CC ~10 min)** — contratto §5.3 e §5.5, modello — R1. Verifica: il caso minimo con `XSEND` a 18 è rifiutato
- [ ] **T2 (P3, umano ~15 min / CC ~2 min)** — contratto r. 3-4 — R2. Verifica: la frase dice quello che scrivono i due file
- [ ] **T3 (P3, umano ~1 h / CC ~5 min)** — `prove_v4.py`, `guasti_v4.py` — R3. Verifica: i tre guasti sono presi
- [ ] **T4 (P3, umano ~1 h / CC ~5 min)** — `modello_v4.py` — R4. Verifica: il programma con r602 mai scritto è rifiutato

Lavoro in fila, niente da fare in parallelo: è un modulo solo.

## NOT in scope

- RTL, sintesi e schedule modulare: lavori dopo, già nel piano.
- La scelta di D4 (quante sintesi rifare): la decide Mirco.
- Fermare a metà una corsa lunga dall'host: il contratto non lo prevede. Non è un errore: si fanno corse più corte.

## What already exists

Codifica (`fase2/motore/isa.py`), modello v2 della fase 3, porta N1 (`fnx_macchina.sv`), `anticipa.py`, `impacchetta.py`: tutto
riusato o citato dalla v4.

## Decision ledger

R1-R4: State: pending; Actual answer: unanswered (non potevo chiedere). Ogni correzione è una mia raccomandazione, **non approvata**.

## Completion summary

- Step 0: ambito accettato com'è
- Reality rows: 7/7, 2 premesse non verificate (Manticore, Lotus)
- Architettura 1, qualità 2, prove 1 (3 percorsi scoperti), prestazioni 0
- TODOS.md: nessuno (il file non c'è)
- Failure modes: 0 buchi critici
- Decisioni in attesa: 4
- Outside voice: non fatta qui, gira a parte
- Parallelo: 1 fila sola
- Lake Score: N/A

## Suppressed findings

- Il contratto non dice quanti bit hanno j e N nel motore; il lotto porta i 32 bassi di j. Nessun caso sbagliato trovato (4/10).
- §2.5 "un registro fuori da `init` è un temporaneo": non vale per un posto di stato che parte da 0. Il modello lo tratta bene (4/10).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | un'altra persona, a parte | Independent 2nd opinion | 0 | skipped | gira a parte |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 4 | ISSUES OPEN (non salvato nel registro gstack) | 4 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** plan-review, skipped in questo rapporto: il revisore esterno gira a parte.
- **VERDICT:** PULITO secondo la regola del progetto (zero critici e zero alti). Per gstack restano 4 decisioni aperte: 1 medio e 3 bassi da correggere, o da scrivere con il motivo; le correzioni ripassano dal revisore.

**UNRESOLVED DECISIONS:**
- R1: regola dell'host reattivo con il clock fermo
- R2: versione vera del compilatore di oggi
- R3: tre prove che mancano
- R4: copia mai scritta da rifiutare al caricamento
