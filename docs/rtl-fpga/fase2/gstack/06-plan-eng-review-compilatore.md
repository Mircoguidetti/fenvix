# gstack plan-eng-review: compilatore dentro una FPGA (`fase2/COMPILATORE.md`, PROGETTO-fase2 T3 passi 2-7)

- Skill: gstack `plan-eng-review` 1.111.7.0, 16/12/2026 (sessione `409-1797394119-b724446f`), scritta **prima** del
  codice. Bersaglio fisso, nominato: `docs/rtl-fpga/fase2/COMPILATORE.md`.
- Già deciso: PROGETTO-fase2 T1-T3, contratto `ISA.md` v1 (decisioni D1-D5, registro gstack della branch:
  "al più un effetto in volo per registro; padrone e copie dopo lo scambio"), legalizzazione (`LEGALIZZAZIONE.md`).
- Contesto gstack: brain non raggiungibile; nessun design doc né piano CEO per il ramo (offerta di `/office-hours`
  saltata, *deciso da Claude, da rivedere*); nessun learning; Aside non c'è e Codex non è installato; nessun
  TODOS.md; `git log --grep=revert` su `fase2/`: nessun revert.
- Approvazioni dentro la skill: ogni scelta è la raccomandazione, **deciso da Claude, da rivedere** (CLAUDE.md;
  Mirco non vuole domande tecniche); nessuna rientra nei casi 1-5 di "Autorizzazione".

## Step 0: Scope Challenge
- **Cosa c'è già:** `legalizza.py` (FNX-W e legami L14), `modello_rif.py` (regole strette, rete, copie: è la prova),
  KaHyPar 1.3.7 nel venv della fase 1 (non modificato), `in_fila.py` (ordinatore delle prove), `fase1/fnxir/divisore.py`
  (grafo sul FNX-IR, resta per il livello fra FPGA).
- **Minimo:** tre file di codice (`dividi.py`, `calendario.py`, `compila.py`) e due di prove; nessun servizio. Sotto la
  soglia di complessità (meno di 8 file, una classe nuova al più): domande di B saltate.
- **Ricerca:** Aside non c'è; schemi standard (divisione con KaHyPar come la fase 1, calendario a lista, scansione
  lineare dei registri, instradamento prima x poi y come Manticore, arXiv 2301.09413 RIPORTATO in PROGETTO-fase2).
  Nessuno schema nuovo da cercare: [Layer 1].
- **Completezza:** casi di bordo (stato con `next` costante o ingresso, memoria non usata, ingresso non letto, k più
  grande dei vertici) aggiunti al piano (rilievo 1 e 4 sotto).
- Risultato: **scope accepted as-is**.

### Reality rows
| Riga | Esito | Prova |
|---|---|---|
| premise-table | finding → corretto, unverified=0 | i numeri della divisione erano di un programma in `/tmp`: ora `fase2/analisi/misura_divisione.py`, uscita `fase2/risultati/misura-divisione.txt` (rifatta, stessi numeri); "Rocket sta in 8 core" era una premessa sbagliata (rilievo 2) |
| already-done | pass | `git log -- lab/rtl-fpga/fase2/compilatore` ha solo la legalizzazione; nessun `dividi.py`/`calendario.py` |
| surface-check | pass | `kahypar` si importa solo dal venv (`/home/claude/strumenti/venv/bin/python -c "import kahypar"` ok, `python3` di sistema no): scritto nel piano |
| binding-decisions | pass | ISA D1-D5 rispettate: un effetto in volo per registro (C4), padrone e copie (C2) |
| numbers | pass | ogni numero del piano ha l'etichetta; la stima di M-GEN era sbagliata di circa 60 volte (rilievo della voce esterna, corretto) |
| deferred-asks | pass | nessuna issue |
| pr-count | pass | nessuna PR (si lavora sul ramo) |

REALITY: premise-table finding corretto COMPILATORE.md:6-25
REALITY: already-done pass lab/rtl-fpga/fase2/compilatore/
REALITY: surface-check pass COMPILATORE.md (File)
REALITY: binding-decisions pass ISA.md:§2,§6
REALITY: numbers pass COMPILATORE.md §4
REALITY: deferred-asks pass -
REALITY: pr-count pass -

## 1. Architecture review
**Due forme.** A (piano): legalizzare tutto, poi dividere il FNX-W con KaHyPar (vertici = istruzioni, catene di riporto
e memorie unite). B: dividere il FNX-IR con il divisore della fase 1 e legalizzare ogni pezzo. Scelta A: con B un'operazione
larga (336 operazioni oltre 64 bit nel Rocket grande) resta intera in un core e le costanti e le copie di L12 non si
vedono; A nasconde dietro `compila(W, k)` tutte le scelte (gruppi, posti, tempi) e lascia B al livello fra FPGA, dove i
vertici devono essere coni del FNX-IR (T3 passo 3).

**Otto segnali.** 6 (due modi per una cosa): `in_fila.py` e il compilatore con k = 1 ordinano tutti e due; si tiene
`in_fila.py` come oracolo indipendente delle prove della legalizzazione, solo il compilatore fa programmi veri (scritto
nel piano, *deciso da Claude, da rivedere*). 8 (lista copiata a mano): i registri fissi (stato, ingressi, uscite)
erano elencati in due file; il piano li tiene in C4 e `in_fila.py` non cambia. Gli altri: nessuno.

Rilievi:
1. [INFORMATIONAL] (confidence: 9/10) `COMPILATORE.md` C2 — "Se il `next` non è un'istruzione ... la legalizzazione ha
   già messo una copia": falso. `legalizza.py:455-460` copia solo le parole di stato (`if x in statali`); un `next` o
   un'uscita può restare una costante o una parola d'ingresso. Corretto: padrone nel core che legge di più, casi di
   bordo scritti.
2. [INFORMATIONAL] (confidence: 8/10) `COMPILATORE.md` §Verificato — "Rocket piccolo sta in 8 core": le parole di
   programma contano `SEND` e `NOP`, e con VCPL ≥ 7.658 e 2.549 istruzioni i buchi sono molti. Corretto (vedi anche la
   voce esterna, punto 4).
3. [INFORMATIONAL] (confidence: 8/10) C6 — `init` deve dare il valore iniziale a ogni posto, padrone e copie
   (`modello_rif.py:494-497` controlla le copie a fine Vcycle). Corretto.
4. [INFORMATIONAL] (confidence: 7/10) casi di bordo non scritti: memoria senza accessi, ingresso non letto, k più grande
   dei vertici. Corretto (core 0; core vuoti fuori dal programma).
5. [INFORMATIONAL] (confidence: 6/10) il VCPL lo decide il cammino critico (547 istruzioni × L), non il carico: con
   KaHyPar che non conosce il cammino, ogni invio sul cammino costa L + h + 1. Coperto dalle voci C e D della catena;
   aggiunto a M-GEN il confronto del VCPL con il minimo 547 × L.

Dispositions: 1-5 accettati e applicati al piano (deciso da Claude, da rivedere).

## 2. Code quality review
6. [INFORMATIONAL] (confidence: 7/10) il piano non diceva in quali file va il codice: aggiunto (`dividi.py` C1,
   `calendario.py` C2-C4 legati dai tempi, `compila.py` C6 e giro sui k).
Codice in comune: nessuna estrazione (i registri fissi di `in_fila.py` e del compilatore hanno regole diverse: in fila
contro tempi veri). Errori: ogni tetto (P, R, W) dà un errore con il conteggio e fa salire k.

Dispositions: 6 accettato.

## 3. Test review
Python, prove a script come la legalizzazione (`test/test_*.py`, `test_guasti_*.py`), eseguite con il Python del venv.

```
CODE PATHS (proposti)                               PROVE PREVISTE
[+] dividi.py                                       
  ├── gruppi (riporto, memoria)                     [★★★ prevista] catena mai divisa, memoria in un core + guasti
  ├── KaHyPar k = 1, 2, 4, 8, k > vertici            [★★★ prevista] casi della fase 1 × 8 combinazioni, bordo k
  └── memorie oltre W → spostamento / errore         [★★★ prevista] guasto "memoria troppo grande accettata"
[+] calendario.py
  ├── pronto locale (t + L) / da invio (s+L+h+1)     [★★★ prevista] guasti latenza e h ignorati
  ├── collegamenti e porta d'arrivo                  [★★★ prevista] guasti collegamento / porta non controllati
  ├── LLD prima delle LST, ordine delle LST          [★★★ prevista] guasto "LST prima di una LLD"
  ├── padrone dopo le letture, copia dopo le letture [★★★ prevista] due guasti
  ├── registri (riuso dopo l'ultima lettura)         [★★★ prevista] guasto "registro riusato troppo presto"
  └── NOP                                            [★★★ prevista] guasto "NOP contato male"
[+] compila.py
  ├── init (stato in ogni posto, costanti)           [★★★ prevista] circuiti a caso con stato iniziale ≠ 0
  ├── copie per nome intero                          [★★★ prevista] registro largo letto a metà in un altro core
  └── giro sui k                                     [★★  prevista] Rocket piccolo (M-GEN)
COVERAGE prevista: 14/14 rami con una prova che prende un guasto
```
7. [INFORMATIONAL] (confidence: 7/10) 1.500 circuiti × 8 combinazioni = 12.000 compilazioni (circa 20 minuti
   STIMATO): ora ogni circuito prende una combinazione a turno, i casi della fase 1 tutte e 8. Accettato.

Test plan salvato in `~/.gstack/projects/Mircoguidetti-fenvix/` (artefatto della skill).

## 4. Performance review
Calendario ciclo per ciclo: circa 8.000-10.000 cicli × k core con code di priorità, 21.000 istruzioni: secondi in
Python (STIMATO). KaHyPar 0,6-2,1 s (MISURATO). Modello Python su Rocket: circa 18 s per 300 cicli (STIMATO dalla
velocità MISURATA in ISA.md). Disposizioni sul toro per k ≤ 8: 40.320 somme su al più 28 coppie, meno di un secondo
(STIMATO). Nessun rilievo.

## Outside Voice
Codex non installato (`command -v codex`: niente): voce esterna nativa (agente Plan, istanza nuova di Claude, solo file e
domanda), con il tempo di 5 minuti della skill; risposta arrivata prima del tempo. **PULITO**, VERDICT: FINDINGS:
0 CRITICI, 0 ALTI, 2 MEDI, 3 BASSI. Ha controllato le regole di C3 e C4 contro `modello_rif.py:326-470` e non ha trovato
violazioni dell'ISA.

| # | Voto | Rilievo | Azione |
|---|---|---|---|
| V1 | MEDIO | le costanti con una `SET` per core a ogni Vcycle, quando l'ISA le carica una volta con `init` (ISA §2 passo 1) | costanti in registri fissi con `init`: zero parole, zero latenza |
| V2 | MEDIO | il modello vuole le copie per nome intero (`modello_rif.py:168-170`), il piano parlava di copie per parola | copia completata con i posti del padrone |
| V3 | BASSO | stima di M-GEN sbagliata di circa 60 volte (30.000 × 300 / 500.000 = 18 s) | corretta |
| V4 | BASSO | k = 8 quasi certamente non sta in P per i `NOP` | filtro: si salta k se il core più carico supera P / 2 |
| V5 | BASSO | manca il posto dei pezzi sul toro | C1-bis: disposizione che rende più piccola la somma dei salti |

Tensione fra i due revisori: nessuna (il rilievo 2 e V4 dicono la stessa cosa).

## Decision ledger
- R1-R7 (rilievi 1-7) e V1-V5: applicati al piano. Tutti **deciso da Claude, da rivedere**; nessuno rientra nei casi
  1-5 di "Autorizzazione" (niente spese, niente cose che non si annullano).
Approval readiness: PASS (R1-R7, V1-V5: auto-decisioni autorizzate da CLAUDE.md, "ai punti di approvazione ... scelgo
la raccomandazione").

## NOT in scope
- Livello fra FPGA (T2, `XSEND`, copie di logica, letture anticipate): piano suo dopo M-GEN (ordine di PROGETTO-fase2).
- `LUT` (C5): dopo M-GEN.
- Salvataggio dei registri in memoria (voce B): solo se un chip non sta con nessun k.

## Completion summary
- Step 0: scope accepted as-is; Architecture: 5 rilievi; Code quality: 1; Test: 1 (diagramma, 14 rami previsti);
  Performance: 0; Outside voice: PULITO (2 medi, 3 bassi), tutti applicati; unverified=0; rilievi critici: 0.
- Giri del revisore esterno sul piano: giro 1 (voce esterna della skill) PULITO (2 medi, 3 bassi); giro 2 (istanza
  nuova, solo file e domanda) PULITO, 2 BASSI: numero delle disposizioni sul toro (9!/1! = 362.880 per k = 8 su 3 × 3,
  non 8!) e scritture del padrone non contate nei pesi (876 parole di stato): corretti nel piano; la correzione la
  rilegge il revisore della review del codice.

## GSTACK REVIEW REPORT
| Review | Esito |
|---|---|
| Eng Review | CLEAR (PLAN): 0 critici, 12 rilievi informativi/medi/bassi, tutti applicati |
| Outside voice | completata (nativa, Claude), PULITO |
| Unresolved decisions | nessuna |
