# Quanto scambio si nasconde con un ciclo alla volta (V = 1): risultati (22/12/2026)

**Risposta: sì, il 15 % si recupera.** Sul Rocket a 64 core diviso su 8 FPGA, con le operazioni che servono fuori messe per prime **e sparse bene fra i core**, il
periodo passa da 6.328-6.918 cicli a **4.676-4.935** con il trasporto lento e da 5.340-5.930 a **4.097-4.624** con quello veloce. Cioè si recupera l'88-106 % del trasporto lento e più del
100 % di quello veloce (il rimedio accorcia anche il calcolo). Mettere solo in ordine, senza spargere, non basta: 6.546-6.638.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (MISURATO, questa macchina, 0 €):**
- i calendari completi delle 8 FPGA di Rocket (circa 2,2 milioni di istruzioni), nelle tre compilazioni di A2, rifatte uguali ad A2;
- un controllo scritto a parte dalle regole dell'ISA: 0 errori nei 6 casi, tutto dentro i limiti del core v4 (tabella sotto);
- gli scambi di quei calendari sull'RTL del core v4 (Verilator), con il trasporto intero: a regime **gli stessi cicli del calendario** in tutti e 6 i casi.

**Non verificato:**
- il trasporto vero fra 8 FPGA: 890 e 1.878 cicli sono STIMATI (A2). Serve la quota AWS. Sotto c'è quanto cambia il risultato se è diverso;
- che i valori calcolati siano giusti in un programma intero: serve il compilatore v4 (10 g STIMATI). Qui sull'RTL girano `XSEND` e `XRCV` veri, il resto è controllato sui tempi;
- host e fermata: i numeri valgono **senza host e senza fermata**. Un banco che risponde a ogni ciclo vuole due scambi per ciclo (ISA-v4 §5.5) e lì si recupera meno;
- altri chip (lr10 non è ancora pronto) e il clock a 250 MHz (serve la sintesi).

## 1. I numeri
Cicli per ogni ciclo del chip simulato: meno è meglio. Rifatti da `conto.awk` sui file di testo (`risultati/conto.txt`).

| Compilazione | Trasporto (STIMATO) | Solo calcolo di oggi (A2) | Niente nascosto, consegna gratis | Niente nascosto, scambio intero | **Con il rimedio** (MISURATO) | Più veloce di "consegna gratis" | Contro il solo calcolo di oggi |
| --- | --- | --- | --- | --- | --- | --- | --- |
| a0 | lento, 1.878 | 4.605 | 6.483 | 7.271 | **4.689** | 1,38× | −1,8 % |
| a1 | lento | 5.040 | 6.918 | 7.706 | **4.935** | 1,40× | +2,1 % |
| a2 | lento | 4.450 | 6.328 | 7.116 | **4.676** | 1,35× | −4,8 % |
| a0 | veloce, 890 | 4.605 | 5.495 | 6.305 | **4.097** | 1,34× | +12,4 % |
| a1 | veloce | 5.040 | 5.930 | 6.740 | **4.624** | 1,28× | +9,0 % |
| a2 | veloce | 4.450 | 5.340 | 6.150 | **4.268** | 1,25× | +4,3 % |

- "Consegna gratis" è il confronto da cui viene il 15 %: calcolo più trasporto, senza contare la consegna dentro la macchina. "Scambio intero" conta anche quella: X = 2.666 e 1.700 cicli,
  sopra lo scambio più lungo visto sull'RTL (2.458 e 1.563).
- **Attenzione, per non gonfiare:** una parte del guadagno viene dalla divisione nuova, che da sola accorcia il calcolo (senza scambio 3.826-4.686 invece di 4.450-5.040). Quel guadagno lo
  avrebbe anche una macchina che non nasconde niente.
- Limiti del core v4, caso peggiore dei 6: registri di rete 241 su 256, registri della pipeline 1.181 su 1.792, cassetta 250 su 256, programma 3.305 parole su 4.096, 49 lotti per verso su 64.

## 2. La causa e il rimedio
**Entro che punto si finisce il lavoro che serve fuori?** È poco (11-15 % delle istruzioni, 26 % sulla FPGA 3) e la catena più lunga è di 1.500-1.850 cicli. Oggi però il
compilatore lo ammucchia in pochi core, circa 3.000 istruzioni ciascuno, e gli ultimi `XSEND` partono a 3.200-4.500. Il compilatore divide contando *quante* istruzioni ha un core, non *quando* servono.

**Rimedio (`ridividi.py`):** KaHyPar divide prima in 96 parti uguali solo il lavoro che serve fuori, poi tutto il resto con quello fermo. Per core il lavoro urgente scende a circa 260-400
istruzioni (circa 700 sulla FPGA 3) e sulle altre 7 FPGA il 90 % degli `XSEND` parte entro 1.677-2.198 cicli, il 34-47 % del periodo. In più, tre cose che l'ISA v4 già permette: scadenze trattate fra
chi manda e chi riceve, fino a 7 lotti per coppia di FPGA, e la FPGA 3 (la più tirata) che sta sempre circa 1.200 cicli avanti alle altre.

| Cosa si fa (a0 / a1 / a2, trasporto lento) | Periodo |
| --- | --- |
| Niente nascosto, scambio intero | 7.271 / 7.706 / 7.116 |
| Solo ordine, scadenze e lotti, con la divisione di oggi | 6.546 / 6.638 (non sta nei registri) / 6.567 |
| Divisione nuova, un lotto per coppia | 5.066 / 5.039 / 5.001 |
| **Divisione nuova, fino a 7 lotti per coppia** | **4.689 / 4.935 / 4.676** |

Scartato: spargere il lavoro tagliando alberi (`scartato/`). Dava 5.612 cicli, ma in tre FPGA non stavano i registri di rete (434 su 256) o il programma (5.058 parole su 4.096).

## 3. Quanto resta perso, e come si recupera
- **Con il trasporto veloce non resta perso niente** rispetto al calcolo di oggi.
- **Con il trasporto lento** resta da 0 a 4,8 %. Nessun calendario con queste divisioni può scendere sotto 4.480 / 4.397 / 4.416 cicli (`limite.py`: catene fra FPGA più scambio): con V = 1 c'è
  al massimo un altro 4-11 %.
- **Se il trasporto vero è diverso** (a0): il periodo sta fermo a circa 4.100 cicli finché lo scambio intero è sotto 2.000, poi ogni ciclo di scambio in più costa un ciclo.

| Scambio intero X (a0) | 1.250 | 1.700 | 2.200 | 2.666 | 3.150 | 4.000 |
| --- | --- | --- | --- | --- | --- | --- |
| Periodo | 4.102 | 4.097 | 4.342 | 4.689 | 5.182 | 6.030 |
| Limite | 3.178 | 3.514 | 4.014 | 4.480 | 4.964 | 5.814 |

**Rimedi dopo, in ordine:**
1. **Non mandare le parole che nessuno legge**: circa 1 su 6 (17.216 lette su 20.165). Meno righe sul filo. 0,5 g (STIMATO), 0 €.
2. **Voce D del piano, applicata alla FPGA 3**: ha il doppio di lavoro urgente delle altre e decide da sola. Dividere il chip fra le FPGA contando anche quel lavoro. 3 g (`PIANO-v4.md`), 0 €.
3. **Due cicli in volo (V = 2)**: è l'unico modo di passare sotto il limite della tabella. 5 + 2 g (`PIANO-v4.md`), 0 €. **Si fa solo se il trasporto misurato su AWS porta X sopra circa 2.700**: sotto, non
   vale 7 giorni.

**Decisione consigliata:** V = 1 con la divisione in due passi. Nel compilatore v4 costa **1 g in più** (STIMATO: il programma c'è già, si sposta e si prova); lotti e scadenze sono già nei 10 g di
`PROGETTO-core-v4.md` §4. La divisione in due passi aggiunge circa 1 minuto per FPGA di compilazione.

## 4. Vale per il core di oggi che manda mentre calcola?
**In parte.** La divisione nuova vale uguale: il compilatore è lo stesso. Le scadenze e i lotti no: quel core riceve tutto a motore fermo, quindi un lotto per coppia e valori pronti dal ciclo 0.
Il suo periodo, **prima** di aggiungere il tempo per scrivere i valori nei registri a motore fermo, è:

| | a0 | a1 | a2 |
| --- | --- | --- | --- |
| X = 2.666 | 5.080 | 5.131 | 5.057 |
| X = 1.700 | 4.114 | 4.606 | 4.258 |

La scrittura si somma tutta. Con la porta di oggi, 8 parole in 8,2 cicli (`contratti/CL.md` §3), sono circa 2.700 cicli per la FPGA che riceve di più (2.666 parole, STIMATO): 7.800 col trasporto lento. Con una
consegna larga come quella della v4 sono almeno 336. E oggi quel core non può mandare mentre calcola (`CL.md` §4): va cambiato. Il confronto fra i core (D4) lo fa l'altro lavoro; questi sono i dati.

## 5. Come rifarlo
`lab/rtl-fpga/quota-scambio/tutto.sh` (circa 2 ore, 15 GB). Prove degli strumenti: `risultati/prove.txt`. Tempo speso contro stima: vedi revisioni.
