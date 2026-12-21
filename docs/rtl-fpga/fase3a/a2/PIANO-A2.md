# A2: meno parole scambiate fra le FPGA per i contatori del 64 core (piano v2, 21/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO oggi):**
  - il FNX-IR del 64 core rifatto oggi è identico a quello della fase 2 (sha256 `cc58e7341675cf68...`), quindi le
    misure della fase 2 su quel FNX-IR valgono ancora e non si rifanno (`fase2/risultati/a2-contatori-k96.txt`);
  - com'è fatto l'albero dei contatori (`lab/rtl-fpga/fase3a/risultati/a2-albero-64core.txt`, da `a2/albero.py`).
- **Verificato nel codice:** ogni registro scambiato occupa `ceil(larghezza / 16)` caselle da 16 bit: una casella
  per ogni (registro, parola), contate in `fase2/compilatore/compila_fpga.py` (`unisci` e `info['coppie']`, r.
  278-288). Il `_parole` di `dividi_fpga.py` usa la stessa regola, ma solo per i pesi di KaHyPar. Un registro da 1 bit
  costa quindi una casella intera.
- **Provato dai due revisori del giro 1 (prototipi in `/tmp`, non salvati nel repo; si rifanno nei passi 2-4):** la
  trasformazione dà lo stesso circuito su 20 cicli e 3 semi, e il compilatore della fase 2 la accetta. Con la
  divisione di prima le parole scendono da 34.865 a 20.165, cioè esattamente la stima, e il VCPL a k 96 scende da 5.376
  a 5.058. Con la divisione rifatta da capo le parole sono 20.220-20.252, ma il VCPL sale a 5.838-5.965
  (`gstack/01-plan-eng-review.md`, `gstack/01b-revisore-esterno.md`).
- **NON verificato:** k 80; il rumore di KaHyPar con semi diversi; t_x e margini con la matrice vera (passi 4-5).

## 1. Cosa si è trovato (MISURATO)

A2 è un passo del compilatore del simulatore RTL su FPGA (piano v4): non cambia cosa vendiamo né a chi.

- I contatori `tl2axi4/count` sono 2.242 registri, quasi tutti **da 1 bit**:
  - 2.048 da 1 bit del bus `mbus`, nella FPGA 3;
  - 192 da 1 bit e 2 da 4 bit del bus `sbus`, nella FPGA 6 (fase 2).
- L'albero che li legge è fatto solo di `mux`, 2.307 in tutto.
  - I selettori sono 20, tutti `extract` da 1 bit di un indice. Dipendono da 577 registri del bus (`system_bus_xbar`,
    `broadcast`, `buffer` dei 64 tile) e da 129 letture di memoria (contate dal revisore esterno), che stanno in tutte le FPGA.
  - Il risultato arriva a 2 `and`, e da lì ai next di registri in tutte le FPGA.
  - In più ci sono 2 `eq` e 2 `ne` con una costante, sui due contatori da 4 bit.
  - Ogni contatore è letto solo da `add` (il suo next), dai `mux` come dato, da `eq` e da `ne`. Nessuno è un next
    diretto, un'uscita o una scrittura di memoria; tutti hanno valore iniziale 0 e nessuno è `interno` (revisori).
- Per questo la divisione fra FPGA copia l'albero in tutte le 8 FPGA, e ogni FPGA riceve tutti i contatori: 2.048
  parole per ogni coppia (3, x), 16 volte più del necessario, perché ogni bit viaggia in una casella da 16.

**Perché non l'idea di A2 della fase 2** (`docs/rtl-fpga/fase2/REGISTRI.md` sez. 4: l'albero solo nella FPGA dei
contatori). I selettori dipendono da registri e memorie di altre FPGA, quindi il risultato dell'albero sarebbe pronto
solo dopo che i selettori sono arrivati alla FPGA 3. Serve un secondo scambio nello stesso ciclo: il risultato che
torna alle altre FPGA. È il piano B4, il più caro.

## 2. A2, variante scelta: impacchettare i contatori da 1 bit

Si trasforma il FNX-IR **prima** della divisione, con un programma nostro, da fuori (`a2/impacchetta.py`, che usa
`fase1/fnxir/fnx.py` com'è). Nessun file del compilatore, del motore o dell'interprete cambia.
- **Gruppi:** i contatori da 1 bit dello stesso bus, in ordine di indice nel nome (`count_0`, `count_1`, ...), a 16
  per volta. Nel 64 core i gruppi sono tutti pieni: 2.048 = 128 × 16 e 192 = 12 × 16. Il programma accetta anche un
  gruppo finale più corto, che diventa un registro più stretto.
- **Registro nuovo:** si chiama `<prefisso>/tl2axi4/count_pacco_<n>` e il bit j è il contatore numero 16 n + j. Il nome
  contiene `tl2axi4/count`, quindi `albero_contatori.py` lo conta ancora tra i contatori.
- **Valore iniziale e next:** valore iniziale = i 16 valori iniziali al loro bit; next = `concat` dei 16 next, con il
  bit 15 per primo.
- **Letture:** ogni lettura del vecchio contatore diventa `extract` del suo bit.
- **Controlli che fermano il programma:** nessun contatore `interno`, nessuno usato come next diretto, uscita o
  scrittura di memoria, larghezza 1, ordine topologico rispettato (i `concat` dei next vanno dopo tutti i next).
- I due contatori da 4 bit restano come sono.
- **Uguaglianza:** il circuito fa la stessa cosa ciclo per ciclo, perché in FNX-IR un registro ha solo valore iniziale
  e next, e il reset sta già dentro il next. Lo prova il passo 3.

**Parole attese, con la divisione di oggi** (STIMATO in `a2/stima.py`; i revisori l'hanno già misurato con un
prototipo):
- coppie (3, x): da 2.539-2.545 a 619-625;
- coppie (6, x): da 631-671 a 451-491;
- totale: da 34.865 a 20.165 parole (−42 %);
- la FPGA 3, oggi lo scrittore più carico, scrive 8,7 KB per ciclo invece di 35,6 KB (a blocchi da 64 B per coppia:
  da 35.840 a 8.960 B).

**Istruzioni in più** (STIMATO dal codice: `legalizza.py`, riletto dai revisori):
- un `extract` di 1 bit costa 2 istruzioni, un `concat` di 16 bit circa 30;
- in tutto circa il 3 % delle istruzioni nella FPGA 3 e circa l'1,6 % nelle altre;
- è un massimo, perché il passo LUT può fondere una parte degli `or`.

## 3. Come si decide (cambiato dopo il giro 1)

Il piano v1 decideva con "il VCPL non sale più dell'1 %". Era sbagliato, per due motivi:
- A2 abbassa t_x e può alzare il VCPL. Conta il tempo per ciclo, cioè il VCPL al clock più t_x;
- il VCPL cambia di più per la divisione che per A2: con la stessa divisione alcune FPGA si spostano del 14-21 %.

**Regola nuova.** Si decide con i **margini verso l'obiettivo**: clock × (35,96 µs − t_x) / VCPL, come in
`fase3a/conto/otto.py`. Il t_x viene dalla matrice vera, il VCPL dalla compilazione.
- Si confronta il caso di oggi con A2, a k 80 e a k 96, a 250 e 375 MHz, per il 64 core e per lr10 (byte di lr10 da
  quelli del 64 core come nella fase 3a, R5).
- **A2 tiene** se il margine con A2 è più alto di quello di oggi nel caso pesante e non più basso di più del rumore
  nel caso leggero.
- Il rumore è la differenza fra i semi di KaHyPar (passo 4). Se una differenza sta dentro il rumore, si scrive
  "uguale", non "meglio" o "peggio".

## 4. Lavori, in ordine, con la stima (senior, lavoro per lavoro)

| # | Lavoro | Stima | Perché |
| --- | --- | --- | --- |
| 1 | `a2/albero.py`: com'è fatto l'albero | fatto, 0,5 h | misura, sez. 1 |
| 2 | `a2/impacchetta.py` (sez. 2), con i suoi controlli | 3 h | circa 150 righe; un prototipo dei revisori esiste, ma si riscrive nel repo, con nomi e ordine dei bit fissati |
| 3 | `a2/uguali.py`: la prova che i due FNX-IR fanno la stessa cosa | 4 h | vedi sotto |
| 4 | Misura | 4 h di lavoro, circa 2-3 h di macchina | vedi sotto |
| 5 | Conto: `fase3a/conto/otto.py` e `otto.awk` leggono la matrice vera (opzione nuova, il conto di oggi resta) e rifanno t_x, margini e lr10 | 3 h | i due modi devono dare gli stessi numeri; `prova_otto.sh` ha un caso a mano con una matrice piccola |
| 6 | `RISULTATI-A2.md` e revisioni (gstack `review` completo + revisore esterno, fino a "pulito") | 8 h | 2-3 giri, come per la fase 3a |

**Passo 3, la prova di uguaglianza:**
- **Stato a caso, reset a 0:** l'unico ingresso del chip è il reset, e un reset a caso cancella lo stato a caso.
- **Semi e cicli:** 20 semi × 20 cicli; a ogni ciclo si confrontano tutti i registri (i contatori letti dai bit del
  registro nuovo), le memorie e le uscite. L'interprete della fase 1 va a circa 5-14 cicli al secondo (misura dei
  revisori), quindi sono pochi minuti.
- **Memoria:** un processo per FNX-IR, oppure il modo `tabella` (circa 1,2 GB): due interpreti `generato` insieme
  superano i 15 GB della macchina (revisore, misurato).
- **Controllo diretto:** per ogni contatore vecchio, l'`extract` che lo sostituisce legge lo stesso bit in cui il
  `concat` del next lo mette.
- **Stati scelti apposta:** a ogni seme, per ogni registro nuovo, un contatore a 1 e gli altri a 0, così uno
  spostamento di un bit si vede sempre.
- **Mutanti che devono far fallire la prova:** due bit scambiati nel `concat`; un `extract` sul bit sbagliato.
- **Caso fatto a mano:** un FNX-IR piccolo con 17 contatori finti, cioè un gruppo pieno e uno da 1 bit.

**Passo 4, la misura:**
- **Programma:** `a2/misura.py`, che avvolge da fuori `compila_fpga` come fa `fase2/analisi/albero_contatori.py` e
  stampa `info['coppie']` (la matrice 8 × 8, che il compilatore calcola già), il VCPL di ogni FPGA, le parole dei
  contatori e il tempo.
- **Due divisioni, sempre:**
  - (a) la divisione di prima, fissata: `dividi_fpga(fissa=...)` vuole la FPGA di **tutti** i pozzi. Si prende la
    divisione di oggi intera e i registri che cambiano nome (`anticipa/<id>`, dopo `catene_mux`) si abbinano per
    l'ordine delle loro `memr`, come ha fatto il revisore. Così si vede l'effetto di A2 da solo;
  - (b) la divisione rifatta da capo da KaHyPar. Così si vede l'effetto di A2 più la divisione.
- **Corse:** k 80 e k 96; oggi e con A2; (a) e (b). Per il rumore, (b) con 3 semi di KaHyPar. Sono circa 10 corse da
  12-15 min ciascuna (misura dei revisori; la fase 2 dava 18-22 min con il riparto dei registri), una alla volta per
  la memoria (picco 5-6 GB).
- **Spostamento:** ogni corsa con e senza lo spostamento della fase 2 (`--senza-sposta`), perché la fase 2 usa lo
  spostamento a k 96.

Totale: circa 22 h di lavoro, cioè circa 3 giorni con le revisioni, 0 €. Si usa questa macchina (4 core, 15 GB).

## 5. Piano B, dal meno caro

- **B1, se con la divisione rifatta il VCPL della FPGA padrona dei contatori sale e i margini scendono:** si usa la
  divisione (a), cioè quella di prima con A2. Costa 0, perché si misura già nel passo 4. Va scritto come passo del
  compilatore: "la divisione fra FPGA tiene i padroni del giro prima" (da passare al thread del compilatore).
- **B2, se il VCPL sale per le istruzioni in più** (lo si vede in (a)): si cambiano i primi 4 livelli dell'albero.
  Invece di 15 `mux` per scegliere 1 bit fra 16, si usano uno spostamento e un `extract` (`shru` + `extract`), con i
  4 selettori più bassi come indice. Funziona solo se i 16 bit di un registro sono le 16 foglie di un sotto-albero:
  - nel bus `mbus` il primo livello sceglie fra `count_{2k+1}` e `count_{2k}`, quindi con l'ordine per indice del
    nome ci sono;
  - nel bus `sbus` le coppie dello stesso `mux` distano 64, quindi lì l'ordine va cambiato.
  Si prova sul FNX-IR come sopra: +1 giorno.
- **B3, impacchettare tutti i registri stretti scambiati**, non solo i contatori: dopo la divisione, i registri da
  meno di 16 bit con lo stesso padrone e gli stessi lettori vanno nella stessa casella. Il passo 4 misura già quante
  parole sono di registri stretti, quindi si sa prima quanto vale: +1 giorno.
- **B4, l'idea della fase 2: l'albero solo nella FPGA dei contatori.** Serve un secondo scambio nello stesso ciclo
  (i selettori arrivano alla FPGA 3 con lo scambio di oggi, il risultato torna con uno scambio in più). Costa circa un
  viaggio intero in più per ciclo, 1,37 µs (MISURATO nella fase 3a). Cambia il compilatore: qui non si fa, serve un
  piano del compilatore e il sì di Mirco.
- Fermarsi è l'ultima opzione. Se nessuna variante alza i margini, si scrive con i numeri e si propone a Mirco la
  strada successiva: 375 MHz, oppure la misura di k sulla f2.48xlarge.

## 6. Cosa non si tocca e dove si scrive

- Si scrive solo in `lab/rtl-fpga/fase3a/a2/`, `lab/rtl-fpga/fase3a/risultati/`, `lab/rtl-fpga/fase3a/conto/`
  (nostri) e `docs/rtl-fpga/fase3a/a2/`.
- Non si cambiano i file del compilatore, del motore, dell'interprete (fasi 1 e 2), del core RTL, di UVM, di N5 né
  della fase 3. Si usano da fuori, come fanno già `fase2/analisi/*.py`.
- Gli strumenti vengono da `installa-rocket.sh` del repo, a versioni fissate, in `/home/claude/strumenti` (fuori dal
  repo). Nessun pacchetto di sistema.
- Se A2 funziona, metterlo nel compilatore vero è un lavoro a parte, del thread che possiede il compilatore. Qui si
  danno la trasformazione provata e i numeri.
- Il FNX-IR impacchettato serve solo alla misura: il confronto con Verilator per nome non lo vede, perché i registri
  nuovi in Verilator non esistono. Nel compilatore vero lo stato per nome si rimette insieme dai bit.

## 7. Cosa si porta a Mirco

- t_x a 8 FPGA e margini, per il 64 core e per lr10, oggi e con A2, con la matrice vera, a k 80 e k 96.
- La matrice 8 × 8 vera, che oggi manca (R4 della fase 3a): esce dalla stessa misura e non costa una corsa a parte.
