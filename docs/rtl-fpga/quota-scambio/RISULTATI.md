# Quanto scambio si nasconde con un ciclo alla volta (V = 1): risultati (22/12/2026)

**Risposta: sì, il 15 % si recupera, ma non basta mettere in ordine: bisogna anche spargere bene fra i core il lavoro che serve alle altre FPGA.** Sul Rocket a 64 core diviso su 8 FPGA il periodo passa
da 6.328-6.918 cicli a **4.647-4.896** con il trasporto lento e da 5.340-5.930 a **4.161-4.640** con quello veloce: da 1,23 a 1,41 volte più veloce. Torna circa quanto il solo calcolo di oggi (4.450-5.040).
**Da dove viene:** lo scambio si nasconde per il 77-90 % (lento) e il 90-100 % (veloce); il resto del guadagno è calcolo più corto, perché la divisione nuova è anche migliore.
**Quanto resta perso:** contro la stessa divisione con lo scambio che non pesa, il 15 / 6 / 12 % col trasporto lento e il 2 / 0 / 4 % col veloce. Il §3 dice come si recupera.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (MISURATO, questa macchina, 0 €):**
- i calendari completi delle 8 FPGA di Rocket (circa 2,2 milioni di istruzioni), nelle tre compilazioni di A2, rifatte uguali ad A2;
- un controllo scritto a parte dalle regole dell'ISA: 0 errori nei 6 casi, tutto dentro i limiti del core v4 (§1);
- gli scambi di quei calendari sull'RTL del core v4 (Verilator), con il trasporto intero: a regime **gli stessi cicli del calendario** in tutti e 6 i casi;
- il primo giro di revisione ha rifatto i periodi con un simulatore suo: uguali (sui calendari di prima delle correzioni, che cambiano al più di 64 cicli).

**Non verificato:**
- il trasporto vero fra 8 FPGA: 890 e 1.878 cicli sono STIMATI (A2, un lotto per coppia). Con più lotti sale un po': l'RTL è provato con 982 e 2.032. Serve la quota AWS. Il §3 dice quanto cambia;
- il limite alto del caricatore (2.057-4.083 cicli) sta sopra lo scambio usato nei calendari (1.700 e 2.666). Si è scelto quello perché l'RTL dà il periodo giusto; una garanzia per ogni programma non c'è;
- che i valori calcolati siano giusti in un programma intero: serve il compilatore v4 (10 g STIMATI). Sull'RTL girano `XSEND` e `XRCV` veri, il resto è controllato sui tempi;
- host e fermata: i numeri valgono **senza host e senza fermata**. Un banco che risponde a ogni ciclo vuole due scambi per ciclo (ISA-v4 §5.5) e lì si recupera meno;
- altri chip (lr10 non è pronto) e il clock a 250 MHz (serve la sintesi).

## 1. I numeri
Cicli per ogni ciclo del chip simulato: meno è meglio. Rifatti da `conto.awk` sui file di testo (`risultati/conto.txt`).

**Contro oggi** (la soglia del 15 %):

| Compilazione | Trasporto (STIMATO) | Solo calcolo di oggi (A2) | Niente nascosto, consegna gratis | Niente nascosto, scambio intero | **Con il rimedio** (MISURATO) | Più veloce di "consegna gratis" | Contro il solo calcolo di oggi |
| --- | --- | --- | --- | --- | --- | --- | --- |
| a0 | lento, 1.878 | 4.605 | 6.483 | 7.271 | **4.718** | 1,37× | −2,4 % |
| a1 | lento | 5.040 | 6.918 | 7.706 | **4.896** | 1,41× | +2,9 % |
| a2 | lento | 4.450 | 6.328 | 7.116 | **4.647** | 1,36× | −4,2 % |
| a0 | veloce, 890 | 4.605 | 5.495 | 6.305 | **4.161** | 1,32× | +10,7 % |
| a1 | veloce | 5.040 | 5.930 | 6.740 | **4.640** | 1,28× | +8,6 % |
| a2 | veloce | 4.450 | 5.340 | 6.150 | **4.325** | 1,23× | +2,9 % |

**Solo l'effetto del nascondere** (divisione nuova da tutte e due le parti, per non gonfiare):

| Compilazione | Trasporto | Periodo se lo scambio non pesa | Con lo scambio | Scambio nascosto | Resta perso | Più veloce di "consegna gratis" |
| --- | --- | --- | --- | --- | --- | --- |
| a0 | lento | 4.094 | 4.718 | 77 % | 15,2 % | 1,21× |
| a1 | lento | 4.640 | 4.896 | 90 % | 5,5 % | 1,34× |
| a2 | lento | 4.156 | 4.647 | 82 % | 11,8 % | 1,29× |
| a0 | veloce | 4.094 | 4.161 | 96 % | 1,6 % | 1,13× |
| a1 | veloce | 4.640 | 4.640 | 100 % | 0 % | 1,20× |
| a2 | veloce | 4.156 | 4.325 | 90 % | 4,1 % | 1,15× |

- "Consegna gratis" è il confronto da cui viene il 15 %: calcolo più trasporto, senza la consegna dentro la macchina. "Scambio intero" conta anche quella: X = 2.666 e 1.700 cicli.
- Scambio nascosto = 1 − (periodo − periodo senza peso) / X. "Senza peso" è il più piccolo fra X = 0 e X = 1.700: comprende già il costo delle `XRCV` (senza: 3.826 / 4.686 / 4.095).
- Lo scambio più lungo visto sull'RTL, col trasporto più alto, è 2.770 e 1.733. In 3 casi su 6 supera di poco X, ma il periodo non si allunga: quei lotti avevano margine.
- Limiti del core v4, caso peggiore dei 6: registri di rete 243 su 256, registri della pipeline 1.170 su 1.792, cassetta 250 su 256, programma 3.307 parole su 4.096, 49 lotti per verso su 64.

## 2. Entro che punto del periodo, la causa e il rimedio
**Il lavoro che serve fuori è poco** (11-15 % delle istruzioni, 26 % sulla FPGA 3) e la catena più lunga è di 1.500-1.850 cicli. Oggi però il compilatore lo ammucchia in pochi core, circa 3.000 istruzioni
ciascuno, e gli ultimi `XSEND` partono a 3.200-4.500. Il compilatore divide contando *quante* istruzioni ha un core, non *quando* servono.

**Rimedio (`ridividi.py`):** KaHyPar divide prima in 96 parti uguali solo il lavoro che serve fuori, poi tutto il resto con quello fermo. In più, tre cose che l'ISA v4 già permette: scadenze trattate
fra chi manda e chi riceve, fino a 7 lotti per coppia di FPGA, e le FPGA sfasate.

**Quando parte il 90 % degli `XSEND` adesso** (trasporto lento, a0 / a1 / a2):
- sulle altre 7 FPGA: entro il 35-45 % del periodo;
- sulla **FPGA 3**, la più carica: 89 / 64 / 92 %, l'ultimo al 97 / 74 / 99 %. Regge solo perché sta sempre avanti alle altre di 750-1.390 cicli (290-510 col trasporto veloce). Se tutte partissero
  insieme il periodo sarebbe 5.958 / 5.692 / 6.033.

| Cosa si fa (a0 / a1 / a2, trasporto lento) | Periodo |
| --- | --- |
| Niente nascosto, scambio intero | 7.271 / 7.706 / 7.116 |
| Solo ordine, scadenze e lotti, con la divisione di oggi | 6.495 / 6.615 / 6.606 |
| Divisione nuova, un lotto per coppia | 5.054 / 5.063 / 4.990 |
| **Divisione nuova, fino a 7 lotti per coppia** | **4.718 / 4.896 / 4.647** |

**Serve anche non mandare le parole che nessuno legge**: oggi sono 2.949 su 20.165, circa 1 su 7. I numeri qui sopra lo danno già per fatto. Mandandole, il periodo sale a 5.149 / 5.549 / 5.172 (lento) e
4.696 / 4.890 / 4.737 (veloce).

Scartato: spargere il lavoro tagliando alberi (`scartato/`). Dava 5.612 cicli, ma in tre FPGA non stavano i registri di rete (434 su 256) o il programma (5.058 parole su 4.096).

## 3. Quanto resta perso, e come si recupera
Con il trasporto veloce quasi niente. Con quello lento il 5-15 %, e decide la FPGA 3. Se il trasporto vero è diverso (a0):

| Scambio intero X | 1.250 | 1.700 | 2.200 | 2.666 | 3.150 | 4.000 |
| --- | --- | --- | --- | --- | --- | --- |
| Periodo | 4.161 | 4.161 | 4.338 | 4.718 | 5.172 | 6.022 |
| Nessun calendario può fare meno di | 3.178 | 3.207 | 3.707 | 4.173 | 4.657 | 5.507 |

Il periodo sta fermo fino a X circa 2.000, poi sale; da 2.700 in su ogni ciclo di scambio costa un ciclo. Il limite (`limite.py`, catene di parole fra le FPGA più scambio) vale con queste divisioni; per X = 2.666 è
4.173 / 4.174 / 4.177. Dice che con V = 1 si può ancora cercare al più un 10-15 % del periodo; non dice che ci si arriva.

**Rimedi dopo, in ordine:**
1. **Voce D del piano, applicata alla FPGA 3**: ha il doppio di lavoro urgente delle altre e decide da sola. Dividere il chip fra le FPGA contando anche quel lavoro. 3 g (`PIANO-v4.md`), 0 €. Serve con
   qualunque trasporto.
2. **Due cicli in volo (V = 2)**, solo se il trasporto misurato su AWS è vicino a quello lento e la voce D non basta: toglie al più quel 5-15 %. 5 + 2 g (`PIANO-v4.md`), 0 €. Col trasporto veloce vale al più il 4 %: non si fa.

**Decisione consigliata:** V = 1 con la divisione in due passi, dentro il compilatore v4. Costa **1,5 g in più** dei 10 g di `PROGETTO-core-v4.md` §4 (STIMATO: 1 g la divisione, il programma c'è già e si sposta e si prova;
0,5 g le parole non lette). Lotti e scadenze sono già nei 10 g. La compilazione si allunga di circa 1 minuto per FPGA.

## 4. Vale per il core di oggi che manda mentre calcola?
**In parte.** La divisione nuova vale uguale: il compilatore è lo stesso. Le scadenze e i lotti no: quel core riceve tutto a motore fermo, quindi un lotto per coppia e valori pronti dal ciclo 0.
Il suo periodo, **prima** di aggiungere il tempo per scrivere i valori nei registri a motore fermo, è:

| | a0 | a1 | a2 |
| --- | --- | --- | --- |
| X = 2.666 | 5.080 | 5.131 | 5.057 |
| X = 1.700 | 4.114 | 4.606 | 4.258 |

La scrittura si somma tutta. Con la porta di oggi, 8 parole in 8,2 cicli (`contratti/CL.md` §3), sono circa 2.700 cicli per la FPGA che riceve di più (2.666 parole, STIMATO): circa 7.800 col trasporto lento. Con una
consegna larga come quella della v4 sono almeno 336. E oggi quel core non può mandare mentre calcola (`CL.md` §4): va cambiato. Il confronto fra i core (D4) lo fa l'altro lavoro; questi sono i dati.

## 5. Come rifarlo
`lab/rtl-fpga/quota-scambio/tutto.sh` (circa 2 ore, 15 GB). Prove degli strumenti: `risultati/prove.txt`. Tempo: circa 4 h contro 5,5 h stimate (fascia 2,7-8 h).

## 6. Revisione dei risultati
| Giro | gstack `review` 1.113.1.0 | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 1 / 1 / 5 NON PULITO (`gstack/03`) | 0 / 0 / 3 / 4 NON PULITO (`gstack/03b`) | periodi confermati. Corretti: limite rifatto sulle parole (era troppo alto), `XRCV` solo nei 96 core con lavoro, effetto del nascondere a parità di divisione, FPGA 3, parole non lette, trasporto con più lotti, controllo che ferma `tutto.sh`. Tutto rimisurato |
