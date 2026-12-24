# Revisore esterno, giro 2: `PIANO-lotti-invii.md` (24/12/2026)

**Esito: NON PULITO.** Critici 0 / alti 0 / medi 3 / bassi 4.

Chi segue il piano ottiene un compilatore giusto: nelle regole non ho trovato niente che faccia uscire un programma sbagliato o che violi l'ISA v4. I tre medi sono
due prove che, scritte così, bocciano un compilatore giusto (L1 e L5) e un costo per riga troppo alto che sposta la scelta di K.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con programmi miei (`/tmp/rv-l2es`) sui pezzi veri di `/tmp/v4`:**
- la regola 2 sul Rocket: FPGA 3, seme 3, X 2.666: periodo 5.645 (con il calendario di oggi 6.262); FPGA 0 con il calendario di oggi 6.269. Con X 1.700: 4.679 (il paragone è 4.677). Nessun rimedio dei registri parte nei casi provati;
- tutte e 8 le FPGA, un seme ognuna, un lotto per coppia e costo 0: 5.645 insieme e 5.060,5 se ognuna parte appena può (il paragone è 5.643 e 5.080);
- i limiti del core v4 sui lotti veri, chiamando `_raccolta` di `carica4.py` da fuori: FPGA 3 del Rocket al più 2.139 passi su 4.096, coda al più 85 su 512, 127 righe; lr10 (FPGA 2, 5 e 6) al più 500 passi, coda 60, 44 righe. Con 2 copie siamo lontani da 1.024;
- i conti di X, `D`, 49 + 9 + 1 lotti, righe e testate; le frasi del §7 su `SENZA_MEM`, `MEM_MASK` e `controlla_misure`; la formula contro ISA §5.4 (s + L + X) e i nomi contro §8;
- 434 circuiti a caso (F 2-4) compilati con le regole 2-4, un lotto per coppia: mai più passi di raccolta dei cicli del periodo.

**NON verificato:** i tre semi di tutte le FPGA e tutto lr10 (è la misura del §5); la riga con D diverso da 0; il trasporto vero (serve AWS); F 5-8 nei circuiti a caso; i 0,5 g rimasti di O8. Non ho aperto le altre revisioni; una ricerca larga di "8.960" in `docs/` mi ha però mostrato qualche riga di file sotto `gstack/`, fra cui la riga 40 di
`21-plan-eng-review-lotti.md` (dice che quei byte non sono di una coppia e che il costo per parola va ricavato). M2 viene da `conti_d4.py` e `A2-k96-a-a0.txt`, letti da me.

## Rilievi

### M1 (MEDIO). L1 non può passare: le 542 impronte guardano anche i file scritti e il rapporto
La regola 1 dice che con X = 0 il file dei lotti c'è ("descrive il programma di oggi") e la regola 7 mette X e i periodi nell'uscita. Ma `golden.py`, `command_line`, mette nell'impronta **tutti** i file della
cartella e il rapporto, che contiene `vars(o)` (`compila4.py`, `'opzioni': vars(o)`).

Prova (`gold.py`, 7 casi: `command 0, 1, 2, 3, 5` e due `edge` con più FPGA):

| Codice | Impronta del programma | Impronta del resto (riga di comando) |
| --- | --- | --- |
| di oggi | 7 su 7 uguali | 7 su 7 uguali |
| più un file `NOME.batches.json` | 7 su 7 uguali | **0 su 7** |
| più il solo campo `X = 0` nelle opzioni | 7 su 7 uguali | **0 su 7** |

Chi segue il piano o non passa L1, o riscrive le impronte con `--write`, e allora L1 non prova più niente.
**Correzione:** L1 in due pezzi. (a) L'impronta del **programma** (la prima parte di ogni coppia) uguale in tutti i 542 casi. (b) L'impronta del resto uguale dopo aver tolto un elenco scritto di cose nuove
(il file `.batches.json`, le opzioni nuove, i campi nuovi di rapporto e candidati). Solo dopo si fissano le impronte nuove, e nel commit si scrive l'elenco.

### M2 (MEDIO). "I dati occupano la linea 262-403 cicli" non è vero: lì dentro c'è anche la lettura di chi riceve
`conti_d4.py`, `RIGHE`: 1,05 µs = 8.960 B / 14,31 **+ 5.312 B / 12,60**. Il primo pezzo è la scrittura della FPGA che manda di più, il secondo la lettura di una FPGA che **riceve** (`a2-otto/A2-k96-a-a0.txt`: "scrittore più carico
8960 B; lettore fra 5312 … e 5632 B"). La linea di chi manda è occupata 157 cicli (caso leggero) e 235 (pesante). Il piano mette tutti e due i pezzi sulla linea di chi manda, quindi il costo per riga è 1,7 volte
quello vero (3,01 contro 1,76 cicli, pesante, su 134 righe con le testate).

Prova (`due.py`, 8 FPGA, X senza dati 2.263, caso pesante; "separate" = ognuna scrive in fila sulla sua linea e chi riceve legge in fila i lotti già scritti per intero, 1,91 cicli per riga = 168 / 88):

| K | Periodo col conto del piano | Periodo con scrittura e lettura separate |
| --- | --- | --- |
| 1 | 5.645 | 5.513 |
| 2 | 5.347 | 5.313 |
| 3 | 5.284 | 5.270 |
| 6 | 5.284 | 5.270 |

Con la regola dell'1 %, il conto del piano sceglie K = 3 (5.347 supera 5.337), quello separato K = 2 (5.313 sta sotto 5.323). Non è un alto: il margine è di 10 cicli, le velocità sono STIMATE, e K = 3 non è mai
peggiore di 2 in nessuno dei due conti.
**Correzione:** costo per riga = sola scrittura (157 e 235 cicli diviso le righe con le testate), X senza i dati = X meno la sola scrittura (1.543 e 2.431): la lettura resta dentro X, prudente. Lo stesso per lr10. Correggere la
frase in §2.5 ("262-403" diventa "157-235"). Se si vuole la lettura a parte, serve un secondo costo per chi riceve.

### M3 (MEDIO). L5 "mai più lungo" è falsa con `--sposta`, e boccia un compilatore giusto
Senza spostamento L5 vale per costruzione, perché il calendario di oggi è un candidato. Con lo spostamento no: il programma con X = 0 sposta alberi guardando il VCPL, quello con X guardando il periodo, e partono da candidati diversi.

Prova (`l5.py`, circuiti di `prove.caso`, regole 2-4, X a caso fra 1 e il VCPL): su 434 circuiti uno è più lungo: **seme 173, X 42: 126 cicli contro 125**, con `--sposta`. Succede sia rifacendo i tempi dello
spostamento con la coda di X, sia con quella del candidato scelto (490 circuiti, lo stesso caso).
**Correzione:** L5 si chiede prima dello spostamento, più "lo spostamento non allunga mai il periodo". Oppure anche il programma di oggi già spostato diventa un candidato.

### B1 (BASSO). L7 "uguale" non può esserlo sempre
La media di un giro di 3 FPGA può non essere intera. Tre FPGA in cerchio con archi 100, 100, 101: periodo 100,3333, tempo di 200 Vcycle diviso 200 = 100,335 (`l7.py`).
**Correzione:** dopo un tratto iniziale, confrontare la crescita su 840 Vcycle (multiplo di 1-8), con numeri interi o frazioni. Scrivere anche che l'arco p → q usa l'ultimo lotto **di quella coppia**, non quello di tutta la FPGA.

### B2 (BASSO). Spostamento di alberi: due cose da scrivere
- `sposta.py` decide i suoi passi su `info['vcpl']` e il piano non lo cambia (§3 non lo nomina). Va scritto che `prova` gli passa il periodo al posto del VCPL: se no cerca un'altra cosa, e la porta finale butta il risultato.
- Se il candidato scelto è quello di oggi, non è scritto con quale coda si rifanno i tempi. Proposta: la stessa del candidato.

### B3 (BASSO). "Regola scritta prima": il risultato si conosce già
Il 5 % sul Rocket è scritto accanto a 5.645, misurato dal revisore del giro 1 (§0 e §5: 5.645 contro 5.643). Con i pezzi di oggi si sa già che passa. Resta utile come controllo che il codice rifaccia quel numero, ma non è una
soglia alla cieca. **Correzione:** dirlo, e stringerla: per esempio al più 5.645 con le FPGA insieme sul caso pesante, che un seme dà già.

### B4 (BASSO). Le righe del costo non sono quelle di `RIGHE`
8.960 B sono 140 righe di dati senza testate, con le parole che nessuno legge. Il programma di oggi ne manda 127 più 7 testate (`righe.py`). Il piano dice solo "le righe con un lotto per coppia": diviso 127, 134 o 140 il costo
pesante va da 3,17 a 2,88. **Correzione:** scrivere quale, 134 (con le testate, le stesse che la regola 5 conta).

## Numeri del piano rifatti, giusti
| Frase | Rifatto |
| --- | --- |
| "da 6.269 a circa 5.645 (−10 %)" | 6.269 e 5.645, −9,95 % |
| FPGA 7, X 300: 3.535 contro 3.386 | 3.535 e 3.386 (seme 3) |
| X di lr10 1.378 e 2.288; Rocket senza i dati 1.438 e 2.263 | uguali, con la riserva di M2 |
| con 2-3 lotti restano scoperti 29-112 cicli | 27-111 sulla FPGA 3, stesso conto del piano |
| rifare un candidato: 3-4 s sul Rocket | 3-4 s |
