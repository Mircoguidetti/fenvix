# Risultato: quanto scambio nasconde la sovrapposizione (S3 Parte 0 e Parte 1), 16/12/2026

Piano: `PIANO-misura.md` (sì di Mirko 16/12, 13:43 UTC). Programma: `lab/rtl-fpga/sovrapposizione/ricorrenze.py`
(prove in `test_ricorrenze.py`). Uscite: `lab/rtl-fpga/sovrapposizione/risultati/ricorrenze_rocket_grande.txt`
(codice `3ad1690`) e `ricorrenze_pico_k2.txt` (codice `605d5bb`, controllo su un circuito piccolo).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO sul grafo, con il programma):** Parte 0 rifatta con numeri uguali al rapporto di D; grafo dei
  2.004 elementi di stato di Rocket grande diviso in 8 con i suoi cammini d in istruzioni FNX-W; RecMII calcolato in due
  modi (Karp e ricerca binaria con Bellman-Ford) che coincidono in tutte le 18 righe; il ciclo che decide; le due
  soglie; la prova del guasto.
- **Calcolato dal modello (STIMATO):** tutti i tempi in µs e le velocità. Dipendono da C = 25,06 µs (calcolo di lr10,
  STIMATO), da δ = 29,47 ns (14 cicli a 475 MHz, ipotesi) e da T_V = 107,87 µs (RIPORTATO, Parendi tab. 3).
- **NON verificato:** che il nostro compilatore sappia fare lo schedule modulare che il limite suppone; il costo della
  doppia copia dello stato; quanti messaggi per periodo passano davvero dalla memoria dell'host; la profondità dei
  cammini di lr10 (si usa quella di Rocket grande).

## Risposta

**Sì, nel modello la sovrapposizione nasconde tutto lo scambio fino a circa 23 µs.** Con lo scambio a 10 µs la
velocità passa da 3,08× (scambio in coda al calcolo) a 4,30× (scambio sovrapposto), cioè il tetto del calcolo
(STIMATO). È un **limite alto della velocità** (limite basso del periodo): suppone un compilatore che mette le
operazioni nel tempo giusto e lo stato in doppia copia, cose non ancora costruite.

Regola scritta prima nel piano (di Fable): se P_min(10) < 1,1 · C la sovrapposizione nasconde lo scambio. Risultato:
P_min(10) = C = 25,06 µs, con δ fino a 8,9 volte quello ipotizzato (29,47 ns). **La regola è soddisfatta.**

## Tabella (Rocket grande, k = 8, δ × 1 = 29,47 ns)

| L (µs) | RecMII (µs) | P_min (µs) | C + L (µs) | in coda | sovrapposto | scambio nascosto |
|---|---|---|---|---|---|---|
| 0 | 2,48 | 25,06 | 25,06 | 4,30× | 4,30× | - |
| 2 | 3,68 | 25,06 | 27,06 | 3,99× | 4,30× | 100% |
| 5 | 6,68 | 25,06 | 30,06 | 3,59× | 4,30× | 100% |
| 10 | 11,68 | 25,06 | 35,06 | 3,08× | 4,30× | 100% |
| 20 | 21,68 | 25,06 | 45,06 | 2,39× | 4,30× | 100% |
| 38 | 39,68 | 39,68 | 63,06 | 1,71× | 2,72× | 62% |

Con δ × 4 (rete dentro l'FPGA più lenta): tutto nascosto fino a 10 µs, 92% a 20 µs (4,04×), 48% a 38 µs (2,41×).
Le righe con δ × 2 e δ × 4 sono nel file dei risultati.

Soglie (MISURATE sul grafo, valori STIMATI): con δ × 1 lo scambio si nasconde tutto finché **L ≤ 23,38 µs**; con
L = 10 µs finché **δ ≤ 8,94 × 29,47 ns**.

## Perché (secondo modo, a mano)

Il ciclo che decide a L = 10 µs ha 2 archi, tutti e due fra FPGA:
`mem/axi4buf/nodeIn_b_deq_q/deq_ptr_value` (FPGA 5) → `ldut/sbus/coupler_to_port_named_mmio_port_axi4/axi4deint/deq_id`
(FPGA 4) e ritorno, con d = 77 e 37 istruzioni. Media per arco: (77 + 37) / 2 × 29,47 ns = 1,680 µs, più L. Quindi:

- RecMII(L) = L + 1,68 µs: 11,68 a 10 µs, 21,68 a 20, 39,68 a 38. Uguale al programma.
- Soglia di L: 25,06 − 1,68 = 23,38 µs. Uguale al programma.
- Soglia di δ a L = 10: 10 + 1,68 · x ≤ 25,06, cioè x ≤ 8,96; il programma cerca a passi di 1/16 e dà 8,94 (= 143/16).
- δ × 4, L = 20: 20 + 4 × 1,68 = 26,72 µs. Uguale al programma.

Anche il controllo scritto nel piano prima del programma torna: RecMII(10) ≤ d_max · δ + L = 3,68 + 10 = 13,68 µs; il
programma dà 11,68.

Lettura semplice: nel modello il limite vero è "un passaggio da un'FPGA all'altra per ogni ciclo RTL (metà di un
giro andata e ritorno, che si divide su due cicli RTL), più 1,7 µs di calcolo". Finché questo sta sotto il tempo di
calcolo (25 µs), lo scambio è gratis.

## Controlli

- **Parte 0 (MISURATO):** logica copiata 18,6%, carichi 5.085-5.090, q 1,178 = copia 1,1773 × squilibrio 1,0005, bit
  scambiati per ciclo 17.885. Uguali a `ribilancia_d_rocket_grande.txt` (controllo automatico nel programma).
- **Grafo (MISURATO):** 2.004 elementi (1.917 registri, 87 memorie), 174.165 archi, tutti presenti anche nel FNX-IR;
  1.726 archi del FNX-IR che nel FNX-W non ci sono più (contati dal programma); 59.730 archi fra FPGA; 36 componenti con cicli, la
  più grande di 1.949 nodi. d massimo 125 istruzioni = cammino critico del FNX-W (`m-gen.txt` r. 39). d uguale
  calcolato in avanti e all'indietro.
- **Scostamento dal piano (dichiarato).** Il piano chiedeva archi FNX-W = archi FNX-IR (stessi insiemi). Su Rocket
  grande non è così: il programma ora controlla solo che ogni arco FNX-W sia nel FNX-IR (si ferma se no) e conta i
  1.726 archi in più del FNX-IR (commit `605d5bb`). La causa: le semplificazioni esatte di `legalizza` (L13,
  `lab/rtl-fpga/fase2/compilatore/legalizza.py` r. 96-206, per esempio XOR(a,a) = 0, AND con 0, MUX con condizione costante) tolgono dipendenze;
  l'ha controllato l'audit dei casi limite della review (`gstack/02-review.md`), non il programma. RecMII si calcola
  sul programma compilato, quindi gli archi tolti non servono.
- **Ciclo che decide.** Il piano chiedeva il ciclo che decide per ogni riga; l'uscita dà i nomi solo per δ × 1 con
  L = 0 e L = 10, per le altre righe il numero di archi e di attraversamenti. Le conclusioni usano solo quei due.
- **D_IR.** Il piano chiedeva nell'uscita anche D_IR (cammino sul FNX-IR); non c'è: dopo il revisore del piano (M1) d
  si misura solo sul FNX-W, e le conclusioni non lo usano.
- **Intestazione di `ricorrenze_pico_k2.txt`.** Porta "codice 605d5bb"; il codice è cambiato dopo (`b9ec4dd`), ma tre
  revisori l'hanno rifatto con il codice di oggi: numeri identici.
- **Due modi:** Karp dentro l'intervallo della ricerca binaria in tutte le 18 righe. Su un sottografo di 12 nodi
  Karp = enumerazione di tutti i cicli = 0,2063 µs.
- **Prove (`test_ricorrenze.py`, passano):** 3 grafi a mano; 200 grafi casuali dove Karp, binaria, enumerazione e
  ciclo che decide devono coincidere; prove di guasto per Karp e Bellman-Ford; due componenti di grandezza diversa.
- **Guasto sul circuito vero:** togliendo gli attraversamenti RecMII(38) scende da 39,68 a 2,48 µs: la misura se ne
  accorge.
- **Circuito piccolo (PicoRV32 in 2):** stesso quadro, soglia di L 22,84 µs, ciclo che decide `cpu_state` ↔
  `mem_do_rinst`.
- Tempo di macchina 266 s, memoria massima 0,66 GB (MISURATO).

## Cosa resta fuori (da non dimenticare quando si cita il 4,30×)

1. **Schedule modulare.** Il limite suppone che il compilatore sappia mettere i due cicli RTL in volo. Non esiste
   ancora: è lavoro della fase 2/3.
2. **Doppia copia dello stato.** Serve per avere due cicli in volo; costa memoria e istruzioni in più, non contate.
3. **Messaggi.** Il peso L per arco suppone che ogni valore parta appena è pronto. Se lo scambio va fatto in un solo
   blocco alla fine (come oggi), il guadagno è minore. Numero di messaggi e banda non contati.
4. **Mescolanza.** C viene da lr10, la struttura (padroni, cammini) da Rocket grande: la stessa scelta del rapporto di D.
5. **Le copie restano.** 4,30× è il tetto con le copie (q = 1,178). Toglierle è S3 Parte 2: ferma, aspetta un sì.

## Seguito proposto (non iniziato)

Il risultato dice che vale la pena provare a costruire lo schedule modulare: è la forma B del piano (simulare due cicli
sovrapposti con uno schedule a lista vero su 8 FPGA). È un lavoro nuovo e chiede il sì di Mirko.

## Stima contro tempo vero (regola "molto prima")

Stima del piano: circa 6 h (banda 3-12 h). Tempo vero dal sì (13:43 UTC) al risultato (commit `7af23b4`, 14:19
UTC): circa 36 minuti (MISURATO: inizio dall'orario del sì scritto nel piano, fine dal commit), molto sotto la banda. Nota: l'orario di avvio scritto in
`gstack/01-plan-eng-review.md` (13:59) è due minuti dopo il commit che lo contiene (13:57): un orario scritto nel file
non torna con git; per la durata vale git. **La regola scatta**: il codice si considera da junior e
si rivede da capo. Fatto: review completa con tutti gli specialisti su codice, risultati e rapporto, partendo da zero
(`gstack/02-review.md`), più revisore esterno nuovo. La stima era sbagliata perché era in ore-persona: i coni, la
divisione e il compilatore esistevano già, e il revisore lavora in pochi minuti.

## gstack e revisore esterno

- Piano: `plan-eng-review` (`gstack/01-plan-eng-review.md`); revisore esterno giro 1 PULITO (1 MEDIO, 4 BASSI,
  corretti), giro 2 PULITO (3 BASSI, corretti).
- Codice, risultati e rapporto: `review` completa con tutti gli specialisti, prima sul codice e poi di nuovo da capo
  su codice, risultati e rapporto; revisori esterni. Giri e rilievi in `gstack/02-review.md`.
