**Esito: NON pulito. 0 CRITICI, 2 ALTI, 5 MEDI, 3 BASSI.** Skill gstack `plan-eng-review`, 25/12/2026, su `../PIANO.md`. I due alti si correggono nel piano, prima di scrivere il codice.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato eseguendo:** conto a 8 FPGA (`otto.py`) con i numeri del 21/12 e con quelli di lr10; `barriera.c` con 4 e 8 thread; `huge_pages.sh --build-only` dal repository, da una cartella piatta e da un albero con i soli file necessari; collegamento dei file host alla libreria vera di AWS; opzione `--checksum-sha256` con una AWS CLI vera, senza credenziali; costo.
- **Tornano:** 37 numeri; −12,4% e +18,0% da M5; 1,06% da M3; 13,5% (30.666/27.017); 13,92 µs; 4,37 µs come aritmetica; 2,27 € e 5,10 €. `misura/` e `aws/` di fase3a sono uguali al commit `fb19a1f2`; `barriera.c` è nata dopo, quindi la prova sui sorgenti non la deve comprendere.
- **NON verificato:** tutto quello che succede su AWS vero; il testo della storia dell'allarme; che AWS scriva `Client.UserInitiatedShutdown` quando termina l'allarme (la documentazione lo lega alle chiamate EC2, non nomina gli allarmi); la compilazione con il gcc 8.5 di Rocky 8 (qui gcc 13.3); se nell'immagine di AWS ci sono `aws` e `groff`.
- **Non eseguito della skill:** il revisore esterno (Codex non c'è, da qui non si può lanciare un'altra istanza): **lo deve lanciare la sessione principale**. Saltati telemetria, configurazione, registri di gstack e ricerche fuori, come chiesto. Le scelte sono "deciso da Claude, da rivedere".

## Rilievi

### ALTO 1. Rilanciando `collect.sh`, un allarme morto può risultare "RIUSCITA" (§3, passi 4-6; conf. 9/10)
- **Prova (controesempio).** La storia dice `Succeeded` ma la macchina resta accesa: è il caso re:Post citato dal piano. Dopo 10 minuti `collect.sh` la termina lui, con una chiamata EC2. La pagina si chiude. Al rilancio "giudica quella prova" e trova `Succeeded`, `terminated` e `Client.UserInitiatedShutdown`, il motivo lasciato **dalla sua stessa terminazione**. La regola del piano, scritta in Python:
  `dopo 10 min, macchina accesa: NON RIUSCITA` → `terminata da collect.sh, rilancio: RIUSCITA`.
- **Stesso punto, errore opposto:** l'ora si segna *prima* di `set-alarm-state`. Se la pagina si chiude in mezzo, il rilancio giudica una prova mai cominciata e dà "NON RIUSCITA" a un allarme sano.
- **Danno:** è l'ultimo freno delle 20 ore di Q2.
- **Correzione:** (a) l'esito si scrive su file **prima** di qualsiasi `terminate-instances` nostra, e un esito scritto non si ricalcola; (b) prima di terminare si scrive "termino io": con quel segno e senza esito, "RIUSCITA" è vietata; (c) `set-alarm-state` porta un testo con un codice unico: se nella storia non c'è, la prova non è partita e si può rifare; (d) due guasti nelle prove: pagina chiusa dopo la nostra terminazione, pagina chiusa fra segno e comando.

### ALTO 2. Le soglie decise prima (4,37 e 14,68 µs) sono del vecchio obiettivo 3× e di un altro chip (§4; conf. 9/10)
- **Prova.** 35,96 µs = 1/27.810 Hz, "3 x 9,27 kHz" (`fase2/numeri/dati.txt` r. 3). L'obiettivo è 5,5× (`TABELLA-DI-MARCIA.md` r. 3): 1/(5,5 × 9.270) = **19,61 µs**. 5.135 cicli sono del chip da 64 core, non di lr10. Con la stessa formula, a 250 MHz:

| Caso | Barriera massima a 3× | Barriera massima a 5,5× |
| --- | --- | --- |
| 64 core, k 96, leggero (quello del piano) | 4,37 µs | **−11,98 µs: mai** |
| lr10, 320 core, leggero | 22,98 µs | **6,64 µs** |
| lr10, 320 core, pesante | 21,68 µs | **5,34 µs** |

- **Danno:** con una barriera di 5 µs il piano scrive "la riserva non basta", ma per lr10 a 5,5× basta. Con 3 µs scrive "arriva all'obiettivo", ma per il chip che usa, a 5,5×, non ci arriva. Lo stesso vale per 14,68 µs: a 5,5× lr10 ammette 9,19 µs, contro i 6,38 stimati nel caso pesante. Oggi quindi ci sta.
- **Correzione:** decidere con lr10 e 5,5×: `otto.py` con `--matrice lab/rtl-fpga/lr10-fnxir/risultati/compila-10x10-senza-morti-k320.txt`, periodo 19,61 µs. Dare anche il numero a 229,9 MHz. I numeri a 3× si tengono solo come confronto con il 21/12, con il nome scritto accanto. Limite: 2.607 cicli sono del compilatore di prima, senza le memorie vere; va scritto.

### MEDIO 3. Un numero può raddoppiare e restare "dentro" (§4, riga M6; conf. 9/10)
- **Prova.** Per `bar4_scrivi4K_rileggi` minimo e p99 sono 3.229 e 7.060 ns, mediana 3.260. Una mediana nuova di 7.000 passa come "si ripete, il conto resta com'è". Rifatto con `otto.py`: la strada con l'host e barriera di 1 µs va da 12,05 a **20,01 µs**, e la soglia di 4,37 diventa **−3,59**. La strada diretta non cambia.
- **Correzione:** rifare **sempre** il conto con i numeri nuovi, soglia della barriera compresa. La tabella serve a dire "uguale o diverso", non a saltare il conto. Per M6 da 4 KB aggiungere un limite più stretto (proposta: lo stesso di M7, −12,4% / +18,0%).

### MEDIO 4. Non è detto che cosa succede se mancano dei numeri (§4; conf. 9/10)
- **Prova.** Gli esiti sono "tutti dentro" e "qualcuno fuori". Se il driver XDMA non si installa, la macchina scrive `salto` o un errore e mancano gli 8 numeri di M7: 29 su 37, nessuno fuori. In più `otto.py` butta intera una chiamata con `errori` diverso da 0: il confronto deve fare lo stesso.
- **Correzione:** terzo esito, "INCOMPLETO: N su 37", mai "si ripetono". Due guasti nelle prove: M7 assente, chiamata con `errori=1`.

### MEDIO 5. La prova della barriera con 8 thread qui non finisce, e un tempo scaduto perde anche la riga buona (§2 e §6; conf. 9/10)
- **Prova.** Il container ha 4 processori. `barriera 8 1000` prende 6,3 s, con 6,1 ms a barriera veloce: 100.000 sarebbero circa 10 minuti. `timeout 3 barriera 8 100000 > file` lascia **0 righe**: il programma scrive tutto solo alla fine, quindi si perde anche la misura lenta.
- **Correzione:** qui `barriera 8 200`, per la forma e non per il tempo; sulla macchina `stdbuf -oL barriera 8 100000`. Il controllo pretende anche `barriere=100000`. I numeri presi qui non si citano.

### MEDIO 6. "Conosce `--checksum-sha256`?" può rispondere no quando è sì (§2; conf. 8/10)
- **Prova.** Con una AWS CLI 1.46.3 senza `groff`, `aws s3api put-object help` esce con 255 (`Could not find executable named "groff or mandoc"`) e l'opzione compare 0 volte. La stessa CLI l'opzione **la conosce**: il comando vero arriva a "Unable to locate credentials", uno inventato dà "Unknown options". Il piano non dice come si controlla.
- **Correzione:** niente `help`. Si lancia `put-object` con l'opzione, senza credenziali e con `AWS_EC2_METADATA_DISABLED=true`: "Unknown options" è no, errore di credenziali è sì, altro è "non so". Non manda niente ad AWS.

### MEDIO 7. La finestra per lanciare `collect.sh` è di 30 minuti, e il 21/12 ne sono passati 22 (§3; conf. 8/10)
- **Prova.** Spegnimento 60 minuti dopo la fine, almeno 30 richiesti: ne restano 30. Il 21/12 la prova è finita verso le 15:13 e Mirco ha raccolto verso le 15:35 (`fase3a/RISULTATI.md` r. 32-35). Con circa 8 minuti in più la prova è "NON FATTA", e per rifarla servono altri 2,27 €.
- **Correzione:** 90 minuti, sempre entro il tetto di 120. Il massimo resta 5,10 €, il tipico non cambia. Solo se Mirco non raccoglie si pagano 30 minuti in più, **1,13 €**. `launch.sh` scrive l'ora italiana entro cui raccogliere.

### BASSO 8. `huge_pages.sh` "com'è" vuole l'albero delle cartelle (§1-2; conf. 9/10)
- **Prova.** I comandi da copiare mettono tutti i file in una cartella sola (`basename`). Così la compilazione fallisce: `/tmp/exchange-shell/tests/redirect.h: No such file or directory`. Con 12 file al loro posto riesce.
- **Correzione:** `files.txt` tiene i percorsi interi e la macchina li ricrea. Una prova compila da una cartella che contiene solo quei file.

### BASSO 9. Manca un limite: la barriera si misura su un processore solo (§4; conf. 8/10)
- **Prova.** La f2.6xlarge ha 1 socket (M9). `RISULTATI.md` r. 10-11 dà già per non verificato il passaggio fra due socket, e il conto a 8 FPGA lo mette in conto. Il piano non lo dice per la barriera.
- **Correzione:** scrivere che il numero è un minimo per la macchina da 8 FPGA.

### BASSO 10. Le attese superano la vita di una pagina CloudShell (§3; conf. 8/10)
- **Prova.** 15 minuti al passo 3 più 10 al passo 5 fanno 25, più la terminazione. `fase3a/aws/raccogli.sh` r. 5 scrive che CloudShell chiude dopo 20-30 minuti senza tasti. Rende probabile il caso dell'ALTO 1.
- **Correzione:** al più 15 minuti per lancio, poi si ferma e dice di rilanciare; una riga ricorda di premere un tasto.

## Le sezioni della skill
- **Ambito:** accettato com'è. Più di 8 file, ma ognuno copia un pezzo già provato: unirli cambierebbe comandi già visti funzionare. Deciso da Claude, da rivedere.
- **Architettura:** ALTO 1, BASSO 8, BASSO 10. Seconda forma considerata: far giudicare l'allarme a un comando separato. Scartata: un comando in più per Mirco, e il file con l'esito basta.
- **Qualità:** MEDIO 6. L'elenco unico dei file toglie il doppione del 21/12: giusto.
- **Prestazioni e costo:** MEDIO 7. Le chiamate vecchie con un tempo massimo sommano circa 80 minuti: per le quattro cose nuove ne restano meno di 40. La prova sulla somma, già nel piano, basta.

```
launch ─► misure 21/12 ─► 4 cose nuove ─► END ─► collect: salva ─► allarme OK? ─► scatta ─► giudica ─► termina
              │                │                    │                 │              │          │
          [M7 assente:     [barriera:           [previsto]      [senza misure:   [chiuso qui: [chiuso dopo:
           MANCA, M4]       MANCA, M5]                            previsto]       MANCA, A1]   MANCA, A1]
```

- **Modi di fallire senza avviso:** ALTO 1 e MEDIO 4. Gli altri lasciano un messaggio.
- **Già esistente e riusato bene:** misura, freni, richiesta ripetibile, conto a 8 FPGA, costo.
- **Fuori ambito:** il conteggio vero dei 24 punti dell'allarme (dichiarato nel piano); 8 FPGA insieme; due socket.
- **Lavoro in parallelo:** no, i file dipendono uno dall'altro. **Decisioni in sospeso:** nessuna, tranne il sì di Mirco alla spesa.

## Da fare, in ordine
1. **Prima del codice:** §3 con esito su file e codice unico (ALTO 1); §4 con lr10 e 5,5× (ALTO 2).
2. **Nel piano, stesso giro:** conto sempre rifatto (3), esito INCOMPLETO (4), 90 minuti (7), limite del socket (9).
3. **Nel codice e nelle prove:** barriera (5), controllo di `aws` (6), albero dei file (8), attese (10).
4. Rilettura delle correzioni e revisore esterno nuovo.

**Consiglio facoltativo, non contato come rilievo:** `collect.sh` può salvare anche l'evento `TerminateInstances` di CloudTrail, che dice **chi** ha terminato. Che compaia in tempo non è verificato.
