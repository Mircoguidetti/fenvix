# Piano della misura: quanto lavoro si salta con l'esecuzione selettiva (plan-eng-review)

Data: 16/12/2026. Skill: gstack `plan-eng-review` (commit `f0b7675`, sezioni lette e seguite a mano). Sì di Mirko:
16/12, 10:13 (proposta del coordinatore "prima la misura gratuita di quanti pezzi hanno gli ingressi fermi").
Origine: `../debug-e-luce/ceo-review-39x-contro-3x.md` (forbice 5,6-9,6× solo se l'esecuzione selettiva funziona).

## Domanda

Con il nostro divisore, su chip veri, che frazione del lavoro di un ciclo appartiene a pezzi che **calcolerebbero
esattamente gli stessi valori del ciclo prima**, e quindi si possono saltare? A granularità k = 8, 64, 256 pezzi (8
FPGA; 64 e 256 per avvicinarsi ai core per FPGA) e per singola operazione.

## Chip e limiti (dichiarati prima)

- Rocket "grande" (FnxRocketTop, 1 core, 35.293 operazioni) con il programma di prova della fase 1 (mcycle 11.815),
  Rocket piccolo con lo stesso programma, PicoRV32 con il suo firmware. Tutti già usati in fase 1, 0 €.
- **Non è lr10** (lr10 non sta in 15 GB). lr10 ha più core: se alcuni sono fermi la frazione saltabile può crescere, ma
  non si può dire senza misura. Il risultato vale per questi chip e per questi programmi.

## Metodo 1: coni di stato (condizione sufficiente, esatta)

Per ogni pezzo p: S_p = elementi di stato (registri, memorie, ingressi del modulo) da cui dipendono, attraverso sole
operazioni combinatorie, i valori che p calcola nel ciclo (operazioni del pezzo, `next` dei suoi registri, `memw` delle
sue memorie). Se nessun elemento di S_p è cambiato rispetto al ciclo prima, p calcola gli stessi valori: si può saltare.
Per ciclo: lavoro saltabile = somma dei pesi (come nel divisore: 1 per operazione e registro, 1 + letture per memoria)
dei pezzi quieti / peso totale. Una memoria "cambia" se dopo il fronte una sua parola è diversa.
È un limite inferiore rispetto a Lotus (Lotus salta anche quando un valore intermedio non cambia pur cambiando a monte).

## Metodo 2: valori veri (secondo modo, indipendente)

Interprete in modo "tabella" su una finestra (2.000 cicli di Rocket grande; tutto PicoRV32 se ci sta nel tempo),
registrando il valore di ogni operazione a ogni ciclo:
- (a) **controllo del metodo 1:** ogni pezzo dichiarato quieto deve avere tutti i valori uguali al ciclo prima.
  Violazioni attese: 0. Una sola violazione ferma la misura.
- (b) **criterio di Lotus a un livello:** un pezzo si salta se tutti i valori che **entrano** nel pezzo (da altri pezzi,
  registri, memorie, ingressi) sono uguali al ciclo prima. Dà il limite superiore.
- (c) per singola operazione: frazione di operazioni con tutti gli argomenti uguali al ciclo prima.

## Uscite

- `lab/rtl-fpga/esecuzione-selettiva/misura.py` (programma), `risultati/*.txt` (dati, con comando e commit).
- Per ogni chip e k: media, mediana e 10° percentile del lavoro saltabile per ciclo (metodo 1 e 2b), operazioni (2c).
- Conto sulla velocità: guadagno teorico = 1 / (1 − frazione saltabile) sul calcolo, poi con lo scambio 2-10 µs come nel
  documento 39×. Lotus ha visto 1,00-2,31× (RIPORTATO): si confronta.

## Rischi e casi limite

- Granularità: con pochi pezzi grandi quasi nessun pezzo è quieto; per questo si misurano 4 granularità.
- Reset: i primi cicli (reset) si escludono dalla media e si dichiarano.
- Memorie grandi: confrontare tutte le parole a ogni ciclo costa; si confrontano solo le memorie scritte nel ciclo
  (abilitazione a 1), più un controllo completo ogni 1.000 cicli.
- Non misura il costo di decidere se saltare (su FPGA serve un confronto degli ingressi per pezzo): dichiarato.

## Stima (STIMATO, da senior, lavoro per lavoro)

- installazione strumenti (installa.sh, installa-rocket.sh): 0,5 g di macchina, in corso;
- coni di stato e metodo 1: 0,5 g; metodo 2 e controlli: 0,5 g; corse su 3 chip × 4 granularità: 0,5 g;
- conto della velocità, rapporto, revisore: 0,5 g. Totale circa 2,5 g, 0 €.
Piano B se Rocket grande è troppo lento nel modo tabella: finestra più corta (500 cicli) e metodo 2 completo solo su
PicoRV32 e Rocket piccolo.

## Revisore esterno, giro 1: NON PULITO (1 CRITICO, 3 MEDIO, 3 BASSO) e correzioni (valgono sopra)

1. **CRITICO, accettato: la formula 1/(1 − f) è sbagliata.** I pezzi lavorano a giri sincroni (`a_pezzi.py`): un ciclo
   dura quanto il pezzo attivo più lento. **Formula corretta:** guadagno = Σ_cicli max_p(peso di p) /
   Σ_cicli max_p(peso attivo di p) (peso attivo = 0 se p è saltato). Tutti i core di tutte le FPGA sono sincroni, quindi
   il massimo è su tutti i pezzi. Lo scambio tra FPGA (2-10 µs) resta a ogni ciclo e si aggiunge dopo. Si riporta anche
   la frazione f, ma solo come dato descrittivo.
2. **MEDIO, accettato.** Controlli incrociati con 0 violazioni ammesse: (i) ogni pezzo quieto per il metodo 1 è quieto
   anche per 2b; (ii) ogni pezzo quieto per il metodo 1 **o** per 2b ha tutti i valori del ciclo uguali al ciclo prima:
   operazioni, `next` dei suoi registri e terne `memw` delle sue memorie.
3. **MEDIO, accettato.** In 2b "valore che entra" = ogni argomento usato dal pezzo e prodotto fuori dal pezzo (operazioni
   di altri pezzi, ingressi del modulo, registri di inizio ciclo, anche i propri), più i **risultati delle `memr`**
   (valori letti, non "memoria cambiata"), più i `next` e le `memw` che il pezzo usa ma calcola un altro pezzo.
4. **MEDIO, accettato.** Costo della decisione: per ogni pezzo si conta il numero di valori che entrano (bit e valori),
   dal divisore; si riporta accanto al peso del pezzo.
5-6. BASSO, accettati: metodo 1 è un limite inferiore (memoria intera = un elemento); controllo completo delle memorie
   contro una copia fatta prima del fronte, scritture fuori misura ignorate come in `fronte()`.
7. BASSO, accettato: validità limitata (programmi di prova, divisione che minimizza i tagli, 1 core) già dichiarata.

## Revisore esterno, giro 2: NON PULITO (1 ALTO) e correzione

1. **ALTO, accettato (provato sul codice e su `divisore-rocket-grande.txt`: 4-5 giri per ciclo).** Un ciclo non è un
   solo giro: in `a_pezzi.valuta` ogni giro calcola le operazioni pronte e poi scambia. **Formula corretta:** tempo di
   calcolo del ciclo = Σ_giri max_p(lavoro attivo di p in quel giro) + max_p(lavoro del fronte: registri e memorie);
   guadagno = Σ_cicli tempo senza salti / Σ_cicli tempo con salti. Il giro di ogni operazione è il suo livello in
   `_giri_statici` (attraversamenti fra pezzi). Si riporta anche quanti giri hanno lavoro (un giro tutto saltato
   risparmia anche il suo scambio).
2. **Conseguenza:** lo scambio tra FPGA avviene a ogni giro (circa 5 per ciclo a k = 8), non una volta per ciclo. Il
   documento `../debug-e-luce/ceo-review-39x-contro-3x.md` contava 2-10 µs per ciclo: va rivisto nel rapporto finale.

## Revisore esterno, giro 3: PULITO (1 BASSO, accettato)

Gli scambi per ciclo sono giri + 1 (il fronte fa un ultimo scambio: `a_pezzi.py` righe 132-137 e 152-154), cioè 5-6 a
k = 8: si usa questo numero nel rapporto finale. Giri del piano: 3 (1 CRITICO, 3 MEDIO, 3 BASSO; 1 ALTO; 1 BASSO).
