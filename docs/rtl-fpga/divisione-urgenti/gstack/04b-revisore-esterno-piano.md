# Revisore esterno, giro 4 del piano (23/12/2026)

**Esito: NON PULITO. 0 critici / 0 alti / 1 medio / 4 bassi.**
Letti: piano, programmi, `quota-scambio`, compilatore, `otto.py`. Prove fatte in `/tmp/rev4b`, un processo alla volta.

## Risposta alla domanda
- **Sposta.cpp fa conti esatti?** Sì, sulle operazioni del grafo.
- **Il piano darebbe una risposta onesta?** Sì sui limiti del core e sul confronto con la cieca. Il "di quanto" invece verrebbe da una divisione scelta con un peso sbagliato: il conto svelto non riconosce la FPGA davvero più carica.
- **L'idea sembra comunque viva:** nei programmi compilati la divisione `pg` porta la FPGA più carica da 64.524 a 42.475 istruzioni urgenti (−34 %, MISURATO). Il periodo non l'ho calcolato.

## Rilievi

### 1. MEDIO: il conto svelto conta operazioni del grafo, ma il periodo lo fanno le istruzioni compilate, e la classifica si rovescia
Istruzioni urgenti contate sui `fpga<p>.pkl` con `ridividi.urgenti`, contro la riga "dopo" di `pg.log`:

| Divisione `pg` | FPGA 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| conto svelto | 26.451 | **38.673** | 22.297 | 26.567 | 24.528 | 26.363 | 34.881 | 34.908 |
| compilato | 34.783 | 29.475 | 26.432 | 31.604 | 30.239 | 31.365 | **42.475** | 40.352 |

- Per il conto svelto la più carica è la FPGA 1. Nel compilato è la settima su otto; le più cariche sono la 6 e la 7.
- Causa: la risposta PLIC/CLINT pesa 18.838 operazioni "solo sue" nel piano, ma nel programma della FPGA 3 di oggi (a0, `anticipa/84834`) sono **5.815 istruzioni**, il 9 % e non "più di un quarto".
  I contatori al contrario: 16.556 operazioni nel piano, 25.763 istruzioni solo loro nel compilato.
- Anche sulla cieca (`c2`): il conto svelto dice 65.323 → 48.002 (−27 %), il compilato 64.524 → 58.531 (−9 %).
- Effetto: `sposta.cpp` (r. 51, 56 e 63) dà metà delle mosse e il costo più alto alla FPGA 1, che è già scarica. Anche la scelta fra i 3 semi ("meno urgente nella FPGA più carica", §3.5) guarda la FPGA sbagliata.
  La divisione provata non è la migliore del metodo: un "non vale" o un guadagno piccolo non direbbero niente sull'idea.

**Correzione:** dare a ogni operazione un peso in istruzioni compilate (contate dopo legalizzazione, bilanciamento e LUT sui programmi di oggi) e usarlo in `urg` e `ops`, in `Grafo.conto` e nella scelta del seme. Se è troppo lungo, almeno due fattori
(PLIC/CLINT circa 0,3; contatori circa 1,6; resto circa 1,2: STIMATI da questi numeri). Poi controllare che la FPGA più carica del conto sia quella del compilato **prima** dei 3 semi di `ridividi.py`. Correggere il §2 e la "causa" del §3.2.

### 2. BASSO: `metti_div.py` sceglie il seme col calcolo senza scambio, che col trasporto lento non è quello giusto
FPGA 3 di oggi, X = 2.666, con le scadenze già trattate per il seme 1 (quindi un po' a favore del seme 1):

| | seme 1: senza scambio / periodo chiesto | seme 2 | seme 3 | sceglie |
| --- | --- | --- | --- | --- |
| a0 | 3.620 / **4.689** | 3.803 / 4.929 | 3.557 / 4.784 | 3 |
| a2 | 3.663 / **4.676** | 3.814 / 4.769 | 3.576 / 4.769 | 3 |
| a1 | 4.686 / 4.696 | 3.659 / **4.388** | 3.764 / 4.584 | 2 (giusto) |

Con le 8 FPGA insieme (a0, trattativa corta uguale per tutte): tutti semi 1 = 4.746; scelta di `metti_div` = 4.745; la stessa scelta con la FPGA 3 al seme 1 = 4.675. Cioè 1,5 %, metà della soglia del 3 %.
È basso perché la regola è uguale per tutte le divisioni e c'è anche la mediana.
**Correzione:** scegliere il seme di ogni FPGA dal periodo che chiede con lo scambio, a parte per lento e veloce.

### 3. BASSO: su a1 e a2 non è scritto contro quale cieca si confronta
Il §4 lo dice solo per a0. Il km1 più basso non è il più veloce: in `a2-misura/A2-k96-b-s1..s3` km1 114.816 / 116.080 / 116.643 danno 5.838 / 5.781 / 5.900 cicli. **Correzione:** su a1 e a2 usare la cieca che vince su a0.

### 4. BASSO: "Vale solo in parte" non dice quale trasporto, né mette un limite all'altro
Esempio: lento −4 % ovunque, veloce +5 %. "Vale" no; il primo ramo di "in parte" si può leggere sì, il secondo dice no. **Correzione:** "il lento scende di almeno il 3 % in media e il veloce non peggiora di più dell'1 %, o viceversa".

### 5. BASSO: il metodo scritto non è quello fatto girare
- Il piano dice "partenze: oggi e la migliore cieca", 3 semi. `pg` è partita dall'uscita di `pf` e con K = 8, non 4: rifacendo il costo dai numeri dei log torna la stessa parte per le parole (1,75) solo con K = 4 per `pe`/`pf` e K = 8 per `pg`/`ph`.
- Le corse sono già 8 (`pa`-`ph`), con pesi diversi. Nel piano K, T, C e mosse non ci sono.
- `catena.sh` si ferma a `metti_div.py`: periodo, mediana dei semi e controlli si lanciano a mano.

**Correzione:** scrivere i pesi, le partenze e quante corse; mettere `insieme.py`, `controlla.py`, `limite.py` e `rtl_quota.py` in uno script.

## Controllato e a posto
- **`sposta.cpp`:** 60 grafi a caso, 24.000 mosse, confronto a ogni mossa con un conto da capo scritto a parte: operazioni, urgenti e parole **0 differenze**. Letto anche il ritorno indietro di un blocco: giusto (partono tutti dalla stessa FPGA).
- **`scambio_x.py`:** con la matrice di oggi dà 2.666 / 2.032 e 1.700 / 982, come scritto.
- **`prepara_corta.py`:** su a1 uguale a `prepara.py` in 8 FPGA su 8, 20.165 parole (`/tmp/u/v/a1.log`, letto, non rifatto).
- **Limiti del core v4:** `controlla.py` copre registri, cassetta e programma; il caricatore di `rtl_quota.py` lotti e tabelle. Bastano.

## Non controllato
Il periodo della divisione nuova; `sposta_urgenti.py` da capo sul grafo vero (servono più di 2 GB o di un minuto); le 671 parole e i 1.375 registri del §2.
