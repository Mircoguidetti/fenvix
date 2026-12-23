# O8: piano della misura A1 (22/12/2026)

**Cosa vendiamo e a chi** (riga di riferimento, `../PIANO-v4.md` r. 36-38): ore di simulazione RTL più veloci di
Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

**Da dove viene:** decisione D5 di Mirco del 18/12 (`../PIANO-v4.md` r. 829), punto aperto A1 di
`../n4-memoria/N4-MEMORIA.md` §5. **Domanda:** se le memorie del chip stanno insieme in 1 core su N (N 4 e N 8), quanto
cresce il VCPL, e quanto resta del guadagno di core per FPGA (da 266 a 420, da 320 a 504, STIMATO in N4)?

## Cosa esiste già (cercato il 22/12, prima di cominciare)

- Nessuna compilazione con le memorie in 1 core su N: cercato "O8", "1 su 4", "1 core su", "concentra" in `docs/`,
  `lab/` e nel `git log` di tutti i rami. Ci sono solo i conti di N4 (`n4-memoria/conti_n4.py`).
- I numeri di confronto ci sono e **non si rifanno come misura nuova**: 64 core, 8 FPGA, k 256: VCPL 2.927; k 96: 5.135;
  k 80: 6.084 (`fase2/risultati/`); Gemmini 16×16 k 80: 3.969 (`n4-memoria/risultati/`). I primi due con lo stesso k si
  ripassano solo come controllo che lo strumento nuovo parta dallo stesso punto.

## Come

1. FNX-IR identici a quelli di N4: convertitore del commit 924dc4a9 (quello di oggi è cambiato con 5b6af70b), FIRRTL
   salvati in `n4-memoria/generati/`, sha256 `8c776d27…` (64 core) e `028ab908…` (Gemmini).
2. Compilatore della fase 2 usato da fuori (`lab/rtl-fpga/o8-memorie/o8.py`): nel processo si sostituisce la divisione
   in core. Nessun file del compilatore cambia. KaHyPar divide come oggi, poi le memorie vanno, intere, negli
   M = k / N core con memoria (quello che propone N4).
   *(Tolto dopo il giro 1: un secondo modo, `vicini`, che rifaceva la divisione intorno alle memorie. Aveva un difetto
   (rilievo alto di tutti e due i revisori) e non serve: il primo modo ha già un costo vicino a zero. Tolta anche la
   variante con i posti liberi, per lo stesso motivo.)*
3. I core con memoria sono a posti **fissi** sul toro: la FPGA si sintetizza una volta sola, non chip per chip.
4. La ricerca dei posti di oggi è rifatta con i costi per differenza, solo per fare più in fretta: deve dare le stesse
   scelte (`prove.py`, e il posto di ogni memoria uguale a `n4-memoria/risultati/*.memorie.tsv`).
5. Corse (0 €, questa macchina). **Semi di KaHyPar: 8 per Gemmini a k 80, 3 per il 64 core**, gli stessi per ogni forma.
   Il seme della divisione fra FPGA resta 1. **Regola, scritta prima di vedere i numeri:** si confrontano le mediane; una
   differenza più piccola della variazione della forma di oggi fra un seme e l'altro si scrive "non distinguibile".
   - **le 4 previste:** 64 core k 256 e Gemmini k 80, con N 4 e N 8; più N 2, il piano B già scritto;
   - **effetto totale al carico di lr10:** sul 64 core si danno a ogni core tante operazioni quante ne avrebbe lr10.
     Senza O8 k 80 e k 96 (lr10 a 266 e 320 core per FPGA); con N 4 e N 8 k 126 e k 151 (420 e 504); con N 2 k 120 e
     k 144 (400 e 480). È un **modello del carico**, non un guadagno del 64 core: quello sta già nei 266 core di oggi.
     Accanto, k 126 e k 151 senza vincolo, per separare il costo di O8 dal fatto di avere più core;
   - **effetto totale sui due chip veri, a FPGA piena:** il k migliore entro 266 core senza O8 contro il migliore entro
     420 con O8. Per Gemmini, che sta in 1 FPGA, anche quante copie ci stanno.
6. **Conto finale:** velocità = f / (VCPL + f · t_x) (la formula di `fase2/NUMERI.md` §1), con f 250 MHz e t_x 0, 2 e
   10 µs (t_x non è misurato su 8 FPGA). Per Gemmini, 1 FPGA, solo t_x 0. Rifatto in awk.
7. **Prove che il numero è di un programma giusto:** il modello C++ (`fase2/modello`) corre i programmi con O8 e a ogni
   ciclo lo stato è uguale all'interprete della fase 1; `LLD` e `LST` letti dal programma finito stanno solo nei core con
   memoria.

## Cosa si dichiara accanto ai numeri

- Il confronto è fra programmi ISA v1 (2.048 registri insieme), come i numeri di N4. Con le regole di oggi (1.792 per i
  calcoli, 256 per la rete) Gemmini a k 80 non passa già **senza** O8 (`compila_v2.py`): per ogni forma si contano quindi
  anche i registri che servirebbero nelle due parti.
- Il posto delle memorie si decide prima del calendario, quindi il modo di metterle vale per il core di oggi e per il
  v4. I VCPL sono del compilatore di oggi: quello per il v4 non c'è.
- N4 §5 chiede di rifare la prova su lr10 quando ci sarà il suo FNX-IR: resta da fare (A3).
- I core per FPGA (266, 320, 420, 504) restano STIMATI finché non c'è la sintesi.

## Cosa si decide con i numeri, e piano B

N lo sceglie Mirco: qui si portano i numeri e una raccomandazione. Se il VCPL cresce più di quanto si guadagna con i core
in più: 1 core su 2 (400 / 480 core per FPGA), poi le memorie piccole in BRAM nei core senza URAM (N4 §5).

**Stima (STIMATO):** 3-5 h: 1 h strumento e prove, 1-2 h di macchina, 1-2 h documento e revisioni. Motivo: la voce "1-1,5
g" di N4 §5 comprende la modifica vera del compilatore, che qui non si fa.
