# Revisore esterno, giro 4: contratto ISA v4 (22/12/2026)

**Esito: NON PULITO** — CRITICO 0, ALTO 1, MEDIO 1, BASSO 3.

Ho lavorato su una copia in `/tmp/rev4-esterno`, senza aprire gli altri rapporti di questa cartella. I programmi delle prove
(`t1.py` ... `t8.py`) stanno lì e non nel repo: la cartella è temporanea, quindi qui sotto c'è quello che serve per rifarle.

## Cosa ha verificato / cosa NON ha verificato
- Verificato (MISURATO): i rilievi qui sotto; `prove_v4.py` intero (uscita identica a `risultati/prove.txt`); `conti_v4.py`
  (identico a `risultati/conti.txt`); i numeri del testo elencati in fondo.
- NON verificato: `guasti_v4.py` non l'ho rifatto (come da richiesta): ho solo contato le righe del file dei risultati. `conti_v4.awk`
  non l'ho rifatto. Niente RTL, niente compilatore vero.

## Rilievi

### 1. ALTO — V = 2, host reattivo e fermata: il banco di prova vede un Vcycle che poi viene buttato
**Dove:** §5.5 ("Host reattivo"; "L'host butta le uscite con numero ≥ j dopo la fermata"), §11 prima riga.

**Problema.** Con V = 2 le uscite del Vcycle j possono partire nello stadio 0, nello stesso periodo che chiude j − 1. L'host
reattivo deve usarle subito, per calcolare gli ingressi di j + 1. La parola della fermata va solo alle FPGA (§5.1), quindi in quel
momento l'host non può sapere che j − 1 ha fermato il motore. Quando lo scopre è tardi: il banco ha già visto O(j) e ha già dato
I(j + 1). La regola "butta dopo la fermata" non basta, e un banco vero (UVM, cocotb) non torna indietro. È il caso che
`PIANO-v4.md` r. 409 voleva evitare ("il banco vedrebbe un ciclo in più senza errore"), e §11 lo dà per chiuso.

**Prova** (`t2.py`: circuiti di `genera_v4.py`, semi 0-199, solo programmi `reattivo`; corsa(12) con maschera 1, poi corsa(6);
l'host tiene i gruppi già calcolati e li rimanda uguali, come chiede §2.6; confronto con l'interprete RTL):

| | V = 1 | V = 2 |
| --- | --- | --- |
| fermate prima di N | 93 | 57 |
| il banco ha già visto O(k) con k ≥ j | 0 | **28** |
| dopo la ripresa, senza deposito: diversi dall'RTL | 0 | 0 |
| dopo la ripresa, con il deposito r0 = 0x1234 a motore fermo: diversi dall'RTL | 0 | **4**, senza nessun errore |

Esempio, seme 54, V = 2: il motore si ferma con j = 2, ma il banco ha già visto O(2) con u2 = 7 e ha già dato I(3). Dopo il
deposito la O(2) vera ha u2 = 4660. I(3) è calcolato sul valore sbagliato.

**Perché le prove di oggi non lo vedono:** in `un_programma` il banco reattivo è una funzione senza memoria (`ing(k, o)`), che si
può richiamare quante volte si vuole.

**Ho provato a smentirlo:** con V = 1 non succede; senza deposito un host che rimanda gli stessi gruppi arriva allo stato giusto, ma
il banco ha comunque visto un ciclo in più. Il testo non dice né di usare V = 1 né di trattenere le uscite.

**Correzione:**
- §5.1: il lotto `fermata` va a ogni FPGA **e all'host**;
- §5.5: "Con V = 2 e maschera diversa da 0, l'host dà O(k) al banco solo quando ha la parola della fermata di k − 1 e
  quella parola AND maschera vale 0. Se non vale 0, non dà O(k) e non manda altri gruppi. I gruppi da j in poi già calcolati li tiene e li
  rimanda uguali nella corsa dopo";
- una prova con un banco che ha memoria e un deposito dopo la fermata, e un guasto che toglie la regola.

La correzione regge sul modello (`t6b.py`, stessi semi, parola della fermata all'host con ritardo a caso da 1 a 60 cicli): O(k) con k ≥ j
visto 0 volte su 57, 57 riprese uguali su 57 con e senza deposito, nessun blocco. Non può bloccare: la fermata di k − 1 parte prima
della fine del periodo k, e gli ingressi di k + 1 servono dopo.

### 2. MEDIO — L'host non può sapere quale condizione ha fermato il motore, né se una condizione è scattata all'ultimo Vcycle
**Dove:** §2.6 punto 3, §6.1, §8 (`condizioni`).

**Problema.** Le condizioni sono fino a 16, ma la parola della fermata va solo alle FPGA e non è fra le cose che §6.1 fa leggere.
Se la condizione scatta proprio al Vcycle N, la corsa sembra finita per N: un host che va avanti a corse da N "finché scatta" la perde.

**Prova** (`t3.py`): la parola della fermata è un ingresso da 2 bit, un registro conta i Vcycle, corsa(5) con maschera 3. Tre casi:
scatta A a k = 4, scatta B a k = 4, non scatta niente. Con V = 1 e con V = 2, j (5), numero di corsa, fotografia e uscite sono
**identici** nei tre casi.

**Perché non è ALTO:** un rimedio c'è già, anche se il testo non lo dice. Se la stessa casella sta anche in un lotto di uscita, l'host vede
la parola: provato con V = 2 (`t7.py`), nei tre casi legge 1, 2 e 0. E se si ferma prima di N, j basta a dire che una condizione è scattata.

**Correzione:** la stessa del rilievo 1 (il lotto `fermata` va anche all'host). In più, in §2.6: "alla fine della corsa l'host legge la parola
dell'ultimo Vcycle chiuso: dice quali condizioni sono scattate, anche se la corsa è finita per N".

### 3. BASSO — Due uscite nello stesso posto non possono usare la stessa casella nello stesso lotto, e il testo non lo dice
§8 permette due uscite nello stesso posto. Il modo naturale è un `XSEND` solo e due voci con la stessa `casella`. **Prova** (`t4.py`):
nello stesso lotto il modello risponde `lotto 1: casella ripetuta`; in due lotti diversi lo accetta e i valori sono giusti. È un rifiuto al
caricamento, non un risultato sbagliato. **Correzione:** scrivere in §5.1 "una casella può stare in più lotti, ma una volta sola in
ognuno", oppure permetterlo.

### 4. BASSO — Un ingresso o un'uscita che non sta in nessun lotto passa senza errore
**Prova** (`t4.py`): l'uscita `b` in nessun lotto → la corsa torna solo `a`; l'ingresso `z` in nessun lotto → accettato e ignorato; l'uscita `a` in due
voci con caselle diverse → accettato, vince l'ultima (1 al posto di 0 al Vcycle 0). In v2 §6 un ingresso non scritto è un errore. Serve un
errore del compilatore per arrivarci. **Correzione:** in §8 "ogni parola di ogni uscita sta in una voce sola; un ingresso senza voci è
ammesso solo se nessuno lo legge", con il controllo nel caricatore.

### 5. BASSO — `posti` è una lista di coppie, ma §8 la scrive come una coppia
§8: "`posti`: [core, posto]". **Prova** (`t8.py`): con `posti: [0, 0]` il modello risponde `documento malformato: TypeError`; vuole `[[0, 0]]`.
**Correzione:** "`posti`: lista di [core, posto]".

## Che cosa ho provato e ha retto
- **`prove_v4.py` intero:** 11 prove ok, uscita identica al file salvato.
- **Ritardi molto diversi** (`t5.py`): 3 FPGA, semi 2000-2109, V = 1 e V = 2, ritardo fisso per coppia fra 1 e 700 cicli, credito fino a 900,
  partenze sfalsate fino a 2.000, Q = 1 e 2, coda per mittente, numero di corsa che fa il giro, letture anticipate. 1.100 corse (a flusso, ferme e
  reattive) con fermate, depositi in registri e memorie, veleno: stato, memorie, uscite e j uguali all'RTL, nessun blocco. Una prima corsa
  dava "macchina bloccata": era la soglia del modello, tarata sul parametro `ritardo` e non sui miei ritardi. Con la soglia più alta sparisce, quindi non è un
  rilievo.
- **Fotografia fatta con V = 1 e ripristinata con V = 2, e viceversa** (`t4.py`): 119 circuiti, 6 passaggi ognuno, altra divisione e altro numero di core, con
  veleno dopo ogni ripristino: sempre uguale all'RTL.
- **Trasporto che si svuota a motore fermo** (serve al caricamento, §5.6): 714 fermate su 714, crediti tutti a 0.
- **Ragionati e controllati sul testo, senza trovare errori:** nomi della doppia copia nei due stadi (§2.3, §2.4), primo periodo e `LUT` a vuoto, due raccolte per lotto, apertura e
  scadenza dei quattro tipi, prova del non blocco (§5.4), durata della pausa (§5.3), credito con `XSEND` ancora nella pipeline, codifica (nessun bit in comune con `u`), registri
  derivati contro `anticipa.py`.
- **Numeri del testo:** 856 / 398 / 458 / 457 / 242 / 19.132, 117 usi sbagliati, 11 su 86, 116 su 116, 98 e 20 (`prove.txt`); 83 guasti e 81 controlli su 88 (`guasti.txt`, righe
  contate; 88 `esige` nel modello); da 7 a 38 operazioni e fino a 94 (rifatto); 4 programmi non fatti = 2 circuiti (semi 2 e 331) con V = 1 e V = 2 (rifatto); numeri di §9 e
  delle sintesi (`conti.txt`); somme di §10 (13 g e 6 g); `compila.py` r. 149-155 e righe citate del piano.
