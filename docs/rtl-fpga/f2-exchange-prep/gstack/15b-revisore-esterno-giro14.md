# Esito: PULITO — critici 0, alti 0, medi 3, bassi 3

Revisore esterno del giro 14. Copia in `/tmp/f2x/r14/ext`, commit `3c715969`, confronto con `f3597de0`. Prove mie in `/tmp/f2x/r14/ext-work`. I rapporti in `gstack/` non li ho letti.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo:**
- `stuck.py --check`: `ok: 8 cuts, the widths, the lists` (3 min 43 s su macchina carica). `run_tests.py --quick lint`: tutto a posto.
- `stuck.py` non perde assegnazioni: nei 13 file ne trova 925, e ogni altro `<=` del testo è un confronto (elencati uno per uno). Restano fuori solo i quattro registri dichiarati.
- **Tre tentativi di far passare un circuito rotto, tutti falliti:**
  - bit 13-15 di `quando` nella raccolta. Nello strumento sono tenuti a 0 insieme agli altri due pezzi della tabella, che hanno campi diversi. Però `l-long` ha un `quando` di 65.233, con quei tre bit a 1. Non ho rifatto la ripetizione con il taglio;
  - `f_ferma`, due bit scelti dalla parità del Vcycle. Ci sono fermate pari (`dense 4 8`, Vcycle 0) e dispari (`stop`, Vcycle 299);
  - bit 23 di `busy` a 0, da solo. Passa 6 programmi piccoli, ma `many 0 8` lo ferma in 8 prove su 16.
- Il circuito giusto (con sole letture in più) non è mai stato fermato in 11 programmi: 24 giri (`ROUNDS` in `circuit_faults.py`), ogni FPGA a turno, due velocità. Sono `dense 22 2`, `dense 0 2`, `dense 4 8`, `l-first`, `l-lots`, `l-outputs`, `l-queue`, `l-agenda`, `code`, `many`, `host`.
- La logica del passo `changed` del workflow, eseguita con un `gh` finto.
- I conti: 305 rotture (179 + 107 + 19), 24 programmi, 114 difetti, 25 prove AWS.

**NON verificato:**
- l'elenco intero di `stuck.py`: una corsa su una parte dei registri non è finita in circa 25 minuti e l'ho fermata. Non so se una parte sta nei 340 minuti di GitHub;
- gli altri 13 programmi con il circuito giusto; la prova larga; `run_faults.py`; le prove AWS (`test_aws.py`); niente su GitHub, AWS o FPGA vere;
- `not_seen.txt` e i segni `@@…@@`, che mancano come dichiarato.

## Rilievi

### MEDIO 1 — il nuovo limite di 5 minuti all'archivio può far perdere tutti i risultati di una corsa
`lab/rtl-fpga/f2-exchange-prep/aws/on_machine.sh:26,34,47,84`. Nato in questo diff.

`pack` adesso ferma `tar` dopo 5 minuti (3 per la copia di ogni ora) e torna con errore. Se succede al primo `tar`, la scelta dei file da lasciare fuori non parte nemmeno, e ogni nuovo tentativo ricomincia da capo con lo stesso limite.

Prova, con la funzione vera in scala 1/100 (limite S3 50 MB, 3 secondi):

| Risultati | Codice di adesso | Codice di `f3597de0` |
| --- | --- | --- |
| 150 MB di testo, 42 MB compressi: **sotto** il limite S3 | `rc=1` | `rc=0`, 42.116.695 byte |
| 180 MB a caso più un file piccolo: sopra il limite | `rc=1`, `left-out=[]` | `rc=0`, `left-out=[out/big.bin]`, il file piccolo è salvo |

In scala vera: qui `tar -czf` fa circa 29 MB/s sul testo (273 MB in 9,3 s) e 41 MB/s su dati a caso (400 MB in 9,7 s). Quindi 300 s bastano per circa 9-12 GB non compressi. La macchina f2 può essere più veloce: non misurato. Il commento alle righe 8-9 chiede solo di stare sotto 5 GB **compressi**, e `RISULTATI.md` §5 dice che se l'archivio è troppo grande restano fuori solo i file più grandi. Oltre quella misura le due frasi sono false: non si salva niente, nemmeno le copie parziali.

Correzione: se il tempo scade, passare alla scelta per dimensione semplice (`plain`) invece di uscire; oppure usare un compressore veloce. Aggiungere le due prove della tabella.

### MEDIO 2 — l'elenco dirà "non visti" bit che si vedono, e il totale sarà gonfiato
`tests/stuck.py:54-61, 241-262, 333`.

Lo strumento conta le **scritture**, non i registri. Un registro azzerato con `x <= '0` e poi scritto a pezzi con `x[i] <= …` diventa due voci. La prima riceve solo zeri, quindi finisce per intero fra i "non visti".

Prova, `stuck.right(12)` (`dense 0 2`):
```
fnx4_raccolta.sv b_d      width 512  bits ever given a 1: 0
fnxs_exchange.sv counters width 256  bits ever given a 1: 0     counters[]  width 32: 32
fnxs_receive.sv t_done    width 168  bits ever given a 1: 0
fnxs_receive.sv busy      width 24   bits ever given a 1: 0     busy[]      width 1: 1
fnxs_receive.sv ep_now    width 9    bits ever given a 1: 0     ep_now[]    width 1: 1
fnxs_receive.sv poll_busy width 8    bits ever given a 1: 0
fnx4_passo.sv f_v         width 2    bits ever given a 1: 0
```
Sono 979 bit solo in queste sette voci, e nel testo la loro scrittura intera è sempre `'0`, quindi vale per ogni programma. L'elenco dirà `busy: 0-23`, e la prima riga dirà che quei bit "can stay at 0 … and every replay is right". È falso: con il bit 23 di `busy` a 0 `many 0 8` si ferma (8 prove su 16).

L'errore è dalla parte prudente e non nasconde una FPGA sbagliata. Ma il numero che andrà in `@@HELD@@` sarà sbagliato, e per i registri scritti a pezzi "ogni bit, uno alla volta" non è vero: `busy[]` è una voce sola di 1 bit, tenuta in tutti i 24 posti insieme.

Correzione: non contare le scritture il cui valore è una costante zero, o unire le due voci. Scrivere in `RISULTATI.md` §7 che i bit scritti per numero sono tenuti tutti insieme (oggi lo dice solo un commento alla riga 56).

### MEDIO 3 — il workflow può saltare delle prove e restare verde
`.github/workflows/f2-exchange-prep.yml:5-6, 60-69`.

Il passo `look`, eseguito con file finti:
```
'x [only held 0 1 2]'  [aws/launch.sh, host/replay.c]     -> aws=no circuit=no held=yes parts=[0, 1, 2]
'the next push'        [README.md]                         -> aws=no circuit=no held=no
'[only held 12 13]'    [tests/stuck.py]                    -> held=yes parts=[12, 13]
```
- Con `[only held …]` un push che cambia `aws/` o `host/` non prova né i comandi AWS né il circuito. Il commento dice "leaves the rest for a later push", ma il push dopo guarda solo i propri file: se non li ritocca, quelle prove non partono più e niente lo dice.
- Le parti 12 e 13 non esistono (vanno da 0 a 11), ma vengono accettate: rifanno parti della 0 e della 1.
- Una modifica al circuito vero (`core-v4/rtl`, `scambio-pcim/rtl`, `exchange-shell`) non è in `paths`: l'elenco invecchia senza una corsa rossa.

Correzione: con `[only held …]` aggiungere un lavoro che finisce rosso con scritto che cosa è rimasto fuori; accettare solo 0-11; aggiungere le tre cartelle a `paths`, o scrivere che va lanciato a mano.

### BASSO 1 — le macchine insieme possono essere più di 4
`.github/workflows/f2-exchange-prep.yml:4-5, 28, 78`.

Il commento dice "never more than 4 machines". `huge-pages` non ha `needs`, quindi gira insieme ad `aws`, che da solo ne usa 4: sono 5. Non c'è `concurrency` (letto dal file: `False`), quindi due push vicini hanno ognuno il proprio limite.

Correzione: `needs: huge-pages` su `aws`, e un gruppo `concurrency`; oppure correggere la frase.

### BASSO 2 — i programmi ripetuti sono 27, non 28
`docs/rtl-fpga/f2-exchange-prep/RISULTATI.md`, §3, prova 2.

Le prove `matrix` in `run_tests.py` sono 27, tutte diverse (`27 27`). Il diff ha cambiato 27 in 28, ma `dense 0 2`, aggiunto alla prova larga, in `matrix` c'era già.

Correzione: rimettere 27.

### BASSO 3 — "585 registri" sono 585 voci, per 559 registri
`docs/rtl-fpga/f2-exchange-prep/PIANO-metodo.md`, "La proposta".

`stuck.names()` dà 585 nomi. Unendo quelli dello stesso registro (`busy` e `busy[]`, `my_bell[31:0]` e `my_bell[63:32]`) ne restano 559. Stessa causa del MEDIO 2.

Correzione: scrivere "585 voci, 559 registri".

## Risposte alle domande
- **Una FPGA sbagliata può passare senza che un documento lo dica?** Non ho trovato nessun caso. Le classi escluse sono larghe, ma dichiarate.
- **`stuck.py` può dire "visto" quando non è vero?** Non ho trovato nessun caso. Se la simulazione muore, il bit conta come non visto.
- **Può lasciare fuori un registro senza dirlo?** No, sul circuito di oggi. Sbaglia nell'altro verso (MEDIO 2).
- **Una FPGA giusta può essere fermata?** Mai successo negli 11 programmi provati.
- **Il workflow può saltare una parte o usare più macchine?** Sì, tutti e due (MEDIO 3, BASSO 1).
- **I documenti dicono il vero?** Sì in quello che ho controllato, tranne i punti sopra.
