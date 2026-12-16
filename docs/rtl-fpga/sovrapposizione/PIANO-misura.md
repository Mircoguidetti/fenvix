# Piano: quanto scambio nasconde la sovrapposizione (S3 Parte 0 e Parte 1), 16/12/2026

Sì di Mirko: 16/12, 13:43 UTC ("si", inoltrato dal coordinatore: S3 Parte 1, gratis, con gstack e revisore, sul
ramo `claude/agenti`). Origine: `docs/rtl-fpga/verifica-fable/VERIFICA.md`, esperimento 1.

## Domanda

Oggi la stima di D ribilanciato mette lo scambio in coda al calcolo: periodo = C + L, quindi 3,99× a 2 µs e 3,08× a
10 µs (STIMATO, `RISULTATO.md`). Se il motore sovrappone lo scambio al calcolo (stile Lotus: due cicli RTL in volo,
stato in doppia copia), il periodo scende fino a max(C, …). Quanto, con L = 0, 2, 5, 10, 20, 38 µs?

## Modello (lo stesso di D)

- Ogni elemento di stato (registro, memoria) ha un'FPGA padrone; l'FPGA calcola il cono chiuso dei suoi elementi
  (copie comprese). I registri letti e posseduti da altri arrivano con lo scambio; le memorie copiate ricevono le
  terne di scrittura dal padrone (`copia_d.py`).
- Grafo G dei registri: un nodo per registro e per memoria. Arco u → v se u è letto nel cono di v (per v memoria: nel
  cono delle sue terne di scrittura; una `memr` di m nel cono di v dà l'arco m → v).
- Peso w(u, v) = d(u, v) · δ + L · [padrone(u) ≠ padrone(v)], dove d(u, v) è il numero massimo di istruzioni FNX-W
  (dopo C5a, senza SET) su un cammino da u alla radice di v, e δ il tempo del motore per un'operazione dipendente.
- **Limite di risorse** ResMII = C = 25,06 µs (STIMATO: 21,28 µs × q 1,1779, come in `conti_fable.py`). È il calcolo
  di lr10 con lo squilibrio di Rocket grande, la stessa scelta del rapporto.
- **Limite delle ricorrenze** RecMII(L) = massimo, sui cicli di G, di (Σ pesi) / (numero di archi): ogni arco è un
  passaggio da un ciclo RTL al successivo. Si calcola per componente fortemente connessa.
- **P_min(L) = max(ResMII, RecMII(L))**, confrontato con C + L. È un limite **basso** (ottimista): suppone che il
  compilatore sappia mettere le operazioni nel tempo giusto (schedule modulare), e non conta registri in doppia copia,
  memoria e rete dentro l'FPGA.
- Velocità = T_V / P_min con T_V = 107,87 µs (Verilator 9,27 kHz su lr10, RIPORTATO da Parendi tab. 3, `lab/rtl-fpga/dati/parendi_tab3.csv` r. 24).

## δ, il tempo di un'istruzione dipendente (MISURATO + ipotesi; corretto dopo il revisore, giro 1, M1)

I cammini d(u, v) si misurano sul programma FNX-W del compilatore della fase 2, dopo legalizzazione e alberi bilanciati
(C5a), cioè lo stesso grafo da cui viene il cammino critico di `m-gen.txt` (r. 39: 125 istruzioni × 14 cicli = 1.750
cicli). `FnxW` tiene gli id FNX-IR di registri e memorie (`origine` ('stato', reg, i), `stato[reg]['next']`), quindi i
padroni di D (calcolati sul FNX-IR) si applicano direttamente. δ = 14 cicli / 475 MHz = 29,47 ns per istruzione
(latenza del core di `isa.csv`, clock di Manticore). Controllo: il cammino più lungo fra stati deve venire ≤ 125
istruzioni. Scelta prudente: senza LUT (125); con la LUT di serie il cammino è 118 (r. 62). Sensibilità: δ × 2 e
δ × 4 (rete dentro l'FPGA; lr10 più profondo di Rocket: non misurato).

## Controllo a mano prima del programma (limite alto, STIMATO)

Per ogni ciclo di G la media dei pesi è al massimo d_max · δ + L, con d_max la d più grande. Con d_max · δ ≈ 3,7 µs:
RecMII(10) ≤ 13,7 µs < C = 25,06 µs (con δ × 1; vale perché ogni cammino compilato è ≤ 3,68 µs). Se il programma conferma, lo scambio da 10 µs si nasconde tutto (4,30×) nel
modello, e il limite resta fino a circa L = 21 µs. Il programma serve a dirlo con i numeri veri e per δ più grandi.

## Parte 0, controllo dei dati

Si rifà D ribilanciato con `copia_d.py` e `ribilancia_d.py` (stesso FIRRTL `gen-default-prova2`, k = 8, seme 1) e si
controlla: logica copiata 18,6%, carichi 5.085-5.090, q 1,178 = copia 1,177 × squilibrio 1,0005, bit scambiati 17.885.
Se un numero non torna, ci si ferma.

## Programma `lab/rtl-fpga/sovrapposizione/ricorrenze.py`

1. Costruisce G: archi e padroni dai coni FNX-IR (`copia_d.Pozzi`, `Schema`); d(u, v) dal cammino più lungo nel
   FNX-W bilanciato, in ordine topologico, dalle parole di stato lette alle parole `next` e alle scritture di memoria.
   Controllo: ogni arco di G ha un cammino nel FNX-W e viceversa (stessi insiemi).
2. RecMII in due modi indipendenti:
   - **Karp** (ciclo di media massima, esatto, su ogni componente);
   - **ricerca binaria** su P (precisione 0,01 µs) con Bellman-Ford: esiste un ciclo con Σ (w − P) > 0?
   I due devono coincidere entro 0,01 µs, altrimenti il programma si ferma.
3. Prova su PicoRV32 diviso in 2: per un sottografo di al massimo 12 registri, enumerazione di tutti i cicli
   semplici; il massimo deve coincidere con Karp e con la ricerca binaria. Più un grafo inventato a mano con il
   risultato noto.
4. Uscita `risultati/ricorrenze_rocket_grande.txt`: per L in {0, 2, 5, 10, 20, 38} µs e δ × {1, 2, 4}: RecMII,
   P_min, C + L, velocità in coda e sovrapposta, il ciclo che decide (registri, FPGA, archi che attraversano).
   Più: d_max, D_IR, δ, numero di nodi, archi, componenti.
5. Le due soglie (plan-eng-review R1): il δ più grande per cui P_min(10) = C, e il L più grande per cui P_min(L) = C
   con il δ misurato. Ingressi del modulo saltati e contati; anelli di un arco tenuti; memorie con più scritture col
   massimo sulle terne; tempi in interi (picosecondi).

## Cosa NON misura

- Se il nostro compilatore sa davvero fare lo schedule modulare: è lavoro di compilatore (fase 2/3), non fatto qui.
- Il costo della doppia copia dello stato (memoria, istruzioni in più).
- La profondità dei cammini di lr10: si usa quella di Rocket grande (STIMATO).
- Padroni e attraversamenti vengono dalla divisione di Rocket grande, C da lr10: è la stessa mescolanza del rapporto.
- Il peso L per arco suppone che ogni valore parta appena è pronto; il confronto con C + L suppone uno scambio per
  ciclo. Il numero di messaggi per periodo attraverso la memoria dell'host e la banda non sono contati (si contano i
  byte scambiati, MISURATI in Parte 0, ma non se tanti piccoli invii costano più di uno grande).
- La Parte 2 di S3 (togliere le copie): ferma, aspetta un sì.

## Regola sul risultato (scritta prima)

Fable: se P_min(10) < 1,1 · C la sovrapposizione nasconde lo scambio. Se P_min(10) ≥ C + 10 · 0,5 (nasconde meno di
metà dello scambio) la sovrapposizione vale poco a 10 µs. In mezzo: dipende da δ.

## Stima (lavoro per lavoro)

| lavoro | stima | motivo |
|---|---|---|
| strumenti (installa.sh, installa-rocket.sh) | 0,5-1 h di macchina | rifatti in un container nuovo, tempi in `fase1/risultati/installa-rocket.txt` |
| piano, plan-eng-review, revisore | 1 h | come i piani di D (1-2 giri) |
| programma e prove | 2 h | coni già pronti in `copia_d.py`; nuovi: grafo con d, Karp, Bellman-Ford, enumerazione |
| review full con gli specialisti, revisore | 1,5 h | come `copia_d.py` |
| corse, rapporto, revisore | 1 h | |
| **totale** | **circa 6 h (banda 3-12 h)** | Fable diceva 2 giorni per Parte 0, 1 e 2; qui solo 0 e 1 |

Piano B se Rocket grande non si rigenera: si usa Rocket piccolo (`gen-tiny-prova2`), scritto come limite.
