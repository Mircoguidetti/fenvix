# Passaggio: il formato v4 del compilatore (A3), per chi vede solo il repository (25/12/2026, aggiornato il 28/12)

**In breve. A3 è fatto.** Il compilatore scrive il programma vero del core v4 per 1-8 FPGA, con `XRCV`, scadenze e corsia. Sta in un'altra cartella, `lab/rtl-fpga/multi-fpga/`, che usa questa da fuori: qui non è cambiata nessuna riga. Per lavorarci si parte dal suo `README.md` e da `../multi-fpga/PIANO.md`; i numeri sono in `../multi-fpga/RISULTATI.md`.
**I §2, §4, §5 e §7 qui sotto sono il foglio com'era prima di A3:** restano per capire le scelte, non sono lavoro da fare. Servono ancora il §3 (che cosa leggere) e il §6 (le trappole).

**Che cosa sapere prima di toccare `multi-fpga/`** (28/12):
- **Le impronte.** `python fingerprints.py` ricompila 2.000 chip piccoli e confronta programma e rapporto, byte per byte; quelle di lr10 sono in `github/golden_lr10.txt`. Un programma che cambia si dichiara, non si rigenera il file per farlo passare.
- **Nomi e parametri delle funzioni li usano altri:** `rich-instructions/`, `lane-circuit/`, `host-lane/` e il ramo di UVM. Dopo un cambio si rilanciano `rich_tests.py`, `compiled5.py`, `words.py` e `run_early.py`. Li usano anche `lr10-v4-run/` (`check_random.py`) e `more-splits/` (`table.py`).
- **Prima di dire no**, `remedies.py` prova altre disposizioni: istruzioni spostate in core vicini, niente corsia, memorie pareggiate. Parte solo quando tutti i semi sono stati rifiutati, quindi non tocca i programmi che escono già.
- **Le prove lunghe** (guasti, modifiche fatte a macchina, lr10) si scrivono in `github/checks.txt` e girano su macchine gratuite, ma solo dal ramo scritto in `.github/workflows/multi-fpga-checks.yml`.
- **Che cosa manca:** `../multi-fpga/RIPRESA.md`.

Parole usate: **core v4** è il nostro processore dentro la FPGA; **lotto** è un gruppo di parole mandato insieme a un'altra FPGA; **scadenza** è di quanti cicli un lotto può arrivare dopo l'inizio del ciclo del chip che lo usa; **cassetta** è la piccola memoria di ogni core dove arrivano le parole da fuori: dalle altre FPGA e dall'host, cioè gli ingressi del chip; **`XSEND`** e **`XRCV`** sono le istruzioni che mandano e leggono quelle parole; **X** è quanto dura lo scambio; **periodo** è quanti cicli di clock servono per un ciclo del chip.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** quello che è chiuso (revisioni in `gstack/`, fino a 41b; numeri in `RISULTATI-compilatore-v4.md` e `RISULTATI-lotti-invii.md`). Limiti, formato e file citati qui sono stati letti nel codice e nei documenti del ramo il 25/12/2026.
- **NON verificato:** i giorni di A3 sono STIMATI. X fra FPGA vere è STIMATO: nessuna prova con più FPGA su AWS. I programmi in formato v4 con più FPGA li fa `multi-fpga/`, e girano solo in simulazione. Lo stato degli altri lavori cambia ogni giorno: va riletto prima di partire.

## 1. Che cosa è chiuso
| Pezzo | File | Chiusura |
| --- | --- | --- |
| Prima parte: da FNX-IR a programma ISA v2 per F FPGA | `compila4.py`, `dividi4.py`, `tempi.py`, `registri4.py`, `documento.py`, `controlla4.py` | giri 19 e 20 puliti |
| Lotti e ordine degli invii (`--exchange`, `--batches`, `--row-cost`) | `batches.py`, `check_batches.py`, `test_batches.py` | giri 22 e 23 puliti |
| Maschera delle memorie per la sintesi | `memory_mask.py` | con i lotti |

I file sono in `lab/rtl-fpga/compilatore-v4/`. L'esito della corsa lunga su GitHub Actions è in `non-finito/CONSEGNA.md`.
Con `--exchange` il compilatore scrive il programma v2 di prima **più** `NOME.batches.json`, con i lotti. Quel file è una descrizione: nessuna macchina lo carica. A3 lo fa diventare un programma.

## 2. Da dove parte A3
1. **Il via di Mirco:** il 25/12 ha chiesto di non far partire niente di nuovo da questo account; A3 lo fa una sessione dell'altro.
2. **L'innesto A delle memorie da file** (modifiche 1, 2 e 3) **è già sul ramo comune** `claude/agenti` (merge `5bbe2b14`, `docs/rtl-fpga/memory-images/INNESTO-A.md`). Ha cambiato gli stessi file di A3: `compila4.py`, `fronte.py`, `documento.py`, `prove.py`, `test_batches.py`, `coverage_check.py`, `mutants.txt` e `rules_batches.txt` (elenco: `lab/rtl-fpga/memory-images/ported/2-compiler.patch`). Dopo ogni cambio al compilatore si rilanciano anche le sue prove, `prove_circuits.py` e `proofs/changed_mutants.py` (`docs/rtl-fpga/memory-images/PASSAGGIO.md`): un errore nella parte delle immagini le nostre possono non vederlo.
3. Si parte dal ramo comune **dopo** l'innesto, non da `claude/project-thread-4rvlj8`.
4. **Se serve cambiare un file della modifica 5, ci si ferma e si chiede al coordinatore:** prima entra la 5. L'elenco è nelle righe `+++` di `lab/rtl-fpga/memory-images/ported/5-core-v4-lane.patch`; ci sono fra gli altri `ISA-v4.md`, `isa-v4/modello_v4.py`, `core-v4/modello/carica4.py`, `core-v4/prove4.py` e `lane-compiler/compile_lane.py`.

La scelta del core è fatta: core v4 (229,9 MHz nella sintesi di prova, `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-sintesi.md`). In `lab/rtl-fpga/tabella-di-marcia/works.csv` A3 vale 5 giorni; dopo viene L1, lr10 nella forma finale.

## 3. Che cosa leggere prima, in ordine
1. `CLAUDE.md`: le regole di Mirco. Poi `non-finito/CONSEGNA.md`.
2. `PIANO-compilatore-v4.md` §2, §5 (la seconda parte: è A3) e §6; `PIANO-lotti-invii.md`; `RISULTATI-lotti-invii.md`, anche i limiti scritti.
3. `docs/rtl-fpga/isa-v4/ISA-v4.md`: §2.4 e §2.5 (i posti dei registri), §5 (lotti, scadenze, perché non si blocca), §8 (il file, con un esempio).
4. `docs/rtl-fpga/core-v4/PROGETTO-core-v4.md` §2.1, §4 e §5.
5. `docs/rtl-fpga/quota-scambio/RISULTATI.md` e `docs/rtl-fpga/divisione-urgenti/`.

**Codice che esiste già, da usare e non riscrivere:**
| Serve per | File in `lab/rtl-fpga/` |
| --- | --- |
| grafo con `XSEND` e `XRCV`, scadenze, periodo, controllo a parte | `quota-scambio/`: `rete.py`, `scambio.py`, `verifica.py`, `controlla.py`. **Fatti solo per 8 FPGA** (trappole, §6) |
| modello Python v4 | `isa-v4/modello_v4.py` |
| caricatore con i limiti, modello C++ | `core-v4/modello/`: `carica4.py`, `motore4.py`, `motore4.cpp` |
| circuito vero in Verilator, F macchine | `core-v4/banco/rtl4.py` |
| da v2 a v4 con una FPGA sola | `core-v4/chip/chip4.py` |
| prove del core | `core-v4/prove4.py` |

`quota-scambio/`, `isa-v4/`, `core-v4/`, `lane-compiler/`, `o8-memorie/` e le `fase*` sono di altri lavori: si usano da fuori, non si cambiano.

## 4. I passi, in ordine
0. **Un piano corto e rivisto** (skill `plan-eng-review` più revisore esterno), prima del codice: questo foglio non è un piano approvato.
1. **`XRCV` nel calendario, anche per gli ingressi del chip** (arrivano dall'host nella stessa cassetta: `chip4.py` lo fa già con una FPGA). Un `XRCV` per parola, in un core che la legge; agli altri lettori della stessa FPGA va con `SEND`. La cassetta ha 256 posti. **Di uno stesso lotto un core riceve al più 16 parole**, le altre entrano da un altro core e arrivano con `SEND` (ISA §9, PROGETTO §4): `scambio.entrate` non lo fa.
2. **Lotti con le scadenze.** Chi manda e chi riceve si accordano. La regola dell'ISA §5.4: ultimo `XSEND` + L + X ≤ periodo + scadenza. I lotti di oggi sono come scadenza 0.
3. **Ordine delle `voci`:** quello in cui partono i loro `XSEND`. Oggi è già così; va tenuto quando cambiano i tagli.
4. **Scelta fra i candidati** sul periodo, con `XRCV` e scadenze dentro.
5. **Il file v4** (ISA §8): `lotti` con `scadenza`, `cassetta`, costanti a 0 scritte in `init`, `XSEND` delle uscite dopo l'ultima scrittura, posti di stato mai condivisi, `derivati`, `pacchi`, `condizioni`. Mancano anche i lotti `ingresso`, `uscita` e `fermata`: oggi c'è solo `stato`.
6. **Prove**, dalla più veloce: caricatore, modello Python, modello C++, circuito in Verilator, chip veri con 2-8 FPGA.

Consiglio: arrivare presto a un chip piccolo con 2 FPGA, scadenze 0, che gira sul modello Python; poi aggiungere le scadenze. Così il formato si prova prima della parte difficile.

## 5. Come si chiude
- Ogni ciclo del chip è uguale all'interprete sul modello Python, sul modello C++ e sul circuito in Verilator, con 2-8 FPGA (per 8 FPGA il piano B del §6 accetta solo il modello C++, dichiarandolo).
- Il caricatore accetta tutti i programmi compilati; chi va oltre un limite è rifiutato dal compilatore con il motivo, non dal caricatore.
- Il periodo del circuito non è più lungo di quello calcolato.
- **Senza le opzioni nuove i programmi escono identici a prima:** `golden.py` passa senza rigenerare i casi vecchi.
- Prove, guasti (`prove.py guasti`, `test_batches.py`), regole e cambiamenti a macchina (`coverage_check.py`) passano, con pezzi nuovi per il codice nuovo.
- Ogni giro: gstack `review` completa (`--all-specialists`) più un revisore esterno nuovo, che riceve solo i file e la domanda. Finisce quando sono puliti tutti e due.
- Risultati, `CONSEGNA.md` e questo foglio aggiornati; poi merge e push normali su `claude/agenti`, dopo il controllo dei segreti.

## 6. Le trappole
**Formato**
- In `NOME.batches.json` un posto è [core, **registro**]. In v4 è [core, **posto della cassetta**]. Hanno la stessa forma: lo scambio non si vede leggendo.
- Un registro fuori da `init` in v4 è un temporaneo. Il compilatore di oggi non scrive le costanti a 0: in v4 vanno scritte.
- Oggi due uscite possono stare nello stesso posto, e una copia può usare parole del suo padrone: in v4 si può ancora. Un posto di stato invece non può essere anche di un altro registro o di un'uscita.
- Cambiare `isa` da 2 a 4 non basta: ingressi e scambi si ricompilano.

**Tempi**
- **X non è il conto del caricatore.** Quello è un limite alto (3.713-4.031 cicli sul Rocket del piano, contro 2.666 usati): usarlo come X allunga il periodo per niente. X si alza solo se il circuito viene più lento del calendario.
- Con scadenze diverse fra loro e un costo per riga maggiore di 0, tagliare i lotti nell'ordine degli invii non è sempre il meglio: un revisore ha trovato un ordine migliore in 221 casi su 400 (`gstack/21`, M4). Tagli e ordine vanno riguardati.
- `XRCV` allunga i programmi, dall'1,7 al 3,6 % sul Rocket (`docs/rtl-fpga/core-v4/CONFRONTO-D4-stime.md`, `conti-d4/xrcv.py`). Il periodo si confronta con le `XRCV` dentro.
- Mandare presto può allungare il solo calcolo. Per una macchina che non manda mentre calcola si compila con X = 0.

**Limiti** (`LIMITI` e i controlli in `core-v4/modello/carica4.py`; i parametri del circuito possono essere diversi)
- Per FPGA e per verso: 1.024 righe da 64 byte contando le copie (Q = 2) e 64 lotti. Contano anche i lotti dell'host.
- Un lotto: 255 righe. Raccolta: 4.096 passi, e mai più passi del periodo. **Consegna: 4.096 passi (`NCON`): il compilatore oggi non la controlla**, va aggiunta. Coda degli `XSEND`: **256 o 512 valori, secondo come è costruito il circuito** (dal 25/12, `docs/rtl-fpga/fewer-bram/RISULTATI.md`). `QUEUE` in `check_batches.py` è fisso a 512: oltre 256 il programma si compila, ma un circuito da 256 lo rifiuta al caricamento. Oggi il massimo è 72. A3 può farne un'opzione del compilatore: il limite va scelto insieme al circuito, non abbassato per tutti.
- Cassetta: 256 posti per core. Nel Rocket di quota-scambio 252 registri di rete su 256 sono usati, e i posti arrivano a 250, che è il tetto messo in `scambio.py`: **si è già vicini al bordo.**
- Con costo 0 e tante righe (vicino al 98 % delle 1.024) il taglio può aggiungere righe e far rifiutare un chip: limite scritto in `LEGGIMI.md`.
- Con costo maggiore di 0 la ricerca dei tagli cresce con il quadrato dei cicli con invii: 4.000 cicli, 687 MB.

**Codice da riusare**
- `quota-scambio/scambio.py` ha `F = 8` fisso, e `rete.py` L = 14. Con 2 FPGA si ferma (`IndexError`). Mettere `scambio.F = 2` da fuori non basta: va cambiato anche il valore di serie `quali=range(F)` di `calendari`. La cartella non si modifica: o si cambiano tutti e due da fuori, o si copiano le funzioni che servono nel compilatore.
- La sua libreria `lista.cpp` va compilata a parte e indicata con `QUOTA_LISTA` (i comandi sono in `quota-scambio/tutto.sh`, righe 8-9).

**Prove**
- **Guasti e `mutants.txt` contengono il testo esatto delle righe di codice.** Cambiata una riga, il guasto non entra più e va riscritto. Va fatto subito, non alla fine.
- Un cambiamento che nessuna prova vede le fa girare tutte, quasi 5 minuti l'uno: prima si prova da solo, con un tempo massimo.
- Le prove dei cambiamenti copiano la cartella: mentre girano non si toccano i `.py`.
- `golden.txt`: i casi nuovi si aggiungono, i vecchi non si rigenerano per farli passare.
- `lane-compiler` usa `tempi.py` di qui e tiene le impronte dei nostri file in `lane-compiler/sources.txt`. **Nessuna prova se ne accorge da sola:** si lancia a mano `python sources.py check` in quella cartella. Dopo l'innesto A sono in ordine (76 file). Se A3 cambia `tempi.py`, si rifanno le prove della corsia e solo dopo le impronte.
- Il core v4 ha un difetto noto: dopo una corsa senza passi di raccolta serve un **reset prima di ogni caricamento** (PROGETTO-core-v4 §5).

**GitHub Actions**
- `.github/workflows/compiler-v4.yml` parte solo dal ramo `claude/project-thread-4rvlj8`, e solo quando cambia `lab/rtl-fpga/compilatore-v4/github/run.txt`. **La sessione nuova scrive lì il nome del suo ramo.**
- Un push nuovo con `run.txt` cambiato cancella la corsa in corso. Prima si corregge tutto, poi si lancia una volta.
- I log sono pubblici, e non ci sono file da scaricare: il risultato è nelle righe stampate. Le macchine sono in comune con gli altri lavori.
- Il permesso c'è: Mirco il 24/12 ha detto sì alle macchine gratuite senza chiedere ogni volta (regola 4, riportata in fondo a `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-memorie.md`). Vale più della riga di `CLAUDE.md` sui minuti di Actions. Mai macchine a pagamento.

**Ambiente**
- Strumenti: `bash lab/rtl-fpga/installa.sh`, poi le righe "Uso" di `lab/rtl-fpga/compilatore-v4/LEGGIMI.md` (kahypar 1.3.7, numpy 2.2.6). Per il Rocket serve anche `lab/rtl-fpga/installa-rocket.sh`.
- I file grandi, Rocket a 64 core e lr10 compilati, non sono nel repository: si rifanno.
- `unfinished/` è una copia vecchia: non si usa e non si cancella senza il sì di Mirco.

## 7. Che cosa non è di A3
La corsia con più di una FPGA, le memorie sopra 64 KiB per core, la maschera nei comandi della sintesi (di chi ha la CL) e il traduttore.
