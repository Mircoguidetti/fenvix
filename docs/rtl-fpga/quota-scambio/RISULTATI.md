# Quanto scambio si nasconde con un ciclo alla volta (V = 1): risultati (22/12/2026)

**Risposta: sì, il 15 % si recupera, ma non basta mettere in ordine: bisogna anche spargere bene fra i core il lavoro che serve alle altre FPGA.** Sul Rocket a 64 core diviso su 8 FPGA il periodo passa
da 6.328-6.918 cicli a **4.679-4.696** con il trasporto lento e da 5.340-5.930 a **4.163-4.643** con quello veloce: da 1,23 a 1,47 volte più veloce. Torna circa quanto il solo calcolo di oggi (4.450-5.040).
**Da dove viene:** lo scambio si nasconde per il 78-98 % (lento) e il 90-100 % (veloce); il resto del guadagno è calcolo più corto, perché la divisione nuova è anche migliore.
**Quanto resta perso:** contro la stessa divisione con lo scambio che non pesa, il 15 / 1 / 13 % col trasporto lento e il 2 / 0 / 4 % col veloce. Il §3 dice come si recupera.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (MISURATO, questa macchina, 0 €):**
- i calendari completi delle 8 FPGA di Rocket (circa 2,2 milioni di istruzioni), nelle tre compilazioni di A2, rifatte uguali ad A2;
- un controllo scritto a parte dalle regole dell'ISA: 0 errori nei 6 casi, tutto dentro i limiti del core v4 (§1);
- gli scambi di quei calendari sull'RTL del core v4 (Verilator), con tutte le 20.165 parole e il trasporto intero: a regime **gli stessi cicli del calendario** in tutti e 6 i casi;
- nei giri 1 e 2 i revisori hanno rifatto periodi, calendari e limite con programmi loro: uguali (sui calendari di prima delle ultime correzioni).

**Non verificato:**
- il trasporto vero fra 8 FPGA: 890 e 1.878 cicli sono STIMATI (A2, un lotto per coppia). Con più lotti sale un po': l'RTL è provato con 982 e 2.032. Serve la quota AWS. Il §3 dice quanto cambia;
- una garanzia per ogni programma: il limite alto del caricatore (2.378-4.031 cicli) sta sopra lo scambio usato nei calendari (1.700 e 2.666). Si usano quelli perché l'RTL dà il periodo giusto;
- che i valori calcolati siano giusti in un programma intero: serve il compilatore v4 (10 g STIMATI). Sull'RTL girano `XSEND` e `XRCV` veri, il resto è controllato sui tempi;
- host e fermata: i numeri valgono **senza host e senza fermata**. Un banco che risponde a ogni ciclo vuole due scambi per ciclo (ISA-v4 §5.5) e lì si recupera meno;
- altri chip (lr10 non è pronto) e il clock a 250 MHz (serve la sintesi).

## 1. I numeri
Cicli per ogni ciclo del chip simulato: meno è meglio. Rifatti da `conto.awk` sui file di testo (`risultati/conto.txt`).

**Contro oggi:**

| Compilazione | Trasporto (STIMATO) | Solo calcolo di oggi (A2) | Niente nascosto, consegna gratis | Niente nascosto, scambio intero | **Con il rimedio** (MISURATO) | Più veloce di "consegna gratis" | Contro il solo calcolo di oggi |
| --- | --- | --- | --- | --- | --- | --- | --- |
| a0 | lento, 1.878 | 4.605 | 6.483 | 7.271 | **4.690** | 1,38× | −1,8 % |
| a1 | lento | 5.040 | 6.918 | 7.706 | **4.696** | 1,47× | +7,3 % |
| a2 | lento | 4.450 | 6.328 | 7.116 | **4.679** | 1,35× | −4,9 % |
| a0 | veloce, 890 | 4.605 | 5.495 | 6.305 | **4.163** | 1,32× | +10,6 % |
| a1 | veloce | 5.040 | 5.930 | 6.740 | **4.643** | 1,28× | +8,6 % |
| a2 | veloce | 4.450 | 5.340 | 6.150 | **4.327** | 1,23× | +2,8 % |

**Solo l'effetto del nascondere** (divisione nuova da tutte e due le parti, per non gonfiare):

| Compilazione | Trasporto | Periodo se lo scambio non pesa | Con lo scambio | Scambio nascosto | Resta perso | Più veloce di "consegna gratis" |
| --- | --- | --- | --- | --- | --- | --- |
| a0 | lento | 4.094 | 4.690 | 78 % | 14,6 % | 1,22× |
| a1 | lento | 4.643 | 4.696 | 98 % | 1,1 % | 1,40× |
| a2 | lento | 4.156 | 4.679 | 80 % | 12,6 % | 1,28× |
| a0 | veloce | 4.094 | 4.163 | 96 % | 1,7 % | 1,13× |
| a1 | veloce | 4.643 | 4.643 | 100 % | 0 % | 1,20× |
| a2 | veloce | 4.156 | 4.327 | 90 % | 4,1 % | 1,15× |

- "Consegna gratis" è calcolo più trasporto, senza la consegna dentro la macchina. Lì il trasporto pesa il 15-17 % del tempo se è veloce (890 su 5.495, 5.930 e 5.340) e il 27-30 % se è lento: è il "15 %" di cui si parla.
  "Scambio intero" conta anche la consegna: X = 2.666 e 1.700 cicli.
- Scambio nascosto = 1 − (periodo − periodo senza peso) / X. "Senza peso" è il più piccolo fra X = 0 e X = 1.700: comprende già il costo delle `XRCV` (senza: 3.826 / 4.686 / 4.095).
- Lo scambio più lungo visto sull'RTL, col trasporto più alto, è 2.847 e 1.890. In 4 casi su 6 supera X. A regime il periodo non si allunga; in a0 lento ci sono solo
  alcune pause all'inizio della corsa, circa 140 cicli persi una volta sola.
- Limiti del core v4, caso peggiore dei 6: registri di rete 252 su 256, registri della pipeline 1.177 su 1.792, cassetta 250 su 256, programma 3.306 parole su 4.096, 49 lotti per verso su 64.

## 2. Entro che punto del periodo, la causa e il rimedio
**Il lavoro che serve fuori è poco** (11-15 % delle istruzioni, 26 % sulla FPGA 3) e la catena più lunga è di 1.500-1.850 cicli. Oggi però il compilatore lo ammucchia in pochi core, circa 3.000 istruzioni
ciascuno, e gli ultimi `XSEND` partono a 3.200-4.500. Il compilatore divide contando *quante* istruzioni ha un core, non *quando* servono.

**Rimedio (`ridividi.py`):** KaHyPar divide prima in 96 parti uguali solo il lavoro che serve fuori, poi tutto il resto con quello fermo. In più, due cose che l'ISA v4 già permette: scadenze trattate
fra chi manda e chi riceve, e fino a 6 lotti per coppia di FPGA, più uno per le parole che nessuno legge (circa 1 su 7: si mandano lo stesso e non costano niente).

**Quando parte il 90 % degli `XSEND` adesso** (trasporto lento, a0 / a1 / a2):
- sulle altre 7 FPGA: entro il 75 / 48 / 74 % del periodo. Potrebbero partire prima: partono quando basta, perché chi riceve legge tardi;
- sulla **FPGA 3**, la più carica: 94 / 65 / 91 %, l'ultimo al 99 / 73 / 99 %. È lei che decide il periodo.

| Cosa si fa (a0 / a1 / a2, trasporto lento) | Periodo |
| --- | --- |
| Niente nascosto, scambio intero | 7.271 / 7.706 / 7.116 |
| Solo ordine, scadenze e lotti, con la divisione di oggi | 6.496 / 6.558 / 6.325 |
| Divisione nuova, un lotto per coppia | 5.056 / 5.072 / 5.001 |
| **Divisione nuova, fino a 6 + 1 lotti per coppia** | **4.690 / 4.696 / 4.679** |

**Provato e lasciato:**
- far partire le FPGA sfasate: 4.648 / 4.904 / 4.650 (`risultati/sfasate-*.txt`). Cambia poco e complica il compilatore: non serve;
- spargere il lavoro tagliando alberi (`scartato/`): 5.612 cicli, ma in tre FPGA non stavano i registri di rete (434 su 256) o il programma (5.058 parole su 4.096).

## 3. Quanto resta perso, e come si recupera
Con il trasporto veloce quasi niente. Con quello lento fino al 15 %, e decide la FPGA 3. Se il trasporto vero è diverso (a0):

| Scambio intero X | 1.250 | 1.700 | 2.200 | 2.666 | 3.150 | 4.000 |
| --- | --- | --- | --- | --- | --- | --- |
| Periodo | 4.163 | 4.163 | 4.187 | 4.690 | 5.232 | 6.196 |
| Nessun calendario può fare meno di | 3.178 | 3.207 | 3.707 | 4.173 | 4.657 | 5.507 |

Il periodo sta fermo fino a X circa 2.200, poi ogni ciclo di scambio in più costa circa un ciclo. Il limite (`limite.py`, catene di parole fra le FPGA più scambio) vale con queste divisioni e con queste `XRCV`; per
X = 2.666 è 4.173 / 4.174 / 4.177. Dice che con V = 1 si può ancora cercare al più l'11 % del periodo; non dice che ci si arriva.

**Rimedi dopo, in ordine:**
1. **Dividere il chip fra le FPGA contando anche il lavoro urgente.** La FPGA 3 ne ha il doppio delle altre. È un'altra versione della voce D del piano, che ha 3 g: stima presa in prestito, da rifare (STIMATO), 0 €.
   Se la FPGA 3 non pesasse, il revisore ha contato per a0 lento 4.277 invece di 4.718 (−9 %, sui calendari del giro 2); col trasporto veloce 3.924 / 4.108 / 4.108, cioè −6 / −12 / −5 % (`gstack/05`).
2. **Due cicli in volo (V = 2)**, solo se il trasporto misurato su AWS è vicino a quello lento e il punto 1 non basta: toglie al più quel 15 / 1 / 13 %. 5 + 2 g nel compilatore (`PIANO-v4.md`), **più il core, che
   oggi accetta solo V = 1** (`PROGETTO-core-v4.md` §2.6, da stimare). Col trasporto veloce vale al più il 4 %: non si fa.

**Decisione consigliata:** V = 1 con la divisione in due passi, dentro il compilatore v4. Costa **1 g in più** dei 10 g di `PROGETTO-core-v4.md` §4 (STIMATO: il programma c'è già, si sposta e si prova). Lotti e
scadenze sono già nei 10 g. La compilazione si allunga di circa 1 minuto per FPGA.

## 4. Vale per il core di oggi che manda mentre calcola?
**In parte.** La divisione nuova vale uguale: il compilatore è lo stesso. Le scadenze e i lotti no: quel core riceve tutto a motore fermo, quindi un lotto per coppia e valori pronti dal ciclo 0.
Il suo periodo, **prima** di aggiungere il tempo per scrivere i valori nei registri a motore fermo, è (fra parentesi se le 8 FPGA devono partire insieme; senza parentesi se ognuna parte appena ha i suoi valori):

| | a0 | a1 | a2 |
| --- | --- | --- | --- |
| X = 2.666 | 5.080 (5.643) | 5.131 (5.824) | 5.057 (5.615) |
| X = 1.700 | 4.114 (4.677) | 4.606 (4.858) | 4.258 (4.649) |

La scrittura si somma tutta. Con la porta di oggi, 8 parole in 8,2 cicli (`contratti/CL.md` §3), e un registro da scrivere in ogni core che legge (fino a 2.745-2.759 per FPGA), sono circa 2.800 cicli. Totale col trasporto
lento, contato dal revisore FPGA per FPGA (`gstack/05b`, STIMATO): **7.000-7.800**. Con lo stesso conto il core di oggi, che manda alla fine, sta a circa 9.100 (a0): mandare mentre calcola lo renderebbe circa 1,2 volte più veloce, ma resta
molto dietro al core v4 (4.690). E oggi quel core non può mandare mentre calcola (`CL.md` §4): va cambiato. Il confronto fra i core (D4) lo fa l'altro lavoro; questi sono i dati.

## 5. Come rifarlo
`lab/rtl-fpga/quota-scambio/tutto.sh` (circa 2 ore, 15 GB). Prove degli strumenti: `risultati/prove.txt`. Tempo: circa 6 h contro 5,5 h stimate (fascia 2,7-8 h).

## 6. Revisione dei risultati
| Giro | gstack `review` 1.113.1.0 | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 1 / 1 / 5 NON PULITO (`gstack/03`) | 0 / 0 / 3 / 4 NON PULITO (`gstack/03b`) | periodi confermati. Corretti: limite rifatto sulle parole (era troppo alto), `XRCV` solo nei 96 core con lavoro, effetto del nascondere a parità di divisione, FPGA 3, parole non lette, trasporto con più lotti, controllo che ferma `tutto.sh`. Tutto rimisurato |
| 2 | 0 / 0 / 2 / 3 NON PULITO (`gstack/04`) | 0 / 0 / 0 / 4 PULITO (`gstack/04b`) | periodi, calendari, limite e registri rifatti dai revisori: uguali. Corretti: le FPGA partono tutte insieme (lo sfasamento non serviva), le parole non lette vanno in un lotto loro (non costano), costi dei rimedi, conti del §4. Tutto rimisurato |
| 3 | 0 / 0 / 0 / 4 **PULITO** (`gstack/05`) | 0 / 0 / 0 / 3 **PULITO** (`gstack/05b`) | corretti i bassi (§1 pause iniziali, §3 guadagno del rimedio 1, §4 partenza e scritture del core di oggi), aggiunta la prova 5 in `prove.py`, prove rifatte. Chiuso |
