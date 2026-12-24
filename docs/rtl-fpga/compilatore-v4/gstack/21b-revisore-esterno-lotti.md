# Revisore esterno: piano "lotti e ordine degli invii" (`PIANO-lotti-invii.md`), 24/12/2026

**Esito: NON PULITO.** Critici 0 / alti 2 / medi 3 / bassi 4.

Il compilatore che esce dal piano è giusto (nessuna strada trovata verso un programma sbagliato). Sono sbagliate due parti della misura del §5: quella di lr10 e quella "6 lotti contro 1".

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, leggendo:** il piano; `ISA-v4.md`; `PROGETTO-core-v4.md` §2.1-2.4; `SCAMBIO.md`; `quota-scambio/RISULTATI.md` e il suo codice; `conti_d4.py`, `lr10_vero.py`, `carica4.py`; il codice della prima parte (`tempi`, `registri4`, `compila4`,
  `documento`, parte di `fronte`, `controlla4` e `prove`).
- **Verificato, eseguendo** (programmini in `/tmp/rv-l1es`, che non restano; dati veri della prima parte in `/tmp/v4/p7` e `/tmp/v4/p8`):
  - la regola 2 del §2 sul Rocket a 64 core, 8 FPGA, con le divisioni scelte nella prima parte (N 4): **con X 2.666 il periodo è 5.645, con X 1.700 è 4.679**, contro 5.643 e 4.677 del §5. Li decide la FPGA 3. Nessun core esce dai limiti dei registri (rete al più 203 su 256). La regola scritta prima passerà;
  - con X = 0 escono VCPL e ultimo `XSEND` uguali al rapporto della prima parte, su tutte le FPGA provate (8 del Rocket, 3 di lr10);
  - raccolta con le voci in ordine di emissione: Rocket FPGA 3 1.882-1.936 passi, coda al più 100; lr10 (FPGA 2, 5, 6) al più 766 passi, coda al più 60: dentro i limiti del §2.8;
  - 927 programmi a caso con F 2-4 e X = 0: il controllo nuovo dei passi e delle code non ne rifiuta nessuno, quindi non rompe "tutto uguale a oggi";
  - le impronte fissate sono 542; `SENZA_MEM` e `MEM_MASK` ci sono, come dice il §7.
- **NON verificato:** il periodo "se ognuna parte appena può" l'ho solo stimato sul giro fra le FPGA 3 e 6 ((5.645 + 4.476) / 2 = 5.060, vicino a 5.080); lr10 su 3 FPGA su 8; i 3 semi (ho usato solo la divisione scelta); il trasporto vero; i rapporti sotto `gstack/`, che non ho letto, quindi nemmeno le frasi del piano che citano solo quelli.

## Alti

### A1. L'X di lr10 è quello vecchio, stimato dal Rocket: 2,6-3,6 volte troppo alto
**Dove:** §5, "per lr10 trasporto 5,99 e 11,25 µs [...] più lo scambio dentro la macchina di `conti_d4.py`".

**Prova:**
- `conti_d4.py` r. 18: `TX_LR10 = (5.99, 11.25)` sono i byte del Rocket × 3,32. Il documento di quei conti, `CONFRONTO-D4-stime.md`, dice in cima: "SUPERATA [...] lr10 vero scambia molto meno [...] **Non usare i numeri di lr10**".
- lr10 vero, quello che il §5 compila (senza stato morto), manda **3.239** parole. Il Rocket ne manda 17.216 (`p8-lr10.rapporto.json` e `p7-c64-n4.rapporto.json`, campo `lette`): 5 volte di meno, non 3,32 volte di più.
- I numeri giusti ci sono: trasporto **2,74 e 6,38 µs** (`lr10-fnxir/RISULTATI-LR10.md` §4, `otto-senza-morti-k320-coppie.txt`) e scambio dentro la macchina al più **693** cicli (`lr10_vero.py`, `TX` e `DENTRO`).

| | Come dice il piano | Con i numeri di lr10 vero |
| --- | --- | --- |
| X leggero / pesante | circa 4.550-5.000 / 5.870-6.310 | 1.378 / 2.288 |
| Periodo della FPGA 6 (VCPL di oggi 2.556), MISURATO con la regola 2 | 5.732 (X 4.550) / 7.482 (X 6.300) | **2.571 / 3.470** |

Il piano direbbe che su lr10 lo scambio più che raddoppia il periodo. Con i numeri giusti, sulle tre FPGA provate (2, 5, 6), col trasporto leggero si nasconde quasi tutto (2.571 contro 2.556) e col pesante costa circa il 36 %. Cambia la conclusione sul chip dell'obiettivo.

**Correzione:** X di lr10 = 685 + 693 = 1.378 e 1.595 + 693 = 2.288, con fonte `lr10_vero.py` e `RISULTATI-LR10.md` §4.

### A2. La linea è una per FPGA, non una per coppia: "6 lotti contro 1" esce quasi zero anche se non lo è
**Dove:** §2 regola 5 ("Le parole di una coppia [...] quando la linea ha finito quello prima") e §5 ("Poi 6 lotti contro 1").

**Prova:**
- Il costo viene da `RIGHE`: 8.960 B a 14,31 GB/s. Quegli 8.960 B sono **tutto quello che una FPGA manda alle altre 7**: "Scrittore più carico (FPGA 3)" in `RISULTATI-A2.md` §2, e "scrittore più carico = la riga più pesante" in `fase3a/conto/otto.py`. Anche `SCAMBIO.md` §5 ha un solo bus AXI per FPGA, e i lotti passano uno dietro l'altro.
- Con la formula del piano ogni coppia ha una linea sua, e i 7 lotti partono insieme gratis. Rocket, FPGA 3 (quella che decide il periodo), 4.012 parole mandate, calendario con X 2.666, ultimo `XSEND` a 2.965:

| Costo per parola | Regola del piano: fine con 1 lotto | Guadagno al più | Linea unica: fine con 1 lotto | Linea unica, 6 lotti per coppia | Guadagno |
| --- | --- | --- | --- | --- | --- |
| 0,0586 cicli (1,05 µs / 4.480 parole) | 3.000 | **35** | 3.200 | 2.966 | **235** |
| 0,0898 cicli (1,61 µs / 4.480 parole) | 3.019 | **54** | 3.325 | 2.966 | **360** |

La misura direbbe "i lotti tolgono al più l'1 %"; il conto giusto dice 4-6 %. Contraddice anche il piano stesso, che nella stessa regola parla di 260-400 cicli. Con costo 0 (la regola del 5 %) non cambia niente.

**Correzione:** una sola linea per FPGA che manda: i lotti di **tutte** le coppie in fila, in ordine di quando sono pronti, `fine = max(fine del lotto prima sulla linea, ultimo XSEND) + costo · parole`. I tagli si scelgono su quella fila. Serve una regola per l'ordine fra
destinatari diversi pronti insieme. L4 confronta con tutti i tagli su almeno due destinatari. Conviene contare righe da 64 B più una di testata per lotto (`SCAMBIO.md` §2), non parole sciolte.

## Medi

### M1. Con il costo per parola diverso da 0, il tempo dei dati si conta due volte
**Dove:** §2 regola 5 (`fine + L + X`) insieme al §5, che nel confronto a 6 lotti non cambia X.
**Prova:** X 2.666 = 7,51 µs × 250 (1.878) + 788, e `conti_d4.py` r. 30 dice che `RIGHE` sono "µs di TX_64 che sono dati": 262-402 cicli stanno già dentro X. Con X fermo a 2.666 il periodo della FPGA 3 non può mai scendere sotto 2.965 + 14 + 2.666 = 5.645, che è già il periodo con un lotto solo: il guadagno dei lotti non si può vedere nel numero assoluto.
In più `conti_d4.py` non ha un costo per parola: va ricavato (tempo / 4.480 parole) e non è un numero intero.
**Correzione:** con costo > 0, X senza i dati (2.666 − 402 e 1.700 − 262); scrivere nel §5 il costo per parola con il suo conto, e che `--word-cost` accetta decimali.

### M2. L5 passa sempre e non vede il caso in cui X peggiora il periodo
**Dove:** §4 L5, "Il periodo non peggiora", e §2 regola 4.
**Prova:** L5 confronta due scelte fra gli **stessi** candidati: il minimo del periodo è sempre ≤ del periodo di un altro candidato, per definizione. Contro il calendario di oggi invece può peggiorare (MISURATO, Rocket, X = 300, stessa divisione):

| FPGA | Calendario di oggi: max(VCPL, ultimo + 14 + 300) | Con la regola 2 |
| --- | --- | --- |
| 2 | max(3.382, 3.297) = **3.382** | 3.443 |
| 7 | max(3.386, 3.261) = **3.386** | 3.535 (+4,4 %) |

Anche con X 1.700 la coda piena non è sempre la migliore: sulla FPGA 0 dà 3.725, mentre il calendario fatto con coda 14 + 500 dà max(3.507, 1.690 + 1.714) = 3.507. Sulla macchina di oggi non si vede, perché decide la FPGA 3.
**Correzione:** fra i candidati, per ogni divisione, anche il calendario di oggi (coda L) e una o due code in mezzo: sono circa 1-3 secondi per FPGA. L5 confronta con il periodo del programma compilato con X = 0.

### M3. K fino a 9 non sta nel core v4 quando ci sono fermata e uscite
**Dove:** §2 regola 5, "al più 9, perché 7 coppie × 9 = 63 stanno nei 64 lotti per verso".
**Prova:** nei 64 `carica4.py` conta **tutti** i lotti in partenza (`self.partenze`, controllo `NLOT`). La fermata va "a ogni FPGA, anche la sua, e all'host" (ISA §5.1): 9 lotti dalla FPGA che la calcola, più almeno 1 di uscite. K 9: 63 + 10 = 73. K 8: 56 + 10 = 66. K 7: 49 + 10 = 59, sta. Il caricatore rifiuta, quindi non è silenzioso, e il 6 di serie va bene (52).
**Correzione:** tetto 7, oppure 9 solo senza fermata e senza uscite; il controllo del §2.8 lascia 10 posti.

## Bassi
- **B1. La divisione fra i core non va rifatta (§5, "si rifanno solo divisione, tempi e registri").** Non dipende da X: `dividi4.dividi` riceve parole, toro, N e seme. Con le divisioni salvate (`cand-*.pkl`) le 8 FPGA del Rocket con due X si rifanno in circa un minuto con 1 processo (MISURATO, un seme), e una FPGA di lr10 in 10-20 secondi, invece di 10 e 68 minuti.
  Oggi quei file stanno solo in `/tmp/v4`. *Correzione:* partire dalle divisioni salvate e, se si vuole, provare più X.
- **B2. Il calcolo dei tagli di `raggruppa` non basta con costo e cicli in cui serve.** Tiene un solo valore per pezzo già tagliato, ma qui ne servono due (fine della linea e ritardo peggiore). Controesempio: parole (emissione, serve) = (0, 5) (3, 12) (8, 11) (10, 1), K 3, costo 2: così esce 13, il migliore è 11 (tagli 2 + 1 + 1). 41 casi su 5.000 a caso.
  L4 lo prende, ma il §1 dice che "l'algoritmo si riscrive". *Correzione:* scrivere che si tengono tutte le coppie (fine, ritardo) non battute.
- **B3. L2 con X da 0 a 3.000 prova quasi sempre lo stesso calendario.** I circuiti a caso hanno VCPL mediano 87, massimo 695 (927 misurati): quando X è molto più lungo del calcolo gli `XSEND` sono già tutti i più urgenti e X non cambia più l'ordine (sul Rocket 1.700 e 2.666 danno gli stessi VCPL e ultimo `XSEND` su 8 FPGA su 8).
  *Correzione:* metà dei casi con X fra 0 e il VCPL del circuito.
- **B4. X = 0 nel file dei lotti non è un valore dell'ISA v4** (§5.4: "X ≥ 1 cicli"). *Correzione:* una riga che lo dice: con X 0 il file descrive il programma di oggi, non uno v4.
