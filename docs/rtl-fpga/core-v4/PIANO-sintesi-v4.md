# Sintesi di prova del core v4 (piano, 23/12/2026)

**Richiesta.** Mirco, 23/12 07:28 UTC, sulla scheda: "Sì, core v4 con sintesi di prova" (preparo la sintesi a 0 €, poi la lancia Mirco, 9-20 €; se il clock è sotto il 95 % della strada B si fa la B). È il passo 1 di
`CONFRONTO-D4.md` §5; il passo 2 (la sintesi) lo lancia Mirco. Io non lancio niente su AWS.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato nel codice:** il ponte di oggi (`fase3/rtl/fnx_cl.sv`) parla con la macchina solo con la porta dell'host e la traccia, che nel core v4 sono uguali di forma; il kit AWS al commit `c0671419` legge tutti i
  `design/*.sv` e `*.v` e fa `synth_design` senza cambiare i nomi (gerarchia "rebuilt", quella predefinita).
- **Verificato con prove** (`lab/rtl-fpga/core-v4-shell`, tutte rifacibili con i comandi del suo `LEGGIMI.md`): i punti 1-5 di §3 e l'area di §6.
- **NON verificato, e gratis non si può:** che Vivado legga il codice della v4, quanto dura, il clock, il posto vero. Li dice la corsa.
- **NON verificato:** la sintesi del core di oggi. Al 23/12 mattina nel repository non c'è un risultato.

## 1. La domanda a cui la corsa deve rispondere
Il clock della v4 è almeno il 95 % di quello della B? (`CONFRONTO-D4.md` §5 passo 2, ogni clock conta al più 250 MHz.) Servono, dalla stessa corsa, il percorso peggiore di ogni pezzo, diviso fra
quello che ha solo la v4 e quello che la B avrebbe uguale. La regola che ne tira fuori sì o no è in §4.

## 2. Come si attacca: il ponte non cambia
`fnx_cl.sv` e il top di AWS `fnx_cl_f2.sv` della fase 3 si usano **così come sono**. Al posto di `fnx_macchina` si mette un modulo con lo stesso nome e le stesse porte, scritto qui, con dentro `fnx4_macchina` e l'anello
(`SENZA_MEM` è `MEM_MASK` al contrario; `o_corre`, `o_ciclo` e `t_xslot`, che la v4 non ha, servono solo al banco e il top li lascia scollegati):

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
  dipendono davvero da quanto è piena la fila, così resta anche la logica che ferma le uscite. Le righe per l'host (`tx_a` = 255) non hanno nessuno che le prenda: l'anello le butta, le conta e restituisce il credito
  con il numero che portano. Quel numero lo sceglie chi carica: le prove ci scrivono il numero locale del lotto (il caricatore di oggi ci mette quello globale, e il credito andrebbe a un altro lotto). I crediti delle righe per l'host
  passano prima; gli altri aspettano nella loro fila.
  Tre registri nella zona 6 della macchina: freno (cicli fra una riga e l'altra, per riempire la fila nelle prove), righe passate, righe per l'host. È logica solo della prova.
- **Due parametri diversi da quelli di partenza:** DT = 2 e DP = 3 (erano 1 e 2). Sono i registri fra raccolta e core e fra passo e core: con 64 core sparsi sul chip un registro solo per verso è poco. Costano al più 5 cicli
  per Vcycle, solo quando lo scambio decide la durata (su 749-1.401 cicli: meno dello 0,7 %), e le prove del core coprono già DT 1-3 e DP 1-12. *Deciso da Claude, da rivedere.*
  Un registro in più serve solo se resta un registro: Yosys ne trasformava alcuni in una memoria a scorrimento (`SRL16E`), che sta in un punto solo. Nel codice del core: `r_fine` ha il reset (così non può diventarlo: in Yosys
  gli SRL del passo sono 0, erano 2); `togli` e `testa` della raccolta hanno `shreg_extract = "no"`, che Vivado rispetta (UG901) e Yosys no: per questi due la conferma la dà la corsa. Il funzionamento non cambia: 292 casi del core,
  0 errori (`prove4.py --veloce`).

## 3. Prove gratis
1. **La CL v4 fa girare un programma vero**, con la shell finta di P9 e le letture e scritture dell'host in C di P9 (da fuori); avvio e attesa sono nuovi, perché nella v4 l'avvio porta il numero di corsa e una corsa fa N Vcycle.
   Lo stato (registri, memorie, cassette) si legge con XDMA e deve essere uguale al modello C++ dopo ogni corsa. Due tipi di programmi, a caso e densi:
   - **a specchio:** la v4 non vuole lotti di stato di una FPGA verso sé stessa, quindi il modello fa 2 FPGA con programma e stato uguali che si scambiano lotti uguali, e la CL ne fa 1. Ognuna riceve quello che ha mandato, cioè
     proprio quello che fa l'anello. Qui la fermata non ci può essere (nasce in una FPGA sola);
   - **con 1 FPGA e la fermata,** che va a sé stessa e all'host: maschera a zero e maschera che ferma la corsa, uscite verso l'host.
   Taglie piccole con molti semi, 8 × 8 con le misure della sintesi, freno basso e alto, comandi vietati. L'anello si prova anche da solo, con righe e crediti a caso.
2. **Guasti messi apposta** nell'adattatore e nell'anello: le prove devono accorgersene.
3. **Lint** del top con i file veri di AWS, e lettura con Yosys (`read_slang`: `read_verilog -sv`, usato per il core di oggi, sulla v4 dà errore o toglie pezzi senza dirlo): è un secondo lettore del codice prima di Vivado.
4. **I rapporti** girano in un Tcl vero con i comandi di Vivado finti. Ogni registro e memoria del progetto (elenco preso da Yosys) deve finire in un pezzo, e in uno solo, anche con i nomi che Vivado dà alle macchine a stati (`FSM_…`).
5. **I comandi AWS** con `aws` finto e la macchina finta, come in P10.

I conti di ogni prova si rileggono lanciandola; nessuno è copiato qui.

## 4. I rapporti pezzo per pezzo e la regola
Un percorso va da un registro (o memoria) a un altro. Ogni registro sta in un pezzo, riconosciuto dal nome. Dai due pezzi viene la classe del percorso, nell'ordine:
1. **prova:** parte o arriva nell'anello. Non esisterà in nessuna strada: si stampa e non conta.
2. **host:** parte dal ponte, o arriva nel ponte o nelle risposte all'host. È uguale in tutte le strade e si corregge uguale (un registro in più, a motore fermo): si stampa e non conta per la scelta.
3. **solo v4:** parte da passo, cassetta o coda, o arriva in stato, passo, emissione, cassetta o coda. Anche tutto quello che i nomi non riconoscono.
4. **comune:** il resto, cioè banco, ALU, stadi, memoria, rete, errori, raccolta e consegna.

| Pezzo | Cosa |
| --- | --- |
| ponte / porta | la CL di P9 / i registri della macchina e le risposte all'host |
| stato / passo | fermo, preparazione, corsa, scolo (oggi c'è uguale) / tempo, agenda, pause, crediti, fermata |
| emissione | programma, fila, istruzione in testa, zone doppie. Da qui a banco e stadi la strada è quella di oggi: comune |
| banco, alu, stadi, memoria, rete, errori | come nel core di oggi |
| cassetta / coda | gli arrivi / gli `XSEND` da mandare |
| raccolta / consegna / anello | i lotti che escono / che entrano / solo della prova |

Nel dubbio un percorso conta "solo v4", cioè contro la v4: per esempio la B avrebbe anche lei una coda che parla con la raccolta.

**La regola** (è quella di D4, scritta in modo che non possa dare 100 % per sbaglio). Ogni clock conta al più 250 MHz:
- S = peggiore "solo v4"; C = peggiore "comune"; O = core di oggi fuori dal buffer degli `XSEND`, se la sua corsa lo dice, se no 250.
- **Conto di D4:** min(S, C) / min(C, O). **Conto severo:** S / O.
- Tutti e due almeno 95 %: v4. Tutti e due sotto: si corregge il pezzo peggiore una volta, poi B.
- **Uno sì e uno no: incerto.** Vuol dire che un pezzo comune va più piano del core di oggi e nasconde la differenza. Il conto lo fa `core-v4-shell/regola.py`. Esempio: S 125, C 120, O 240: il conto di D4 dà 100 %, quello severo 52 %. Allora il tentativo di D4 si usa per
  correggere quel pezzo comune e rifare la sintesi, e si guarda di nuovo.

- **Controllo per un'altra strada, nella stessa corsa:** i 20.000 arrivi peggiori, messi in classe uno per uno. Se lì c'è un percorso peggiore di quello trovato cercando pezzo per pezzo, vale quello, e il rapporto lo dice.
- **Limite dichiarato:** Vivado lavora prima sui percorsi peggiori; quando uno resta fuori, gli altri possono non essere tirati al massimo. I numeri dei pezzi sono quindi minimi, non il meglio possibile: per questo c'è il conto severo.
- Per ogni pezzo di arrivo si stampano il peggiore comune e il peggiore solo v4: da dove a dove, livelli di logica, MHz.
- L'area per pezzo esce da `report_utilization -hierarchical` sulla stessa corsa.

## 5. I comandi AWS
Copie di quelli di P10 (`fase3/aws`, rivisti in 4 giri), fatte da un programma che applica sostituzioni scritte e controllate: se l'originale cambia, il programma si ferma e lo dice. Cambia solo questo:
- niente simulazione XSIM (il ponte è lo stesso della corsa di P10; qui la domanda è il clock): fino a 180 min in meno;
- etichetta, allarme e cartella propri (`core-v4-sintesi`, `fnx-v4-…`), così le due corse non si toccano;
- elenco dei file; rapporti della §4, con 60 minuti al massimo invece di 35;
- tetto: 5 file + 30 kit + 2 CL + 960 build + 60 rapporti = 1.057 min, + 7 dei `timeout -k`, + 15 di avvio, + 21 di margine = **1.100 min** (P10: 1.260).

Costo (0,94 €/h, conto di P10): tipico 9 h, circa 8-9 €; al tetto (1.115 min) circa 17 €. Sta nei 9-20 € già detti a Mirco e nelle 5 sintesi approvate.

## 6. Area con Yosys
Ogni pezzo da solo, con le sue porte libere (così niente viene tolto): core, raccolta, consegna e passo con 64 core, nodo, anello. Somma per 64 core. Il ponte e i registri della macchina escono dalla differenza fra la CL intera
2 × 2 e la somma dei suoi pezzi, che è anche il controllo della somma. Il core di oggi si rifà con lo stesso lettore
(`read_slang`), perché il numero di P10 viene da un altro. Yosys non è Vivado: serve a sapere se ci sta, prima di spendere.

**Risultato** (`core-v4-shell/risultati/stima-yosys.txt`, MISURATO con Yosys, per Vivado STIMATO): **ci sta.** 8 × 8 core vogliono 1.429,5 BRAM36, l'85,1 % delle 1.680 libere con la shell (STIMATO, D4), e circa 144.000 LUT, l'11 % del
chip. Controllo: la CL 2 × 2 intera ha 169,5 BRAM36, la somma dei pezzi 169,5; di LUT 403 in più, il ponte e i registri. Il core di oggi vuole 1.280 BRAM36 (76 %) e 342.000 LUT. **Soglia: 90 %.** Sopra, prima dei comandi, coda e cassetta passano nelle LUT (64 BRAM in meno, circa 250 LUT in più per core), come servirà comunque per lr10.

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
- *Il pezzo peggiore è nella porta dell'host* (arriva a tutti i core in un ciclo): non conta per la scelta e si corregge con un registro, uguale per tutte le strade.
- *Il pezzo peggiore è comune:* regola "incerto" di §4.

## 8. Revisione
Ogni giro: skill gstack completa più un revisore esterno nuovo (un'altra istanza di Claude, solo file e domanda). Critici/alti/medi/bassi.

| Giro | Cosa | gstack `plan-eng-review` | Esterno | Dopo |
| --- | --- | --- | --- | --- |
| 1 | questo piano | 0/1/3/4 | 0/1/3/1 | NON PULITO. I due alti sono lo stesso punto: con anello e porta dell'host fra i "comuni" la regola poteva dare 100 % per costruzione. Corretto in §4, con gli altri |
