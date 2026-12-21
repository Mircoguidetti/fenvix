# plan-eng-review di `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` (revisore esterno, giro 1, 21/12/2026)

Bersaglio fisso: il piano `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` (commit `385b863c`, ramo `claude/agenti`), con i dati e
il codice che cita. Revisore: un'istanza di Claude lanciata dalla sessione principale, con solo i file e le domande.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO dal revisore, su questa macchina, con programmi in `/tmp/a2-rev1/`):**
  - l'impronta del FNX-IR del 64 core (`/tmp/a2/c64/rocket.fnx`): sha256 `cc58e7341675cf68`, uguale alla fase 2;
  - i casi limite sui 2.242 contatori: 0 `interno`, valore iniziale 0 per tutti, 0 letture da `memw`, da `out` o come
    `next` diretto di un altro registro (`sonda.py`);
  - una trasformazione come quella del piano (`pacca.py`, 16 contatori da 1 bit per registro, per cartella del nome):
    stessa cosa ciclo per ciclo su 3 semi × 20 cicli, 78.173 registri per nome, memorie e uscita, 0 differenze; un
    mutante (due bit scambiati nella `concat`) preso in 4 cicli su 20 (`uguali_sonda.py`);
  - il compilatore della fase 2 accetta il FNX-IR impacchettato senza cambiare nessun file: `albero_contatori.py`
    (k 96, senza spostamento) e `misura_fra_fpga.py` (k 96, con spostamento), usati come sono, finiscono con codice 0;
  - le parole e il VCPL dopo A2, in due modi: con la divisione rifatta (come dice il piano) e con la divisione di
    prima (piano B2, `stessa_divisione.py`);
  - il tempo e la memoria dell'interprete della fase 1 sul 64 core (`velocita.py`).
- **Verificato nel codice:** `dividi_fpga.py` (`_parole`, `fissa`), `compila_fpga.py` (`coppie`, `unisci`),
  `legalizza.py` (`extract`, `concat`), `anticipa.py` (nomi dei registri D), `albero_contatori.py` (contatori per nome).
- **NON verificato:** k 80 (solo k 96); la divisione rifatta con un altro ordine dei bit nei registri (la sonda li mette
  nell'ordine degli id); la causa precisa del VCPL della FPGA padrona con la divisione rifatta (i lettori locali nella
  FPGA padrona non si localizzano, `albero_contatori.py` righe 12-13); il programma compilato eseguito (`prova_rocket_cpp.py
  --F`); lo spostamento con la divisione di prima. I numeri della sonda sono della trasformazione del revisore, non di
  quella che scriverà il piano.

## Esito: NON PULITO

2 ALTO, 3 MEDIO, 6 BASSO. Zero CRITICO. La variante scelta è **giusta** (circuito uguale, compilatore che la accetta,
parole come stimato); quello che non va è come il piano decide e quale piano B sceglie quando il VCPL sale. Con la
divisione di prima (B2) i numeri della sonda sono molto buoni: parole 34.865 → 20.165 (esattamente la stima), VCPL
5.376 → 5.058 (−5,9 %), margine di lr10 nel caso pesante da 0,16 a 1,16 (k 96, 250 MHz, senza spostamento).

## Come ho seguito la skill

- Strumento Skill `gstack` (router) → `plan-eng-review` (`~/.claude/skills/gstack/plan-eng-review/SKILL.md` e
  `sections/review-sections.md`, letti per intero, preambolo `e9d45b034bd7` letto).
- Porta di scelta del bersaglio: saltata perché il bersaglio è dato con il percorso (eccezione 2 della skill).
- Avvio: `gstack-skill-start` eseguito. Le due istruzioni una tantum (aggiornamento di gstack 1.111.7.0 → 1.113.1.0 e
  domanda sulla telemetria) non le ho eseguite: chiedono una risposta dell'utente o cambiano la macchina; sono un
  sottoagente senza utente. **Deciso da Claude, da rivedere:** nessun aggiornamento, telemetria lasciata com'è (`off`).
- Contesto del cervello: nessun digest. Ricerca web (Aside): non c'è (`NEEDS_ASIDE`); nessuna ricerca serviva (nessun
  modello nuovo di architettura: è una trasformazione di un grafo nostro). Design doc e piano CEO: nessuno trovato.
- Offerta di `/office-hours`: **deciso da Claude, da rivedere:** B (revisione normale), perché il compito è questa revisione.
- Apprendimenti: 3 letti (nessuno tocca A2). Apprendimenti fra progetti (`cross_project_learnings` non impostato):
  **deciso da Claude, da rivedere:** non cambiato (è una impostazione della macchina che non ho creato io).
- Storia: `git log` sui file nominati: un solo commit (`385b863c`); nessun `revert`. `git fetch` di `claude/agenti`:
  i 6 commit nuovi del remoto non toccano A2, il compilatore, il motore né la fase 3a (riga `already-done`).
- Passo 0, sezioni 1-4, voce esterna, decisioni finali, uscite richieste: fatti sotto, in quest'ordine.
- Domande della skill (AskUserQuestion): nessuna inviata; ogni scelta è presa con la raccomandazione e segnata
  "deciso da Claude, da rivedere" nel registro delle decisioni.
- Scritture: solo questo file nel repo. I programmi e le uscite delle sonde in `/tmp/a2-rev1/`. Non salvati (il compito
  vieta altri file): il Test Plan, il JSONL dei lavori, il registro della revisione di gstack e gli apprendimenti; sono
  scritti qui dentro come "non salvato"; i comandi per registrarli sono nella sezione "Review Log (non salvato)".
- Voce esterna della skill: Codex non c'è (`CODEX_MODE: not_installed`); la riserva della skill chiede l'agente `Plan`
  con lo strumento Agent, che in questa sessione non c'è → `OUTSIDE_VOICE_UNAVAILABLE`. Questa revisione è essa stessa
  il revisore esterno chiesto da `CLAUDE.md` (istanza nuova, solo file e domande).

## Confermati (con prova)

1. **La trasformazione è giusta, ciclo per ciclo.** Per costruzione: registro P da 16 bit con `INIZIALE = Σ init_i·2^i`,
   `next = concat(n_15 … n_0)` (FNX-IR.md r. 84: "a1 sono i bit alti") e ogni lettura `extract 1 P #i` (r. 83); per
   induzione il bit i di P al ciclo k è il contatore i al ciclo k. Prova: `uguali_sonda.py`, semi 1, 2, 3, 20 cicli,
   stato a caso per nome e reset a caso (1 ciclo su 8): "cicli con differenze 0" su 78.173 registri per nome, memorie e
   uscita, con 1.084-1.157 cambi dei contatori da 1 bit in 20 cicli (quindi i contatori si muovono davvero). Il mutante
   (argomenti 3 e 4 della `concat` del pacco 5 scambiati) dà "cicli con differenze 4" (cicli 4, 6, …).
2. **La divisione e la compilazione lo accettano senza cambiare file.** `albero_contatori.py /tmp/a2-rev1/pacco.fnx 8 96`
   → `FINE 0`, 718 s, picco 4.736 MiB; `misura_fra_fpga.py … 8 --k 96` (con spostamento) → `FINE 0`, 743 s, picco
   5.731 MiB. I file della fase 1 e 2 non sono toccati (avviati con `-B`, senza `__pycache__`).
3. **Casi limite chiesti** (`sonda.py` sul FNX-IR vero): `interno: Counter({False: 2242})`; `init: {(1, 0): 2240, (4, 0): 2}`;
   letture da operazioni `{mux dato: 2240, add: 2242, eq: 2, ne: 2}`; `memw` che usano un contatore 0; uscite 0;
   registri con `next` = un contatore 0; `next` dei contatori tutti `mux`, nessuno condiviso. Larghezza del registro
   nuovo: 16 bit = una parola (`_parole`, `dividi_fpga.py` r. 49-50; caselle in `compila_fpga.py` r. 240): gruppi pieni,
   perché 2.048 = 128 × 16 e 192 = 12 × 16.
4. **I numeri del piano sono giusti.** 2.242 contatori (2.240 da 1 bit, 2 da 4), mbus 2.048 / sbus 192 + 2, 2.307 `mux`,
   20 selettori, 577 registri: da `a2-albero-64core.txt`, ritrovati in parte da `sonda.py`. Conti di `stima.py`, rifatti a
   mano: (3, x) 2.539 − 2.048 + 128 = 619 … 2.545 → 625; (6, x) 631 − 194 + 12 + 2 = 451 … 671 → 491; totale
   34.865 − 7 × 1.920 − 7 × 180 = 20.165; FPGA 3 da 17.788 × 2 = 35.576 B a 4.348 × 2 = 8.696 B; a blocchi 7 × 5.120 =
   35.840 → 7 × 1.280 = 8.960. 45 % = 15.694 / 34.865; 80-81 % = 2.048 / 2.545 … 2.539. **MISURATO dalla sonda B2
   (stessa divisione):** 20.165 parole, (3, x) 619-625, (6, x) 451-491: uguali alla stima. Con la divisione rifatta:
   20.252 (+0,4 %).
5. **Il motivo per non tenere l'albero solo nella FPGA dei contatori è giusto:** il risultato dell'albero arriva ai
   `next` di registri in tutte le FPGA nello stesso ciclo (`a2-albero-64core.txt`: 2.708 registri), quindi serve un
   secondo scambio nel ciclo.
6. **Il vincolo "nessun file del compilatore, del motore e dell'interprete cambia" è rispettato** dalla variante scelta e
   dai passi 1-6 (tutto da fuori, come `fase2/analisi/*.py`); B4 è dichiarato fuori. B2 lo rispetta solo nella forma
   di MEDIO 3.
7. **Lo stato a caso si può dare da fuori:** `Interprete.R` è un dizionario pubblico (`interprete.py` r. 30), la sonda lo usa.

## Rilievi

### ALTO 1 — La regola della sezione 7 ("il VCPL non sale più dell'1 %") dà la risposta sbagliata sui dati misurati

- Piano, sez. 7: "A2 tiene se … le parole scambiate scendono e il VCPL non sale più dell'1 % … e il t_x … scende".
- L'obiettivo è il margine, `clock × (35,96 µs − t_x) / VCPL` (`lab/rtl-fpga/fase3a/RISULTATI.md` r. 87): una
  soglia fissa sul VCPL non dice niente da sola.
- Prova (MISURATO dalla sonda, k 96; conto `margini.py`, stessa formula di `otto.py` r. 134-137, che rifà i numeri di
  RISULTATI: 5,71-13,92 µs e 1,07-1,47):
  - divisione rifatta (il passo 4 del piano): VCPL 5.376 → 5.838 senza spostamento (+8,6 %), 5.135 → 5.838 con
    spostamento (+13,7 %): la regola dice "A2 non tiene";
  - ma con quei numeri il margine di **lr10 nel caso pesante** (k 96, 250 MHz) va da 0,17 a 1,03, e quello del 64 core
    pesante da 1,07 a 1,21; solo il 64 core leggero scende (1,47 → 1,39).
- Rimedio (deciso da Claude, da rivedere, D1): togliere la soglia dell'1 % e decidere con i margini (64 core e lr10,
  k 80 e k 96, 250 e 375 MHz, caso leggero e pesante), come già dice la seconda riga della sez. 7; scrivere anche
  quando un caso scende.

### ALTO 2 — Il VCPL sale per la divisione nuova, non per le operazioni in più; il piano B scelto per questo (B1) guarda il posto sbagliato

- Piano, sez. 2: "più operazioni … circa l'1 % … Si vede nel VCPL"; sez. 5: "B1, se il VCPL sale troppo … si cambiano i
  primi 4 livelli dell'albero"; "B2, se la divisione diventa peggiore (per esempio una coppia diversa più carica)".
- Prova (MISURATO, k 96, senza spostamento):

| FNX-IR, divisione | VCPL per FPGA | macchina | parole | coppia più carica |
| --- | --- | --- | --- | --- |
| prima (fase 2) | 3.909, 3.829, 3.794, **5.376**, 3.873, 3.832, 4.522, 3.833 | 5.376 | 34.865 | (3, 6) 2.545 |
| impacchettato, divisione rifatta | **5.838**, 3.635, 3.618, 3.634, 3.548, 4.060, 3.557, 3.469 | 5.838 | 20.252 | (0, 1) 574 |
| impacchettato, divisione di prima (B2) | 3.730, 4.357, 4.605, **5.058**, 4.534, 3.719, 4.526, 3.770 | 5.058 | 20.165 | (3, 6) 625 |

  - Con la divisione rifatta KaHyPar sposta i contatori (padroni: FPGA 0 per mbus, 5 per sbus) e il vertice più grande
    passa da 57.056 a 65.780 operazioni; la FPGA padrona diventa più lenta (5.838) mentre tutte le altre scendono.
  - Con la **stessa** divisione e gli stessi `extract` il VCPL **scende** (5.376 → 5.058): le operazioni in più non sono
    la causa.
  - Quindi B1 (meno `extract` nelle copie dell'albero) lavora sulle FPGA che con la divisione rifatta sono già più
    veloci; e B2 non parte, perché la sua condizione (una coppia più carica) è falsa: la coppia più carica scende da
    2.545 a 574.
- Margini con B2 (`margini.py`, k 96, VCPL 5.058 senza spostamento): 64 core 1,39-1,60 a 250 MHz (prima 1,03-1,41
  senza spostamento); lr10 (byte × 3,32) **1,16-1,49** a 250 MHz (prima 0,16-1,06). STIMATO dai numeri MISURATI.
- Rimedio (deciso da Claude, da rivedere, D2): misurare **sempre tutte e due** le divisioni (rifatta e di prima) nel
  passo 4, con e senza spostamento, a k 80 e k 96, e scegliere con i margini; la condizione di B2 diventa "VCPL o
  margine peggiore con la divisione rifatta". B1 resta, ma solo se anche con la divisione di prima il VCPL sale.

### MEDIO 1 — La prova di uguaglianza come scritta non sta in memoria

- Piano, sez. 4 passo 3: "Interprete della fase 1 da fuori … confronto … a ogni ciclo"; totale: "picco di memoria della
  fase 2 circa 6 GB".
- Prova (MISURATO): un interprete in modo `generato` sul 64 core arriva da solo a **8.778 MiB** (`velocita.py`:
  "preparazione 24 s, picco 8778 MiB"), sopra i 6 GB scritti nel piano; due insieme fanno circa 17,6 GB, più dei 15 GB
  della macchina. Nella prima prova di `uguali_sonda.py` (i due FNX-IR uno dopo l'altro nello stesso processo, con
  `del` e `gc.collect()`) il processo è stato ucciso per mancanza di memoria dopo "picco 8780 MiB" (in quel momento
  girava anche un processo di un'altra sessione da circa 7 GB, quindi questa seconda prova da sola non basta; la prima sì).
- Rimedio (D3): un processo per FNX-IR che salva gli stati per ciclo su disco, poi un terzo che confronta; oppure il
  modo `tabella` dell'interprete: 1.220 MiB, 26-29 s per 20 cicli (MISURATO). Scrivere il picco vero nel piano.

### MEDIO 2 — Il nome dei registri nuovi non è fissato, e le misure del passo 4 dipendono dal nome

- `albero_contatori.py` trova i contatori con `'tl2axi4/count' in nome` (r. 31, 103, 113, 126). Il piano dice di usarlo
  "come è" (passo 4) ma non dice come si chiamano i registri nuovi. Con un nome senza `tl2axi4/count` la riga "dei
  contatori" e i core con le copie escono a 0 senza errore.
- Prova: con il nome della sonda (`…/tl2axi4/count_a2pacco_N`) la misura vede "142 registri contatori" e le loro coppie.
- Rimedio (D4): fissare nel piano il nome `<cartella>/count_a2pacco_<n>` (unico, senza spazi, FNX-IR.md r. 59-63) e un
  controllo in `impacchetta.py` che nessun nome esista già.

### MEDIO 3 — B2 come è scritto non si può fare con `fissa`, e i nomi di `anticipa` cambiano

- Piano, sez. 5 B2: "si fissano i padroni dei registri impacchettati dove stavano (opzione `fissa` di `dividi_fpga`, usata
  da fuori) e si rifà".
- `dividi_fpga.py` r. 187-191: con `fissa` **ogni** pozzo deve avere la sua FPGA (`b = fissa[chiave(g, t, i)]`) e
  KaHyPar non si chiama: non si può fissare solo una parte.
- Prova (MISURATO): con `fissa` = divisione di prima + registri nuovi → `KeyError: ('r', 'anticipa/79679')`. I registri D
  di `anticipa` si chiamano `anticipa/<id>` (`anticipa.py` r. 88) con l'id dopo `catene_mux`, che rinumera tutto
  (`catene_mux.py` r. 83-90): ogni FNX-IR trasformato ha id diversi. Rimedio provato in `stessa_divisione.py`: i 1.457
  registri D si accoppiano per ordine delle `memr` dopo `catene_mux` (stesso numero nei due FNX-IR), poi `fissa` passa
  e la compilazione finisce (VCPL 5.058, sopra).
- Rimedio (D5): scrivere B2 così (divisione di prima intera, registri impacchettati alla FPGA dei loro 16 contatori, nomi
  `anticipa/` rimappati), con la stima di circa 1 h in più. Dato ALTO 2, B2 diventa parte del passo 4.

### BASSO 1 — Tempi di macchina e numero di corse

- Piano, passo 4: "circa 40 min per la divisione e 20 min per compilare, per corsa (MISURATO, `FRA-FPGA.md`,
  `a2-contatori-k96.txt`); 4 corse". `a2-contatori-k96.txt` dice "in tutto 1108 s"; `t8-64core-k96-sposta.txt` dice
  "dividi: 596 s, compila: 685 s; in tutto 1331 s"; le corse del revisore 718 s, 743 s, 520 s. Le corse servono però più
  di 4: due programmi (senza e con spostamento) × due k × due divisioni, più la matrice di prima. Sono 8-10 corse da
  10-22 min, circa 2-3 h: il totale di 4 h regge, i numeri citati no.

### BASSO 2 — `a2/matrice.py` non serve come programma nuovo

- `compila_fpga.py` r. 279-282 e 288: `info['coppie']` è già la matrice 8 × 8 delle parole; `albero_contatori.py` la
  calcola (`coppie_tutte`, r. 97-102) e ne stampa solo le coppie con contatori. Basta stamparla (la sonda B2 la stampa
  con una riga). Il "prima" va comunque ricompilato una volta per k, perché i file della fase 2 hanno solo 14 coppie.

### BASSO 3 — Un `extract` costa 2 istruzioni, una `concat` da 16 bit circa 30

- `legalizza.py` r. 396-402 con `maschera` r. 185-187: `extract` da 1 bit con `lo` ≠ 0 = `SHR` + `SLICE`; con `lo` = 0
  solo `SLICE`. `concat` (r. 404-409, `pezzi_in` r. 334-342): per ogni pezzo uno spostamento e un `OR`. L'"1 %" in
  operazioni FNX-IR è circa il 2 % in istruzioni. Non cambia la conclusione (ALTO 2: la causa del VCPL è la divisione).

### BASSO 4 — Il costo di B4 è contato due volte

- Sez. 1: "due scambi in ogni ciclo invece di uno" (= uno in più); sez. 5 B4: "due viaggi interi in più per ciclo, circa
  2 × 1,37 µs". La FPGA 3 ha già una copia dell'albero e i selettori (`a2-contatori-k96.txt`: "in quante FPGA sta ogni
  operazione che li legge … {8: 1165}"), quindi manca solo il ritorno del risultato: uno scambio in più. B4 è fuori da
  questo lavoro: basta correggere il testo.

### BASSO 5 — L'ordine dei bit nei registri non è scritto, e B1 ne ha bisogno

- Prova (`albero_forma.py`): nel bus mbus i 1.024 `mux` del primo livello leggono `count_{2k+1}` (vero) e `count_{2k}`
  (falso) con **un solo** selettore; nel sbus le coppie distano 64 (`count_j`, `count_{j+64}`). B1 ("selettori = bit
  dell'indice") funziona solo se il bit b del pacco m è `count_{16m+b}` (mbus). Rimedio (D6): fissare quell'ordine
  in `impacchetta.py`; per sbus dire che B1 non vale così com'è.

### BASSO 6 — I casi limite non sono nel piano e il caso a mano non prova un gruppo pieno

- Sul 64 core i casi limite non ci sono (Confermati, punto 3), ma il piano non dice cosa fa `impacchetta.py` se ci
  fossero (`interno`, contatore letto da `memw`/`out`/`next`, gruppo di meno di 16). Il caso a mano con "3 contatori
  finti" non forma un gruppo da 16, l'unico caso del 64 core. Rimedio (D7): `impacchetta.py` si ferma con un errore su
  `interno` e su gruppi non pieni (o li tratta e li prova); caso a mano con 18 contatori in due bus (un gruppo pieno e
  uno no, se permesso), un contatore letto da un `next` e uno da un'uscita.

### BASSO 7 — L'interprete è molto più veloce di quanto scritto: la prova può essere più lunga allo stesso costo

- Piano, passo 3: "circa 1-2 cicli al secondo, fase 1 … circa 1 h". MISURATO: modo `generato` 0,07 s per ciclo dopo
  35 s di preparazione; modo `tabella` 26-29 s per 20 cicli compresa la lettura. 3 semi × 20 cicli × 2 FNX-IR stanno in
  circa 3 min. Suggerimento (D8): 10 semi × 200 cicli (circa 30 min in `tabella`).

(Contati come 6 BASSO nell'esito: BASSO 7 è un suggerimento senza danno; lo tengo scritto ma non lo conto come errore.)

## Aperti (non provati, da guardare)

- Perché la FPGA padrona è la più lenta (prima 5.376, dopo 5.838 con la divisione rifatta): i lettori locali e i nodi
  interni dell'albero nella FPGA padrona non si localizzano con `albero_contatori.py`.
- k 80 non provato dal revisore; spostamento con la divisione di prima non provato.
- Il programma compilato dal FNX-IR impacchettato non è eseguito (né dal piano né dal revisore): si può aggiungere
  `prova_rocket_cpp.py --F 8` per pochi cicli, se il tempo è piccolo.
- La sonda mette i bit nell'ordine degli id; il piano (BASSO 5) dovrebbe usare l'ordine dei nomi: la divisione rifatta
  può cambiare un po'.

## Passo 0 — Sfida dello scopo

- **Cosa c'è già:** `fnx.py` (lettore stretto, controlla larghezze e ordine), `interprete.py` (stato da fuori),
  `albero_contatori.py` e `misura_fra_fpga.py` (misure), `dividi_fpga(fissa=…)` (B2), `info['coppie']` (matrice).
- **Minimo che serve:** `impacchetta.py`, la prova di uguaglianza, le corse; `matrice.py` si riduce a una stampa (BASSO 2).
- **Complessità:** file nuovi proposti: `impacchetta.py`, `uguali.py`, `matrice.py`, `RISULTATI-A2.md`, più modifiche a
  `otto.py`, `otto.awk`, `prova_otto.sh` = 7 file, 0 classi o servizi nuovi: sotto la soglia (8 file / 2 classi),
  quindi niente domanda sulla struttura.
- **Ricerca:** nessun modello nuovo (trasformazione su un grafo nostro). Aside non c'è; nessuna ricerca web serviva.
- **TODOS.md:** non c'è nel repo.
- **Completezza:** con l'interprete a 14 cicli al secondo, una prova più lunga costa minuti (BASSO 7).
- **Distribuzione:** nessun artefatto da pubblicare (programmi di misura in `lab/`).
- Risultato del passo 0: **scope accepted as-is** (nessun taglio).

### Righe di realtà

| Premessa del piano | Prova | Esito |
| --- | --- | --- |
| FNX-IR uguale alla fase 2 | `sha256sum` → `cc58e7341675cf68` | vero |
| 2.242 contatori, 2.240 da 1 bit | `sonda.py` | vero |
| un registro costa `ceil(w/16)` parole | `dividi_fpga.py` r. 49-50, `compila_fpga.py` r. 240 | vero |
| albero copiato in 8 FPGA | `a2-contatori-k96.txt` "{8: 1165}"; sonda "{8: 2244}" | vero |
| stima 20.165 parole | sonda B2: 20.165 | vero |
| VCPL +1 % | sonda: +8,6 % (rifatta), −5,9 % (stessa) | falso (ALTO 2) |
| interprete 1-2 cicli/s | 14 cicli/s (`generato`) | falso, a favore (BASSO 7) |
| 40 + 20 min per corsa | 1.108-1.331 s; sonde 520-743 s | falso, a favore (BASSO 1) |
| `fissa` fissa solo i registri nuovi | `dividi_fpga.py` r. 188, `KeyError` | falso (MEDIO 3) |
| picco 6 GB | interprete 8,8 GB | falso (MEDIO 1) |

`unverified=0` per le premesse della tabella.

REALITY: premise-table finding 10 premesse, 0 non verificate, 4 false docs/rtl-fpga/fase3a/a2/PIANO-A2.md:47
REALITY: already-done pass nessun commit del remoto tocca A2 lab/rtl-fpga/fase3a/a2/albero.py:1
REALITY: surface-check finding albero_contatori.py e misura_fra_fpga.py girano come scritti; fissa non fa quello che dice B2 lab/rtl-fpga/fase2/compilatore/dividi_fpga.py:188
REALITY: binding-decisions pass vincoli di CLAUDE.md e del piano (nessun file del compilatore) rispettati; nessuna decisione registrata sul ramo docs/rtl-fpga/fase3a/a2/PIANO-A2.md:98
REALITY: numbers finding numeri rifatti: stima giusta, VCPL e tempi sbagliati docs/rtl-fpga/fase3a/a2/PIANO-A2.md:68
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/fase3a/a2/PIANO-A2.md:1
REALITY: pr-count pass nessuna PR: commit sul ramo claude/agenti, nessun ship-policy docs/rtl-fpga/fase3a/a2/PIANO-A2.md:96

## Sezione 1 — Architettura

- Confini: tutto da fuori, il compilatore non cambia (Confermati 2 e 6). Flusso:

```
rocket.fnx ──impacchetta.py──► pacco.fnx ──uguali.py (interprete, 1 processo per FNX-IR)──► 0 differenze?
     │                             │
     └─compila_fpga (k 80, 96)     └─compila_fpga: divisione rifatta  ─┐
        prima: coppie, VCPL           divisione di prima (fissa + nomi anticipa) ─┤
                                                                       ▼
                                 coppie 8×8 + VCPL ──otto.py / otto.awk──► t_x e margini (64 core, lr10)
```

- Guasto realistico per strada nuova: la divisione rifatta cambia padroni e peggiora la FPGA padrona (MISURATO, ALTO 2).
- Due forme: (1) quella del piano, contatori sostituiti dal pacco; (2) "pacco ombra": i contatori restano e si aggiunge
  P con `next = concat(n_i)`, letto solo dall'albero (il `add` del padrone legge ancora il bit). La (2) ha meno `extract`
  nella FPGA padrona ma un registro in più per gruppo. Scelta: (1), perché con la divisione di prima già scende il VCPL
  (MISURATO) e la (2) aggiunge stato doppio da tenere uguale. Bandiere rosse: nessuna (programma piccolo, un solo posto
  che sa come si chiamano i pacchi; vedi MEDIO 2 per il nome).
- Rilievi: ALTO 1 (regola di decisione), ALTO 2 (piano B e divisione), BASSO 4 (costo di B4). Disposizioni: D1, D2
  accettati, BASSO 4 da correggere nel testo (deciso da Claude, da rivedere).

## Sezione 2 — Qualità

- MEDIO 2 (nomi), MEDIO 3 (B2), BASSO 2 (matrice.py), BASSO 5 (ordine dei bit), BASSO 6 (casi limite).
- Codice in comune: nessuna estrazione proposta (un solo chiamante per ogni pezzo).
- Disposizioni: D4, D5, D6, D7 accettati (deciso da Claude, da rivedere).

## Sezione 3 — Prove

Nessun quadro di prova automatico (il progetto usa script `prova*.sh` e `test_*.py` per fase). Percorsi:

```
CODICE                                             PROVA PROPOSTA
impacchetta.py
  ├── gruppi pieni da 16, per bus           [★★ nel piano] uguali.py, 3 semi
  ├── ordine dei bit (BASSO 5)              [GAP] controllo count_{16m+b} → bit b
  ├── nomi nuovi unici (MEDIO 2)            [GAP] errore se il nome c'è già
  ├── interno / memw / out / next diretto   [GAP] caso a mano (BASSO 6)
  └── gruppo non pieno                      [GAP] errore o caso a mano
uguali.py
  ├── stato a caso uguale nei due FNX-IR    [GAP] stato per nome (non per ordine dei registri)
  ├── memoria (MEDIO 1)                     [GAP] un processo per FNX-IR
  └── mutante                               [★★ nel piano]
misura (passo 4)
  ├── divisione rifatta                     [★★ nel piano]
  └── divisione di prima (ALTO 2, MEDIO 3)  [GAP]
otto.py / otto.awk con la matrice           [★★ nel piano] prova_otto.sh
COPERTURA: 4/11 percorsi con prova nel piano  |  GAPS: 7
```

- Regola della regressione: il comportamento da tenere è "lo stesso circuito ciclo per ciclo"; la prova del piano
  (stato a caso, tutti i registri a ogni ciclo) la copre bene (MISURATO dalla sonda: 0 differenze, mutante preso). Per
  lo stato a caso serve dirlo per **nome** (un generatore per nome, come `uguali_sonda.py`): due estrazioni con lo
  stesso seme sui due FNX-IR darebbero stati diversi, perché i registri sono diversi e in ordine diverso.
- Test Plan Artifact (**non salvato**, il compito vieta altri file):

```
# Test Plan
Generated by /plan-eng-review on 2026-12-21
Branch: claude/agenti
Repo: Mircoguidetti/fenvix
## Affected Pages/Routes
- nessuna pagina: programmi in lab/rtl-fpga/fase3a/a2/
## Key Interactions to Verify
- impacchetta.py su rocket.fnx → FNX-IR letto dal lettore stretto, 140 pacchi
## Edge Cases
- contatore interno, letto da memw/out/next, gruppo non pieno, nome già usato
  Value: protects=impacchetta si ferma invece di sbagliare; fails_when=un controllo manca; why_new=nessuna prova; seam=none; no_claim=solo FNX-IR finti
## Critical Paths
- uguali.py: 0 differenze per nome su N semi × M cicli; mutante preso
  Value: protects=stesso circuito ciclo per ciclo; fails_when=bit spostato o init sbagliato; why_new=trasformazione nuova; seam=none; no_claim=non esegue il programma compilato
- passo 4 con le due divisioni
  Value: protects=la scelta fra divisione rifatta e di prima; fails_when=si misura una sola; why_new=ALTO 2; seam=none; no_claim=solo k 80 e 96
## Tests to Retire
- none
## Pending Decisions
- none (tutte decise da Claude, da rivedere)
```

## Sezione 4 — Prestazioni

- Memoria: MEDIO 1 (8,8 GB per interprete `generato`; compilazione 4,7-5,7 GB, MISURATO). Due corse insieme non stanno
  in 15 GB con altri processi della sessione (visto durante questa revisione).
- Tempo: BASSO 1 e BASSO 7.
- Istruzioni in più: BASSO 3.
- VCPL: ALTO 2 (contato in Architettura).

## Voce esterna

Outside voice unavailable: Codex non installato e strumento Agent (agente `Plan`) non presente in questa sessione. Fix:
installare Codex o dare lo strumento Agent. Continuing to planning decisions and Approval readiness.
(OUTSIDE_VOICE_UNAVAILABLE). Comando da registrare (non eseguito, vedi sotto `PERSIST`).

## Registro delle decisioni (tutte "deciso da Claude, da rivedere"; nessuna rientra nei casi 1-5 di CLAUDE.md)

| ID | Rilievo | Scelta |
| --- | --- | --- |
| D1 | ALTO 1 | A) decidere con i margini, togliere l'1 % |
| D2 | ALTO 2 | A) misurare divisione rifatta e di prima, con e senza spostamento, k 80 e 96; B2 parte da VCPL/margine |
| D3 | MEDIO 1 | A) un processo per FNX-IR (o modo `tabella`); picco vero nel piano |
| D4 | MEDIO 2 | A) nome `<cartella>/count_a2pacco_<n>` e controllo |
| D5 | MEDIO 3 | A) B2 = divisione intera di prima + rimappa `anticipa/` (provato) |
| D6 | BASSO 5 | A) bit b del pacco m = `count_{16m+b}` |
| D7 | BASSO 6 | A) errori sui casi limite e caso a mano con un gruppo pieno |
| D8 | BASSO 7 | A) più semi e più cicli |
| — | BASSO 1-4 | correggere i testi (tempi, corse, matrice.py, costo di B4, istruzioni) |

Approval readiness: PASS (D1-D8: decisioni prese con la raccomandazione, senza utente, segnate da rivedere).

## NOT in scope

- Mettere A2 nel compilatore vero (lavoro del thread del compilatore, come dice il piano).
- B4 (cambia lo scambio: serve un piano e il sì di Mirco).
- B3 (impacchettare tutti i registri stretti): si misura quanto vale, non si fa qui.

## What already exists

- `fnx.py`, `interprete.py` (fase 1), `compila_fpga.py`, `dividi_fpga.py` con `fissa`, `albero_contatori.py`,
  `misura_fra_fpga.py` (fase 2), `otto.py`/`otto.awk` (fase 3a): tutti usati come sono.

## Failure modes

| Strada | Guasto realistico | Coperto? |
| --- | --- | --- |
| impacchetta.py | bit spostato | sì, uguali.py + mutante |
| uguali.py | memoria (due interpreti) | no nel piano → MEDIO 1 (si vede: processo ucciso, non silenzioso) |
| misura | divisione rifatta peggiore | no nel piano → ALTO 2 (silenzioso: porta a B1) |
| misura | nome senza `tl2axi4/count` | no → MEDIO 2 (silenzioso: zeri) |

Critical gaps (nessuna prova, nessun errore, silenzioso): 2 (ALTO 2 e MEDIO 2).

## Parallelizzazione

Sequential implementation, no parallelization opportunity (una macchina da 15 GB: le compilazioni non stanno insieme).

## Implementation Tasks

- [ ] **T1 (P1, human: ~1h / CC: ~10min)** — PIANO-A2 sez. 7 — decidere con i margini
  - Surfaced by: ALTO 1 — sez. 7 "il VCPL non sale più dell'1 %"
  - Files: docs/rtl-fpga/fase3a/a2/PIANO-A2.md
  - Verify: rilettura del revisore
- [ ] **T2 (P1, human: ~3h / CC: ~30min)** — passo 4 — misurare con le due divisioni
  - Surfaced by: ALTO 2, MEDIO 3
  - Files: lab/rtl-fpga/fase3a/a2/ (programma di misura con `fissa` e nomi `anticipa/` rimappati)
  - Verify: VCPL 5.058 e 20.165 parole a k 96 senza spostamento (sonda)
- [ ] **T3 (P2, human: ~1h / CC: ~10min)** — uguali.py — un processo per FNX-IR, stato per nome
  - Surfaced by: MEDIO 1
  - Files: lab/rtl-fpga/fase3a/a2/uguali.py
  - Verify: picco < 9 GB per processo
- [ ] **T4 (P2, human: ~30min / CC: ~5min)** — impacchetta.py — nome, ordine dei bit, casi limite
  - Surfaced by: MEDIO 2, BASSO 5, BASSO 6
  - Files: lab/rtl-fpga/fase3a/a2/impacchetta.py
  - Verify: caso a mano; `albero_contatori.py` vede 142 registri contatori
- [ ] **T5 (P3, human: ~30min / CC: ~5min)** — PIANO-A2 — testi: tempi, corse, matrice.py, B4, istruzioni
  - Surfaced by: BASSO 1-4, 7
  - Files: docs/rtl-fpga/fase3a/a2/PIANO-A2.md
  - Verify: rilettura

JSONL dei lavori: non salvato (il compito vieta file fuori da questo).

## Unresolved decisions

Nessuna aperta: D1-D8 decise da Claude con la raccomandazione, da rivedere da Mirco o dalla sessione principale.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted, 0 unverified premises
- Architecture Review: 3 issues found (ALTO 1, ALTO 2, BASSO 4)
- Code Quality Review: 5 issues found (MEDIO 2, MEDIO 3, BASSO 2, BASSO 5, BASSO 6)
- Test Review: diagram produced, 7 gaps identified
- Performance Review: 3 issues found (MEDIO 1, BASSO 1, BASSO 3)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user (nessun TODOS.md; i lavori sono T1-T5)
- Failure modes: 2 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex not_installed; native fallback unavailable (no Agent tool)
- Parallelization: 1 lanes, 0 parallel / 1 sequential
- Lake Score: 8/8

## Appendice: comandi delle sonde (in `/tmp/a2-rev1/`)

```
ulimit -v 12000000; python3 -I sonda.py /tmp/a2/c64/rocket.fnx
python3 -I velocita.py /tmp/a2/c64/rocket.fnx 4          # 24 s, picco 8778 MiB, 0,07 s per ciclo
python3 -I pacca.py /tmp/a2/c64/rocket.fnx pacco.fnx     # 2240 in 140 registri; sha 24bfe57ac07a2d78
python3 -I uguali_sonda.py … 20 {1,2,3} prima|dopo|confronta --tabella [--mutante]
python3 -I albero_forma.py /tmp/a2/c64/rocket.fnx
(da fase2/) venv/python -B analisi/albero_contatori.py /tmp/a2-rev1/pacco.fnx 8 96     → pacco-k96.txt
(da fase2/) venv/python -B analisi/misura_fra_fpga.py /tmp/a2-rev1/pacco.fnx 8 --k 96  → pacco-k96-sposta.txt
venv/python -B stessa_divisione.py prima|memr|dopo …                                   → stessa-*.txt
python3 -I margini.py
```

Suppressed findings: nessuno.

## Review Log (non salvato)

Il compito vieta file fuori da questo; i due comandi da far girare, se la sessione principale vuole registrare:

```
~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-21T19:30:00Z","status":"issues_open","unresolved":0,"critical_gaps":2,"issues_found":18,"mode":"FULL_REVIEW","commit":"fc8704cc"}'
~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"codex-plan-review","timestamp":"2026-12-21T19:30:00Z","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"codex not installed; Agent/Plan fallback not offered","phase":"plan-review","commit":"fc8704cc"}'
```

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (plan-review), not installed; native fallback unavailable | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (not persisted) | ISSUES OPEN | 18 issues, 2 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not installed; Agent/Plan fallback not offered); no findings.
- **VERDICT:** nessuna revisione CLEAR; eng review required (esito del revisore: NON PULITO, 2 ALTO, 3 MEDIO, 6 BASSO).

NO UNRESOLVED DECISIONS
