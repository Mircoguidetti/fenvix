# Revisore esterno sul codice del compilatore v4 (23/12/2026)

**Esito: NON PULITO. Critici 0, alti 2, medi 1, bassi 1.** I programmi che escono da una corsa normale sono giusti in tutte le mie prove. I due
alti sono: un processo rimasto vivo può cambiare il programma della compilazione dopo, e nessuna prova passa dalla strada che usa la riga di comando.

## Cosa ha verificato / cosa NON ha verificato
- **Letto:** tutti i `.py` di `lab/rtl-fpga/compilatore-v4/`, il piano, l'ISA v2, i pezzi della fase 2, di O8 e di quota-scambio che usa. Non ho letto
  gli altri rapporti in `gstack/`.
- **Eseguito (un processo alla volta, script in `/tmp/rv-c2es`):**
  - 710 programmi da un generatore mio (`fuzz.py`): larghezze 1-100 bit, spostamenti variabili, prodotti, confronti con segno, `next` uguale a un
    ingresso, a una costante o a un altro registro; F 1-8, tori 1x5, 7x1, 5x3…, N 1-8, L 1-20, Rn da 1 a 256. Uguali all'interprete, e le
    uscite uguali anche al chip **prima** di togliere lo stato morto: 0 diversi. Rimedio (a) in 31 programmi, rimedio (b) in 27.
  - Programmi finiti cambiati a caso (`muta.py`, circa 550 circuiti, fino a 60 cambi l'uno): ogni cambio che dà un risultato diverso è preso
    da `controlla4.py` o da `scrivi_file`. **Il controllo finale, preso da solo, regge.**
  - 235 circuiti: `compila` in memoria e `compila_su_disco` danno lo stesso programma (130), o lo stesso rifiuto (105).
  - 36 guasti di P6 su 100 circuiti ciascuno: tutti presi. PicoRV32 dalla riga di comando, 14 righe di comando giuste e sbagliate.
- **NON verificato:** Rocket, 64 core, lr10 (memoria della macchina occupata), più processi insieme, le misure P3, P7 e P8; `RISULTATI-compilatore-v4.md`, che
  `LEGGIMI.md` cita, non c'è ancora.

## ALTO 1. Un processo orfano scrive il suo candidato nella compilazione dopo: programma per un'altra macchina, "0 errori", uscita 0
**Dove:** `processi.py` r. 90-92 (i figli si fermano solo se il padre arriva al `finally`), `compila4.py` r. 137-145 (il nome `cand-P-PASSI-SEME.pkl` non dice
di quale corsa è), r. 249-271 (si rilegge dal disco e non si confronta con le opzioni chieste né col VCPL del candidato scelto).

**Prova.** PicoRV32, F 1. Parte A: `--toro 16x16 --semi 4 --uscita pk` (L 14); dopo 0,3 s dall'avvio del figlio, `kill PID` al padre: il figlio resta vivo (PPID 1).
Poi B, stesso nome: `--toro 6x6 --L 3 --semi 4 1 2 3 5 6 --uscita pk`. Stampa di B:
```
  FPGA 0 seme 4 passi 2: VCPL 192, ...
controllo del programma finito: 0 errori, 3045 istruzioni, 0 s
VCPL 976 (per FPGA [192], semi [4]); 5 s          (codice d'uscita 0)
programma scritto: NX 16 NY 16 L 14 vcpl 976      (chiesto: 6 x 6, L 3)
```
Anche `esegui.py` dice UGUALE, perché legge i parametri dal documento. Succede se muore solo il padre (`kill`, memoria finita) e si rilancia con lo
stesso nome; con Ctrl-C no. Non lo do critico: servono quelle due cose insieme, e il documento porta i parametri con cui è fatto davvero.

**Correzione:** (1) i figli muoiono col padre (`prctl(PR_SET_PDEATHSIG)` all'inizio di `_figlio`, poi controllo di `getppid`); (2) un numero della corsa nel nome dei
file o dentro il candidato; (3) nel controllo finale: F, NX, NY, L, R, Rn del documento uguali alle opzioni, e il VCPL di ogni parte uguale a
quello del candidato scelto. Il (3) da solo già ferma il caso qui sopra. Più una prova che uccide il padre.

## ALTO 2. Nessuna prova passa da `compila_su_disco`, e nessuna si accorge se il controllo finale non ferma più la compilazione
**Dove:** `compila4.py` r. 188-279 (la strada della riga di comando) e r. 183 e 269; `prove.py` chiama solo `C.compila`, i guasti sempre con `ferma=False`
(`grep compila_su_disco`: solo `compila4.py` e `misura_c64.py`). Il piano dice che il controllo "gira a **ogni** compilazione" (§3.9) e vuole un guasto per
ogni regola del §3 (P6).

**Prova.** In una copia ho messo `if False:` al posto di `if errori and ferma:` (r. 183) e di `if errori:` (r. 269). Risultato: `mano`, `morti`, `divisione`,
`uguale` (300), `caso` (2.000, in tre pezzi) finiscono con TUTTO BENE; 36 guasti su 36 risultano presi (100 circuiti l'uno).
Poi, nella stessa copia, ho aggiunto il guasto della lista "valore iniziale di un arrivo preso dalla parola 0" e compilato 3 chip piccoli dalla riga di comando (F 3):
tutti e tre stampano `0 errori` ed escono con 0, e `esegui.py` dà `DIVERSO: ciclo 0` su tutti e tre.
Oggi il codice è giusto (le due strade danno lo stesso programma, sopra): manca la prova che lo tenga giusto.

**Correzione:** in `prove.py` una prova che chiama `compila_su_disco` su un centinaio di circuiti a caso (anche con `sposta`), confronta documento e istruzioni con `compila`,
rilegge i file con `da_file`; e due guasti nuovi: "gli errori del controllo non fermano la compilazione", in memoria e su disco, con un programma guasto che non deve uscire.

## MEDIO 1. Le prove non vedono se il rimedio (b) perde i due tetti
**Dove:** `registri4.py` r. 132-134 (`_Conti.eccesso`) e r. 261-262 (core d'arrivo); `prove.py` r. 476: il guasto "un tetto solo" cambia `scegli`, non il riparto. Il §3.6
chiede "due conti e due tetti anche per il core d'arrivo", ed è la parte riscritta apposta.

**Prova.** `prove.py caso`, semi 0-999:

| Codice | Eseguiti | Con istruzioni spostate | Rifiutati per i registri | Esito |
| --- | --- | --- | --- | --- |
| com'è | 863 | 51 | 122 | TUTTO BENE |
| `eccesso` guarda solo il totale | 824 | 7 | 161 | TUTTO BENE (anche sui semi 1000-1999) |
| core d'arrivo non guardato | 868 | 55 | 117 | TUTTO BENE |

Medio e non alto: `scegli` ricontrolla le due parti, quindi il programma resta giusto; si rifiutano solo più chip. La terza riga dice anche che il controllo sul core
d'arrivo in questi circuiti non aiuta.
**Correzione:** una prova diretta su `_riparti` (dopo lo spostamento nessun altro core ha un eccesso maggiore in una delle due parti), con questi due guasti.

## BASSO 1. Un figlio ucciso mentre manda il risultato dà un errore che non dice quale FPGA
**Dove:** `processi.py` r. 80-84: si prende solo `EOFError`.
**Prova.** Figlio che torna 80 MB e viene ucciso dopo 50 o 70 ms: `OSError: got end of file during message`, non `ErroreProcesso`. La compilazione si ferma lo stesso, ma con
una traccia di Python senza il nome della FPGA. Può capitare in `_controllo`, che torna una tabella con tutte le caselle.
**Correzione:** `except (EOFError, OSError)`.
