# Risultati: quanto spesso i moduli spenti si svegliano (17/12/2026)

Piano: `PIANO-RISVEGLIO.md` (sì di Mirko, 17/12 09:19 UTC; 5 giri di revisione). Costo 0 €. Codice:
`lab/rtl-fpga/idee-fable/risveglio.py`, `genera_risveglio.sh`, `casi/risveglio/` (programmi), `test_risveglio.py`;
uscite `risultati/risveglio.json` e `risultati/risveglio-corsa.txt`; base con lo stesso compilatore
`base_stesso_compilatore.py` → `risultati/risveglio-base.json` e `risultati/risveglio-base-corsa.txt`. Numeri MISURATI con l'interprete e il
compilatore, salvo dove scritto.

## Cosa ha verificato / cosa NON ha verificato

- Verificato: 9 carichi nuovi (C0-C8), tutti dalla RAM, ognuno finito con il valore di controllo e il segno della
  sua funzione uguali a quelli rifatti in Python; quali istanze di S (le 101 di A ∩ B) si svegliano e quando; S'
  (S senza le istanze svegliate da C0-C7) uguale all'originale su A, B, C0-C7 e sul carico tenuto fuori C8;
  istruzioni e VCPL di S' a k = 9-16 e guadagno con gli stessi core, contro l'intero e S ricompilati con lo
  stesso compilatore di S' (quello di oggi, con le catene di mux trasformate in alberi, commit `ea5d8d5`), sia
  con una copia per programma (M1, k = 9-32) sia con due (M2, k = 16-40), come `due_rocket.py`.
- Verificato il metodo: il `.fnx` di ogni carico si fa cambiando la ROM nel `.fnx` di A; la ROM di B messa così dà
  esattamente `B.fnx` (fatto con l'elaborazione vera).
- NON verificato: una suite di test vera (per esempio i test ISA di RISC-V); il costo dei punti salvati e del passaggio
  da 11 a 14 core di una copia; la FPGA vera. C8 è della stessa famiglia di C7 (molti dati), quindi prova poco su
  funzioni nuove.

## In breve

**Il guadagno resta, ma più piccolo: 1,095 invece di 1,19 con 266 core per FPGA (1,099 invece di 1,19 con i core
liberi), tutti e due con il compilatore di oggi.** Ogni programma che gira dalla RAM, come uno vero,
sveglia subito 6 moduli di S, appena salta in RAM (1-14% del programma). Con il ritorno all'intero a ogni risveglio
il guadagno sparisce (0,85-0,99). Togliendo da S le 16 istanze che si svegliano (S' = 85 istanze) non serve mai
tornare indietro sui 11 carichi provati, compreso quello tenuto fuori, e il guadagno con gli stessi core è **1,095**
con 266 core per FPGA (1,099 con i core liberi). Per la regola del piano è "piccolo" (1,06-1,15).

È un risultato vicino alla soglia, e la strada per arrivarci è togliere istruzioni. Per 1,15 con 266 core S' deve
scendere da 41.323 a circa 39.400 istruzioni (circa 1.960 in meno, 5%), con la qualità di divisione di oggi (k × VCPL
diviso istruzioni = 1,04 a k = 11): a k = 11 ci stanno 24 copie, e contro l'intero (migliore con due copie per
programma a k = 24: 22 copie con VCPL 3.923) serve VCPL ≤ 3.721 (`risveglio-base.json`, `soglia_1_15`). Il tetto:
le 16 istanze tolte valgono 3.245 istruzioni a k = 11 (S' 41.323 meno S 38.078), quindi bisogna recuperarne circa
il 60%. Stare in 10 core da solo non basta: S' ha
almeno 41.323 istruzioni a ogni k provato (11-16), più di 10 × 4.096 = 40.960.

## Chi si sveglia (MISURATO, K_S = 89)

K_S = 89: dopo questo ciclo, in A e in B nessuna porta messa a costante cambia (prima il PMP della dcache si
assesta). A e B restano uguali all'originale da K_S.

| istanze di S | carichi che le svegliano | primo ciclo |
|---|---|---|
| `frontend/tlb/pma`, `buffer/nodeIn_b_q`, `buffer/nodeOut_c_q`, `dcache/tlb_pmp`, `mbus/.../Queue8_BundleMap_2`, `Queue8_BundleMap_18` | tutti (C0-C8): codice dalla RAM | 1.578-2.569 (al salto in RAM) |
| `fpuOpt/fpmu` | C1 (conversioni float ↔ double) | 1.971 |
| `clint_domain/intsource` | C2 (timer) | 2.088 |
| 4 code della porta MMIO (`axi4buf` r e ar, `qs_queue_3`, `Queue1_BundleMap_1`) | C2, C3, C5 (letture dall'MMIO) | 1.957-6.233 |
| `ptw` | C3 (memoria virtuale) | 6.002 |
| `cbus/wrapped_error_device` | C5 (lettura da 0x3000) | 1.949 |
| `mbus/.../Queue8_BundleMap_16` | C3, C7, C8 (più dati o più accessi) | 3.006-21.951 |
| `coh_wrapper/broadcast_1/TLBroadcastTracker_1` | C7 (dati oltre la cache) | 2.172 |

- C4 (PMP bloccato) non sveglia niente di nuovo: le porte del PMP della dcache sono già sveglie dal salto in RAM.
- C5: la lettura dal dispositivo d'errore torna senza eccezione in questo Rocket (MISURATO: segno 0x50, non 0x55).
- C8, tenuto fuori, sveglia solo istanze già svegliate da C0-C7.
- In ogni carico il knock-out con S diverge un ciclo dopo il primo risveglio (controllo incrociato giusto).

## Guadagno

**(a) S intero con ritorno all'intero** (core × cicli per copia, compilatore di oggi, al migliore con 266
core: intero 12 × 3.923 (M2, 24 core per due copie), S 12 × 3.294 (M1); punti salvati ogni P cicli, ritardo D): sempre sotto 1, perché il risveglio arriva al salto in RAM.

| carichi | t / N | P = 1.000, D = 0 | P = 10.000, D = 1.000 |
|---|---|---|---|
| C0-C5 (13.584-18.630 cicli) | 0,12-0,14 | 0,947-0,968 | 0,855-0,859 |
| C6, C7 (148.000-205.000) | 0,01 | 0,995-0,997 | 0,985-0,987 |
| C8 (76.072) | 0,03 | 0,991 | 0,965 |

Caso peggiore, risveglio a K_S: 1,0 con D = 0 (tutto intero) e 0,931-0,995 con D = 1.000 (`risveglio-base.json`). Con la base vecchia
(`risveglio.json`, intero 14 × 3.385 e S 11 × 3.619) i numeri differiscono al più di 0,001.

**(b) S' senza le 16 istanze, senza ritorni** (MISURATO, compilatore a k fisso, tutto con lo stesso compilatore in
`risveglio-base.json`; S' M1 ricompilato lì dà gli stessi VCPL di `risveglio.json`). VCPL con una copia per programma
(M1) e, nella colonna M2, il migliore con due copie con 266 core; il guadagno prende il migliore fra M1 e M2 di ognuno:

| | k = 11 | 12 | 13 | 14 | 16 | M2 | guadagno, C libero | C = 266 |
|---|---|---|---|---|---|---|---|---|
| intero | non sta | 3.954 | 3.649 | 4.095 | 3.052 | k = 24: 3.923 (migliore) | 1 | 1 |
| S (101 istanze, solo A e B) | 3.613 | 3.294 | 3.202 | 3.060 | 3.142 | k = 22: 3.633 | 1,191 | 1,191 |
| S' con gli ingressi per l'host (decide) | 3.907 | 3.770 | 3.311 | 3.355 | 3.033 | k = 24: 3.591 | **1,099** | **1,095** |

Migliori: intero M2 k = 24 (con e senza limite di core); S M1 k = 12; S' M2 k = 23 (VCPL 3.725) con C libero, M1 k = 11 con 266
core. Gli altri k (M1 fino a 32, M2 da 16 a 40) sono in `risveglio-base.json`. S' senza gli ingressi per l'host
(solo M1, da `risveglio.json`: 4.011, 3.773, 3.299, 3.642, 3.246) non è stato ricompilato con M2: non decide.

A k = 9 e 10 S' non sta (fino a 4.763 e 4.248 parole in un core contro 4.096). L'intero non sta fino a k = 11 compreso; S sta da k = 10.

Prima delle correzioni il confronto usava l'intero di `test3-due-rocket.json` (16/12, compilatore di prima di
`ea5d8d5`; revisore esterno giro 3) e poi solo M1 (giro 4). Il cammino critico mostra il cambio di compilatore:
1.666 per l'intero di allora, circa 1.150-1.190 per quelli M1 compilati oggi a k ≤ 16
(fino a 1.268 a k più alti).

## Verdetto

Con la regola del piano: **piccolo (1,095)**, senza ritorni, provato anche sul carico tenuto fuori. Il guadagno di
1,18 del test precedente (1,19 con il compilatore di oggi) era gonfiato da A e B, che girano dalla ROM. L'idea non si chiude: il knock-out funziona e
non sbaglia mai (11 carichi uguali all'originale), ma per arrivare a 1,15 serve di più.

Come arrivare a 1,15 (proposte, STIMATE):
1. **Knock-out più fine:** S' toglie le istanze intere che si svegliano (per esempio tutto `ptw` per C3, tutte le
   code della porta MMIO). Spegnere le parti di quelle istanze che restano ferme può recuperare istruzioni; da
   misurare (circa 3 ore, 0 €). Soglia di riuscita: circa 1.960 istruzioni in meno (S' sotto circa 39.400), cioè
circa il 60% delle 3.245 istruzioni delle istanze tolte. È difficile: alcune di quelle istanze restano sveglie
quasi tutto il carico (per esempio `pma`, 12.007 cicli su 13.584 in C0).
2. **Solo dopo la 1:** se mancano poche centinaia di istruzioni, una divisione più attenta alla memoria per core
   aiuterebbe, ma tocca il compilatore (altra fase: serve il via di Mirco).

## Revisione

Piano: skill gstack `plan-eng-review` + voce esterna, 5 giri (giro 1: 1 ALTO, 3 MEDI, 3 BASSI; giro 2: 1 ALTO, 3 MEDI,
4 BASSI; giro 3: 1 ALTO, 2 MEDI, 1 BASSO; giro 4: 2 ALTI, 1 MEDIO, 4 BASSI; giro 5: PULITO, 1 MEDIO, 2 BASSI) e una
rilettura PULITA. I revisori hanno trovato due cose che cambiano il risultato (programmi con più dati della cache,
codice dalla RAM): sono diventate C7 e tutti i carichi dalla RAM.

Codice, giro 1: skill gstack `review` completa con tutti gli specialisti: 2 CRITICAL (il carico tenuto fuori poteva
risultare "regge" senza essere provato; non si guardava se C8 svegliava istanze rimaste in S'), 2 INFORMATIONAL
(controllo incrociato non fatto valere; caso peggiore sempre 1,0): corretti prima di calcolare S'. Giro 2: 1
INFORMATIONAL (le fermate nuove senza test): test aggiunti.

Risultati, revisore esterno giro 1: NON PULITO (1 ALTO: la proposta "far stare S' in 10 core" e la stima 1,13 non
reggevano, perché a k = 10 il totale delle istruzioni supera 10 × 4.096; 2 BASSI: caso peggiore mancante, confronto
1,095 contro 1,18 su basi diverse e k = 15 non scritto). Corretti. Giro 2: NON PULITO (1 ALTO: per 1,15 non bastano 429 istruzioni in meno, ne servono circa 2.000; 1 BASSO:
parole a k = 9). Corretti. Verificato dal revisore: il PMP bloccato di C4 è attivo davvero (registri alla fine del
carico). Giro 3: NON PULITO (1 ALTO: S' e l'intero compilati con due compilatori diversi; rifatto l'intero e S
con il compilatore di oggi, S' passa da 1,094 a 1,104 e la soglia da circa 2.000 a circa 1.650 istruzioni; 1 BASSO:
il numero 41.389 non stava in nessun file salvato, tolto e sostituito con il minimo salvato 41.323). Corretti. Giro 4:
NON PULITO (1 ALTO: la base non provava M2, due copie per programma, come
`due_rocket.py`; con M2 l'intero migliora, S' torna a 1,095 e la soglia a circa 1.960 istruzioni). Corretti
(M1 a k = 9-32 e M2 a k = 16-40 per intero, S e S'). Giro 5: PULITO (2 BASSI: colonna M2 con criteri misti; cammino critico solo per k ≤ 16). Corretti. Rilettura delle correzioni (revisore
nuovo): PULITO, 0 rilievi. In tutto 5 giri sui risultati più la rilettura. Lo script nuovo `base_stesso_compilatore.py`
è passato dai revisori esterni dei giri 4 e 5 (ricompilazioni di controllo uguali al file), non dalla skill `review`.
