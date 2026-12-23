# K0, codice e risultati: revisore esterno, giro 2 (23/12/2026)

**Esito: PULITO** (zero critici, zero alti). **Conteggio: 0 critici / 0 alti / 0 medi / 7 bassi.**

Le due risposte di K0 reggono: cocotb regge il guscio a mano, e il conto del costo per ciclo è giusto. I sette bassi sono
frasi di `RISULTATI.md` (R.) da correggere e un controllo che manca in `analisi.awk`. Prove mie in `/tmp/rev-cod2-esterno/`.

## Rilievi

- **B1. BASSO: "46,6 e 56,3 µs, cioè 11,5 e 23,3 in più" non torna con la tabella** (R. r. 69).
  - 46,6 − 36,6 = 10,0 e 56,3 − 36,3 = 20,0. Gli 11,5 e 23,3 confrontano solo le prime 3 ripetizioni del chip
    (`analisi.py` r. 57-63), ma la pagina non lo dice.
  - Correzione: aggiungere "sulle 3 ripetizioni in comune".
- **B2. BASSO: la pagina si contraddice sulla causa delle corse sparse.**
  - R. r. 13: "vanno da 26 a 49 µs, **perché** la macchina non era costante". R. r. 66: "La causa della variazione non l'ho
    trovata".
  - Correzione: a r. 13 togliere il "perché", o scrivere che è un sospetto.
- **B3. BASSO: "al massimo 4 µs" per il test che dorme non è un massimo** (R. r. 83 e 93).
  - La stessa tabella (r. 55) dà 3,4-4,6; la ripetizione 1 della serie 1 dà 4,598. Anche la media della serie 1 è 4,04.
  - Effetto piccolo: con 4,6 µs lr10 dà 2,77 / 2,64 / 2,22 invece di 2,80 / 2,66 / 2,24.
  - Correzione: "circa 4 µs (3,4-4,6), chip fermo in reset compreso".
- **B4. BASSO: "I due orologi tornano entro l'1%" vale solo per le medie** (R. r. 73).
  - Corsa per corsa (`interno` contro `secondi` − `rtl-vuoto` della stessa ripetizione), `rtl-solo_clock` arriva a +3,9%
    (serie 1, rip. 5) e +2,2% (serie 2, rip. 2); `rtl-banco` a −1,3%. Sempre sotto il 5% del piano.
  - Correzione: "in media entro l'1%".
- **B5. BASSO: il `prove.txt` nel ramo non viene da `rifai.sh`** (R. r. 18: "rifatte da zero con `rifai.sh`").
  - In `k0-rifatto/lav/`: eseguibili delle 14:28-14:29, `macchina.txt` (che `rifai.sh` scrive dopo le prove) 14:34, `k0.py`
    corretto alle 14:50, `prove.txt` 14:55. È uguale a quello nel ramo, quindi è un `k0.py prove` rilanciato sugli
    eseguibili già fatti. La corsa di `rifai.sh` è quella del commit `d580ac29`, senza i nuovi controlli di P3 e P9.
  - Gli esiti tornano in tutte e due le corse. Correzione: scriverlo, o rilanciare `rifai.sh CARTELLA senza-misura`.
- **B6. BASSO: "serie incomplete rifiutate" è vero solo per `analisi.py`** (R. r. 111).
  - Con la sola ripetizione 1 della serie 1 (11 corse su 47): `analisi.py` esce con 1, "serie incompleta". `analisi.awk`
    esce con 0 e scrive "cocotb, banco (modo 1) 48.50".
  - `rifai.sh` lancia prima `analisi.py` e si ferma: succede solo a mano. Le due serie nel ramo sono complete. Correzione: contare le corse anche in awk, o scrivere "rifiutate da `analisi.py`".
- **B7. BASSO: "K1 aspetta la chiusura di G1-G2" dice meno del piano** (R., ultima riga).
  - `PIANO-v4.md` r. 143 chiede G1-G4. `CONTROLLO-COCOTB.md` scrive "almeno la chiusura di G1-G2" e che partire solo con
    quelle è uno scostamento, "da decidere allora con un controllo nuovo".
  - Correzione: riportare "almeno" e il controllo nuovo.

## Costo per ciclo: controllato
- **Formula giusta.** Rifatta con un mio programma dai due CSV: 36,63 e 36,33 µs; tornano tutte le altre righe e tutti gli
  estremi. `analisi.py` e `analisi.awk` rilanciati: uscite identiche ai quattro file nel ramo. Righe lr10 giuste.
- **Rifatto da me, 3 ripetizioni sul chip:** 27,7 / 30,5 / 32,5 µs, media 30,2. Dentro 26-49 ma sotto 36, come il
  revisore del giro 1 (31,8). "Circa" serve davvero.
- **Il numero sul chip è quello giusto per la FPGA? La prova va a favore.** La pagina lo conclude con la causa "non
  dimostrata", quindi l'ho provato: stesso guscio e stessi eseguibili, ma con una libreria finta che ridà le uscite
  registrate al posto del modello software. Tutte le corse passano. Costo di cocotb, µs per ciclo:

| Ripetizione | Chip | Guscio, motore finto | Guscio, motore vero |
| --- | --- | --- | --- |
| 1 | 27,7 | 33,5 | 50,1 |
| 2 | 30,5 | 32,6 | 41,8 |
| 3 | 32,5 | 35,7 | 74,0 |

  Senza il modello software il di più scende da 11-42 a 2-6 µs (in media da 25 a 4): circa l'85% viene dal modello
  software nello stesso processo. Il meccanismo non l'ho misurato. Limiti: 3 ripetizioni; `mem_instr` a 0 e bus fermo fuori dagli accessi.

## Controllato, senza rilievi
- **Prove P1-P10:** codice letto tutto. Esiti vecchi cancellati prima di ogni corsa, un solo test preteso con il nome
  chiesto, valori confrontati uno per uno. Non ho trovato una prova che passa quando non dovrebbe. P3 e P9 ora chiudono i
  buchi del giro 1. Valori di P3, P4, P5 e P6 uguali a `prove_rotte.txt` e `traccia.txt` di G0.
- **Origine dei dati:** CSV uguali a quelli in `k0/lav/`. UVM: 9,0-12,6 µs su Xeon a 2,30 GHz, quindi "altra CPU" è vero.
- **Nota, non è un rilievo:** `rtl-base` ha `VM_TIMING=1`, l'eseguibile di cocotb `VM_TIMING=0` (il banco SystemVerilog
  usa `#5`). L'errore possibile è sotto tutto `rtl-base`, cioè 1,8 µs su 36.

## Non verificato
P1-P10 per intero, `rifai.sh`, una serie completa, la causa delle corse sparse.
