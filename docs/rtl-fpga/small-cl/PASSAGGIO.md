# Passaggio: il circuito piccolo per una FPGA vera (25/12/2026)

Per chi riprende il lavoro e vede solo questo repository. **Il lavoro è ripartito il 25/12 alle 14:49** con il sì di Mirco, a 14 stadi, dopo una sosta di qualche ora: non è finito. Non si è speso niente e non si è acceso niente su AWS.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, tutto in simulazione o con AWS e Vivado finti:**
- i 28 programmi di prova sono registrati con una forma sola e danno i valori del modello;
- il programma che carica e comanda la scheda funziona sul circuito intero, con i due orologi (210 MHz i core), passando solo dalle porte di AWS: tutte le registrazioni con ogni FPGA al posto di quella vera (74 corse, il 28/12 sul circuito nuovo), e 48 guasti messi apposta;
- le registrazioni, rigirate con la FPGA vera a ogni numero e dalle due partenze (`test_recordings.py`): tutte giuste, 148, rifatte il 28/12 sul circuito nuovo;
- il programma delle 20 ore dentro `on_machine.sh` com'è, con macchina finta: 11 casi su 11, con lo spegnimento dello scambio chiesto al circuito;
- su Rocky Linux 8.10 con gcc 8.5.0, dai soli tre file che la macchina scarica: l'SDK di AWS e il nostro programma si compilano senza avvisi, e senza scheda il programma dice che ha fallito (corsa GitHub 51822630993, `tests/rocky8.sh`);
- 8 guasti mirati ai limiti dei contatori (agenda a 10 bit, periodo, NOP e raccolta a 12, programma a 10, memoria a 6, due della pausa): visti 8 su 8. Chi li vede: `l-agenda`, `l-period` (periodo), `l-long` (raccolta e NOP), `l-code`, `l-index`; i due della pausa li vede `dense 22`, in una ripetizione su quattro, e il programma `pauses` su di loro non è stato provato. `l-period` da solo non vede il NOP a 12 bit;
- la sintesi può lasciare il file per l'immagine FPGA, in chiaro o cifrato, e lo salva prima dello spegnimento.

**NON verificato:**
- niente su AWS vero e niente su una FPGA vera. Se AWS accetta un file in chiaro, e se la nostra licenza di Vivado sa cifrare un circuito finito (AMD chiede "an IEEE-1735 V2 encryption license"), si sa solo provando;
- i 307 guasti e i bit bloccati a 0: sul circuito nuovo ne sono finiti una parte, poi il lavoro è stato **fermato il 28/12 con il sì di Mirco**: `FERMO-28-12.md`;
- il driver XDMA: lo compila la macchina vera, con il suo kernel; in un contenitore non si può provare.

## 1. Dove sta
Codice in `lab/rtl-fpga/small-cl/`, documenti qui. Il disegno è in `PIANO.md`; l'incarico è in `../lavori-lanciabili/CONTROLLO-25-12-orologio.md` (§1 e testo 1). Base: 73e28dc2; programma host copiato da cf7e81b5 (`host/from-host-v4/`, con le impronte).

| Pezzo | File | Stato |
| --- | --- | --- |
| A. Una forma sola | `shape.json`, `shape.py`, `tests/shaped.py`, `tests/shape_programs.py` | scritto; le grandezze volute sono tutte raggiunte. Mancano i risultati dei bit bloccati a 0 |
| B. Registrazioni | `tests/record.py`, `tests/words.py`, `tests/test_recordings.py` | registrate e rigirate tutte |
| C. Caricatore | `host/`, `bench/`, `tests/cl_build.py`, `tests/on_the_circuit.py` | scritto e provato |
| D. Programma delle 20 ore | `host/run.c` (`small_run memory`, `short`, `long`) | scritto e provato, anche `long` fino alla sua fine; `aws/small_payload.sh`, e `aws/pack.py` che fa i due archivi da scaricare |
| E. Sintesi per l'immagine FPGA | `aws/`, `tests/test_commands.py` | scritto e provato |

Le registrazioni nel repo sono solo nell'archivio `aws/small-recordings.tar.xz`; si rifanno in circa 2 minuti con `record.py`. Quelle di oggi sono fatte sul circuito del 28/12 (a8486154, con i pezzi nuovi del core): 102 file, 28 programmi su 28 uguali al modello. Il ventottesimo, `lanes`, è nuovo: usa tutte le corsie della raccolta con tutti i numeri di parola.

## 2. Come si rilancia
Servono Verilator 5.054, Yosys, il kit AWS al commit c0671419, `awscli==1.46.3` in un venv e un `tclsh` 8.6 (qui: il pacchetto `tk` 8.6.13 di conda-forge aperto in una cartella, senza installare niente). Variabili: `AWS_FPGA`, `FNX_KIT_BASE`, `FNX_AWSCLI`, `FNX_TCLSH`, `FNX_YOSYS`, `SMALL_BUILD`.

| Comando, da `lab/rtl-fpga/small-cl/` | Durata, 4 processi | Esito |
| --- | --- | --- |
| `python3 tests/record.py CARTELLA` | 2-3 minuti | 28 su 28 uguali al modello |
| `python3 tests/on_the_circuit.py good CARTELLA` | 12-35 minuti | 74 su 74 (72, poi `lanes` da solo) |
| `python3 tests/test_recordings.py` | 1-2 ore | 148 su 148 (144, poi `lanes` da solo) |
| `python3 tests/on_the_circuit.py faults CARTELLA` | 8 minuti | 48 su 48 |
| `python3 tests/test_payload.py` | 12 minuti | 11 su 11 |
| `python3 cost.py CARTELLA`, e `cost.py --counted <uscita di good>` | secondi | dentro i tetti |
| `python3 aws/pack.py --check CARTELLA` | secondi | archivi uguali ai file |
| `python3 tests/on_the_circuit.py stop CARTELLA` | 2 minuti | passa |
| `python3 tests/test_commands.py` | 10-35 minuti | 36 gruppi su 36 il 28/12, anche con il nome nuovo del clock, con la forma 512, `bram` e 14 stadi; vedi sotto |
| `python3 ../core-v4-shell/aws/prova_design.py --taglia "4 3 32768 fff 512 bram 14 0"` | 1-2 minuti | passa |

Il kit di `FNX_KIT_BASE` deve avere dentro i due sottomoduli (`git submodule update --init hdk/common/ip hdk/common/shell_stable/hlx`, con `GIT_LFS_SKIP_SMUDGE=1`). Senza, `test_macchina_rapporti_tempo` non passa nel caso `ip_assenti`, anche con i comandi originali: era questo il gruppo che il 25/12 mattina non passava.

**Core con meno memoria (f646392f), 25/12 pomeriggio.** Applicata `lab/rtl-fpga/fewer-bram/for-small-cl/small-cl.patch`: due variabili in più nei comandi, `FNX_CODA=512` e `FNX_CASSETTA=bram`, che sono la forma di sempre (le stampa `shape.py --exports`). Le registrazioni rifatte sono identiche a prima, 84 file su 84; sul core nuovo il caricatore dà 60 su 60, i guasti 48 su 48 e `stop` passa. In più, prima di dare per buona una sintesi, `afi_on_machine.sh` guarda la coda degli invii nel circuito finito: se in un core ha un numero di posti diverso da `FNX_CODA` il file non è buono (caso `coda`); se Vivado ha cambiato nome a quel registro e non si può contare, lo scrive e basta (caso `coda_ignota`); se la riga dei rapporti non elenca tutti i core, il file non è buono (caso `coda_nascosta`). Se Vivado mette la cassetta altrove i valori non cambiano: si scrive, e il file resta buono (caso `forma`).

**Il programma `l-agenda` corretto (25/12 sera).** Il guasto "agenda: ciclo a 10 bit" passava senza essere visto, con il vecchio `l-agenda` e con altri cinque programmi provati (0, 1, 2, 3, 5). Due motivi: la FPGA in prova guardava la seconda scadenza prima del ciclo 6, quindi aspettava in anticipo e leggeva lo stesso il valore giusto; e nella scheda simulata ogni ciclo conta come un microsecondo, quindi con un periodo di 5.000 cicli il messaggio tenuto in ritardo partiva subito. Adesso il periodo è di 1.120 cicli e le due FPGA si aspettano a vicenda. Il guasto taglia anche la scadenza dei crediti, ed è quella che ferma la ripetizione per prima, al giro 0; con la sola scadenza di arrivo tagliata si ferma al giro 3, per il valore vecchio (provato dal revisore). Cambia una registrazione sola su 24: gli altri 81 file sono identici, e si sono rifatte solo le prove di quella.

Nota per `f2-exchange-prep`: il suo `l-agenda` ha lo stesso periodo di 5.000 cicli. Il thread dello scambio lo ha confermato il 25/12: il suo `l-agenda` non vede quel guasto, ma lo vede il suo programma `code` (2 volte su 4).

## 3. Che cosa manca
**Il circuito nuovo è dentro dal 28/12** (a8486154) e le prove lunghe annullate il 27/12 si rifanno su quello, una volta sola, come deciso in `DECISIONE-GUASTI-26-12.md`. I log vecchi non ci sono più.

1. **Fermato il 28/12: che cosa è finito e come si riprende sta in `FERMO-28-12.md`.** `small-cl-faults.yml`: corsa 52306058229, 102 parti di `circuit_faults` (307 guasti); corsa 52317342905, le prime parti di `stuck` (24 in tutto, ogni bit di ogni registro tenuto a 0). I log si salvano con `python3 tests/collect.py CORSA CARTELLA`. Come si legge:
   - le parti `stuck` finiscono **rosse anche se vanno bene**, finché l'elenco `tests/not_seen.txt` non c'è: conta la riga `part i/24 done`. Con i 24 log: `python3 tests/shaped.py stuck --new <log>`, che scrive l'elenco e ne toglie i bit che vede `lanes`;
   - nelle parti `circuit_faults`: `HOLE` è un difetto vero; `UNDECLARED` e `STALE` dicono quali nomi entrano o escono da `tests/not_shown.txt`, che oggi è la copia di quello di `f2-exchange-prep`;
   - una parte da rifare: `tests/run_on_github.txt`, per esempio `circuit_faults 102: 5 17`, e push. Due corse di commit diversi vanno insieme, 4 macchine ciascuna;
   - `tests/given_a_one.json.xz` tiene le risposte lente e uguali per ogni parte di `stuck`. Se cambiano circuito, programmi o banco la chiave non torna più e ogni parte le ricalcola: per rifarle, `python3 tests/shaped.py stuck --ones`, fra 80 e 145 minuti su 4 processori (312 minuti di processore e 144 di orologio MISURATI, con altre prove accanto);
   - `python3 tests/core_sees.py`: due bit che le prime 24 registrazioni e `lanes` non vedono (il 2 della maschera di fermata e il 2 di `cf[]`) li vedono le prove del core; il bit 86 di `passo[]` lo vede `lanes`.
2. **Se il core cambia ancora,** registrazioni, archivi e prove vanno rifatti; un comando nuovo in `lancia.sh` fa fermare `make_commands.py --check`.
3. L'innesto (prova 9), quando il coordinatore conferma le tre condizioni; prima le prove da 1 a 7 sui file di quel giorno.

## 4. Se il motore cambia forma
| Resta valido | Va rifatto |
| --- | --- |
| Pezzo E: guarda dentro il circuito solo per contare i core e i posti della coda. Se cambiano i comandi di `core-v4-shell/aws` o di `f2-exchange-prep/aws`, `make_commands.py` si ferma e dice quale riga non torna | Le registrazioni e la forma: un comando, se cambiano solo i numeri di `shape.json` |
| Il modo: una FPGA vera in mezzo a FPGA finte, le parole sigillate con forma e impronte, il rifiuto prima di toccare la scheda | I programmi che arrivano ai limiti (`shape_programs.py`): ogni limite nuovo ne vuole uno nuovo |
| Il banco con i due orologi e i guasti della porta AWS (scrittura persa, orologio perso, lettura tutta a 1, driver assente) | `board.c`, se cambiano i registri o le zone di memoria del core |
| `run.c`: giri, conti, stop, riassunto | La parte di `board.c` e del banco che conosce lo scambio, se lo scambio cambia |
| I fatti verificati sul kit e su Vivado (`PIANO.md`, e §5 qui) | Il numero di MHz: sta in `shape.json`, da rifare con la sintesi del motore nuovo |

## 5. Fatti da non cercare di nuovo
- **Cifrare un circuito finito:** `write_checkpoint [-key <file>] -encrypt <file>`; senza `-key` usa la chiave pubblica di AMD; vale solo per il progetto intero ([UG835](https://docs.amd.com/r/2024.1-English/ug835-vivado-tcl-commands/write_checkpoint), [UG1118](https://docs.amd.com/r/2025.2-English/ug1118-vivado-creating-packaging-custom-ip/Encrypting-a-Checkpoint-with-Vivado)).
- **La chiave del kit AWS** non contiene il diritto `xilinx_schematic_visibility`: con i sorgenti cifrati così com'è, i nostri controlli non leggerebbero i nomi. `afi_on_machine.sh` lo aggiunge sulla macchina.
- **Il deposito** cancella da solo quello che sta in `dcp/` dopo 30 giorni.
- **Il conto alla rovescia:** con l'opzione il tetto della macchina è 1.160 minuti invece di 1.100, massimo 18,62 € invece di 17,66 € (cambio del 24/12/2026).
- **Il clock dei core si chiama `fnx_core_clk` dal 28/12:** `clk_core` è già un clock della shell di Amazon, e la sintesi dei 306 core si è fermata per quello (`../clock-250/GUASTO-28-12.md`). Il nome sta in `core-v4-shell/aws/make_clock.py`; `make_commands.py` lo porta qui, tranne che in `afi_on_machine.sh`, scritto a mano: `test_commands.py` controlla che sia lo stesso.
- Una DMA perde il bit 1 di 0x34 se l'orologio dei core cade: va riletto dopo ogni DMA.
- L'errore 6 dello scambio (computer fermo) scatta dopo 2,1-3,1 ms.
- `random 2` non entra in questa forma: chiede 512 registri di rete, ce ne sono 256. Si usano i semi 1, 3 e 8.

## 6. Limiti da scrivere nei risultati finali
- Quasi tutti i programmi si simulano con 64 parole di memoria per core; il circuito vero ne ha 32.768. Tutte le parole le tocca solo la prova di memoria.
- Le tabelle dei lotti (zone 1-5) sono di sola scrittura: un bit cambiato durante il carico si vede solo se il programma lo usa. In `stop` tre bit cambiati su zone diverse non si sono visti.
- Tre casi rari in cui il programma sbaglia verso la prudenza: `gstack/03-review-codice.md`, giro 2.
- Una FPGA sola: il traffico fra due schede vere non lo prova niente di tutto questo.

## 7. Revisione
Piano: 2 giri, pulito. Codice dei pezzi C ed E: giro 1 (gstack `review` completa e revisore esterno) 0 critici, 3 alti, 3 medi, 2 bassi, tutti corretti; giro 2 (revisore nuovo) **pulito**, 3 bassi scritti e non corretti. Rapporto: `gstack/03-review-codice.md`. Programma delle 20 ore, archivi, costi, patch del core con meno memoria: `gstack/04-review-20-ore.md`.
