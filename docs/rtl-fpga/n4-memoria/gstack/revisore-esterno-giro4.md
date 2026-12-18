# N4: revisore esterno, giro 4 (18/12/2026)

Revisore: un'istanza di Claude nuova, con solo i file e la domanda. Non ho letto gli altri rapporti in `gstack/`.
Non ho cambiato file del repo, tranne questo. Le mie uscite e i miei script stanno in `/tmp/rev4e/`.

**Domanda:** O7 (la memoria più grande di lr10 sta in 64 KiB per core?), O8 (quante URAM di dati se le memorie stanno
solo in alcuni core?), O5 (quanta memoria di programma si risparmia con un programma condiviso?), con etichette, e O5 e
O8 portate a Mirco con numeri e raccomandazione, senza deciderle.

## Cosa ho controllato e come

1. **Diff del giro 3** (`git diff 0c91836 3cd77da`): riga 47 di `FnxRocket.scala` (è `WithExtMemSize(0x10000)`
   dentro `FnxMultiProvaConfig`, giusto); A3 e A4 riscritte; A1 con N = 4 e N = 8; colonna degli orari (orari
   confrontati con i commit: `0c91836` 10:59:34, `3cd77da` 11:09:29; rapporti del giro 3 alle 11:06 e 11:08: giusti);
   `conti_extra.sh` e `conti-extra.txt`.
2. **O7 rifatto in un modo mio** (`/tmp/rev4e/conta_lr10.py`, scritto da zero: legge tutti i moduli, segue le istanze
   da `TestHarness`, un `*_ext` = una memoria con le larghezze delle parti sommate). Risultato: 5.605 memorie,
   1.914.345 parole, 116,84 URAM, 4.423 sotto 64 parole, la più grande 65.536 parole (banco di prova), poi 101 da 8.192
   (97 cache dati + 4 banchi L2), `cc_dir` 6.656, 97 `TilePRCIDomain`. **Tutto uguale al documento.**
   - `SimTLRAM.sv` r. 318: `SIZE(16384)`, indirizzo `[16:3]` (128 KiB): giusto.
   - Programma di prova: `crt.S` ha `STKSHIFT 14` (16 KiB di pila) e il salto `bgeu a0,a1` su se stesso; nel dump
     `tp` = `_end+0x3f` allineato = 0x80005a40, pila fino a 0x80009a40 = 39.488 byte; `tohost` è a 0x60000000 (fuori
     dalla memoria); il `.hex` ha 8.192 righe, l'ultima non zero è la 2.368. Il Makefile di Parendi
     (`medium/rocket/Makefile`, incluso da `large/rocket/Makefile` con `DIMS 10x10`, `ROCKET_SIZE Big`) usa proprio
     `mt-mm_32.hex`, e il Makefile dei programmi fa già il `.hex` con `MEMORY_DEPTH 8192` (64 KiB). La soluzione A
     regge sulla lettura statica.
3. **O8 rifatto in un modo mio** (Python mio su `core.tsv` e `memorie.tsv`): coerenza fra i due file (0 righe
   diverse, parole = profondità × ceil(larghezza/16) in tutte le 945 + 161 righe); per FPGA core con memorie, "al
   posto" e il limite inferiore di "insieme" (ceil(somma/16.384)): 64 core 60-68 core con memorie, al posto 60-72,
   limite inferiore 9-10 (quindi il first-fit del documento è ottimo); Gemmini 62, 69, 14. **Uguali.** Riempimento
   del programma 26,9% e 66,2%, programma più pieno 1.407 (64 core), il più corto di Gemmini 2.386 (> 2.048): uguali.
   `info.txt` e `.core.tsv` in `/tmp/n4` uguali a `risultati/`; sha256 dei FNX-IR uguali a quelli scritti.
4. **O5 rifatto in un modo mio** (`/tmp/rev4e/quota.py`: righe `%N =` del `.fnx` + mappa `nodi`; `quota_w2.py`:
   `w.tsv` + mappe `nodi`, `memorie`, `registri`): 64 core 94,52% operazioni (64 × 21.723), 95,83% istruzioni
   (63 × 34.153 + 1 × 34.150); Gemmini PE 23,91% (256 × 115), 38,51% istruzioni (256 × 332). **Uguali.**
5. **Passi 6 e 7 di `esegui.sh` rifatti** con uscite in `/tmp/rev4e/`: `diff` senza le righe `#` contro `risultati/`
   vuoto per `o8-o5-conti.txt`, `o8-o5-conti-awk.txt`, `conti-extra.txt`.
6. **Numeri del testo contro le uscite**: tabelle di §3 e §4, "In breve", A5, A1 (8,76 memorie per core), 43,8 e
   46,7 URAM, costi di §5 (3-4 g e 8-11,5 g sommati di nuovo), righe citate (`legalizza.py` r. 450-452, `compila.py`
   r. 27 e 81-83, `costo.py` r. 6, `catene-mux.txt` r. 74, `isa.csv` LLD e LST: bit 36-15 e 58-48 liberi, giusto).
7. **Carico delle memorie concentrate** (per vedere se "1 su 8" rompe un tetto duro, non solo il VCPL): istruzioni
   di memoria (da `memr` più `memw`) 2.399 in Gemmini e 17.746 nel 64 core (2.218 per FPGA): in 10 o 32 core sono
   240 e 69 per core, molto sotto 4.096. Nessun problema.

## Rilievi (solo errori provati)

### MEDIO 1: la condizione per riaprire O5 ("solo se 2 BRAM per core o meno") è incompleta

Il documento scrive (r. 68-69) "con 3 BRAM per core nemmeno: O8 "1 su 8" arriva già al tetto, 560 / 672. Si riapre
solo se la sintesi della fase 3 mostra 2 BRAM per core o meno", e la stessa cosa a r. 250-251. Ma N si sceglie dopo
A1, e il piano B di A1 scritto nel documento (r. 276-277) è "1 core su 2 con memoria (400 / 480)". Con la stessa
formula del documento (`conti_n4.py`: min(floor(L / (programma + 2/N)), floor(BRAM / b))):

```
python3 -I /tmp/rev4e/n2_o5.py   (uscita in /tmp/rev4e/n2_o5.txt)
BRAM 3, 1 su 2: O8 da solo 400/480; con O5: 64 core s.9452 G2 523/628 (+31%); 64 core s.9583 G8 560/672 (+40%);
                Gemmini s.2391 G32 452/542 (+13%); Gemmini s.4760 G8 505/606 (+26%)
BRAM 3, 1 su 4: O8 da solo 533/640; con O5: 560/672 (+5%) in tutti i casi
BRAM 4, 1 su 2: O8 da solo 400/480; con O5: 420/504 (+5%) in tutti i casi
```

Quindi, se A1 porta a N = 2 e la sintesi dà 3 BRAM per core, O5 aggiunge +13% / +40% di core per FPGA, non zero; anche
A5 (programma 0,5 URAM) in quel caso dà 800 / 1,5 = 533 contro 400 (+33%). La raccomandazione "No per ora" può
restare, ma la condizione per riaprirla deve dire "2 BRAM o meno, **oppure** A1 che porta a N = 2 (con 3 BRAM)": è
una decisione di Mirco da prendere prima del core, e il documento le dà un'uscita sbagliata in un caso che il
documento stesso prevede. Correzione: una riga in "In breve" punto 3 e in §4 "Perché la raccomandazione è No", con i
numeri sopra (meglio se li stampa `conti_n4.py`, aggiungendo "1 su 2" alla lista dei casi O5).

### BASSO 1: "parole" vuol dire due cose diverse

Riga 13: "1 URAM = 16.384 parole da 16 bit". Ma per il programma "parole" sono istruzioni da 64 bit: r. 237-239 "se
ognuno sta in 2.048 parole" (mezza URAM = 8.192 parole da 16 bit, ma 2.048 istruzioni da 64 bit); anche r. 141
(217.064 parole), r. 216 (2.713 parole), r. 239 (1.407). Prova che sono istruzioni: `conti_n4.py` calcola il
riempimento con `n * 4096` e `compilatore-corsa.txt` r. 27 chiama 217.064 "istruzioni". Chi legge con la definizione
di r. 13 capisce che 2.048 parole sono 1/8 di URAM. Correzione: "istruzioni (da 64 bit)" per il programma.

## Aperti (senza voto: si chiudono solo con una prova che qui non si può fare)

- **G nel 64 core.** Con il compilatore di oggi le copie non stanno 8 per FPGA in modo esatto: contando i
  `tile_prci_domain` delle memorie in `c64-f8-k256.memorie.tsv`, FPGA 0 e 4 hanno memorie di 9 tile, FPGA 3 di 7, e un
  tile ha memorie in due FPGA. Con I1 il compilatore metterebbe le copie intere; finché I1 non c'è, "G al più 8" è
  una scelta, non una misura.
- **Porte di scrittura del banco dei registri (A2).** `SEND` scrive nel registro `rd` di un altro core (`isa.csv`
  r. 25): il core che riceve può avere, nello stesso ciclo, la sua scrittura e quella in arrivo. Se serve una seconda
  porta di scrittura, i BRAM per core salgono: va nella stessa direzione del documento ("2 BRAM è il caso meno
  probabile"), ma la sintesi di A2 deve contarla.
- **Memoria esterna del chip di Parendi.** Nel Verilog non c'è un DTS che dica la misura vista dal chip; lo dice A3.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO. Tutti i numeri di O7, O8 e O5 che ho rifatto in modo mio
(memorie di lr10, quote in copie uguali, URAM per FPGA, core per FPGA, conti piccoli) sono uguali a quelli del
documento; le etichette sono al posto giusto; O5 e O8 sono portate a Mirco come decisioni, non decise. Il MEDIO
riguarda solo la condizione per riaprire O5 e va corretto e riletto da un revisore nuovo, come dice la regola.
