Rapporto del revisore così com'è arrivato (un'altra istanza di Claude, giro 1). Che cosa si è corretto è in fondo a `../PIANO.md`.

**NON PULITO**: 0 critici, 1 alto, 3 medi, 0 bassi. L'alto riguarda una prova, non il circuito: si corregge con una riga, a costo zero, e la correzione è già provata qui.

# Revisione gstack `plan-eng-review` di `docs/rtl-fpga/fewer-bram/PIANO.md` (25/12/2026)

## Che cosa è stato fatto
- **Skill:** gstack 1.114.1.0, commit c06a105. La cartella indicata (`/home/claude/garrytan/...`) non esiste: ho usato `/root/garrytan/gstack/plan-eng-review`, con versione e commit uguali a quelli chiesti.
- **Sezioni fatte:** portata, architettura, qualità del codice, prove, prestazioni, modi di guasto.
- **Lasciato fuori:** comandi `gstack-*`, telemetria, domande, registro, scheda finale e revisore esterno della skill (va lanciato a parte). Non ho letto riga per riga la parte finale della sezione prove, sul formato dei documenti da produrre.
- **Esperimenti:** solo in `/tmp/rev-plan-skill`.

## Rilievi

### A1. ALTO: con la coda da 256 la prova 1 boccia un circuito giusto
- **Dove:** `PIANO.md` r. 29: "tutti i registri, le uscite e le memorie"; con 256 l'unica eccezione scritta è per i puntatori.
- **Perché:** `x_testa` è un registro e un'uscita (`core_alone.py`, `REGISTERS` e `OUTPUTS`). `fnx4_core.sv` lo ricarica a ogni ciclo, anche a coda vuota (`x_testa <= xf[x_rn[XB-1:0]]`). A coda vuota legge un posto vecchio, che è diverso fra 256 e 512 posti. Nessuno usa quel valore.
- **Prova:** core di K1 (512) dentro lo stesso core, 36 programmi di `prove4.py` (12 "XSEND a caso", 12 "circuiti", 12 "densi"), Verilator:

| Confronto | Esito |
| --- | --- |
| 512 contro 512 | 36 giusti |
| 256 contro 512, come scritto nel piano | **9 "XSEND a caso" su 12 falliscono**; l'unico segnale diverso è `x_testa` |
| 256 contro 512, `x_testa` guardato solo quando vale | 36 giusti |
| come sopra, con un guasto vero (`x_r` al posto di `x_rn`) | visto: 13 falliscono |

- **Correzione:** scrivere nel piano che con 256 `x_testa` si confronta solo quando la coda, al ciclo prima, aveva un valore dopo l'eventuale tolta: `valid <= !prep_inizio && x_w != x_rn`. Non toglierlo del tutto dal confronto, e aggiungere quel guasto all'elenco.

### M1. MEDIO: il caricatore di serie rifiuta ogni programma su un circuito da 256
- **Dove:** `PIANO.md` r. 24: il caricatore "legge già la lunghezza [...] e rifiuta un programma che ne vuole di più". Non è così.
- **Perché:** `carica4.py` r. 25 ha `XF=512` scritto dentro. `controlla_misure` confronta il registro 19 con quel limite, non con il picco del programma. È la trappola dell'incarico: "chi carica la deve leggere da lì, non averla scritta dentro".
- **Prova**, programma con picco **1**: limiti di serie e circuito da 256: "il core costruito ha XF = 256, il programma è fatto per 512". Con `XF=256` passato a mano è accettato. Usano i limiti di serie, per esempio, `chip4.py` r. 130, `compile_lane.py` r. 94 e `banco/cl4.py` r. 273.
- **Perché non è alto:** si ferma con un messaggio, non dà valori sbagliati, e si corregge anche dopo la sintesi.
- **Correzione:** prendere il limite dal registro 19, o confrontare il registro con il picco. La prova nuova deve partire dai limiti di serie: con `XF=256` dato a mano passerebbe lo stesso.

### M2. MEDIO: servono file veri che l'incarico non permette, e il piano non lo dice
- **Dove:** `PIANO.md` r. 22 ("scende dal top al core"), contro l'elenco "File veri che può cambiare" del paragrafo 2.
- **Prova:**
  - `CAS_LUT` deve passare da `core-v4/rtl/fnx4_macchina.sv`, che crea il core a r. 247. Di quella cartella l'elenco permette solo `fnx4_core.sv`.
  - `fnx4_cl.sv` è generato da `core-v4-shell/fai_ponte.py`, fuori elenco. Cambiando solo il file generato, `fai_ponte.py --controlla` dice "DIVERSO" (codice 1).
  - `cl-v4-merge/space_large.py` r. 130 ha 4,5 Block RAM per core scritto dentro.
  - Anche la correzione di M1 tocca `carica4.py`, fuori elenco.
- **Correzione:** elencare questi file nel piano e chiedere il permesso al coordinatore insieme alla domanda sull'innesto.

### M3. MEDIO: "l'innesto è applicare lo stesso file" non può succedere
- **Dove:** `PIANO.md` r. 16. L'innesto si fa dopo quello dell'orologio, ma `graft.patch` nasce sul circuito di prima.
- **Prova:** ho fatto la modifica minima (i due parametri dal top al core, più le impronte in `sources.txt`). Con `patch --dry-run` sul circuito di oggi si applica tutta. Su `origin/claude/project-thread-0ezi5c` falliscono `sources.txt` (parte 2) e `fnx_cl_f2.sv` (parte 1), perché l'orologio ha cambiato le stesse righe.
- **Conseguenza:** il file innestato non è quello provato. Il passo 3 del §5 rifà le prove 1, 3, 5 e 7, ma non la 6 (spazio e percorso).
- **Correzione:** scrivere che il file si rifà sopra l'orologio, e che su quella copia si ripetono le prove **prima** di innestare, compresa la 6.

## Controllato, e regge
- **Guasto "limite a 64" (prova 1):** funziona. Nei 2.022 programmi di `prove4.py` 5 hanno un picco fra 65 e 256 e sarebbero rifiutati a torto. Uno solo supera 256 (316): è l'unico rifiuto giusto da aspettarsi, più gli eventuali fra i 20 di `quarters`, che non ho contato.
- **Coda da 256:** le misure già sul ramo del compilatore danno al più 100 posti per Rocket e 60 per lr10, sotto la soglia di 200. Vanno rifatte sui programmi finiti, come dice il piano.
- **LUT usate come memoria, 324 core, solo i core:** 53,3 % delle 474.024 libere con cassetta nelle LUT e coda da 256; 59,9 % con 512; oggi 46,8 % (Yosys). Ci stanno.
- **Block RAM:** 4,5 e 4 per core, rifatti con Yosys. Il passaggio fra i due clock non ne aggiunge (`cl-v4-clock/results/space.txt`): il "più 102" resta valido.
- **Memoria finita:** il piano ha ragione. Oggi `sulla_macchina.sh` chiama "tempo_scaduto" anche il codice 137.

## Modi di guasto
Nessun guasto silenzioso senza prova. Se Vivado non segue l'attributo, i rapporti lo scrivono come errore, ma solo dopo aver pagato: il piano lo dichiara.

## Non verificato
- I 25 e 37 GB di AMD per la XCVU47P e l'esempio `memstream.sv`: ho fatto due ricerche, senza aprire le pagine.
- Che cosa farà Vivado con l'attributo scelto da un parametro.
- La prova 4 sulla rete di Yosys: non l'ho eseguita.

Dopo le correzioni serve la rilettura di un revisore nuovo.
