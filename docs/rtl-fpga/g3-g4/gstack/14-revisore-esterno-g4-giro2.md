# G4, revisore esterno, giro 2 (25/12/2026, commit c124da5e)

## Verdetto: NON PULITO. 0 CRITICO, 1 ALTO, 1 MEDIO, 3 BASSO
Il risultato di G4 (stesse uscite del chip a ogni ciclo, P0 e P1) è vero: l'ho rifatto sul Rocket piccolo e regge anche con un banco più severo. L'ALTO è un'altra cosa. Sui due Rocket il guscio perde in silenzio le asserzioni del chip, e un commento del codice dice che nel Verilog non ci sono.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con comandi eseguiti (cartella `/tmp/rev53/ext`):**
- **Rocket piccolo rifatto** con `prova_g4.sh` (`gen/`, `src/`, `src.log` copiati): exit 0, 21.532 cicli, guscio 0 righe diverse, `late` 21.347, `broken` solo 3000 e 3001, `mute` 21.287. I 6 file `.cycles` sono identici a quelli di `s5` (`run1.out`).
- **Banco più severo sul piccolo** (`tb_legal.sv`): misure, attributi e risposte d'errore a caso. Chip e guscio danno file identici su 21.531 cicli.
- **Rocket grande, solo il chip rieseguito** (`cbigsolo.log`): da solo `mem_r_valid` cambia un'uscita in 23.313 cicli, `mem_r_bits_id` in 7, `mem_b_valid` e `mem_b_bits_id` in 0, come scritto. L'errore `input` cambia solo la seconda impronta (0 e 23.313 righe).
- **Copie in `risultati/`:** uguali ai file delle corse. Orari: gusci fatti dopo l'ultima modifica di `genera.py`, corse fatte dopo le costruzioni.
- **P0** (pyslang 9.1.0): PicoRV32 0 errori; 7 senza il modulo in cima; 22 senza la macro (21 nomi usati prima della dichiarazione, 1 modulo). Rocket piccolo 0 in tutti i casi.
- **P1:** rifatto su Rocket piccolo e PicoRV32. La libreria buona passa, quella con `Verilated::time()` è fermata.
- **Bit che non cambiano:** maschere decodificate, 95 su 288 e 167 su 488; i 4 segnali sempre pronti sono quelli scritti.
- **Testo del convertitore:** una corsa mia, 327 MB e 52 stampe in 100 s, non finito. Sta nell'intervallo scritto.

**NON verificato:** `genera.py` sui Rocket e `prova_pico.sh` (vietati dal brief); il guscio del grande rieseguito (letti solo i file); il passaggio Scala/FIRRTL; un simulatore diverso da Verilator; i 14 GB (il testo dice già "misura non salvata"); quali asserzioni del grande possono scattare.

## Rilievi

### 1. ALTO: sui Rocket il guscio perde in silenzio le asserzioni del chip, e il codice dice che non ci sono
- **Frase falsa:** `lab/rtl-fpga/g4/fnx_da_firrtl.py`, righe 5-6: "The Verilog has SYNTHESIS defined in its first line: the assertions and the random first values go away". `SYNTHESIS` toglie solo le stampe. Restano 75 `assert(...)` attive in `chip.sv` del piccolo e 370 nel grande (`grep -cE '^\s*assert__\w+: *assert\('`).
- **Prova:** stesso banco (`tb_strong.sv`: scritture dalla porta d'ingresso con byte abilitati fuori dalla misura, cioè un banco sbagliato), prima con il chip e poi con il guscio consegnato:
```
chip:   %Error: chip.sv:13340: Assertion failed in tb.dut.ldut...dcache.unnamedblk2.assert__assert
        Verilog $stop, Aborting...   -> uscita 1, fermo dopo 728 cicli
guscio: nessun messaggio, 21530 cicli, programma "giusto" 2 volte -> uscita 0
```
  Con un banco AXI legale (`tb_legal.sv`) l'asserzione non scatta e i due sono uguali.
- **Causa:** il convertitore scarta le asserzioni (in `src.log`: `'sv.always': 19, 'sv.ifdef': 19`). `genera.py`, riga 1146, mette `sv.` fra le scartate che lo fermano, ma con `--fnx` non riceve il rapporto. Nel guscio resta solo il nome (`if (1) begin : assert__assert end`).
- **Nessuno lo dice:** la parola "assert" o "asserzioni" non c'è in `src.log`, nel resoconto del guscio (che scrive "niente che vada diverso"), in `RISULTATI-g4.md` o in `g3-g4/CONSEGNA.md`. Il limite 3 parla solo di H6. Con il solo Verilog, invece, un chip con un `assert` ferma il convertitore (provato, `as/as.sv`).
- **Perché ALTO:** un test che con il chip fallisce, con il guscio passa. È lo stesso difetto che `g1-g2/RISULTATI.md` (revisore esterno del giro 8) ha chiuso per la strada `--verilog`, e `CONSEGNA.md` propone `--fnx` a chi ha chip da FIRRTL. L'uguaglianza delle uscite non ne è toccata.
- **Correzione minima:** correggere il commento di `fnx_da_firrtl.py`. Scrivere il limite in `RISULTATI-g4.md` e `CONSEGNA.md` con i numeri 75 e 370 e il rimando a U4. Meglio anche: con `--fnx --verilog`, `genera.py` conta gli `assert` del sorgente e li scrive nel resoconto e in testa al guscio, o si ferma senza `--accetta-rapporto`.

### 2. MEDIO: 17 ingressi del Rocket piccolo possono essere scollegati e la prova dà "uguale"; il limite non è scritto, e "tutti gli ingressi" è falso
- **Prova A (`deaf.sv`):** nel guscio, alla chiamata del motore (riga 13202), 16 ingressi sostituiti con costanti: `front_aw_bits_{len,size,burst,lock,cache,prot,qos}`, `front_ar_bits_{size,burst,lock,cache,prot,qos}`, `front_w_bits_last`, `mmio_b_bits_resp`, `mmio_r_bits_resp` (47 bit). Con `tb_rocket.sv`: `cmp` con `chip.cycles` senza differenze, programma giusto 2 volte.
- **Prova B (`deafirq.sv`):** `interrupts` sempre 0 verso il motore: ancora file identico. Le interruzioni cambiano, ma nessuna uscita lo mostra.
- **Il banco può vederlo:** con `tb_legal.sv` il guscio di prova A dà 21.487 righe diverse, quello vero 0. Quindi il guscio consegnato è giusto e manca solo la copertura.
- **Causa:** `tb_rocket.sv`, righe 119-123 (13 ingressi `front_*_bits_*` e `front_w_bits_last` costanti, mai capovolti: 43 bit) e riga 41 (`b_resp` e `r_resp` sono 0 a ogni fronte). Sono quindi inesatti il commento a riga 7 ("clock and reset are never turned", come se il resto lo fosse), "Come" in `RISULTATI-g4.md` ("capovolge gli ingressi ... meno clock e reset") e la tabella Revisioni ("il banco capovolge tutti gli ingressi"). Il limite 6 parla solo delle uscite.
- **Perché non ALTO:** per i Rocket il collegamento degli ingressi è generato dallo stesso codice provato su PicoRV32, e il guscio vero passa il banco più severo.
- **Correzione minima:** aggiungere al limite 6 gli ingressi fermi e le interruzioni senza effetto, e correggere le tre frasi. Meglio: mettere nel banco le circa 8 righe di `tb_legal.sv`.

### 3. BASSO: `prova_g4.sh` tiene ancora il guscio di una corsa vecchia, senza dirlo
- **Prova:** nella mia corsa `genera.py` non è mai partito (`s/gen.log` non esiste), l'esito è "exit 0" e in `run1.out` nessuna riga dice che `gen/` era già lì. Se `genera.py` cambia, un rilancio nella stessa cartella prova il guscio vecchio.
- **Causa:** `prova_g4.sh`, righe 25 e 36. La correzione dell'ALTO del giro 1 riguarda solo le corse (riga 62). Anche `s5` e `b5` hanno `gen/` copiato da `small` e `big` (si legge nei percorsi in `piccolo.txt` e `grande.txt`). Gli orari dicono che era quello giusto.
- **Correzione minima:** una riga "gen/ e src/ già presenti, non rifatti", oppure rifare `gen/` se `genera.py` o `src/` sono più nuovi.

### 4. BASSO: `CONSEGNA-chiusura.md` di G1-G2 dice ancora "Unico caso noto con un valore diverso senza messaggio"
- **Prova:** `RISULTATI-g3.md` ne dà altri due che riguardano anche G1-G2. Limite 1: ingresso cambiato con `=` al fronte, "può dare altri **valori** ... C'era già in G1-G2". Limite 4: `force` e `release` su due uscite in catena, "senza messaggio ... c'è anche senza uscite calcolate". Con `FNX_OTHER_SIMULATOR` se ne aggiunge un terzo (limite 4 di G4).
- **Causa:** `docs/rtl-fpga/g1-g2/CONSEGNA-chiusura.md`, primo punto di "Limiti da sapere". Sono state cambiate le righe sotto, non questa.
- **Correzione minima:** "Casi noti", con il rimando ai limiti 1 e 4 di G3 e al limite 4 di G4.

### 5. BASSO: `g3-g4/CONSEGNA.md` non dice che cosa si perde con `FNX_OTHER_SIMULATOR`
- **Prova:** in "Che cosa cambia" c'è solo "servono con un simulatore che non è Verilator". Il costo (una macro del chip cambiata dal banco non viene scoperta) si trova solo seguendo il rimando del punto 3 a `RISULTATI-g4.md`.
- **Correzione minima:** mezza riga nello stesso punto.

## Rilievi del giro 1: stato
| Rilievo | Stato |
|---|---|
| ALTO, file di una corsa vecchia | Corretto per le corse: cancellate, e ogni codice d'uscita è controllato. Resta `gen/` (rilievo 3) |
| Percorsi ingresso-uscita del grande | Corretto e verificato, con l'errore apposta `input` |
| Canale di lettura delle periferiche | Corretto e verificato, con `mute` |
| PicoRV32: confronto e P0 su due gusci | Corretto: stesso guscio in `/tmp/g3/pico2` |
| Momenti di lettura di PicoRV32, causa dei 22 errori, modulo in cima, confronto a caso non fatto | Corretti, frasi vere |
| Valore atteso vuoto, riga tagliata, uscite salvate, 14 GB | Corretti |

Difetti nuovi portati dalle correzioni: solo la frase "capovolge tutti gli ingressi" (rilievo 2).

## Risposte alle domande
1. **La prova è abbastanza forte?** Per le uscite sì: vettore, momenti, codici d'uscita ed errori apposta funzionano. Non vede 17 ingressi (rilievo 2) né le asserzioni perse (rilievo 1).
2. **P0 e P1 sono quelli del piano?** Sì. Macro e modulo in cima sono scritti nei risultati, con il costo.
3. **Numeri e frasi:** i numeri controllati sono veri. È falsa la frase sugli ingressi capovolti. Mancano due limiti: asserzioni e ingressi fermi.
4. **Correzioni del giro 1:** vedi la tabella. Le due consegne sono incomplete (rilievi 1, 4 e 5).
