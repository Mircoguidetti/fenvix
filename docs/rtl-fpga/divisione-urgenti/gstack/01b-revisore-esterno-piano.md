# Revisore esterno, piano, giro 1 (22/12/2026)

**Esito: NON PULITO.** Critici 0, alti 1, medi 2, bassi 1. La domanda è giusta e i numeri di partenza tornano, ma la regola di decisione può dire "vale" per un guadagno che non viene dall'idea.

## Rilievi

**1. ALTO: il caso di partenza non è solido. Basta cambiare il seme della divisione fra i core per passare la soglia (§1, §4).**
Prova: a1, stessa divisione fra le FPGA di oggi, stesse parole. Ho rifatto solo la divisione fra i 96 core della FPGA 3 con `ridividi.py`, seme 2 invece di 1. Poi gli stessi calendari (`tratta` di `insieme.py`):

| a1 | seme 1 (oggi) | seme 2 solo sulla FPGA 3 | Cambia |
| --- | --- | --- | --- |
| calcolo della FPGA 3 senza scambio | 4.686 | 3.659 | −21,9 % |
| periodo lento (X 2.666, 6 lotti) | 4.696 | 4.453 | **−5,2 %** |
| periodo veloce (X 1.700, 1 lotto) | 4.643 | 4.190 | **−9,8 %** |

- La soglia del 3 % sta sotto questo rumore. Il piano la giustifica con lo 0,4 % fra a0, a1 e a2, che non misura il seme.
- Il "−12 % veloce" di a1 (§1) è quasi tutto questo seme sfortunato: da 4.190 a 4.108 resta il 2 %.
- Ogni divisione nuova fra le FPGA rifà anche quella fra i core: il guadagno, o la perdita, può venire solo da lì.

Correzione: stessi semi di `ridividi.py` (almeno 1, 2 e 3) per la divisione di oggi, per quelle nuove e per quelle di controllo, su a0, a1 e a2. Si confronta il migliore col migliore (e la mediana con la mediana), a parità di tentativi.
La soglia si fissa sopra la differenza vista fra i semi. Le attese del §1 si rifanno su questa base.

**2. MEDIO: il confronto pulito non entra nella regola (§3 punto 4 contro §4).**
Prova: il §3 dice che se guadagna anche la divisione fatta senza guardare l'urgente "il merito non è dell'idea". Il §4 però dà "Vale" guardando solo il periodo contro oggi. Se la nuova fa −5 % e il controllo −5 %, il §4 dice "Vale".
Non è scritto nemmeno su quali compilazioni gira il controllo.
Correzione: nel §4, "Vale" solo se batte anche il controllo migliore, con gli stessi semi e su a0, a1 e a2. Se guadagnano uguale, la risposta è "basta ridividere, l'urgente non c'entra".

**3. MEDIO: "vertici urgenti pesati col loro lavoro" bilancia la cosa sbagliata (§3 punto 1).**
Prova: ho ricostruito l'ipergrafo di `dividi_fpga` su `g2.pkl` (57.253 vertici, 2.098 urgenti). Un vertice comprende tutto quello che è legato alla stessa memoria, anche se non è urgente.

| | Peso dei vertici urgenti | Operazioni urgenti vere |
| --- | --- | --- |
| Totale delle 8 FPGA | 515.853 | 252.877 |
| FPGA 3 | 96.000 (1,5 volte la media) | 67.706 (2,1 volte la media) |
| Vertice più grande (una tile, FPGA 3) | 35.816 | 5.423 |

Quel vertice da solo occuperebbe il 56 % di una parte (64.482) con poco lavoro urgente. Il passo 1 può uscire "in parti uguali" con l'urgente ancora storto, e dare un falso "non vale".
Correzione: nel passo 1 il peso è solo il lavoro nel cono dei registri mandati, diviso fra i vertici urgenti che lo condividono, e gli iperarchi contano solo quelle operazioni. Il peso intero resta nel passo 2.

**4. BASSO: manca un passo nella compilazione vera (§3 punto 3).**
Prova: `prepara.py` e `compila_fpga.py` (`solo_tagliate`) scelgono le letture da anticipare **dopo** la divisione: solo quelle lette da un'altra FPGA. Oggi sono 258 su 1.457 (`/tmp/u/e1.log`). Con una divisione nuova l'elenco cambia; il piano parte da
"legalizzazione" e non lo dice.
Correzione: scrivere che per ogni divisione nuova si rifanno `anticipa(solo=tagliate)` e la divisione fissa, prima di `pezzo`, e che conto svelto ed elenco degli urgenti si rifanno su quel grafo.

## Cosa torna
- Registri mandati: 671 dalla FPGA 3, 225-304 dalle altre. Operazioni urgenti della FPGA 3: 67.706. Istruzioni urgenti della FPGA 3: 64.524 (a1).
- Parole: 20.165 in tutto, al più 2.666 in arrivo in una FPGA. È un numero uguale a X = 2.666 cicli per caso: conviene scriverlo.
- Il gruppo della risposta PLIC/CLINT è un vertice solo da 26.122, con 24.653 operazioni urgenti: sta sotto la media urgente per FPGA (31.610), quindi si può spostare intero.
- I limiti del core v4 sono controllati da `controlla.py`, e l'RTL decide: va bene.

## Cosa non ho verificato
- Seme 2 provato solo su a1 e solo sulla FPGA 3; al più 14 giri invece di 30. Non ho passato quel calendario da `controlla.py` (registri di rete) né dall'RTL.
- Non ho provato a dividere in due passi fra le FPGA: non so se l'idea guadagna.

Script in `/tmp/ru-est`: `ins1.py` (periodi), `b.py` (parole e urgenti), `cattura.py` e `c.py` (ipergrafo e pesi).
