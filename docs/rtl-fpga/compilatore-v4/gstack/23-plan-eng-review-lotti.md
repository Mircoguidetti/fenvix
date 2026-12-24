# Piano "lotti e ordine degli invii", giro 3: gstack `plan-eng-review` (24/12/2026)

**Esito: NON PULITO.** Critici 0 / alti 0 / medi 3 / bassi 3.

Bersaglio: `../PIANO-lotti-invii.md`. **Il piano regge:** nessun rilievo tocca i valori calcolati, l'ISA o le soglie del §5. Due medi (M1, M2) vengono dalla correzione della consegna D fatta nel giro 2 e riguardano solo la strada B; il terzo (M3) è una riga di numeri che non torna.

## Cosa ha verificato / cosa NON ha verificato
**Verificato:**
- letti: il piano, `gstack/22`, `tempi`, `compila4`, `documento`, la parte dei registri di `registri4` che serve, `golden.py`, `sposta.py` (fino al ciclo dei passi), `carica4.py`, `conti_d4.py`, `lr10_vero.py`, ISA v4 §5 e §8, `PROGETTO-core-v4` §2.1-2.3, `SCAMBIO` §5-6, `quota-scambio/RISULTATI` §1-4;
- **MISURATO qui**, prove in `/tmp/rv-l3gs`:
  - FPGA 3 del Rocket (N 4) con X 2.431, semi 1, 2 e 3, e periodo con K 1, 2, 3, 6 (`linea3.py`, con i tagli su tutti gli istanti di `/tmp/rv-l2gs/linea2.py`);
  - i lotti in arrivo e D su tutte le 8 FPGA del Rocket (seme 3) e di lr10 (seme 1), con i costi del piano (`b_lotti.py`; calendari del giro 2, in `/tmp/rv-l2gs`);
  - la scelta della regola 4 su 561 circuiti a caso con F 2-8, contro il programma di X = 0, con tutti e due i periodi (`libero.py`);
  - la prova L7 su 844 circuiti a caso compilati, con X fino a 3.000, e su matrici inventate (`l7v.py`, `l7.py`, `l7m.py`).

**NON verificato:** la strada doppia con `--sposta` non l'ho rifatta girare (torna per costruzione: si tiene il migliore dei due); gli altri semi di lr10 con X; i programmi con X sul modello (è L2); il trasporto vero (serve la F2). Non ho aperto i file con la `b`: di dove vengono i numeri di M3 non lo so.
Saltati, come chiesto: avvio, telemetria, registri, domande e revisore esterno di gstack.

## Rilievi

### MEDI
**M1. X e D: il piano dice due cose opposte, e con quella scritta per ultima il periodo della strada B esce troppo corto.** §2.1 (r. 26 e 28), §2.2, §2.3, §5 r. 80. (Fiducia 9/10)
- R. 26: X arriva fino a quando "l'altra FPGA può cominciare il Vcycle dopo", quindi **comprende** la consegna. R. 28: "X si dà **senza questi cicli**". Ma il periodo (§2.3) è il più grande fra `VCPL + D` e `arrivo + X`: se X è senza la consegna, nel secondo termine la consegna non c'è più. E la coda `L + max(0, X − D)` la toglie una seconda volta.
- La formula di partenza la conta in tutti e due: `conti_d4.py` r. 61, `PREP + max(p.vb + p.pb + 4 * LOTTI, … + L + tx + s)`, dove lo scambio `s` "comprende già la consegna" (`lr10_vero.py`, commento di `B64`).
- Numeri, Rocket lento, un lotto per coppia, P = 382 e D = 410 (ultimo `XSEND` 2.965, VCPL più lungo 3.954):

  | X usato | Periodo |
  | --- | --- |
  | 2.666, consegna compresa (r. 26) | 5.645 |
  | 2.666 − 28 (tolti i 4 cicli a lotto) | 5.617 |
  | 2.666 − 410 (tolta tutta D, r. 28 alla lettera) | **5.235 (−7 %)** |
  | formula di `conti_d4.py`, con i 4 cicli di `PREP` | 5.649 |

- Il §5 non dice quale X usare nella riga della B. Nessuna prova accende `--delivery` (L2-L8 non la nominano), e il controllo del §2.8 rifà i periodi con la stessa formula: l'errore non si vedrebbe.
- **Correzione:** X comprende i P cicli e lascia fuori solo i 4 per lotto. Con n i lotti in arrivo: periodo = il più grande fra `VCPL + P + 4n` e `arrivo + X + 4n` (nel secondo, n è di chi riceve); coda `L + max(0, X − P)`. Riga della B: X = 2.666 − 28 + 4 = **2.642** e 1.700 − 24 = **1.676**, che ridà 5.649. L2 e L5 accendono `--delivery` in una parte dei casi, e una prova confronta con `conti_d4.b`.

**M2. Con `--delivery` i tagli "con la fine più bassa" possono allungare il periodo: D di una FPGA dipende dai lotti scelti dalle altre.** §2.4 ("Per ogni FPGA vince il periodo più corto") e §2.5 r. 39. (Fiducia 9/10)
- Chi manda sceglie più lotti per finire prima, ma i 4 cicli a lotto li paga chi riceve. Prova su lr10 vero (seme 1, X 1.378, P 151, costo del piano 157/134 per riga): K 1 dà **3.185** cicli, K 2, 3 e 6 danno **3.197**. La linea finiva già a 2.781: i lotti in più non servono a niente e portano gli arrivi della FPGA 5 da 7 a 10. Con K 3, che è il valore di serie, si perde lo 0,4 %.
- Così è falsa anche L5 quando `--delivery` è accesa. Controesempio: la FPGA 0 manda 64 parole alla 1; L 14, X 200, P 100, 3 cicli per riga; la FPGA 1 ha VCPL 1.000.
  - Programma di oggi: FPGA 0 con VCPL 900 e ultimo `XSEND` a 880, un lotto. Macchina: max(1.103, 1.000 + 100 + 4) = **1.104**.
  - Con X: VCPL 905, 32 parole a 100 e 32 a 300. Due lotti finiscono a 306, uno a 309: ne sceglie due. Macchina: 1.000 + 100 + 8 = **1.108**.
- Medio e non alto: lo 0,4 %, solo con `--delivery` e K sopra 1; il §5 misura la B solo con K 1.
- **Correzione:** con `--delivery` diversa da 0 si usa un lotto per coppia (K = 1), e il piano lo dice: è la stessa scelta del §5, e D diventa fissa. In alternativa si scelgono i tagli sul periodo della macchina e non sulla fine della linea, ma è più lavoro.

**M3. "Un lotto dà 5.513 cicli, due 5.313, tre 5.270" non torna con le regole del piano.** §2.5 r. 40. (Fiducia 9/10)
- Un lotto nel caso pesante è 5.645, come dicono il §"Quanto vale" e il §5: togliere 235 cicli da X e rimetterli sulla linea dà lo stesso totale (2.965 + 235 + 14 + 2.431).
- Rifatto sulla FPGA 3, scrittura 235, X 2.431:

  | Seme | K 1 | K 2 | K 3 e 6 |
  | --- | --- | --- | --- |
  | 3 | 5.645 | 5.459 | 5.435 |
  | 1 | 5.668 | 5.482 | 5.458 |
  | 2 | 5.773 | 5.587 | 5.563 |

- Non dipende dal seme: l'ultimo lotto occupa almeno due righe (il piano stesso, r. 41), quindi con 134 righe più lotti risparmiano al più 132 · 235 / 134 = **231 cicli**. Il piano ne scrive 243.
- Non cambia la conclusione: con la regola dell'1 % K 2 basta con tutti e due i conti (0,8 % e 0,4 %).
- **Correzione:** "5.645, due 5.459, tre 5.435 (un seme)". K di serie 3 resta provvisorio: su questi numeri sul Rocket basta 2, e il §5 lo decide.

### BASSI
**B1. L7 non dice di quale FPGA si guarda il tempo.** (9/10) Con la FPGA più avanti la prova va bene: 0 casi diversi su 844 circuiti compilati. Se si guarda ogni FPGA fallisce in **377 su 844** anche col codice giusto, perché una FPGA che non aspetta nessuno va più svelta delle altre.
Anche con la più avanti 200 Vcycle di partenza possono non bastare: 36 su 4.379 matrici inventate con pochi archi (per esempio 225.045 invece di 225.120), 0 fra i circuiti veri. Correzione: "di quanto cresce l'inizio della FPGA più avanti"; se un caso è diverso, si rifà dopo 5.000 Vcycle prima di chiamarlo errore.

**B2. L5 non dice quale dei due periodi.** (9/10) È vera per quello delle FPGA che partono insieme (0 peggiori su 561). Per quello di chi riparte appena può è falsa: **55 su 561** sono più lunghi del programma di X = 0, nei sei peggiori di un ciclo, al più il 3 % (seme 295: 31 → 32), perché la scelta guarda l'altro numero. È quello vero della strada B.
Correzione: in L5 "il periodo della macchina (§2.3, partono insieme)"; per l'altro si scrive in quanti casi cresce e di quanto.

**B3. Due candidati con lo stesso nome di file.** (8/10) `compila4.py` r. 138 e 141 scrivono `cand-{p}-{passi}-{seme}.pkl` e `cand-{p}-spostato.pkl`. Con due calendari per divisione e due strade per `--sposta` il secondo copre il primo, e il programma si fa con la parte sbagliata. Se il VCPL cambia lo ferma `ferma_se_sbagliato`; se è uguale lo può vedere solo il controllo dei periodi del §2.8. Il programma resta comunque giusto nei valori.
Correzione: una frase al §3 (nel nome entra la coda usata), e una prova che passa da `compila_su_disco` con X e `--sposta`.

## I rilievi del giro 2
| Rilievo | Corretto? |
| --- | --- |
| M1, `--sposta` peggiore di oggi | sì: due strade intere, si tiene la migliore; a parità quella di oggi. Resta il nome dei file (B3) |
| M2, costo della linea | sì: 157 e 235; 1.700 − 157 = 1.543; 2.666 − 235 = 2.431; la lettura dentro X. Resta la riga di numeri di M3 |
| M3, D cresce con i lotti | a metà: D cresce nel calcolo ma non nello scambio (M1), e i tagli non ne tengono conto (M2) |
| B1, L7 e peso degli archi | sì il peso; L7 è quasi giusta (B1) |
| B2, FPGA che non manda, `PREP` | sì la FPGA senza lotti e F = 1 in L5; `PREP` è solo nel primo termine (M1) |

## Il resto del piano, riletto da capo
- **Regole 2-4 senza `--delivery`:** giuste, 0 programmi peggiori su 561. **Soglie del §5:** 5.645 ≤ 5.699, 4.679 ≤ 4.723, 5.050 ≤ 5.130, 4.084 ≤ 4.155: passano tutte.
- **Calendario:** sulla FPGA 3 gli ultimi `XSEND` sono uguali con X da 2.263 a 2.666 (semi 1 e 2) e da 1.700 a 2.666 (seme 3): togliere i dati da X non lo cambia.
- **Lotti e ISA:** una casella porta una parola sola (`documento.unisci`, una riga per casella), quindi in un lotto non compare due volte (ISA §5.1). 49 + 9 + 1 = 59 su 64.
- **L1:** 542 casi in `golden.txt`, e l'impronta del programma è separata dal resto: la prova si può fare come è scritta.
- **§7:** `MEM_MASK = '1` in `fnx4_per_cl.sv` r. 14, `posti_memoria` in `dividi4.py` r. 20: vero.
- **Conti:** lr10 685 + 693 = 1.378 e 1.595 + 693 = 2.288; 840 è multiplo di 1-8; giorni 3,5; tempi della misura sotto la mezz'ora.

## Uscite della skill
**Step 0, portata.** 4 file nuovi, 3 cambiati, 2 strumenti: sopra la soglia di 8, già accettata nei giri 1 e 2; niente da togliere senza perdere il controllo a parte. Ricerca sul web non fatta: i precedenti sono nel repo.

**Due forme.** (a) calendario per FPGA, poi i tagli: scelta. (b) lotti dentro il calendario: senza scadenze non serve. Bandiera rossa: con `--delivery` la scelta FPGA per FPGA non è più indipendente (M2); K = 1 la toglie.

```
divisione ─► coda L + max(0, X−D) [M1] ─┐
         └─► coda di oggi (X = 0) ──────┴► tagli, 1 linea [M2 se D > 0] ─► arrivo ─► periodo [M1] ─► scelta ─► (--sposta: due strade [B3]) ─► .fnxp + .batches.json ─► check_batches
```

**Copertura delle prove**
```
X = 0 uguale a oggi ............ L1 ★★★    coda X, valori giusti ....... L2 ★★★
lotti = scambi ................. L3 ★★★    tagli, linea unica .......... L4 ★★★
mai peggio di oggi ............. L5 ★★★ (quale periodo: B2)
raccolta, code, righe .......... L6 ★★     chi parte appena può ........ L7 ★★ (B1)
strada B, --delivery ........... [GAP] M1, M2     guasti e mutanti ...... L8 ★★★
via disco con X e --sposta ..... [GAP] B3
COPERTURA: 8/10 percorsi
```

**Modi di rompersi**
| Percorso | Guasto realistico | Prova / errore | Si vede? |
| --- | --- | --- | --- |
| periodo della B | consegna tolta due volte | nessuna | no (M1) |
| tagli della B | più lotti, periodo più lungo | nessuna | no, 0,4 % (M2) |
| candidati su disco | file coperto | `ferma_se_sbagliato`, §2.8 | sì, si ferma (B3) |
| lotti | parola mancante o doppia | L3, §2.8 | sì, si ferma |

Nessun guasto grave e muto: i primi due sbagliano un numero del rapporto, non il programma.

**Prestazioni:** 3-4 s per calendario del Rocket (rimisurato), tagli sotto il secondo, sotto 3 GB. Nessun rilievo.

**Cosa esiste già:** `lista.cpp`, `_raccolta`, `controlla_misure`, `xrcv.py`, `periodo_fasi` di `quota-scambio/scambio.py` (secondo conto per L7). **Fuori portata:** `XRCV`, scadenze, formato v4, V = 2, trasporto vero.

**Lavoro in parallelo:** `batches.py` con le sue prove, e `tempi` / `registri4` / `compila4`, insieme; poi controllo, poi misura. Il §7 è indipendente.

**Compiti:** T1 (P1) X e D definiti una volta sola, X della riga B, prova con `--delivery`, M1. T2 (P1) K = 1 con `--delivery`, M2. T3 (P2) numeri della r. 40, M3. T4 (P3) L7 e L5 precisate, B1 e B2. T5 (P3) nomi dei candidati, B3.

REALITY: premise-table finding 3 frasi non vere (M1, M2, M3), unverified=1 docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:28
REALITY: already-done pass niente è già fatto oltre a quello del §1 docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:14
REALITY: surface-check pass campi e limiti citati esistono lab/rtl-fpga/core-v4/modello/carica4.py:26
REALITY: binding-decisions pass D4 e O8 rispettate docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:7
REALITY: numbers finding 5.513 / 5.313 / 5.270 non si rifanno docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:40
REALITY: deferred-asks pass nessuna richiesta collegata docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:7
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:1

**Riassunto:** portata accettata; architettura 2 rilievi (M1, M2); qualità 1 (B3); prove 2 (B1, B2); prestazioni 0; numeri 1 (M3); 0 modi di rompersi gravi e muti. Scelte aperte: nessuna oltre alle correzioni proposte.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
| --- | --- | --- | --- | --- | --- |
| CEO Review | `/plan-ceo-review` | portata e strategia | 0 | — | — |
| Eng Review | `/plan-eng-review` | architettura e prove | 3 | NON PULITO | 0 critici, 0 alti, 3 medi, 3 bassi |
| Design Review | `/plan-design-review` | interfaccia | 0 | — | — |
| DX Review | `/plan-devex-review` | uso da sviluppatore | 0 | — | — |

- **OUTSIDE COVERAGE:** non eseguita qui, su richiesta: il revisore esterno è un altro lavoro.
- **VERDICT:** Eng Review non pulita: tre medi da correggere e rileggere, poi il codice.

NO UNRESOLVED DECISIONS
