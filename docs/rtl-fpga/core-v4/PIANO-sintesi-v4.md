# Sintesi di prova del core v4 (piano, 23/12/2026)

**Richiesta.** Mirco, 23/12 07:28 UTC, sulla scheda: "Sì, core v4 con sintesi di prova" (preparo la sintesi a 0 €, poi la lancia Mirco, 9-20 €; se il clock è sotto il 95 % della strada B si fa la B). È il passo 1 di
`CONFRONTO-D4.md` §5; il passo 2 (la sintesi) lo lancia Mirco. Io non lancio niente su AWS.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato nel codice:** il ponte di oggi (`fase3/rtl/fnx_cl.sv`) parla con la macchina solo con la porta dell'host e la traccia, che nel core v4 sono uguali di forma; il kit AWS al commit `c0671419` legge tutti i
  `design/*.sv` e `*.v` e fa `synth_design` senza cambiare i nomi (gerarchia "rebuilt", quella predefinita).
- **NON verificato, e gratis non si può:** che Vivado legga il codice della v4, quanto dura, il clock, il posto vero. Li dice la corsa.
- **NON verificato:** la sintesi del core di oggi. Al 23/12 mattina nel repository non c'è un risultato.

## 1. La domanda a cui la corsa deve rispondere
Il clock della v4 è almeno il 95 % di quello della B? (`CONFRONTO-D4.md` §5 passo 2, ogni clock conta al più 250 MHz.) Servono tre numeri dalla stessa corsa: il clock di tutta la v4, il clock dei soli pezzi che la B
avrebbe uguali, e per ogni pezzo il suo percorso peggiore, per sapere cosa correggere.

## 2. Come si attacca: il ponte non cambia
`fnx_cl.sv` e il top di AWS `fnx_cl_f2.sv` della fase 3 si usano **così come sono**. Al posto di `fnx_macchina` si mette un modulo con lo stesso nome e le stesse porte, scritto qui, con dentro `fnx4_macchina` e l'anello:

```
 shell AWS ── fnx_cl_f2.sv ── fnx_cl.sv ── fnx_macchina (nuovo: fnx4_per_cl.sv)
 (non cambia)  (non cambia)    (non cambia)     ├─ fnx4_macchina, 8 × 8 core, L 14, W 16.384 (non cambia)
                                                └─ fnx4_anello: righe in uscita → fila → righe in arrivo
                                                               crediti in uscita → fila → crediti in arrivo
```
- **Perché così.** Le due sintesi (core di oggi e v4) hanno shell e ponte identici: le differenze di clock vengono solo dal core. E il ponte è già provato (P9).
- **Cosa resta scomodo.** I registri diretti dell'OCL arrivano a 16 dei 21 registri della macchina v4: gli altri passano dall'accesso indiretto, che c'è già. Il ponte crede che ogni indirizzo di macchina che finisce per 1 sia
  l'`avvio` e lo rifiuta se una scrittura PCIS non è finita: rifiuta anche qualche scrittura innocua, mai il contrario. Per la prova va bene; il contratto della CL v4 si scrive con la CL vera (PCIM, passo 3 di D4).
- **L'anello.** Con le porte ferme a zero il sintetizzatore toglie raccolta e consegna. L'anello rimanda alla FPGA quello che manda, con un registro in entrata, una fila da 32 righe e un registro in uscita. `tx_pronto` e `cr_pronto`
  dipendono davvero da quanto è piena la fila, così resta anche la logica che ferma le uscite. Le righe per l'host (`tx_a` = 255) non hanno nessuno che le prenda: l'anello le butta, le conta e restituisce il credito.
  Tre registri nella zona 6 della macchina: freno (cicli fra una riga e l'altra, per riempire la fila nelle prove), righe passate, righe per l'host. È logica solo della prova.
- **Due parametri diversi da quelli di partenza:** DT = 2 e DP = 3 (erano 1 e 2). Sono i registri fra raccolta e core e fra passo e core: con 64 core sparsi sul chip un registro solo per verso è poco. Costano al più 5 cicli
  per Vcycle, solo quando lo scambio decide la durata (su 749-1.401 cicli: meno dello 0,7 %), e le prove del core coprono già DT 1-3 e DP 1-12. *Deciso da Claude, da rivedere.*

## 3. Prove gratis
1. **La CL v4 fa girare un programma vero**, con il banco di P9 (shell finta e programma dell'host in C, da fuori). La v4 non vuole lotti di una FPGA verso sé stessa, quindi si usa un programma **a specchio**: 2 FPGA con programma
   e stato uguali che si scambiano lotti uguali. Ognuna riceve quello che ha mandato, cioè proprio quello che fa l'anello. Il modello C++ ne fa 2, la CL ne fa 1, e lo stato deve essere uguale dopo ogni corsa: registri, memorie,
   cassette, letti con XDMA. Programmi a caso densi, taglie piccole con molti semi e 8 × 8 con le misure della sintesi, freno basso e alto, comandi vietati.
2. **Guasti messi apposta** nell'adattatore e nell'anello: le prove devono accorgersene.
3. **Lint** del top con i file veri di AWS, e lettura con Yosys: è un secondo lettore del codice prima di Vivado.
4. **I rapporti** girano in un Tcl vero con i comandi di Vivado finti. Ogni registro e memoria del progetto (elenco preso da Yosys) deve finire in un pezzo, e in uno solo.
5. **I comandi AWS** con `aws` finto e la macchina finta, come in P10.

## 4. I rapporti pezzo per pezzo
Un percorso va da un registro (o memoria) a un altro. Ogni registro sta in un pezzo, riconosciuto dal nome. Un percorso conta **"solo v4"** se parte o arriva in un pezzo che la B non avrebbe; se no è **"comune"**.

| Pezzo | Cosa | Se il percorso arriva qui | Se il percorso parte da qui |
| --- | --- | --- | --- |
| ponte, porta | CL, registri della macchina, risposte all'host | comune | comune |
| stato | fermo / preparazione / corsa / scolo (oggi c'è uguale) | solo v4 | comune |
| passo | tempo, agenda, pause, crediti, fermata | solo v4 | solo v4 |
| emissione | programma, coda, istruzione in testa, zone doppie | solo v4 | comune (l'istruzione in testa va a banco e stadi come oggi) |
| banco, alu, stadi, memoria, rete | come nel core di oggi | comune | comune |
| cassetta | la memoria degli arrivi e il suo valore letto | solo v4 | solo v4 |
| coda | la coda degli `XSEND` | solo v4 | solo v4 |
| raccolta, consegna | i lotti | comune | comune |
| anello | solo della prova | comune | comune |

- Nel dubbio un pezzo conta "solo v4": così l'errore va contro la v4, mai a suo favore. Per esempio la B avrebbe anche lei una coda che parla con la raccolta. Se la decisione dipende da una riga così, si guarda quel percorso.
- Per ogni pezzo di arrivo: il peggiore comune e il peggiore solo v4, con da dove a dove, livelli di logica e MHz. Poi due righe finali: clock della v4 (il minimo di tutto quello che sta nella nostra CL) e clock dei pezzi comuni.
- **Limite dichiarato:** Vivado lavora prima sui percorsi peggiori; quando uno resta fuori, gli altri possono non essere tirati al massimo. I numeri dei pezzi sono quindi minimi, non il meglio possibile.
- L'area per pezzo esce da `report_utilization -hierarchical` sulla stessa corsa.

## 5. I comandi AWS
Copie di quelli di P10 (`fase3/aws`, rivisti in 4 giri), fatte da un programma che applica sostituzioni scritte e controllate: se l'originale cambia, il programma si ferma e lo dice. Cambia solo questo:
- niente simulazione XSIM (il ponte è lo stesso della corsa di P10; qui la domanda è il clock): fino a 180 min in meno;
- etichetta, allarme e cartella propri (`core-v4-sintesi`, `fnx-v4-…`), così le due corse non si toccano;
- elenco dei file; rapporti della §4, con 60 minuti al massimo invece di 35;
- tetto: 5 file + 30 kit + 2 CL + 960 build + 60 rapporti = 1.057 min, + 7 dei `timeout -k`, + 15 di avvio, + 21 di margine = **1.100 min** (P10: 1.260).

Costo (0,94 €/h, conto di P10): tipico 9 h, circa 8-9 €; al tetto (1.115 min) circa 17 €. Sta nei 9-20 € già detti a Mirco e nelle 5 sintesi approvate.

## 6. Area con Yosys
Ogni pezzo da solo, con le sue porte libere (così niente viene tolto): core, raccolta, consegna e passo con 64 core, nodo, anello, macchina senza core. Somma per 64 core e confronto con `fase3/aws/risultati/stima-yosys.txt`, stesse
opzioni. Yosys non è Vivado: serve a sapere se ci sta, prima di spendere. **Soglia:** se LUT o BRAM superano il 70 % del chip mi fermo e riduco le tabelle della consegna prima di dare i comandi.

## 7. Stima (senior) e piano B
| Lavoro | Giorni | Perché |
| --- | --- | --- |
| Adattatore e anello | 0,25 | il ponte non cambia: 150-200 righe nuove |
| Prove della CL (banco, specchio, guasti) | 0,75 | è la parte lunga: caricamento con XDMA, confronto dello stato, 8 × 8 |
| Rapporti pezzo per pezzo e loro prova | 0,5 | Vivado qui non c'è: si prova con comandi finti |
| Comandi AWS e prove | 0,5 | copie controllate, senza XSIM |
| Yosys | 0,25 | |
| Revisioni | 0,5 | |
| **Totale** | **2,75** | in D4 erano 3: il ponte riusato toglie un quarto di giorno |

**Se va male:**
- *Vivado non legge il codice:* la corsa finisce in meno di un'ora (circa 1 €), si corregge e si rilancia. Prima lo leggono Verilator e Yosys, quindi è poco probabile.
- *La v4 sta sotto il 95 %, non ci sta o supera le 16 ore:* un tentativo solo sul pezzo indicato dai rapporti (altri registri con DP e DT, o la logica di quel pezzo), poi la strada B (`CONFRONTO-D4.md` §5).
- *Il pezzo peggiore è comune* (per esempio la porta dell'host che arriva a tutti i core in un ciclo): non cambia la scelta fra v4 e B, e si corregge uguale per tutte e due.

## 8. Revisione
