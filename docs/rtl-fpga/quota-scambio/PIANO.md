# Quanto scambio si nasconde con un ciclo alla volta (V = 1): piano della misura (22/12/2026)

Richiesta: Mirco, 22/12 17:53 e 17:56 UTC ("come lo vuoi risolvere questo?", "prima misuri e poi prendi la decisione").
**Cosa vendiamo e a chi** (`PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di
chip che usano Verilator. Costo: 0 €, solo questa macchina. Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO.

## 1. La domanda
Rocket a 64 core su 8 FPGA da 96 core, dopo A2. Il periodo di calcolo è 4.450-5.040 cicli (MISURATO). Lo scambio costa
890-1.878 cicli di trasporto (STIMATO, `fase3a/a2/RISULTATI-A2.md`) più 381-788 dentro la macchina (MISURATO,
`core-v4/RISULTATI-core-v4.md`). Se si mettono per prime le operazioni che servono alle altre FPGA (voce B della catena
dello scambio sovrapposto, `PIANO-v4.md`), con V = 1:
1. entro che punto del periodo partono gli `XSEND`?
2. quanto dura davvero il periodo con lo scambio nascosto, e quanta velocità si recupera?
3. se non si recupera tutto, qual è il rimedio dopo, con giorni e costo?

**Cercato prima, non esiste già:** `sovrapposizione/RISULTATO.md` (due cicli in volo, limite sul grafo di Rocket grande, non
uno schedule); `isa-v4/ISA-v4.md` §9 (57-82 %, soglia calcolata, non misurata); `core-v4/scambio_a2.py` (gli `XSEND` li sceglie la
prova); `fase2/risultati/attese.txt` (cosa ferma le FPGA, con lo scambio in coda); `corsia-calendario/` (latenze diverse);
`git log` su scambio, XSEND, quota; `lavori-lanciabili/`. Nessuno dice quando partono gli `XSEND` di Rocket con la voce B.

## 2. La regola che si usa (ISA-v4 §5.4)
Per ogni lotto ℓ dalla FPGA o alla FPGA g: s(ℓ) + L + X ≤ P + a(ℓ), con P il periodo, s(ℓ) il ciclo del suo ultimo `XSEND` in o, a(ℓ) la
scadenza, cioè il primo `XRCV` che lo legge in g. Tre leve: **chi manda anticipa** (s più piccolo), **chi riceve legge tardi**
(a più grande), **le FPGA si sfasano** (una sta sempre un po' avanti: ISA §2.1, si aspettano solo con i lotti; provato dal revisore sul modello
dell'ISA, conta la media sul giro di FPGA e non il lotto peggiore). ISA-v4 §9 conta solo la prima, e solo il trasporto: 57-82 %. Con lo scambio dentro la
macchina (381-788) la soglia è 40-74 %.

In un calendario a lista è un conto noto (Jackson: teste e code): un `XSEND` ha una coda lunga max(L, L + X − a) invece di L, un `XRCV` non parte prima
di a. Il periodo che esce è il P più piccolo che quel calendario raggiunge, e la priorità "cammino più lungo fino alla fine" mette da sola prima le
operazioni che servono fuori.

## 3. Come
Il compilatore si usa da fuori, senza cambiare file. Tutto in `lab/rtl-fpga/quota-scambio/`.
1. **Programma vero.** Si rifanno le compilazioni di A2 (a) a k 96, ordini a0, a1, a2 (`fase3a/a2/misura.py`, gli stessi di 4.450-5.040), e si
   salva per ogni FPGA programma, divisione fra i core (dopo lo spostamento), `XSEND` e chi li legge. Controllo: VCPL per FPGA uguali a quelli
   salvati nel repository.
2. **Calendario.** Copia di `calendario._calendario` in C++ (stesse regole: un'istruzione per ciclo per core, rete del toro, latenze), più teste
   e code dello scambio. Controllo: senza scambio dà gli stessi tempi del compilatore, nodo per nodo.
   Ogni parola che arriva da fuori costa almeno un `XRCV` (oggi è gratis: la scrive l'host). Prima si conta quanti core la leggono, poi si provano due modi: un
   `XRCV` in ogni core che legge, oppure uno solo nel core meno carico e poi `SEND` agli altri. La cassetta ha 256 posti per core.
3. **Tre livelli**, dal più semplice: (i) a = 0 per tutti, chi riceve legge dall'inizio; (ii) un lotto per coppia di FPGA con la sua scadenza,
   scelta trattando fra chi manda e chi riceve; (iii) più lotti per coppia (al più 64 per verso e per FPGA, limite del core v4).
4. **X vero, non supposto.** Gli `XSEND` e le `XRCV` del calendario, ai loro cicli e nei loro core, si danno al caricatore del core v4
   (`carica4.scambio_massimo`, limite alto) e all'RTL (`rtl4`, Verilator): danno lo scambio dentro la macchina di quel programma. Si rifà il
   calendario finché l'X usato copre quello trovato. Trasporto: 890 e 1.878 cicli (STIMATO, i due capi di A2). Decide il P con l'X del caricatore (sicuro);
   accanto, la prova sull'RTL con il trasporto intero: a quel P, dopo il primo periodo, **0 pause**.
5. **Limite.** Il P sotto il quale nessun calendario di quella divisione può scendere: per ogni FPGA da sola (cammino e Jackson per core, senza scambio) e
   sull'anello fra FPGA (cammino da `XRCV` a `XSEND` più L + X, media sul giro). Dice se quello che manca è colpa dell'ordine o della divisione.
6. **Se decide una FPGA che A2 non ha spostato**, si rifà lo spostamento (`sposta.py`, da fuori) con il calendario nuovo.

**Numeri che escono:** ultimo `XSEND` in % del periodo, per FPGA e per coppia; P per ogni caso, con e senza fasi; costo delle sole `XRCV` (periodo con X = 0); scambio
nascosto = 1 − (P − VCPL) / (X intero del caricatore); velocità contro "niente nascosto" (VCPL + X intero), contro il **core ideale con consegna gratis** (VCPL + trasporto: è lì
che c'è il 15 %) e contro il tetto (VCPL). La perdita di cui parla Mirco è recuperata tutta se P ≤ VCPL + trasporto. Il core di oggi vero è un'altra cosa: consegna i valori
con la porta dell'host, che costa di più.

## 4. Controlli (nessuno senza un errore che prenderebbe)
- Un controllo dei calendari scritto a parte, in Python, dalle regole dell'ISA: dipendenze, un'istruzione per ciclo, scontri sulla rete, letture
  prima delle scritture, lotti in tempo. Guasti messi apposta: devono essere presi tutti.
- Registri per core nelle due parti del banco (`fase3/programmi/compila_v2.py`, `alloca_v2`): se il calendario nuovo non sta, il numero non vale.
- Il conto dei registri comprende le `XRCV`; programma di ogni core ≤ 4.096 parole; parole per coppia uguali alla matrice di A2 (20.165).
- Limite ≤ P in ogni corsa. Credito: Q = 4 (il core lo regge).
- Il conto finale rifatto in awk.

## 5. Cosa non fa
**Senza host e senza fermata**: ingressi e uscite del chip non sono contati (pochi, ma la fermata non ha la leva della scadenza; un banco che risponde a ogni ciclo vuole due
scambi, ISA §5.5). Con più lotti per coppia il trasporto sale poco (9 lotti: 982-2.032 cicli invece di 890-1.878, conto del revisore con la formula di `otto.py`): si usa quello.
Non costruisce il compilatore v4 (10 g, `core-v4/PROGETTO-core-v4.md` §4) e non produce un programma eseguibile: misura i tempi di un calendario vero. Non misura
il trasporto fra 8 FPGA (serve la quota AWS) né lr10 (non c'è il FNX-IR). Non rifà il confronto fra i core (D4): dice solo quale numero vale per il core di oggi che
manda mentre calcola (livello i, senza costo delle `XRCV`, più il tempo di scrivere i valori nei registri).

## 6. Rischi e piano B
| Rischio | Piano B |
| --- | --- |
| Memoria: la compilazione ha un picco di 6,7-8,2 GB su 15 | una alla volta; una sola serie (a0) se serve |
| Il calendario a lista perde per colpa sua | priorità rifatte dai lotti in ritardo; il limite dice quanto manca |
| Troppi registri | si sposta l'`XRCV` vicino a chi legge; se no si conta il P del calendario che sta |
| Non si nasconde tutto | catena del piano: C/A due cicli in volo, D divisione guidata dagli scambi, con i numeri di qui |

## 7. Stima
Strumenti e Rocket rifatto 0,5 h, programma e controlli 2 h, corse 1,5 h di macchina, revisioni 1,5 h: **5,5 h** (fascia 2,7-8 h). Motivo: calendario, divisione, caricatore e RTL
esistono; è nuovo solo il pezzo che li lega.

## 8. Revisione del piano
| Giro | gstack `plan-eng-review` 1.113.1.0 | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 2 / 4 / 6 NON PULITO (`gstack/01`) | 0 / 2 / 5 / 6 NON PULITO (`gstack/01b`) | corretti tutti qui sopra: limite sulle 8 FPGA insieme, `XRCV` in un core solo o in tutti, fasi, coda mai sotto L, X che decide, registri con le `XRCV`, confronto con il core ideale chiamato con il suo nome, host e fermata fuori |
| 2 | 0 / 2 / 2 / 6 NON PULITO (`gstack/02`) | 0 / 0 / 4 / 3 PULITO (`gstack/02b`) | corretti qui sotto e nel codice; la rilettura è il giro 1 dei risultati (`RISULTATI.md`, revisioni), che rilegge anche questo piano |

**Correzioni del giro 2** (valgono sopra il testo di prima):
- con le fasi la prova sull'RTL non chiede "0 pause dopo il primo periodo" ma **cicli veri per Vcycle = P a regime**: contati fra il 6° e il 12° Vcycle dopo ogni partenza;
- le fasi il contratto non le sa: nel file di prova X = 1, e chi controlla i lotti in tempo è l'RTL con il trasporto intero, più `verifica_lotti`;
- il P dichiarato è sempre il più piccolo fra con e senza fasi, e accanto si scrive "senza host e senza fermata";
- la soglia è fissa: VCPL di A2 della stessa compilazione più 890 o 1.878, non quella del calendario nuovo;
- al più 7 lotti per coppia (49 per verso, sotto i 64 del core v4: resta posto per host e fermata);
- registri, cassetta e lunghezza del programma sopra il limite sono un errore, non una nota (`verifica.troppo`);
- il limite sull'anello fra le FPGA è un programma a parte (`limite.py`).

**Cambiato strada facendo.** Il passo 6 (spostare di nuovo il lavoro tagliando alberi) è stato provato e scartato: 5.612 cicli, ma in tre FPGA non stanno i registri di
rete o il programma. Al suo posto `ridividi.py`: prima si divide fra i core il lavoro urgente, poi il resto. X usati: 2.666 (1.878 di trasporto + 788) e 1.700 (890 + 810). Non coprono il
limite alto del caricatore (che con più lotti sale): decide l'RTL, che con il trasporto più alto (2.032 e 982) deve dare a regime gli stessi cicli del calendario. Il conto finale in awk è `conto.awk`.
Dopo il giro 2 dei risultati: niente fasi (le FPGA partono insieme, la regola del contratto) e al più 6 lotti per coppia più uno per le parole che nessuno legge; sull'RTL si mandano tutte le 20.165 parole.
