# Pagina Simulation, da zero: piano e controllo di partenza (23/12/2026)

**Cosa vendiamo e a chi:** simulazione RTL ciclo per ciclo su FPGA AWS, nel conto AWS del cliente; per chi progetta e verifica
chip e oggi usa Verilator.

**Cosa ha chiesto Mirco (23/12, 17:38 e 17:44):** una pagina di prodotto non è una landing. Niente hero come la home, niente
"Get started" e "Read the docs" in apertura. Una pagina che spiega cosa succede, con un bel visual che non occupa tutta la prima
schermata. Le bozze di prima (`../simulation/`) sono bocciate e non si riusano.

## 1. Cosa c'è nella pagina

1. **Apertura bassa:** titolo di misura normale, a sinistra, e tre righe di spiegazione. Nessun bottone.
2. **Il visual, una corsa ciclo per ciclo, da sinistra a destra.** Il tempo va in orizzontale. In alto il testbench sulla CPU: dà
   gli ingressi, aspetta mentre il chip corre da solo, alla fine controlla le uscite. Sotto, 8 fasce, una per FPGA: ogni riga
   sottile è un processore (un campione di 10 per FPGA, scritto in pagina) e la parte piena è il suo lavoro nel ciclo. **Mentre**
   lavorano, i valori passano da una FPGA all'altra attraverso la memoria della macchina, disegnata al centro. Tutti finiscono,
   poi tutti ripartono insieme. Il programma di ogni processore è lo stesso a ogni ciclo, quindi il disegno si ripete uguale.
   Si capisce da fermo; l'animazione passa solo una luce da sinistra a destra. Alta circa metà schermo a 1440x900. Sotto, quattro
   spiegazioni, ognuna con il pezzo di disegno di cui parla. Su telefono: meno cicli, spiegazioni una sotto l'altra.
3. **Dal comando al risultato:** l'uscita di `fenvix run --top soc`, riga per riga, con accanto cosa sta succedendo. Numeri di
   esempio coerenti fra loro e con la home: `linux_boot` 7 h 52 m in Verilator, 1 h 26 m a 5,5x, 263 milioni di cicli (a 51 kHz,
   cioè 5,5 x 9,27 kHz di `lab/rtl-fpga/dati/parendi_tab3.csv`).
4. **Perché va più veloce:** i 28 thread della corsa migliore di Verilator (`../TESTI.md` riga 55) contro 266 processori per 8
   FPGA (`PIANO-v4.md` riga 49), disegnati uno per uno. Accanto è scritto che un processore è molto più semplice e lento di un
   core della CPU: il conto dei quadratini non è la velocità.
5. **Cosa resta uguale a Verilator e cosa cambia**, con le righe della tabella qui sotto.
6. **Quando usarlo e quando tenere Verilator.** Poi i collegamenti alle altre pagine. Nessuna CTA finale.

| Riga | Fonte |
|---|---|
| Stessi file Verilog e SystemVerilog, Verilog da Chisel | home, `PIANO-v4.md` §2 |
| Stesso stato a ogni fronte di clock | `contratti/ISA.md` §2, home |
| Testbench SystemVerilog, UVM o cocotb sulla CPU | `PIANO-v4.md` righe 605-608 |
| `$display`, `$finish`, codice di uscita | `PIANO-v4.md` riga 594, home |
| Dopo una modifica: si ricompila un programma, niente sintesi | home |
| Forma d'onda: l'ultimo tratto prima dell'errore | home, sezione debug |
| Segnali: non si vedono quelli che non arrivano a nessuna uscita | `PIANO-v4.md` righe 52-54 |
| Guadagna meno se il testbench interviene a ogni ciclo | `PIANO-v4.md` righe 58 e 536-539 |

**Diverso dalla home:** là ci sono il chip 3D con le 8 schede, le barre della giornata, il diff della CI, la forma d'onda del
debug. Nessuno di questi si ripete. L'idea del coordinatore (forme d'onda con Verilator al 18%) è scartata: la home ha già una
forma d'onda nella sezione debug e due corsie Verilator/Fenvix nella giornata.

## 2. Chi scrive cosa

| Cosa | Scrive | Legge |
|---|---|---|
| Questa pagina | solo `docs/rtl-fpga/vendita/landing/simulation-v2/` (cartella nuova) e una pagina privata nuova | la home al commit `2a69735a` |
| Thread "Modificare la home Opus" | `home-v3-opus/` e il main di `fenvix-landing` | - |

- Dalla home si **copiano** da quel commit colori, caratteri, menu, logo e fondo pagina. Nessun file della home cambia.
- I collegamenti di menu e fondo pagina vanno alle sezioni della pagina privata della home; Simulation resta su questa pagina.
  Quando le altre pagine esistono si cambiano. "Get started" resta solo nel menu, che è uguale su tutto il sito.
- `fenvix-landing` non si tocca. Niente va online. La pagina privata vecchia non si sovrascrive.
- Prima del push: `git pull --no-rebase`, controllo dei segreti nel diff. Un push qui non fa partire i due workflow (filtrano `lab/`).

## 3. Dove gira

Pagina statica senza build: canvas 2D e HTML, nessuna libreria. Le prove (Chromium, 1440, 1024, 768, 390 e 360 px) durano meno di
un minuto nel contenitore; GitHub Actions non farebbe guadagnare niente. Il risultato delle prove è passa o non passa.

## 4. Prove

| Caso | Atteso |
|---|---|
| 1440, 1024, 768, 390, 360 px | niente scorrimento laterale, nessuna etichetta sovrapposta o tagliata |
| Prima schermata a 1440x900 | titolo, spiegazione e figura con le sue etichette tutti visibili; nessun bottone fuori dal menu |
| Figura ferma (movimento ridotto) | tutto disegnato, etichette comprese |
| Senza JavaScript | testi, tabella e menu leggibili; nessun riquadro vuoto |
| Fuori vista o scheda nascosta | l'animazione si ferma |
| Menu | si apre con mouse, tastiera e telefono; ogni collegamento ha una destinazione |
| Moltiplicatori (`\d+(\.\d+)?[x×]` nell'HTML) | solo 5.5x |
| Fotogramma mediano della figura, 390 px, CPU rallentata 4 volte | sotto 20 ms |
| Figura per chi non vede | testo alternativo che dice le stesse cose |
| Errori in console | 0 |

## 5. Dopo

Bozza in pagina privata a Mirco. Il giro completo di gstack e del revisore esterno si fa sulla versione che approva.

**Piano B:** se la figura non si capisce, resta la struttura della pagina e si rifà solo la figura, con meno righe più grosse.

## 6. Esito del controllo (23/12)

gstack `plan-ceo-review` e revisore esterno: **può partire** per tutti e due, 0 critici. Due rilievi alti uguali per tutti e due,
corretti qui sopra: il testbench era disegnato a ogni ciclo (è il caso lento) e lo scambio era disegnato dopo il lavoro (avviene
durante). Corretti anche i medi e i bassi. Rapporti: `gstack/01-plan-ceo-review.md`, `gstack/01b-revisore-esterno.md`.
Scelte segnate "deciso da Claude, da rivedere": telefono, collegamenti, altezza della figura, "Get started" nel menu.
