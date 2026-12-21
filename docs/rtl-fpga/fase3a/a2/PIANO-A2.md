# A2: meno parole scambiate fra le FPGA per i contatori del 64 core (piano, 21/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO oggi):**
  - il FNX-IR del 64 core rifatto oggi è identico a quello della fase 2 (sha256 `cc58e7341675cf68...`), quindi le
    misure della fase 2 su quel FNX-IR valgono ancora e non si rifanno (`fase2/risultati/a2-contatori-k96.txt`);
  - com'è fatto l'albero dei contatori (`lab/rtl-fpga/fase3a/risultati/a2-albero-64core.txt`, da `a2/albero.py`).
- **Verificato nel codice:** ogni registro scambiato costa `ceil(larghezza / 16)` parole
  (`fase2/compilatore/dividi_fpga.py`, `_parole`): un registro da 1 bit costa una parola intera da 16 bit.
- **NON verificato:** quante parole e quanto VCPL dà A2. Le stime della sezione 3 sono STIMATE e si chiudono con la
  misura della sezione 4.

## 1. Cosa si è trovato (MISURATO)

Su cosa vendiamo e a chi non cambia niente: è un passo del compilatore del simulatore RTL su FPGA (piano v4).

- I contatori `tl2axi4/count` sono 2.242 registri, quasi tutti **da 1 bit**: 2.240 da 1 bit e 2 da 4 bit. Sono 2.048
  del bus `mbus`, che stanno nella FPGA 3, e 194 del bus `sbus`, che stanno nella FPGA 6 (fase 2).
- L'albero che li legge è fatto solo di `mux`: 2.307. I selettori sono 20 e dipendono da 577 registri del bus
  (`system_bus_xbar`, `broadcast`, `buffer` dei 64 tile), cioè da registri che stanno in tutte le FPGA. Il risultato
  dell'albero arriva a 2 `and`, e da lì ai next di registri in tutte le FPGA. In più ci sono 2 `eq` e 2 `ne` con una
  costante, sui due contatori da 4 bit.
- Per questo la divisione fra FPGA copia l'albero in tutte le 8 FPGA, e ogni FPGA riceve tutti i contatori: 2.048
  parole per ogni coppia (3, x), cioè 16 volte più di quanto servirebbe, perché ogni bit viaggia in una parola da 16.

**Cosa cambia rispetto all'idea di A2 della fase 2** (`docs/rtl-fpga/fase2/REGISTRI.md` sez. 4: tenere l'albero
nella FPGA che possiede i contatori). Quell'idea non si può fare senza cambiare lo scambio. I selettori dipendono da
registri di tutte le FPGA, quindi la FPGA 3 dovrebbe prima ricevere i selettori e poi rimandare il risultato: sono
due scambi in ogni ciclo invece di uno. Questo è il piano B più caro (sezione 5).

## 2. A2, variante scelta: impacchettare i contatori da 1 bit

Si trasforma il FNX-IR **prima** della divisione, con un programma nostro, da fuori: nessun file del compilatore,
del motore o dell'interprete cambia.
- Ogni 16 contatori da 1 bit dello stesso bus diventano **un registro da 16 bit**, con valore iniziale e next fatti
  con `concat` dei 16 next.
- Ogni lettura del vecchio contatore diventa un `extract` di un bit del registro nuovo.
- Il circuito fa la stessa cosa, ciclo per ciclo: si cambia solo dove stanno i bit.
- I due contatori da 4 bit restano come sono.

Parole per coppia attese: (3, x) da 2.539-2.545 a 619-625 (2.048 parole di contatori diventano 128); (6, x) da
631-671 a 451-491 (192 bit diventano 12 parole). Totale da 34.865 a circa 20.165 parole (−42 %) (STIMATO, `a2/stima.py`). La divisione fra FPGA si rifà
sul FNX-IR nuovo, quindi le coppie possono cambiare: per questo si misura.

Quello che può andare peggio, e come si vede:
- **più operazioni:** circa 2.240 `extract` in ogni FPGA che tiene una copia dell'albero, e i `concat` dei next nella
  FPGA padrona. Sono circa l'1 % delle circa 200.000 operazioni per FPGA. Si vede nel VCPL misurato, a k 80 e a
  k 96.
- **divisione diversa:** KaHyPar vede pesi diversi e può dividere in un altro modo. Si vede nelle parole per coppia e
  nel VCPL.

## 3. Perché vale la pena (STIMATO, da misurare)

Oggi i contatori sono il 45 % delle parole scambiate e l'80-81 % di ogni coppia della FPGA 3, che è lo scrittore più
carico (fase 2). Con A2 la FPGA 3, oggi lo scrittore più carico, scende da 35,6 KB a 8,7 KB per ciclo (a blocchi da 64 B per
coppia: da 35.840 a 8.960 B), con la divisione di oggi (STIMATO, `a2/stima.py`). La misura dà anche la **matrice 8 × 8 vera** delle parole per coppia, con e senza A2, che oggi manca
(rischio R4 della fase 3a). Così il conto a 8 FPGA della fase 3a si rifà con i byte veri invece che con il caso
massimo possibile, per il 64 core e per lr10.

## 4. Lavori, in ordine, con la stima (senior, lavoro per lavoro)

| # | Lavoro | Stima | Perché |
| --- | --- | --- | --- |
| 1 | `a2/albero.py`: com'è fatto l'albero | fatto, 0,5 h | misura, sez. 1 |
| 2 | `a2/impacchetta.py`: FNX-IR → FNX-IR con i contatori da 1 bit a 16 per registro, scritto con il modello `fnx.py` della fase 1 usato da fuori | 3 h | circa 150 righe: raggruppa, riscrive le letture, rifà init e next, controlla larghezze e ordine topologico |
| 3 | `a2/uguali.py`: prova che i due FNX-IR fanno la stessa cosa. Interprete della fase 1 da fuori, stato a caso (con un seme), ingressi a caso, 20 cicli, confronto di tutti i registri (i contatori letti dai bit) e di tutte le uscite a ogni ciclo; 3 semi. Più un caso piccolo fatto a mano (un FNX-IR con 3 contatori finti) e un mutante (un bit spostato) che deve far fallire la prova | 4 h | lo stato a caso fa cambiare i contatori subito, senza aspettare che il programma di prova usi il bus. L'interprete sul 64 core è lento (circa 1-2 cicli al secondo, fase 1): 20 cicli per 3 semi stanno in circa 1 h |
| 4 | Misura: lo stesso giro della fase 2 (`fase2/analisi/albero_contatori.py` e `misura_fra_fpga.py`, usati come sono) sul FNX-IR impacchettato, a k 80 e k 96; più un programma nostro (`a2/matrice.py`) che, come `albero_contatori.py`, avvolge da fuori `compila_fpga.unisci` e stampa la matrice 8 × 8 delle parole, sul FNX-IR di prima e su quello nuovo | 5 h di lavoro, circa 4 h di macchina | la fase 2 misura circa 40 min per la divisione e 20 min per compilare, per corsa (MISURATO, `FRA-FPGA.md`, `a2-contatori-k96.txt`); 4 corse (prima e dopo, k 80 e k 96) |
| 5 | Conto: `fase3a/conto/otto.py` e `otto.awk` leggono la matrice vera (opzione nuova, il conto di oggi resta com'è); t_x, margini e lr10 rifatti | 3 h | i due modi devono dare gli stessi numeri e `prova_otto.sh` ha i casi nuovi |
| 6 | `RISULTATI-A2.md` e revisioni (gstack `review` completo + revisore esterno, fino a "pulito") | 8 h | 2-3 giri, come per la fase 3a |

Totale: circa 23 h di lavoro, cioè circa 3 giorni con le revisioni, 0 € (questa macchina: 4 core, 15 GB; picco di
memoria della fase 2 circa 6 GB). La fase 2 dava "+1-2 g" per A2 (`REGISTRI.md` sez. 4), ma senza la prova di
uguaglianza e senza la matrice.

## 5. Piano B, dal meno caro

- **B1, se il VCPL sale troppo** (margine verso l'obiettivo più basso di prima nonostante le parole in meno): si
  cambiano i primi 4 livelli dell'albero. Invece di 15 `mux` per scegliere 1 bit fra 16, si usano uno spostamento e un
  `extract` (`shru` + `extract`), dove i selettori sono bit dell'indice. Si prova sul FNX-IR, come sopra: +1 giorno.
- **B2, se la divisione diventa peggiore** (per esempio una coppia diversa più carica di prima): si fissano i
  padroni dei registri impacchettati dove stavano (opzione `fissa` di `dividi_fpga`, usata da fuori) e si rifà:
  +0,5 giorni.
- **B3, impacchettare tutti i registri stretti scambiati**, non solo i contatori: dopo la divisione, i registri
  da meno di 16 bit con lo stesso padrone e gli stessi lettori si mettono nella stessa parola. Serve per sapere quanto
  si guadagna in tutto; +1 giorno. Si misura comunque quante parole sono di registri stretti (dal passo 4).
- **B4, l'idea della fase 2: l'albero solo nella FPGA dei contatori**, con due scambi per ciclo: i selettori vanno
  alla FPGA 3, il risultato torna indietro. Cambia lo scambio e il compilatore: non si fa in questo lavoro. Serve un
  piano del compilatore e il sì di Mirco. Costo stimato: due viaggi interi in più per ciclo, circa 2 × 1,37 µs
  (MISURATO nella fase 3a), da mettere contro le parole tolte.
- Fermarsi è l'ultima opzione: se nessuna variante abbassa t_x, si scrive con i numeri e si propone a Mirco la
  strada successiva (375 MHz, o la misura di k sulla f2.48xlarge).

## 6. Cosa non si tocca e dove si scrive

- Si scrive solo in `lab/rtl-fpga/fase3a/a2/`, `lab/rtl-fpga/fase3a/risultati/` e `docs/rtl-fpga/fase3a/a2/`. Il
  conto della fase 3a (`lab/rtl-fpga/fase3a/conto/`) è nostro.
- Non si cambiano i file del compilatore, del motore, dell'interprete (fase 1 e 2), del core RTL, di UVM, di N5 né
  della fase 3. Si usano da fuori, come fanno già `fase2/analisi/*.py`.
- Strumenti: `installa-rocket.sh` del repo, versioni fissate, in `/home/claude/strumenti` (fuori dal repo). Nessun
  pacchetto di sistema.
- Se A2 funziona, metterlo nel compilatore vero è un lavoro a parte, del thread che possiede il compilatore. Qui si
  danno la trasformazione provata e i numeri.

## 7. Cosa decide il risultato

- **A2 tiene** se, a k 80 e a k 96, le parole scambiate scendono e il VCPL non sale più dell'1 % (STIMATO dalle
  operazioni in più), e il t_x a 8 FPGA rifatto con la matrice vera scende.
- Il numero che si porta a Mirco: t_x a 8 FPGA e margini per il 64 core e per lr10, prima e dopo A2, con la matrice
  vera.
