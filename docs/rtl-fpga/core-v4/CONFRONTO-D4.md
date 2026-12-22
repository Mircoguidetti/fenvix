# Decisione D4: core di oggi (ISA v2) o core v4, prima delle 30 sintesi (22/12/2026)

Richiesta: `PIANO-v4.md` §11, D4 ("prima delle 30 sintesi si confrontano due numeri, costo del cambio del core e costo delle sintesi in
più"). **Decide Mirco.** Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO.

## 1. La risposta
**Raccomandazione: core v4.** Non fare altre sintesi del core di oggi dopo quella in corso; la prossima è sul core v4.

| Per arrivare a 8 FPGA | Core di oggi | Core v4 (un ciclo alla volta) |
| --- | --- | --- |
| Velocità su Rocket 64 core, 250 MHz (STIMATO) | 32-44 kHz | fino a 49-56 kHz: **da 1,25 a 1,59 volte**; 1,14-1,18 se il compilatore riesce male (§3) |
| lr10, il chip dell'obiettivo: margine sul 3× (sopra 1 ci arriva; STIMATO, caso con meno scambi) | 0,86-1,25 | 0,95-1,97, secondo il compilatore; con le operazioni finite al 60 % del periodo 1,06-1,65 |
| Lavoro che manca (giorni da senior, STIMATI) | 23 | 32,5 |
| Soldi in più del piano | 0 € | circa 10 € (una sintesi, 14,50 € se dura 16 h) |
| Se poi si cambia idea | si rifanno le 30 sintesi: 299 € e 14 giorni | si torna al core di oggi, che resta com'è: si perdono le sintesi fatte fin lì |

**Perché v4, in tre righe:**
1. Il core di oggi, così com'è, non sa scambiare in fretta fra 8 FPGA: leggere i buffer costa circa 2,1 ms per ciclo del chip (STIMATO,
   `contratti/CL.md` §6), cioè meno di 0,5 kHz. Va aggiunto un pezzo che nel core v4 **c'è già ed è provato**.
2. Sul chip dell'obiettivo, nel caso pesante, il core di oggi resta sotto (0,86-0,91). La v4 passa sopra 1 se il compilatore finisce presto
   le operazioni che servono alle altre FPGA.
3. Nel caso peggiore, a parità di clock, la v4 va come il core di oggi, non più piano (§3, riga 100 %).

**Dove la v4 non serve:** chip che stanno in una FPGA sola (PicoRV32, Rocket piccolo). Lì la velocità è la stessa.

## 2. Cosa ha verificato / cosa NON ha verificato
- **Verificato:** conti di `conti-d4/conti_d4.py`, rifatti in modo indipendente in `conti_d4.awk` (stesse righe, `conti-d4/risultato.txt`). Gli
  ingressi vengono da misure e stime già nel repository; niente è stato rimisurato. MISURATI: VCPL 4.450-5.040 (compilatore, A2),
  scambio dentro la macchina 380-787 cicli (RTL v4 in Verilator), latenze e bande di una FPGA (3a).
- **NON verificato, serve lavoro gratis:** in che punto del periodo finiscono le operazioni che servono alle altre FPGA. È il numero che decide quanto
  guadagna la v4 (§3). Si misura con il compilatore, prima di scriverlo tutto (§6, passo 1).
- **NON verificato, serve la sintesi:** area e clock dei due core. **Il core v4 non è mai stato sintetizzato**, nemmeno con la stima gratis di Yosys.
- **NON verificato, serve lr10:** il suo FNX-IR non c'è. I suoi scambi sono quelli del 64 core × 3,32 (STIMATO, R5) e il suo VCPL è quello del 64 core
  con lo stesso carico per core (320 core per FPGA). Le due colonne valgono se A2 toglie a lr10 la stessa parte di scambi che toglie al 64 core;
  se non toglie niente il trasporto sale da 6,0-11,3 a 13,2-22,3 µs e tutti e due i core stanno peggio.
- **NON verificato:** 8 FPGA insieme; il trasporto (3,56-7,51 µs) è STIMATO da una FPGA.
- I giorni sono da senior e STIMATI. I lavori dello stesso tipo fatti finora sono finiti molto prima (contratto v4: 2,5 g stimati, circa
  5 ore e mezza; core v4: 18 g stimati, mezza giornata). Vale per tutti e due i core, quindi non cambia la scelta.

## 3. La velocità
Il conto vecchio (ISA §9, prima della revisione 4.1) diceva da 1,18 a 1,42 volte e contava solo il trasporto. Lo scambio dentro la macchina lo paga
anche il core di oggi, e per intero, perché lo fa dopo il calcolo. La v4 lo fa mentre calcola. Per questo il guadagno sale.

**Cosa si confronta:** il core di oggi **con** uno scambio veloce uguale a quello della v4 (il pezzo da aggiungere) contro la v4 con V = 1.

| Rocket 64 core, 8 FPGA, 250 MHz (STIMATO) | Core di oggi | v4, tutto nascosto | Rapporto |
| --- | --- | --- | --- |
| VCPL 4.450, scambio leggero (X 1.287 cicli) | 43,7 kHz | 55,8 kHz | 1,28 |
| VCPL 4.450, scambio pesante (X 2.682) | 35,1 | 55,8 | 1,59 |
| VCPL 5.040, scambio leggero | 39,6 | 49,3 | 1,25 |
| VCPL 5.040, scambio pesante | 32,4 | 49,3 | 1,52 |

Il conto somma trasporto e scambio dentro la macchina, che in parte si sovrappongono (le righe passano in tutti e due). Togliendo le righe contate due volte
i rapporti sono 1,19-1,50.

**Il compilatore decide quanto se ne prende.** Con V = 1 lo scambio si nasconde se le operazioni che servono alle altre FPGA finiscono
presto; il resto del periodo si riempie con quelle locali.

| Le operazioni per le altre FPGA finiscono al | 40 % | 60 % | 80 % | 100 % del periodo |
| --- | --- | --- | --- | --- |
| Guadagno sul 64 core | 1,25-1,59 | 1,25-1,35 | 1,14-1,18 | 1,00 |

**lr10** (margine sull'obiettivo di 27,81 kHz, 250 MHz, STIMATO con i limiti di §2):

| | Core di oggi | v4, 40 % | v4, 60 % | v4, 80 % |
| --- | --- | --- | --- | --- |
| scambio leggero | 1,15-1,25 | 1,77-1,97 | 1,55-1,65 | 1,32-1,42 |
| scambio pesante | **0,86-0,91** | 1,20-1,24 | 1,06-1,11 | 0,95-1,00 |

Con lo scambio pesante di lr10 X vale 5.442 cicli, più di un periodo intero: con V = 1 non si nasconde mai tutto. Il passo dopo è V = 2 (5 + 2 giorni di
compilatore, `PIANO-v4.md`, più il core): fino a 1,77-2,01.

## 4. Cosa manca, lavoro per lavoro (giorni da senior, STIMATI)
| Lavoro | Oggi | v4 | Motivo |
| --- | --- | --- | --- |
| Scambio avviato dalla FPGA nella CL (PCIM: scrive e legge la memoria dell'host) | 5 | 5 | serve a tutti e due e non esiste: la CL di oggi passa solo da XDMA e BAR4. L'attacco alla shell già fatto, simile, era stimato 3,75 g; qui ci sono in più bandierine, crediti e una shell finta con la memoria dell'host |
| Scambio veloce dentro il core di oggi (raccolta dai core, consegna nei registri, fine del ciclo quando tutto è arrivato) | 5 | 0 | nella v4 c'è. Per il core di oggi si riusano raccolta e consegna della v4: 1 + 1,5 di adattamento, 1 di controllo, 1,5 di prove e revisione |
| Tabelle dei lotti nel compilatore di oggi | 1 | 0 | nel caricatore v4 ci sono; qui si adattano |
| Attacco del core v4 alla shell | 0 | 2 | stessa CL e stesso ponte: cambiano la mappa e i registri della corsa. Il core di oggi è già attaccato |
| Compilatore v4 | 0 | 10 | `PROGETTO-core-v4.md` §4 |
| Programma host | 11,5 | 14,5 | 10,5 del piano (fase 4) + circa 1 di "corri da solo". Con la v4: + 0,5 ingressi e uscite a lotti, + 0 corsa e fermata (prendono il posto di "corri da solo"), + 0,5 posti che cambiano a ogni ciclo, + 1 caricatore in C, + 1 prove e revisione |
| Comandi AWS da rifare per il core nuovo | 0,5 | 1 | anche il core di oggi cambia, con lo scambio veloce |
| **Totale** | **23** | **32,5** | la v4 costa 9,5 giorni in più, 0 € |

**Le sintesi** (tutte in `PIANO-v4.md`; 9,97 € l'una a 11 ore, da 5,44 € a 6 ore a 14,50 € a 16 ore):
- fase 3, 30 sintesi: 299 € per tutti e due i core. **Quella in corso non è persa:** ALU, banco dei registri e rete sono gli stessi nella v4;
- fase 4, 20 sintesi: 199 € per tutti e due;
- se si fanno le 30 sul core di oggi e poi si passa alla v4: altri 299 € e 14 giorni; se si passa durante la fase 4, anche fino a 199 €;
- passare adesso costa una sintesi in più, circa 10 €.

Anche restando sul core di oggi parte delle 30 sintesi va rifatta: lo scambio veloce cambia il circuito.

## 5. Cosa può cambiare la risposta: i numeri della prima sintesi
La sintesi in corso è sul core di oggi, 64 core. Righe `FNX|tempi`, `FNX|percorso`, `FNX|util_cl` di `P10-kit-sintesi-piano.md`.

| Numero | Se viene così | Cosa cambia |
| --- | --- | --- |
| **Clock** (WNS) **e percorso peggiore**: il numero che conta di più | percorso in ALU, banco o rete | niente: la correzione vale per tutti e due i core |
| | percorso che nella v4 non c'è (buffer degli `XSEND`, preparazione) | a favore della v4 |
| | clock vero più basso, per tutti e due | il guadagno cala ma resta: 1,16-1,38 a 125 MHz, 1,21-1,51 a 200 (tutto nascosto) |
| **Posto rimasto nella CL** (BRAM e LUT) | meno di 152 BRAM libere con 64 core (88 delle tabelle e 64 di cassette e code, STIMATO, `PROGETTO-core-v4.md` §2.1) | la v4 non ci sta con le misure di oggi: tabella della consegna da 1.024 voci (24 BRAM in meno) o meno core. Le 88 delle tabelle servono anche al core di oggi, quando gli si aggiunge lo scambio veloce |
| **Ore di una sintesi** | 6 o 16 invece di 11 | 30 sintesi costano 163 o 435 €: più è lenta, più conviene non rifarle |

**Quello che ribalterebbe la scelta non lo dice questa sintesi, ma la prima sul core v4:** a pari compilatore la v4 perde se il suo clock scende sotto
157-201 MHz mentre il core di oggi fa 250. I punti a rischio sono due e nella v4 hanno già registri regolabili: il segnale che ferma tutti i core insieme e la
strada raccolta → core. Per questo si fa **una** sintesi della v4 prima delle altre 29.

## 6. Cosa fare, in ordine, se Mirco dice sì
1. **Misurare dove finiscono le operazioni per le altre FPGA** sul Rocket a 64 core: 1-2 giorni (il FNX-IR del 64 core va rigenerato), 0 €. Al 60 % o prima: si scrive il compilatore. Dopo l'80 %: il
   guadagno con V = 1 è piccolo e si decide se andare a V = 2.
2. **Attaccare il core v4 alla shell** e stimare l'area con Yosys: 2 giorni, 0 €. Si può fare insieme al passo 1.
3. **Una sintesi del core v4:** circa 10 €, dentro il tetto già dato da Mirco di 5 sintesi e circa 75 € (`P10-kit-sintesi-piano.md`); il comando lo lancia Mirco.
4. Se clock e posto tornano: compilatore v4 e scambio PCIM, poi le altre sintesi.

**Piano B:** se la v4 perde troppo clock o non ci sta, si torna al core di oggi, che non è stato toccato, e gli si danno raccolta e consegna della v4 (5 giorni). Si perdono
2-3 giorni e una o due sintesi (10-29 €).

**Se Mirco dice no:** si resta sul core di oggi; prima delle sintesi va comunque aggiunto lo scambio veloce (5 giorni), altrimenti le 30 sintesi sono di un core che
su 8 FPGA non si può usare.
