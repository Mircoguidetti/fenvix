# Piano "lotti e ordine degli invii", giro 5: gstack `plan-eng-review` (24/12/2026)

**Esito: PULITO.** Critici 0 / alti 0 / medi 0 / bassi 3.

Bersaglio: `../PIANO-lotti-invii.md`. I due bassi del giro 4 sono corretti e il conto nuovo della strada B regge sui pezzi veri. I tre bassi di qui sono un'etichetta sbagliata e due righe che mancano: non cambiano programmi, regole o conclusioni.

## Cosa ha verificato / cosa NON ha verificato
**Verificato:**
- letti: il piano, `gstack/23` e `24`, `tempi`, `dividi4`, `compila4`, `documento`, `golden.py`, `carica4.py`, `conti_d4.py`, `lr10_vero.py`, `quota-scambio/RISULTATI`, ISA v4 §5.4 e §8, `PROGETTO-core-v4` §2, `SCAMBIO` §3-6. Di `registri4` e di `sposta.py` solo le parti che servono;
- **MISURATO qui**, prove in `/tmp/rv-l5gs`, con la coda L + X sulle divisioni già salvate:
  - `pezzi.py`: Rocket (N 4) con X 2.666, 3 semi e 8 FPGA; FPGA 7 con X 300; lr10 con X 2.288, seme 2, 8 FPGA;
  - `vc.py`: la scelta della regola 4 sui 3 semi del Rocket, coi due calendari per divisione;
  - `b.py`: i passi di consegna con `_consegna` di `carica4.py`, la formula del §5, e una fila simulata lotto per lotto;
  - `r.py`: tagli con K 1, 2, 3 e 6, i due periodi, raccolta, code e righe sui pezzi veri;
  - `f.py`: 822 circuiti a caso, periodo di chi riparte appena può con K 3 contro K 1.

**NON verificato:** il codice, che non c'è ancora; lr10 con X sui semi 1 e 3 e con la divisione in un passo; il trasporto vero (serve la quota AWS). L2, L7 e i nomi dei file con `--sposta` non li ho rifatti girare: valgono le prove del giro 4 e quelle righe non sono cambiate. I conteggi "6 su 529" e "1 su 434" non li ho rifatti. Non ho aperto i file con la `b`.
Saltati, come chiesto: avvio, telemetria, registri, domande e revisore esterno di gstack. Ricerca sul web non fatta: i precedenti sono nel repo.

## Rilievi

### CRITICI, ALTI, MEDI
Nessuno.

### BASSI
**B1. "FPGA 3 del Rocket, X 2.666: da 3.603 a 3.882" sono i numeri della FPGA 0.** §2.3, r. 30. (Fiducia 10/10)
- Prova (`vc.py`, scelta sui 3 semi):

  | | Oggi | X 2.666 |
  | --- | --- | --- |
  | FPGA 0 | 3.603 (seme 1) | **3.882** (seme 2) |
  | FPGA 3 | 3.596 (seme 3) | **3.842** (seme 3) |
  | Macchina, VCPL | 3.603 | 3.882 |
  | Macchina, periodo | 6.269 | 5.645 |

- Con gli altri due semi la FPGA 3 fa 4.186 e 4.045: 3.882 non esce mai. "Oggi" è anche in `/tmp/v4/p7/n4.rapporto.json`.
- È basso: i numeri sono giusti per la macchina, è sbagliato solo il nome della FPGA, e la frase (il VCPL si allunga) resta vera.
- **Correzione:** "(Rocket, X 2.666: il VCPL della macchina passa da 3.603 a 3.882, sulla FPGA 0)".

**B2. Nessuna prova guarda la frase nuova "con X = 0 si sceglie sempre come oggi, qualunque siano costo e K".** §2.1 r. 26 e L1. (Fiducia 9/10)
- L1 confronta con `golden.txt`, che si fa con le opzioni di serie (`golden.py`, `rich_case`, `command_line`): costo 0. Con costo 0 e X = 0 le due scelte coincidono, quindi un codice che dimentica la regola passa L1.
- Il giro 4 ha contato la differenza: con costo 3, 11 circuiti su 735 cambiano programma (`/tmp/rv-l4gs/zero.py`).
- È basso: l'errore darebbe un programma giusto ma diverso, e il §3 chiede già un guasto per regola.
- **Correzione:** in L1 "una parte dei casi si rifà con costo e K a caso: stessa impronta del programma".

**B3. `NOME.batches.json` di una corsa vecchia resta se la compilazione nuova si ferma.** §2.7 e §3. (Fiducia 9/10)
- `compila4.py`, `togli_vecchi`, promette "se la compilazione si ferma non resta niente di vecchio", ma l'elenco è fisso: `('.fnxp.json', '.fnxp.bin', '.rapporto.json', '.tolti.txt')`. Il piano, per `compila4.py`, parla solo di coda, periodo e opzioni.
- Prova: con `a.fnxp.json`, `a.fnxp.bin` e `a.batches.json` nella cartella, dopo `togli_vecchi` resta solo `a.batches.json`.
- È basso: il programma vecchio non c'è più, quindi i lotti restano soli, e una compilazione che riesce li riscrive.
- **Correzione:** al §2.7 "`togli_vecchi` toglie anche questo". I nomi nuovi dei candidati continuano a cominciare con `cand-`, che è quello che `togli_vecchi` cerca.

## I rilievi del giro 4 e le correzioni nuove
| Punto | Corretto? |
| --- | --- |
| B1, X = 0 con un costo | sì: r. 26 lo dice, e non va contro la regola 4 né L5 (stesso programma, stesso periodo). Manca la prova (B2) |
| B2, nomi dei file | sì: con X = 0 sono quelli di oggi, quindi L1 ha solo le differenze del suo elenco. La strada nel nome chiude anche la nota sullo "spostato" |
| VCPL più lungo con X > 0 | la frase è giusta, l'etichetta no (B1) |
| Conto della strada B | sì, vedi sotto |
| Fine più bassa sempre | sì: su 822 circuiti K 3 accorcia il periodo di chi riparte appena può in 120 e lo allunga in 5 (al più il 2,2 %); quello della macchina mai. Sul Rocket (X 2.431) 4.968 → 4.833 |

**Il conto della strada B (§5).** `_consegna` si può chiamare sui lotti di qui: legge solo `voci` e `posti`, e [core, registro] va bene. Passi trovati, un lotto per coppia:
- Rocket, seme 3: 585-1.075 (il piano dice 580-1.090); lr10, seme 2: 68-317. I vecchi 378 e 147 non valgono davvero.

| Chip, X | Consegna (VCPL + passi + 28) | Invii (ultimo + L + X) | Formula del piano | Fila simulata |
| --- | --- | --- | --- | --- |
| Rocket 2.666 | 4.945 | 5.645 | 5.649 | 5.449 |
| Rocket 1.700 | **4.945** | 4.679 | 4.949 | 4.949 |
| lr10 2.288 | 2.958 | 3.656 | 3.660 | 3.613 |
| lr10 1.378 | **2.958** | 2.746 | 2.962 | 2.962 |

- X ha dentro la consegna vecchia, più corta. Ho controllato se per questo il secondo termine esce troppo basso: no, la formula non sta mai sotto la fila. Per la fila ho tolto da X trasporto, 378 (o 147) passi e 28 cicli: è una stima mia.
- Con il trasporto veloce decide la consegna su tutti e due i chip. È il caso che il piano prevede ("la misura lo dice"): non è un rilievo.

## Il resto del piano, riletto da capo
- **Numeri rifatti:** 6.269 → 5.645 (−9,95 %); 4.679 con X 1.700; 5.050 e 4.084 se ognuna parte da sola; 5.645, 5.459 e 5.435 con K 1, 2 e 3; FPGA 7 con X 300: 3.535 contro 3.386. Tutti uguali al piano. Soglie dell'1 % rispettate.
- **Limiti sui pezzi veri, K da 1 a 6:** raccolta al più 1.882 passi su 4.096 (lr10 314), code al più 46 su 512, righe con due copie 254 su 1.024. Il controllo del §2.8 non ferma questi programmi. Nessun rimedio dei registri parte in 27 calendari del Rocket e 8 di lr10.
- **K di serie:** su Rocket e lr10 K 2 sta già entro l'1 % (0,4 % e 0 %). Lo decide il §5, come scritto.
- **Secondi per candidato:** 2,7-5,3 sul Rocket e 6,9-9,0 su lr10, con la macchina occupata: tornano con i 3-8 del piano.
- **ISA:** X almeno 1 (§5.4), lotti e voci con i nomi del §8, 49 + 9 + 1 = 59 lotti su 64. Nessuna regola violata.
- **Giorni:** 3,5, la somma torna.

## Uscite della skill
**Step 0, portata.** 4 file nuovi, 3 cambiati, 2 strumenti: 9, sopra la soglia di 8, già accettata nei giri prima. Niente da togliere senza perdere il controllo a parte.

**Due forme.** (a) calendario per FPGA, poi i tagli: scelta. (b) lotti dentro il calendario: senza scadenze non serve. Bandiere rosse: nessuna; i periodi si contano in due posti apposta, e il secondo ferma se non tornano.

```
divisione ─┬► coda L + X ─────┐
           └► coda L (oggi) ──┴► tagli, 1 linea ─► arrivo ─► periodo ─► scelta per FPGA ─► (--sposta) ─┐
             strada di oggi, scelta e --sposta con X = 0 ──────────────────────────────────────────────┴► la più corta ─► .fnxp + .batches.json [B3] ─► check_batches
X = 0 ─► si sceglie come oggi, sempre [B2] ─► stessi file di oggi + .batches.json
```

**Copertura delle prove**
```
X = 0 uguale a oggi ............ L1 ★★★                coda X, valori giusti ....... L2 ★★★
X = 0 con costo e K ............ [GAP] B2              tagli, linea unica .......... L4 ★★★
lotti = scambi ................. L3 ★★★                raccolta, code, righe ....... L6 ★★
mai peggio di oggi, --sposta ... L5 ★★★                guasti e mutanti ............ L8 ★★★
chi parte appena può ........... L7 ★★★                via disco con X e --sposta .. L2 ★★
COPERTURA: 9/10 percorsi
```

**Modi di rompersi**
| Percorso | Guasto realistico | Prova / errore | Si vede? |
| --- | --- | --- | --- |
| scelta | candidato sbagliato | L5, periodi rifatti nel §2.8 | sì |
| X = 0 con costo | programma diverso da oggi | guasto per regola (§3); L1 no (B2) | solo con la prova in più |
| candidati su disco | file coperto | `ferma_se_sbagliato`, §2.8 | sì, si ferma |
| lotti | parola mancante o doppia | L3, §2.8 | sì, si ferma |
| lotti vecchi | file di una corsa prima | nessuna (B3) | il programma manca |

Nessun guasto grave e muto: il `.fnxp` resta in v2 e lo scambio resta a fine Vcycle.

**Prestazioni:** 3-9 s per calendario, tagli e raccolta di 8 FPGA con 16 combinazioni sotto il minuto, sotto 3 GB. Nessun rilievo.

**Cosa esiste già:** `lista.cpp`, `_raccolta`, `_consegna`, `controlla_misure`, `periodo_fasi` di `quota-scambio/scambio.py`. **Fuori portata:** `XRCV`, scadenze, formato v4, V = 2, trasporto vero, ordine delle voci per chi riceve, consegna a motore fermo come opzione.

**Lavoro in parallelo:** `batches.py` con le sue prove, e `tempi` / `registri4` / `compila4`, insieme; poi controllo, poi misura. Il §7 è indipendente.

**Compiti:** T1 (P3) etichetta della r. 30, B1. T2 (P3) L1 con costo e K a caso, B2. T3 (P3) `.batches.json` in `togli_vecchi`, B3.

REALITY: premise-table finding etichetta sbagliata (B1), unverified=2 (6 su 529 e 1 su 434) docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:30
REALITY: already-done pass niente è già fatto oltre a quello del §1 docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:14
REALITY: surface-check pass `_consegna` e `_raccolta` girano sui lotti del piano lab/rtl-fpga/core-v4/modello/carica4.py:215
REALITY: binding-decisions pass O8 rispettata, XRCV fuori docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:7
REALITY: numbers finding rifatti periodi, lotti, passi; B1 docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:30
REALITY: deferred-asks pass nessuna richiesta collegata docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:7
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:1

**Riassunto:** portata accettata; architettura 0; qualità 1 basso (B3); prove 1 basso (B2); numeri 1 basso (B1); prestazioni 0; 0 modi di rompersi gravi e muti. Scelte aperte: nessuna.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
| --- | --- | --- | --- | --- | --- |
| CEO Review | `/plan-ceo-review` | portata e strategia | 0 | — | — |
| Eng Review | `/plan-eng-review` | architettura e prove | 5 | PULITO | 0 critici, 0 alti, 0 medi, 3 bassi |
| Design Review | `/plan-design-review` | interfaccia | 0 | — | — |
| DX Review | `/plan-devex-review` | uso da sviluppatore | 0 | — | — |

- **OUTSIDE COVERAGE:** non eseguita qui, su richiesta: il revisore esterno è un altro lavoro.
- **VERDICT:** ENG CLEARED: per questa revisione il codice può partire; i tre bassi si correggono con tre frasi.

NO UNRESOLVED DECISIONS
