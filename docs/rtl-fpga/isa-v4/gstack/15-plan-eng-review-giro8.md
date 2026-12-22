# plan-eng-review sul contratto ISA v4, giro 8 (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO, provato. Il testo del contratto non ha rilievi. I rilievi del giro 7 sono corretti; uno solo
(M1 del rapporto 14) è corretto a metà nel modello, ed è il basso di questo giro.

- **Bersaglio:** `docs/rtl-fpga/isa-v4/ISA-v4.md` (sha256 `3174dc98e810…`) e `isa-v4.csv` (`dfb52c4e6cca…`), commit `a03ae051` (file di `dc2529f5`).
  Il testo non è ricopiato qui e non l'ho modificato.
- **Skill:** gstack `plan-eng-review` 1.0.0 (gstack 1.113.1.0).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, in copia sotto `/tmp/rev8-plan`; i miei programmi sono in `mio/`, fuori dal repo):**
  - **una seconda macchina v4 scritta da me leggendo solo il testo**: decodifica dal CSV, FPGA, pausa e clock fermo, trasporto, credito, host, banco di prova con
    memoria, deposito, derivati. Usa dal repo solo i circuiti a caso, il compilatore di prova, l'interprete RTL e la funzione dell'ALU.
    5.884 programmi (3.930 con V = 2, 1.954 con V = 1, 1.783 a clock fermo), 143.065 Vcycle, 3.816 fermate prima di N, 10.973 depositi, 14.829 volte i temporanei riempiti a caso:
    **0 differenze e 0 blocchi** contro l'interprete RTL. Le parole di un lotto entrano anche una alla volta, con ritardi a caso: il testo regge anche così;
  - quella macchina è sensibile: 9 regole rotte apposta su 10 danno differenze o blocchi. La decima (pausa più corta di hmax) non la può vedere, perché non controlla gli scontri sulla rete;
  - `prove_v4.py` intero: 17 prove ok, 66 s, uscita identica a `risultati/prove.txt`; conti Python identici a `conti.txt`;
  - gli 11 guasti nuovi del giro 7, rifatti: 11 presi. 142 righe "PRESO"; 100 controlli = 91 + 2 + 7;
  - `isa-v4.csv` contro `contratti/isa.csv`, campo per campo: cambiano solo `u`, `XRCV` e la descrizione di `XSEND`;
  - righe citate di `PIANO-v4.md` (296-297, 302, 406, 409, 585, 759) e `compila.py` (149-155, 173); 17 g del core v2; VCPL e t_x di A2;
  - **le due fonti esterne**, che i giri prima dichiaravano non aperte: Manticore ferma tutti i core e la rete insieme con il clock (§4.1 e §5.3 dell'articolo); Lotus tiene due versioni,
    "for even and odd cycles", dei dati dei compiti. Le due frasi del contratto (§5.3, §12) sono giuste. Lette con uno strumento che riassume la pagina, non parola per parola.
- **NON verificato:** `guasti_v4.py` intero (chiesto dal mandato); il compilatore vero (provato nei giri 6 e 7, non rifatto); la mia macchina ha solo valori da 16 bit, come il
  generatore; chip veri, RTL, sintesi; i giorni di §10.
- Non ho aperto i rapporti `15b` e `16` di questo giro.

## Rilievi

### BASSI

**B1. Il controllo nuovo sulle uscite guarda solo l'ultimo Vcycle della corsa.** `[INFORMATIONAL] (confidenza 9/10)` `modello_v4.py` r. 696
> `for (nome, q), v in self.uscite.get(fine - 1, {}).items():` — contratto §5.1: "L'uscita mandata all'host è quella che resta nel suo registro alla fine del Vcycle"

**Prova** (un core, VCPL 20, L 3; q in r600 vale 0, 1, 0, 1...; uscita `o` in r620): `OR r30 = q` al ciclo 0, `SET r620 = 0` a 1, `XSEND r620` a 5, `OR r620 = r30` a 6,
`XOR r600 = r30 ^ 1` a 8. L'`XSEND` parte prima dell'ultima scrittura, cioè viola la frase nuova. Uguale con V = 1 e V = 2:

| N | Mandato all'host | Giusto | Modello di oggi | Con la correzione |
| --- | --- | --- | --- | --- |
| 3 | 0, 0, 0 | 0, 1, 0 | **nessun errore** | errore |
| 5 | 0, 0, 0, 0, 0 | 0, 1, 0, 1, 0 | **nessun errore** | errore |
| 2, 4, 6 | tutti 0 | 0, 1, ... | errore | errore |

- Con il controllo limitato alla parola 0 dell'uscita (guasto mio) tutte le prove passano: manca anche una prova con un'uscita di due parole.
- **Ho provato a smentirlo.** Le prove a caso lo vedono? Sì, perché confrontano il flusso con l'interprete RTL; il modello da solo no. Il testo lo dichiara? No: contratto r. 32 e modello
  r. 8 dicono che la sola regola controllata a metà è lo stadio della `LUT`.
- **Perché BASSO:** il testo è giusto e chi lo segue non sbaglia. Ci vuole un errore del compilatore, e una corsa che finisce su un Vcycle diverso, o il confronto con l'RTL, lo trova.
- **Correzione** (provata in copia: `prove_v4.py` intero dà la stessa uscita, i casi N = 3 e 5 vengono rifiutati):

```python
# Fpga.passo, subito dopo  self.fermate[fatto & 1] = None
                self.m.resta(self.f, fatto)
# Macchina.corsa, accanto a  self.parole = {}
        self.resti = {}                                         # (Vcycle, uscita, parola) -> valore alla fine del Vcycle
# Macchina.corsa, al posto delle due righe del controllo (r. 696-697)
        for k in range(j0, fine):                               # §5.1: ogni lotto porta quello che resta nel registro
            for (nome, q), v in self.uscite.get(k, {}).items():
                esige(self.resti[(k, nome, q)] == v, f'{nome}: l\'uscita mandata all\'host non vale come il registro')
# metodo nuovo di Macchina
    def resta(self, f, k):
        """§5.1: quello che vale ogni uscita della FPGA f quando si chiude il Vcycle k."""
        for nome, x in self.p.uscite.items():
            for q, (g, c, r) in enumerate(x['parole']):
                if g == f:
                    self.resti[(k, nome, q)] = self.fpga[f].V[c][self._posto(f, c, r, k)]
```
  Fra le prove: il programma qui sopra con `corsa(3)`, e un'uscita da 32 bit con la seconda parola mandata sbagliata. Fra i guasti: `range(j0, fine)` → `range(fine - 1, fine)`; solo la parola 0.

### Provati e smentiti (non sono rilievi)

- **"A clock fermo l'host reattivo si blocca se s + L è uguale a VCPL + la prima scadenza."** La mia macchina, nella prima stesura, si bloccava in 10 programmi, tutti con l'uguaglianza esatta e a clock
  fermo. Era un mio errore: facevo arrivare l'effetto un ciclo dopo. Per la v2 (§2 punto 3) il valore scritto al ciclo t + L si vede già a quel ciclo. Corretto quello: 0 blocchi.
- **"Lotti consegnati a pezzi rompono l'apertura o la fermata."** No, se una FPGA è ferma solo quando ha finito anche le consegne iniziate, che è quello che dicono §2.6 e §5.2.
- **"Un deposito fatto con i gruppi già calcolati dà al banco un valore sbagliato."** No: 1.499 fermate con il gruppo di j già pronto, anche con un deposito dopo, 0 differenze.
- **"La frase nuova di §5.1 vieta di mandare l'uscita da un temporaneo con lo stesso valore."** No: vale solo "se il registro prima fa da temporaneo"; il compilatore di prova manda dal valore e passa.

## Verifica dei rilievi del giro 7

| Rilievo | Correzione | Stato |
| --- | --- | --- |
| 13 B1 (BASSO): uscita doppia o da `SEND` scritta due volte; parole vecchie dopo una fermata | tre prove, tre guasti: rifatti, presi | corretto |
| 13b 1 (MEDIO): svuotare anche le parole della fermata | §5.5: "Uscite e parole della fermata … tutte e due … anche con la maschera a 0"; prova nuova, 118 bloccati su 118 | corretto |
| 14 M1 (MEDIO): uscita a flusso diversa dal registro | §5.1, frase nuova; controllo, prova e guasto; le 5 prove che mandavano un valore diverso sistemate | testo corretto; controllo solo sull'ultimo Vcycle: **B1** |
| 14 B1 (BASSO): nove regole senza prova | nove prove, nove guasti (due in comune con 13 B1): rifatti, presi | corretto |

**Errori nuovi o frasi in contrasto:** nessuno. Diff di `dc2529f5` letto riga per riga. La frase nuova di §5.1 va d'accordo con §2.4 (conta l'ultima scrittura), §2.5 (uscita singola solo nell'ultimo
stadio) e con la regola dell'host reattivo (s si conta sull'`XSEND` vero). Quella di §5.5 va d'accordo con §5.4 (credito) e §5.6. Tornano 142 = 131 + 11, 168, 100 = 91 + 2 + 7 e la riga 7 di §14.

## Passi della skill

| Passo | Esito |
| --- | --- |
| Scope gate | bersaglio dato per nome: nessuna domanda |
| `gstack-skill-start`, telemetria, brain, registro, cruscotto | non eseguiti: vietati dal mandato o scrivono fuori dal rapporto |
| `gstack-learnings-search`, `gstack-plan-reality rows` e `check` | eseguiti con lo stato in `/tmp`; nessun learning |
| Storia (`git log`, `--grep=revert`) | 9 commit, nessun ritorno indietro |
| Design doc, offerta di `/office-hours` | saltati (deciso da Claude, da rivedere) |
| Aside e ricerca web | Aside non usato; lette le due fonti citate dal contratto, senza dati del progetto |
| Outside Voice | **non fatta qui: il revisore esterno gira a parte** |
| Domande | non potevo chiedere: il rimedio è una raccomandazione, "deciso da Claude, da rivedere" |

## Step 0: Scope Challenge

- **Cosa c'è già:** codifica, modello v2, porta N1, `anticipa.py`, `impacchetta.py`: riusati. **Ambito:** accettato com'è.
- **Complessità:** 2 file di contratto e 5 di prova, nessun servizio nuovo: sotto la soglia.
- **TODOS.md:** non c'è. **Distribuzione:** niente da pubblicare. Rilievi dello Step 0: nessuno.

REALITY: premise-table pass premesse provate con una seconda macchina, fonti esterne aperte; unverified=0 docs/rtl-fpga/isa-v4/ISA-v4.md:248
REALITY: already-done pass nessun lavoro doppio nella storia di questi file (senza git fetch) docs/rtl-fpga/isa-v4/ISA-v4.md:3
REALITY: surface-check pass i comandi citati esistono e girano lab/rtl-fpga/isa-v4/LEGGIMI.md:1
REALITY: binding-decisions pass D4 rispettata, core v2 intatto docs/rtl-fpga/PIANO-v4.md:759
REALITY: numbers pass prove e conti rifatti e identici docs/rtl-fpga/isa-v4/ISA-v4.md:23
REALITY: deferred-asks pass i punti lasciati alla v4 hanno una risposta in §11 docs/rtl-fpga/isa-v4/ISA-v4.md:441
REALITY: pr-count pass nessuna pull request prevista docs/rtl-fpga/isa-v4/ISA-v4.md:3

## Sezioni 1-4

1. **Architettura: nessun rilievo.** Passaggio seguito a mano, un'uscita da quando si calcola a quando la vede il banco:

```
scrittura provvisoria --> ultima scrittura --> XSEND --> lotto --> host --> banco (se k-1 non ha fermato)
                               |                                    |
                               `--> registro a fine Vcycle ---------+--> devono essere uguali
                                                                         il modello confronta solo k = j-1 (B1)
```

   Nessun modulo nuovo: il confronto fra due forme è in §12 del contratto. Nessuna delle otto bandiere rosse.
2. **Qualità del testo e del modello: 1 rilievo** (B1).
3. **Prove: nessun rilievo a parte.** I due buchi sono di B1.
4. **Prestazioni: nessun rilievo.**

Disposizione di B1: raccomandazione scritta, in attesa del padrone dell'ISA.

```
CORSA                                               COPERTURA
caricamento -- posti, copie, valori ai limiti       [★★★] prova_regole, prova_una_parola_sola
uscita     -- scritta più volte (pipeline, SEND)    [★★★] prova_una_parola_sola
           |- mandata sbagliata, ultimo Vcycle      [★★★] prova_una_parola_sola
           |- mandata sbagliata, Vcycle in mezzo    [GAP] B1
           `- mandata sbagliata, seconda parola     [GAP] B1
code, credito, pausa, clock fermo                   [★★★] prova_code, prova_pausa_minima, prova_caso
host       -- sordo alle uscite o alla fermata      [★★★] prova_code
           |- reattivo, fermi, basta                [★★★] prova_host_bloccato, prova_fermi, prova_basta
           `- parole vecchie, per N e per fermata   [★★★] prova_parola_vecchia
stato      -- deposito, pezzi, derivati, fotografia [★★★] prova_larghezze, prova_caso
```
Coperti 8 percorsi su 10. Legenda: ★★★ con errori e limiti, ★★ caso normale.

## Failure modes

| Percorso | Guasto vero | Prova? | Si vede? |
| --- | --- | --- | --- |
| Uscita mandata prima dell'ultima scrittura | il compilatore mette l'`XSEND` troppo presto | sì nell'ultimo Vcycle, no in mezzo (B1) | sì nel confronto con l'RTL; dal modello solo se l'ultimo Vcycle è sbagliato |
| Host che non svuota la fermata | il motore si blocca dopo Q parole | sì, 118 su 118 | sì |
| Consegna a pezzi | una copia letta a metà | provato qui, 0 differenze | — |

Buchi critici secondo la skill (niente prova, niente gestione, silenzioso): **0**.

## Prove da aggiungere

- `prova_una_parola_sola`: i due casi di B1. Value: protects=l'host riceve O(k) giusta a ogni Vcycle e per ogni parola; fails_when=il confronto guarda solo l'ultimo Vcycle o la parola 0; why_new=oggi si prova un
  valore sempre sbagliato, da 16 bit; seam=none; no_claim=compilatore vero

Prove da togliere: nessuna. File del Test Plan per `/qa` e JSONL dei compiti: **non salvati** (il mandato permette solo questo rapporto).

## Implementation Tasks

- [ ] **T1 (P3, umano ~1 h / CC ~3 min)** — `modello_v4.py`, `prove_v4.py`, `guasti_v4.py` — B1: confronto a ogni Vcycle, due prove, due guasti. Verifica: `prove_v4.py` passa, i due guasti sono presi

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
- Reality rows: 7/7, 0 premesse non verificate
- Architettura 0, qualità 1, prove 0 in più (2 percorsi scoperti, dentro B1), prestazioni 0
- TODOS.md: nessuno (il file non c'è)
- Failure modes: 0 buchi critici
- Decisioni in attesa: 1
- Outside voice: non fatta qui, gira a parte
- Parallelo: 1 fila sola
- Lake Score: N/A

## Suppressed findings

- §5.5, regola dell'host reattivo a clock fermo: vale con zero cicli di margine. Se nel circuito fra la casella e la partenza del lotto ci sono registri con il clock dei core, quei cicli vanno contati in L.
  Non c'è un circuito su cui provarlo (3/10).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | un'altra istanza, a parte | Independent 2nd opinion | 0 | skipped | gira a parte |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 8 | ISSUES OPEN (non salvato nel registro gstack) | 1 issue, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** plan-review, skipped in questo rapporto: il revisore esterno gira a parte.
- **VERDICT:** PULITO secondo la regola del progetto (zero critici e zero alti). Per gstack resta 1 decisione aperta, un basso sul modello: si corregge, o si scrive con il motivo.

**UNRESOLVED DECISIONS:**
- B1: confronto delle uscite a ogni Vcycle, con due prove e due guasti
