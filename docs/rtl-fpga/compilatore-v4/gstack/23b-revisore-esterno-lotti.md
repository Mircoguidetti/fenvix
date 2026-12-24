# Revisore esterno, giro 3 del piano `PIANO-lotti-invii.md` (24/12/2026)

**Esito: NON PULITO. Critici 0 / alti 0 / medi 4 / bassi 4.**

In breve: la strada principale (X, un lotto per coppia, senza `--delivery`) è giusta e i suoi numeri tornano. I medi stanno nella strada B (consegna), in due prove che
possono bocciare un compilatore giusto, e in tre numeri che non sono quelli della misura.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con un prototipo mio (`/tmp/rv-l3es`) sulle divisioni vere di `/tmp/v4/p7` (Rocket, N 4, 3 semi, 8 FPGA) e su circuiti a caso delle prove della prima parte:**
- la regola 2 con X 2.666 e 1.700: periodo **5.645** e **4.679** con le FPGA insieme, **5.050** e **4.094,5** se ognuna parte appena può. Tutti e quattro dentro le soglie del §5; oggi 6.269;
- X dei due chip: 1.543, 2.431, 1.378 e 2.288 escono dai file citati; 157 e 235 cicli anche;
- 7 × 7 + 9 + 1 = 59 lotti in uscita, sotto 64; i limiti 255, 1.024, 4.096 e 512 sono quelli di `carica4.py`; i nomi di `ISA-v4.md` §8;
- la formula del periodo libero (media più alta fra i giri) contro una simulazione;
- raccolta: `_raccolta` vera di `carica4.py` su 4.746 FPGA di 1.583 circuiti a caso, mai più passi del periodo;
- §7: `MEM_MASK` è tutta a 1 in `fnx4_per_cl.sv` e nella CL di sintesi, e `controlla_misure` guarda i core senza memoria.

**NON verificato:** lr10 con X (non rifatto); `--sposta` con X; i registri con il calendario nuovo; il trasporto vero (serve la quota AWS); la stima in giorni.
Non ho letto gli altri rapporti in `gstack/`.

## Medi

### M1. "X si dà senza questi cicli" (§2.1) va contro le regole 2 e 3 e contro il §5
Regola 2: coda L + max(0, X − D). Regola 3: periodo = max(VCPL + D, arrivo + X). Tutte e due sono giuste solo se X **contiene** D: se X non lo contiene, D non si toglie e nel secondo ramo manca.
È così anche in `conti_d4.py`, funzione `b` (`s` è lo scambio misurato sull'RTL, consegna compresa), e il §5 dice "X qui contiene già la consegna".
**Prova, con i numeri del piano** (Rocket, X 2.666, un lotto; FPGA 3: VCPL 3.842, ultimo `XSEND` 2.965; D = 378 + 4 + 4 × 7 = 410):

| Come si dà X | Periodo della regola 3 |
| --- | --- |
| con la consegna, 2.666 | 5.645 (giusto) |
| senza, 2.256, come dice il §2.1 | **5.235**: 410 cicli in meno del vero, −7 % |

**Correzione:** togliere la frase e scrivere "X contiene la consegna con un lotto per coppia; ogni lotto in più che arriva aggiunge 4 cicli anche ad `arrivo + X`".

### M2. I tagli non guardano la consegna di chi riceve: con `--delivery` e K > 1 il periodo si allunga e L5 boccia
La regola 5 sceglie i tagli con la fine più bassa di **chi manda**. Ma ogni lotto in più costa 4 cicli a **chi riceve** (§2.1), e la scelta della regola 4 è FPGA per FPGA, quindi non lo vede. K di serie è 3 e niente vieta di usarlo con `--delivery`: solo il §5 dice "solo con K 1".
**Prova** (`r2b.py`, regole 2-5 alla lettera, 2.020 circuiti a caso, F 2-8, P 5-40, costo 1,17):
- in **92** il periodo della macchina con K 3 è più lungo che con K 1 (esempio, seme 49: 279 contro 271);
- in **2** il programma con X è più lungo di quello di oggi con gli stessi X, P e K: semi 907 (197 contro 193) e 955 (159 contro 158,3). L5 chiede "mai più lungo": lì boccia un compilatore che segue il piano.

A mano: una FPGA con 32 parole a t 10 e 32 a t 88, costo 1. Un lotto finisce a 91, due a 90: un ciclo guadagnato, 4 persi da chi riceve.
**Correzione:** si taglia solo se accorcia il periodo della **macchina**, contando i 4 cicli per lotto in chi riceve; oppure con P > 0 si usa sempre K = 1, e il compilatore rifiuta altro. L5 deve dire con quali P, K e costo gira.

### M3. L7 può bocciare un compilatore giusto
"Di quanto cresce il tempo in 840 Vcycle, dopo i primi 200": se una FPGA che non dipende dalle altre è di poco la più lenta, dopo 200 Vcycle il tempo più alto è ancora quello di un'altra partita più avanti.
**Prova** (`r1b.py`, generatore delle prove, X a caso): su 1.433 circuiti uno sbaglia, il seme 1642. La FPGA 5 ha periodo 147, la 6 ha 146 ma parte circa 2.400 cicli più avanti.
Periodo della regola 3: **147**. Crescita del tempo più alto fra 200 e 1.040: **146**. Dopo 20.000 Vcycle: 147. Se invece si guarda la crescita di **ogni** FPGA, 649 circuiti su 1.433 ne hanno una diversa.
**Correzione:** confrontare **la più alta fra le crescite delle singole FPGA** (non la crescita del tempo più alto). Negli stessi 1.433 circuiti è uguale sempre.

### M4. I tre numeri "5.513, 5.313, 5.270" (§2.5) non sono quelli del caso pesante del §5
Con X 2.431 e costo 235 / righe, un lotto per coppia deve ridare il periodo con i dati dentro X, cioè 5.645: il §5 è costruito così.
**Prova** (`k.py`, FPGA 3, 127 righe di dati più 7 testate, costo 1,754, tagli ottimi):

| Seme | K 1 | K 2 | K 3 | K 4-7 |
| --- | --- | --- | --- | --- |
| 1 | 5.668 | 5.482 | 5.458 | 5.458 |
| 2 | 5.773 | 5.587 | 5.563 | 5.563 |
| 3 (il migliore) | **5.645** | **5.459** | **5.435** | 5.435 |

Nessun seme dà 5.513, e con X 1.543 il migliore fa 4.679 / 4.547 / 4.538. La conclusione resta (tagliare serve), ma chi confronta il codice con quei numeri cerca un errore che non c'è. Con questi, la regola "entro l'1 %" sul Rocket sceglie già K = 2 (5.459 contro 5.435).
**Correzione:** mettere 5.645 / 5.459 / 5.435, con X, costo e seme accanto.

## Bassi
- **B1. Il periodo "ognuna appena può" può uscire più lungo di oggi, e L5 non dice quale dei due guarda.** Si sceglie sull'altro periodo. Prova (`r3.py`, P 0, costo 0): 305 circuiti su 3.491; il peggiore è il seme 5211, 89 contro 86. Sul Rocket non succede (X 2.666: 5.050 con 3 semi; oggi, con il solo seme 1, 5.418).
  Correzione: L5 vale per il periodo con le FPGA insieme; per l'altro si scrive in quanti casi sale. Per la strada B, che gira così, dire che la scelta è fatta sull'altro numero.
- **B2. Nella riga della strada B mancano 4 cicli.** X di `quota-scambio` non ha `PREP` (`lr10_vero.py` §3 lo somma **dopo** il massimo), il piano lo mette solo in D: 5.645 invece di 5.649. Correzione: in quella riga X = 2.670 e 1.704.
- **B3. Pareggi con un costo decimale.** `(1000 + a·c) + b·c` e `1000 + (a + b)·c` con c = 157/134 in virgola mobile sono diversi in 237 prove su 1.000, quindi "a parità, meno lotti" e "stessa fine" (L4) dipendono dall'arrotondamento.
  Correzione: conti con frazioni esatte (`Fraction`) o interi, e periodo arrotondato in su solo alla fine.
- **B4. L2 non dice con quanti registri gira.** Con 2.048 e 256 i rimedi non partono (lo dice il piano per i pezzi veri), quindi "vale anche nei giri dei rimedi" (regola 2) resterebbe solo a L8.
  Correzione: R e Rn piccoli e a caso come in P2, e scrivere in quanti circuiti un rimedio parte con X > 0.
