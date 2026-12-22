# Opzione pacchi: revisione delle correzioni del giro 5 sul codice (revisore indipendente, 22/12/2026)

Diff rivisto: `git diff dab27740 c16919d0 -- lab/rtl-fpga/fase3a/pacchi lab/rtl-fpga/fase3a/risultati/pacchi
docs/rtl-fpga/fase3a/pacchi/RISULTATI-PACCHI.md docs/rtl-fpga/fase3a/pacchi/gstack/13-correzioni-codice-giro5.md`
(7 file, +81 −12). Ho letto i rilievi del giro 5 (`12b-revisore-esterno-codice.md`, `12c-review-codice.md`) e le
correzioni (`13-correzioni-codice-giro5.md`, che fa parte del diff).

**Esito: PULITO.** 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO provati. I 4 rilievi corretti sono chiusi. Il motivo
scritto per 12b B1 regge, e l'ho verificato con una prova. Le correzioni non rompono niente: le due corse
lunghe danno uscite identiche a quelle salvate.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito su questa macchina, `/home/claude/strumenti/venv/bin/python -I -B`).** I temporanei e i
  miei programmi sono in `/tmp/rev14c.Uz3X/` (`s/mut.py`, `s/km1.py`). Il repo non è cambiato, tranne questo
  file: `git status` era vuoto dopo le corse.
  - `prova_pacchi.py 1000`: `PROVA PACCHI: OK`, esito 0, 7 min 24 s (con altri processi accesi). Le 4 righe sono
    identiche a `risultati/pacchi/prova-pacchi.txt` (`diff` vuoto). C'è anche `'next_diretto': 1810`.
  - `mutanti_pacchi.py 150`: `mutanti presi: 23 su 23`, esito 0, 18 min 57 s. Le 25 righe sono identiche a
    `risultati/pacchi/mutanti-pacchi.txt` (`diff` vuoto).
  - Le tre prove di A2, rifatte su una copia del commit (`git archive c16919d0`): `prova_impacchetta.py`,
    `prova_misura.py`, `prova_controllo.sh`. Ho scritto l'uscita nella stessa forma del file (`## nome`, uscita,
    `esito N`), e `tail -n +2 a2-prove.txt | diff - a2.out` è vuoto: il file salvato è l'uscita intera (38 righe).
  - 7 mutanti o generatori cambiati, ognuno con la prova completa a N 150 (`prova_spenta`, `prova_contatori`,
    `casi_apposta`, cioè quello che fa `mutanti_pacchi.tutta`). Sono eseguiti nel processo e nessun file cambia
    (tabelle sotto).
  - Il motivo di 12b B1: 20 circuiti a caso (semi 900-919), F 4, k 2, L 3, catene, `solo_tagliate=False`, alfa 3,
    compilati con il codice vero e con alfa tolto dal secondo passo (tabella sotto). Ho letto anche
    `dividi_fpga.py` (r. 58-222) e `compila_fpga.py` (r. 193-235, 287).
  - Ho letto per intero `compila_pacchi.py`, `prova_pacchi.py`, `mutanti_pacchi.py` e `prova_c64.py`, e le
    frasi cambiate di `RISULTATI-PACCHI.md` e di `13-correzioni-codice-giro5.md`, confrontate con il codice e con
    le uscite.
- **NON verificato:**
  - `prova_c64.py`: non l'ho rifatto, come chiesto. I numeri del 64 core li ho solo letti in `c64-k96.txt`;
  - chip veri diversi dal 64 core.

## Skill gstack

- `review` in modalità full review, con `--all-specialists`.
- `gstack-review-precision select --diff-base dab27740 --all-specialists` dà "Dispatching 10 specialists:
  security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting". Però conta 3.642 righe: guarda tutto il ramo da dab27740 (44 file, anche
  `g1-g2`, `obiettivo-uvm`, `fase3/aws`), non i 7 file del diff.
- In questo contesto non ho uno strumento per lanciare sottoagenti. Ho quindi applicato io, nel testo:
  - la checklist principale (Pass 1 e Pass 2);
  - le liste che toccano questo diff: testing, cross-cutting e gate integrity;
  - l'edge-case audit, nel testo (`EDGE-CASE AUDIT (inline)`, sotto).

  Security, data-migration, api-contract, design, performance, state-machines e simplification non trovano niente
  in questi 7 file: sono prove, uscite e documento, senza rete, dati, interfaccia o stati. Per gstack la
  revisione è registrata come `completed:false`, con `specialists: {}`.
- **Revisore esterno:** `gstack-codex-probe preflight` → `CODEX_MODE: not_installed`, quindi la skill non ha un
  revisore esterno. Questo rapporto è la seconda opinione indipendente: ho ricevuto solo i file e la domanda.
- **Passi saltati:** all'avvio la skill propone l'aggiornamento di gstack (1.111.7.0 → 1.113.1.0) e la domanda
  sulla telemetria. Non li ho fatti: servono domande all'utente, e l'aggiornamento cambierebbe la macchina.
- **Gate scan (`gstack-gate-diff dab27740`):** `listed=0 eligible=0`. Il diff aggiunge solo controlli
  (`next_diretto`, chiavi e valori di `fpga_pacco`) e non ne allenta nessuno.
- `PR type: application` (Python, uscite e documento).

## Risposte alle domande

### 1. Il controllo `next_diretto`: chiude 12b M1 e 12c B1

- **Il codice.** `prova_pacchi.py` r. 403-404 conta i registri con `tl2axi4/count` nel nome il cui `next` è un
  registro con `tl2axi4/count` nel nome. La r. 431 lo mette nella lista dei controlli di presenza (da N 100 in su).
  È proprio la correzione chiesta da 12b ("contatori con `next` in quelli dei contatori").
- **Il conto è giusto.** Su 1.000 circuiti dà 1.810, lo stesso numero misurato da 12c con un programma suo
  (928 con next = sé stesso + 882 con next = un altro contatore).
- **Il controllo scatta quando il caso sparisce.** Il generatore senza i due casi (`if k < 0.0` / `elif k < 0.0`)
  è quello con cui 12c aveva visto la prova passare.

  | caso (N 150) | esito |
  | --- | --- |
  | `gen_senza_next` | PRESO `Sbagliato: prova 3: nessun caso di next_diretto` (77 s) |
  | `gen_senza_se` (tolto solo next = sé stesso) | passa, `next_diretto=304` |
  | `gen_senza_se` + mutante `next = sé stesso accettato` | PRESO `ErrorePacchi: ... b0/tl2axi4/count_0: è il next diretto di b0/tl2axi4/count_0` |

- **Un conto solo per i due casi basta.** Il conto mette insieme "sé stesso" e "un altro contatore", come la
  frase del documento ("uguale a sé stesso o a un altro contatore"). Anche senza il caso "sé stesso", il mutante
  di 10b M1 resta preso. Il motivo: il ramo "un altro contatore" ricade su sé stesso quando non c'è un altro
  contatore largo uguale (`rnd.choice(altri) if altri else c`).

### 2. Il controllo di `fpga_pacco` in `fpga_giusta`: chiude 12b B2; il mutante nuovo è preso per il motivo giusto

- **Il codice.** `prova_pacchi.py` r. 190-194 chiede due cose:
  - le chiavi di `info['pacchi']['fpga_pacco']` sono i registri nuovi della mappa;
  - ogni valore è la FPGA dei suoi contatori (`fpga_nome`).

  Poi, come prima, la FPGA dei contatori è una sola e coincide con quella del padrone nel `doc`. Quindi ora
  `fpga_pacco` = FPGA nel `doc`. La riga `fpga_pacchi` di `prova_c64.py` (r. 73, "128 nella FPGA 3, 12 nella 6")
  viene da un campo che ora è provato: non sul 64 core, ma con lo stesso codice, sui circuiti a caso.
- **Il mutante nuovo** (`m_fpga_pacco_sbagliato`) cambia solo `info`, non la divisione. È preso al seme 0 da
  `fpga_pacco di b0/tl2axi4/count_pacco_0: ...`, cioè dal controllo nuovo: è il motivo giusto. Con F = 1
  `(0 + 1) % max(1, 2) = 1 ≠ 0`, quindi cambia anche lì.
- **I due mutanti di 12b B2 ora sono presi:**

  | mutante (N 150) | esito |
  | --- | --- |
  | F = 1, `fpga_pacco = {}` | PRESO `fpga_pacco: registri ['b0/tl2axi4/count_pacco_0'] in più o mancanti` (controllo delle chiavi) |
  | F > 1, `fpga_pacco` di `info` tutto 0 (la divisione resta giusta) | PRESO `fpga_pacco di b0/tl2axi4/count_pacco_0: 0, i suoi contatori in {2}` |

- **I controlli sul `doc` funzionano ancora.** Il controllo nuovo viene prima. Così due mutanti vecchi ("a
  cavallo, nella FPGA del primo contatore" e "registri nuovi nella FPGA 0") ora sono presi da lui, e non più dai
  controlli sul `doc` (il messaggio in `mutanti-pacchi.txt` è cambiato). Ho provato quei controlli con mutanti
  che lasciano `info` giusta o la mascherano:

  | mutante (N 150) | esito |
  | --- | --- |
  | divisione con i pacchi nella FPGA 0, `fpga_pacco` di `info` giusto | PRESO `b0/tl2axi4/count_pacco_0: nella FPGA 0, i suoi contatori in {2}` (controllo sul `doc`) |
  | a cavallo, con `fpga_pacco` di `info` uguale a quello che il controllo nuovo si aspetta | PRESO `b0/tl2axi4/count_pacco_0: contatori in FPGA [2, 3] in d0` (controllo `len(fs) != 1`) |

### 3. Le uscite intere in `a2-prove.txt`: chiude 12c B2

Ho rifatto le tre prove e `diff` è vuoto (38 righe, compresa l'intestazione che ora dice "uscite intere"). Tutte e
tre danno esito 0.

### 4. Le frasi cambiate del documento

- **12b B3.** In cima a `RISULTATI-PACCHI.md` (r. 5) ora c'è: "stesso FNX-IR impacchettato (sha256) e stessi
  numeri (VCPL della macchina e per FPGA, km1, parole, matrice 8 × 8, istruzioni per FPGA); il programma stesso
  non è confrontato byte per byte". Torna con `prova_c64.py` r. 52-70: confronta i due sha, k, vcpl, vcpl_fpga,
  km1, parole_scambiate, registri_nuovi, istruzioni_fpga e le 8 righe `coppie_da_*`, e non il `doc` né il `prog`.
  Torna anche con `c64-k96.txt`, dove sono tutti `uguale`. Chiuso.
- **"23 mutanti su 23"** e la voce "FPGA dei pacchi in `info` sbagliata": tornano con `mutanti-pacchi.txt` e con la
  mia corsa.
- **"uscite intere in `risultati/pacchi/a2-prove.txt`":** vero (domanda 3).
- **Il conto del giro 5** ("1 MEDIO e 4 BASSI, sulle prove e sulle frasi") torna:
  - 12b ha M1, B1, B2 e B3;
  - 12c ha B1 e B2;
  - 12b M1 e 12c B1 sono lo stesso rilievo, contato una volta.

  Così fanno 1 MEDIO e 4 BASSI. Anche le 5 righe della tabella di `13-correzioni-codice-giro5.md` tornano.
- **"vuole almeno un caso di ognuno … un contatore con next uguale a sé stesso o a un altro contatore":** ora è
  vero (domanda 1).

### 5. Il motivo di 12b B1 (non corretto): regge

Il motivo dice tre cose. Le ho verificate tutte e tre:
- **"il programma resta lo stesso, perché la divisione è fissata pozzo per pozzo".** In `dividi_fpga.py` alfa
  entra solo nel peso degli iperarchi (r. 177). Con `fissa`, `blocco` si prende tutto da `fissa[chiave(...)]`
  (r. 184-190), e KaHyPar non gira. Alfa quindi cambia solo `d.km1` (r. 222), non dove va un vertice. Lo dice
  anche la misura (`s/km1.py`, alfa tolto solo quando c'è `fissa`):

  ```
  compilati 20: programma uguale 20, km1 diverso 20
  ```

- **"`km1` è solo un numero di diagnosi".** `grep km1` in `lab/rtl-fpga/fase3a`: l'opzione e le sue prove usano
  `info['km1']` solo in `prova_c64.py` r. 61. Lì alfa è 1, il difetto, e quindi il mutante non cambia niente.
  Il documento cita km1 solo nella tabella del 64 core (alfa 1).
- **"il codice di oggi passa `alfa` in tutti e due i passi".** Vero: `compila_pacchi.py`, `divisione_fissa`,
  `return DF.dividi_fpga(g, F, alfa=alfa, fissa=fissa)`. Il primo passo è `DF.dividi_fpga(g0, F, alfa=alfa)`.

Il motivo dice "che l'opzione prende com'è da `compila_fpga`". Con `solo_tagliate=False` il numero lo calcola
la `divisione_fissa` dell'opzione, e `compila_fpga` lo copia in `info` (`compila_fpga.py` r. 213-217 e 287).
Messo così è impreciso, ma non cambia la conclusione: il programma è giusto, e il numero è giusto con il codice
di oggi. Non è un rilievo.

### 6. I numeri tornano con le uscite

- `prova-pacchi.txt` (identico alla mia corsa): 1.000 circuiti, 3.794 registri nuovi, 900 bus divisi, 448 con
  catene, 285 cattivi, `next_diretto` 1.810. Sono gli stessi numeri di `RISULTATI-PACCHI.md`, r. 17-19.
- `mutanti-pacchi.txt` (identico alla mia corsa): 23 su 23, come dice il documento.
- `a2-prove.txt`: identico alla mia corsa.

## EDGE-CASE AUDIT (inline)

Rubrica difensiva e da "chaos engineer" sulle righe nuove:
- `next(iter(fs))` gira su un insieme mai vuoto: ogni pacco viene da almeno una voce della mappa;
- mappa vuota → `fpga_pacco` vuoto → i due insiemi sono uguali, e va bene così;
- per F = 1, `fpga_nome` è tutto 0 e `fpga_pacco` è `{p: 0}`: i controlli passano sul codice giusto e scattano
  sul mutante;
- `f.regs.get(d['next'], {})` funziona anche quando il next è un nodo e non un registro;
- `sorted` della differenza simmetrica ordina solo stringhe.

EDGE-CASE AUDIT (inline): NO FINDINGS.

## Rilievi

### Confermati (errori provati)

Nessuno. Ho cercato errori negli 8 punti chiesti e non ne ho trovati di provati. Due note, che non sono rilievi
perché non sono errori:
- in `fpga_giusta` il controllo di `fpga_pacco` viene prima di `len(fs) != 1`. Per un pacco a cavallo di due FPGA,
  quindi, il messaggio parla di `fpga_pacco` invece che delle FPGA dei contatori. Cambia solo il messaggio, e i
  controlli sul `doc` restano provati (domanda 2);
- il limite di 12b B1 (`info['km1']` con alfa ≠ 1 e `solo_tagliate=False` non controllato) è scritto in
  `13-correzioni-codice-giro5.md`, ma non nel "NON verificato" di `RISULTATI-PACCHI.md`. Il documento però cita
  km1 solo per il 64 core, con alfa 1, quindi nessuna frase è falsa.

### Corretti (i rilievi del giro 5 sono chiusi)

1. **12b M1 / 12c B1 (MEDIO): chiuso.** C'è il controllo `next_diretto`, e scatta quando il caso sparisce
   (domanda 1).
2. **12b B2 (BASSO): chiuso.** Sono controllate le chiavi e i valori di `fpga_pacco`. Il mutante nuovo e i due
   di 12b sono presi dal controllo nuovo, e i controlli sul `doc` restano provati (domanda 2).
3. **12b B3 (BASSO): chiuso.** La frase in cima dice quello che `prova_c64.py` confronta (domanda 4).
4. **12c B2 (BASSO): chiuso.** `a2-prove.txt` è l'uscita intera (domanda 3).
5. **12b B1 (BASSO), scritto con il motivo: il motivo regge** (domanda 5).

### Aperti

Nessuno.

## Comandi

```
T=/tmp/rev14c.Uz3X; P=/home/claude/strumenti/venv/bin/python; R=/home/claude/fenvix/lab/rtl-fpga/fase3a/pacchi
$P -I -B $R/prova_pacchi.py 1000         # OK, identico al file salvato
$P -I -B $R/mutanti_pacchi.py 150        # 23 su 23, identico al file salvato
git archive c16919d0 lab/rtl-fpga docs/rtl-fpga/contratti | tar -x -C $T/copia
cd $T/copia/lab/rtl-fpga/fase3a/a2 && $P -I -B prova_impacchetta.py; $P -I -B prova_misura.py; bash prova_controllo.sh
$P -I -B $T/s/mut.py $R f1_vuoto|info_zero|div_zero_info_giusta|cavallo_info_mascherata|gen_senza_next|gen_senza_se|gen_senza_se+next_se_stesso 150
$P -I -B $T/s/km1.py $R 20
```

## Esito

Un giro: CRITICO 0, ALTO 0, MEDIO 0, BASSO 0. **PULITO** (zero CRITICO e zero ALTO provati).
