# Rilettura del piano RA, versione 2

## Cosa ha verificato / cosa NON ha verificato
- **Letto:** `PIANO.md` versione 2, le revisioni 01 e 02, il foglio §1, il contratto, `abbassa.py`, `calendario.py`, `interprete2.py`, `cone.py`, `confronto_casuale.py`, il guscio di prova di N5 e le sue 25 forme, parti di `genera.py`, `guscio_comune.cpp`, `banco2.py`.
- **Provato (Verilator 5.054, in `/tmp`):** un guscio finto che campiona come dice il piano, contro un chip con i due tipi di registro: 14 forme di ingresso cambiato con `=` sul fronte, 9 anche senza ottimizzazione (le fermate non sono programmate in tutte: lì ho guardato se il campione è vecchio o nuovo); un banco che risponde alle uscite del chip; due PicoRV32 nell'interprete, con 60 guasti messi apposta.
- **NON verificato:** il guscio vero (non esiste ancora); il Rocket piccolo, `async_fifo`, il banco UVM del sommatore, P0/P1; l'accesso per nome e le regole sui reset prima del primo passo, controllati solo ragionando (le 9.000 corse sono del revisore 02, non le ho rifatte).

## Esito: **pulito**. 0 CRITICI, 0 ALTI, 2 MEDI, 2 BASSI
Nessun valore sbagliato in silenzio trovato. Le 12 forme che il foglio vuole ferme restano ferme anche con le quattro differenze dal contratto.

## Rilievi

### 1. MEDIO: si ferma per errore su un banco giusto che risponde alle uscite
Il piano ferma un ingresso che cambia "dopo il campione con lo stesso valore campionato". Succede anche senza nessun `=` sul fronte: l'ingresso cambia per l'uscita nuova, poi il reset dato con `<=` sullo stesso fronte riporta l'uscita a V e l'ingresso torna com'era.

Banco: `assign x = (qa==7) ? 8 : 7;` e `@(posedge clk); rst <= 1;`, con V = 7. Guscio finto, tempo 105:
```
S 105 samp=8
  X 105 x=7  DOPO-DIVERSO
  X 105 x=8  DOPO-uguale     <- qui il piano si ferma
```
MEDIO perché si ferma con un messaggio (sbagliato) e serve un reset a metà prova.
**Correzione:** guardare solo il **primo** cambio dopo il campione. Con `=` sul fronte il primo cambio ha già il valore campionato (visto nelle prime 4 forme); qui no. Aggiungere questo banco alla prova 3.

### 2. MEDIO: il confronto a caso perde i reset sincroni
Il piano: i reset "vengono dalle righe `areset`, non dal nome". Un reset sincrono non ha una riga `areset`, quindi diventa un ingresso a caso al 50%. Oggi è riconosciuto dal nome.

Prova sui due PicoRV32, chip della prova 1 (`resetn` sincrono): **0 righe `areset`** su 284 registri. In 1.500 cicli `a_resetn` resta tolto al massimo **8 cicli di fila**; riconosciuto dal nome, 148. Un errore di traduzione che esce dopo più cicli di lavoro non si vede, ed è il confronto che deve trovare le 10 forme sbagliate di `converti2.py`.

I 60 guasti dicono che servono **tutte e due** le corse: 22 visti con il 50%, 17 con il reset per nome, 1 solo con il secondo.
**Correzione:** reset dalle righe `areset` **più** quelli riconosciuti dal nome, come chiedeva il rilievo 7 della revisione 01, e tenere anche la corsa al 50%.

### 3. BASSO: il controllo di `=` sul fronte non copre un caso chiesto dalla revisione 01
La revisione 01 (rilievo 1) chiedeva di vedere anche "il guscio legge il vecchio e il cambio arriva prima delle `<=`". Il piano guarda solo un cambio dopo il campione con lo **stesso** valore, quindi "si ferma sempre" è troppo largo: `@(posedge clk); #0 x = x + 3;` non si ferma (campione 0, poi x = 3 al tempo 5). In quella forma chip e guscio danno gli stessi valori, e nelle 14 forme non ho mai visto il guscio leggere il vecchio mentre il chip legge il nuovo.
**Correzione:** scriverlo nei limiti e mettere la forma nella prova 4.

### 4. BASSO: manca un aggancio
`uscite_bloccanti` in `genera.py` si ferma su ogni blocco con più di un fronte ("è FNX-IR v2, non G1"), cioè su ogni chip con reset asincrono letto dal Verilog. Il piano elenca solo gli usi di `f.clock`. Si vede alla prima prova.
**Correzione:** aggiungerlo all'elenco, solo per la strada v2.

## I rilievi della versione 1
| Rilievo | Nella versione 2 |
| --- | --- |
| 01-1 e 02-1, `=` sul fronte con un orologio | risolto per le forme che davano valori sbagliati; resta il rilievo 3 qui sopra |
| 01-2, `MULTIDRIVEN` | risolto |
| 01-3 e 02-5, `banco2.py`, maschera P1, sole uscite, rilettura veloce | risolto |
| 01-4, fermata falsa dopo il reset | risolto |
| 01-5, due file `calendario.py` | risolto |
| 01-6, sonde al tempo 0 | risolto; scrivere che gli orologi restano a 0 |
| 01-7, reset dal nome | **in parte**: rilievo 2 qui sopra |
| 01-8 e 02-3, lettura nell'istante del reset | risolto |
| 01-9, differenze dal contratto | risolto, sono elencate |
| 02-2, scrittura fra reset e passo | risolto: V per tutti i registri, copie rilette, valori ricordati tolti |
| 02-4, fermata su `rst_n` 1 poi 0 | tenuta apposta e dichiarata: il foglio vuole ferme quelle forme |

Requisiti del foglio: le 10 prove ci sono tutte; il punto debole è la prova 4, per il rilievo 2.
