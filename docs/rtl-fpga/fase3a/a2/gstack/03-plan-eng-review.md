# plan-eng-review di `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` v3 (revisore, giro 3, 21/12/2026)

Bersaglio fisso: il piano `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` v3 (commit `4db359b4`, HEAD `4db359b4`, ramo
`claude/agenti`, sha256 del file `480d6a0407bad580...`), con i dati e il codice che cita. Revisore: un'istanza di Claude
lanciata dalla sessione principale, con i file e le domande. Ho letto i rapporti dei giri 1 e 2 (`01*`, `02*`), perché il
compito chiede di controllare che i loro rilievi siano chiusi.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO da me, su questa macchina, programmi in `/tmp/a2-rev3/`):**
  - impronta del FNX-IR: `sha256sum /tmp/a2/c64/rocket.fnx` → `cc58e7341675cf68`, come dice il piano (r. 6);
  - nomi dei contatori (`grep` sul FNX-IR, `/tmp/a2-rev3/cont.txt`): il primo di ogni bus si chiama `.../tl2axi4/count`,
    `count_0` non esiste (0 righe); nel bus `mbus` gli indici da 1 bit sono 0 … 2047 senza buchi; nel bus `sbus` gli
    indici da 1 bit sono 0 … 63 e 66 … 193 (192 contatori), perché `count_64` e `count_65` sono da 4 bit; in tutti e due
    i bus l'ordine degli id è uguale all'ordine degli indici, nessuno è `interno`;
  - **la misura del rumore nella divisione fissata (sez. 3, (a)) si fa come scritta**: un FNX-IR di oggi con i 78.173
    registri dichiarati in ordine mescolato (seme 7) si legge con `fnx.leggi_testo`, dopo `catene_mux` ha le stesse
    1.457 `memr`, l'abbinamento dei 1.457 registri `anticipa/<id>` per ordine delle `memr` copre tutti i pozzi (0 senza
    FPGA), e `dividi_fpga(fissa=...)` dà la stessa divisione: km1 113.542, uguale a quello della divisione di oggi
    (`/tmp/a2-rev1/stessa-prima.txt`). 178 s, picco 3,7 GB (`/tmp/a2-rev3/mescola.py`, `mescola.log`);
  - margini con la matrice vera, rifatti con il programma del revisore del giro 2 (`/tmp/a2-est2/margini.py`, sui suoi
    `.pkl`): oggi 1,403 / 1,169 (leggero / pesante, VCPL 5.376), oggi con spostamento 1,469 / 1,224 (VCPL 5.135), A2 (a)
    1,523 / 1,338 (VCPL 5.314) e 1,600 / 1,406 (VCPL 5.058), a 250 MHz.
- **Verificato nel codice:** `compila_fpga.py` (divisione r. 210-229, `sposta_piu_lente` r. 155-180 e 276, `coppie`
  r. 279-282), `sposta.py` (`vcpl_prima` r. 131-134), `compila.py` (`compila_k`, `compila_spostando`), `dividi_fpga.py`
  (`chiave` r. 53-55, `fissa` r. 184-191, nessun `k` fra i parametri r. 58), `fnx.py` (ordine topologico controllato in
  `op`), `albero_contatori.py` (r. 31 e 103), `otto.py` (r. 175-224), `prova_otto.sh` (caso a mano r. 57-58), i tempi
  delle corse con spostamento della fase 2 (`fase2/risultati/t8-64core-k96-sposta.txt`, `t8-64core-k80-sposta.txt`).
- **NON verificato:** nessuna compilazione rifatta da me (un altro processo pesante girava sulla macchina; non serviva
  per i rilievi); se mescolare l'ordine dei registri cambia davvero il VCPL di "oggi" (lo dirà il passo 4); k 80 con
  A2; quanti contatori stretti ha lr10 (non ha FNX-IR).

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 1, BASSO 4.**

- I rilievi dei giri 1 e 2 sono chiusi nel testo, compreso l'ALTO di `02b` (rumore nella divisione fissata): la misura
  nuova si può fare come scritta (sonda sopra). La tabella è sotto.
- Le tre affermazioni nuove sono vere nel codice e nel FNX-IR: spostamento senza corsa a parte (`vcpl_prima`, e la
  matrice non cambia con lo spostamento), divisione di KaHyPar riusabile fra k, `count` come indice 0.
- Il MEDIO: la regola di verdetto ha ancora tre cose non scritte (con o senza spostamento; cosa vuol dire "la
  migliore" fra (a) e (b); se lr10 entra in "nessun caso leggero"). Con i numeri già misurati, la scelta sullo
  spostamento cambia l'esito di un caso.

## Come ho seguito la skill

- Strumento Skill `gstack` (router) → `plan-eng-review`: `~/.claude/skills/gstack/plan-eng-review/SKILL.md`,
  preambolo `e9d45b034bd7` (`sections/preamble.md`) e `sections/review-sections.md` (1.788 righe) letti per intero.
- Porta di scelta del bersaglio: saltata, perché il bersaglio è dato con il percorso (eccezione 2 della skill).
- Avvio: `gstack-skill-start` eseguito (`SESSION_ID 408-1797880446-9199e3ee`). Le due istruzioni una tantum
  (aggiornamento di gstack 1.111.7.0 → 1.113.1.0, domanda sulla telemetria) non le ho eseguite: chiedono una risposta
  dell'utente o cambiano la macchina. **Deciso da Claude, da rivedere:** nessun aggiornamento, telemetria lasciata `off`.
- Contesto del cervello: "brain unreachable", nessun digest. Ricerca web: non serviva (nessun modello nuovo di
  architettura o di concorrenza: è una trasformazione di un grafo nostro e una regola di misura).
- Design doc e piano CEO: nessuno trovato. Offerta di `/office-hours`: **deciso da Claude, da rivedere:** B (revisione
  normale), perché il compito è questa revisione.
- Apprendimenti: 3 letti. Applicato: **"Prior learning applied: prova-otto-p99-uguale-p50 (confidence 8/10, from
  2026-12-21)"**: un caso a mano che usa gli stessi numeri del caso normale non scopre un mutante (vedi BASSO 3).
  `cross_project_learnings` non impostato: **deciso da Claude, da rivedere:** lasciato com'è (impostazione della
  macchina che non ho creato io).
- Storia: `git log` sui file nominati: `385b863c`, `ff6004ea`, `4db359b4` per A2; nessun `revert`; ultimo commit sul
  compilatore `9407c5bf` (riparto dei registri, prima di A2). Niente `git fetch` (revisione solo in lettura): righe di
  realtà sui riferimenti locali.
- Passo 0 (con le righe di realtà), sezioni 1-4, voce esterna, decisioni finali e uscite richieste: sotto, in quest'ordine.
- Domande della skill (AskUserQuestion): nessuna inviata; ogni scelta prende la raccomandazione ed è segnata "deciso da
  Claude, da rivedere" nel registro delle decisioni. Nessuna rientra nei casi 1-5 di `CLAUDE.md` (sono correzioni di
  testo del piano, gratis e reversibili).
- Voce esterna della skill: **non disponibile** (Codex non è installato; il ripiego della skill vuole lo strumento
  Agent con il tipo `Plan`, che questo sottoagente non ha). La skill vieta di sostituirlo con un altro fornitore. La
  regola di `CLAUDE.md` (un'altra istanza di Claude come revisore esterno) la applica la sessione principale, che lancia
  il revisore esterno a parte: questo rapporto non lo sostituisce.
- Scritture: solo questo file nel repo, più i programmi in `/tmp/a2-rev3/`. Non salvati, perché il compito vieta altri
  file: il Test Plan, il JSONL dei lavori, il registro della revisione di gstack, gli apprendimenti e la telemetria di
  fine. Sono scritti qui dentro come "non salvato", con il comando per registrarli in fondo (esito **Report-back** della
  skill).

## Copia del piano rivisto (immutata, come la vuole la skill)

Piano v3, commit `4db359b4`, sha256 `480d6a0407bad580...`, dentro un blocco perché i suoi titoli non si mescolino con quelli del rapporto.

````markdown
# A2: meno parole scambiate fra le FPGA per i contatori del 64 core (piano v3, 21/12/2026)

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
  divisione di prima le parole scendono da 34.865 a 20.165, cioè esattamente la stima. Il VCPL a k 96 con la stessa
  divisione è venuto 5.058 in un prototipo e 5.314 in un altro, contro 5.376 di oggi (senza spostamento). Con la
  divisione rifatta da capo le parole sono 20.220-20.252 e il VCPL 5.838-5.965 (`gstack/01*.md`, `gstack/02b*.md`).
- **Rumore del compilatore (MISURATO dal revisore del giro 2):** due FNX-IR che fanno la stessa cosa, con la stessa
  divisione e le stesse parole, danno VCPL 5.058 e 5.314 (+4,8 %; una FPGA si sposta del 35 %). Spostare tutti gli id
  di 1 non cambia niente, quindi il compilatore non va a caso: dipende da nomi o posizioni dei registri nuovi. Per
  questo il passo 4 misura il rumore anche nella divisione fissata (sez. 3).
- **Matrice vera di oggi (MISURATA dal revisore del giro 2):** il lettore più carico riceve 9.792 B per ciclo, non i
  35.840 B del caso massimo usato nella fase 3a.
- **NON verificato:** k 80; quanto vale il rumore; t_x e margini con la matrice vera (passi 4-5); che lr10 abbia
  la stessa parte di contatori stretti del 64 core (sez. 3).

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
- **Gruppi:** i contatori da 1 bit dello stesso bus, in ordine di indice nel nome, a 16 per volta. Il primo
  contatore si chiama `count` (senza numero) e vale come indice 0, poi `count_1`, `count_2`, ...; il programma si
  ferma se un indice manca o è doppio. Un gruppo si fa solo con contatori dello stesso padrone nella divisione di
  oggi (nel 64 core succede sempre: controllato dal revisore del giro 2), e il registro nuovo va in quella FPGA nella
  divisione fissata. Nel 64 core i gruppi sono tutti pieni: 2.048 = 128 × 16 e 192 = 12 × 16. Il programma accetta anche un
  gruppo finale più corto, che diventa un registro più stretto.
- **Registro nuovo:** si chiama `<prefisso>/tl2axi4/count_pacco_<n>` e il bit j è il contatore numero 16 n + j. Il nome
  contiene `tl2axi4/count`, quindi `albero_contatori.py` lo conta ancora tra i contatori.
- **Valore iniziale e next:** valore iniziale = i 16 valori iniziali al loro bit; next = `concat` dei 16 next, con il
  bit 15 per primo.
- **Letture:** ogni lettura del vecchio contatore diventa `extract` del suo bit.
- **Controlli che fermano il programma:** nessun contatore da impacchettare è `interno` o è usato come next diretto,
  uscita o scrittura di memoria; ordine topologico rispettato (i `concat` dei next vanno dopo tutti i next). Ognuno di
  questi controlli ha un caso di prova che lo fa scattare (passo 3).
- Si impacchettano solo i contatori da 1 bit: i due da 4 bit (`count_64`, `count_65` del bus `sbus`) restano come
  sono, senza errore.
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
- **Rumore:** per ogni caso, il campo fra il più basso e il più alto di 3 compilazioni dello stesso circuito:
  - divisione fissata (a): 3 FNX-IR uguali con i registri in ordine diverso (oggi: ordine di oggi e due ordini
    mescolati con un seme; A2: lo stesso, più il nome dei registri nuovi cambiato), perché il revisore del giro 2 ha
    visto che lì il VCPL dipende da nomi e posizioni;
  - divisione rifatta (b): 3 semi di KaHyPar, sia oggi sia con A2.
- **Un caso** (k, chip, divisione, con o senza spostamento) dice "A2 meglio" se il campo di A2 sta tutto sopra quello
  di oggi, "peggio" se sta tutto sotto, "uguale" se i campi si toccano. Il clock non cambia il verdetto (revisore del
  giro 2), quindi si guarda 250 MHz e si stampa anche 375.
- **Verdetto:** A2 tiene se, nella divisione che il compilatore userà (la migliore fra (a) e (b) per quel k), il caso
  pesante del 64 core è "meglio" a k 80 e a k 96, e nessun caso leggero è "peggio". Altrimenti si va al piano B.
- **lr10 con A2 non è una misura:** il t_x di lr10 viene dai byte del 64 core per 3,32 (R5). Con A2 si dà quindi un
  intervallo: da "A2 non toglie niente in lr10" (byte di lr10 di oggi) a "A2 toglie la stessa parte del 64 core".
  Quanto vale davvero si sa solo con il FNX-IR di lr10, che oggi non c'è.

## 4. Lavori, in ordine, con la stima (senior, lavoro per lavoro)

| # | Lavoro | Stima | Perché |
| --- | --- | --- | --- |
| 1 | `a2/albero.py`: com'è fatto l'albero | fatto, 0,5 h | misura, sez. 1 |
| 2 | `a2/impacchetta.py` (sez. 2), con i suoi controlli | 3 h | circa 150 righe; un prototipo dei revisori esiste, ma si riscrive nel repo, con nomi e ordine dei bit fissati |
| 3 | `a2/uguali.py`: la prova che i due FNX-IR fanno la stessa cosa | 4 h | vedi sotto |
| 4 | Misura | 4 h di lavoro, circa 2-3 h di macchina | vedi sotto |
| 5 | Conto: `fase3a/conto/otto.py` e `otto.awk` leggono la matrice vera e il VCPL misurato (due opzioni nuove; senza, il conto di oggi resta com'è e il VCPL viene da `fase2/numeri/dati.txt`, che non si cambia) e rifanno t_x, margini, campi del rumore e lr10 | 4 h | i due modi devono dare gli stessi numeri; `prova_otto.sh` ha un caso a mano con una matrice piccola |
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
- **Stati scelti apposta:** al seme s, in ogni registro nuovo, il contatore al posto s mod 16 vale 1 e gli altri 0:
  con 20 semi ogni posto è provato almeno una volta, così uno spostamento di un bit si vede sempre.
- **Mutanti che devono far fallire la prova:** due bit scambiati nel `concat`; un `extract` sul bit sbagliato.
- **Caso fatto a mano:** un FNX-IR piccolo con 17 contatori finti da 1 bit (il primo si chiama `count`) e uno da
  4 bit, cioè un gruppo pieno, uno da 1 bit e uno lasciato com'è.
- **Casi che devono fermare `impacchetta.py`:** un contatore `interno`, uno usato come uscita, uno come next diretto,
  uno come scrittura di memoria, un indice mancante.

**Passo 4, la misura:**
- **Programma:** `a2/misura.py`, che avvolge da fuori `compila_fpga` come fa `fase2/analisi/albero_contatori.py` e
  stampa `info['coppie']` (la matrice 8 × 8, che il compilatore calcola già), il VCPL di ogni FPGA, le parole dei
  contatori, le parole dei registri da meno di 16 bit (per B3) e il tempo.
- **Due divisioni, sempre:**
  - (a) la divisione di prima, fissata: `dividi_fpga(fissa=...)` vuole la FPGA di **tutti** i pozzi. Si prende la
    divisione di oggi intera e i registri che cambiano nome (`anticipa/<id>`, dopo `catene_mux`) si abbinano per
    l'ordine delle loro `memr`, come ha fatto il revisore. Così si vede l'effetto di A2 da solo;
  - (b) la divisione rifatta da capo da KaHyPar. Così si vede l'effetto di A2 più la divisione.
- **Corse:** 2 k (80, 96) × 2 circuiti (oggi, A2) × 2 divisioni × 3 per il rumore = 24 compilazioni. La divisione
  di KaHyPar non dipende da k, quindi in (b) si fa una volta per seme e circuito e si riusa per i due k (6 divisioni
  da circa 6-8 min). Una compilazione dura circa 9-15 min (misure dei revisori: 545-923 s), una alla volta per la
  memoria (picco 5-6 GB): circa 5-6 h di macchina, che girano mentre si scrive il conto.
- **Spostamento:** non serve una corsa a parte. Lo spostamento della fase 2 tiene il VCPL di prima (`vcpl_prima` in
  `sposta.py`), quindi ogni corsa con lo spostamento dà tutti e due i numeri.

Totale: circa 23 h di lavoro, cioè circa 3 giorni con le revisioni, 0 €. Si usa questa macchina (4 core, 15 GB).

## 5. Piano B, dal meno caro

- **B1, se con la divisione rifatta il VCPL della FPGA padrona dei contatori sale e i margini scendono:** si usa la
  divisione (a), cioè quella di prima con A2. Costa 0, perché si misura già nel passo 4. Va scritto come passo del
  compilatore: "si divide prima di impacchettare, poi si impacchetta dentro ogni FPGA" (da passare al thread del
  compilatore), che vale anche per un chip nuovo.
- **B2, se il VCPL sale per le istruzioni in più** (lo si vede in (a)): si cambiano i primi 4 livelli dell'albero.
  Invece di 15 `mux` per scegliere 1 bit fra 16, si usano uno spostamento e un `extract` (`shru` + `extract`), con i
  4 selettori più bassi come indice. Funziona solo se i 16 bit di un registro sono le 16 foglie di un sotto-albero:
  - nel bus `mbus` il primo livello sceglie fra `count_{2k+1}` e `count_{2k}`, quindi con l'ordine per indice del
    nome ci sono;
  - nel bus `sbus` no: le coppie dello stesso `mux` distano 64, e nei gruppi di 16 foglie ci sono anche costanti e
    un `or` (revisore del giro 2), quindi lì B2 non si fa; i contatori di `sbus` sono 192 su 2.240.
  Si prova sul FNX-IR come sopra, solo per `mbus`: +1 giorno.
- **B3, impacchettare tutti i registri stretti scambiati**, non solo i contatori: dopo la divisione, i registri da
  meno di 16 bit con lo stesso padrone e gli stessi lettori vanno nella stessa casella. Il passo 4 stampa quante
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
````

## Rilievi

### MEDIO 1 — Il verdetto ha ancora tre scelte non scritte, e una cambia l'esito di un caso con i numeri già misurati

`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:100-104`

Testo del piano:
- r. 100: "**Un caso** (k, chip, divisione, con o senza spostamento) dice 'A2 meglio' se il campo di A2 sta tutto sopra
  quello di oggi ...";
- r. 103-104: "A2 tiene se, nella divisione che il compilatore userà (la migliore fra (a) e (b) per quel k), il caso
  pesante del 64 core è 'meglio' a k 80 e a k 96, e nessun caso leggero è 'peggio'."

Cosa manca:
1. **Spostamento.** Il caso ha "con o senza spostamento", il verdetto non dice quale vale (tutti e due? solo con?).
2. **"La migliore" fra (a) e (b).** Non è scritto con quale numero si sceglie (il campo più alto in basso? in alto? il
   caso pesante o il leggero?), né se si sceglie anche per "oggi". Per oggi, (a) con l'ordine di oggi e (b) con il seme
   1 sono la stessa divisione (`dividi_fpga.py` r. 58: `seme=1` di serie; la divisione di oggi è quella), e il
   compilatore di oggi usa sempre il seme 1: scegliere per oggi "il migliore dei 3 semi" non è "la divisione che il
   compilatore userà".
3. **lr10.** "Nessun caso leggero" non dice se entra lr10, che con A2 è un intervallo di ipotesi (r. 105-107), né quale
   capo dell'intervallo.

Prova che la scelta 1 conta, con numeri MISURATI. Nel capo "A2 non toglie niente in lr10" il t_x di lr10 è quello di
oggi, quindi il margine va come 1 / VCPL (`otto.py` r. 219: `fr * (periodo - t / 1000) / c['vcpl']`). VCPL a k 96:
- oggi 5.376 senza spostamento (`fase2/risultati/a2-contatori-k96.txt`), 5.135 con spostamento
  (`fase2/numeri/dati.txt` r. 11, `t8-64core-k96-sposta.txt`: `spostate [(3, 5376, 5135, True)]`);
- A2 (a): 5.058 e 5.314, senza spostamento, due FNX-IR che fanno la stessa cosa (piano r. 15-19).

Senza spostamento per tutti e due: il campo di A2 (5.058-5.314) sta tutto sotto 5.376, quindi i margini di A2 stanno
tutti sopra: **"meglio"**. Con lo spostamento per oggi (5.135 sta dentro 5.058-5.314): **"uguale"**. Lo stesso caso dà
due esiti secondo una scelta che il piano non scrive. Con (b) (A2 5.838 e 5.965, piano r. 17) il caso diventa
**"peggio"**, e allora "nessun caso leggero è peggio" fa fallire il verdetto, se lr10 entra (scelta 3) e se "la
migliore" non sceglie (a) (scelta 2). Con i numeri di oggi il verdetto finale non cambia (con (a) il 64 core è "meglio":
pesante 1,338-1,406 contro 1,169 e 1,224, leggero 1,523-1,600 contro 1,403 e 1,469), ma la regola lascia la scelta a chi
scrive i risultati, cioè proprio il buco del MEDIO 2 del giro 2.

Perché non è ALTO: con i numeri misurati il verdetto finale non cambia; manca una riga, non c'è una misura sbagliata.

Come si sistema (una riga, **deciso da Claude, da rivedere**, D1): "Il verdetto si legge con lo spostamento (è il VCPL
che il compilatore dà, come in `dati.txt`); senza si stampa e basta. Per oggi vale la divisione (b) con il seme 1 (=
(a) con l'ordine di oggi), con il campo del rumore di (a); per A2 vale quella fra (a) e (b) con il punto più basso del
campo più alto nel caso pesante del 64 core, a ogni k. lr10 non entra nel verdetto: si stampano i due capi."

### BASSO 1 — Nel bus `sbus` gli indici da 1 bit hanno un buco (64 e 65 sono da 4 bit), e il piano non lo dice

`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:53-59`

- Piano r. 53-55: "i contatori da 1 bit dello stesso bus, in ordine di indice nel nome, a 16 per volta ... il programma
  si ferma se un indice manca o è doppio"; r. 59: "il bit j è il contatore numero 16 n + j".
- FNX-IR (`/tmp/a2-rev3/cont.txt`): in `sbus` `reg %992 .../count_64 4 0` e `reg %994 .../count_65 4 0`; gli indici da
  1 bit sono 0-63 e 66-193.
- Lette alla lettera, le due frasi non vanno: se il controllo "indice mancante" guarda solo i contatori da 1 bit, il
  programma si ferma sul 64 core vero; se "contatore numero 16 n + j" è l'indice nel nome, il gruppo 4 di `sbus` ha 14
  bit e c'è un gruppo 12 con 2 bit (192, 193): 13 registri invece dei 12 di r. 57, e le parole non sono più la stima.
  Il giro 2 (BASSO 1) chiedeva proprio "senza buchi, tranne quelli larghi (sbus: 64 e 65)"; la frase è rimasta fuori.
- Non è silenzioso nel primo caso (si ferma); nel secondo lo vede il confronto con la stima (20.165 parole).
- Come si sistema (D2): "16 n + j è il posto nell'elenco dei contatori da 1 bit in ordine di indice; il controllo degli
  indici mancanti guarda tutti i contatori del bus, larghi compresi (in `sbus` 0-193)".

### BASSO 2 — Due tempi di macchina diversi per lo stesso passo 4

`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:116,149`

- Tabella r. 116: passo 4 "circa 2-3 h di macchina"; r. 149: "circa 5-6 h di macchina".
- Conto: 24 compilazioni. Le corse della fase 2 con lo spostamento tenuto durano 1.229-1.331 s, di cui 583-596 s di
  divisione (`t8-64core-k80-sposta.txt`, `t8-64core-k96-sposta.txt`: `tempi {anticipa: 48 s, dividi: 596 s, compila:
  685 s}`). Con la divisione riusata resta la divisione con `fissa` (la mia sonda: lettura, `catene_mux`, `anticipa` e
  `dividi_fpga(fissa)` in circa 150 s) più 595-685 s di compilazione: circa 13 min a corsa, 24 × 13 min ≈ 5,2 h, più 6
  divisioni da 6-8 min ≈ 0,7 h: **circa 6 h**. Vale r. 149, non r. 116.
- Come si sistema (D3): scrivere "circa 6 h di macchina" anche in tabella.

### BASSO 3 — Il caso a mano del passo 5 non dice che il VCPL e la matrice devono essere diversi da quelli di oggi

`[INFORMATIONAL] (confidence: 7/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:117`

- Piano r. 117: due opzioni nuove (matrice vera e VCPL misurato); "`prova_otto.sh` ha un caso a mano con una matrice
  piccola". Il giro 2 (BASSO 2, decisione D4) chiedeva "un caso a mano con un VCPL diverso da 5.135".
- Oggi il caso a mano usa il VCPL di `dati.txt` (`prova_otto.sh` r. 57-58: "`64core-F8-k96 (VCPL 5135)`"). Se il caso
  nuovo dà a `--vcpl` lo stesso 5.135, un `otto.py` che ignora l'opzione e legge `dati.txt` passa la prova. Lo stesso
  per la matrice: se lo scrittore più carico è anche il lettore più carico, o se il lettore più carico è uguale alla
  media, uno scambio fra W, R_MAX e R_MIN passa. È lo stesso buco dell'apprendimento `prova-otto-p99-uguale-p50`.
- Come si sistema (D4): "nel caso a mano VCPL diverso da 5.135 e 6.084, e una matrice con scrittore più carico, lettore
  più carico e lettore medio tutti diversi".

### BASSO 4 — Non tutti i controlli che fermano `impacchetta.py` hanno il loro caso di prova

`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:55,64-66,134-135`

- Piano r. 64-66: "Ognuno di questi controlli ha un caso di prova che lo fa scattare (passo 3)". I controlli scritti
  sono: indice mancante, indice doppio (r. 55), `interno`, next diretto, uscita, scrittura di memoria, ordine
  topologico (r. 64-65).
- Passo 3, r. 134-135: i casi sono `interno`, uscita, next diretto, scrittura di memoria, indice mancante. Mancano
  "indice doppio" (succede se ci sono sia `count` sia `count_0`) e "ordine topologico".
- Per l'ordine topologico un caso a parte non serve: lo controlla già `fnx.py` in `op` ("argomento ... non ancora
  definito (ordine topologico)"), e `impacchetta.py` usa `fnx.py`. Va scritto così, invece di "ognuno ha un caso".
- Come si sistema (D5): aggiungere il caso "`count` e `count_0` nello stesso bus" e scrivere che l'ordine topologico lo
  controlla `fnx.py`.

## Confermati (con prova)

1. **Spostamento senza corsa a parte (r. 150-151): vero.** `compila_fpga.py` r. 259-276: le compilazioni del k dato
   sono senza spostamento (`sposta=False`), poi `sposta_piu_lente` ricompila solo le FPGA più lente e cambia
   `risultati` sul posto; ogni voce di `info['sposta']` è `(FPGA, info['sposta'], tenuto)` e porta `vcpl_prima`
   (`sposta.py` r. 131-134: `vcpl0 = vcpl = risultato[2]['vcpl']`, `'vcpl_prima': vcpl0`), che è il VCPL della stessa
   divisione senza spostamento (`compila.py`, `compila_k` → `_riparando` → `compila_spostando(primo=...)`; il controllo
   di `compila_fpga.py` r. 173 ferma tutto se la divisione rifatta non è quella). Il VCPL senza spostamento è quindi
   `vcpl_fpga` con le FPGA tenute rimesse a `vcpl_prima`. Prova sui dati: la fase 2 dà `spostate [(3, 5376, 5135,
   True)]` e la corsa senza spostamento dà 5.376 per la FPGA 3 (`a2-contatori-k96.txt`). In più la **matrice non cambia**
   con lo spostamento: `coppie` (r. 279-282) conta, per ogni casella del padrone, le FPGA di destinazione, e lo
   spostamento non tocca `pezzi`, `caselle` ed `esporta` (r. 171 usa gli stessi `Ws[p]`). Quindi da una corsa escono
   anche t_x e margini senza spostamento.
2. **Divisione riusata fra k (r. 146-148): vera.** `dividi_fpga(g, F, alfa, seme, ...)` non ha `k` (r. 58), e `g =
   anticipa(catene_mux(f))` non dipende da k (`compila_fpga.py` r. 208-210); k entra solo in `tutte(kk)` (r. 259-263),
   dopo. La divisione si può dare come `divisione=` (r. 214-220); il controllo dell'impronta passa perché `g` è lo stesso
   FNX-IR.
3. **`count` è l'indice 0 (r. 53-55): vero.** `grep -c 'tl2axi4/count_0 '` → 0; `reg %928 .../sbus/.../count 1 0` e
   `reg %1440 .../mbus/.../count 1 0`. In `mbus` gli indici da 1 bit sono 0-2047 senza buchi (ma vedi BASSO 1 per
   `sbus`).
4. **L'ALTO di `02b` (rumore nella divisione fissata) è chiuso e la misura si fa.** Piano r. 18-21 e 95-98: tre FNX-IR
   uguali con l'ordine dei registri diverso (e per A2 anche il nome). Sonda: FNX-IR mescolato letto, stesse 1.457
   `memr`, tutti i pozzi con la FPGA, `dividi_fpga(fissa)` con lo stesso km1 113.542 della divisione di oggi. Le chiavi
   di `fissa` sono i nomi (`dividi_fpga.py` r. 53-55), quindi l'ordine non le tocca. Il 5.058 non è più scritto come
   "effetto di A2" ma come una di due estrazioni (r. 15-17).
5. **La regola "un caso" è misurabile con le corse previste.** Per ogni (circuito, k, divisione) ci sono 3 compilazioni
   (r. 95-99, 146): 3 VCPL → 3 margini per il caso pesante e 3 per il leggero, con la matrice della stessa corsa (in
   (a) la matrice è la stessa per i 3 ordini, perché la divisione è fissa). "Il clock non cambia il verdetto" è giusto:
   margine = clock × (T − t_x) / VCPL, quindi il rapporto fra A2 e oggi non dipende dal clock. Nota (non un errore):
   con 3 contro 3, se A2 non cambiasse niente, la probabilità che i 3 di A2 stiano tutti sopra i 3 di oggi per caso è
   1 / C(6,3) = 1/20.
6. **24 corse:** 2 k × 2 circuiti × 2 divisioni × 3 = 24 (r. 146), 6 divisioni da KaHyPar (3 semi × 2 circuiti). Nota:
   "oggi, (a), ordine di oggi" e "oggi, (b), seme 1" sono la stessa compilazione (stessa divisione, stesso FNX-IR); si
   può risparmiare una corsa per k.
7. **Il nome `count_pacco_<n>` è contato da `albero_contatori.py`** (r. 31 `CONTATORE = 'tl2axi4/count'`, r. 103
   `if CONTATORE in nome`).
8. **lr10 come intervallo** (MEDIO 1 del giro 2): r. 24-25 e 105-107. Chiuso.
9. **Numeri del piano rifatti:** 2.048 / 16 = 128, 192 / 16 = 12; 34.865 → 20.165 = −42,2 %; 7 × 5.120 = 35.840 B e
   7 × 1.280 = 8.960 B; ciclo 1e6 / 27.810 = 35,96 µs (`dati.txt` r. 3); somma delle stime 0,5 + 3 + 4 + 4 + 4 + 8 =
   23,5 h ("circa 23 h"); il lettore più carico 9.792 B (rifatto con `/tmp/a2-est2/margini.py`).

## Chiusura dei rilievi dei giri 1 e 2

| Rilievo | Dove nel piano v3 | Chiuso? |
| --- | --- | --- |
| `01` ALTO 1, `01b` 1: soglia dell'1 % sul VCPL | sez. 3, margini con `otto.py` | sì |
| `01` ALTO 2, `01b` 1: la divisione rifatta confonde l'effetto | passo 4, sempre (a) e (b); B1 | sì |
| `01` MEDIO 1: memoria per due interpreti | passo 3, un processo per FNX-IR o `tabella` | sì |
| `01` MEDIO 2, `01b` 6: nome dei registri nuovi | sez. 2, `count_pacco_<n>` | sì |
| `01` MEDIO 3, `01b` 2: `fissa` e `anticipa/<id>` | passo 4 (a), abbinamento per ordine delle `memr` | sì (rifatto da me, sonda) |
| `01b` 3: prova di uguaglianza debole | passo 3 | sì |
| `01b` 4, `01` BASSO 3: istruzioni in più | sez. 2 | sì |
| `01` BASSO 1-7, `01b` 5, 7, 8 | sez. 2-5 (il giro 2 li ha già trovati chiusi) | sì |
| `02` MEDIO 1: lr10 con A2 è un'ipotesi | r. 24-25, 105-107 | sì |
| `02` MEDIO 2: come si arriva al verdetto | r. 100-104 | **in gran parte**: restano tre scelte (MEDIO 1 qui) |
| `02` BASSO 1: `count` senza numero | r. 53-55 | sì per `count`; manca il buco di `sbus` (BASSO 1 qui) |
| `02` BASSO 2: VCPL come ingresso del conto | r. 117 | l'ingresso sì; il caso a mano con VCPL ≠ 5.135 no (BASSO 3 qui) |
| `02` BASSO 3: numero di corse | r. 146-149 | sì (24); il tempo in tabella è rimasto vecchio (BASSO 2 qui) |
| `02` BASSO 4, `02b` 5: parole dei registri stretti | r. 140 | sì |
| `02` BASSO 5: posto del contatore a 1 = seme mod 16 | r. 129-130 | sì |
| `02` BASSO 6: un caso per controllo, "larghezza 1" | r. 64-68, 134-135 | in parte: mancano 2 casi (BASSO 4 qui); "larghezza 1" tolto |
| `02b` ALTO 1: rumore nella divisione fissata | r. 18-21, 95-98 | **sì** (Confermati 4) |
| `02b` BASSO 2: FPGA del registro nuovo in (a) | r. 55-57 | sì |
| `02b` BASSO 3: `count` | r. 53-55 | sì |
| `02b` BASSO 4: B2 nel bus `sbus` | r. 166-167 | sì |
| `02b` aperto: oggi con un solo seme in (b) | r. 99: 3 semi anche per oggi | sì |
| `02` aperto: B1 "come passo del compilatore" | r. 159: "si divide prima di impacchettare" | sì |

## Aperti (non provati da me)

- Se mescolare l'ordine dei registri di "oggi" cambia davvero il VCPL: se non lo cambia, il campo di oggi in (a) è un
  punto solo e il confronto è più severo per A2 (non è un errore: è quello che si misura).
- La causa del rumore (nome o posto dei registri nuovi, o l'insieme dei due) resta non misurata; il piano la scrive
  come "dipende da nomi o posizioni" (r. 20-21), che è un'ipotesi, non una misura. La misura del passo 4 la copre
  comunque, perché cambia tutte e due le cose.
- k 80 con A2, e A2 con lo spostamento: nessuno l'ha compilato.

## Passo 0 — Sfida dello scopo

### A. Valutazione

- **Cosa esiste già:** `compila_fpga(divisione=..., sposta=...)`, `dividi_fpga(seme=..., fissa=...)`, `info['coppie']`,
  `info['sposta']` con `vcpl_prima`, `albero_contatori.py` (modo di avvolgere da fuori), `fnx.py` (lettore stretto),
  `otto.py`/`otto.awk`/`prova_otto.sh`, `a2/stima.py`, i prototipi dei revisori in `/tmp/a2-est2/`, `/tmp/a2-rev1/`.
- **Cambi minimi:** `impacchetta.py`, `uguali.py`, `misura.py` e due opzioni in `otto.py`/`otto.awk`: niente da tagliare.
- **Complessità:** file nuovi o cambiati 6 (`impacchetta.py`, `uguali.py`, `misura.py`, `otto.py`, `otto.awk`,
  `prova_otto.sh`) più `RISULTATI-A2.md` = 7, meno di 8; classi o servizi nuovi 0. Le domande della parte B si saltano.
- **Ricerca:** nessun modello nuovo (né architettura, né infrastruttura, né concorrenza): nessuna ricerca.
- **TODOS.md:** non c'è nel repo.
- **Completezza:** il piano prova ogni controllo e misura il rumore in tutti e due i modi; i buchi rimasti sono i
  rilievi sopra.
- **Distribuzione:** nessun artefatto da pubblicare (programmi di misura nel repo).

### Righe di realtà

| Premessa | Fonte | Esito |
| --- | --- | --- |
| FNX-IR uguale alla fase 2 | `sha256sum` → `cc58e7341675cf68` | vero |
| `count` = indice 0, `count_0` non c'è | `grep` | vero |
| indici da 1 bit senza buchi | `cont.txt` | vero in `mbus`, falso in `sbus` (BASSO 1) |
| gruppi tutti pieni (128 e 12) | conto | vero con "posto nell'elenco" |
| VCPL senza spostamento da `vcpl_prima` | `sposta.py` r. 131-134, `compila_fpga.py` r. 155-180 | vero |
| matrice uguale con e senza spostamento | `compila_fpga.py` r. 171, 279-282 | vero |
| divisione indipendente da k | `dividi_fpga.py` r. 58, `compila_fpga.py` r. 208-216 | vero |
| (a) con ordine mescolato si fa | sonda `mescola.py` | vero |
| 24 corse | conto | vero |
| 2-3 h di macchina (tabella) | conto con i tempi della fase 2 | falso, circa 6 h (BASSO 2) |
| verdetto univoco | r. 100-104 | no (MEDIO 1) |
| `albero_contatori.py` conta `count_pacco` | r. 31, 103 | vero |
| lettore più carico 9.792 B | `margini.py` del giro 2 rifatto | vero |

Premesse senza prova: 1 (la causa del rumore, r. 20-21, vedi Aperti).

REALITY: premise-table finding 13 premesse controllate, 2 false (BASSO 1, BASSO 2), 1 non unica (MEDIO 1), unverified=1 docs/rtl-fpga/fase3a/a2/PIANO-A2.md:20
REALITY: already-done pass nessun commit dopo 4db359b4 sui file di A2, del compilatore o del conto (riferimenti locali) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:109
REALITY: surface-check pass parametri e campi citati esistono: divisione, sposta, seme, fissa, coppie, vcpl_prima lab/rtl-fpga/fase2/compilatore/compila_fpga.py:194
REALITY: binding-decisions pass nessuna decisione registrata sul ramo; il piano segue CLAUDE.md (niente file del compilatore) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:183
REALITY: numbers finding numeri rifatti, uno sbagliato: 2-3 h di macchina contro circa 6 h docs/rtl-fpga/fase3a/a2/PIANO-A2.md:116
REALITY: deferred-asks pass nessuna issue collegata; il piano dice cosa porta a Mirco docs/rtl-fpga/fase3a/a2/PIANO-A2.md:192
REALITY: pr-count pass nessun PR: lavoro sul ramo claude/agenti, senza ship-policy docs/rtl-fpga/fase3a/a2/PIANO-A2.md:181

### B. Selettori di complessità

Saltati: 7 file e 0 classi nuove, sotto le soglie (8 file, 2 classi).

### C. Rilievi del passo 0

1. MEDIO 1 (verdetto), BASSO 1 (indici di `sbus`), BASSO 2 (tempo). Disposizioni: D1, D2, D3, approvati da Claude
   (da rivedere).

Risultato del passo 0: **scope accepted as-is**.

## Sezione 1 — Architettura

- Confini: tutto da fuori, il compilatore non cambia (r. 51-52, 179-184): giusto, come `albero_contatori.py`.
- Flusso dei dati (sotto, "Diagrammi"): FNX-IR → impacchetta → (a) divisione fissata / (b) KaHyPar con 3 semi →
  compila con spostamento → matrice, VCPL con e senza spostamento → `otto.py` → margini → regola.
- Un guasto realistico per strada nuova: una divisione (b) salvata e riusata su un FNX-IR diverso (per esempio il
  mescolato al posto dell'originale): lo ferma già il controllo dell'impronta (`compila_fpga.py` r. 218-220).
- Due forme prima di una: nessun modulo o confine nuovo con altri chiamanti (programmi di misura): non si applica.
- Rilievi: MEDIO 1 (la regola di verdetto). Disposizione: D1.

## Sezione 2 — Qualità

- Organizzazione: un programma per passo, come la fase 3a. Codice comune possibile: `misura.py` e `albero_contatori.py`
  avvolgono le stesse funzioni; il piano dice di fare come `albero_contatori.py`, non di copiarlo. Nessuna estrazione
  proposta (un solo chiamante nuovo).
- Casi limite ed errori: BASSO 1 (buco di `sbus`), BASSO 4 (due controlli senza caso). Disposizioni: D2, D5.

## Sezione 3 — Prove

Quadro delle prove: il CLAUDE.md non ha una sezione "Testing"; nel repo ci sono 72 file di prova (`test_*.py` del
compilatore) e prove in shell (`prova_otto.sh`). Le prove del piano sono programmi nuovi; qui si guarda se ogni strada
ha la sua prova.

```
STRADE DEL CODICE (proposte)                          FLUSSI
[+] a2/impacchetta.py                                 [+] misura A2 (passo 4)
  ├── gruppi per bus, per indice                        ├── [GAP] buco di sbus 64-65 (BASSO 1)
  │   ├── [PIANO] indice mancante → si ferma            ├── [PIANO] (a) 3 ordini, (b) 3 semi
  │   └── [GAP]  indice doppio → si ferma (BASSO 4)     └── [PIANO] VCPL senza spostamento da vcpl_prima
  ├── [PIANO] interno / uscita / next / memw → si ferma
  ├── [fnx.py] ordine topologico (BASSO 4)            [+] conto (passo 5)
  └── [PIANO] gruppo corto → registro stretto           ├── [PIANO] i due modi danno gli stessi numeri
[+] a2/uguali.py                                        ├── [GAP] caso a mano con VCPL ≠ 5.135 (BASSO 3)
  ├── [PIANO] 20 semi × 20 cicli, reset a 0             └── [GAP] matrice con W, R_MAX, R_MIN diversi (BASSO 3)
  ├── [PIANO] posto s mod 16                          [+] verdetto
  ├── [PIANO] controllo diretto bit per bit             └── [GAP] spostamento, "migliore", lr10 (MEDIO 1)
  └── [PIANO] 2 mutanti devono fallire
[+] a2/misura.py
  └── [PIANO] stampa coppie, VCPL, parole, stretti, tempo

COPERTURA: 14 strade, 10 con prova nel piano, 4 buchi (BASSO 1, 3, 4; MEDIO 1)
```

Legenda: [PIANO] la prova è nel piano | [GAP] manca | [fnx.py] la copre il codice che c'è.

Prove da aggiungere (proposte, D2, D4, D5):
- `impacchetta.py` su un FNX-IR finto con un contatore largo in mezzo (indici 0, 1, 2 da 1 bit e 3 da 4 bit, poi 4 …):
  non si ferma e mette i bit per posto. Value: protects=bit j = posto 16 n + j fra quelli da 1 bit; fails_when=si usa
  l'indice nel nome o si controllano i buchi solo sui da 1 bit; why_new=il caso a mano ha il largo in fondo;
  seam=none; no_claim=none beyond protects.
- `impacchetta.py` con `count` e `count_0` nello stesso bus: si ferma. Value: protects=indice doppio ferma;
  fails_when=il controllo manca; why_new=nessun caso lo prova; seam=none; no_claim=none beyond protects.
- `prova_otto.sh`, caso a mano con VCPL 4.000 e una matrice con scrittore, lettore più carico e lettore medio diversi.
  Value: protects=le opzioni nuove sono lette; fails_when=si legge ancora dati.txt o si scambiano W e R; why_new=il caso
  di oggi ha VCPL 5.135 come dati.txt; seam=none; no_claim=valori della corsa vera.

Prove rese inutili dal piano: nessuna.

### Test Plan (non salvato: il compito vieta file fuori da questo)

```markdown
# Test Plan
Generated by /plan-eng-review on 2026-12-21
Branch: claude/agenti
Branch-Source: git-raw
Repo: Mircoguidetti/fenvix

## Affected Pages/Routes
- nessuna pagina: programmi di misura in lab/rtl-fpga/fase3a/a2/ e conto/

## Key Interactions to Verify
- impacchetta.py sul 64 core: 128 + 12 registri, 20.165 parole con la divisione di oggi
- misura.py: VCPL con e senza spostamento dalla stessa corsa

## Edge Cases
- contatore largo in mezzo agli indici (sbus 64-65)
  Value: protects=posto nell'elenco da 1 bit; fails_when=indice nel nome; why_new=caso a mano con il largo in fondo; seam=none; no_claim=none beyond protects
- count e count_0 nello stesso bus
  Value: protects=indice doppio ferma; fails_when=controllo assente; why_new=nessun caso; seam=none; no_claim=none beyond protects

## Critical Paths
- conto con matrice vera e VCPL misurato, nei due modi
  Value: protects=le opzioni nuove sono usate; fails_when=VCPL letto da dati.txt; why_new=caso a mano con 5.135; seam=none; no_claim=valori della corsa vera

## Tests to Retire
- none

## Pending Decisions
- none (D1-D5 decisi da Claude, da rivedere)
```

Rilievi: BASSO 3, BASSO 4 (e BASSO 1 come caso limite). Disposizioni: D4, D5, D2.

## Sezione 4 — Prestazioni

- Memoria: un processo pesante alla volta, picco 5-6 GB (fase 2: 5.886-6.056 MiB con lo spostamento): dentro i 15 GB.
- Tempo: BASSO 2 (circa 6 h, non 2-3 h). Risparmio possibile: una corsa per k (Confermati 6).
- Nessun ciclo con letture ripetute: la divisione si riusa, che è il risparmio giusto.
- Rilievi: BASSO 2. Disposizione: D3.

## Voce esterna

Running the outside voice automatically (standard step). Disable: `gstack-config set codex_reviews disabled`.

`CODEX_MODE: not_installed`. Outside voice unavailable: Codex non è installato e il ripiego della skill (strumento Agent
con il tipo `Plan`, con TaskStop e un timer in background) non è offerto a questo sottoagente. Fix: lanciare il revisore
esterno dalla sessione principale. Continuing to planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)

Nessuna tensione fra modelli da registrare. Registro da salvare (non salvato):
`gstack-review-log '{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"codex non installato; tipo Plan non offerto","phase":"plan-review","commit":"4db359b4"}'`

## Registro delle decisioni (tutte "deciso da Claude, da rivedere"; nessuna rientra nei casi 1-5 di CLAUDE.md)

| Id | Rilievo | Scelta | Stato |
| --- | --- | --- | --- |
| D1 | MEDIO 1 | A) una riga: verdetto con lo spostamento; oggi = seme 1 con il rumore di (a); per A2 la divisione con il punto più basso del campo più alto nel caso pesante; lr10 fuori dal verdetto, due capi stampati | approvato (auto) |
| D2 | BASSO 1 | A) "posto nell'elenco da 1 bit"; controllo dei buchi su tutti i contatori del bus; caso finto con il largo in mezzo | approvato (auto) |
| D3 | BASSO 2 | A) "circa 6 h di macchina" anche in tabella | approvato (auto) |
| D4 | BASSO 3 | A) caso a mano con VCPL ≠ 5.135 e 6.084, matrice con W, R_MAX, R_MIN diversi | approvato (auto) |
| D5 | BASSO 4 | A) caso "count e count_0"; ordine topologico scritto come controllo di fnx.py | approvato (auto) |

Approval readiness: PASS (D1-D5, risposte: decisioni automatiche del revisore, da rivedere).

## NOT in scope

- B2, B3, B4: piani di riserva, si fanno solo se il passo 4 li chiama (sez. 5).
- Mettere A2 nel compilatore vero: lavoro del thread del compilatore (r. 187-188).
- lr10 misurato: serve il suo FNX-IR, che non c'è (r. 105-107).

## What already exists

- `compila_fpga` con `divisione=` e `sposta=`; `dividi_fpga` con `seme=` e `fissa=`; `info['coppie']`;
  `info['sposta']` con `vcpl_prima`: tutto riusato da fuori, niente da rifare.
- `albero_contatori.py`: il modo di avvolgere da fuori; `misura.py` lo segue.
- I prototipi dei revisori (`/tmp/a2-est2/comune.py`, `/tmp/a2-rev1/pacca.py`, `stessa_divisione.py`): non nel repo, il
  piano li riscrive (r. 114).

## Diagrammi

```
rocket.fnx ──► impacchetta.py ──► rocket-a2.fnx (+ 2 nomi/ordini diversi)        oggi: ordine di oggi + 2 mescolati
                                        │                                                  │
              ┌─────────────────────────┴───────────────┐                    ┌─────────────┴────────────┐
              ▼ (a) fissa = divisione di oggi           ▼ (b) KaHyPar semi 1-3 (una volta, riusata a k 80 e 96)
       compila_fpga(k, divisione=fissa, sposta=True)   compila_fpga(k, divisione=d_seme, sposta=True)
              │                                         │
              └──► info: coppie (8×8), vcpl_fpga, sposta[vcpl_prima] ──► VCPL con e senza spostamento
                                        │
                                        ▼
                     otto.py / otto.awk (--matrice, --vcpl) ──► t_x, margini 250/375 MHz, lr10 (2 capi)
                                        │
                                        ▼
                     regola: campi di 3 contro 3 → meglio / uguale / peggio → verdetto (MEDIO 1)
```

## Failure modes

| Strada | Guasto realistico | Prova o errore | Si vede? |
| --- | --- | --- | --- |
| impacchetta | buco di `sbus` letto male | no (BASSO 1) | si ferma, o parole ≠ stima |
| impacchetta | indice doppio | no (BASSO 4) | silenzioso (un contatore perso) |
| misura (a) | `anticipa/<id>` non abbinati | sì: KeyError in `dividi_fpga` | sì |
| misura (b) | divisione riusata sul FNX-IR sbagliato | sì: impronta | sì |
| misura | VCPL senza spostamento preso da `vcpl_fpga` | no | silenzioso, ma `vcpl_prima` è lì |
| conto | VCPL di dati.txt al posto di quello misurato | no (BASSO 3) | silenzioso |
| verdetto | scelta dopo aver visto i numeri | no (MEDIO 1) | si vede, ma senza regola |

Buchi critici (nessuna prova, nessun errore, silenzioso, e che cambia un numero del verdetto): 0. L'indice doppio è
silenzioso ma sul 64 core non può succedere (nomi tutti `count` o `count_<n>`, un solo `count` per bus).

## Parallelizzazione

| Passo | Moduli | Dipende da |
| --- | --- | --- |
| impacchetta + uguali | `lab/rtl-fpga/fase3a/a2/` | — |
| opzioni di otto | `lab/rtl-fpga/fase3a/conto/` | — |
| misura | `lab/rtl-fpga/fase3a/a2/` | impacchetta |

Lane A: impacchetta → uguali → misura (stessa cartella). Lane B: opzioni di `otto.py`/`otto.awk` (indipendente).
Lanciare A e B insieme; il conto finale aspetta tutte e due. Conflitti: nessuno (cartelle diverse). La macchina regge
un solo processo pesante: le compilazioni restano in fila.

## Implementation Tasks

PRIOR_TASKS: none.

- [ ] **T1 (P2, human: ~20min / CC: ~5min)** — piano — scrivere le tre scelte del verdetto
  - Surfaced by: Sezione 1 — MEDIO 1
  - Files: `docs/rtl-fpga/fase3a/a2/PIANO-A2.md`
  - Verify: rilettura del revisore
- [ ] **T2 (P3, human: ~30min / CC: ~5min)** — piano — BASSO 1-4 nel testo (buco di `sbus`, tempo, caso a mano, casi
  dei controlli)
  - Surfaced by: Sezioni 0, 2, 3, 4 — BASSO 1-4
  - Files: `docs/rtl-fpga/fase3a/a2/PIANO-A2.md`
  - Verify: rilettura del revisore

Stima: lavoro di testo, rapporto umano / CC circa 5 volte (assunto).

JSONL (non salvato):
`{"id":"T1","priority":"P2","component":"piano","title":"tre scelte del verdetto","source_finding":"MEDIO 1","effort_human":"~20min","effort_cc":"~5min","files":["docs/rtl-fpga/fase3a/a2/PIANO-A2.md"]}`,
`{"id":"T2","priority":"P3","component":"piano","title":"BASSO 1-4","source_finding":"BASSO 1-4","effort_human":"~30min","effort_cc":"~5min","files":["docs/rtl-fpga/fase3a/a2/PIANO-A2.md"]}`.

## Unresolved decisions

Nessuna in questa revisione (D1-D5 decisi da Claude, da rivedere).

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted, 1 unverified premise
- Architecture Review: 1 issue found (MEDIO 1)
- Code Quality Review: 2 issues found (BASSO 1, BASSO 4)
- Test Review: diagram produced, 4 gaps identified (BASSO 1, 3, 4; MEDIO 1)
- Performance Review: 1 issue found (BASSO 2)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user (non c'è TODOS.md; i lavori sono T1, T2)
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (non installato; tipo Plan non offerto al sottoagente)
- Parallelization: 2 lanes, 2 parallel / 0 sequential
- Lake Score: 5/5

Giri: questo è il giro 3. Giro 1: `01` 2 ALTO, 3 MEDIO, 6 BASSO; `01b` 1 ALTO, 3 MEDIO, 4 BASSO. Giro 2: `02` 0 ALTO,
2 MEDIO, 6 BASSO; `02b` 1 ALTO, 0 MEDIO, 4 BASSO. Giro 3 (questo): 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO → **PULITO**. Il
MEDIO e i BASSO vanno corretti o scritti con il motivo, e la correzione ripassa da un revisore nuovo.

## Review Log (non salvato)

PERSISTED: no

PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-21T19:40:00Z","status":"issues_open","unresolved":0,"critical_gaps":0,"issues_found":5,"mode":"FULL_REVIEW","commit":"4db359b4"}'`

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`/codex`) | Independent 2nd opinion | 1 (questo giro, non salvato) | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (questo giro, non salvato) | ISSUES OPEN | 5 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; il ripiego `Plan` non è offerto a questo
  sottoagente); nessun rilievo esterno in questo rapporto. Il revisore esterno di CLAUDE.md lo lancia la sessione
  principale a parte.
- **VERDICT:** nessuna revisione CLEAR nel registro di gstack (questo giro non è salvato, ed è "issues_open" perché ha
  rilievi MEDIO e BASSO); per la regola di CLAUDE.md l'esito del giro è PULITO (0 CRITICO, 0 ALTO). eng review required

NO UNRESOLVED DECISIONS
