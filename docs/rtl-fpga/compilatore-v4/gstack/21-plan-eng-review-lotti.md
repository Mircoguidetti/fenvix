# Piano "lotti e ordine degli invii": gstack `plan-eng-review` (24/12/2026)

**Esito: NON PULITO.** Critici 0 / alti 2 / medi 7 / bassi 5.

Bersaglio: `../PIANO-lotti-invii.md`. **Il cuore del piano regge:** la coda lunga degli `XSEND` funziona e la regola del §5 sul Rocket è giusta. L'ho provata sui pezzi veri (sotto): il periodo scende
da 6.269 a circa 5.645 cicli (X 2.666) e da 5.303 a circa 4.679 (X 1.700). Vanno corretti il conto della linea dei lotti e gli X di lr10, prima di scrivere codice.

## Cosa ha verificato / cosa NON ha verificato
**Verificato:**
- letti: il piano, il codice del compilatore v4 (`tempi`, `registri4`, `dividi4`, `compila4`, `documento`, `controlla4`, parti di `coverage_check` e `prove`), `lista.cpp`, `scambio.py`, `carica4.py`, `sposta.py`, `conti_d4.py`,
  `lr10_vero.py`, ISA v4 §2, §5 e §8, `PROGETTO-core-v4` §2.1-2.3, `SCAMBIO` §2, §3 e §6, `quota-scambio/RISULTATI`, le due carte D4, `RISULTATI-scambio`;
- **MISURATO qui**, con `/tmp/rv-l1gs/veri.py`: tempi e registri rifatti con la coda L + X sui pezzi veri già sul disco (`/tmp/v4/p7/n4.lavoro`, `/tmp/v4/p8/lr10.lavoro`), un candidato per FPGA: tutte e 8 le FPGA del
  Rocket, 2 di lr10. Con X = 0 esce lo stesso VCPL e lo stesso ultimo `XSEND` salvati (3 su 3);
- lotti della FPGA 3 del Rocket (4.012 parole, cicli veri) con tre conti della linea (`linea.py`), e tagli contro tutti i gruppi possibili (`tagli.py`).

**NON verificato:** gli altri semi con X; che i programmi con X girino giusti sul modello (è la prova L2); il trasporto vero (serve la F2); l'"ordine del coordinatore" del 23/12 e `CONTROLLO-WEEKEND.md`, che sulla macchina non c'è.
Saltati, come chiesto: avvio, telemetria, registri, domande e revisore esterno di gstack. Le scelte sono scritte come correzioni proposte.

**La prova sui pezzi veri** (periodo con le FPGA che partono insieme, un candidato per FPGA, un lotto per coppia, costo 0; nessun rimedio dei registri è partito, rete al più 203 su 256):

| Rocket, N 4 | FPGA 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | Soglia del §5 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| X 2.666, calendario di oggi | 6.269 | 5.954 | 6.278 | 6.262 | 5.932 | 5.900 | 6.196 | 5.627 | |
| X 2.666, coda L + X | 4.370 | 4.333 | 4.273 | **5.645** | 4.263 | 4.277 | 4.455 | 4.311 | 5.925: passa |
| X 1.700, coda L + X | 3.725 | 3.710 | 3.865 | **4.679** | 3.652 | 3.436 | 3.677 | 3.690 | 4.911: passa |

La regola distingue: il calendario di oggi (6.262 e 5.296 sulla sola FPGA 3) non la passa, quello nuovo sì.

## Rilievi

### ALTI
**A1. Gli X di lr10 sono quelli superati: circa tre volte troppo grandi.** `PIANO-lotti-invii.md` §5: "per lr10 trasporto 5,99 e 11,25 µs … più lo scambio dentro la macchina di `conti_d4.py`". (Fiducia 10/10)
- Prova: `CONFRONTO-D4-stime.md` r. 6-8: "SUPERATA il 23/12/2026 … lr10 vero scambia molto meno … **Non usare i numeri di lr10**". I numeri veri sono in `conti-d4/lr10_vero.py`: `TX = (2.74, 6.38)`, `DENTRO … = 693`.
  Conto: vero 2,74 · 250 + 693 = **1.378** e 6,38 · 250 + 693 = **2.288**; con il piano 5,99 · 250 + 1.699 + 877 = almeno **4.074**, e 11,25 · 250 + 1.699 + 877 = almeno **5.389**.
- Effetto, MISURATO sui pezzi di lr10: FPGA 6, X 1.378: periodo **2.576**, uguale al solo calcolo (scambio nascosto tutto); con X 4.100: **5.287**. FPGA 0: 2.793 contro 5.515. Con gli X del piano si scrive che su lr10 resta scoperto più di un calcolo intero: è falso.
- Correzione: X = 1.378 e 2.288, fonte `CONFRONTO-D4.md` §2 e `lr10_vero.py`. Accanto si può scrivere il trasporto provato in simulazione (1.159-1.203 cicli stimati per 8, `RISULTATI-scambio.md` §3).

**A2. La linea è una per FPGA, non una per coppia: con la formula del §2.5 i lotti risultano inutili quando servono.** §2.5 taglia ogni coppia da sola, con `fine(j) = max(fine(j − 1), …) + costo · parole(j)`. (Fiducia 9/10)
- Prova: le 7 coppie escono dallo stesso canale di scrittura (`PROGETTO-scambio.md` r. 29: un solo "messaggio ► AW/W"; r. 44: "il lotto va in fila"). I 260-400 cicli che il piano cita sono tutti i byte della FPGA più carica
  (8.960 B, `conti_d4.py`, `RIGHE`), non quelli di una coppia. E in `conti_d4.py` un costo per parola non c'è: va ricavato.
- Numeri, FPGA 3 del Rocket, costo = 1,05-1,61 µs diviso 4.012 parole; cicli persi dopo l'ultimo `XSEND` (leggero / pesante):

  | | 1 lotto | fino a 6 lotti |
  | --- | --- | --- |
  | formula del piano | 39 / 60 | 0 / 0 |
  | gli stessi tagli su una linea sola | 262 / 403 | **218 / 337** |
  | tagli scelti contando una linea sola, con 1 riga di testata per lotto e righe intere | 281 / 430 | 29 / 52 (con 2 lotti 73 / 112, con 3 lotti 29 / 67) |

  La misura "6 lotti contro 1" direbbe 39-60 cicli invece di circa 250-380, e il programma uscirebbe con i tagli sbagliati: 337 cicli persi invece di 52. Poi si rifà l'algoritmo.
- Correzione: una linea per FPGA che manda; i lotti di tutte le coppie in fila nell'ordine in cui sono pronti; tagli scelti insieme; costo per lotto = testata + righe intere da 32 parole (`SCAMBIO.md` §2: "una riga in più per lotto").
  L'arrivo di una FPGA è quello del suo ultimo lotto. In L4 la forza bruta va fatta su 2-3 coppie insieme. Con le testate **2-3 lotti danno quasi tutto**: si misura K = 1, 2, 3 e 6.

### MEDI
**M1. Con costo > 0 i dati si contano due volte.** §2.1 definisce X fino a quando l'altra FPGA riparte, dati compresi; §2.5 fa `fine + L + X` con `fine` che contiene già `costo · parole`. (9/10)
- Prova: `conti_d4.py`: `RIGHE … # µs di TX_64 che sono dati`; lo stesso file stampa già un conto "senza contare due volte le righe". 1.700 e 2.666 contengono quindi 262 e 403 cicli di dati: con 1 lotto la FPGA 3 uscirebbe a circa 6.048 invece di 5.645.
- Correzione: con `--word-cost` si dà X **senza** i dati (1.700 − 262 = 1.438; 2.666 − 403 = 2.263), e lo si scrive nel §2.1 e nel §5.

**M2. Con X piccolo il periodo può peggiorare, e L5 non lo vede.** L5 confronta due scelte fra gli stessi candidati: "mai più lungo" è vero per definizione. (10/10)
- Prova, MISURATA: FPGA 7 del Rocket, X 300: calendario di oggi **3.386**, con la coda L + X **3.535** (+4,4 %); X 100: 3.471. FPGA 2, X 100: 3.820 contro 3.727. A X 1.700 e 2.666 non succede.
- Correzione: per ogni seme anche il calendario di oggi (coda L) è un candidato: pochi secondi in più, e "mai peggio di oggi" diventa vero. L5 confronta con il programma di X = 0, con X anche fra 50 e 500.

**M3. K fino a 9 non sta nel core v4: il massimo è 7.** §2.5 conta 7 × 9 = 63 su 64. (9/10)
- Prova: `carica4.py` conta tutti i tipi di lotto contro `NLOT` = 64. In partenza, dalla FPGA che calcola la fermata, ci sono anche 9 lotti di fermata (F + 1, `PROGETTO-core-v4.md` §2.3) e 1 di uscite; in arrivo 1 di fermata e 1 di ingressi. K 9: 73 e 65.
  K 8: 66. K 7: 59, ci sta.
- Correzione: "al più 7"; il controllo del §2.8 usa 54 lotti di stato per verso, con il motivo.

**M4. "Le scadenze entrano dopo senza rifare niente" non è vero, e non servono adesso.** (10/10)
- Prova (`tagli.py`): con scadenze e costo > 0 i tagli in ordine di emissione non sono i migliori in **221 casi su 400**. Esempio, 2 lotti, costo 3: quattro parole emesse a 1 (scadenza 1.000), una a 5 (scadenza 0), una a 20 (scadenza 1.000): in ordine 20,
  mandando per prima la parola urgente 8. Con scadenze tutte a 0, o con costo 0: 0 casi su 400. L4 prova solo i tagli in ordine, quindi non lo vede.
- Correzione: togliere le scadenze da questo pezzo (codice, L4 e la frase). Si fanno con `XRCV`, dove servono. In L4 resta il confronto con `raggruppa` a scadenze 0.

**M5. §7: il rifiuto del core sbagliato c'è già; quello che manca è un'altra cosa.** (10/10)
- Prova: `carica4.py` r. 293, `controlla_misure`, rilegge da ogni core costruito se ha la memoria: "il core {n} costruito non ha la memoria, e il programma la usa"; r. 78-80 rifiuta `LLD`, `LST` e memorie; provato in `prove4.py` r. 1007-1017.
- Manca invece chi scrive la maschera per la sintesi: `fnx_cl_f2.sv` r. 34 e `fnx4_per_cl.sv` r. 14 hanno `MEM_MASK = '1` di serie (memoria in tutti i core), e in `fase3/f2`, `fase3/aws` e `core-v4-shell/aws` nessuno le dà la maschera di N = 4 per Vivado.
- Correzione: la riga diventa "una funzione sola dà la maschera (`dividi4.posti_memoria`) al compilatore e alla sintesi; una prova la confronta con il core costruito tramite `controlla_misure`".

**M6. I controlli della prima parte non sanno guardare i file nuovi, e il §3 non lo conta.** (10/10)
- Prova: `coverage_check.py mutants --modules batches` → `invalid choice: 'batches'`. `coverage_check.py` r. 39-40 legge solo il §3 di `PIANO-compilatore-v4.md` e un elenco fisso di 9 moduli; `rules()` pretende che `rules.txt` sia quel §3 parola per
  parola, quindi aggiungere lì le regole nuove lo fa fallire. Gli errori si cercano solo in `controlla4.py`, i guasti solo in `prove.py`.
- Correzione: aggiungere `coverage_check.py` e `prove.py` (o l'aggancio a `test_batches.py`) alla tabella del §3, con un secondo file di regole per il §2 di questo piano, e contarlo nella stima.

**M7. Per la strada B il "periodo" del rapporto è troppo corto.** §2.1 toglie la consegna da X "perché si paga comunque dopo il calcolo"; §2.3 non la rimette. (9/10)
- Prova: `conti_d4.py`, `b()`: `PREP + max(p.vb + p.pb + 4 * LOTTI, …)`. Con 378 passi, 7 lotti e 4 di preparazione (`lr10_vero.py`) sono 410 cicli. FPGA 3 a X 2.666: il piano scrive 5.239, il periodo vero è 5.649.
  Il §5 poi usa X intero, non quello della regola 1: va bene per il confronto con `quota-scambio`, ma non è il periodo della B e non è scritto.
- Correzione: opzione o campo `consegna`, sommato per la B al periodo scritto; nel §5 una riga: "X intero, per il confronto; per la B si aggiunge…".

### BASSI
**B1. La misura costa minuti, non ore, e il riuso non c'è nel codice.** Rifare tempi e registri di un candidato dura **3-4 s** (Rocket) e **6-8 s** (lr10), sotto i 3 GB (MISURATO): 48 candidati di lr10 per 2 X sono circa 12 minuti, non 68 a corsa. La
divisione KaHyPar non dipende da X: è già in `cand-*.pkl`, non si rifà. Ma `compila4.py` non ha un'opzione per ripartire dai pezzi, e `togli_vecchi` **cancella** `fpga*` e `cand-*` se il nome di uscita è lo stesso. Correzione: un piccolo
programma di misura che legge i `.lavoro` e scrive altrove. I pezzi stanno in `/tmp/v4`: metterli prima al sicuro.
**B2.** §1: "nessun compilatore scrive già i lotti di un programma vero" è troppo forte: `core-v4/conti-d4/xrcv.py` (`fai_unisci`) scrive un file `.lotti` "dal programma finito" del Rocket a 64 core, un lotto per coppia. Correzione: nominarlo; può fare da secondo confronto per L3.
**B3.** §2.8 non guarda due limiti del core v4: 255 righe per lotto e 1.024 righe per verso contando Q copie (`carica4.py`, `x.righe <= 255`, `base <= lim['NRIGHE']`). Più lotti vogliono dire più righe. Correzione: aggiungerli, con Q parametro.
**B4.** §2.4: `sposta.py` (fase 2, usato da fuori) decide con `info['vcpl']`. Se lì resta il VCPL del calcolo tiene passi che allungano il periodo; se ci si mette il periodo, `ferma_se_sbagliato` confronta il numero sbagliato. Correzione: `prova` dà a `sposta` il periodo sotto quel nome, e il candidato
tiene i due numeri separati. Lo stesso in `tempi.py` r. 74: oggi `P.vcpl = max(t + coda)` diventerebbe il periodo.
**B5.** §7: `SENZA_MEM` sta in `core-v4/rtl/fnx4_macchina.sv` r. 26, non in `fnx4_core.sv`, dove il parametro si chiama `MEM` (r. 21).

## Risposte alle domande
- **Il piano regge?** Sì, dopo A1 e A2. **Le regole del §2** sono giuste su tempi, scelta, ordine delle voci e formato (ISA §5.1, §5.4, §8); sbagliate su linea (A2), X con il costo (M1), K (M3); mancano consegna della B (M7) e righe (B3).
- **"Già fatto / manca":** vero, tranne M5, B2 e B5. **I conti:** 5.643, 4.677, 5.080, 4.114, 1.700, 2.666, 260-400, 68 minuti, 11,6 GB, 542 impronte e la somma 3,25 tornano.
- **Le prove prendono ogni regola?** No: L5 è vera per definizione (M2), L4 non vede la linea comune (A2), il macchinario dei guasti non guarda i file nuovi (M6).
- **Dove girano:** questa macchina è giusta (i pezzi sono già qui, sono cicli e conteggi), e costa molto meno di quanto scritto (B1).
- **Stima:** la somma torna. Mancano l'estensione di `coverage_check.py` (M6) e la linea comune (A2); si risparmiano le scadenze (M4) e quasi tutto il tempo di macchina (B1). La prima parte è arrivata al giro 7 di revisione del codice: 0,5 g di revisioni è la voce più a rischio.
- **Di troppo:** le scadenze (M4). K = 6 si può tenere come opzione, ma 2-3 lotti bastano sulla FPGA che comanda il Rocket.

## Uscite della skill
**Step 0, portata.** File toccati: 3 nuovi, 3 cambiati e 3 elenchi, più `coverage_check.py` e `prove.py` (M6) = 11, sopra la soglia di 8. Forma più piccola proposta: togliere le scadenze, tenere un modulo solo per i lotti e il controllo a parte (serve indipendente). Portata accettata.
Ricerca sul web non fatta: i precedenti sono nel repo.

**Due forme.** (a) quella del piano: calendario per FPGA, poi `batches.py` taglia. (b) lotti dentro il calendario, trattati a giri come `scambio.py`. Scelta (a): senza scadenze un giro basta (5.645 contro i 5.643 di `quota-scambio`), e nasconde tutto dietro
"tempi degli `XSEND` → lotti e arrivo". Bandiera rossa: "due elenchi da tenere uguali" (moduli in `coverage_check.py`, M6; maschera delle memorie, M5).

```
fpga*.pkl + divisione ─► tempi (coda L+X) ─► registri4 ─► candidato {vcpl, ultimo XSEND}
                              └► tempi (coda L, oggi) ─► candidato di riserva [M2]
candidati ─► batches: 7 coppie, UNA linea [A2], costo con testata ─► arrivo ─► periodo (+ consegna, B [M7]) ─► scelta
programma finito + .batches.json ─► check_batches (istruzioni, non calendario) ─► esce o si ferma
```

**Copertura delle prove**
```
coda L+X, X = 0 ................ L1  ★★★
coda L+X, X > 0, valori giusti . L2  ★★★
X piccolo peggiora ............. [GAP] M2
tagli, linea comune ............ [GAP] A2 (L4 prova una coppia sola)
ordine voci, 4.096 passi ....... L6  ★★
lotti = scambi ................. L3  ★★★
K oltre il limite del core ..... [GAP] M3
righe per lotto e per verso .... [GAP] B3
periodo della strada B ......... [GAP] M7
guasti e mutanti sui file nuovi  [GAP] M6 (lo strumento non li accetta)
COPERTURA: 4/10 percorsi
```

**Modi di rompersi**
| Percorso | Guasto realistico | Prova / errore | Si vede? |
| --- | --- | --- | --- |
| tagli | linea contata per coppia | nessuna | no: numeri falsi (A2) |
| periodo | X con i dati dentro | nessuna | no (M1) |
| scelta | calendario peggiore di oggi | L5 non lo vede | no (M2) |
| lotti | parola mancante o doppia | L3, §2.8 | sì, si ferma |
| K 8 o 9 | il core v4 rifiuta | caricatore, dopo | sì, ma tardi (M3) |

Nessuno fa uscire un programma con valori sbagliati: il `.fnxp` non cambia e lo scambio della v2 resta a fine Vcycle.

**Prestazioni:** 3-8 s per candidato, sotto 3 GB. Nessun rilievo oltre B1.

**Cosa esiste già:** `lista.cpp`, `raggruppa`, `_raccolta`, `controlla_misure`, `xrcv.py`. **Fuori portata:** `XRCV`, scadenze, formato v4, V = 2, trasporto vero.

**Lavoro in parallelo:** `batches.py` con `test_batches.py`, e `tempi`/`registri4`/`compila4`, si possono fare insieme (si toccano solo sul formato {casella: ciclo}); poi il controllo, poi la misura. Il §7 è indipendente.

**Compiti:** T1 (P1) X di lr10, A1. T2 (P1) linea comune con testate, A2 e M1. T3 (P1) candidato con il calendario di oggi e L5, M2. T4 (P2) K al più 7 e righe, M3 e B3. T5 (P2) togliere le scadenze, M4. T6 (P2) `coverage_check.py`, M6.
T7 (P2) consegna della B, M7. T8 (P2) maschera per la sintesi, M5. T9 (P3) B1, B2, B4, B5.

REALITY: premise-table finding 5 frasi non vere (A1, M3, M4, M5, B2), unverified=2 docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:1
REALITY: already-done finding il rifiuto del core senza memoria c'è già lab/rtl-fpga/core-v4/modello/carica4.py:293
REALITY: surface-check finding `--modules batches` non accettato lab/rtl-fpga/compilatore-v4/coverage_check.py:40
REALITY: binding-decisions pass D4 e D5 rispettate docs/rtl-fpga/PIANO-v4.md:949
REALITY: numbers finding lr10 superato docs/rtl-fpga/core-v4/CONFRONTO-D4-stime.md:6
REALITY: deferred-asks pass nessuna richiesta collegata docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:6
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:1

**Riassunto:** portata accettata; architettura 3 rilievi (A2, M3, M7); qualità 3 (M4, M6, B4); prove 1 (M2); numeri e frasi 7 (A1, M1, M5, B1, B2, B3, B5); 1 modo di rompersi grave e muto (A2). Scelte aperte: nessuna oltre alle correzioni proposte.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
| --- | --- | --- | --- | --- | --- |
| CEO Review | `/plan-ceo-review` | portata e strategia | 0 | — | — |
| Eng Review | `/plan-eng-review` | architettura e prove | 1 | NON PULITO | 0 critici, 2 alti, 7 medi, 5 bassi |
| Design Review | `/plan-design-review` | interfaccia | 0 | — | — |
| DX Review | `/plan-devex-review` | uso da sviluppatore | 0 | — | — |

- **OUTSIDE COVERAGE:** non eseguita qui, su richiesta: il revisore esterno è un altro lavoro.
- **VERDICT:** Eng Review non pulita: correggere e rileggere, poi il codice.

NO UNRESOLVED DECISIONS
