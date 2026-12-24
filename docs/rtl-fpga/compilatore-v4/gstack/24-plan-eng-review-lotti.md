# Piano "lotti e ordine degli invii", giro 4: gstack `plan-eng-review` (24/12/2026)

**Esito: PULITO.** Critici 0 / alti 0 / medi 0 / bassi 2.

Bersaglio: `../PIANO-lotti-invii.md`. I sei rilievi del giro 3 sono corretti e le correzioni non hanno portato errori seri. I due bassi sono frasi da precisare: non cambiano programmi, numeri o conclusioni.

## Cosa ha verificato / cosa NON ha verificato
**Verificato:**
- letti: il piano, `gstack/21`, `22` e `23`, `tempi`, `compila4`, `documento`, `golden.py`, `sposta.py`, `carica4.py`, `conti_d4.py`, `lr10_vero.py`, ISA v4 §5 e §8, `PROGETTO-core-v4` §2, `SCAMBIO` §5-6, `quota-scambio/RISULTATI` §1-4;
- **MISURATO qui**, prove in `/tmp/rv-l4gs` (dove dico "prototipo" è quello dei giri 2 e 3, con la coda della regola 2):
  - `l7n.py`: L7 come è scritta adesso, 1.889 circuiti compilati con due X ognuno;
  - `racc.py`: tagli della regola 5 con K da 1 a 7 e costo a caso, poi la raccolta di `carica4.py`, su 1.042 circuiti con F 2-8 e X piccolo;
  - `l2.py`: 485 circuiti con F 2-8 compilati con X ed eseguiti sul modello v2 contro l'interprete, 12 Vcycle;
  - `zero.py`: X = 0 con un costo per riga, 735 circuiti; `nomi*.py`: i nomi dei file con le due strade di `--sposta`, 1.086 circuiti;
  - rifatti i numeri dei lotti sulla FPGA 3 del Rocket (seme 3), le soglie, i cicli delle righe e il conto della strada B.

**NON verificato:** i tre semi su tutte le FPGA e lr10 con 3 semi (è la misura del §5); il codice, che non c'è ancora; il trasporto vero (serve la quota AWS); "due revisori" per i numeri dei lotti: ne ho visto uno, perché non ho aperto i file con la `b`.
Saltati, come chiesto: avvio, telemetria, registri, domande e revisore esterno di gstack. Ricerca sul web non fatta: i precedenti sono nel repo.

## Rilievi

### CRITICI, ALTI, MEDI
Nessuno.

### BASSI
**B1. Con X = 0 e un costo per riga le regole 1 e 4 dicono due cose diverse.** §2.1 r. 27 e §2.4 r. 32. (Fiducia 9/10)
- R. 27, sull'opzione X: "Di serie 0: **tutto uguale a oggi, istruzione per istruzione**". R. 32: "Per ogni FPGA vince il periodo più corto". Con X = 0 e `--row-cost` sopra 0 il periodo può superare il VCPL (le righe finiscono dopo), e la scelta cambia.
- Prova (`zero.py`, costo 3, K 3): su 735 circuiti **11** escono con un programma diverso da quello di oggi. Seme 72, FPGA 1: oggi VCPL 38 e periodo 44; con la regola 4 si sceglie un altro candidato, VCPL 39 e periodo 39.
- È basso: di serie anche il costo è 0, lì le due regole vanno d'accordo, e il programma è giusto in tutti e due i casi. L1 usa le opzioni di serie, quindi non lo vede.
- **Correzione:** alla r. 27 "con X = 0 si sceglie come oggi, qualunque siano costo e K: servono solo per il file dei lotti e il rapporto". Oppure "con X = 0 **e costo 0**".

**B2. Con la coda nel nome dei candidati, L1 trova una differenza che non è nel suo elenco.** §2.4 r. 35 e L1. (Fiducia 9/10)
- R. 35: "I file dei candidati hanno nel nome anche la coda usata". L'elenco di L1: "il file dei lotti, i campi delle opzioni e dei periodi". Ma l'impronta dei file guarda anche i **nomi** dei candidati: `golden.py`, `command_line`, `files[name] = sha(h.read()) if not n.endswith(('.pkl', '.rapporto.json')) else None`; e il campo `file` sta nel rapporto (`compila4.py`, `_lavoro`).
- Se il nome cambia anche con X = 0, i casi `command` che compilano hanno un'impronta diversa con un compilatore giusto. Si vede subito, quindi è basso.
- **Correzione:** "con X = 0 il nome resta quello di oggi", oppure i nomi dei candidati entrano nell'elenco di L1.

**Una nota, non contata (non sono riuscito a farla succedere).** Con `--sposta` la strada con X può partire da un calendario di oggi (coda 0): in quel caso il suo file "spostato" ha lo stesso nome di quello della strada di oggi per la stessa FPGA.
Su 1.086 circuiti la partenza c'è stata 10 volte, e mai con due contenuti diversi sotto lo stesso nome. Costa niente evitarla: nel nome dello "spostato" si mette anche la strada.

## I rilievi del giro 3
| Rilievo | Corretto? |
| --- | --- |
| M1, X e consegna | sì. `--delivery` non c'è più in nessuna riga; X contiene la consegna nel §2.1 e nel §5, come in `lr10_vero.py` ("X comprende già la consegna"). Il conto della B è quello di `conti_d4.py`, funzione `b`: 4 + max(3.954 + 378 + 28, 2.965 + 14 + 2.666) = **5.649**, lo stesso del giro 3 |
| M2, tagli e consegna | sì: senza l'opzione il problema non c'è, e il conto della B è con un lotto per coppia |
| M3, numeri dei lotti | sì, rifatti: 5.645, 5.459 e 5.435 con K 1, 2 e 3 |
| B1, L7 | sì: **0 diverse su 3.778**. Guardare ogni FPGA e prendere la crescita più alta regge anche in teoria: una FPGA del giro più lento non cresce mai meno di quel giro |
| B2, L5 | sì: dice "periodo della macchina", e per l'altro scrive quanto cresce |
| B3, nomi dei file | sì per i due calendari della stessa divisione; restano B2 e la nota qui sopra |

## Il resto del piano, riletto da capo
- **Regola 2 e L2:** 485 circuiti, 0 valori sbagliati, 476 calendari diversi, 34 con un rimedio dei registri e X > 0. La prova si può fare come è scritta e nessuno dei due conti è zero.
- **Regola 8, "passi al più il periodo":** con più lotti per coppia non ferma programmi buoni. 0 su 1.042 (173 con più di un lotto per coppia); il caso più stretto usa il 54 % del periodo. Era il punto che il giro 2 non aveva provato.
- **Conti:** righe 156,5 e 234,8 cicli, lettura 105,4 e 167,6; X 1.543, 2.431, 1.378 e 2.288; 49 + 9 + 1 = 59 lotti su 64; −9,95 % da 6.269 a 5.645; giorni 3,5; L1 con 542 casi in `golden.txt`.
- **Soglie dell'1 %:** 5.699, 4.723, 5.130 e 4.155. I valori già trovati (5.645, 4.679, 5.050 e 4.084) ci stanno.
- **Tempi della misura:** 24 candidati per chip e quattro X danno circa 6 + 11 minuti con una divisione in due passi per seme: sotto la mezz'ora.
- **§1 e §7:** `fai_unisci`, `_raccolta`, `controlla_misure`, `posti_memoria` e `MEM_MASK = '1` ci sono, dove il piano dice.

## Uscite della skill
**Step 0, portata.** 4 file nuovi, 3 cambiati, 2 strumenti: 9, sopra la soglia di 8, già accettata nei giri prima. Togliere `--delivery` ha tolto un'opzione e una formula. Niente altro da togliere senza perdere il controllo a parte.

**Due forme.** (a) calendario per FPGA, poi i tagli: scelta. (b) lotti dentro il calendario: senza scadenze non serve. Bandiere rosse: nessuna; i periodi si contano in due posti (`batches.py` e `check_batches.py`) apposta, e il secondo ferma se non tornano.

```
divisione ─┬► coda L + X ─────┐
           └► coda L (oggi) ──┴► tagli, 1 linea ─► arrivo ─► periodo ─► scelta per FPGA ─► (--sposta) ─┐
             strada di oggi, scelta e --sposta con X = 0 ──────────────────────────────────────────────┴► la più corta ─► .fnxp + .batches.json ─► check_batches
```

**Copertura delle prove**
```
X = 0 uguale a oggi ............ L1 ★★★ (elenco: B2)   coda X, valori giusti ....... L2 ★★★
lotti = scambi ................. L3 ★★★                tagli, linea unica .......... L4 ★★★
mai peggio di oggi, --sposta ... L5 ★★★                raccolta, code, righe ....... L6 ★★
chi parte appena può ........... L7 ★★★                guasti e mutanti ............ L8 ★★★
via disco con X e --sposta ..... L2 ★★                 X = 0 con costo > 0 ......... [GAP] B1
COPERTURA: 9/10 percorsi
```

**Modi di rompersi**
| Percorso | Guasto realistico | Prova / errore | Si vede? |
| --- | --- | --- | --- |
| scelta | candidato sbagliato | L5, periodi rifatti nel §2.8 | sì |
| candidati su disco | file coperto | `ferma_se_sbagliato`, §2.8 | sì, si ferma |
| lotti | parola mancante o doppia | L3, §2.8 | sì, si ferma |
| tagli | fine non minima | L4 | sì |

Nessun guasto grave e muto: il `.fnxp` resta in v2 e lo scambio resta a fine Vcycle.

**Prestazioni:** 3-8 s per calendario, tagli sotto il secondo. Nessun rilievo.

**Cosa esiste già:** `lista.cpp`, `_raccolta`, `controlla_misure`, `xrcv.py`, `periodo_fasi` di `quota-scambio/scambio.py`. **Fuori portata:** `XRCV`, scadenze, formato v4, V = 2, trasporto vero, consegna a motore fermo come opzione.

**Lavoro in parallelo:** `batches.py` con le sue prove, e `tempi` / `registri4` / `compila4`, insieme; poi controllo, poi misura. Il §7 è indipendente.

**Compiti:** T1 (P3) una frase alla r. 27 per X = 0 con costo, B1. T2 (P3) nome dei candidati con X = 0 e strada nel nome dello "spostato", B2 e nota.

REALITY: premise-table pass unverified=1 (secondo revisore dei numeri dei lotti) docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:40
REALITY: already-done pass niente è già fatto oltre a quello del §1 docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:14
REALITY: surface-check pass campi e limiti citati esistono lab/rtl-fpga/core-v4/modello/carica4.py:26
REALITY: binding-decisions pass O8 rispettata, XRCV fuori docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:7
REALITY: numbers pass rifatti lotti, soglie, righe e strada B docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:82
REALITY: deferred-asks pass nessuna richiesta collegata docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:7
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md:1

**Riassunto:** portata accettata; architettura 1 rilievo basso (B1); qualità 0; prove 1 basso (B2); prestazioni 0; 0 modi di rompersi gravi e muti. Scelte aperte: nessuna.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
| --- | --- | --- | --- | --- | --- |
| CEO Review | `/plan-ceo-review` | portata e strategia | 0 | — | — |
| Eng Review | `/plan-eng-review` | architettura e prove | 4 | PULITO | 0 critici, 0 alti, 0 medi, 2 bassi |
| Design Review | `/plan-design-review` | interfaccia | 0 | — | — |
| DX Review | `/plan-devex-review` | uso da sviluppatore | 0 | — | — |

- **OUTSIDE COVERAGE:** non eseguita qui, su richiesta: il revisore esterno è un altro lavoro.
- **VERDICT:** ENG CLEARED: per questa revisione il codice può partire; i due bassi si correggono con due frasi.

NO UNRESOLVED DECISIONS
