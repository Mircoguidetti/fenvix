# office-hours (gstack, modo costruttore): idee "luce" da provare

Data: 16/12/2026. Skill: gstack `office-hours`, fase 2B (idee), 2.75 (panorama) e 4 (alternative), commit `f0b7675`,
sezioni lette e seguite a mano. Richiesta di Mirco (16/12, 9:29): trovare una tecnica usata in altri tipi di software,
mai usata nel nostro (simulazione RTL compilata su più FPGA affittate), e **provarla**: se è già stata provata, non è la luce.

Criterio per ogni idea: (1) da quale altro campo viene; (2) se qualcuno l'ha già fatta nel nostro campo (fonte);
(3) se attacca un nostro problema vero; (4) se si può provare gratis.

## Idee scartate: già provate nel nostro campo

| Idea | Da dove viene | Già fatta da | Fonte |
|---|---|---|---|
| Simulare una volta la parte comune dei test (avvio) e poi "forcarla" per tutti | macchine virtuali | DVCon, articolo "simulate common setup phase only once" | [PDF](https://dvcon-proceedings.org/wp-content/uploads/want-a-boost-in-your-regression-throughput-simulate-common-setup-phase-only-once.pdf) (RIPORTATO dal titolo) |
| Compilare "al volo" specializzando il chip sui valori che non cambiano (JIT) | JavaScript, Java | Tango (DATE 2020), Mamba (DAC 2018) | [Tango](https://past.date-conference.com/proceedings-archive/2020/html/0923.html) (RIPORTATO dal titolo) |
| Rifare solo la parte cambiata dopo una modifica del chip | compilatori incrementali | brevetto US6321363 | [Google Patents](https://patents.google.com/patent/US6321363) (RIPORTATO dal titolo) |
| Usare una sola copia della logica per i moduli uguali | compressione | FoldSim (UCLA, 2026, su FPGA) | [arXiv 2611.26472](https://arxiv.org/pdf/2611.26472) (RIPORTATO, letto) |
| Più test insieme in parallelo sullo stesso hardware | GPU a lotti | RTLflow, GEM | `PIANO-v3.md`, concorrenti |

## Candidato 1: "rollback" dei videogiochi tra le FPGA **[SCARTATO dal revisore giro 1: già fatto, vedi in fondo]**

**Da dove viene.** Nei giochi di combattimento online (tecnica "rollback netcode") ogni giocatore non aspetta la mossa
dell'altro: la **indovina** (di solito "uguale a prima"), va avanti, e se ha sbagliato torna indietro di qualche
fotogramma e ricalcola. Così la rete lenta non si sente. Nella ricerca sui simulatori la stessa idea si chiama
"esecuzione ottimistica" (Time Warp, anni '80), usata su CPU.

**Il nostro problema vero.** Le 8 FPGA di F2 si parlano solo attraverso la memoria dell'host (`PIANO-v3.md`, "Vincolo
F2"): è il punto aperto più grande del piano. Lotus evita il problema con fibre dirette a 200 ns (RIPORTATO) e un
sistema da 86.000 $; FireAxe aspetta, oppure in "fast mode" aggiunge un ciclo di ritardo e **non è più esatto**
(RIPORTATO, [ISCA 2024](https://people.eecs.berkeley.edu/~ysshao/assets/papers/ISCA2024-FireAxe.pdf): nessuna previsione né
ritorno indietro). Con il rollback ogni FPGA andrebbe avanti indovinando i segnali delle altre, restando **esatta** ciclo
per ciclo, e pagherebbe lo scambio lento solo quando sbaglia.

**Già provata?** [SUPERATO dal giro 1: KAIST 2005 e ASH 2023 sono più vicini] Il più vicino trovato: SPSim (DATE 2011,
[PDF](http://www.ecs.umass.edu/ece/labs/vlsicad/papers/SPSim_DATE11_FINAL.pdf), RIPORTATO): previsione con ritorno
indietro, ma per la simulazione a livello di porte logiche su CPU, usando l'RTL come indovino, e **senza nessuna misura
di velocità**. Non ho trovato rollback per simulazione RTL compilata su più FPGA. STIMATO: ricerca di poche fonti, il
revisore deve cercare ancora.

**Esperimento gratis (STIMATO, da senior, lavoro per lavoro).** Domanda: quanto spesso si indovina?
- dividere PicoRV32 e Rocket piccolo con il divisore della fase 1 in 2, 4 e 8 pezzi: 0,5 g (esiste già);
- far girare l'interprete FNX-IR e registrare a ogni ciclo i segnali che passano tra i pezzi: 0,5 g;
- misurare quante volte "uguale al ciclo prima" (e 2 indovini semplici in più) è giusto, e ogni quanti cicli si sbaglia:
  0,5 g;
- calcolare la velocità teorica con i tempi di scambio del piano (2, 5, 10 µs) e il costo di tornare indietro: 0,5 g;
- programma salvato con i dati, conto rifatto in un secondo modo, revisore: 1 g.
Totale circa 3 giorni, 0 €, nessuna FPGA. [SUPERATO: non è la luce, è già stata fatta] Esito utile in tutti i casi: se si indovina spesso, è la nostra "luce"; se no,
sappiamo con un numero che la fase 4 deve vincere senza.

## Candidato 2: "HashLife", saltare il lavoro già fatto **[SCARTATO dal revisore giro 2: brevetto Cadence 2005]**

**Da dove viene.** HashLife (gioco della vita di Conway) ricorda i pezzi di mondo già calcolati e, quando si ripetono,
salta il calcolo. **Nel nostro campo:** in un chip molti pezzi stanno spesso nello stesso stato (core fermi in attesa,
code vuote); se un pezzo ha già visto lo stesso stato con gli stessi ingressi, il risultato si riusa.
**Già provata?** Nella ricerca fatta non ho trovato memorizzazione di stati ripetuti per la simulazione RTL (STIMATO, una
sola ricerca). FoldSim condivide la logica dei moduli uguali, non i calcoli degli stati uguali.
**Dubbio (giudizio):** in un chip vero contatori e timer cambiano a ogni ciclo, quindi gli stati identici potrebbero
essere rari. Si misura con lo stesso banco del candidato 1 (quante volte un pezzo ripete stato e ingressi): +0,5 g.

## Raccomandazione **[SUPERATA dal giro 1, vale l'esito in fondo]**

Provare prima il **candidato 1**: attacca il problema più grande del piano (scambio lento tra FPGA su F2) e, nelle fonti
lette, non è mai stato fatto per la simulazione RTL su più FPGA. Il candidato 2 si misura nello stesso esperimento.
*Deciso da Claude, da rivedere.* Serve il sì di Mirco prima di partire (CLAUDE.md, "Autorizzazione").

## Revisore esterno, giro 1: NON PULITO (2 CRITICO, 2 ALTO, 1 MEDIO, 1 BASSO) e correzioni

1. **CRITICO, accettato dopo verifica: il candidato 1 non è la luce.** Già fatto nel nostro campo:
   - KAIST, DATE 2005 (letto da me): "prediction and rollback" tra un simulatore software e un acceleratore hardware che
     fa girare blocchi RTL, proprio per ridurre il traffico sul canale lento verso l'host; guadagno 16,75× con previsioni
     tutte giuste, **da modello, non misurato** (RIPORTATO, [PDF](https://past.date-conference.com/proceedings-archive/2017/pyear/PAPERS/2005/DATE05/PDFFILES/04A_4.PDF)).
   - Brevetto US8781808 (priorità 2005, RIPORTATO dal revisore, non letto): previsione per simulazione distribuita,
     RTL, acceleratori, emulatori e schede di prototipazione.
   - Lavori successivi fino al 2017 con 2-3,3× misurati (RIPORTATO dal revisore, non letto).
2. **CRITICO, accettato dopo verifica.** ASH (MIT, MICRO 2023, letto da me): "SASH implements speculative execution by
   adapting techniques from Chronos and Time Warp"; e "ASH could be implemented on a multi-FPGA system" (RIPORTATO,
   [PDF](https://people.csail.mit.edu/emer/media/papers/2023.10.micro.ash.pdf)). Time Warp nella simulazione RTL esiste già.
3. **ALTO, accettato.** SPSim proponeva già l'estensione all'RTL; non era "il più vicino".
4. Confermato: FireAxe non ha previsione né ritorno indietro.
5. **ALTO, accettato.** L'esperimento di 3 giorni non bastava: mancano costo delle fotografie e del ritorno indietro
   sulla FPGA, percorsi combinatori tra pezzi nello stesso ciclo, costo di un errore su 8 FPGA; e PicoRV32/Rocket
   piccolo non rappresentano i SoC grandi.
6. **MEDIO.** Candidato 2 vicino a ESSENT (salta i pezzi con ingressi invariati: memoria di un solo stato) e Dedup
   (ASPLOS 2024); memorizzazione di molti stati alla HashLife per l'RTL non trovata, ma cercata poco. **Resta aperto.**

## Esito

- **Candidato 1: non è la luce** (KAIST 2005, ASH 2023). Resta una **tecnica nota** che può servire alla fase 4 per lo
  scambio lento su F2: è ingegneria, non differenza. Va annotata come piano B della fase 4, se Mirco vuole.
- **Candidato 2: aperto**, prova d'arte da completare prima di qualsiasi esperimento.
- **Lezione di metodo (per i prossimi giri):** prima di proporre un esperimento, ogni idea passa dalla ricerca del
  revisore sulla prova d'arte; il mio controllo da solo (poche fonti) non basta.

## Revisore esterno, giro 2: NON PULITO (1 CRITICO, 1 MEDIO, 1 BASSO) e correzioni

1. **CRITICO, accettato dopo verifica: anche il candidato 2 è già stato fatto.** Brevetto Cadence US7979820 "Temporal
   replicant simulation" (depositato 24/10/2005, concesso 12/07/2011, letto da me su
   [Justia](https://patents.justia.com/patent/7979820)): conserva i risultati delle partizioni e li riusa "if an equivalent
   partition (or the same partition) experiences the same input stimulus"; "Subsequent pulses may simply 'replay'
   previously computed results and avoid simulation altogether"; vale anche per "a functional simulator such as an HDL
   simulator" (RIPORTATO).
2. MEDIO: frasi vecchie del candidato 1 segnate SUPERATO al loro posto.
3. BASSO: nome "Mirco" voluto (nome del progetto).

## Esito finale del giro di idee

**Nessuna delle due è la luce.** Entrambe esistono dal 2005 (KAIST e ASH per la previsione; Cadence per il riuso dei
risultati). Restano tecniche note utilizzabili come ingegneria (la previsione può aiutare lo scambio lento su F2).
Prossimo giro, se Mirco dice sì: generare più idee (8-10) e farle passare **tutte** dalla ricerca del revisore sulla
prova d'arte **prima** di proporle, così si arriva con le sole idee sopravvissute.
