# Piano "lotti e ordine degli invii", giro 2: gstack `plan-eng-review` (24/12/2026)

**Esito: NON PULITO.** Critici 0 / alti 0 / medi 3 / bassi 2.

Bersaglio: `../PIANO-lotti-invii.md`. **Il piano regge:** nessun rilievo fa uscire un programma con valori sbagliati, e le due soglie del §5 sul Rocket si passano (rifatte qui, sotto).
I rilievi del giro 1 sono corretti; di due (M2 e M7) resta un pezzo, che è diventato M1 e M3 qui.

## Cosa ha verificato / cosa NON ha verificato
**Verificato:**
- letti: il piano, `gstack/21`, `tempi`, `registri4`, `dividi4`, `compila4`, `documento`, `sposta.py`, `lista.cpp`, `carica4.py`, `scambio.py`, `insieme.py`, `conti_d4.py`, `lr10_vero.py`, ISA v4 §5 e §8, `PROGETTO-core-v4` §2, `SCAMBIO`, `quota-scambio/RISULTATI`, `RISULTATI-A2` §2;
- **MISURATO qui**, prove in `/tmp/rv-l2gs`:
  - `veri2.py`: calendari con la coda della regola 2 su tutte le 8 FPGA del Rocket (N 4, seme 3, X 1.700 e 2.666) e di lr10 (seme 1, X 2.288): nessun rimedio dei registri parte, rete al più 203 su 256;
  - `linea2.py`: tagli della regola 5 su **tutti** gli istanti possibili (569 sulla FPGA 3), meno di 1 secondo in tutto;
  - `caso_x.py`: un prototipo delle regole 2-4 su 529 circuiti a caso delle prove con F 2-8, con lo spostamento di alberi, e 359 con le opzioni del seme; la raccolta del caricatore v4 (`_raccolta`) sui loro lotti;
  - `transitorio.py`: la prova L7 su 300 matrici a caso con pesi come quelli del Rocket.

**NON verificato:** gli altri semi del Rocket e di lr10 con X; che i programmi con X girino giusti sul modello (è L2); K sopra 1 nella raccolta dei circuiti a caso; il trasporto vero (serve la F2); l'ordine del coordinatore del 23/12.
Saltati, come chiesto: avvio, telemetria, registri, domande e revisore esterno di gstack. Le scelte sono scritte come correzioni proposte.

**Le soglie del §5, un lotto per coppia, costo 0** (un solo seme):

| Rocket | Partono insieme | Soglia (+5 %) | Ognuna appena può | Soglia (+5 %) |
| --- | --- | --- | --- | --- |
| X 2.666 | 5.645 | 5.925 | 5.050 (FPGA 3 e 6: (5.645 + 4.455) / 2) | 5.334 |
| X 1.700 | 4.679 | 4.911 | 4.084 ((4.679 + 3.489) / 2) | 4.320 |

## Rilievi

### MEDI
**M1. Con `--sposta` il programma compilato con X può essere peggiore di quello di oggi: L5, "mai più lungo", è falsa.** `PIANO-lotti-invii.md` §2.4, §2.2 e L5. (Fiducia 9/10)
- Il piano: "Lo spostamento di alberi lavora sulla FPGA con il periodo più lungo e tiene il risultato solo se il periodo scende", con la coda L + X (§2.2). Il calendario di oggi è un candidato **prima** dello spostamento, ma il programma di oggi **dopo** lo spostamento non lo è.
- Prova (`caso_x.py 0 600 s`): su 529 circuiti con lo spostamento acceso, **6** hanno il periodo più lungo di quello del programma di X = 0. Senza spostamento: 0. Il peggiore, seme 535, F 6, X 69: **171 → 200 cicli (+17 %)**. Seme 173, F 8, X 39: 122 → 123; senza spostamento, 124 → 123.
  Le prove della prima parte accendono lo spostamento in tre circuiti su dieci (`prove.py`, `caso`), quindi L5 fallisce anche con un codice giusto.
- Correzione: con `--sposta` si fa anche tutta la strada di oggi (scelta e spostamento con X = 0) e si tiene il programma con il periodo più corto fra i due; a parità quello di oggi. Così L5 torna vera. Se costa troppo, L5 vale "senza spostamento", e il piano lo dice.

**M2. I 262 e 403 cicli non sono la linea di chi manda: il 40 % è la lettura di chi riceve. Con il costo del piano K di serie viene 3 invece di 2.** §2.5 e §5. (Fiducia 9/10)
- Prova: `conti_d4.py` r. 30: `RIGHE = (1.05, 1.61)  # … 8.960 B / 14,31 + 5.312 B / 12,60; 1,5 x (8.960 / 14,31 + 5.632 / 12,60)`. `RISULTATI-A2.md` r. 123 e 125: 8.960 B è lo **scrittore** più carico, 5.312 B il **lettore** medio.
  Sola scrittura: 8.960 / 14,31 = 626 ns = **157 cicli**; col trasporto lento **235**. Il resto (105 e 168) è un'altra linea, quella di lettura, sulle righe di altre FPGA. La regola 5 dice "una linea per FPGA **che manda**" ma le dà tutti e due i tempi.
- Effetto, FPGA 3 del Rocket (134 righe con un lotto per coppia, testate comprese), cicli oltre l'ultimo `XSEND` e periodo:

  | X lento, 2.666 | K 1 | K 2 | K 3 e oltre | K 2 contro K 3 | K di serie (regola dell'1 %) |
  | --- | --- | --- | --- | --- | --- |
  | costo del piano, 3,00 per riga | 402 (5.645) | 105 (5.348) | 42 (5.285) | +1,19 % | **3** |
  | sola scrittura, 1,75 per riga | 235 (5.645) | 49 (5.459) | 25 (5.435) | +0,45 % | **2** |

  Il guadagno dei lotti sul Rocket lento, scritto dal piano, sarebbe 360 cicli; con la sola scrittura è 210. È medio e non alto perché K resta un'opzione e sbagliarlo costa circa l'1 % del periodo.
- Correzione: costo per riga = sola scrittura (157 e 235 cicli diviso le righe della FPGA che manda di più); X senza quei dati = 1.700 − 157 = **1.543** e 2.666 − 235 = **2.431**; la lettura resta dentro X. Al §2.5, "occupano la linea 157-235 cicli". Per lr10 lo stesso costo per riga.

**M3. Per la strada B la consegna D cresce con i lotti, e il piano la tiene fissa.** §2.1, §2.3 e §5 ("si aggiunge una riga con D = 378 + 28"). (Fiducia 9/10)
- Prova: il 28 è 4 cicli per ognuno dei 7 lotti in arrivo: `conti_d4.py` r. 31 `LOTTI = 7  # lotti in arrivo; 4 cicli a lotto oltre ai passi della consegna`; `carica4.py` r. 29 `CICLI_LOTTO = 4`. Con K lotti per coppia sono 28 · K. Crescono anche i 378 passi, perché un passo sta in una riga di un lotto solo
  (`carica4.py` r. 225, `for riga in sorted(righe)`, lotto per lotto): di quanto non l'ho misurato. La B consegna tutto a motore fermo, quindi D pesa in tutti e due i termini del periodo.
- Numeri: con K 3 il periodo scritto per la B è corto di almeno 56 cicli, con K 6 (se i lotti sono davvero 6 per coppia) di 140. Contandoli, sul Rocket lento K 2 dista da K 3 lo 0,66 % e non l'1,19 %: anche così K di serie sarebbe 2 per la B.
- Correzione: D = passi + 4 · lotti in arrivo, contati dai lotti scelti. `--delivery` dà solo i passi e un'altra opzione, o una costante, i cicli per lotto; X si dà senza quei cicli, che si aggiungono con i lotti. Se no, la riga della B si scrive solo con K 1 e lo si dice.

### BASSI
**B1. L7 così com'è fallisce anche con il codice giusto, e il peso degli archi non è scritto.** (9/10) "Una simulazione di 200 Vcycle: uguale". La media su 200 Vcycle contiene la partenza: in `transitorio.py` è diversa dalla media più alta fra i giri in **275 casi su 300** (fino a 2,5 cicli),
e l'ultimo passo da solo è diverso in 300 su 300, perché il passo alterna fra le FPGA del giro. Correzione: confrontare (inizio del Vcycle 200 − inizio del 200 − m) / m, con m multiplo della lunghezza del giro peggiore (840 va bene per ogni giro fino a 8, con più Vcycle), oppure la media con uno scarto ammesso scritto.
E nel §2.3 va detto il peso: da chi manda a chi riceve, fine dell'ultimo lotto **di quella coppia** + L + X; su sé stessa VCPL + D.

**B2. Una FPGA che non manda niente, e i 4 cicli di preparazione.** (8/10) Il §2.3 definisce `arrivo` dalla fine dell'ultimo lotto e non dice che cosa vale senza lotti. Oggi `compila4.py` dà `ultimo_xsend = -1` (`max(…, default=-1)`): con la formula il periodo sarebbe −1 + 14 + X, cioè 2.679 con X 2.666 anche per un programma di 600 cicli con F = 1.
Correzione: "senza lotti il periodo è VCPL + D", e un caso con F = 1 e X grande in L5. In più, per la B `conti_d4.py` r. 61 e `lr10_vero.py` r. 64 aggiungono `PREP` = 4 cicli al periodo: si mettono in D o si scrive che mancano.

## I rilievi del giro 1
| Rilievo | Corretto? |
| --- | --- |
| A1, X di lr10 | sì: 2,74 · 250 + 693 = 1.378; 6,38 · 250 + 693 = 2.288 |
| A2, linea unica con testate | sì: regola giusta e tagli insieme; resta il costo per riga (M2) |
| M1, dati contati due volte | sì, con i numeri da cambiare se si corregge M2 |
| M2, calendario di oggi fra i candidati | sì senza spostamento (0 casi peggiori); con lo spostamento no (M1) |
| M3, K al più 7 | sì: 49 + 9 + 1 = 59 su 64 |
| M4, scadenze tolte | sì |
| M5, maschera per la sintesi | sì: `MEM_MASK = '1` in `fnx4_per_cl.sv` r. 14, nessuno la cambia |
| M6, `coverage_check.py` e secondo file di regole | sì, in tabella e nella stima |
| M7, consegna della B | sì con un lotto per coppia; con più lotti no (M3) |
| B1-B5 | sì |

## Risposte alle domande
- **X, D e periodo:** la formula max(VCPL + D, arrivo + X) con la coda L + max(0, X − D) è giusta: è la stessa di `lr10_vero.py` r. 64 (a parte `PREP`) e di ISA §5.4 con scadenza 0. Scegliere FPGA per FPGA è ottimo, perché il periodo della macchina è il massimo.
- **Candidati:** giusti, tranne lo spostamento (M1). **Tagli negli stessi istanti:** giusti e veloci. Nota per chi scrive il codice: scegliere insieme "fine più bassa, poi meno lotti" passo per passo non dà il minimo dei lotti, perché un inizio più lento ma con meno lotti può finire uguale. Prima si trova la fine, poi i lotti. L4 lo prende.
- **Limiti del controllo:** righe, passi e code sono quelli di `carica4.py`. "Passi di raccolta al più il periodo" non ferma programmi buoni: 0 su 359 con X fra 1 e il VCPL, 0 su 228 con X fra 1 e 5 (un lotto per coppia).
- **Conti:** 6.269, 5.645, 1.438, 2.263, 1.378, 2.288, 59 lotti, 3,5 g e la mezz'ora tornano.

## Uscite della skill
**Step 0, portata.** 4 file nuovi, 3 cambiati, 2 strumenti: 9, sopra la soglia di 8. Non si può stringere senza perdere il controllo a parte, che serve indipendente. Portata accettata. Ricerca sul web non fatta: i precedenti sono nel repo.

**Due forme.** Resta la (a) del giro 1: calendario per FPGA, poi i tagli. La (b), lotti dentro il calendario, senza scadenze non serve: un giro dà 5.645 contro 5.643. Bandiere rosse: nessuna nuova.

```
divisione salvata ─► coda L + max(0, X−D) ─┐
                 └─► coda di oggi (X = 0) ─┴► tagli (1 linea, testate [M2]) ─► arrivo ─► periodo (+ D [M3], senza lotti [B2]) ─► scelta
scelta ─► spostamento di alberi ─► periodo [M1: qui si perde il programma di oggi] ─► .fnxp + .batches.json ─► check_batches ─► esce o si ferma
```

**Copertura delle prove**
```
X = 0 uguale a oggi ............ L1 ★★★    coda X, valori giusti ....... L2 ★★★
lotti = scambi ................. L3 ★★★    tagli, linea unica .......... L4 ★★★
mai peggio di oggi ............. L5 ★★★ senza spostamento, [GAP] con (M1)
raccolta, code, righe .......... L6 ★★     chi parte appena può ........ [GAP] L7 da definire (B1)
periodo della B con K > 1 ...... [GAP] M3  FPGA che non manda .......... [GAP] B2
guasti e mutanti ............... L8 ★★★
COPERTURA: 7/10 percorsi
```

**Modi di rompersi**
| Percorso | Guasto realistico | Prova / errore | Si vede? |
| --- | --- | --- | --- |
| spostamento | programma peggiore di oggi | L5, se lo accende | sì, ma il piano dice che non succede (M1) |
| K di serie | costo della riga gonfiato | nessuna | no: K 3 invece di 2, circa 1 % (M2) |
| periodo della B | 28 cicli in meno per ogni K | nessuna | no (M3) |
| lotti | parola mancante o doppia | L3, §2.8 | sì, si ferma |

Nessuno cambia i valori: il `.fnxp` resta in v2 e lo scambio resta a fine Vcycle.

**Prestazioni:** 3-8 s per calendario, tagli sotto il secondo, sotto 3 GB. Nessun rilievo.

**Cosa esiste già:** `lista.cpp`, `_raccolta`, `controlla_misure`, `xrcv.py`, `periodo_fasi` di `quota-scambio/scambio.py` (trova già il periodo di chi parte appena può: buono come secondo conto per L7). **Fuori portata:** `XRCV`, scadenze, formato v4, V = 2, trasporto vero.

**Lavoro in parallelo:** `batches.py` con le sue prove, e `tempi` / `registri4` / `compila4`, insieme; poi controllo, poi misura. Il §7 è indipendente.

**Compiti:** T1 (P1) strada di oggi intera fra i candidati, M1. T2 (P1) costo per riga di sola scrittura e X di conseguenza, M2. T3 (P2) D con i lotti contati, M3. T4 (P3) L7 e peso degli archi, B1. T5 (P3) FPGA senza lotti e `PREP`, B2.

REALITY: premise-table finding 3 frasi non vere (M1, M2, M3), unverified=1 docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:32
REALITY: already-done pass niente è già fatto oltre a quello del §1 docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:14
REALITY: surface-check pass campi e limiti citati esistono lab/rtl-fpga/core-v4/modello/carica4.py:26
REALITY: binding-decisions pass D4 e O8 rispettate docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:6
REALITY: numbers finding 262 e 403 sono scrittura più lettura docs/rtl-fpga/core-v4/conti-d4/conti_d4.py:30
REALITY: deferred-asks pass nessuna richiesta collegata docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:6
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:1

**Riassunto:** portata accettata; architettura 1 rilievo (M3); qualità 1 (B2); prove 2 (M1, B1); prestazioni 0; numeri 1 (M2); 0 modi di rompersi gravi e muti. Scelte aperte: nessuna oltre alle correzioni proposte.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
| --- | --- | --- | --- | --- | --- |
| CEO Review | `/plan-ceo-review` | portata e strategia | 0 | — | — |
| Eng Review | `/plan-eng-review` | architettura e prove | 2 | NON PULITO | 0 critici, 0 alti, 3 medi, 2 bassi |
| Design Review | `/plan-design-review` | interfaccia | 0 | — | — |
| DX Review | `/plan-devex-review` | uso da sviluppatore | 0 | — | — |

- **OUTSIDE COVERAGE:** non eseguita qui, su richiesta: il revisore esterno è un altro lavoro.
- **VERDICT:** Eng Review non pulita: tre medi da correggere e rileggere, poi il codice.

NO UNRESOLVED DECISIONS
