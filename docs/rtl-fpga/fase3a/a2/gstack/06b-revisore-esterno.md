# A2, giro 6: revisore esterno (21/12/2026)

Revisore indipendente (un'altra istanza di Claude). Ho ricevuto solo i file e le domande. Non ho letto gli altri file
di `gstack/` né le cartelle `/tmp` degli altri revisori. Temporanei in `/tmp/a2-est6/`. Nessun file del repo cambiato
tranne questo.

Da rivedere: `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` (sez. 3 e passo 3 della sez. 4), `lab/rtl-fpga/fase3a/a2/verdetto.py`,
`lab/rtl-fpga/fase3a/a2/prova_verdetto.sh`.

**Esito: PULITO** (0 CRITICO, 0 ALTO; 2 MEDIO, 3 BASSO).

## Confermati (provati)

1. **La prova passa.** `bash lab/rtl-fpga/fase3a/a2/prova_verdetto.sh` → `PROVA VERDETTO: OK`, codice di uscita 0, 26 s.
2. **Un solo esito per ogni ingresso.** Lo stesso ingresso con `PYTHONHASHSEED=1` e `=999` dà la stessa uscita (md5
   `dfda15d0...` tutte e due le volte). C'è una sola riga `VERDETTO`. Un ingresso incompleto esce con 2
   (`INGRESSO SBAGLIATO`). La simulazione "per caso" ha un seme fisso e non entra nel verdetto.
3. **Il programma fa la regola che dichiara.** Ho riscritto la regola da capo, partendo dal testo della sez. 3
   (`/tmp/a2-est6/mio.py`), e l'ho confrontata con `verdetto.py` su 1.500 ingressi plausibili a caso
   (`/tmp/a2-est6/confronta.py`). Gli ingressi avevano VCPL vicino a 6.084 / 5.135, rumore del ±4 %, divisione (b)
   da −3 % a +12 %, t_x pesante di oggi 10.822,5 ns e di A2 7.000-11.000 ns. Ho confrontato la divisione scelta per
   oggi, passa / non passa con la divisione nominata per ogni k, e il verdetto: **0 differenze** (437 "A2 tiene",
   1.063 "piano B").
4. **Il margine è quello di `otto.py`.** `otto.py` r. 187 fa `f * (periodo - t/1000) / vcpl`, e `verdetto.py` r. 87
   fa lo stesso conto a 250 MHz (ciclo = 1e6 / 27.810 = 35,958 µs, t_x da ns a µs a r. 152). Il clock moltiplica
   tutti i margini, quindi non cambia nessun confronto (vero per il margine).
5. **La probabilità di passare per caso è circa il 5 %, come scritto.** Sull'ingresso del caso 4 della prova,
   con 100.000 simulazioni: 5,2 % a k 80 e a k 96. Su un altro ingresso: 5,1 %.
6. **Sono giusti i fatti del 64 core che il piano usa per il passo 3** (`/tmp/a2/c64/rocket.fnx`, lo sha del piano):
   - un solo ingresso, `in %0 reset 1`; una sola uscita, `io_vivo`;
   - 78.173 registri, di cui 964 `interno`, e **tutti** con valore iniziale 0 (0 registri con valore iniziale diverso
     da 0);
   - contatori: `mbus` 2.048 da 1 bit, `sbus` 192 da 1 bit più `count_64` e `count_65` da 4 bit. Gli indici vanno da
     0 a 2.047 e da 0 a 193, senza buchi; il primo si chiama `count`.
7. **`stato()` salta i registri `interno`, `Interprete.R` li ha tutti** (`interprete.py` r. 30 e 69-74), come dice
   il piano.
8. **Velocità del modo `tabella` (MISURATO):** 0,74 s per ciclo (1,34 cicli al secondo), memoria massima 1,21 GB.
   Il piano dice circa 1,5 cicli al secondo e 1,2 GB. Gli 800 cicli vengono quindi circa 10 min invece di 9: va
   bene.
9. **I contatori di un bus non uniscono vertici nuovi.** Il next di ogni contatore da 1 bit legge già le stesse
   memorie (132 per `mbus`, 197 per `sbus`: `/tmp/a2-est6/coni.py`). Quindi in `dividi_fpga.py` (r. 98-110, vertici
   uniti per memoria letta) i contatori di un bus sono già nello stesso vertice. Impacchettarli non unisce vertici
   nuovi, e questo va d'accordo con "i 16 hanno sempre lo stesso padrone".
10. **Le righe citate del compilatore sono giuste.** Caselle in `compila_fpga.py` r. 236-241, `coppie` r. 279-288.
    `vcpl_prima` è in `sposta.py` r. 134, e `sposta_piu_lente` sposta per prima la FPGA più lenta, quindi il VCPL
    della macchina prima dello spostamento si ricava. `python3 -I stima.py` dà i numeri della sez. 2 (34.865 → 20.165,
    da 35.840 a 8.960 B).
11. **Il controllo con gli stati scelti apposta prende uno scambio di due bit nel `concat`.** Al seme s con
    s mod 16 = i, il contatore i vale 1 e il j vale 0. Dopo un ciclo il bit i del registro nuovo vale
    `count_j + inc_j`, mentre il vecchio vale `count_i + inc_i`. I due sono diversi quando `inc_i = inc_j`, cioè
    quasi sempre (a reset 0 il next è un `add`).

## Rilievi

### MEDIO 1: la prova del verdetto lascia passare 12 mutanti che cambiano l'esito su ingressi plausibili

Prova: `/tmp/a2-est6/muta.py`. Ho fatto 35 mutanti di `verdetto.py`; su ognuno ho lanciato `prova_verdetto.sh`. La
prova li ha presi tutti tranne 15. Poi `/tmp/a2-est6/cerca.py` ha cercato, per ognuno dei 15, un ingresso plausibile
che cambia l'uscita.

- **12 mutanti sfuggono e cambiano l'esito** (gli ingressi sono salvati in `/tmp/a2-est6/in_<nome>.txt`):
  - `meglio_vs_min`: "meglio" se il minimo di A2 supera il **minimo** di oggi. k 96: da "non passa" a "passa".
  - `campo_media`: i campi diventano la sola mediana, cioè **la regola del rumore sparisce**. Il verdetto va da
    "A2 tiene" a "piano B".
  - `campo_2di3`: il campo va dal più basso al secondo. Da "A2 tiene" a "piano B".
  - `peggio_vs_max`: "peggio" contro il massimo di oggi. Da "A2 tiene" a "piano B".
  - `solo_k80`: il verdetto guarda solo k 80. Da "piano B" a "A2 tiene" (nella prova manca il caso "k 80 passa,
    k 96 no").
  - `unita_ciclo`: ciclo × 1,2. Da "A2 tiene" a "piano B". Nessun caso controlla un margine stampato, quindi
    l'obiettivo e le unità non sono provati.
  - `oggi_b_no_a0`: oggi (b) senza a0, cioè **il punto 2 corretto nel giro 5**. Cambia la divisione scelta per oggi.
    Il caso 3 (c05b), che secondo il commento "si legge in un solo modo", dà lo stesso esito con e senza a0. L'ho
    rifatto a mano: (b) senza a0 ha il massimo pesante ancora 1,093 e il minimo leggero 1,328, contro 1,300 con a0,
    e A2 (a) leggero ha il massimo a 1,293, quindi è "peggio" in tutti e due i modi.
  - `scegli_max_first`, `scegli_leggero`, `scegli_media`, `scegli_tie2_rev`: il punto 4 scritto in un altro modo.
    Cambia la divisione scelta per oggi.
  - `both_a`: quando passano tutte e due, si nomina sempre (a). Da "(b)" a "(a)".
- **3 mutanti sfuggono ma con ingressi continui non cambiano niente:** `meglio_ge` (>=), `peggio_le` (<=),
  `scegli_tie_b`. Il docstring dice "uguale anche se si toccano", ma nessun caso lo prova.

Oggi il programma è giusto (confermato 3). Però la frase del piano (r. 105-106) "provato da `prova_verdetto.sh`" non
copre il cuore della regola: un cambio futuro al confronto dei campi, al punto 2 o al punto 4 passerebbe la prova.
**Proposta:** un caso per mutante, con l'esito fatto a mano. Per esempio: campi che si sovrappongono (A2 min fra oggi
min e oggi max), un caso dove a0 decide la scelta di (b), un caso dove a0 è il minimo di (b), "k 96 non passa", un
caso con un margine stampato controllato a 5 cifre, e un caso con due campi che si toccano.

### MEDIO 2: passo 3, controlli dichiarati senza un mutante che li faccia scattare

Prova: piano r. 156-159 e r. 165-166. Il controllo nodo per nodo dichiara di controllare anche i next degli altri
registri, le scritture di memoria nel loro ordine, le uscite, gli interi delle operazioni e il valore iniziale di
ogni registro nuovo. I mutanti elencati sono solo due (bit scambiati nel `concat`, `extract` sul bit sbagliato in una
foglia).

Il piano stesso dice (r. 158-159) che la simulazione con lo stato a caso non legge mai il valore iniziale. Quindi un
errore nel valore iniziale del registro nuovo lo può prendere solo il controllo nodo per nodo, e nessun mutante prova
che quel controllo funziona.

È lo stesso difetto del MEDIO 1: la prova di `verdetto.py` dichiarava i controesempi, eppure 12 mutanti seri passano.

**Proposta:** aggiungere almeno questi mutanti:
- un bit del valore iniziale del registro nuovo a 1 (sul caso fatto a mano, perché nel 64 core sono tutti 0);
- due `memw` della stessa memoria scambiate;
- un intero di `extract` cambiato in un nodo che non è dei contatori;
- il next di un registro qualsiasi collegato a un nodo vicino.

### BASSO 1: `verdetto.py` accetta `nan` e `inf`

Prova: `/tmp/a2-est6/nan.txt`, il caso 1 della prova con VCPL `nan` in A2 (a) a1. Uscita: A2 (a) pesante
1,2552-1,2638, cioè il campo di **2** compilazioni (5.135 e 5.170), poi `VERDETTO: A2 tiene`, codice di uscita 0.

Il motivo: `min` e `max` di Python saltano il `nan` quando non è il primo. Questo va contro il punto 2 ("esattamente
3"). Con `inf` (`/tmp/a2-est6/inf.txt`) il margine diventa 0 e l'esito è ancora "A2 tiene" con uscita 0.

Il controllo di r. 70 non li prende: `nan <= 0` è falso. `otto.py` non dovrebbe stampare `nan`, quindi il rischio è
basso. **Proposta:** `math.isfinite` su tutti e tre i numeri; anche t_x ≥ 0.

### BASSO 2: il testo dice "conta il tempo per ciclo", ma la regola usa il margine, e i due non danno sempre lo stesso ordine

Prova: piano r. 93 ("Conta il tempo per ciclo, cioè il VCPL al clock più t_x") contro r. 96 e `verdetto.py` r. 87.

Il conto, a 250 MHz:
- oggi: VCPL 5.135 e t_x 10,8225 µs, quindi tempo 31,36 µs e margine 1,2237;
- A2 (b): VCPL 5.900 e t_x 7,5097 µs, quindi tempo 31,11 µs (meglio dello 0,8 %) e margine 1,2054 (peggio
  dell'1,5 %).

I due giudizi sono opposti per ogni VCPL di A2 fra 5.812 e 5.963. È proprio il campo dei prototipi con la divisione
rifatta (5.838-5.965, senza spostamento).

Sull'esito pesa poco: la differenza sta dentro il rumore, e il verdetto passa già con la divisione (a). Il margine
è più severo con A2 quando il margine è sopra 1, perché chiede `|Δt_x| ≥ M × ΔT` invece di `ΔT`. **Proposta:**
scrivere nel piano che si decide con il margine, e perché (l'obiettivo di lr10), e togliere "conta il tempo per
ciclo", oppure stampare anche il tempo per ciclo.

### BASSO 3: passo 3, il valore iniziale dei registri che non cambiano e la forma delle memorie non sono nel controllo nodo per nodo

Prova: piano r. 156-159. L'elenco controlla il valore iniziale solo dei registri **nuovi**. Non controlla quello
degli altri registri, né larghezza e profondità delle memorie (`fnx.py` r. 82: una `memr` fuori profondità legge 0,
`interprete.py` r. 85).

La simulazione con lo stato a caso non vede il valore iniziale. Nel 64 core il danno oggi è nullo (confermato 6:
tutti i 78.173 registri partono da 0). Ma la trasformazione si dà al thread del compilatore (sez. 6, r. 228-229) e
deve valere per un chip nuovo. **Proposta:** confrontare per nome tutte le dichiarazioni `reg` e `mem` che non sono
contatori (larghezza, valore iniziale, `interno`, profondità).

## Aperti (non provati, da chiarire)

- **Come è scritto il controllo nodo per nodo.** "Ogni nodo vecchio ha nel nuovo un nodo con…" (r. 153) è un
  controllo di esistenza. Basta solo se il controllo parte dalle cose che si vedono (next, `memw`, uscite) e segue
  all'indietro una corrispondenza unica, nodo per nodo. Se invece cerca "un nodo uguale da qualche parte", un FNX-IR
  con una copia giusta ma morta e un nodo sbagliato ma usato passerebbe. Non l'ho provato perché `uguali.py` non
  esiste ancora. Conviene scriverlo come mappa nodo vecchio → nodo nuovo, con un mutante "copia morta".
- **a0 = oggi (b) con il seme 1.** Il codice va in quella direzione: `dividi_fpga` ha `seme=1` di default, e tutti e
  due i percorsi finiscono in `dividi_fpga(..., fissa=d.blocco_pozzo)` (`compila_fpga.py` r. 229). Non l'ho misurato,
  perché ci vuole una compilazione lunga. Il piano conta 22 corse invece di 24 su questa uguaglianza: conviene
  controllarla una volta (stesse `coppie` e stesso VCPL).
- **Formule di t_x nel caso leggero e in quello pesante.** In `otto.py` il caso leggero ha anche K = 1,0, ΔS = 0 e
  1 L_r, e il pesante K = 1,5, ΔS = 404 ns e 2 L_r. Né il piano (passo 5) né il docstring di `verdetto.py` dicono se
  TX_LEGGERO e TX_PESANTE sono `lo` e `hi` di `otto.py` con la matrice vera. Con K = 1,5 il calo di t_x dovuto ad A2
  pesa 1,5 volte di più. Va scritto.
- Nessun passo della tabella produce il file d'ingresso di `verdetto.py` (11 righe per k) dalle uscite di
  `misura.py` e `otto.py`. In più il passo 5 dice che `otto.py` "rifà i campi del rumore": così la regola avrebbe
  due codici. Conviene che `otto.py` scriva solo le righe e che i campi li faccia `verdetto.py`.

## Risposte alle domande

- **Un solo esito per ogni ingresso?** Sì (confermato 2), tranne `nan` e `inf`, che passano senza errore (BASSO 1).
- **Fa la regola che dichiara?** Sì: 0 differenze su 1.500 ingressi contro una riscrittura indipendente
  (confermato 3).
- **La regola è giusta per decidere se A2 aiuta?** Sì, con numeri plausibili. A k 96 il margine pesante di oggi è
  1,22; A2 con t_x 7,51 µs e VCPL +3 % arriva a 1,34; il rumore del ±2,5 % dà campi che non si toccano, quindi
  "meglio". La regola è prudente: dice "passa" solo se il campo di A2 sta tutto sopra quello di oggi (per caso circa
  il 5 %). L'unico punto debole è la differenza fra margine e tempo per ciclo (BASSO 2).
- **La prova del programma prende gli errori?** In parte. Prende 20 mutanti su 35, ma 12 di quelli che sfuggono
  cambiano l'esito (MEDIO 1).
- **Il passo 3 prende gli errori che dice?** Per i due mutanti dichiarati sì (confermato 11 e controllo nodo per
  nodo). Gli altri controlli dichiarati non hanno un mutante (MEDIO 2), e mancano le dichiarazioni dei registri
  che non cambiano e delle memorie (BASSO 3).
- **Cosa manca di serio?** Niente di CRITICO o ALTO. Mancano i casi di prova del MEDIO 1 e i mutanti del MEDIO 2.
