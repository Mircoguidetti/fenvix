# plan-eng-review di `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` v2 (revisore, giro 2, 21/12/2026)

Bersaglio fisso: il piano `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` v2 (commit `ff6004ea`, HEAD `983c2af0`, ramo
`claude/agenti`, sha256 del file `7c6fb817e81668fd...`), con i dati e il codice che cita. Revisore: un'istanza di Claude
lanciata dalla sessione principale, con i file e le domande. Ho letto anche i due rapporti del giro 1 (il compito lo
chiede, per controllare che i loro rilievi siano chiusi).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO da me, su questa macchina, programmi in `/tmp/a2-rev2/`):**
  - impronta del FNX-IR del 64 core: `sha256sum /tmp/a2/c64/rocket.fnx` → `cc58e7341675cf68`, come dice il piano;
  - nomi e larghezze dei contatori (`grep` sul FNX-IR): 2.240 da 1 bit e 2 da 4 bit (`sbus/.../count_64` e `count_65`),
    tutti con valore iniziale 0; il primo contatore di ogni bus si chiama `.../tl2axi4/count`, **senza** `_0`;
  - la forma dei primi 4 livelli dell'albero (`/tmp/a2-rev2/forma.py`, 0,7 s): nel bus `mbus` i 128 sotto-alberi di
    livello 4 contengono esattamente i contatori `16m … 16m+15`, con un solo selettore per livello; nel bus `sbus`
    nessuno dei 16 sotto-alberi è fatto di indici consecutivi.
- **Verificato nel codice:** `dividi_fpga.py` (`chiave`, `fissa`, unione dei pozzi per memoria letta, `seme`),
  `compila_fpga.py` (parametro `divisione`, i due passaggi di divisione con `solo_tagliate`, `caselle`, `coppie`),
  `anticipa.py` (nome `anticipa/<id>`), `albero_contatori.py`, `misura_fra_fpga.py` (`--senza-sposta`), `legalizza.py`
  (`extract`, `concat`), `interprete.py` (`R`, `M`, modi `generato` e `tabella`), `fnx.py` (nomi ripetuti),
  `otto.py`, `otto.awk` (solo dove legge i dati), `prova_otto.sh`, `fase2/numeri/dati.txt`, `stima.py` (rifatto girare:
  stessi numeri del piano).
- **NON verificato:** nessuna compilazione rifatta da me (le misure di VCPL e parole sono quelle dei revisori del giro
  1); k 80 sul FNX-IR impacchettato; il rumore di KaHyPar; quanti contatori stretti ha lr10 (non ha FNX-IR: non si
  può misurare qui).

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 2, BASSO 6.** Tutti i rilievi del giro 1 (2 ALTO, 3 MEDIO, 6 BASSO della
revisione `01`; 1 ALTO, 3 MEDIO, 4 BASSO del revisore esterno `01b`) sono chiusi nel testo del piano v2; la tabella è
sotto. La misura con la divisione fissata e l'abbinamento dei registri `anticipa/<id>` si possono fare come scritti, e
l'abbinamento è più sicuro di quanto dice il piano (si controlla da solo). La prova di uguaglianza si può fare come
scritta. I due MEDIO sono: la regola di decisione non dice come si mettono insieme i casi; lr10 "con A2" non è una
misura, ma un'ipotesi non scritta.

## Come ho seguito la skill

- Strumento Skill `gstack` (router) → `plan-eng-review`: `~/.claude/skills/gstack/plan-eng-review/SKILL.md`,
  preambolo `e9d45b034bd7` (`sections/preamble.md`) e `sections/review-sections.md` letti per intero.
- Porta di scelta del bersaglio: saltata, perché il bersaglio è dato con il percorso (eccezione 2 della skill).
- Avvio: `gstack-skill-start` eseguito (`SESSION_ID 408-1797877531-bbed41c1`). Le due istruzioni una tantum
  (aggiornamento di gstack 1.111.7.0 → 1.113.1.0, domanda sulla telemetria) non le ho eseguite: chiedono una risposta
  dell'utente o cambiano la macchina, e sono un sottoagente senza utente. **Deciso da Claude, da rivedere:** nessun
  aggiornamento, telemetria lasciata `off`.
- Contesto del cervello: "brain unreachable", nessun digest. Ricerca web: Aside non c'è (`NEEDS_ASIDE: Linux`); nessuna
  ricerca serviva (nessun modello nuovo di architettura o di concorrenza: è una trasformazione di un grafo nostro).
- Design doc e piano CEO: nessuno trovato. Offerta di `/office-hours`: **deciso da Claude, da rivedere:** B (revisione
  normale), perché il compito è questa revisione.
- Apprendimenti: 3 letti. Quello sul caso a mano di `prova_otto.sh` con p99 = p50 è già superato (oggi il caso a mano ha
  M1 p50 250 / p99 260, `prova_otto.sh` r. 23-24 e 52-54). `cross_project_learnings` non impostato: **deciso da Claude,
  da rivedere:** lasciato com'è (impostazione della macchina che non ho creato io).
- Storia: `git log` sui file nominati: `385b863c`, `ff6004ea` per A2; nessun `revert`; `git fetch` del ramo: nessun
  commit nuovo sui file di A2, del compilatore o del conto.
- Passo 0 (con le righe di realtà), sezioni 1-4, voce esterna, decisioni finali e uscite richieste: sotto, in quest'ordine.
- Domande della skill (AskUserQuestion): nessuna inviata; ogni scelta prende la raccomandazione ed è segnata "deciso da
  Claude, da rivedere" nel registro delle decisioni. Nessuna rientra nei casi 1-5 di `CLAUDE.md` (sono tutte correzioni
  di testo del piano, gratis e reversibili).
- Scritture: solo questo file nel repo, più i programmi in `/tmp/a2-rev2/`. Non salvati, perché il compito vieta altri
  file: il Test Plan, il JSONL dei lavori, il registro della revisione di gstack e gli apprendimenti. Sono scritti qui
  dentro come "non salvato", con i comandi per registrarli in fondo (esito **Report-back** della skill).
- Voce esterna della skill: Codex non c'è (`CODEX_MODE: not_installed`); la riserva della skill vuole l'agente `Plan`
  con lo strumento Agent, che in questa sessione non c'è → `OUTSIDE_VOICE_UNAVAILABLE`. Questa revisione è essa stessa
  un revisore esterno chiesto da `CLAUDE.md`; se serve un secondo revisore nuovo lo lancia la sessione principale.

## Copia del piano rivisto (immutata, come la vuole la skill)

````markdown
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
````

## I rilievi del giro 1 sono chiusi?

| Rilievo del giro 1 | Cosa dice il piano v2 | Chiuso? |
| --- | --- | --- |
| `01` ALTO 1 / `01b` 1: soglia dell'1 % sul VCPL | sez. 3: si decide con i margini, clock × (35,96 µs − t_x) / VCPL | sì (ma vedi MEDIO 2: come si sommano i casi) |
| `01` ALTO 2 / `01b` 1: la divisione rifatta confonde l'effetto | sez. 4 passo 4: sempre (a) divisione di prima e (b) rifatta; B1 = usare (a) | sì |
| `01` MEDIO 1: due interpreti non stanno in memoria | passo 3: un processo per FNX-IR o modo `tabella` | sì |
| `01` MEDIO 2 / `01b` 6: nome dei registri nuovi | sez. 2: `<prefisso>/tl2axi4/count_pacco_<n>`; il controllo dei nomi ripetuti lo fa già `fnx.py` r. 57 | sì |
| `01` MEDIO 3 / `01b` 2: `fissa` vuole tutti i pozzi, `anticipa/<id>` | passo 4 (a): divisione intera + abbinamento per ordine delle `memr` | sì (vedi Confermati 2) |
| `01b` 3: prova di uguaglianza debole | passo 3: reset a 0, 20 semi, stati scelti apposta, controllo diretto, mutanti | sì (BASSO 5 è un dettaglio) |
| `01b` 4 / `01` BASSO 3: istruzioni in più | sez. 2: 2 per `extract`, circa 30 per `concat`, 3 % e 1,6 % | sì (`legalizza.py` r. 396-409) |
| `01` BASSO 1 / `01b` 5: tempi | 12-15 min per corsa, interprete 5-14 cicli/s | sì per i tempi; il numero di corse no (BASSO 3) |
| `01` BASSO 2: `matrice.py` inutile | passo 4: si stampa `info['coppie']` | sì |
| `01` BASSO 4 / `01b` 8: B4 contato due volte | sez. 1 e B4: uno scambio in più, 1,37 µs | sì (`fase3a/RISULTATI.md` r. 50: 1,372 µs) |
| `01` BASSO 5: ordine dei bit, per B1 di allora | sez. 2: bit j = contatore 16 n + j; B2 dice che in `sbus` l'ordine va cambiato | sì; e ora è MISURATO: in `mbus` i 128 sotto-alberi di livello 4 sono `16m … 16m+15` (`forma.py`) |
| `01` BASSO 6: casi limite | sez. 2: controlli che fermano; caso a mano con 17 contatori | in parte: i controlli non hanno un caso che li faccia scattare (BASSO 6) |
| `01` BASSO 7: interprete più veloce | passo 3: 20 semi × 20 cicli | sì |
| `01b` 7: posto del conto delle parole | "Verificato nel codice": `compila_fpga.py` r. 278-288 | sì (r. 236-241 caselle, 279-282 coppie) |

## Confermati (con prova)

1. **La regola nuova è quella giusta nella forma.** Il margine `clock × (35,96 − t_x) / VCPL` è il conto di `otto.py`
   r. 186-188 e 218-220. Nota a favore della semplicità: il confronto fra A2 e oggi **non dipende dal clock**, perché
   margine_A2 / margine_oggi = [(T − t_x,A2) / VCPL_A2] / [(T − t_x,oggi) / VCPL_oggi] e il clock si semplifica (in
   `otto.py` t_x non dipende dalla frequenza). 250 e 375 MHz danno lo stesso verdetto: non è un errore, solo un caso in più
   da stampare.
2. **La misura (a), divisione di prima fissata, si può fare come scritta, e l'abbinamento si controlla da solo.**
   - `compila_fpga(..., divisione=...)` accetta una funzione `g -> DivisioneFpga` (r. 212-217) e controlla l'impronta
     (r. 218-220): da fuori si passa `lambda g: DF.dividi_fpga(g, 8, fissa=mappa)`.
   - `fissa` vuole la FPGA di ogni pozzo per nome: `chiave` = ('r', nome), ('m', nome), ('o', indice)
     (`dividi_fpga.py` r. 53-55, 187-191). I nomi dei registri, delle memorie e gli indici delle uscite non cambiano con A2.
   - I registri D si chiamano `anticipa/<id>` con l'id della `memr` dentro `catene_mux(f)` (`anticipa.py` r. 87-92):
     cambiano con A2, come dice il piano.
   - **Perché l'abbinamento per ordine delle `memr` non può sbagliare in silenzio:** il `next` di un registro D contiene
     la `memr` della sua memoria (`anticipa.py` r. 133), quindi il suo pozzo è unito alla memoria nello stesso vertice
     (`dividi_fpga.py` r. 90-91, 104-110). Se l'abbinamento dà a un D la FPGA di un D di un'altra memoria in un'altra
     FPGA, `fissa` si ferma con "pozzi dello stesso vertice in due FPGA" (r. 189-190); se le due memorie sono nella stessa
     FPGA lo scambio non cambia niente. Un numero diverso di D dà `KeyError`. Quindi l'abbinamento basta per memoria.
   - Il secondo passaggio di divisione dentro `compila_fpga` (`solo_tagliate`, r. 223-229) usa `fissa=d.blocco_pozzo`
     della prima: i nomi `anticipa/<id>` sono gli stessi, perché le due chiamate di `anticipa` usano lo stesso `f`.
3. **La misura (b) con 3 semi si può fare da fuori:** `compila_fpga` non espone il seme, ma la stessa porta
   `divisione=lambda g: DF.dividi_fpga(g, 8, seme=s)` lo passa a KaHyPar (`dividi_fpga.py` r. 58, 217).
4. **La prova di uguaglianza si può fare come scritta:** `Interprete.R` e `Interprete.M` sono dizionari pubblici
   (`interprete.py` r. 30-31), lo stato a caso e gli stati scelti si mettono da fuori, e lo stesso interprete si può
   riusare per tutti i semi (niente preparazione per seme). L'unico ingresso è `reset` (`in %0 reset 1`), l'unica uscita
   `io_vivo`: il "reset a 0" del piano è giusto. 945 memorie, piccole.
5. **I numeri del piano tornano:** `python3 -I stima.py` dà 619-625, 451-491, 34.865 → 20.165 (−42 %), 35.576 → 8.696 B,
   35.840 → 8.960 B; il totale della tabella 0,5 + 3 + 4 + 4 + 3 + 8 = 22,5 h ("circa 22 h"); 1,37 µs è
   `fase3a/RISULTATI.md` r. 50.
6. **B2 regge per `mbus`, non per `sbus`, come scritto:** `forma.py`: `mbus` 128 gruppi su 128 sono `16m … 16m+15`, 1
   selettore per livello ai livelli 1-4; `sbus` 0 gruppi su 16 consecutivi (per esempio `[0, 1, 2, 3, 66, 67, …]`).
7. **Il vincolo "nessun file del compilatore, del motore e dell'interprete cambia" regge** per tutti i passi 1-6
   (avvolgere da fuori come `albero_contatori.py` r. 56-78), tranne quello che il piano stesso mette fuori (B4).

## Rilievi

### MEDIO 1 — lr10 "con A2" non è una misura: è il 64 core per una costante, e il piano non scrive questa ipotesi

- Piano sez. 3: si confrontano i margini "per il 64 core e per lr10 (byte di lr10 da quelli del 64 core come nella fase
  3a, R5)"; sez. 7: "t_x a 8 FPGA e margini, per il 64 core e per lr10, oggi e con A2".
- Codice: `otto.py` r. 198-201: t_x di lr10 = a + f × b, con f = 3,32 fisso e b dai byte **del 64 core**. Con A2 i byte di
  lr10 scendono quindi del 42 % per costruzione: si suppone che anche in lr10 i contatori stretti siano il 45 % delle
  parole, come nel 64 core.
- Perché pesa: nel giro 1 (`01-plan-eng-review.md` r. 33) il margine di lr10 nel caso pesante passa **da 0,16 a 1,16**
  con A2, cioè sopra la soglia di 1. Tutto quel salto viene da questa ipotesi. I 2.048 contatori di `mbus` sono una
  struttura del 64 core (uno per ID del bus di memoria, un albero a indice), e lr10 non ha FNX-IR: quanti ne ha non si
  può sapere qui.
- Il piano, in "NON verificato", elenca k 80, il rumore e t_x vero, ma non questa ipotesi.
- Non è ALTO perché il piano dice già che i byte di lr10 vengono dal 64 core (R5, STIMATO nella fase 3a): manca la
  frase, non c'è una misura falsa.
- Come si sistema: aggiungere a "NON verificato" che il guadagno di A2 su lr10 è supposto, e dare lr10 con A2 come
  intervallo: da "A2 non toglie niente a lr10" (t_x di lr10 di oggi) a "stessa parte di contatori del 64 core". Così a
  Mirco arriva anche il caso peggiore.

### MEDIO 2 — La regola dice come si confronta un caso, non come si arriva al verdetto "A2 tiene"

- Piano sez. 3: "A2 tiene se il margine con A2 è più alto di quello di oggi nel caso pesante e non più basso di più del
  rumore nel caso leggero", su 64 core e lr10, k 80 e k 96, 250 e 375 MHz; il passo 4 ha anche (a) o (b), con o senza
  spostamento. Sono 2 × 2 × 2 × 2 = 16 confronti per caso (8 senza la frequenza, che non cambia il verdetto: Confermati
  1). Il piano non dice se devono tenere tutti, o quale conta (per esempio k 96 con spostamento, che è il VCPL di
  `dati.txt`), né con quale divisione per A2. B1 ("se ... i margini scendono") ha lo stesso buco: tutti o uno?
- Prova che il caso misto succede davvero: con i numeri misurati del giro 1 (`01-plan-eng-review.md` r. 100-103,
  divisione (b), k 96, 250 MHz) il margine sale nel caso pesante (64 core 1,07 → 1,21; lr10 0,17 → 1,03) e **scende** nel
  caso leggero del 64 core (1,47 → 1,39, −5,4 %). Se −5,4 % è "più del rumore" dipende da un numero che il piano non ha
  ancora, e con quale peso contino k 80 e lr10 non è scritto. Così la scelta resta a chi scrive i risultati.
- Il rumore è definito solo come "differenza fra i semi di KaHyPar" sulla (b). Per la (a) (divisione fissa, nessun seme)
  il piano non dice quale rumore si usa. Il giro 1 mostra che con la stessa divisione le FPGA 1, 2, 4 cambiano del
  14-21 % (`01b` rilievo 1). Usare per la (a) il rumore della (b) va bene (è più largo), ma va scritto.
- Come si sistema, con una riga: "A2 tiene se la regola vale in tutti i casi con spostamento (k 80 e k 96, 64 core e
  lr10) con la divisione migliore fra (a) e (b); senza spostamento si stampa e basta. Il rumore è la differenza più
  grande fra i 3 semi della (b), in margine, e vale anche per la (a). Se un caso è contro, si scrive con il numero e si
  passa a B1/B2."

### BASSO 1 — Il primo contatore non si chiama `count_0`

- Piano sez. 2: "in ordine di indice nel nome (`count_0`, `count_1`, ...)". Nel FNX-IR (`grep`): `reg %1440
  ldut/mbus/.../tl2axi4/count 1 0` e `reg %928 ldut/sbus/.../tl2axi4/count 1 0`; `count_0` non esiste.
- Un programma che legge l'indice con `count_(\d+)` perde quel contatore: `mbus` avrebbe 2.047 contatori, il gruppo 127
  da 15 bit e tutti i gruppi spostati di uno (il piano accetta i gruppi corti, quindi non si fermerebbe), e B2 non
  troverebbe più i sotto-alberi (`forma.py` li trova solo con `count` = indice 0).
- Come si sistema: scrivere "`count` è l'indice 0", e un controllo: in ogni bus gli indici da 1 bit sono 0 … n−1 tranne
  quelli larghi (`sbus`: 64 e 65), senza buchi.

### BASSO 2 — Il passo 5 deve dare a `otto.py` e `otto.awk` anche il VCPL, non solo la matrice

- Piano sez. 3: "il VCPL dalla compilazione"; passo 5: "`otto.py` e `otto.awk` leggono la matrice vera (opzione nuova)".
- Codice: `otto.py` r. 175-189 e 214-220 prendono il VCPL da `fase2/numeri/dati.txt` (righe `64core-F8-k80` 6.084 e
  `64core-F8-k96` 5.135); `prova_otto.sh` r. 44-45 fa lo stesso per `otto.awk` (`-v dati=$DATI`). La sez. 6 vieta di
  cambiare i file della fase 2. Senza un ingresso per il VCPL, i margini "con A2" userebbero il VCPL di oggi.
- Come si sistema: nel passo 5 scrivere "matrice **e VCPL** come opzione, in tutti e due i modi", e un caso a mano con
  un VCPL diverso da 5.135.

### BASSO 3 — Le corse sono circa 20, non 10

- Piano passo 4: "k 80 e k 96; oggi e con A2; (a) e (b). Per il rumore, (b) con 3 semi ... circa 10 corse"; poi "ogni
  corsa con e senza lo spostamento". Conto: per ogni k, oggi 1 + A2 (a) 1 + A2 (b) 3 = 5, per 2 k = 10, per 2
  (spostamento) = **20** corse da 12-15 min = 4-5 h di macchina, non 2-3 h.
- Si può tornare a circa 10: la divisione non dipende da k né dallo spostamento (è fatta prima: `compila_fpga.py`
  r. 210-229), e uno stesso processo può tenere il VCPL prima e dopo `sposta_piu_lente` (r. 276) avvolgendolo da fuori.
  Basta scegliere e scrivere il numero giusto.

### BASSO 4 — B3 dice che il passo 4 misura già i registri stretti, ma il passo 4 non lo stampa

- Piano sez. 5 B3: "Il passo 4 misura già quante parole sono di registri stretti, quindi si sa prima quanto vale".
- Piano sez. 4 passo 4: `misura.py` "stampa `info['coppie']`, il VCPL di ogni FPGA, le parole dei contatori e il tempo".
  Le parole dei registri stretti (non contatori) non ci sono. `info['coppie']` conta caselle per coppia, senza larghezza
  (`compila_fpga.py` r. 279-282).
- Come si sistema: aggiungere a `misura.py` le parole per coppia dei registri sotto 16 bit (dai nomi delle caselle, come
  fa `albero_contatori.py` r. 96-105).

### BASSO 5 — "Uno spostamento di un bit si vede sempre" vale solo se il contatore a 1 passa da tutti i 16 posti

- Piano passo 3: "a ogni seme, per ogni registro nuovo, un contatore a 1 e gli altri a 0, così uno spostamento di un
  bit si vede sempre".
- Logica: con un solo 1 al posto p, uno scambio dei bit i e k nel `concat` cambia il risultato solo se p è i o k. Se p è
  scelto a caso, un errore su una coppia precisa si vede con probabilità 2/16 per seme: 1 − (14/16)^20 ≈ 93 % in 20 semi.
  Se p = seme mod 16, con 20 semi si passa da tutti i 16 posti e si vede sempre.
- Non è più grave perché il "controllo diretto" del passo 3 prende sempre i due mutanti. Come si sistema: scrivere
  "p = seme mod 16" (o 16 giri, uno per posto).

### BASSO 6 — I controlli che fermano `impacchetta.py` non hanno un caso che li faccia scattare, e uno si contraddice

- Piano sez. 2: "Controlli che fermano il programma: nessun contatore `interno`, nessuno usato come next diretto, uscita
  o scrittura di memoria, larghezza 1, ordine topologico". Passo 3: il caso a mano ha 17 contatori finti, tutti buoni.
  Nessun caso prova che un controllo scatta (il giro 1, D7, chiedeva anche un contatore letto da un `next` e uno da
  un'uscita). Sul 64 core nessun controllo scatta (giro 1, Confermati 3), quindi un controllo rotto non si vedrebbe mai.
- "larghezza 1" come controllo che ferma contraddice "I due contatori da 4 bit restano come sono": i 2 contatori da 4
  bit di `sbus` (`count_64`, `count_65`) fermerebbero il programma. Va scritto "si prendono solo quelli da 1 bit".
- Come si sistema: un FNX-IR piccolo per ogni controllo, che deve fermare il programma con il suo messaggio.

## Aperti (non provati da me)

- La compilazione a k 80 del FNX-IR impacchettato: nessuno l'ha fatta.
- Quanto vale il rumore di KaHyPar (3 semi) rispetto alle differenze di A2.
- Il programma compilato a 8 FPGA dal FNX-IR impacchettato non è eseguito (`prova_rocket_cpp.py --F`): per una misura
  di parole e VCPL basta; per mettere A2 nel compilatore vero servirà (il piano lo dice, sez. 6).
- B1 "come passo del compilatore": per un chip nuovo non c'è una "divisione di prima"; la forma possibile è "dividere sul
  FNX-IR prima dell'impacchettamento, poi impacchettare e compilare con `fissa`". Il piano lo passa al thread del
  compilatore, quindi va bene; lo segnalo solo perché la frase va scritta così.

## Risposte brevi alle domande

- I rilievi del giro 1 sono chiusi? **Sì**, tutti nel testo (tabella sopra); BASSO 6 del giro 1 solo in parte (qui BASSO 6).
- La regola nuova è giusta e misurabile? **Sì per un caso**, con la formula di `otto.py`; **no per il verdetto**: manca
  come si mettono insieme i casi e quale rumore vale per la (a) (MEDIO 2). In più lr10 con A2 è un'ipotesi (MEDIO 1).
- Prova di uguaglianza e due divisioni si possono fare come scritte? **Sì.** `fissa` con tutti i pozzi e l'abbinamento
  di `anticipa/<id>` funzionano, e un abbinamento sbagliato fra memorie in FPGA diverse ferma `dividi_fpga` (Confermati 2).
  Il seme della (b) si passa con `divisione=`. L'interprete permette stato e riuso da fuori.
- Le stime reggono? **Sì** per parole, istruzioni, ore di lavoro; le ore di macchina sono circa il doppio se si fanno
  tutte le corse scritte (BASSO 3).
- Manca qualcosa di serio? **No** di grado CRITICO o ALTO. Mancano due frasi di grado MEDIO (lr10, verdetto) e sei
  correzioni BASSE.

## Passo 0 — Sfida dello scopo

- **Cosa c'è già:** `fnx.py` (lettore stretto, nomi ripetuti fermati), `interprete.py` (stato da fuori),
  `compila_fpga.py` (`divisione=`, `info['coppie']`), `dividi_fpga.py` (`fissa`, `seme`), `albero_contatori.py` (come
  si avvolge da fuori), `otto.py`/`otto.awk`/`prova_otto.sh` (conto a 8 FPGA in due modi), `stima.py`.
- **Minimo che serve:** `impacchetta.py`, `uguali.py`, `misura.py`, l'opzione matrice + VCPL nel conto. Niente da tagliare.
- **Complessità:** file nuovi 3 (`impacchetta.py`, `uguali.py`, `misura.py`), file cambiati 3 (`otto.py`, `otto.awk`,
  `prova_otto.sh`), più `RISULTATI-A2.md`: 7 file, 0 classi o servizi nuovi → sotto la soglia (8 file o 2 servizi): la
  parte B della skill si salta.
- **Ricerca:** nessun modello nuovo di architettura, infrastruttura o concorrenza → "Search unavailable — proceeding
  with in-distribution knowledge only" (e non serviva).
- **TODOS.md:** non c'è nel repo.
- **Completezza:** con 20 semi in un interprete riusato la prova costa minuti: va bene fare tutto.
- **Distribuzione:** nessun artefatto da pubblicare (programmi di misura nel repo).
- **Risultato del passo 0:** scope accepted as-is.

### Righe di realtà

| Premessa | Fonte | Esito |
| --- | --- | --- |
| FNX-IR uguale alla fase 2 | `sha256sum` → `cc58e7341675cf68` | vero |
| una casella per (registro, parola) | `compila_fpga.py` r. 236-241, 279-282 | vero |
| 2.240 da 1 bit, 2 da 4 bit, init 0 | `grep '^reg .*tl2axi4/count'` | vero |
| ordine `count_0, count_1, ...` | `grep`: il primo è `count` | falso (BASSO 1) |
| gruppi pieni 128 × 16 e 12 × 16 | conto sui nomi | vero |
| `fissa` vuole tutti i pozzi | `dividi_fpga.py` r. 187-191 | vero |
| abbinamento `anticipa/<id>` per ordine | `anticipa.py` r. 87-92, `dividi_fpga.py` r. 90, 189 | vero, e si controlla da solo |
| seme della (b) | `dividi_fpga.py` r. 58, 217; `compila_fpga.py` r. 214-215 | si fa con `divisione=` |
| `--senza-sposta` | `misura_fra_fpga.py` r. 29 | vero |
| stato da fuori nell'interprete | `interprete.py` r. 30-31 | vero |
| `mbus`: livelli 1-4 = 16 consecutivi | `forma.py` | vero (128/128) |
| `sbus`: ordine da cambiare | `forma.py` | vero (0/16) |
| 2 istruzioni per `extract`, circa 30 per `concat` | `legalizza.py` r. 396-409 | vero |
| numeri di `stima.py` | `python3 -I stima.py` | vero |
| circa 10 corse | conto del passo 4 | falso, 20 (BASSO 3) |
| B3 misurato dal passo 4 | passo 4 del piano | falso (BASSO 4) |
| VCPL dalla compilazione nel conto | `otto.py` r. 175-189 | manca l'ingresso (BASSO 2) |
| byte di lr10 con A2 | `otto.py` r. 198-201 | non verificato (MEDIO 1) |
| k 80 compila con A2 | nessuna corsa | non verificato |
| rumore di KaHyPar | nessuna corsa | non verificato |

REALITY: premise-table finding 20 premesse, 3 false, unverified=3 docs/rtl-fpga/fase3a/a2/PIANO-A2.md:18
REALITY: already-done pass git fetch: nessun commit nuovo su A2, compilatore o conto; nessun revert docs/rtl-fpga/fase3a/a2/PIANO-A2.md:1
REALITY: surface-check pass `--senza-sposta`, `divisione=`, `fissa=`, `seme=`, `Interprete.R/M` esistono lab/rtl-fpga/fase2/analisi/misura_fra_fpga.py:29
REALITY: binding-decisions pass nessuna decisione registrata sul ramo; il piano rispetta CLAUDE.md (niente file della fase 2 toccati) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:154
REALITY: numbers finding numeri rifatti: parole e ore tornano, corse 20 non 10 docs/rtl-fpga/fase3a/a2/PIANO-A2.md:122
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/fase3a/a2/PIANO-A2.md:1
REALITY: pr-count pass nessuna pull request prevista (lavoro sul ramo, push solo dopo i giri) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:128

`gstack-plan-reality check --phase eng --root .` → `PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=3 verdict=complete`

## Sezione 1 — Architettura

- Confini: tutto da fuori (trasformazione del FNX-IR prima del compilatore, misura che avvolge `compila_fpga`, conto con
  un'opzione nuova). Nessun file del compilatore cambia. Bene.
- Flusso dei dati:

```
rocket.fnx ──► impacchetta.py ──► rocket-a2.fnx ──► uguali.py (interprete, 20 semi) ──► UGUALI / DIVERSI
     │                                  │
     │                                  ├─► misura.py (a): compila_fpga(divisione = fissa(divisione di oggi, D per memoria))
     │                                  └─► misura.py (b): compila_fpga(divisione = KaHyPar seme 1, 2, 3)
     └─► misura.py "oggi" ───────────────────────────────► matrice 8×8 + VCPL per FPGA (k 80, 96; con/senza spostamento)
                                                                   │
                                                otto.py / otto.awk (matrice + VCPL) ──► t_x, margini 64 core e lr10
                                                                   │
                                                          regola sez. 3 ──► A2 tiene / B1 / B2 / B3
```

- Guasto realistico per strada nuova: la (a) con un abbinamento sbagliato → si ferma da sola (Confermati 2); la regola
  che non dà un verdetto unico (MEDIO 2); lr10 che sembra migliorare per costruzione (MEDIO 1).
- Due forme (design twice): il piano non crea un modulo con un'interfaccia che altro codice chiama (sono programmi di
  misura): la parte non si applica.
- Le otto bandierine rosse: "lista tenuta a mano" (8) per il nome dei contatori (`CONTATORE = 'tl2axi4/count'` in
  `albero_contatori.py` r. 31 e il nome scelto in `impacchetta.py`): il piano la chiude mettendo `tl2axi4/count` nel nome
  nuovo; nessun'altra bandierina.
- Rilievi: MEDIO 1, MEDIO 2. Disposizioni: D1, D2 (deciso da Claude, da rivedere).

## Sezione 2 — Qualità

- Organizzazione: un programma per passo, come la fase 2. Nessun codice da mettere in comune (nessun secondo chiamante
  provato).
- Casi limite ed errori: BASSO 1 (nome `count`), BASSO 6 (controlli senza prova, "larghezza 1"). Disposizioni: D3, D8.

## Sezione 3 — Prove

Quadro delle prove (Legend: ★★★ comportamento + bordi + errori | ★★ caso buono | ★ fumo):

```
CODE PATHS                                         USER FLOWS
[+] a2/impacchetta.py (nuovo)                      [+] misura e decisione
  ├── gruppi per bus, ordine per indice              ├── [GAP] verdetto unico dalla regola (MEDIO 2)
  │   ├── [GAP] `count` = indice 0 (BASSO 1)          ├── [GAP] lr10 con A2 come intervallo (MEDIO 1)
  │   └── [★★ piano] gruppo pieno + gruppo da 1      └── [★★ piano] (a) e (b) misurate tutte e due
  ├── controlli che fermano
  │   └── [GAP] un caso per controllo (BASSO 6)
  └── nome nuovo unico   [★★★ fnx.py r. 57, già c'è]
[+] a2/uguali.py (nuovo)
  ├── [★★★ piano] stato a caso, reset 0, 20 semi, mutanti, controllo diretto
  └── [GAP] posto del contatore a 1 = seme mod 16 (BASSO 5)
[+] a2/misura.py (nuovo)
  ├── [★★ piano] matrice, VCPL per FPGA, parole contatori
  └── [GAP] parole dei registri stretti per B3 (BASSO 4)
[+] conto/otto.py + otto.awk (cambiati)
  └── [GAP] VCPL come ingresso + caso a mano con VCPL ≠ 5.135 (BASSO 2)

COVERAGE: 4/9 strade con una prova nel piano | GAPS: 5 (0 E2E, 0 eval)
```

Prove da aggiungere (proposte, non scritte):
- `uguali.py`: caso a mano dei controlli. Value: protects=impacchetta si ferma su interno/next/uscita/memw; fails_when=un
  controllo è tolto o rotto; why_new=sul 64 core nessun controllo scatta; seam=none; no_claim=altri chip veri
- `prova_otto.sh`: VCPL dato. Value: protects=margini con il VCPL di A2; fails_when=il conto legge ancora dati.txt;
  why_new=oggi il caso a mano usa solo 5.135; seam=none; no_claim=matrice vera
- controllo degli indici in `impacchetta.py`. Value: protects=tutti i contatori da 1 bit nei pacchi; fails_when=`count`
  senza suffisso perso; why_new=il caso a mano usa nomi finti; seam=none; no_claim=altri chip
- Prove da togliere: nessuna.

Test Plan (NON SALVATO: il compito vieta altri file; percorso della skill
`/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-<data>.md`):

```
# Test Plan
Generated by /plan-eng-review on 2026-12-21
Branch: claude/agenti
Branch-Source: git-raw
Repo: Mircoguidetti/fenvix
## Affected Pages/Routes
- nessuna pagina: programmi di misura in lab/rtl-fpga/fase3a/a2/ e conto/
## Key Interactions to Verify
- impacchetta.py sul 64 core: 140 pacchi (128 mbus, 12 sbus), `count` dentro il pacco 0 di ogni bus
## Edge Cases
- gruppo corto, interno, next diretto, uscita, memw, contatori da 4 bit esclusi
  Value: protects=i controlli di impacchetta; fails_when=un controllo non scatta; why_new=nessun caso sul 64 core; seam=none; no_claim=altri chip
## Critical Paths
- uguali.py: 20 semi, stati con un 1 al posto seme mod 16, mutanti presi
  Value: protects=stesso circuito ciclo per ciclo; fails_when=bit spostato nel concat o nell'extract; why_new=prova nuova; seam=none; no_claim=programma compilato non eseguito
- misura (a) e (b) + conto con matrice e VCPL
  Value: protects=la decisione sui margini; fails_when=si usa il VCPL di dati.txt; why_new=passo nuovo; seam=none; no_claim=lr10 non misurato
## Tests to Retire
- none
## Pending Decisions
- none (D1-D8 decisi da Claude, da rivedere)
```

## Sezione 4 — Prestazioni

- Memoria: compilazione 4,7-5,7 GB (giro 1, MISURATO), una alla volta; interprete `generato` 8,8 GB, `tabella` 1,2 GB:
  il piano lo dice. Nessun rilievo.
- Tempo: BASSO 3 (20 corse, 4-5 h di macchina; si può dimezzare riusando la divisione).
- Istruzioni in più: confermate (3 % e 1,6 %, massimo).

## Voce esterna

Running the outside voice automatically (standard step). Disable: `gstack-config set codex_reviews disabled`.
Outside voice unavailable: Codex non installato (`CODEX_MODE: not_installed`); l'agente `Plan` dello strumento Agent
non c'è in questa sessione. Fix: installare Codex, o lanciare la revisione da una sessione con lo strumento Agent.
Continuing to planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)

## Registro delle decisioni (tutte "deciso da Claude, da rivedere"; nessuna rientra nei casi 1-5 di CLAUDE.md)

| ID | Rilievo | Scelta presa (la raccomandazione) | Stato |
| --- | --- | --- | --- |
| D1 | MEDIO 1 | A) scrivere l'ipotesi su lr10 in "NON verificato" e dare lr10 con A2 come intervallo | approvato (auto) |
| D2 | MEDIO 2 | A) una riga per il verdetto: tutti i casi con spostamento, divisione migliore fra (a) e (b), rumore della (b) anche per la (a) | approvato (auto) |
| D3 | BASSO 1 | A) `count` = indice 0 e controllo degli indici senza buchi | approvato (auto) |
| D4 | BASSO 2 | A) VCPL come ingresso di `otto.py`/`otto.awk` e caso a mano | approvato (auto) |
| D5 | BASSO 3 | A) scrivere 20 corse o riusare la divisione per k e spostamento (circa 10) | approvato (auto) |
| D6 | BASSO 4 | A) `misura.py` stampa le parole dei registri stretti | approvato (auto) |
| D7 | BASSO 5 | A) posto del contatore a 1 = seme mod 16 | approvato (auto) |
| D8 | BASSO 6 | A) un caso per controllo; "si prendono solo quelli da 1 bit" | approvato (auto) |

Approval readiness: PASS (D1-D8, risposte: auto-decisione autorizzata dal compito, "deciso da Claude, da rivedere").

## NOT in scope

- Mettere A2 nel compilatore vero: lavoro del thread del compilatore (sez. 6).
- B4 (albero solo nella FPGA dei contatori): cambia il compilatore, serve un piano e il sì di Mirco.
- Eseguire il programma compilato (`prova_rocket_cpp.py --F`): non serve a una misura di parole e VCPL.

## What already exists

- `albero_contatori.py`: il modo di avvolgere `compila_fpga` da fuori (si riusa per `misura.py`).
- `dividi_fpga(fissa=, seme=)` e `compila_fpga(divisione=)`: le due divisioni senza cambiare il compilatore.
- `fnx.py`: nomi ripetuti già fermati. `interprete.py`: stato da fuori. `otto.py`/`otto.awk`/`prova_otto.sh`: conto in due modi.

## Failure modes

| Strada nuova | Guasto realistico | Prova o errore nel piano | Si vede? |
| --- | --- | --- | --- |
| impacchetta | `count` senza suffisso perso | no → BASSO 1 | silenzioso (gruppo da 15 accettato) |
| impacchetta | controllo rotto | no → BASSO 6 | silenzioso sul 64 core |
| misura (a) | abbinamento D sbagliato | sì, `dividi_fpga` r. 189 | si ferma |
| conto | VCPL di oggi al posto di quello di A2 | no → BASSO 2 | silenzioso |
| conto lr10 | guadagno di A2 supposto | no → MEDIO 1 | silenzioso |
| decisione | casi misti | no → MEDIO 2 | si vede, ma senza regola |

Critical gaps (nessuna prova, nessun errore, silenzioso e che blocca): 0. I guasti silenziosi sopra hanno un rimedio
semplice deciso (D1-D4, D8) e nessuno dà un numero sbagliato senza che il resto del piano lo possa vedere, tranne MEDIO
1, che è un'etichetta.

## Parallelizzazione

Sequential implementation, no parallelization opportunity (una macchina, una corsa pesante alla volta).

## Implementation Tasks

Synthesized from this review's findings. Each task derives from a specific finding above.

- [ ] **T1 (P2, human: ~20min / CC: ~5min)** — piano — scrivere l'ipotesi su lr10 e l'intervallo
  - Surfaced by: Sezione 1 — MEDIO 1
  - Files: docs/rtl-fpga/fase3a/a2/PIANO-A2.md
  - Verify: rilettura
- [ ] **T2 (P2, human: ~20min / CC: ~5min)** — piano — una riga per il verdetto e il rumore della (a)
  - Surfaced by: Sezione 1 — MEDIO 2
  - Files: docs/rtl-fpga/fase3a/a2/PIANO-A2.md
  - Verify: rilettura
- [ ] **T3 (P3, human: ~30min / CC: ~5min)** — piano — BASSO 1-6 nel testo (count, VCPL, corse, B3, seme mod 16, controlli)
  - Surfaced by: Sezioni 2-4
  - Files: docs/rtl-fpga/fase3a/a2/PIANO-A2.md
  - Verify: rilettura

JSONL dei lavori: NON SALVATO (il compito vieta altri file). Righe:
`{"id":"T1","priority":"P2","component":"piano","title":"ipotesi lr10","source_finding":"MEDIO 1","effort_human":"~20min","effort_cc":"~5min","files":["docs/rtl-fpga/fase3a/a2/PIANO-A2.md"]}`,
`{"id":"T2","priority":"P2","component":"piano","title":"verdetto unico","source_finding":"MEDIO 2","effort_human":"~20min","effort_cc":"~5min","files":["docs/rtl-fpga/fase3a/a2/PIANO-A2.md"]}`,
`{"id":"T3","priority":"P3","component":"piano","title":"BASSO 1-6","source_finding":"BASSO 1-6","effort_human":"~30min","effort_cc":"~5min","files":["docs/rtl-fpga/fase3a/a2/PIANO-A2.md"]}`.

### Unresolved decisions

Nessuna (D1-D8 decise da Claude, da rivedere).

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY: ... verdict=complete`), 3 unverified premises
- Architecture Review: 2 issues found (MEDIO 1, MEDIO 2)
- Code Quality Review: 2 issues found (BASSO 1, BASSO 6)
- Test Review: diagram produced, 5 gaps identified (BASSO 1, 2, 4, 5, 6)
- Performance Review: 1 issue found (BASSO 3)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user (TODOS.md non c'è; i lavori sono correzioni del piano)
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (non installato; agente `Plan` non disponibile)
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: 8/8 = risposte che scelgono l'opzione completa / risposte con completezza

Giri: questo è il giro 2. Giro 1: `01` 2 ALTO, 3 MEDIO, 6 BASSO; `01b` 1 ALTO, 3 MEDIO, 4 BASSO. Giro 2 (questo):
0 CRITICO, 0 ALTO, 2 MEDIO, 6 BASSO → **PULITO**. I MEDIO e i BASSO vanno corretti o scritti con il motivo, e la
correzione ripassa da un revisore nuovo (regola di `CLAUDE.md`).

## Review Log (NON SALVATO — il compito vieta file fuori da questo)

PERSIST: ~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-21T19:00:00Z","status":"issues_open","unresolved":0,"critical_gaps":0,"issues_found":7,"mode":"FULL_REVIEW","commit":"983c2af0"}'

## Suppressed findings

- (confidenza 4) Il rumore della (b) con soli 3 semi può essere stretto; senza misura non è un rilievo.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`/codex`) | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (non salvato; giro 1 non registrato) | ISSUES OPEN (non salvato) | 7 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; agente `Plan` non disponibile), nessun rilievo.
- **VERDICT:** nessuna revisione CLEAR nel registro di gstack (questa non è salvata); per la regola di `CLAUDE.md` l'esito
  del giro è PULITO (0 CRITICO, 0 ALTO). eng review required

NO UNRESOLVED DECISIONS
