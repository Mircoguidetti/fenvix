# Revisore esterno, giro 2: codice, misure e risultati dei pacchetti UVM (24/12/2026)

**Esito: PULITO. 0 CRITICO, 0 ALTO, 2 MEDIO, 4 BASSO.** Il banco a pacchetti vede le stesse cose di quello di oggi in tutte le prove che ho inventato io,
tranne quando le sue tabelle si riempiono, e lì lo dice con l'errore `CAPACITY`. I numeri della misura, rifatti con un programma mio, tornano.
I due medi sono frasi di `RISULTATI.md` da correggere, non errori del codice dei pacchetti.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, leggendo:** tutto il codice di `uvm-packets/` (un'occhiata meno attenta a `ports_test.sv`), il file di GitHub Actions, piano, risultati, documento di controllo, e i file del
  banco di oggi con cui si confronta.
- **Verificato, facendo girare i due banchi (3×3, uscite registrate):**
  - 144 registrazioni rovinate da me con 8 agenti: messaggi inventati su canali fermi e occupati, più porte nello stesso ciclo, scritture sbagliate su mmio, errori negli
    ultimi cicli. 139 uguali; 5 diverse, e in tutte e 5 la prima differenza è `CAPACITY` (già scritto nei limiti);
  - 19 registrazioni rovinate da me con 1 agente: 19 uguali;
  - 10 corse con attese e `a_ready` cambiati da me (nessuna attesa, attese lunghe, `a_ready` a caso), con 1-8 agenti: 8 uguali, fino a 14.626 errori nello stesso
    ordine; 2 diverse, con attese di 3.000 cicli, e anche lì la prima differenza è `CAPACITY`.
- **Verificato, rifacendo i conti:** medie, minimi, massimi, L, U (a), (b), (c), rumore e tutti i rapporti a 3× e 5,5×, senza usare `analyze.py`, `analyze.sh` o `uvm_verdict.py`.
  La regola è quella scritta nel piano. L'unica differenza è il rumore, 6,36 invece di 6,17 con 22 agenti, perché i numeri pescati a caso sono altri: nessun "sì" o "no" cambia.
- **Verificato:** `measure.csv` ha 400 righe, nessuna doppia, ordine bilanciato (posto medio 3,5 per tutti); le 57.863 operazioni della registrazione lunga sono
  uguali; il banco di oggi non è cambiato dal commit 079876b0; `uvm_verdict.py` è la copia esatta; la spiegazione di (b) corrisponde al codice di Verilator
  (`VlDynamicTriggerScheduler::evaluate` risveglia tutti i processi in attesa).
- **Verificato, dati del chip:** nei file aggiunti (`gstack/` escluso) e nella loro storia non c'è nessun valore più lungo di 16 cifre; nei risultati ho visto solo impronte, conteggi e
  nomi di messaggi. I testi degli errori passano da un filtro che toglie i valori lunghi.
- **NON verificato:** le corse su GitHub Actions (ho letto solo i loro risultati), lr10, il chip vero acceso, la conversione della logica (non rifatta), la misura intera (rifatte solo 3 corse
  con 22 agenti, con un altro revisore sulla macchina: 0,89 e 0,94 µs per (c), 1,59 per (a)). I segnaposto `@@LR10@@`, `@@PATCH@@`, `@@REVIEW@@`.
- **Da sapere sull'indipendenza:** ho letto le righe con l'esito degli altri rapporti in `gstack/` quando avevo già trovato i rilievi qui sotto, ma prima di scriverli in questo file.
  Non ho letto i loro rilievi. Dopo ho solo aggiunto la prova con le attese cambiate.

## MEDIO

### 1. "In breve" dice "aperto" dove la regola del piano dice "no"
- **Dove:** `RISULTATI.md`, righe iniziali, motore a 3×: "il conto resta **aperto**: 2,26-2,69× con i valori di mezzo, 2,08-2,31× con i peggiori".
- **Prova:** `results/analysis.txt`, 22 agenti, regola del piano, motore 3×: `middle 2.26-2.69 open, worst 2.08-2.31 no`. In fondo allo stesso file:
  `rule of the plan  grouped reads  engine 3.0x: never`. Il mio conto dà 2,264-2,687 e 2,075-2,302: anche il lato migliore del caso peggiore è sotto 2,45.
- La domanda era "fino a quanti agenti si arriva a 2,45×". Con la regola scritta prima di misurare, a 3× la risposta è **nessuno**, e non è scritta da nessuna parte.
- Stesso punto, la prima frase: "da 56,9 µs a 0,8-1,8 µs". Il valore di mezzo secondo il piano è il più alto fra (a) e (b), cioè **10,5**, e il banco di oggi corretto,
  quello usato nel conto, costa **17,1**. Tutti e due i numeri ci sono nella sezione 4, ma non in alto.
- **Come si corregge:** in alto scrivere "a 3×, con la regola del piano, per nessun numero di agenti è provato; con 22 il caso peggiore è no", e accanto a 0,8-1,8 mettere 10,5 e 17,1.

### 2. Il banco "corretto" non dà sempre gli stessi errori: a volte ne dà uno in più
- **Dove:** `RISULTATI.md`, sezione 8: "dà gli stessi errori con qualche messaggio in ordine diverso, solo quando il chip è guasto e scade una finestra del traffico".
- **Prova** (rifatta da me con `corrupt.sh`, 8 agenti; è anche in `results/patches-8.txt`):
  - `window_mem+0`: oggi 4 messaggi e **0 errori**; il corretto 5 messaggi e **1 errore** (`TRAFFIC`, "an agent never completed a window"), perché conta 0 finestre e non 1;
  - `mmio10`: oggi 14 messaggi, il corretto **15**: un "answer without a request" in più al ciclo 115204, dopo la fine. Qui non scade nessuna finestra.
- I pacchetti, in tutte e due le prove, sono uguali al banco di oggi. La misura non cambia: sulle uscite buone il corretto è uguale. È sbagliata la frase.

## BASSO

### 3. Due script dicono "tutto bene" quando non hanno confrontato niente
- `corrupt.sh` con la lista degli altri banchi vuota: `mm_code | OK |  | code 5` e `same: 1  not same: 0`. Non ha confrontato nulla.
- `check_live.sh` con la lista degli agenti vuota: stampa `same: 0  not same: 1  of 0` ed esce con 0.
- Il file di GitHub Actions passa sempre liste piene, quindi nessun risultato di oggi è toccato. Basta un controllo all'inizio.

### 4. "Se ogni anello si legge con un viaggio suo il risultato non cambia" conta solo gli anelli pieni
- Per sapere quali anelli sono pieni e se c'è un errore, il computer deve leggere anche i puntatori e i registri di errore. `pk_taps.sv` li legge a ogni fermata senza contarli.
- **Prova, 22 agenti, motore 3×, solo (a), caso peggiore:** 31,1 letture per fermata danno 2,486. Con 66 letture in più (2 puntatori e 1 errore per 20 core e 2 bus) 2,454. Con anche
  le 82 tabelle delle richieste aperte **2,415, sotto 2,45**.
- La definizione è quella del piano, e la lettura raggruppata è già chiesta al guscio. Va solo scritto che senza raggruppare il margine può sparire.

### 5. "Contando due volte" vale solo per una parte dei numeri
- `RISULTATI.md` dice che i numeri della sezione 4 sono contati con due programmi. `analyze.sh` calcola solo le mediane e il caso di mezzo: non i minimi e i massimi, non il rumore, non i
  valori peggiori, che sono quelli che decidono il "sì".
- **Prova:** `results/analysis_awk.txt` ha 5 righe, senza nessun valore "worst" né intervalli. I miei conti confermano anche quelli, quindi è una frase da precisare o un pezzo da aggiungere.

### 6. Il controllo di `collect.sh` sui dati del chip lascia passare un valore da 64 bit
- Il commento dice che una riga che sembra un dato del chip ferma lo script. Il controllo cerca 17 cifre o più, ma un valore da 64 bit ne ha **16**.
- **Prova:** una riga con `0123456789abcdef` passa. Oggi non esce niente, perché i valori sono già tolti prima da `corrupt.sh` e `compare.py`: è solo la seconda barriera che non tiene.

## Da ricordare quando si riempie `@@PATCH@@` (non sono rilievi)
- Con 1 agente 297 delle 434 prove "uguali" non cambiano niente di visibile: 0 errori e lista di operazioni identica a quella della registrazione buona. Con 8 agenti sono 35 su 414. Il numero va detto.
- Sui file che ci sono adesso `checks_seen.py` dice `never seen the same: 2` (permesso di scrittura non dato, età del canale D). Le prove nuove li fanno scattare: ho provato `t27w`
  e `t38_long0-2` con il codice attuale e 8 agenti, 4 su 4 uguali. Anche `r173`, che in `patches-8.txt` è diversa, adesso è uguale. I file vanno sostituiti con quelli della corsa nuova.
- I lavori `patches` su GitHub Actions finiscono sempre in verde, anche con prove diverse: conta il file dei risultati, non il colore.

## Voto
| CRITICO | ALTO | MEDIO | BASSO |
| --- | --- | --- | --- |
| 0 | 0 | 2 | 4 |

PULITO
