# 25. plan-eng-review: una sintesi a 324 core come proposta (25/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 3 bassi. Le dipendenze rispettano la fonte. Le date non si spostano, né con il sì né con il no. Le frasi "dopo il 3 gennaio" e "potrebbe tornare al 6 marzo" sono vere.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con una prova:** `calendar.py` sui due elenchi (uguale ai due file salvati) e `calendar.awk` (stessi inizi e fini, anche in ogni prova qui sotto); durate cambiate per SY, FB, E3, V1, GA, L2; il calendario senza SY; il costo con `core-v4-shell/aws/costo.py`.
- **Verificato leggendo:** `git diff`, le due fonti, `CONTROLLO-25-12-lr10-97-core.md`, i documenti della cartella (di `PROVA-300-CHIP.md` solo le righe sulle sintesi), le righe di `PIANO-v4.md` sulle 5 sintesi. Che FB sia partito: il thread "Far stare 324 core nella FPGA" è nato il 25/12 alle 05:30 UTC.
- **NON verificato:** le durate vere; il clock e lo spazio a 324 core; quanto sono costate davvero le due sintesi già fatte (nei documenti guardati non c'è la cifra). Non ho rifatto i conti di Yosys né quelli del clock: li ho confrontati con `less_bram.txt` e `synthesis_speed.txt`.
- **Skill:** `plan-eng-review`, tutte le sezioni di revisione. Saltati: avvio, telemetria, registro e memoria (gstack non è installato in `~/.claude`), le domande e la voce esterna, vietate dall'incarico. **Il revisore esterno va lanciato a parte.**
- **Fuori da questa revisione, come chiesto:** se la sintesi a 324 core è la scelta giusta.

## Perimetro (Step 0)
Sette file cambiati, nessun programma nuovo: sotto la soglia degli 8. Perimetro accettato com'è. Nessun rilievo.

## 1. Dipendenze (architettura)
| Lavoro | Aspetta in `works.csv` | Fonte | Esito |
| --- | --- | --- | --- |
| FB | K1 | k1-sintesi §2: parte adesso, in copia | giusto. 2 giorni, 3 con intoppi: la fonte dice 1-2 |
| FG | FB EG GA | §2: innesto dopo l'orologio, mai insieme a quello delle memorie | giusto. La fonte chiede "mai insieme", non "dopo GA": è più prudente e oggi non costa niente (GA finisce al 3, EG al 4) |
| SY | FG V1 | §1: orologio e lavoro 2 innestati, mai con Verilator acceso | giusto, vedi rilievo 3 |
| L2 | L1 EB K1 EG V1 SY | §1: la sintesi va prima di quella di lr10 | giusto |

```
E3 → EG ─┐
FB ──────┼→ FG (30/12) ─┐
GA ──────┘              ├→ SY (31/12, o 02/01) ─┐
V1 (29/12) ─────────────┘                       ├→ L2 (05/01) → T1 → ... → P2 (07/03)
A3 → L1 (03/01) ────────────────────────────────┘
```
Non c'è nessun modulo o servizio nuovo: il confronto fra due forme non si applica.

## 2. Date
| Prova su `works.csv` | SY | L2 | Numero | Lancio | Con intoppi: numero, lancio |
| --- | --- | --- | --- | --- | --- |
| com'è (sì) | 31/12 | 05/01 | 11/02 | 07/03 | 12/03, 15/04 |
| senza SY (no) | – | 05/01 | 11/02 | 07/03 | 12/03, 15/04 |
| senza SY, L2 aspetta FG | – | 05/01 | 11/02 | 07/03 | 12/03, 15/04 |
| SY finisce al giorno 9 | 03/01 | 05/01 | 11/02 | 07/03 | 12/03, 15/04 |
| SY finisce al giorno 10 | 04/01 | 06/01 | 12/02 | **08/03** | 12/03, 15/04 |
| L2 a 1 giorno o a mezzo | 31/12 | 04/01 | 11/02 o 10/02 | **06/03** | 12/03, 15/04 |
| L2 a 0 giorni | 31/12 | 03/01 | 10/02 | 05/03 | 12/03, 15/04 |

- **"Dopo il 3 gennaio": vero.** L1 finisce al giorno 9, cioè il 03/01.
- **"Potrebbe tornare al 6 marzo": vero** se resta da fare solo il conto del cancello (da mezza giornata a un giorno). Con intoppi non cambia niente.
- **`works-late-use.csv`:** stesso risultato, 11/03 e 30/04 con il sì e con il no.
- **Margini con il sì** (giorni in tutto prima che il lancio lasci il 07/03): V1 8,5 invece di 9,5; E3 6,5 invece di 8,5; FB 7,5.

## 3. Costi e conto delle 5 sintesi
- `costo.py`: tipico 8,43 €, tetto 17,40 €. Uguali nei tre documenti.
- **Conto:** core vecchio (fatta), prova del 24/12 (fatta), 324 core, circuito piccolo Q2, lr10 = **5**. Se quella a 324 vale anche per lr10 sono 4. `QUOTA-AWS.md` lo dice giusto, compreso il sì in più per una sesta.
- Block RAM 94,9 → 85,0 %, logica 81,3 → 85,6-87,8 %, clock 190-198 MHz: uguali ai file dei conti.
- I totali (2.204 € e 4.618 €) contano già 75 € per le 5 sintesi: restano giusti.

## Rilievi
### 1. MEDIO (9/10): `TABELLA-DI-MARCIA.md` r. 46-47 e r. 140, `SINTESI.md` r. 47: il caso con intoppi è un secondo lancio, ma il costo scritto è di uno solo
**Prova.** `works.csv` r. 20: "trouble = a second launch". È da lì che viene "o il 02/01" della r. 46. La r. 47 dice "massimo 17,40 €, dentro le 5 sintesi e i 75 €". Con due lanci il massimo è 34,80 €, e il conto diventa: core vecchio, 24/12, 324, 324 di nuovo, Q2, lr10 = **6**. La fonte dice "si rilancia solo con un sì di Mirco" e "la riserva è finita: una sesta chiederebbe un altro sì". Lo scrive solo `QUOTA-AWS.md`, non le due pagine dove Mirco decide.
**Raccomandazione, r. 47 e `SINTESI.md` r. 47, aggiungere:** `Dopo questa non c'è più riserva: se va rilanciata, o se poi lr10 va corretta e rifatta, serve un altro tuo sì (fino a 17,40 € per un rilancio, 9-20 € per lr10).`

### 2. BASSO (9/10): `TABELLA-DI-MARCIA.md` r. 139: sui comandi nuovi di Verilator decide ancora Mirco
**Prova.** La riga dice "il sì c'è dal 24/12. Conviene aspettare i comandi nuovi" e "circa 12 €". `CONTROLLO-25-12-lr10-97-core.md` §2: "cambia che cosa si misura e costa un po' di più. Quindi quel thread lo scrive a Mirco insieme ai comandi nuovi, e decide Mirco"; la misura tipica passa "da 11,68 a circa 12,90 €". Il massimo resta 22,39 €.
**Raccomandazione:** `il sì del 24/12 vale per i comandi di oggi; quelli nuovi costano circa 13 €, stesso tetto, e li confermi tu quando arrivano`.

### 3. BASSO (9/10): `TABELLA-DI-MARCIA.md` r. 45 e r. 139: con il sì, Verilator serve prima anche di questa sintesi
**Prova.** In `works.csv` SY aspetta `FG V1`. I documenti dicono solo "mai insieme" (r. 46) e "Serve prima della sintesi di lr10" (r. 139). Con V1 a 6 giorni SY passa al 01/01, con 9 al 04/01 e il lancio all'08/03; senza SY, con 9 giorni il lancio resta il 07/03.
**Raccomandazione, r. 139:** `Serve prima della sintesi di lr10 e, se dici sì, prima di quella a 324 core`.

### 4. BASSO (9/10): `SINTESI.md` r. 47: "Le date non cambiano" senza la condizione
**Prova.** Con SY al 04/01 il lancio va all'08/03 e il numero al 12/02 (tabella sopra). `TABELLA-DI-MARCIA.md` r. 49 la condizione la scrive.
**Raccomandazione:** aggiungere `se il risultato arriva entro il 3 gennaio`.

## 4. Qualità
Le righe FB, FG, SY e L2 sono uguali nei due elenchi. `git diff --check` pulito. Nessuna contraddizione trovata con `PIANO-v4.md`: il cambio d'ordine è dichiarato, ed è una proposta. La corsia, che si decide prima della sintesi di lr10, è coperta da "se cambiano, se ne paga una in più".

## 5. Prove
```
works.csv, works-late-use.csv ─┬─ calendar.py  ─ [★★ PROVATO] uguale ai file salvati
                               └─ calendar.awk ─ [★★ PROVATO] stessi inizi e fini
sì / no / durate cambiate ─────── [A MANO] provate qui
date e costi nei documenti ────── [A MANO] nessun programma li controlla
```
Nessuna prova nuova da costruire per questo cambio.

## 6. Prestazioni
Non si applica: i due calcoli finiscono subito.

## Resto della skill
- **Che cosa c'è già:** i due calcoli del calendario e `costo.py`, riusati.
- **Fuori dal perimetro:** la scelta dei 324 core; un programma che controlla le date nei documenti.
- **Se va male:** sintesi in ritardo → si vede dal calendario; sintesi da rilanciare → costo e sì mancanti nelle due pagine (rilievo 1). Nessun buco critico.
- **In parallelo:** no, sono correzioni a due documenti. **TODO:** nessuno.

## Righe di realtà
REALITY: premise-table pass date, costi e conto rifatti, unverified=2 (durate; clock e spazio a 324 core) lab/rtl-fpga/tabella-di-marcia/works.csv:20
REALITY: already-done pass nessuna sintesi a 324 core già fatta docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-k1-sintesi.md:15
REALITY: surface-check pass calendar.py e calendar.awk lanciati come scritto lab/rtl-fpga/tabella-di-marcia/README.md:6
REALITY: binding-decisions finding sui comandi nuovi di Verilator decide Mirco docs/rtl-fpga/tabella-di-marcia/TABELLA-DI-MARCIA.md:139
REALITY: numbers finding il caso con intoppi costa due lanci docs/rtl-fpga/tabella-di-marcia/TABELLA-DI-MARCIA.md:47
REALITY: deferred-asks pass nessuna richiesta collegata lasciata fuori docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-k1-sintesi.md:113
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/tabella-di-marcia/TABELLA-DI-MARCIA.md:1

## Implementation Tasks
- [ ] **T1 (P2)** `TABELLA-DI-MARCIA.md`, `SINTESI.md`: riserva finita e costo del rilancio (rilievo 1)
- [ ] **T2 (P3)** `TABELLA-DI-MARCIA.md` r. 139: conferma dei comandi nuovi, e Verilator prima delle due sintesi (rilievi 2 e 3)
- [ ] **T3 (P3)** `SINTESI.md` r. 47: la condizione del 3 gennaio (rilievo 4)

Dopo le correzioni serve la rilettura di un revisore nuovo.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | PULITO, registro non scritto | 0 / 0 / 1 / 3, 0 buchi critici |
| Outside Review | – | Independent 2nd opinion | 0 | saltata (vietata dall'incarico) | – |

- **OUTSIDE COVERAGE:** mancante, da lanciare a parte.
- **VERDICT:** PULITO per la soglia del progetto (zero critici e alti). Il passo si chiude solo dopo il revisore esterno.

**UNRESOLVED DECISIONS:**
- Rilievi 1-4: da applicare, o da scartare scrivendo il motivo.
