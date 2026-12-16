# office-hours (gstack, modo costruttore): idee "luce", giro 2

Data: 16/12/2026. Skill: gstack `office-hours` (fasi 2B idee, 2.75 panorama, 4 alternative), commit `f0b7675`, sezioni
lette e seguite a mano. Richiesta di Mirco (16/12, 9:29 e 9:32): esplorare idee prese da altri campi e provarle, in
parallelo alle fasi. Regola del giro: **ogni idea passa dalla ricerca del revisore sui lavori precedenti prima di
essere proposta**; a Mirco arrivano solo le sopravvissute.

Il nostro campo (per giudicare "già fatto"): simulazione RTL esatta ciclo per ciclo, compilata in un programma per
molti piccoli core su più FPGA affittate (AWS F2), che si scambiano i dati solo attraverso la memoria dell'host, venduta
come servizio dentro la CI.

## Idee del giro 2

**A. "Parareal": simulare il tempo in parallelo.** Campo d'origine: meteo e equazioni differenziali (algoritmo
Parareal, 2001): un modello grossolano e veloce stima lo stato a molti istanti; il modello preciso ricalcola ogni
tratto di tempo in parallelo partendo da quelle stime e corregge finché tutto torna. Da noi: un simulatore di istruzioni
(Spike per RISC-V) corre avanti e dà gli stati di partenza; ogni FPGA simula un **tratto di tempo diverso** in RTL invece
di un pezzo diverso del chip; si controllano i punti di giunzione. Attacca: lo scambio lento tra FPGA (ogni FPGA lavora
quasi da sola). Dubbio: tradurre lo stato di Spike nello stato completo dell'RTL (cache, pipeline) è difficile.

**B. "Cache della CI": non rifare i test che una modifica non tocca.** Campo d'origine: sistemi di build (Bazel,
cache remota) e "test impact analysis" nel software. Da noi: per ogni test registriamo quali parti del chip ha davvero
usato; quando il cliente cambia una riga, rifacciamo solo i test la cui parte usata è cambiata, gli altri prendono il
risultato già salvato. Attacca: il costo della regressione notturna (punto 3 della conversazione) e il prezzo.

**C. "E-graph": riscrivere il programma del chip nella forma più corta.** Campo d'origine: compilatori ricercati
(equality saturation, libreria `egg`, 2021). Da noi: il compilatore cerca tra tutte le forme equivalenti della logica
quella che usa meno istruzioni dei nostri core. Attacca: la velocità del motore (meno istruzioni per ciclo).

**D. "Codec video": spedire tra le FPGA solo quello che cambia.** Campo d'origine: compressione video (si spedisce la
differenza dal fotogramma prima). Da noi: tra le FPGA, attraverso la memoria dell'host, si mandano solo i bit cambiati
rispetto al ciclo prima, compressi. Attacca: la banda dello scambio lento su F2.

## Confronto con Lotus su lr10 (richiesto)

Lotus non pubblica numeri su lr10 (RIPORTATO, tabella IV). Il codice è dichiarato aperto su lotus.csail.mit.edu, ma da
questa macchina il sito non risponde (MISURATO: `curl` senza risposta), quindi non ho verificato che sia scaricabile.
Stima (STIMATO, da senior, lavoro per lavoro), solo se il codice si scarica:
- scaricare e compilare il loro compilatore Verilog (basato su Verilator modificato): 0,5 g;
- far passare PicoRV32 e Rocket piccolo, contare i compiti e i core che chiede: 1 g (il loro flusso è provato solo su
  2 design; gli autori dicono che dal Verilog "very hard to scale to thousands of cores");
- lr10: la nostra macchina ha 15 GB e il piano già prevede r7i.8xlarge per lr10 in fase 4 (`PIANO-v4.md`): si fa lì, con
  le ore già pagate, senza costo nuovo: 0,5 g;
- conto dei core e della velocità attesa sulla loro macchina da 8 FPGA, con il loro modello: 1 g.
**[SUPERATO dal revisore, vedi in fondo]** Totale circa 3 giorni, 0 € in più (lr10 dentro le ore della fase 4). Piano B se il codice non si scarica: confronto solo
sui numeri pubblicati, e si fa girare il nostro motore sui loro due design Verilog se li pubblicano.

## Revisori esterni sui lavori precedenti (uno per idea)

| Idea | Verdetto | Prove principali (RIPORTATE dai revisori, lette da loro) |
|---|---|---|
| A. Parareal | **PARZIALE** | TPSim (DATE 2011): fette di tempo indipendenti con stati da un modello più alto, ma a livello di porte, su CPU, 6-110×; Ahmad e Ciesielski (DATE 2014): trovare lo stato iniziale di ogni fetta "cannot be fully automated"; Chipyard: checkpoint da Spike all'RTL, solo stato architetturale (niente cache); Strober (ISCA 2016) |
| B. Cache della CI | **GIÀ FATTA** | Google (DVCon India 2024): "only the tests impacted by the change are shortlisted"; Samsung + Cadence (DVCon); ASP-DAC 2022; Eksen (UT Austin) |
| C. E-graph | **PARZIALE** | nessun e-graph per simulatori RTL trovato; ma Manticore fa già la riscrittura per ridurre le istruzioni: 2,9-17,8% di istruzioni in meno, meno del 10% di tempo totale; ROVER ed EqMap usano gli e-graph sull'RTL per area e LUT, non per simulare |
| D. Codec video | **GIÀ FATTA** | brevetto US7512728 (2004): segnali tra FPGA "only when these signals change values"; brevetto Synopsys US10127339 (2016): pacchetti solo per i segnali cambiati |

## Sopravvissute (parziali) ed esperimenti gratis

**A. Fette di tempo in parallelo, su FPGA, in RTL esatto.** **[Esperimento SUPERATO dal revisore, vedi in fondo]** Nuovo rispetto ai lavori trovati: fette RTL (non porte),
su più FPGA, con controllo esatto delle giunzioni. Il rischio vero è lo stesso dei lavori del 2014: lo stato di cache e
pipeline all'inizio di ogni fetta. **Esperimento (STIMATO, da senior):** su PicoRV32 e Rocket piccolo, con il nostro
interprete: far partire una fetta da uno stato "approssimato" (registri e memoria giusti, cache vuote) e misurare dopo
quanti cicli lo stato coincide con quello della corsa vera.
- banco che parte da uno stato dato e confronta con la corsa di riferimento: 1 g (l'interprete e il confronto esistono);
- stato approssimato da Spike o dalla corsa stessa con cache svuotate: 1 g;
- misura su 3-5 programmi, conto della velocità teorica con 8 FPGA, programma salvato e conto rifatto: 1 g;
- revisore: 0,5 g. Totale 3,5 g, 0 €.
Esito utile in ogni caso: se lo stato converge in poche migliaia di cicli, le 8 FPGA lavorano quasi senza parlarsi (il
nostro problema più grande); se non converge mai, l'idea muore con un numero.

**C. E-graph nel compilatore.** Nuovo lo strumento, non lo scopo: Manticore ha già guadagnato meno del 10% riscrivendo.
**Esperimento (STIMATO):** prendere i programmi che il nostro generatore produce per Rocket piccolo (fase 2, già
esistenti), **[i programmi vanno rifatti, vedi in fondo]** passarli in `egg` con il costo uguale alle istruzioni dei nostri core e contare quante istruzioni restano.
- traduzione FNX-IR → `egg` e ritorno: 1,5 g; regole di riscrittura di base: 1 g; misura e confronto con il generatore
  attuale e con il 2,9-17,8% di Manticore: 0,5 g; revisore: 0,5 g. Totale 3,5 g, 0 €.
Giudizio: probabilità di un grande guadagno bassa (Manticore). **[Ordine SUPERATO: vale l'esito finale, C prima di A]**

**[SUPERATO: vale l'esito finale, C prima di A]** ~~**Raccomandazione:** provare **A** per primo.~~ *Deciso da Claude, da rivedere.* Nessuna delle due è ancora "la luce":
sono le sole idee del giro con una parte nuova da misurare.

## Revisore esterno sul risultato: NON PULITO (1 CRITICO, 2 ALTO, 2 MEDIO) e correzioni

1. **CRITICO, accettato.** L'esperimento A misurava la cosa sbagliata: partendo con cache vuote la corsa resta in
   ritardo di alcuni cicli per sempre (contatori, PC), quindi "lo stato coincide allo stesso ciclo" non succede quasi
   mai per costruzione. Per un risultato **esatto** una fetta vale solo se parte dallo stato esatto; se la giunzione non
   torna si rifà, e nel caso peggiore si torna in sequenza. **Esperimento corretto:** misurare quante giunzioni sono
   esatte al primo colpo con un indovino di stato esatto. L'unico indovino esatto realistico trovato (giudizio): gli
   stati salvati dalla corsa dello stesso test sul commit precedente. Ma quali fette restano uguali non si sa senza simulare
   il chip nuovo o senza i dati di copertura (idea B, già fatta); le fette che divergono vanno rifatte in sequenza: il guadagno c'è solo se lo stato "si ricongiunge" dopo la parte
   cambiata. **Probabilità bassa (STIMATO).** Costo: banco che parte da uno stato completo di Rocket (memorie comprese)
   1,5 g; due versioni di un chip con una modifica piccola e conteggio delle giunzioni esatte 1 g; conto e revisore 1 g.
   Totale 3,5 g, 0 €.
2. **ALTO, accettato.** Mancano nella tabella i lavori sul riscaldamento delle cache nella simulazione a campioni
   (SMARTS, MRRL; citati a memoria dal revisore, non verificati). Strober parte dallo stato RTL completo: non è un caso di
   stato approssimato.
3. **ALTO, accettato.** Lotus su lr10 non è gratis: le 60 h di r7i.8xlarge della fase 4 servono per il nostro
   compilatore (`PIANO-v4.md`). Il loro compilatore su lr10 è lavoro in più: 10-20 h di r7i.8xlarge, cioè 23,79-47,58 €
   (STIMATO dal prezzo del piano: 10 h = 23,79 €, riga 241), solo con il sì di Mirco, in fase 4 (dal 18/01/2027,
   RIPORTATO dal revisore). Gratis subito si può solo provare il loro compilatore su PicoRV32 e Rocket piccolo, se il
   codice si scarica (1,5 g).
4. **MEDIO, accettato.** Per C i programmi del generatore non sono salvati (solo il riassunto `m-gen.txt`): vanno rifatti
   con `compilatore/mgen.py`, +0,5 g. Totale C: 4 g.
5. **MEDIO, accettato.** Le stime di A ora contano lo stato completo di partenza e la regola "giunzione fallita".

## Esito del giro 2

- **Già fatte:** B (cache della CI), D (spedire solo i cambiamenti).
- **Parziali, con poche probabilità (STIMATO):** A (fette di tempo esatte: serve un indovino di stato esatto) e C
  (e-graph: Manticore ha già guadagnato meno del 10% con un metodo simile).
- **Nessuna luce in questo giro.** Le due parziali si possono misurare gratis in 3,5 e 4 giorni. Raccomandazione: C
  prima di A, perché il suo esperimento dà comunque un numero utile al compilatore della fase 2, mentre A ha
  probabilità più bassa. *Deciso da Claude, da rivedere.*

## Revisore esterno, giro 2: NON PULITO (1 ALTO, 1 MEDIO), corretti

Raccomandazioni di metà file segnate SUPERATE; frase sulle fette "prima della modifica" corretta.
