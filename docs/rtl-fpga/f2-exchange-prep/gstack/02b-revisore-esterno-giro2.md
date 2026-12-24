# Revisore esterno, giro 2 (codice): f2-exchange-prep (24/12/2026)

Revisore: un'altra istanza di Claude, che ha ricevuto solo i file e la domanda. Codice al commit cdb05d60, più `PIANO.md` e `README.md` com'erano nella cartella di lavoro.

**Verdetto: NON PULITO.** 1 critico, 1 alto, 5 medi, 1 basso.
Il critico: `collect.sh`, che promette di non fermare mai una corsa che va avanti, può spegnere una corsa sana dopo una sola risposta mancata di AWS.

## Cosa ho letto e lanciato
- **Letto:** tutti i comandi di `aws/` e il finto AWS con le sue prove; `host/`, `bench/`, `tests/`, `run_tests.py`, `run_faults.py`, il workflow, `PIANO.md`, l'incarico, `SCAMBIO.md`, `fnxs_host.h`, `exchange_platform.*`; del kit AWS `encrypt.tcl` e le parti di `aws_build_dcp_from_cl.py` su nomi e manifesto.
- **Lanciato, su una copia, tutto passato:** `run_tests.py --quick lint platform peers` (171 s) e `replay` (160 s); `test_aws.py` con `launch_and_collect`, `results_are_not_lost`, `collect_never_started`, `launch_goes_wrong`, `whole_life`.
- **Esperimenti miei, su una copia:** sono le prove qui sotto. Mai il vero AWS.
- **NON lanciato:** le altre prove AWS, `--sweep`, le prove lunghe (100 ripetizioni e oltre), `run_faults.py`, il workflow con le pagine grandi vere.

## Rilievi

### 1. CRITICO: `collect.sh` spegne una corsa sana se la console non risponde una volta
`aws/collect.sh:41` e `:46`, `aws/common.sh:64`

Se la macchina è accesa da almeno 20 minuti e le righe `FNX|` sono vuote, il comando decide "mai partita" e la termina. Le righe però possono mancare per altri motivi. `console` nasconde gli errori (`2>/dev/null`). La riga 46 rifà la chiamata, e se la seconda riesce ne deduce che la console è vuota: butta l'uscita e guarda solo che non ci sia errore. Non guarda nemmeno se nel deposito c'è già la copia oraria di quella corsa.

**Prove** (macchina accesa da 600 minuti, `collect.sh` lanciato una volta):

| Caso | Risultato |
| --- | --- |
| La console ha `START` e `PROGRESS`; fallisce solo la prima `GetConsoleOutput`, la seconda va | `la termino: mai partita`, macchina `terminated`, codice di uscita 0 |
| AWS risponde senza testo, e nel deposito c'è `partial.tar.gz` di quella corsa | uguale; poi `SOLO UNA COPIA PARZIALE` |
| Dopo l'ultima riga `FNX\|` ci sono 76 KB di righe del kernel (il finto AWS tiene gli ultimi 64 KB) | uguale |

**Limite della prova:** la vera AWS CLI ritenta da sola gli errori passeggeri, quindi nel primo caso l'errore deve durare più dei suoi tentativi. Il secondo caso non ha bisogno di nessun errore. Quanti KB tiene il vero AWS non l'ho trovato nelle due pagine consultate (GetConsoleOutput e "unreachable instance").

**Perché le prove non lo vedono:** `test_collect_never_started` fa fallire la console sempre (`*`), mai una volta sola; lo sweep di `collect` parte da una macchina che ha già finito.

**Correzione:** una sola chiamata, tenendo separati "errore", "nessun testo" e "testo senza righe FNX". Non terminare se nel deposito c'è qualcosa di quella corsa. `on_machine.sh` può scrivere un file `STARTED` in `results/<corsa>/` appena parte: è un segno che non scorre via. Senza quel segno, chiedere un sì prima di terminare. Aggiungere le tre prove della tabella e uno sweep di `collect` su una corsa in corso.

### 2. ALTO: se `tar` dà un avviso, i risultati della corsa non si salvano e non si riprova
`aws/on_machine.sh:24` (e `:29`, dentro lo stesso `if`)

`tar` esce con 1 anche solo per "file changed as we read it", con l'archivio fatto. Lo script lo prende per un fallimento: salta il salvataggio, le ripetizioni e l'ora di attesa (`HOLD_MIN`), e spegne dopo 10 minuti. Succede uguale se `tar` fallisce davvero, per esempio a disco pieno.

**Prova:** un programma che lascia un piccolo registratore in una sessione sua (`setsid`), che scrive in `$FNX_OUT`, e finisce bene. Righe stampate:
```
FNX|run|5s|ok
FNX|SAVE|5s|ok
FNX|END|ok|non salvato
```
Nel registro: `tar: out/temperature.log: file changed as we read it`. Nel deposito resta solo `dcp/probe`; freno: `shutdown -h +10`. La corsa risulta "ok" e il risultato è perso (in una corsa lunga resta la copia oraria).

**Limite della prova:** ci vuole un processo fuori dal gruppo del programma. `kill` sul gruppo non lo ferma; la prova `child` copre solo un figlio dello stesso gruppo.

**Correzione:** accettare il codice 1 di `tar`; con un codice più alto riprovare dentro lo stesso ciclo di attesa, e come ultima strada mandare i file singoli. Fermare tutti i processi del programma, anche quelli con una sessione propria (per esempio con un cgroup o `systemd-run`). Aggiungere la prova.

### 3. MEDIO: una macchina può restare accesa senza allarme e senza avviso
`aws/launch.sh:76-78`

Se la risposta di `run-instances` si perde, lo script guarda una volta sola se la macchina c'è. AWS scrive che il risultato di un comando "might not be immediately visible to all subsequent commands you run" e consiglia di ripetere la lettura con attese crescenti ([EC2, eventual consistency](https://docs.aws.amazon.com/ec2/latest/devguide/eventual-consistency.html)). Il finto AWS la mostra sempre subito, e così nasconde il caso.

**Prova:** finto AWS cambiato perché la macchina compaia negli elenchi dopo 3 secondi, e risposta persa alla `RunInstances` vera. Esce `ERRORE: accensione: An error occurred (InternalError)...`, codice 1; stato: una macchina `running`, allarmi `{}`. Il messaggio non dice che può essere accesa né nomina `collect.sh`. Restano i due freni interni, quindi la spesa si ferma al tetto (50,84 €).

**Correzione:** ripetere `run-instances` con lo stesso `client-token`, che ridà la stessa macchina, oppure rileggere per 1-2 minuti. Se il dubbio resta, dire "può essere accesa" e dare il comando `collect.sh`.

### 4. MEDIO: risultati interi sul deposito, ma presi per una copia parziale e poi cancellati
`aws/collect.sh:23-32`, `aws/storage.sh:52-58`

Il salvataggio manda prima `results.tar.gz` e poi `DONE`. Se la macchina muore in mezzo, `collect.sh` ignora il file intero, scarica la copia oraria e segna `COLLECTED`. Da lì `storage.sh delete` cancella anche il file intero.

**Prova:** deposito con `partial.tar.gz` e `results.tar.gz`, senza `DONE`. `collect.sh`: `SOLO UNA COPIA PARZIALE`; `storage.sh delete`: `CANCELLATO TUTTO`. `test_results_are_not_lost` passa proprio da questo stato e lo considera giusto. La finestra è stretta: pochi secondi, o i tentativi falliti su `DONE`.

**Correzione:** se c'è `results.tar.gz` senza `DONE`, scaricare quello, controllarlo con `gzip -t` e dirlo.

### 5. MEDIO: un deposito non nostro con un nome simile viene svuotato e cancellato
`aws/common.sh:36-41`, `aws/storage.sh:79-80`

Il ruolo si riconosce dall'etichetta, il deposito solo dal nome (`fnx-afi-` più 12 caratteri). L'etichetta si scrive ma non si legge mai.

**Prova:** nell'account c'è solo `fnx-afi-produzione01`, con etichetta `owner=another project` e il file `clienti.csv`. `storage.sh delete` risponde `deposito cancellato: fnx-afi-produzione01`. Il caso è raro, ma non si torna indietro.

**Correzione:** leggere l'etichetta con `get-bucket-tagging` prima di toccare il deposito. Se manca (creazione interrotta), accettarlo solo se è vuoto.

### 6. MEDIO: la ripetizione dice "tutto giusto" a una FPGA che dichiara letti posti mai scritti
`host/replay.c:222`, `bench/replay_bench.cpp:107`

Le finte si accorgono di un campanello impossibile e lo scrivono nel loro registro 4 (bit 5), ma nessuno lo legge: `replay_step` guarda solo l'errore dell'host, il banco solo il registro della FPGA vera. Un `letto` troppo avanti è pericoloso: fra 8 FPGA vere farebbe riscrivere righe non ancora lette.

**Prova con il circuito vero:** in una copia di `fnxs_send.sv` il campanello verso le altre FPGA dice `head_from + 9`. Registrazione fatta con il circuito giusto (`dense`, seme 3, 3 FPGA), ripetizione con quello guasto: **5 giri giusti su 5, nessun errore**, mentre il registro 4 delle due finte vale 0x20. Lo stesso con la macchina giocattolo di `platform_test.c`: 5 giri su 5.

Se il guasto riguarda anche i campanelli verso l'host, `host->error` lo prende. Il banco 1 guarda già i registri delle finte (`check_end`).

**Correzione:** in `replay_step` fermarsi se il registro 4 di una finta non è 0. Scrivere accanto al risultato anche le riletture (registro 22), come chiede `SCAMBIO.md` §7.

### 7. MEDIO: un lotto di troppo alla fine dell'ultimo giro non si vede
`host/replay.c:207-225` e `replay_many`

La ripetizione si ferma appena tutto è arrivato; dopo `check` non guarda più gli anelli.

**Prova:** la macchina giocattolo, finito il giro, rimanda un lotto già mandato con dentro parole sbagliate. Con 1 giro: `1 of 1`, nessun errore. Con 3 giri lo vede il giro dopo (`lot 0 for FPGA 1 has run 1, not 2`). Resta scoperto l'ultimo giro.

**Correzione:** dopo `check`, continuare `replay_step` per un tempo fisso: ogni lotto o credito in più è un errore.

### 8. BASSO: dopo l'ultima cancellazione dice che resta un'immagine
`aws/delete_afi.sh:31`

`grep -cv unavailable <<<""` conta la riga vuota. **Prova:** cancellata l'unica immagine, stampa `Immagini nostre rimaste: 1`; nell'account finto ce ne sono 0.
**Correzione:** contare solo le righe che cominciano con `afi-`.

## Risposte alla domanda
- **Spendere senza un sì:** non ho trovato un modo. Senza `FNX_SPENDO=si` lo stato del finto AWS resta vuoto.
- **Lasciare qualcosa acceso:** sì, senza allarme e senza avviso (3), ma i freni interni la spengono al tetto.
- **Perdere un risultato pagato:** sì (1, 2, 4).
- **Toccare roba d'altri:** sì, un deposito con un nome uguale nella forma (5).
- **Le finte e il contratto:** nelle prove lanciate lo seguono: 5.631 lotti e 5.309 crediti a caso, 0 corse sbagliate, e registri uguali al modulo vero.
- **La ripetizione trova una FPGA sbagliata:** sì per parole cambiate, numero di corsa e crediti persi (prove lanciate) e per i lotti doppi dentro il giro (solo letto nel codice); no nei casi 6 e 7.
- **Le prove provano quello che dicono:** in gran parte sì. I buchi trovati sono scritti nei rilievi 1, 2, 3 e 4.

## Conteggio

| Critici | Alti | Medi | Bassi | Verdetto |
| --- | --- | --- | --- | --- |
| 1 | 1 | 5 | 1 | **NON PULITO** |
