# Revisore esterno 14b: le frasi di RISULTATI-PACCHI.md contro le prove e le uscite (22/12/2026)

Commit rivisto: `c16919d0`, ramo `claude/agenti`. Ho letto solo i file che mi sono stati dati e quelli del codice da cui
dipendono. Non ho letto niente in `docs/rtl-fpga/fase3a/pacchi/gstack/`.

**Esito: PULITO.** Zero CRITICI, zero ALTI, zero MEDI, zero BASSI provati. Sotto ci sono 3 note senza voto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (ho eseguito le prove su questa macchina; i temporanei sono in `/tmp/rev14b.3T5J`):**
  - `prova_pacchi.py 1000` rifatta: l'uscita è **identica byte per byte** a `risultati/pacchi/prova-pacchi.txt`
    (con `diff`), con esito 0 in 6 min 13 s;
  - `mutanti_pacchi.py 150` rifatta: l'uscita è **identica byte per byte** a `risultati/pacchi/mutanti-pacchi.txt`
    (23 su 23, esito 0), in 15 min 53 s;
  - prove di A2 rifatte: `a2/prova_impacchetta.py` e `a2/prova_misura.py` danno un'uscita identica alle sezioni di
    `risultati/pacchi/a2-prove.txt`, con esito 0. `a2/prova_controllo.sh` dà `PROVA CONTROLLO: OK`, con esito 0;
  - 13 mutanti miei di `compila_pacchi.py`, cambiati nel sorgente in memoria e passati per le tre prove con N 150
    (`mut.py`): 11 sono presi; i 2 che sfuggono ho provato che sono equivalenti (sotto);
  - i nomi riservati: per ognuno dei 4 casi della prova ho guardato **perché** si ferma (`ris.py`);
  - il 64 core: `grep` sul `rocket.fnx` del 64 core, i valori di A2 in `risultati/a2-misura/A2-k{96,80}-a-a0.txt`
    contro `c64-k*.txt`, e il `git diff` di `compila_pacchi.py` fra il commit dell'uscita c64 e `c16919d0`;
  - che nessun file di `lab/rtl-fpga/fase2` sia cambiato dal primo commit dei pacchi (`68811497~1..HEAD`).
- **NON verificato:**
  - `prova_c64.py` non l'ho rifatta, come chiesto. Ho controllato solo che le uscite salvate coincidano con A2 e
    che il codice cambiato dopo non tocchi il 64 core;
  - la sezione "Revisioni" e il dato "1,9 %" del revisore 03c in "Cosa resta": sono in `gstack/`, che non ho letto;
  - non ho cercato errori nel compilatore della fase 2 né in `a2/impacchetta.py` e `a2/uguali.py`, oltre a quello
    che le loro prove mostrano.

## Confermati (frase del documento → prova)

1. **L'elenco "vuole almeno una volta":** tutti e 8 i casi sono controllati nel codice. In `prova_contatori`,
   `for x in ('bus_divisi', 'con_catene', 'interni', 'zeri', 'doppi', 'fuori_regola', 'alfa', 'next_diretto')`
   ferma la prova se un conto è 0, solo con `n >= 100`. Ognuno si conta come dice il documento:
   - un bus diviso: i contatori di uno stesso bus della mappa stanno in più FPGA;
   - le catene: `info['catene']['catene'] > 0`;
   - un contatore interno, un indice con zeri davanti (regex `count_0[0-9]+`) e un indice doppio (`count_0` e `count`
     insieme);
   - un nome fuori regola (non passa `NOME.fullmatch`);
   - un next diretto: il next è un registro `tl2axi4/count`, sé stesso o un altro;
   - un alfa diverso da 1: solo con KaHyPar, con F > 1 e sui circuiti compilati.

   C'è anche il controllo "un registro nuovo ogni 2 circuiti per F" (`2 * q < c`). La frase fra parentesi sulle
   catene ("usano anche i contatori e a volte fanno da indirizzo a una lettura") descrive il generatore e non è un
   controllo. L'ho misurata: è vera. Sui semi 10.000-10.999, 763 circuiti hanno catene; in 739 una catena ha un
   contatore fra gli argomenti e in 507 una lettura ha la catena nell'indirizzo (`cat.py`).
2. **Numeri della prova 3:** 1.000 compilati, 3.794 registri nuovi, 900 bus divisi, 448 circuiti con catene, 285
   cattivi e 4 combinazioni del caso R1. Sono tutti nell'uscita, e l'ho rifatta uguale. Il 448 torna: circa il 75 %
   dei circuiti con F > 1 e catene accese, perché con F 1 `info` non ha `catene`.
3. **Spenta e senza contatori:** 1.000 su 1.000 con lo stesso sha256. Un seme su 3 usa `test_catene_mux`. I circuiti
   di `test_anticipa` e `test_catene_mux` non hanno nomi `tl2axi4`/`count` (`grep`: 0).
4. **"Le prove di A2 passano":** sì, rifatte; vedi sopra.
5. **Nomi riservati:** i 4 casi si fermano con `ErrorePacchi` per la ragione giusta:
   - `anticipa/x` (registro) e `anticipa/22` (memoria): con il messaggio del prefisso riservato;
   - `x/tl2axi4/count_pacco_0`, registro e memoria: con "il nome esiste già" di `impacchetta`.

   Con `pacchi=False` compilano. Un nome `y/tl2axi4/count_pacco_0`, dove il bus `y` non ha contatori da
   impacchettare, compila. Questo è coerente con "ha già il nome di un registro nuovo".
6. **Divisione di un altro circuito:** il controllo dell'impronta in `compila_pacchi.py` serve davvero. Se tolgo solo
   quelle due righe, senza toccare `DF.impronta`, il mutante è preso: `Sbagliato: divisione di un altro FNX-IR
   accettata`.
7. **La frase sul 64 core in cima:** è vera, con i limiti che il documento stesso scrive.
   - `c64-k96.txt` e `c64-k80.txt` hanno `uguale` su tutte le chiavi confrontate con `A2-k*-a-a0.txt`: k, VCPL, VCPL
     per FPGA, km1, parole, registri nuovi, istruzioni per FPGA e le 8 righe della matrice. Ho ricontrollato a mano
     i valori dei due file: 4.605 e 5.266, 20.165, 140.
   - FPGA 3: 128, FPGA 6: 12; 2 lasciati.
   - Nel `rocket.fnx` del 64 core (sha `cc58e734…`, lo stesso citato in `docs/rtl-fpga/fase2/FRA-FPGA.md`) ci sono 0
     `anticipa/` e 0 `count_pacco` (`grep -c`).
   - I 2 lasciati sono `…/tl2axi4/count_64` e `count_65` da 4 bit.
   - 603 s e picco 6.705 MiB di A2, 1.447 s e 8.160 MiB dell'opzione: coincidono con i file. La macchina ha 15 GiB.
8. **Mutanti 23/23 e "la prova passa prima senza mutanti":** sì, rifatto uguale. I nomi elencati nel documento
   corrispondono alla lista `MUTANTI`.
9. **"Nessun file del compilatore della fase 2 è cambiato":** `git diff --stat 68811497~1 HEAD -- lab/rtl-fpga/fase2`
   è vuoto. È cambiato `fase1/fnxir/converti.py`, ma con un altro lavoro (G1-G2) e fuori dal compilatore della
   fase 2.
10. **"Il programma eseguito è quello di `modello_rif`, come in `confronta` senza `DOPPIO`":** `esegui` usa
    `modello_rif.Macchina`; `confronta` aggiunge `veloce` solo con `DOPPIO`.

## Mutanti miei (`/tmp/rev14b.3T5J/mut.py`, N 150)

| mutante di `compila_pacchi.py` | esito |
| --- | --- |
| tolto solo il controllo dell'impronta (non `DF.impronta`) | PRESO (divisione di un altro FNX-IR accettata) |
| `anticipa/<n>` ordinati come testo invece che come numero | PRESO (ErroreDividiFpga, `anticipa/13`) |
| cono dell'indirizzo: solo il nodo diretto | PRESO (ErroreDividiFpga) |
| cono partito dall'argomento 0 (la memoria) invece che dall'indirizzo | PRESO (ErroreDividiFpga) |
| bus con buchi non ignorati | PRESO (ErrorePacchi, indici mancanti) |
| contatori uscita accettati | PRESO (ErrorePacchi) |
| contatori scritti in memoria accettati | PRESO (ErrorePacchi) |
| next diretto di un registro accettato | PRESO (ErrorePacchi) |
| riservati solo fra i registri, non le memorie | PRESO (nome riservato `anticipa/22` non si ferma) |
| `catene` di difetto False | PRESO (senza contatori, programma diverso) |
| `alfa` di difetto 0,5 | PRESO (senza contatori, programma diverso) |
| `nell_indirizzo(f)` invece di `nell_indirizzo(fc)` | SFUGGE, **equivalente** |
| seconda divisione senza `alfa` | SFUGGE, **equivalente** |

Perché i due che sfuggono sono equivalenti:

- **`nell_indirizzo(f)`:** su 3.000 circuiti del generatore l'insieme è uguale a `nell_indirizzo(fc)` in tutti
  (`eq.py`). E deve esserlo: `catene_mux` riscrive una catena come albero con le stesse foglie (c_i, d_i, r), e
  `anticipabili` e il cono guardano solo le foglie (registri, ingressi, letture).
- **Seconda divisione senza `alfa`:** su 90 compilazioni con alfa 0,25 e 3,0 e F > 1, il programma (sha256) è uguale
  a quello del codice vero in 90 casi su 90 (`alfa.py`). Il motivo è che `fissa_per` dà una FPGA a ogni pozzo, o si
  ferma: con tutto fissato, alfa non conta.

Non ho trovato un mutante realistico che il documento dice preso e che invece sfugge.

## Corretti

Nessuno: non ho trovato errori provati da correggere.

## Aperti (note senza voto: non sono errori del documento)

- **N1. Le uscite del 64 core vengono da un `compila_pacchi.py` più vecchio.** `c64-k*.txt` sono del commit
  `68811497`, e `compila_pacchi.py` è cambiato dopo (`86703d33` e `501830a8`). Il `git diff` mostra che i cambi sono
  due: il controllo dei nomi `anticipa/` (0 nel 64 core, con `grep`) e gli argomenti dati solo per nome. Nessuno dei
  due cambia la compilazione del 64 core, quindi la frase resta vera. Il documento però non dice che la prova c64 è
  stata fatta prima di quei cambi.
- **N2. Lo sha256 del FNX-IR impacchettato sul 64 core viene da un impacchettamento rifatto.** `prova_c64.py` rifà
  `impacchetta` con `dove`, `lasciati` e `bus_ignorati` presi da `info`, e confronta i primi 16 caratteri. Non prende
  lo `h` passato davvero a `compila_fpga`. Sul 64 core le due chiamate sono uguali (0 esclusi, i 2 lasciati sono da
  4 bit e `escludi` non li tocca), e gli altri numeri tutti uguali confermano. Un guasto fatto dopo `impacchetta`
  dentro `compila_pacchi.py` non si vedrebbe nello sha, ma si vedrebbe nei numeri o in `esegui` della prova 3.
- **N3. Alcuni mutanti sono presi solo da un errore.** Per esempio `anticipa/<n>` abbinati per nome, o esclusione
  tolta, si fermano su `ErroreDividiFpga` dentro il compilatore e non su un controllo della prova. `fpga_giusta`
  non controlla la FPGA dei registri `anticipa/<n>` (scorre solo i registri di `f`). Oggi è il compilatore a
  fermare questi guasti, e il documento non promette di più ("il resto sta dove lo mette la divisione" riguarda i
  registri del circuito di partenza, come dice la docstring di `prova_pacchi.py`).

## Giro

Giro unico di questo revisore. Rilievi provati: CRITICO 0, ALTO 0, MEDIO 0, BASSO 0. Esito: **PULITO**.
