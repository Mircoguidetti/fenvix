# Risultati: knock-out più fine (R2, decisione D2 di Mirco), 21/12/2026

Piano: `PIANO-KO-FINE.md` (sì di Mirco del 21/12, 11:51 e 11:52 UTC; 5 giri di revisione, l'ultimo PULITO). Costo
0 €, questa macchina (4 core). Codice: `lab/rtl-fpga/idee-fable/ko_fine.py`, `test_ko_fine.py`, `ko_fine_conto.sh`;
uscite in `lab/rtl-fpga/idee-fable/risultati/ko-fine/`. Numeri MISURATI con l'interprete e il compilatore di oggi
(HEAD del ramo `claude/agenti`), salvo dove scritto.

## Cosa ha verificato / cosa NON ha verificato

- Verificato: Rocket grande rifatto da zero con gli script del repo (`installa.sh`, `installa-rocket.sh`,
  `genera_fpu.sh`, `genera_risveglio.sh`, `converti.py --mappa-istanze`): `.fnx` e `.ist.json` uguali byte per byte
  con il convertitore del 17/12 (`559e3dca`) e con quello di oggi; l'intero M1 k = 12 ridà VCPL 3.954 e S' ridà
  **1,0954** con 266 core, come `risveglio-base.json`. Per ognuno degli 11 carichi (A, B, C0-C8) la traccia di
  27.240 valori fuori da S' (25.706 operazioni, 1.534 registri) da K_S = 89 alla fine. 13 varianti costruite e
  compilate (671 compilazioni: M1 da k = 5 a 32, M2 da k = 11 a 40, con i k più piccoli provati finché la variante non stava più) ; 11 di loro (tutte tranne l'intero e S' con la regola vecchia) confrontate con l'originale a ogni ciclo su tutti gli 11 carichi.
- NON verificato: il costo dei controlli sull'host (contati solo i bit per ciclo); la FPGA vera; carichi diversi da
  questi 11 (programmi piccoli scritti da noi, non una suite vera); un meccanismo di ritorno indietro quando una
  costante si rompe.

## In breve

**Il knock-out più fine funziona, ma alza il guadagno di poco e non arriva a 1,15: 1,119 con 266 core (MISURATO),
contro 1,105 di S' con la stessa pulizia (+1,3%).** Il 1,095 di oggi è con una pulizia diversa: contro quello il
salto è +2,2%, ma il 40% del salto viene solo dalla pulizia F2, non dal knock-out fine. La differenza fra le due
pulizie sullo stesso knock-out è dell'1,5% (1,103 contro 1,119): il passo avanti è dello stesso ordine del rumore
del compilatore. Rapporti in `lab/rtl-fpga/idee-fable/ko_fine_rapporti.py`.
Vale il numero con la pulizia F2, perché l'intero con la stessa pulizia è compilato e misurato (regola del piano);
la colonna F1 è per confronto. Con 266 core (MISURATO):

| Variante | Cosa mette a costante | Guadagno F2 (F1) | Bit per ciclo all'host | Lascia-uno-fuori |
| --- | --- | --- | --- | --- |
| S' (oggi) | 85 istanze intere | **1,105** (1,0954) | 1.235 | (metodo a istanza) |
| **F-provato** (quella che decide) | + valori fermi nelle 11 istanze di W svegliate da almeno 2 carichi | **1,119** (1,103) | 1.717 | 48 rotture (C3, C4) |
| F-tutto (tetto) | + valori fermi in tutte le 16 istanze di W | **1,146** (1,149) | 2.583 | rotture in 7 carichi su 11 |
| B1-provato (tetto) | + valori fermi in tutto il chip fuori da S', senza le 5 istanze | **1,939** (1,892) | 10.236 | rotture in 10 carichi su 11 |
| B1-tutto (tetto) | + valori fermi in tutto il chip fuori da S' | **2,047** (1,968) | 10.860 | rotture in 10 carichi su 11 |

Verdetto con la regola scritta prima (piano, "Regole di decisione"):
- **F-provato: piccolo, 1,119** (+1,3% su S' con la stessa pulizia; con F1 +0,7%). Il +1,3% è fra i due punti migliori
  (F-provato M1 k = 11 contro S'-F2 M1 k = 14); a pari k F-provato ha il VCPL più basso solo in 19 casi su 42 (con F1:
  20 su 42, `ko_fine_rapporti.py`). Quindi non c'è un vantaggio costante: il margine è piccolo e dipende dal k. È a circa il 3% dalla soglia: servirebbero circa
  1.100 istruzioni in meno su 40.725 (STIMATO, proporzione fra istruzioni e VCPL, `conto.json` `soglia_1_15`). In più
  ha 48 rotture nel lascia-uno-fuori. Era atteso: il piano diceva prima della misura che le sue 11 istanze valgono
  solo il 26-36% del costo di W.
- **F-tutto: 1,146, vicino alla soglia** (mancano circa 14 cicli di VCPL su 4.039, circa 130 istruzioni, STIMATO). Il
  knock-out a grana di segnale nelle 16 istanze recupera il 56% del guadagno che il risveglio aveva tolto ((1,149 −
  1,095) / (1,191 − 1,095), con F1). Ma è un **tetto**: le costanti delle 5 istanze svegliate da un solo carico si
  rompono sempre lasciando fuori quel carico (C1 `fpmu`, C2 `intsource`, C3 `ptw`, C5 `wrapped_error_device`, C7
  `TLBroadcastTracker_1`). Per F-tutto carichi nuovi non aggiungono costanti (una costante vale solo se è ferma in
  tutti i carichi): servono a provarle, non ad alzarlo.
- **B1: quasi 2× (1,89-2,05)**, ma è un tetto lontano dall'uso: ogni carico rompe qualcosa (B da solo rompe 1.610
  costanti imparate dagli altri 10), e l'host riceve 8,3-8,8 volte i bit di S' con F2 (fino a 9,1 con F1, `ko_fine_rapporti.py`). Dice una cosa vera: in questi
  programmi piccoli più di metà del Rocket grande non si muove mai dopo l'avvio.

## Come arrivare a 1,15 (proposte, con i numeri)

Con le costanti di queste 16 istanze il knock-out fine da solo probabilmente non ci arriva: il suo tetto di costanti
(F-tutto) dà 1,146 con F2 (MISURATO), e solo con F1 si avvicina a 2 cicli di VCPL. Ma il guadagno compilato non segue
fedelmente la logica tolta (F-tutto F2 ha meno istruzioni di F-tutto F1 e guadagna meno), quindi "non supera 1,15" è
STIMATO, non certo. Le strade controllate:
1. **K più alto di K_S.** Per F-provato non serve fino a K = 2.600, dopo il salto in RAM (MISURATO, `ko_fine_k.py`,
   `risultati/ko-fine/ko-k.json`): 360 costanti con K = 89 e 360 con K = 2.600, quindi la stessa variante e lo stesso
   1,119. Più avanti ne nascono poche: al massimo 373 con K = 4.000 e 463 con K = 8.000 (massimi su 8 carichi corti:
   con tutti i carichi possono solo calare), non compilate. Per F-tutto: 1.114, 1.211, 1.227, 1.402 (stessi K, stessi
   8 carichi). Costo: fino a K il chip gira intero. Con K = 8.000 e 1,15 dopo K, un carico corto come A (11.869 cicli)
   andrebbe a 1,044, uno lungo come C6, C7, C8 a 1,13-1,14 (STIMATO, `ko_fine_rapporti.py`). Non è chiusa per
   F-tutto e per K alti: è una misura da 1-1,5 h a 0 € (STIMATO), con un guadagno atteso piccolo.
2. **Carichi nuovi che svegliano una seconda volta le 5 istanze** (FPU con conversioni, timer, memoria virtuale,
   dispositivo d'errore, dati oltre la cache): un'istanza svegliata da 2 carichi entra in F-provato, che così può
   avvicinarsi a F-tutto (1,146 con F2), ma anche perdere costanti, perché un valore conta solo se è fermo in tutti i
   carichi (STIMATO: F-tutto è il massimo, non il punto d'arrivo). Serve soprattutto a provare le costanti. 0 €,
   circa 2-3 h di lavoro più 1 h di corsa (STIMATO).
3. **Divisione attenta alla memoria per core** (proposta 2 di `RISULTATI-RISVEGLIO.md`): la strada con più margine.
   Il compilatore oggi mette S' in 11 core con VCPL 3.889-3.907 e F-provato F2 con 3.819; fra due varianti con quasi
   le stesse istruzioni il VCPL cambia fino al 17% (intero e intero-F2 a M1 k = 14: istruzioni −0,4%, VCPL −17%,
   `compilati/`), quindi il 3% che manca può stare nella divisione. Tocca il compilatore: altra fase, serve il via di
   Mirco. Non stimata qui.
4. B1 non è una leva da usare così: con rotture in quasi tutti i carichi servirebbe un ritorno indietro. Per S il
   test del risveglio ha misurato che il ritorno all'intero brucia il guadagno (0,85-0,99, `RISULTATI-RISVEGLIO.md`
   r. 63-70), perché la rottura arriva al salto in RAM. Per B1 dipende da quando arriva la prima rottura, e non è
   misurato (le tracce salvano solo "cambia sì o no"): con B1 a 1,94 e la rottura a metà del carico resterebbe circa
   1,3, con la rottura al 10% circa 1,05 (STIMATO, revisore esterno giro 4). Lo scrivo come numero da ricordare, non
   come proposta.

La mia raccomandazione: R2 resta nella riserva delle leve con **1,119 (MISURATO, ±1,5% fra le due pulizie, con 48
rotture nel lascia-uno-fuori)**, non come leva sicura. Se servirà, prima le strade 1 e 2 (0 €, poche ore), poi la 3,
che chiede il via di Mirco.

## Dettagli (MISURATO)

**Operazioni senza `const`** (contate in `ko_fine.py` e, in modo indipendente, dal testo dei `.fnx` in
`ko_fine_conto.sh`: uguali): intero 29.399; S' 26.741; F-provato 26.137; F-tutto 25.124; B1-provato 13.990; B1-tutto
12.978 (con la pulizia F2: intero 29.329, S' 26.692, F-provato 26.088, F-tutto 25.074, B1-provato 13.579, B1-tutto
12.573). Costanti nuove: 360 (F-provato), 1.059 (F-tutto), 11.007 (B1-provato), 11.706 (B1-tutto).

**Guadagno con i core liberi:** S' 1,099; F-provato 1,119 (F2 1,123); F-tutto 1,149 (F2 1,168); B1 1,89-2,05.
Migliori con 266 core: intero M2 k = 24; S' e F-provato M1 k = 11 (S'-F2: M1 k = 14); F-tutto M1 k = 12 (F2: k = 10); B1 M1 k = 7-8 (B1-provato F2: M2 k = 14). Il secondo conto
(`ko_fine_conto.sh`, dalle righe stampate durante le compilazioni) dà gli stessi guadagni alla quarta cifra.

**Regola degli ingressi.** La regola unica del piano (bordo della logica tolta, solo dentro S' e W) ridà per S' le
stesse 26.741 operazioni della regola vecchia (`ingressi_di`) e lo stesso guadagno 1,0954; i bit sono 1.235 invece
di 1.234: il bit in più è il `reset` della cima, che la regola nuova manda all'host e quella vecchia no (revisori del
codice, BASSO; va a sfavore del guadagno, lasciato così). La sola pulizia F2 toglie poche operazioni (intero 29.399 → 29.329), ma
sposta il guadagno di S' da 1,095 a 1,105: il 40% del salto da 1,095 a 1,119.

**Carico tenuto fuori C8:** non rompe nessuna costante in nessuna delle quattro regioni.

**Lascia-uno-fuori di F-provato (48 rotture):** lasciando fuori C3, 40 valori in `dcache/tlb_pmp` e 7 in
`frontend/tlb/pma` (C3 è il solo che usa la memoria virtuale e un privilegio diverso: letto nei sorgenti dai revisori, non misurato); lasciando fuori C4, 1 valore in `tlb_pmp` (C4 è il
solo che mette il bit L del PMP). Erano le rotture attese scritte nel piano prima della misura.

**Confronto con l'originale:** 121 confronti (11 varianti × 11 carichi; intero e S' con la regola vecchia esclusi,
come scritto dai revisori del codice): **tutti uguali all'originale a ogni ciclo** (`confronti/*.json`), compreso C8.

**Quanto manca (soglia, `conto.json`, VCPL MISURATO, istruzioni STIMATE in proporzione):** F-provato F2 M1 k = 11,
VCPL 3.819 contro un massimo di 3.716 per 1,15 (circa 1.100 istruzioni); F-tutto F2 M1 k = 10, VCPL 4.039 contro
4.026 (circa 130 istruzioni). Con F1, F-tutto starebbe a 2 cicli di VCPL dalla soglia (3.413 contro 3.411), ma vale F2.
La proporzione fra istruzioni e VCPL è debole (sopra, strada 2).

**File:** in `lab/rtl-fpga/idee-fable/risultati/ko-fine/` compilazioni, confronti, conto, registri delle corse e
`varianti-riassunto.json` (conti, lascia-uno-fuori, C8; senza le costanti). Le tracce (5 MB) e i `.fnx` delle
varianti non sono nel repo: si rifanno con `ko_fine.py traccia` e `costruisci` (tracce 26-406 s a carico,
costruzione 34 s, MISURATO).

## Revisione

Piano: `plan-eng-review` + revisore esterno, 5 giri (rapporti in `gstack-ko-fine/01-10`): giro 1 NON PULITO (1+1
ALTO), giro 2 NON PULITO (2+1 ALTO), giro 3 NON PULITO (1+1 ALTO), giro 4 gstack NON PULITO (1 ALTO) ed esterno
PULITO, giro 5 PULITO tutti e due (1 MEDIO ciascuno, corretti). Codice: skill `review` completa con tutti gli
specialisti (`11-review-codice.md`): PULITO, 1 MEDIO (una divergenza non fermava il conto: corretto, `cmd_conto` si
ferma) e 3 BASSI (reset all'host, intero e S' vecchia non confrontati, C8 nel conto delle sveglie: effetto nullo,
scritti qui); revisore esterno (`12-revisore-esterno-codice.md`): PULITO, 1 MEDIO (lo stesso) e 2 BASSI (reset; il
controllo del cono di B1 copre il 99,8% del chip e quindi prova poco). Risultati, giro 1: skill `review` completa (`13-review-risultati.md`):
NON PULITO, 1 ALTO (la strada proposta per 1,15, "carichi nuovi", non poteva alzare il numero: le costanti con più
carichi possono solo calare), 2 MEDI (valeva il numero F2, non F1; "recupera quasi tutto" era il 56%), 6 BASSI (etichette
STIMATO, k provati, righe citate, chi ha rifatto la traccia, segnaposto, tre righe di `CONTROLLO.md`); revisore esterno
(`14-revisore-esterno-risultati.md`): PULITO, 2 MEDI (gli stessi: F2 e la strada) e 3 BASSI. Corretti tutti. Giro 2: skill `review` (`15-...`):
PULITO, 3 MEDI (1,095 contro 1,119 con due pulizie diverse; "carichi nuovi non possono alzare" vero solo per
F-tutto; strada del K più alto non misurata) e 3 BASSI (VCPL di S', 13 confrontate, rapporti senza programma);
revisore esterno (`16-...`): NON PULITO, 1 ALTO (la strada del K più alto non dà costanti a F-provato, misurato dal
revisore), 2 MEDI (gli stessi) e 2 BASSI. Corretti: base con la stessa pulizia e ±1,5%, strada del K più alto
rimisurata con `ko_fine_k.py` e chiusa, strade riscritte, rapporti in `ko_fine_rapporti.py`. Giro 3: skill `review` (`17-...`):
PULITO, 2 MEDI (K più alto dato come chiuso con la diluizione del solo carico A; "tetto 1,146, non supera 1,15" dato
come certo), 2 BASSI (conti fuori dai programmi; migliore di S'-F2); revisore esterno (`18-...`): NON PULITO, 1 ALTO
(la frase "a ogni k VCPL più basso di S'" era falsa: 19 k su 42), 1 MEDIO (lo stesso del tetto), 2 BASSI. Corretti:
frase sostituita con il dato, tetto STIMATO, strada 1 riscritta con i carichi lunghi e i numeri di F-tutto, conti in
`ko_fine_rapporti.py`. Giro 4: skill `review` (`19-...`): **PULITO**, 1 MEDIO
(la riga R2 di `CONTROLLO.md` chiamava ancora 1,146 "tetto"), 2 BASSI (bit di B1 con le due pulizie; strada 2 "punto
d'arrivo"); revisore esterno (`20-...`): **PULITO**, 1 BASSO (ritorno indietro misurato per S, non per B1). Corretti
nel testo; rilettura delle correzioni con un revisore nuovo (`21-rilettura-giro4.md`): **PULITO**, 1 BASSO (in `CONTROLLO.md` "K più alto: nessuna costante in più" valeva solo per F-provato), corretto.

**Esito finale:** piano 5 giri (ultimo PULITO), codice 1 giro (PULITO), risultati 4 giri più una rilettura (ultimi PULITI).

## Stima contro tempo vero

Stima del piano: 5,5-6 h (la prima stima era 3 h; il piano l'ha alzata con il motivo, giri 1-5). Tempo vero: dalle
11:52 alle 14:25 UTC per piano, codice e misura (2,5 h), più la revisione dei risultati. Le tracce sono andate più veloci della stima (C7 in 406 s), i confronti più lenti (C7 circa
500 s per variante). Contro la prima stima (3 h) è dentro il ±30%; contro quella del piano (5,5-6 h) è molto prima, perché la
revisione del codice è girata mentre giravano le misure e le tracce sono state più veloci. Per la regola "molto
prima = codice da rivedere da capo", il codice è stato rivisto da due revisori indipendenti, ognuno da zero
(`11-...`, `12-...`); il primo ha anche rifatto la traccia di C4 con un metodo diverso: uguale.
