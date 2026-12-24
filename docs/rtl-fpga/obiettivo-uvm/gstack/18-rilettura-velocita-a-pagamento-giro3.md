# Rilettura, giro 3: velocità dei simulatori a pagamento (24/12/2026)

Revisore nuovo, da solo. La skill gstack `review` non è stata usata in questo giro: è una rilettura mirata alle correzioni del giro 2.

## Verdetto: PULITO
**0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI.**

## Cosa ho verificato / cosa NON ho verificato
- **Verificato:** `paid_simulator.py` e `paid_simulator.awk` eseguiti: tutti e due uguali a `paid_simulator.txt`. Rifatti a parte: 2,3-3,2 e 1,6-1,8 con il banco; 0,35-0,43 con 8 thread; 17-21 volte fra i due Verilator. Controllati i file citati: Gemmini 3.368 cicli e 160 core, 44.199-50.935 cicli/s, `MERCATO.md` §6 e §7, `PIANO-v4.md` §2, P2 e P3.
- **Letto con lo strumento che riassume le pagine:** Altera (gratis, 40% più lenta, 5.000 istanze), Synopsys Cloud §9.3.5 e §9.3.7, Siemens V8.0 §3.3b e §8.1. Confermano il documento.
- **NON verificato:** l'originale di GEM; le pagine di EDA Playground e del portale di prova Synopsys, non rilette in questo giro; le condizioni di Cadence (Xcelium).

## I rilievi del giro 2
| N. | Stato |
| --- | --- |
| 1 (ALTO, stima chiamata "misurato") | risolto |
| 2 (limite su Verilator) | risolto |
| 3 (banco nella soglia) | risolto, conti giusti |
| 4 (P3 del piano) | risolto; il testo nuovo dice un po' troppo: rilievo 1 |
| 5 (Questa Starter e DSim) | risolto |
| 6 ("configurazioni diverse") | risolto; la frase nuova è imprecisa: rilievo 2 |
| 7 (xsim solo per chi paga) | risolto |
| 8 (awk) | risolto |
| 9 (tabella delle revisioni) | riga aggiunta, ma con una colonna in meno: rilievo 4 |

## Rilievi nuovi

### 1. MEDIO. Il divieto è esteso a licenze che nessuno ha letto
- **Testo:** "P3 prevede di misurare una volta VCS, Xcelium o Questa con una licenza. Con queste condizioni non si fa senza un permesso scritto del venditore."
- **Prova:** le condizioni citate sono di Synopsys Cloud, del portale di prova Synopsys e di Siemens. Xcelium è di Cadence: cercando "Cadence" nel documento non c'è nessun risultato. Manca anche il contratto di una licenza VCS comprata fuori dal cloud. La sezione "NON verificato" non lo dice.
- **Testo proposto:**
> Con le condizioni lette (Synopsys Cloud, prova Synopsys, Siemens) non si fa senza un permesso scritto del venditore. Quelle di Cadence (Xcelium) e di una licenza VCS comprata fuori dal cloud non le abbiamo lette: prima di P3 si leggono.

E in "NON verificato" aggiungere: "le condizioni di Cadence (Xcelium) e di una licenza VCS comprata fuori dal cloud".

### 2. BASSO. "Confrontava due Verilator" non è quello che faceva il file 13
- **Testo** (`COSTO-CLIENTE.md` §1): "Il «circa 7×» ... confrontava due Verilator che vanno 17-21 volte diversi."
- **Prova:** il file 13, riga 35, confronta i **nostri 74 kHz** con i 9,6-10,6 kHz di Verilator a 8 thread in GEM. Il 17-21 è un'altra cosa: il nostro Verilator a un thread contro quello di GEM.
- **Testo proposto:**
> Il "circa 7×" di `gstack/13-rilettura-costo-cliente-giro4.md` non si usa: confrontava i nostri kHz con quelli di GEM, ma a un thread il nostro Verilator va 17-21 volte quello di GEM, quindi le due prove non sono confrontabili.

### 3. BASSO. Sui chip grandi manca che la velocità è il traguardo, non la stima di oggi
- **Testo:** "`../mercato/MERCATO.md` §6 stima 0,76-3,36 volte per un chip come OpenPiton a 8 core, e 5,2-11,5 per un chip come lr10 con la media di GEM."
- **Prova:** in `MERCATO.md` §6 "Il motore è al traguardo di 27,8 kHz su lr10 (3×)". Con la stima della fase 2 (1,94-2,32×) lr10 fa 4,62-9,82: il minimo scende sotto la soglia di 5. La conclusione del documento non cambia.
- **Testo proposto:**
> Sui chip grandi vale lo stesso: `../mercato/MERCATO.md` §6, con il motore al traguardo di 3× Verilator e il banco compreso, stima 0,76-3,36 volte per un chip come OpenPiton a 8 core e 5,2-11,5 per uno come lr10 con la media di GEM (4,6-9,8 con la velocità stimata in fase 2).

### 4. BASSO. La riga nuova in `COSTO-CLIENTE.md` §9 ha 3 colonne invece di 4
- **Prova:** l'intestazione è "Giro, gstack, Revisore esterno, Che cosa è cambiato". Nella riga "dopo il 5" il cambiamento finisce sotto "gstack" e l'ultima colonna resta vuota.
- **Testo proposto:**
> | dopo il 5 | `gstack/15-plan-ceo-review-velocita-a-pagamento.md` | `gstack/16-...`, `gstack/17-...` e `gstack/18-...` | la frase su Gemmini e il punto 2 della proposta: vedi `VELOCITA-SIMULATORI-A-PAGAMENTO.md` |

### 5. BASSO. Anche il confronto in privato può essere vietato al cliente
- **Testo:** "Sopra, il confronto lo fa il cliente in privato."
- **Prova:** Synopsys Cloud §9.3.7 vieta di dare i risultati a terzi e anche "otherwise use any Licensed Software or Report for benchmarking purposes". Il documento mette "se la sua licenza lo permette" solo per i tempi che il cliente ci dà.
- **Testo proposto:**
> Sopra, il confronto lo fa il cliente in privato, se la sua licenza lo permette.
