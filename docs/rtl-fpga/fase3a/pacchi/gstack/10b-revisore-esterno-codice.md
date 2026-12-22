# Revisore esterno sul codice dell'opzione pacchi, giro 4 (commit 50d7c35d, 22/12/2026)

Revisore indipendente: un'altra istanza di Claude. Ha ricevuto solo i file e la domanda, e non ha letto niente in
`docs/rtl-fpga/fase3a/pacchi/gstack/`.

## Cosa ha verificato / cosa NON ha verificato

- **VERIFICATO (eseguito su questa macchina, file temporanei in `/tmp/rev10b.YicE/`):**
  - il codice letto riga per riga: `compila_pacchi.py`, `prova_pacchi.py`, `mutanti_pacchi.py`, `prova_c64.py`, e anche
    le parti usate di `a2/impacchetta.py`, `a2/misura.py` (`padroni_pacchi`, `fissa_per`), `fase2/compilatore/`
    (`compila_fpga.py`, `anticipa.py`, `catene_mux.py`, `dividi_fpga.py`);
  - `prova_pacchi.py 60`: `PROVA PACCHI: OK` (66 s);
  - 9 mutanti nuovi di `compila_pacchi.py`, provati con `prova_spenta` + `prova_contatori` + `casi_apposta` a N = 150, cioè lo
    stesso N di `mutanti_pacchi.py` (`mut.py`). Il codice cambiato si esegue al posto del modulo, e nessun file del repo cambia;
  - 480 circuiti a caso fatti da un generatore mio (`fuzz.py`), diverso da quello della prova. Hanno contatori con next =
    sé stesso o un altro contatore, prefissi annidati (`p/tl2axi4/count_1/tl2axi4/count_k`), un ingresso chiamato
    `q/tl2axi4/count_pacco_0`, F 1, 2, 3, 4, 5, 8, operazioni `sub/mul/shl/shru/slt/repl`, catene di mux e alfa diversi.
    Tutti passano dai controlli di `prova_pacchi.una` (esecuzione contro l'interprete, FPGA giusta, `uguali`): 480 su
    480 compilati e giusti, 1.852 registri nuovi, nessun `ErrorePacchi` e nessun altro errore;
  - `a2/prova_impacchetta.py` (OK), `a2/prova_misura.py` (OK), `a2/prova_controllo.sh` (OK), rifatti;
  - `git diff 67a10ff8~1 50d7c35d -- lab/rtl-fpga/fase2`: vuoto. Il compilatore della fase 2 non è cambiato;
  - le cifre del documento confrontate con `risultati/pacchi/*.txt` e con `risultati/a2-misura/A2-k96-a-a0.txt`;
  - `grep` su `/tmp/a2/c64/rocket.fnx`, che ha 2.242 righe con `tl2axi4/count`, cioè 2.240 contatori impacchettati e 2
    lasciati, come in `c64-k96.txt`: 0 nomi con `anticipa/`, 0 con `count_pacco`, e i 2 contatori lasciati sono da 4 bit.
- **NON verificato:**
  - `prova_c64.py` non è stata rifatta (dura circa 50 minuti, per richiesta). Le righe del 64 core sono state lette dai file
    salvati;
  - `prova_pacchi.py 1000` e `mutanti_pacchi.py 150` non sono stati rifatti per intero: ho usato le uscite salvate,
    più la prova a N = 60 e i miei mutanti a N = 150;
  - non ho controllato con lo sha256 che `/tmp/a2/c64/rocket.fnx` sia proprio il file usato da `prova_c64.py`. Lo fanno
    pensare il numero di contatori e le loro larghezze.

## Rilievi

### Aperti

1. **MEDIO: un mutante realistico di `non_accettati` sfugge a `prova_pacchi`. Con quel mutante l'opzione si ferma con
   `ErrorePacchi` su un circuito valido, fuori dai due casi di nomi riservati del documento.**
   Il mutante salta i registri il cui next è sé stesso (`compila_pacchi.py`, `non_accettati`):
   ```
   - no |= {d['next'] for d in f.regs.values() if d['next'] in ids}
   + no |= {d['next'] for i0, d in f.regs.items() if d['next'] in ids and d['next'] != i0}
   ```
   (cioè "next diretto di un *altro* registro"). Prova: `python -I /tmp/rev10b.YicE/mut.py self_loop 150` →
   `self_loop SFUGGE 377 {...} (4, 283)`. Sfugge anche il mutante `solo_non_contatori`, che salta i next dei
   contatori stessi (`... and i0 not in ids`): `solo_non_contatori SFUGGE`.
   Effetto, con `python -I /tmp/rev10b.YicE/demo.py originale|mutante` su un bus di 4 contatori in cui `count_0` ha
   next = sé stesso:
   - codice di oggi, F 1 e F 2: compila ed è giusto, e `count_0` va in `non_accettati`;
   - mutante, F 1 e F 2: `ErrorePacchi impacchettamento: b/tl2axi4/count_0: è il next diretto di b/tl2axi4/count_0`.
   
   Il motivo: in `circuito_con_contatori` il next di un contatore è sempre `xor(c, ...)`, mai un registro preso
   direttamente. "Next diretto" si prova solo con i registri `r<j>`, che non sono contatori. Il codice di oggi
   è giusto (controllato anche sui 480 circuiti del mio generatore, che hanno questi casi), ma la prova non
   difende la frase del documento "l'opzione non si ferma su circuiti validi" per i contatori con un next diretto
   preso da un contatore. Correzione semplice: nel generatore, a volte next di un contatore = sé stesso o un altro
   contatore della stessa larghezza.
   Non è ALTO: con il mutante l'opzione non dà un programma sbagliato, si ferma con un errore chiaro e si torna a
   `pacchi=False`.

2. **BASSO: la prova non controlla che con F = 1 i nomi `anticipa/` *non* fermino l'opzione, come dice il
   documento ("con F > 1").** Il mutante `if riservati:` al posto di `if riservati and F > 1:` sfugge:
   `python -I /tmp/rev10b.YicE/mut.py riservati_anche_F1 150` → `riservati_anche_F1 SFUGGE`. Il codice di oggi è
   giusto: `python -I /tmp/rev10b.YicE/f1.py` → `F 1 con anticipa/x: compila ed e giusto ['x/tl2axi4/count_1']`.
   I casi dei nomi riservati in `casi_apposta` usano solo F = 2.

3. **BASSO: il documento mette le tre prove di A2 sotto "MISURATO (… uscite salvate)", ma le loro uscite non sono
   salvate.** `grep -rn "prova_impacchetta\|prova_misura\|prova_controllo" lab/rtl-fpga/fase3a/risultati/` non
   trova niente. Le tre prove passano davvero, e le ho rifatte: `PROVA IMPACCHETTA: OK` (esito 0), `PROVA MISURA: OK`
   (esito 0), `PROVA CONTROLLO: OK`. Basta salvare le uscite o togliere "uscite salvate" per quelle tre.

### Confermati (provati, senza errori)

- Nessun programma sbagliato trovato. Ho guardato:
  - 480 circuiti del mio generatore, con contatori che hanno next = sé stesso o un altro contatore, prefissi annidati, F 3 e 5;
  - i 60 circuiti di `prova_pacchi`.
- Nessun errore diverso da `ErrorePacchi` e nessun `ErrorePacchi` fuori dai casi del documento, sugli stessi circuiti.
  Leggendo il codice: i vertici della divisione fissata non uniscono pozzi che d0 mette in FPGA diverse (un pacco
  sta in una FPGA sola, e i coni dei suoi contatori leggono memorie che d0 mette già in quella FPGA). Le letture
  anticipabili sono le stesse in `catene_mux(f)` e in `catene_mux(h)`, nello stesso ordine, quindi l'abbinamento
  per ordine di `fissa_per` è giusto. Un ingresso con il nome di un registro nuovo non dà errore, perché i nomi degli
  ingressi sono separati da quelli dello stato in `fnx.py`.
- Mutanti nuovi presi: `ant` ordinato come testo invece che come numero (`ErroreDividiFpga`), uscita non esclusa,
  scrittura in memoria controllata solo sul dato, nomi riservati controllati solo sui registri.
- Il mutante `indirizzo_dentro_memr` (il cono dell'indirizzo che entra anche nelle letture) dà conti identici
  all'originale. È equivalente: una lettura dentro l'indirizzo di una lettura anticipabile è anticipabile anch'essa,
  e il suo indirizzo si guarda già da sé. Non è un rilievo.
- Le cifre del documento tornano con le uscite: 1.000 circuiti con lo stesso sha256, 1.000 compilati, 3.780 registri
  nuovi, 836 bus divisi, 431 circuiti con catene, 283 casi cattivi, R1 su 4 divisioni, mutanti 20 su 20. Il 64 core
  torna in tutte e due le tabelle: VCPL 4.605 e 5.266, km1 114.519, 20.165 parole, 140 registri nuovi (128 nella FPGA 3
  e 12 nella 6), 2 lasciati da 4 bit, sha `a451a2f9bd10dbab`, 603 s di A2 e 1.447 s dell'opzione, 8.160 MiB.
- "Nessun file del compilatore della fase 2 è cambiato": confermato con `git diff` (vuoto su `lab/rtl-fpga/fase2`).

### Corretti

- Nessuno in questo giro: il revisore non cambia il codice.

## Esito

**PULITO**: 0 CRITICI e 0 ALTI. Ci sono 1 MEDIO (una prova che manca: contatori con next diretto preso da un contatore)
e 2 BASSI (F = 1 con nomi `anticipa/` non provato, uscite delle prove di A2 non salvate). Tutti e tre sono sulle prove
o sul documento. Il codice dell'opzione si è comportato come dice il documento in tutti i casi provati.
