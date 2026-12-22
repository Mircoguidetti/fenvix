# plan-eng-review di `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` v4 (revisore, giro 4, 21/12/2026)

Bersaglio fisso: il piano `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` v4 (commit `de9e75ec`, HEAD `de9e75ec`, ramo
`claude/agenti`, sha256 del file `b96bf55bd81cc526...`), con i dati e il codice che cita. Revisore: un'istanza di Claude
lanciata dalla sessione principale, con i file e la domanda. Ho letto i rapporti del giro 3 (`03-plan-eng-review.md`,
`03b-revisore-esterno.md`), perché il compito chiede di controllare che i loro rilievi siano chiusi.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO o rifatto da me, programmi e uscite in `/tmp/a2-rev4/`):**
  - impronta del FNX-IR: `sha256sum /tmp/a2/c64/rocket.fnx` → `cc58e7341675cf68`, come dice il piano (r. 6);
  - margine leggero di A2 nella divisione (b), con lo spostamento, dai dati del prototipo del giro 1
    (`/tmp/a2-rev1/pacco-k96-sposta.txt`, `pacco-k96.txt`) e con la formula di `/tmp/a2-est2/margini.py` (= `otto.py`,
    PCIM diretto): **al più 1,392** a 250 MHz, contro **1,469** di oggi con lo spostamento (`leggero_b.py`,
    `leggero_b.txt`). È un limite superiore: lo scrittore più carico è almeno la FPGA 0 (7.808 B, tutte le sue 7 coppie
    sono nel file) e il lettore più carico almeno la media (20.252 × 2 / 8 = 5.063 B);
  - tempi delle corse (`tempi.txt`): fase 2, k 96 con lo spostamento: `dividi 596 s, compila 685 s, in tutto 1331 s`;
    senza: `dividi 557 s, compila 548 s`; k 80: `dividi 583 s, compila 595 s, 1229 s`; prototipo A2 (b) con lo
    spostamento: `dividi 281 s, compila 426 s, in tutto 743 s`;
  - conti del piano: 64 + 128 = 192 contatori da 1 bit in `sbus`, 4 + 8 = 12 registri; 24 − 2 = 22 corse;
    C(6,3) = 20, quindi "1 volta su 20" è giusto per un caso.
- **Verificato nel codice:** `fnx.py` r. 103-105 (ogni argomento di `op` deve essere già definito: "non ancora definito
  (ordine topologico)"), `dividi_fpga.py` r. 53-55 (`chiave` per nome) e r. 184-191 (`fissa` vuole tutti i pozzi:
  registri, memorie, uscite, r. 68), `compila_fpga.py` r. 194-229 (`divisione=` già fatta, controllo dell'impronta, X1
  voce B rifatta con `fissa`), `otto.py` r. 134-147 (leggero = `lo`, pesante = `hi` del PCIM diretto),
  `prova_otto.sh` r. 56-58 (caso a mano di oggi con VCPL 5.135).
- **NON verificato:** nessuna compilazione rifatta da me (non serviva per provare i rilievi); i semi 2 e 3 di oggi in
  (b) (nessuno li ha compilati, quindi non so se il caso leggero (b) esce davvero "peggio": vedi MEDIO 1); k 80 con A2.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 1, BASSO 1.**

- I rilievi del giro 3 sono chiusi, tranne una parte di D2 (il caso finto con il contatore largo in mezzo, BASSO 1).
  Tabella sotto.
- Le correzioni non hanno rotto i conti: indici di `sbus`, 22 corse, 1 su 20, tempo dell'interprete, casi di prova dei
  controlli tornano.
- Il MEDIO: nella regola nuova, "nessun caso leggero è 'peggio'" si può leggere in due modi (solo nelle divisioni
  scelte, o in tutte e due le divisioni). Con i numeri già misurati, nella divisione (b) A2 è sotto oggi nel caso
  leggero (al più 1,392 contro 1,469), quindi le due letture possono dare verdetti diversi.

## Chiusura dei rilievi del giro 3

| Rilievo | Dove nel piano v4 | Chiuso? |
| --- | --- | --- |
| `03` MEDIO 1, `03b` MEDIO 1 (i): "migliore" secondo cosa | r. 111-112: il punto più basso più alto del caso pesante | sì |
| `03b` MEDIO 1 (ii): una divisione per circuito o una per tutti | r. 111: "per ogni circuito (oggi, A2) e ogni k" | sì |
| `03b` MEDIO 1 (iii): con o senza spostamento | r. 109: con lo spostamento | sì |
| `03b` MEDIO 1 (iv): quale t_x | r. 109-110: PCIM diretto | sì |
| `03` MEDIO 1: lr10 nel verdetto | r. 116: fuori dal verdetto | sì |
| `03` MEDIO 1: oggi (a) = oggi (b) seme 1 | r. 112-113 | sì |
| `03` BASSO 1, `03b` BASSO 3: buco di `sbus` | r. 53-58: indici controllati su tutti, posto nell'elenco da 1 bit | sì nel testo; **manca il caso finto con il largo in mezzo** (D2 del giro 3): BASSO 1 qui |
| `03` BASSO 2, `03b` BASSO 1: due tempi di macchina | r. 130 e 166: "5-7 h" in tutti e due | sì (il totale torna; una frase sul tempo di una corsa è imprecisa: nota sotto, non è un rilievo) |
| `03b` BASSO 2: velocità dell'interprete | r. 138-141: 1,5 cicli/s in `tabella`, circa 9 min | sì (800 / 1,54 = 519 s) |
| `03` BASSO 3: caso a mano del conto | r. 131: VCPL diverso da `dati.txt`, W, R_MAX, R medio diversi | sì |
| `03` BASSO 4, `03b` BASSO 4: casi dei controlli | r. 68-71, 149-151: `count` + `count_0`; topologico a `fnx.py` (vero, r. 105); padrone a `misura.py` con il suo caso | sì |
| `03` Confermati 6: una corsa per k risparmiata | r. 166-167: 22 corse | sì |

## Rilievi

### MEDIO 1 — "nessun caso leggero è 'peggio'" ha due letture, e con i numeri già misurati danno verdetti diversi

`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:105,111-115`

- Piano r. 105: "**Un caso** (k, chip, divisione, con o senza spostamento) dice 'A2 meglio' se il campo di A2 sta tutto
  sopra quello di oggi". Un caso, quindi, confronta A2 e oggi **nella stessa divisione**.
- Piano r. 111-115: "per ogni circuito (oggi, A2) e ogni k si sceglie, fra (a) e (b), la divisione [...]; A2 tiene se
  [...] il campo del caso pesante [...] con A2 sta tutto sopra quello di oggi e **nessun caso leggero** del 64 core è
  'peggio'".
- Lettura 1 (alla lettera, con la parola "caso" di r. 105): nessun caso leggero in nessuna divisione, (a) o (b), a k 80
  e a k 96, con lo spostamento. Lettura 2: solo nelle divisioni scelte alla riga prima.
- Numeri già misurati (`/tmp/a2-rev4/leggero_b.txt`), k 96, 250 MHz, con lo spostamento:
  - A2 in (b), prototipo del giro 1 (VCPL 5.838, spostamento non tenuto): margine leggero **al più 1,392**;
  - oggi in (b) con il seme 1 (= oggi (a)): **1,469**;
  - A2 in (a): 1,523-1,600 (senza spostamento, quindi con lo spostamento è uguale o più alto).
- Controesempio con i numeri: se i semi 2 e 3 di oggi danno nel leggero 1,40-1,46 (VCPL fra circa 5.170 e 5.390, cioè
  dentro il campo 5.135-5.376 già visto), il campo di oggi in (b) è [1,40; 1,47] e quello di A2 in (b) sta sotto
  1,392: in (b) il caso leggero è "peggio". Lettura 1: A2 **non tiene**, si va al piano B. Lettura 2: nel pesante A2
  sceglie (a) (1,338-1,406 contro al più 1,226 in (b)), e nel leggero (a) è "meglio" (1,523 contro 1,469): A2 **tiene**.
- Perché non è ALTO: con tutte e due le letture si finisce a usare la divisione (a): nella lettura 1 è il piano B1
  (r. 175-178), che "costa 0". Cambia l'etichetta del risultato che si porta a Mirco ("A2 tiene" o "A2 no, B1"), non
  la misura né il lavoro.
- Come si sistema (una frase, D1, **deciso da Claude, da rivedere**): "nessun caso leggero del 64 core è 'peggio' **fra
  le divisioni scelte sopra** (A2 nella sua, oggi nella sua); i casi dell'altra divisione si stampano e, se lì A2 è
  'peggio', si scrive (è il caso di B1)". Così la regola dice quello che B1 già presuppone.

### BASSO 1 — Il caso finto "con il contatore largo in mezzo" (D2 del giro 3) non è entrato nel passo 3

`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:56-58,147-148`

- Il giro 3 (D2, `03-plan-eng-review.md`, registro delle decisioni) aveva approvato tre cose: "posto nell'elenco da 1
  bit", "controllo dei buchi su tutti i contatori del bus" e "caso finto con il largo in mezzo". Le prime due sono a
  r. 53-58; la terza no.
- Piano r. 147-148: "un FNX-IR piccolo con 17 contatori finti da 1 bit (il primo si chiama `count`) e uno da 4 bit":
  non dice dove sta quello da 4 bit. Se sta in fondo (indice 17), un `impacchetta.py` che usa l'**indice nel nome** come
  16 n + j passa questo caso, e la prova di uguaglianza (passo 3) passa anche lei, perché il circuito resta uguale.
- Sul 64 core quell'errore dà in `sbus` 13 registri invece di 12 (il gruppo 4 con 14 bit, uno in più con i bit 192-193)
  e 7 parole in più (20.172 invece di 20.165): un numero quasi uguale, che nessun controllo del piano ferma.
- Che un programma scritto in modo naturale si allontani dai 140 lo mostrano i prototipi: `/tmp/a2-est1/packed-k96.txt`
  e `/tmp/a2-rev1/pacco-k96.txt` hanno "142 registri" contatori (128 + 14, padroni `{3: 128, 2: 14}` e `{0: 128, 5: 14}`),
  non i 140 del piano (non so con quale regola li abbiano fatti). Anche i numeri di (b) citati dal piano (r. 16-17:
  20.220-20.252 parole, VCPL 5.838-5.965) vengono da quei 142 registri: la differenza è piccola, ma va saputa.
- Come si sistema (D2): nel caso a mano, il contatore da 4 bit **in mezzo** (per esempio indice 3), e un controllo in
  `impacchetta.py` che sul 64 core i registri nuovi siano 128 + 12.

## Confermati (con prova)

1. **Indici di `sbus` (r. 53-58): giusti.** 0-63 e 66-193 da 1 bit = 64 + 128 = 192; a 16 per volta, 4 + 8 = 12
   registri, senza gruppi spezzati; "dopo `count_63` viene `count_66`" segue dal posto nell'elenco. Il controllo degli
   indici su tutti i contatori (0-193, larghi compresi) non ferma il 64 core vero.
2. **Ordine topologico a `fnx.py` (r. 70-71): vero.** `fnx.py` r. 103-105: ogni argomento di `op` deve essere già in
   `self.larghezze`, altrimenti `ErroreFnx("... non ancora definito (ordine topologico)")`; `leggi_testo` (r. 183)
   costruisce con le stesse funzioni.
3. **Padrone in `misura.py` (r. 59-61): fattibile.** `fissa` vuole la FPGA di ogni pozzo per nome (`dividi_fpga.py`
   r. 53-55, 184-191); i pozzi sono registri, memorie e uscite (r. 68), quindi per A2 serve la FPGA dei 140 registri
   nuovi (i `concat` e gli `extract` non sono pozzi). Il caso "due padroni" di r. 150-151 si fa scattare da `misura.py`.
4. **Oggi (a) con l'ordine di oggi = oggi (b) seme 1 (r. 112-113, 166-167): vero.** `compila_fpga` senza `divisione`
   fa KaHyPar con il seme 1 e poi X1 voce B con `fissa` (r. 212-229); (a) passa a `fissa` proprio quella divisione.
   Quindi 22 corse.
5. **Regola del verdetto, parti nuove:** il t_x del PCIM diretto esiste in `otto.py` con un leggero (`lo`) e un pesante
   (`hi`) anche con la matrice vera (R è uno solo, ma K, attesa e altro socket restano due capi: r. 136-137); "con lo
   spostamento" è il VCPL che la corsa dà, e quello senza esce da `vcpl_prima` (giro 3, Confermati 1).
6. **1 su 20 (r. 117-118): vero per un caso.** Con 3 contro 3 scambiabili, la probabilità che i 3 di A2 siano i 3 più
   alti è 1 / C(6,3) = 1/20. (Il verdetto chiede due k: per caso uscirebbe ancora meno spesso.)
7. **Velocità dell'interprete (r. 138-141): giusta.** 1,54 cicli/s misurati dal giro 3; 800 cicli / 1,54 = 519 s,
   circa 9 min.
8. **Caso a mano del conto (r. 131): chiude il buco del giro 3 e dell'apprendimento `prova-otto-p99-uguale-p50`.**
   Oggi il caso a mano usa 5.135 (`prova_otto.sh` r. 56-58); il piano chiede un VCPL diverso da `dati.txt` e W, R_MAX
   e R medio diversi.

## Aperti (non provati da me)

- Se nel caso leggero di (b) oggi con i semi 2 e 3 sta sopra 1,392: decide se il MEDIO 1 cambia davvero il verdetto.
  Lo dirà il passo 4.
- Nel campo di oggi in (b) il piano dice "il suo rumore è quello di (a)" per il seme 1. Se il campo (b) di oggi
  contiene i 3 punti di (a) più i semi 2 e 3, il suo punto più basso non può superare quello di (a), quindi oggi sceglie
  sempre (a) (o un pari). Non è un errore, ma il piano non lo dice; non ho un caso in cui cambi un verdetto.
- **Nota sul tempo (non è un rilievo):** r. 164-165 dice "circa 20-22 min con lo spostamento (fase 2: 1.229-1.331 s)", ma
  quei secondi contengono 583-596 s di KaHyPar (`tempi.txt`), che con la divisione riusata non si rifà; lo spostamento in
  sé aggiunge circa 140 s (a k 96 `compila` 548 s senza, 685 s con). Il totale del piano regge lo stesso: 22 ×
  (545-923 s + circa 140 s) = 4,2-6,5 h, più 6 divisioni da 345-405 s = 0,6-0,7 h, cioè 4,8-7,2 h contro "5-7 h".
- Rumore "+4,8 %" (r. 19): 5.314 / 5.058 = +5,1 %; 4,8 % è la differenza divisa per il numero più alto. Non cambia niente.

## Come ho seguito la skill

- Strumento Skill `gstack` (router, due volte) → `plan-eng-review`: letti per intero
  `~/.claude/skills/gstack/plan-eng-review/SKILL.md`, il preambolo `e9d45b034bd7` (`sections/preamble.md`) e
  `sections/review-sections.md` (1.788 righe, in tre letture: 1-450, 450-949, 950-1789).
- Porta di scelta del bersaglio: saltata, perché il bersaglio è dato con il percorso (eccezione 2 della skill).
- Avvio: `gstack-skill-start --skill plan-eng-review` eseguito (`SESSION_ID 408-1797881546-5d8542f7`). Le due istruzioni
  una tantum (aggiornamento di gstack 1.111.7.0 → 1.113.1.0, domanda sulla telemetria) non le ho eseguite: chiedono una
  risposta dell'utente o cambiano la macchina. **Deciso da Claude, da rivedere:** nessun aggiornamento, telemetria
  lasciata `off`.
- Contesto del cervello: "brain unreachable; no cache available", nessun digest. Ricerca web: Aside non c'è
  (`NEEDS_ASIDE: Linux`); non serviva (nessun modello nuovo di architettura, infrastruttura o concorrenza).
- Design doc e piano CEO: nessuno trovato. Offerta di `/office-hours`: **deciso da Claude, da rivedere:** B (revisione
  normale), perché il compito è questa revisione.
- Apprendimenti: 3 letti. Applicato: **"Prior learning applied: prova-otto-p99-uguale-p50 (confidence 8/10, from
  2026-12-21)"**: un caso a mano che usa gli stessi numeri del caso vero non scopre l'errore (Confermati 8, e lo stesso
  schema nel BASSO 1). `cross_project_learnings` non impostato: **deciso da Claude, da rivedere:** lasciato com'è
  (impostazione della macchina che non ho creato io).
- Storia: `git log` sui file nominati: `385b863c`, `ff6004ea`, `4db359b4`, `de9e75ec` per A2; nessun `revert`; nessun
  commit nuovo sul compilatore o sul conto dopo il giro 3. Niente `git fetch` (revisione solo in lettura).
- Passo 0 (con le righe di realtà), sezioni 1-4, voce esterna, decisioni finali e uscite richieste: sotto, in quest'ordine.
- Domande della skill (AskUserQuestion): nessuna inviata; ogni scelta prende la raccomandazione ed è segnata "deciso da
  Claude, da rivedere" nel registro delle decisioni. Nessuna rientra nei casi 1-5 di `CLAUDE.md` (correzioni di testo
  del piano, gratis e reversibili).
- Voce esterna della skill: **non disponibile** (`CODEX_MODE: not_installed`; il ripiego vuole lo strumento Agent con
  il tipo `Plan`, TaskStop e un timer in background, che questo sottoagente non ha). La skill vieta di sostituirlo con
  un altro fornitore. Il revisore esterno di `CLAUDE.md` lo lancia la sessione principale a parte: questo rapporto non
  lo sostituisce.
- Scritture: solo questo file nel repo, più i programmi e le uscite in `/tmp/a2-rev4/`. Non salvati, perché il compito
  vieta altri file: Test Plan, JSONL dei lavori, registro della revisione di gstack, apprendimenti, telemetria di fine.
  Sono scritti qui come "non salvato", con il comando in fondo (esito **Report-back** della skill).

## Copia del piano rivisto (immutata, come la vuole la skill)

Piano v4, commit `de9e75ec`, sha256 `b96bf55bd81cc526...`, dentro un blocco perché i suoi titoli non si mescolino con
quelli del rapporto.

````markdown
# A2: meno parole scambiate fra le FPGA per i contatori del 64 core (piano v4, 21/12/2026)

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
- **Gruppi:** per ogni bus, si mettono in ordine di indice **tutti** i suoi contatori: il primo si chiama `count`
  (senza numero) e vale come indice 0, poi `count_1`, `count_2`, ... Il programma si ferma se un indice manca o è
  doppio, guardando tutti i contatori del bus, anche quelli più larghi. Poi si tolgono quelli da più di 1 bit (nel
  bus `sbus` sono `count_64` e `count_65`) e i restanti si prendono a 16 per volta, nell'ordine: il bit j del
  registro n è il contatore da 1 bit numero 16 n + j **nell'elenco dei contatori da 1 bit** (quindi in `sbus` i
  registri sono 12, e dopo `count_63` viene `count_66`).
- **Padrone:** `impacchetta.py` non guarda la divisione. È `misura.py`, quando costruisce la divisione fissata (a),
  che mette il registro nuovo nella FPGA dei suoi 16 contatori e si ferma se i 16 non hanno lo stesso padrone (nel
  64 core ce l'hanno sempre: controllato dal revisore del giro 2). Nel 64 core i gruppi sono tutti pieni: 2.048 = 128 × 16 e 192 = 12 × 16. Il programma accetta anche un
  gruppo finale più corto, che diventa un registro più stretto.
- **Registro nuovo:** si chiama `<prefisso>/tl2axi4/count_pacco_<n>` e il bit j è il contatore numero 16 n + j. Il nome
  contiene `tl2axi4/count`, quindi `albero_contatori.py` lo conta ancora tra i contatori.
- **Valore iniziale e next:** valore iniziale = i 16 valori iniziali al loro bit; next = `concat` dei 16 next, con il
  bit 15 per primo.
- **Letture:** ogni lettura del vecchio contatore diventa `extract` del suo bit.
- **Controlli che fermano il programma:** nessun contatore da impacchettare è `interno` o è usato come next diretto,
  uscita o scrittura di memoria; indici completi e senza doppi. Ognuno di questi controlli ha un caso di prova che lo
  fa scattare (passo 3). L'ordine topologico (i `concat` dei next vanno dopo tutti i next) lo controlla già `fnx.py`
  quando si costruisce e si rilegge il FNX-IR nuovo.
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
- **Verdetto, una regola sola:**
  - si legge con lo spostamento della fase 2 (come la fase 2 a k 96) e con il t_x del modo PCIM diretto, che è quello
    scelto nella fase 3a;
  - per ogni circuito (oggi, A2) e ogni k si sceglie, fra (a) e (b), la divisione che ha il punto più basso più alto
    nel caso pesante del 64 core. Per oggi (a) con l'ordine di oggi e (b) con il seme 1 sono la stessa divisione, e
    il suo rumore è quello di (a);
  - A2 tiene se, a k 80 e a k 96, il campo del caso pesante del 64 core con A2 sta tutto sopra quello di oggi e nessun
    caso leggero del 64 core è "peggio". Altrimenti si va al piano B;
  - lr10 si stampa, come intervallo (sotto), ma non entra nel verdetto, perché i suoi byte non sono misurati.
  - Con 3 compilazioni contro 3, se A2 non cambiasse niente, "meglio" uscirebbe per caso 1 volta su 20 (revisore del
    giro 3): un "meglio" di poco va scritto con questo limite.
- **lr10 con A2 non è una misura:** il t_x di lr10 viene dai byte del 64 core per 3,32 (R5). Con A2 si dà quindi un
  intervallo: da "A2 non toglie niente in lr10" (byte di lr10 di oggi) a "A2 toglie la stessa parte del 64 core".
  Quanto vale davvero si sa solo con il FNX-IR di lr10, che oggi non c'è.

## 4. Lavori, in ordine, con la stima (senior, lavoro per lavoro)

| # | Lavoro | Stima | Perché |
| --- | --- | --- | --- |
| 1 | `a2/albero.py`: com'è fatto l'albero | fatto, 0,5 h | misura, sez. 1 |
| 2 | `a2/impacchetta.py` (sez. 2), con i suoi controlli | 3 h | circa 150 righe; un prototipo dei revisori esiste, ma si riscrive nel repo, con nomi e ordine dei bit fissati |
| 3 | `a2/uguali.py`: la prova che i due FNX-IR fanno la stessa cosa | 4 h | vedi sotto |
| 4 | Misura | 4 h di lavoro, circa 5-7 h di macchina | vedi sotto |
| 5 | Conto: `fase3a/conto/otto.py` e `otto.awk` leggono la matrice vera e il VCPL misurato (due opzioni nuove; senza, il conto di oggi resta com'è e il VCPL viene da `fase2/numeri/dati.txt`, che non si cambia) e rifanno t_x, margini, campi del rumore e lr10 | 4 h | i due modi devono dare gli stessi numeri; `prova_otto.sh` ha un caso a mano con un VCPL diverso da quelli di `dati.txt` e una matrice piccola in cui scrittore più carico, lettore più carico e lettore medio sono tutti diversi, così un errore che ignora le opzioni nuove fa fallire la prova |
| 6 | `RISULTATI-A2.md` e revisioni (gstack `review` completo + revisore esterno, fino a "pulito") | 8 h | 2-3 giri, come per la fase 3a |

**Passo 3, la prova di uguaglianza:**
- **Stato a caso, reset a 0:** l'unico ingresso del chip è il reset, e un reset a caso cancella lo stato a caso.
- **Semi e cicli:** 20 semi × 20 cicli; a ogni ciclo si confrontano tutti i registri (i contatori letti dai bit del
  registro nuovo), le memorie e le uscite.
- **Velocità e memoria (misure dei revisori):** il modo `tabella` usa circa 1,2 GB e va a circa 1,5 cicli al secondo,
  cioè circa 9 min per gli 800 cicli dei due FNX-IR; il modo `generato` va a 5-14 cicli al secondo ma usa circa 8,8 GB,
  quindi due insieme superano i 15 GB della macchina. Si usa `tabella`, oppure `generato` con un processo alla volta
  che salva lo stato di ogni ciclo e poi si confronta.
- **Controllo diretto:** per ogni contatore vecchio, l'`extract` che lo sostituisce legge lo stesso bit in cui il
  `concat` del next lo mette.
- **Stati scelti apposta:** al seme s, in ogni registro nuovo, il contatore al posto s mod 16 vale 1 e gli altri 0:
  con 20 semi ogni posto è provato almeno una volta, così uno spostamento di un bit si vede sempre.
- **Mutanti che devono far fallire la prova:** due bit scambiati nel `concat`; un `extract` sul bit sbagliato.
- **Caso fatto a mano:** un FNX-IR piccolo con 17 contatori finti da 1 bit (il primo si chiama `count`) e uno da
  4 bit, cioè un gruppo pieno, uno da 1 bit e uno lasciato com'è.
- **Casi che devono fermare `impacchetta.py`:** un contatore `interno`, uno usato come uscita, uno come next diretto,
  uno come scrittura di memoria, un indice mancante, un indice doppio (`count` e `count_0` nello stesso bus). Caso
  che deve fermare `misura.py`: 16 contatori di un gruppo con due padroni diversi.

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
  da circa 6-7 min, misurate 345-405 s). Una compilazione dura circa 9-15 min senza spostamento (545-923 s) e circa
  20-22 min con lo spostamento (fase 2: 1.229-1.331 s), una alla volta per la memoria (picco 5-6 GB). Con la
  divisione riusata sono circa 5-7 h di macchina, che girano mentre si scrive il conto. Delle 24 compilazioni, 2 sono
  la stessa (oggi (a) con l'ordine di oggi e oggi (b) con il seme 1): restano 22.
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

## Passo 0 — Sfida dello scopo

### A. Valutazione

- **Cosa esiste già:** `compila_fpga(divisione=..., sposta=...)`, `dividi_fpga(seme=..., fissa=...)`, `info['coppie']`,
  `info['sposta']` con `vcpl_prima`, `albero_contatori.py` (modo di avvolgere da fuori), `fnx.py` (lettore stretto, con
  l'ordine topologico), `otto.py`/`otto.awk`/`prova_otto.sh`, `a2/stima.py`, i prototipi dei revisori in `/tmp`.
- **Cambi minimi:** `impacchetta.py`, `uguali.py`, `misura.py` e due opzioni in `otto.py`/`otto.awk`: niente da tagliare.
- **Complessità:** file nuovi o cambiati 6 (`impacchetta.py`, `uguali.py`, `misura.py`, `otto.py`, `otto.awk`,
  `prova_otto.sh`) più `RISULTATI-A2.md` = 7, meno di 8; classi o servizi nuovi 0.
- **Ricerca:** nessun modello nuovo: nessuna ricerca ("Search unavailable" non serve: non c'è niente da cercare).
- **TODOS.md:** non c'è nel repo.
- **Completezza:** il piano prova ogni controllo e misura il rumore nei due modi; restano i due rilievi sopra.
- **Distribuzione:** nessun artefatto da pubblicare (programmi di misura nel repo).

### Righe di realtà

| Premessa | Fonte | Esito |
| --- | --- | --- |
| FNX-IR uguale alla fase 2 | `sha256sum` → `cc58e7341675cf68` | vero |
| `sbus`: 192 da 1 bit, 12 registri per posto | conto 64 + 128, 4 + 8 | vero |
| controllo degli indici su tutti i contatori non ferma il 64 core | indici 0-193 completi (giro 3, `cont.txt`) | vero |
| ordine topologico controllato da `fnx.py` | `fnx.py` r. 103-105 | vero |
| `fissa` vuole i pozzi per nome; i pozzi sono registri, memorie, uscite | `dividi_fpga.py` r. 53-55, 68, 184-191 | vero |
| oggi (a) ordine di oggi = oggi (b) seme 1 | `compila_fpga.py` r. 212-229 | vero |
| 22 corse | 24 − 2 | vero |
| 1 su 20 | 1 / C(6,3) | vero |
| interprete `tabella` circa 9 min | 800 / 1,54 = 519 s | vero |
| 5-7 h di macchina | `tempi.txt`: 4,8-7,2 h | vero (la frase di una corsa no: nota) |
| verdetto univoco | r. 105, 114-115 | no (MEDIO 1) |
| caso finto con il largo in mezzo (D2 del giro 3) | r. 147-148 | manca (BASSO 1) |
| A2 (b) leggero sotto oggi | `leggero_b.txt`: ≤ 1,392 contro 1,469 | vero (misura di un prototipo) |

Premesse senza prova: 1 (semi 2 e 3 di oggi in (b), non compilati da nessuno: vedi Aperti).

REALITY: premise-table finding 13 premesse controllate, 1 non univoca (MEDIO 1), 1 approvata e non scritta (BASSO 1), unverified=1 docs/rtl-fpga/fase3a/a2/PIANO-A2.md:114
REALITY: already-done pass nessun commit dopo de9e75ec sui file di A2, del compilatore o del conto (riferimenti locali) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:123
REALITY: surface-check pass parametri e funzioni citati esistono: divisione, sposta, seme, fissa, coppie, vcpl_prima, op lab/rtl-fpga/fase2/compilatore/compila_fpga.py:194
REALITY: binding-decisions pass gstack-decision-search non dà decisioni sul ramo; il piano segue CLAUDE.md (niente file del compilatore) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:201
REALITY: numbers pass numeri rifatti: 192 e 12 registri (docs/rtl-fpga/fase3a/a2/PIANO-A2.md:56-58), 22 corse (docs/rtl-fpga/fase3a/a2/PIANO-A2.md:166-167), 1/20 (docs/rtl-fpga/fase3a/a2/PIANO-A2.md:117), 519 s (docs/rtl-fpga/fase3a/a2/PIANO-A2.md:139), 4,8-7,2 h (/tmp/a2-rev4/tempi.txt:1-4), 1,392 e 1,469 (/tmp/a2-rev4/leggero_b.txt:1-3); frase sul tempo di una corsa imprecisa docs/rtl-fpga/fase3a/a2/PIANO-A2.md:164
REALITY: deferred-asks pass nessuna issue collegata; il piano dice cosa porta a Mirco docs/rtl-fpga/fase3a/a2/PIANO-A2.md:210
REALITY: pr-count pass nessun PR: lavoro sul ramo claude/agenti, senza ship-policy docs/rtl-fpga/fase3a/a2/PIANO-A2.md:197

### B. Selettori di complessità

Saltati: 7 file e 0 classi nuove, sotto le soglie (8 file, 2 classi).

### C. Rilievi del passo 0

1. MEDIO 1 (verdetto), BASSO 1 (caso finto). Disposizioni: D1, D2, approvate da Claude (da rivedere).

Risultato del passo 0: **scope accepted as-is**.

## Sezione 1 — Architettura

- Confini: tutto da fuori, il compilatore non cambia (r. 51-52, 197-206): giusto, come `albero_contatori.py`.
- Flusso dei dati: sotto, "Diagrammi".
- Un guasto realistico per strada nuova: una divisione (b) salvata e riusata su un FNX-IR diverso (per esempio il
  mescolato al posto dell'originale): lo ferma il controllo dell'impronta (`compila_fpga.py` r. 218-220).
- Due forme prima di una: nessun modulo o confine nuovo con altri chiamanti (programmi di misura): non si applica.
- `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:105,111-115 — "nessun caso leggero" ha due
  letture (MEDIO 1).`
- Dispositions: MEDIO 1 → D1 accettato (auto, da rivedere).

## Sezione 2 — Qualità

- Organizzazione: un programma per passo, come la fase 3a. Nessuna estrazione di codice comune proposta (un solo
  chiamante nuovo di ogni funzione).
- Casi limite ed errori: il buco di `sbus` ora è scritto bene; il caso che lo prova manca (BASSO 1).
- `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:147-148 — caso finto senza il largo in mezzo
  (BASSO 1).`
- Dispositions: BASSO 1 → D2 accettato (auto, da rivedere).

## Sezione 3 — Prove

Quadro delle prove: `CLAUDE.md` non ha una sezione "Testing"; nel repo ci sono 61 file `test_*.py` (compilatore) e
prove in shell (`prova_otto.sh`). Le prove del piano sono programmi nuovi; qui si guarda se ogni strada ha la sua prova.

```
STRADE DEL CODICE (proposte)                          FLUSSI
[+] a2/impacchetta.py                                 [+] misura A2 (passo 4)
  ├── indici su tutti i contatori del bus               ├── [PIANO] (a) 3 ordini, (b) 3 semi, 22 corse
  │   ├── [PIANO] indice mancante → si ferma            ├── [PIANO] VCPL senza spostamento da vcpl_prima
  │   └── [PIANO] count + count_0 → si ferma            └── [PIANO] due padroni → misura.py si ferma
  ├── posto nell'elenco da 1 bit → 16 n + j
  │   └── [GAP] largo in mezzo (BASSO 1)              [+] conto (passo 5)
  ├── [PIANO] interno / uscita / next / memw → ferma    ├── [PIANO] i due modi danno gli stessi numeri
  ├── [fnx.py] ordine topologico                        └── [PIANO] VCPL ≠ dati.txt, W ≠ R_MAX ≠ R medio
  └── [PIANO] gruppo corto → registro stretto
[+] a2/uguali.py                                      [+] verdetto
  ├── [PIANO] 20 semi × 20 cicli, reset a 0             └── [GAP] "nessun caso leggero": quali divisioni (MEDIO 1)
  ├── [PIANO] posto s mod 16
  ├── [PIANO] controllo diretto bit per bit
  └── [PIANO] 2 mutanti devono fallire
[+] a2/misura.py
  └── [PIANO] stampa coppie, VCPL, parole, stretti, tempo

COPERTURA: 17 strade, 15 con prova nel piano, 2 buchi (BASSO 1, MEDIO 1)
```

Legenda: [PIANO] la prova è nel piano | [GAP] manca | [fnx.py] la copre il codice che c'è.

Prove da aggiungere (proposte, D2):
- `impacchetta.py` su un FNX-IR finto con il contatore largo in mezzo (indici 0, 1, 2 da 1 bit, 3 da 4 bit, poi 4 …
  da 1 bit): non si ferma, e il bit j del registro n è il contatore da 1 bit al posto 16 n + j. Value: protects=bit j =
  posto 16 n + j fra quelli da 1 bit; fails_when=si usa l'indice nel nome; why_new=il caso a mano non dice dove sta il
  largo; seam=none; no_claim=none beyond protects.
- `impacchetta.py` sul 64 core: si ferma se i registri nuovi non sono 128 + 12. Value: protects=impacchettamento del
  piano sul chip vero; fails_when=un gruppo spezzato in `sbus`; why_new=uguali.py passa anche con un gruppo spezzato;
  seam=none; no_claim=none beyond protects.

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
- contatore largo in mezzo agli indici (come sbus 64-65)
  Value: protects=posto nell'elenco da 1 bit; fails_when=indice nel nome; why_new=caso a mano senza posizione del largo; seam=none; no_claim=none beyond protects

## Critical Paths
- impacchetta.py sul 64 core dà 140 registri nuovi
  Value: protects=gruppi del piano sul chip vero; fails_when=gruppo spezzato in sbus; why_new=uguali.py non lo vede; seam=none; no_claim=none beyond protects

## Tests to Retire
- none

## Pending Decisions
- none (D1-D2 decisi da Claude, da rivedere)
```

- `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:147-148 — BASSO 1 (come sopra).`
- Dispositions: BASSO 1 → D2.

## Sezione 4 — Prestazioni

- Memoria: un processo pesante alla volta, picco 5-6 GB (`tempi.txt` e fase 2: 5.854-6.056 MiB): dentro i 15 GB.
- Tempo: 4,8-7,2 h rifatte da me, il piano dice 5-7 h: regge (la frase sul tempo di una corsa è imprecisa: nota).
- Nessun ciclo con letture ripetute: la divisione si riusa fra k, e una corsa per k si risparmia.
- No issues found.

## Voce esterna

Running the outside voice automatically (standard step). Disable: `gstack-config set codex_reviews disabled`.

`CODEX_MODE: not_installed`. Outside voice unavailable: Codex non è installato e il ripiego della skill (strumento Agent
con il tipo `Plan`, con TaskStop e un timer in background) non è offerto a questo sottoagente. Fix: lanciare il revisore
esterno dalla sessione principale. Continuing to planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)

Nessuna tensione fra modelli da registrare. Registro da salvare (non salvato):
`gstack-review-log '{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"codex non installato; tipo Plan non offerto","phase":"plan-review","commit":"de9e75ec"}'`

## Decision ledger

Tutte "deciso da Claude, da rivedere"; nessuna rientra nei casi 1-5 di `CLAUDE.md`.

### D1: quali casi leggeri contano nel verdetto
Finding: MEDIO 1, INFORMATIONAL, 8/10, PIANO-A2.md:105,111-115, revisore del giro 4
Plan baseline: piano v4 r. 114-115 "nessun caso leggero del 64 core è 'peggio'" (nessuna approvazione di Mirko)
Runtime evidence: A2 (b) leggero ≤ 1,392, oggi (b) seme 1 1,469, A2 (a) 1,523-1,600 (`/tmp/a2-rev4/leggero_b.txt`)
Comparison grid:

| Scelta | Ora | A | B |
| --- | --- | --- | --- |
| casi leggeri del verdetto | non detto | solo nelle divisioni scelte; l'altra si stampa | in tutte e due le divisioni |
| resto della regola | r. 109-118 | uguale | uguale |

Question D1: "nessun caso leggero" vale nelle divisioni scelte o in tutte? Raccomandazione: A, perché è quello che B1
già presuppone e il caso pesante usa già le divisioni scelte.
Header: Casi leggeri
Options:
A) Solo divisioni scelte — una frase a r. 114-115; i casi dell'altra divisione si stampano e, se A2 è "peggio", si scrive.
B) Tutte le divisioni — una frase; un "peggio" in (b) manda al piano B, anche se (a) è meglio.
State: approved
Actual answer: A (decisione automatica del revisore, da rivedere)
Accepted scope: una frase in PIANO-A2.md r. 114-115
History: nessuna

### D2: caso finto con il largo in mezzo
Finding: BASSO 1, INFORMATIONAL, 8/10, PIANO-A2.md:56-58,147-148, revisore del giro 4
Plan baseline: D2 del giro 3 (approvato, auto), tre parti; nel piano v4 ne sono entrate due
Runtime evidence: prototipi con 142 registri invece di 140 (`/tmp/a2-est1/packed-k96.txt`, `/tmp/a2-rev1/pacco-k96.txt`)
Comparison grid:

| Scelta | Ora | A | B |
| --- | --- | --- | --- |
| caso a mano | largo in posto non detto | largo in mezzo (indice 3) + controllo 128 + 12 | com'è |

Question D2: completare D2 del giro 3? Raccomandazione: A, perché è già approvato e costa due righe.
Header: Largo in mezzo
Options:
A) Completare — largo in mezzo nel caso a mano e controllo dei 140 registri sul 64 core.
B) Lasciare — un errore di 7 parole resterebbe senza prova.
State: approved
Actual answer: A (porta avanti l'approvazione D2 del giro 3)
Accepted scope: due righe in PIANO-A2.md r. 147-148 (e nel controllo di `impacchetta.py`)
History: D2 del giro 3

Approval readiness: PASS (D1, D2; risposte: decisioni automatiche del revisore, da rivedere).

## NOT in scope

- B2, B3, B4: piani di riserva, si fanno solo se il passo 4 li chiama (sez. 5).
- Mettere A2 nel compilatore vero: lavoro del thread del compilatore (r. 205-206).
- lr10 misurato: serve il suo FNX-IR, che non c'è (r. 119-121).

## What already exists

- `compila_fpga` con `divisione=` e `sposta=`; `dividi_fpga` con `seme=` e `fissa=`; `info['coppie']`;
  `info['sposta']` con `vcpl_prima`; `fnx.py` con l'ordine topologico: tutto riusato da fuori, niente da rifare.
- `albero_contatori.py`: il modo di avvolgere da fuori; `misura.py` lo segue.
- I prototipi dei revisori in `/tmp`: non nel repo, il piano li riscrive (r. 128).

## Diagrammi

```
rocket.fnx ──► impacchetta.py ──► rocket-a2.fnx (+ 2 ordini/nomi diversi)        oggi: ordine di oggi + 2 mescolati
                                        │                                                  │
              ┌─────────────────────────┴───────────────┐                    ┌─────────────┴────────────┐
              ▼ (a) fissa = divisione di oggi           ▼ (b) KaHyPar semi 1-3 (una volta, riusata a k 80 e 96)
       compila_fpga(k, divisione=fissa, sposta=True)   compila_fpga(k, divisione=d_seme, sposta=True)
              │                                         │
              └──► info: coppie (8×8), vcpl_fpga, sposta[vcpl_prima] ──► VCPL con e senza spostamento
                                        │
                                        ▼
                     otto.py / otto.awk (matrice, VCPL) ──► t_x PCIM diretto, margini leggero/pesante, lr10
                                        │
                                        ▼
                     per circuito e k: divisione col minimo pesante più alto ──► A2 tiene? (MEDIO 1: quali leggeri)
```

## Failure modes

| Strada | Guasto realistico | Prova o errore | Si vede? |
| --- | --- | --- | --- |
| impacchetta | gruppo spezzato in `sbus` (indice nel nome) | no (BASSO 1) | silenzioso, 7 parole in più |
| impacchetta | indice doppio | sì, caso `count` + `count_0` | si ferma |
| misura (a) | `anticipa/<id>` non abbinati | sì: `KeyError` in `dividi_fpga` | sì |
| misura (a) | due padroni in un gruppo | sì, caso del piano | si ferma |
| misura (b) | divisione riusata sul FNX-IR sbagliato | sì: impronta | sì |
| conto | VCPL di `dati.txt` al posto di quello misurato | sì, caso a mano con VCPL diverso | sì |
| verdetto | due letture dei casi leggeri | no (MEDIO 1) | si vede, ma senza regola |

Buchi critici (nessuna prova, nessun errore, silenzioso, e che cambia un numero del verdetto): 0. Il gruppo spezzato è
silenzioso ma sposta 7 parole su 20.165.

## Parallelizzazione

| Passo | Moduli | Dipende da |
| --- | --- | --- |
| impacchetta + uguali | `lab/rtl-fpga/fase3a/a2/` | — |
| opzioni di otto | `lab/rtl-fpga/fase3a/conto/` | — |
| misura | `lab/rtl-fpga/fase3a/a2/` | impacchetta |

Lane A: impacchetta → uguali → misura (stessa cartella). Lane B: opzioni di `otto.py`/`otto.awk` (indipendente).
Lanciare A e B insieme; il conto finale aspetta tutte e due. Conflitti: nessuno. La macchina regge un solo processo
pesante: le compilazioni restano in fila.

## Implementation Tasks

PRIOR_TASKS: none.

- [ ] **T1 (P2, human: ~15min / CC: ~3min)** — piano — scrivere quali casi leggeri contano nel verdetto
  - Surfaced by: Sezione 1 — MEDIO 1
  - Files: `docs/rtl-fpga/fase3a/a2/PIANO-A2.md`
  - Verify: rilettura di un revisore nuovo
- [ ] **T2 (P3, human: ~15min / CC: ~3min)** — piano — caso finto con il largo in mezzo e controllo dei 140 registri
  - Surfaced by: Sezioni 2 e 3 — BASSO 1
  - Files: `docs/rtl-fpga/fase3a/a2/PIANO-A2.md`
  - Verify: rilettura di un revisore nuovo

_No new tasks from Sezione 4._ Stima: lavoro di testo, rapporto umano / CC circa 5 volte (assunto).

JSONL (non salvato):
`{"id":"T1","priority":"P2","component":"piano","title":"casi leggeri del verdetto","source_finding":"MEDIO 1","effort_human":"~15min","effort_cc":"~3min","files":["docs/rtl-fpga/fase3a/a2/PIANO-A2.md"]}`,
`{"id":"T2","priority":"P3","component":"piano","title":"caso finto con il largo in mezzo","source_finding":"BASSO 1","effort_human":"~15min","effort_cc":"~3min","files":["docs/rtl-fpga/fase3a/a2/PIANO-A2.md"]}`.

## Unresolved decisions

Nessuna in questa revisione (D1, D2 decisi da Claude, da rivedere).

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=1 verdict=complete`), 1 unverified premise
- Architecture Review: 1 issue found (MEDIO 1)
- Code Quality Review: 1 issue found (BASSO 1)
- Test Review: diagram produced, 2 gaps identified (BASSO 1, MEDIO 1)
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user (non c'è TODOS.md; i lavori sono T1, T2)
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (non installato; tipo Plan non offerto al sottoagente)
- Parallelization: 2 lanes, 2 parallel / 0 sequential
- Lake Score: 2/2

Giri: questo è il giro 4. Giro 1: `01` 2 ALTO, 3 MEDIO, 6 BASSO; `01b` 1 ALTO, 3 MEDIO, 4 BASSO. Giro 2: `02` 0 ALTO,
2 MEDIO, 6 BASSO; `02b` 1 ALTO, 0 MEDIO, 4 BASSO. Giro 3: `03` 0 ALTO, 1 MEDIO, 4 BASSO; `03b` 0 ALTO, 1 MEDIO, 4 BASSO.
Giro 4 (questo): 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO → **PULITO**. Il MEDIO e il BASSO vanno corretti o scritti con il
motivo, e la correzione ripassa da un revisore nuovo.

## Review Log (non salvato)

PERSISTED: no

PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-21T20:15:00Z","status":"issues_open","unresolved":0,"critical_gaps":0,"issues_found":2,"mode":"FULL_REVIEW","commit":"de9e75ec"}'`

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`/codex`) | Independent 2nd opinion | 1 (questo giro, non salvato) | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (questo giro, non salvato) | ISSUES OPEN | 2 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; il ripiego `Plan` non è offerto a questo
  sottoagente); nessun rilievo esterno in questo rapporto. Il revisore esterno di `CLAUDE.md` lo lancia la sessione
  principale a parte.
- **VERDICT:** nessuna revisione CLEAR nel registro di gstack (questo giro non è salvato, ed è "issues_open" perché ha
  un MEDIO e un BASSO); per la regola di `CLAUDE.md` l'esito del giro è PULITO (0 CRITICO, 0 ALTO). eng review required

NO UNRESOLVED DECISIONS
