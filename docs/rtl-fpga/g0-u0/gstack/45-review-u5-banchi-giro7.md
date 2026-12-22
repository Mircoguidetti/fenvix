# Revisione gstack `review` (full review, `--all-specialists`) di U5 proposta 2, i tre banchi UVM: giro 7 (22/12/2026)

## Bersaglio

- `git diff 61b94a63 1bfaefb4 -- lab/rtl-fpga/g0-u0/u5`: le correzioni del giro 6. Sono 5 file, 60 righe aggiunte e
  23 tolte: `banchi/RISULTATI.md`, `banchi/prove-d6/COME.md`, `banchi/prove-d6/rifai.sh`, il nuovo
  `banchi/prove-d6/regfile_due_blocchi.sv`, `banchi/risultati/prove-d6.txt`. `HEAD` è 1bfaefb4.
- Rapporti del giro 6 letti: `43-review-u5-banchi-giro6.md` e `44-revisore-esterno-u5-banchi-giro6.md`; le loro prove
  (`/home/claude/agw/rev-u5-gstack6/`, `/home/claude/agw/rev-u5-est6/`) solo lette, alcuni file copiati.
- Le mie prove sono in `/home/claude/agw/rev-u5-gstack7/` (`rifai/`, `mut/`, `albero/`, `eq/`, `maschera/`). Non ho
  rifatto la conversione intera della MMU. Nessun file del repository cambiato tranne questo rapporto.

## Domande

1. Ogni rilievo del giro 6 è corretto con un testo vero?
2. Le affermazioni nuove sono vere?
3. Ci sono errori nuovi?

## Esito: PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 2 |

Formato gstack: `Pre-Landing Review: 2 issues (0 critical, 2 informational)`. Nessun CRITICAL, quindi
`gstack-review-precision gate` non serviva. Nessun rilievo cambia un numero misurato o una conclusione.

## Rilievi (tutti provati)

### R1 (BASSO): i numeri di riga di `converti.py` sono quelli di prima del commit N5 d5f512aa, già vecchi al commit 1bfaefb4

Dove: `RISULTATI.md` r. 118 ("`converti.py` r. 1497-1535"), r. 121 ("r. 1518, `seq\.firmem\b`"), r. 174
("`converti()` r. 2295-2331"); `prove-d6/rifai.sh` r. 4 (r. 1497-1535) e r. 6 (r. 1518).

Fra 61b94a63 e 1bfaefb4 c'è il commit di N5 d5f512aa (22/12 09:49, 9 minuti prima di 1bfaefb4) che aggiunge 90 righe
in `mlir_da_verilog` (`git diff --stat 61b94a63 1bfaefb4 -- lab/rtl-fpga/fase1`: `converti.py | 138 +++--`). Prova:

    git show 61b94a63:converti.py → 1497 def memorie_tolte, 1518 la riga del re.match, 1535 return sorted(tolte), 2295 def converti(self)
    git show 1bfaefb4:converti.py → 1587 def memorie_tolte, 1608 la riga del re.match, 1625 return sorted(tolte), 2385 def converti(self)

A r. 1518 di 1bfaefb4 c'è altro codice, non l'espressione. Il testo cita anche la funzione e l'espressione, quindi si
trova lo stesso: per questo è BASSO. La parte di sostanza resta vera a 1bfaefb4: l'espressione è la stessa
(`(seq\.firreg|seq\.compreg|seq\.firmem)\b`, r. 1608), e in `converti()` (r. 2385-2436) `self._stato()` (registri,
S8c-bis) viene ancora prima delle reti (Q1, r. 2421).

Correzione proposta: r. 1587-1625, r. 1608 e `converti()` r. 2385-2436, con il commit a cui si riferiscono
("a 1bfaefb4"), così non invecchiano in silenzio al prossimo commit di N5.

### R2 (BASSO): per i 5 casi che passano `rifai.sh` controlla solo la parola "operazioni", che ogni conversione riuscita scrive: il numero di memorie della tabella non è controllato

Dove: `prove-d6/rifai.sh` r. 20-22 (`"sotto cima 0 operazioni"`, `"fpga_ram_varianti1 cima 0 operazioni" "fpga_ram_varianti2 cima 0 operazioni"`,
`... "regfile_due_blocchi rf2 0 operazioni"`) e `COME.md` r. 3 e tabella ("passa, 1 memoria", "passa, 2 memorie",
"passa (1 memoria)").

Il rilievo R3 del giro 6 era che lo script può prendere un altro esito per quello atteso. Per le fermate ora è
corretto (D6, `fpga_ram.mem`). Per i casi che passano no: la riga del riassunto del convertitore contiene sempre
"operazioni". Prova (`rev-u5-gstack7/albero/`, copia di `prove-d6/` con `n5-clock` e `fase1` collegati, solo letti):
con `fpga_ram_varianti1.v` sostituito da un `cima` senza memoria la riga è

    fpga_ram_varianti1 (top cima): uscita 0, atteso; cima: 0 operazioni, 1 registri, 0 memorie, ...
    esito: 0

cioè "atteso" con 0 memorie, dove la tabella di `COME.md` dice "passa, 1 memoria". È proprio il numero che i casi
`varianti1-2` servono a mostrare (1 e 2 memorie, la prova dell'errore di conteggio). Il testo di `COME.md` r. 3 ("la
parola attesa nell'ultima riga del log") è letteralmente vero, ma la parola non è quella della tabella.

Perché è BASSO: oggi i numeri sono giusti (li ho rifatti, sotto) e il riassunto mostra la riga intera. Conta solo per
chi usa lo script per controllare il convertitore dopo un cambio.

Correzione proposta: come parola attesa "1 memorie", "2 memorie", "0 memorie" (`sotto`, `v01`) e "1 memorie"
(`rf2`).

## Corretti (rilievi del giro 6, controllati con la prova)

- **gstack R1 / esterno MEDIO 1 (secondo errore di conteggio): corretto** (`RISULTATI.md` r. 117-130, `rifai.sh`
  r. 2-7). Il testo dice ora le due cause, perché 2 varianti passano, e che il secondo errore da solo fa passare una
  memoria sostituita con costanti. Rifatto con il convertitore di `HEAD`: `maschera2.v` (copiato da
  `rev-u5-gstack6/sonda/`) top `maschera2` esce con 0, "8 operazioni, 2 registri, 1 memorie" e
  `%12 = const 8 #5` nel modello; top `sola2` esce con 2, "memoria senza valore iniziale ... sola2.m2". L'unico
  messaggio di `maschera2` è un AVVISO su un registro senza nome a `maschera2.v:11:33` (`m2[1]`), non sulla costante:
  "senza dirlo" è vero. Solo i numeri di riga sono vecchi (R1).
- **gstack R2 (fermate S3/Q1 sulle SRAM): corretto** (r. 172-177). Le due fermate sono scritte come RIPORTATO, con
  l'ordine dei controlli, e la stima è diventata "almeno mezza giornata, senza sapere quante altre fermate". L'ordine
  è vero anche a 1bfaefb4 (`_stato()` alla prima riga di `converti()`, Q1 a r. 2421). La frase del punto 3 "con il
  conteggio corretto la copia con lo 0 non serve più" è rimasta, ma ora il punto 1 dice che la strada senza lo 0 si
  ferma su Q1: non è falsa.
- **gstack R3 (`rifai.sh` guardava solo l'uscita): corretto per le fermate, non per i casi che passano** (R2 qui
  sopra). Provato anche che la parola delle fermate funziona: con `fpga_ram_varianti3.v` cambiato (indice di 9 bit)
  la fermata resta la stessa e la parola `fpga_ram.mem` c'è; con `fpga_ram_varianti1.v` cambiato l'uscita resta 0
  (R2).
- **gstack R4 (copia con la RAM a 0 mai controllata con i 5 test): corretto** (r. 30-33). `prova_mmu_init0.sh`:
  `grep -c "make\|obj_dir\|_test"` dà 0, quindi "non fa girare test" è vero.
- **gstack R5 ("almeno tre cose"): corretto** (r. 147-151: "almeno quattro ... più quelle che si vedranno dopo", con
  il conteggio, il clock della cella, l'uscita su due righe e S8c-bis).
- **Esterno MEDIO 2 (regfile riscritto che passa già oggi): corretto** (punto 2, r. 179-190).
  `prove-d6/regfile_due_blocchi.sv` è `rev-u5-est6/rf2.sv` con 2 righe di commento in più (`diff`: solo quelle).
  Passa: "rf2: 14 operazioni, 2 registri, 1 memorie" (`rifai.sh`, sotto). Ho rifatto il banco Verilator del revisore
  esterno (`rev-u5-est6/eq/tb.sv`) con i file del repository (`regfile_riscritto.sv` e `regfile_due_blocchi.sv`):
  20.000 cicli, `fine: differenze 0` con `+verilator+rand+reset+0` e `+1`. Con `+2` (valori a caso) le differenze sono
  38, perché le due istanze partono con memorie a caso diverse: non è una differenza della logica, e il testo parla
  solo di 0 e 1. A mano: la scrittura avviene in tutti e due solo al fronte del clock con `rst_n` alto e `wr_en`, e la
  lettura solo con `!wr_en && rd_en`: stessa logica. "Il chip pubblicato si ferma su due regole giuste": Q2d è una
  regola voluta (`converti.py` r. 101, "valori iniziali ... che circt-verilog 1.165 perde (MISURATO)"; FNX-IR v2
  r. 135), quindi vero.
- **Esterno BASSO 1 (la correzione scritta non si poteva fare): corretto** (r. 127-130: "togliere i doppioni della
  sonda per modulo, nome e posizione ... e contare solo le righe `seq.firmem` vere").
- **Tabella "Revisioni", riga 6:** gstack PULITO 0/0/2/3 (`43-`) ed esterno PULITO 0/0/2/1 (`44-`): tornano.

## Confermati (affermazioni nuove, con la prova)

- `bash lab/rtl-fpga/g0-u0/u5/banchi/prove-d6/rifai.sh /home/claude/agw/rev-u5-gstack7/rifai` con il convertitore di
  `HEAD` (quindi dopo d5f512aa): uscita 0, 6,2 s, `riassunto.txt` uguale byte per byte a `risultati/prove-d6.txt`
  (`diff`: niente), 8 casi più `esito: 0`. Il commit di N5 non ha cambiato nessun esito.
- `regfile_due_blocchi.sv` passa il convertitore (riga sopra) e `rifai.sh` trova il file `.sv` (r. 24,
  `F=$QUI/$1.v; [ -f "$F" ] || F=$QUI/$1.sv`).
- Secondo errore di conteggio: l'espressione `(seq\.firreg|seq\.compreg|seq\.firmem)\b` prende anche
  `seq.firmem.read_port` (il `\b` vale davanti al punto); è a r. 1608 di 1bfaefb4, non a r. 1518 (R1).
- Fermate S3/Q1 sulle SRAM: scritte come RIPORTATO (revisori dei giri 5 e 6, rifatte dal revisore gstack del giro 6);
  non le ho rifatte. L'ordine dei controlli che le mette dopo i registri: confermato a 1bfaefb4 (sopra).

## Nota per chi mi ha lanciato (non è un rilievo, nessun voto)

La riga 5 della tabella "Revisioni" diceva "per la regola del progetto la rilettura di queste correzioni aspetta
Mirco"; ora dice "la rilettura delle correzioni l'ha chiesta il coordinatore". CLAUDE.md: "Se dopo 5 giri non è ancora
pulito, mi fermo e lo dico a Mirco con i rilievi che restano". Non posso verificare se Mirco è stato avvisato o ha detto
sì: lo segnalo perché la richiesta di un agente non è il sì di Mirco.

## Come ho seguito la skill (gstack `review`, modalità full con `--all-specialists`)

- Letti `review/SKILL.md` e `sections/full-workflow.md`; per le altre sezioni ho seguito quello che il giro 6 aveva già
  letto per intero (`43-`, ultima sezione), senza rileggerle tutte.
- `gstack-skill-start --skill review`, `gstack-review-log --start review` e `--start edge-case-audit`: fatti.
- Gate scan (`gstack-gate-diff 61b94a63`): `listed=1 eligible=0 inspected=0 unread=0`; quindi `Gate edits: none
  detected (1 listed, 0 eligible; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: c,cpp)`.
  Termini vietati: nessuna lista (`BANNED_TERMS: none`).
- `gstack-review-precision select --all-specialists`: 10 specialisti (contava 2.363 righe perché da 61b94a63 al
  lavoro corrente ci sono anche N5, fase3a e g1-g2; il bersaglio vero sono 83 righe in 5 file). **In questa sessione
  non c'è lo strumento per lanciare altri agenti** (manca `Agent`): gli specialisti e l'edge-case audit in modalità
  subagente non sono partiti. Ho applicato io, in linea, le liste che toccano questi file (testing e cross-cutting su
  `rifai.sh`: da qui R2; boundaries-contracts: codici di uscita di `rifai.sh`, provati; gli altri specialisti non hanno
  niente da guardare in testo e uno script che legge e scrive solo nella sua cartella). Per la regola della skill la
  revisione è quindi `completed:false`: copertura che manca, non pulito della skill. Il revisore esterno indipendente
  lo lancia chi mi ha lanciato.
- `EDGE-CASE AUDIT (inline):` su `rifai.sh`: file né `.v` né `.sv` (python esce con 1, "NON ATTESO", esito 1);
  cartella con spazi (citata); `tail -1 | grep -q` con `pipefail` (tail legge tutto prima di scrivere: nessun
  SIGPIPE); `e=1` perso nella pipeline ma ripreso dal `grep` finale. Nessun rilievo nuovo oltre a R2.
- Codex: `CODEX_MODE: not_installed`.
- Domande della skill che non potevo fare (telemetria): non fatte, telemetria spenta.
