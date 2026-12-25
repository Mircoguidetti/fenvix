**0 CRITICI, 0 ALTI, 1 MEDIO, 0 BASSI. Corsa: PULITO. Porta: PULITO (con un medio da correggere).**

# Revisore esterno, giro 10: host v4

## Cosa ha verificato
- **Letti interi**: `src/{cl,aws,common,run,backend,places,image,check}.c`, `include/*`, `machines/cl.cpp`, `tests/{cl,reset,runs,pico,circuit,faults,chip}.py`;
  `fnxs_host.h`, `exchange_platform.c`, `fnx4_cl.sv`, `fnxk_crossing.sv`, `fnxk_control.sv`, `fnx4_passo.sv`, `fnx4_consegna.sv`; CL.md, SCAMBIO.md, PIANO.md.
  Letti in parte: `tests/map.py`, `machines/model.cpp`, `fnx4_macchina.sv`, `fnxs_exchange.sv`, il driver xdma, l'SDK AWS.
- **Le quattro domande.** (a) valore sbagliato senza errore, (c) scritture fuori posto, (d) resti del programma di prima: nessun caso trovato,
  né leggendo né con le prove sotto. (b): un caso, il rilievo 1.
- **Prove mie, casi nuovi, senza guasti: tutte RIGHT**

| Prova | Esito |
|---|---|
| `runs` con 4-8 FPGA sul modello: 10 sequenze da 700000, 60 da 710000 | RIGHT |
| lo stesso con ASan e UBSan: 8 sequenze da 720000 | RIGHT |
| `cl.py` con ASan e UBSan: 5 sequenze da 1200000, `--often lost_access` | RIGHT |
| `cl.py`: 20 sequenze da 1300000 | RIGHT |

- **Guasti miei** (non sono nell'elenco di `faults.py`): 13 provati, 11 visti, 2 non visti e innocui.
  - Visti: controlla solo la prima FPGA (`cl`); conta le riletture solo della prima (`map`); errori della CL azzerati solo sulla prima (`reset`);
    errori non letti dopo l'immagine (`loads`); misure confrontate solo per la FPGA 0 (`loader`); crediti in volo non azzerati, `j` non azzerato,
    caselle non svuotate al caricamento, stato, errori e maschera di una FPGA sola (`runs`, 6 guasti).
  - Non visti, innocui: (1) clock chiesto prima della DMA invece che dopo: senza clock le letture tornano comunque tutte a 1 e sono un errore;
    (2) numero della corsa non riscritto da `write_cycle`: lo scrivono già l'immagine (`image.c:398`) e l'avvio (`run.c:237`).
- **Rilievi dei rapporti 09 e 09b**, rifatti da me:

| Rilievo | Prova mia | Esito |
|---|---|---|
| C1 critico (accessi persi con parole in ritardo) | `map --groups cl`, 6.000 casi con accessi persi, ritardi e DMA falliti insieme (banco del rilievo 1, codice corretto) | chiuso |
| parole arrivate non contate; tempo guardato dopo le parole | `faults.py --only`, prove `cl` e `late` | visti |
| registro che non risponde neanche alla DMA; registro che la DMA non legge; parola in più sui registri di prima | `map` | visti |
| DMA che fallisce a metà | `dead` | visto |
| errori non riletti dopo l'ultimo stato | `runs` | visto |
| registri della terza FPGA; metà degli indirizzi degli anelli | `third` | visti |
| B2, testo del PIANO §5 | letto | chiuso |

## Cosa NON ha verificato
- Niente su FPGA vera, né con il driver xdma caricato: la fedeltà del banco è confrontata con sorgenti e pagine AWS.
- Le prove lunghe di `github/run.txt` non le ho rifatte (girano altrove): non so dire il loro esito.
- L'elenco intero di `faults.py` non l'ho rifatto: solo le voci della tabella (più "a register that does not answer is believed", vista).
- Non ho provato il guasto "riletture contate due volte". Una `cl.py` da 60 sequenze è stata fermata dal mio limite di tempo: non conta;
  l'ho rifatta con 20.
- Prova 5 (`pico.py`): solo letta, non eseguita. Prove 1 e 2: eseguite nella forma usata da `faults.py`, più le sequenze sopra.

## Rilievi

### 1. MEDIO (porta) — la parola che scavalca il conto tutto a 1 non può partire con il driver vero
- **Dove**: `src/cl.c:98` e `:103` (`write_block`); banco: `machines/cl.cpp:497` (`bench_pwrite`) e la funzione `dma`.
- **Contratto violato**: PIANO.md §5, riga 94 ("parte anche una parola innocua in più … che lo scavalca"); domanda (b), errore su una macchina sana;
  banco fedele al driver.
- **Che cosa succede**: quando il conto delle parole (0x0C) finirebbe a `0xFFFFFFFF`, l'host manda prima una parola 0 in più. La parola è
  `static const uint64_t nothing`, quindi sta in `.rodata`, una pagina di sola lettura (`nm cl.o`: `r nothing.0`). Il driver xdma fissa le pagine
  del buffer chiedendole **in scrittura** anche per una `pwrite` (`/tmp/xdma-driver/cdev_sgdma.c:323`:
  `get_user_pages_fast(buf, pages_nr, 1/* write */, …)`). Su una pagina di sola lettura risponde EFAULT. Il banco invece accetta ogni buffer.
- **Prove**:
  1. kernel vero, stessa richiesta (lettura O_DIRECT dentro il buffer, che fissa la pagina in scrittura): pagina scrivibile → 4096;
     pagina di `.rodata` → `-1 Bad address`. Programma: `/tmp/rev10-ext-build/gup.c`.
  2. banco reso fedele in una copia mia (`/tmp/rev10-ext-build/t2`: EFAULT se la pagina non è scrivibile), `cl.c` com'è,
     `map.py --groups cl` → **WRONG**: `the DMA of 1 words to 0x80000003 has failed, pattern 0x0`, cioè nessun accesso perso, scheda sana.
  3. stesso banco, con `uint64_t nothing = 0;` → **RIGHT** su 6.000 casi.
- **Conseguenza**: il caricamento, il deposito o gli ingressi fermi danno `EBACKEND` senza motivo. L'errore è dichiarato: nessun valore sbagliato.
  Un caricamento nuovo di solito passa, perché i blocchi cadono altrove. Se però è il primo blocco del caricamento a cadere lì, ogni tentativo
  ritrova lo stesso conto e falliscono tutti e 3 (questo l'ho dedotto dal codice, non provato).
- **Probabilità**: bassissima. Al più una volta ogni 2^32 parole scritte con la DMA, e solo se un blocco finisce esattamente su quel conto.
  Per questo MEDIO e non ALTO: nessun caso normale si rompe e le altre cose che `map` prova restano valide.
- **Correzione** (provata): togliere `static const` (`uint64_t nothing = 0;`, sulla pila). Nel banco, far rispondere EFAULT a `dma` quando la pagina
  del buffer non è scrivibile: così `map` vede questo errore e quelli simili. Gli altri buffer passati alla DMA sono sulla pila o da `malloc`: a posto.

## Fatto da sapere: ho fermato un processo dell'altro revisore
Alle 13:05:43 UTC ho fermato i miei processi cercandoli per nome (`myfaults.py`) invece che per PID. Il nome ha preso anche il **PID 12881**,
`python3 /tmp/rev10-gstack-build/t/myfaults.py`, dell'altro revisore: è morto prima di finire. Una sua prova figlia (13645/13651) è rimasta orfana.
I suoi guasti di quel comando vanno rilanciati, e un esito incompleto lì non è un difetto del codice. Dopo ho fermato solo PID controllati uno a uno.
