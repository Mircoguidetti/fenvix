# Revisione gstack `review`, giro 2, del codice di `f2-exchange-prep` (24/12/2026)

**Verdetto: NON PULITO.** 0 CRITICI, 2 ALTI, 4 MEDI, 3 BASSI, tutti provati. I due ALTI si correggono con poche righe: ho provato le due correzioni su una copia e funzionano.

## Cosa ha verificato / cosa NON ha verificato

**Skill e modo:** gstack `review`, "full review" con `--all-specialists`. I passaggi degli specialisti li ha fatti lo stesso revisore, uno dopo l'altro, senza sotto-agenti. Codex non è installato, quindi il secondo parere di gstack non c'è stato: il revisore esterno è un lavoro a parte, e il suo rapporto non l'ho letto.

**Letto:** tutto `lab/rtl-fpga/f2-exchange-prep/`, `PIANO.md`, il workflow. Come contesto: il controllo del 24/12, `SCAMBIO.md`, `exchange_platform.{h,c}`, `fnxs_host.h`, `CLAUDE.md`. `RISULTATI.md` non è stato rivisto (è una bozza).

**Eseguito** su una copia in `/tmp`, senza mai chiamare la vera AWS:

| Prova | Esito |
| --- | --- |
| `run_tests.py --quick`, gruppi `lint`, `platform`, `peers`, `replay` | tutti passati |
| `aws/tests/test_aws.py` | 16 prove, 0 fallite |
| `run_faults.py` sui guasti 5, 8, 9, 12, 22, 25 | nessuno visto (rilievi 2 e 6) |
| 6 controesempi nuovi sui comandi AWS | rilievi 1, 3, 4, 5, 7, 8 |
| ultima corsa su GitHub di `f2-exchange-prep` (pagine grandi vere), solo letta | riuscita; quella prima era fallita ed è stata corretta |

**Non verificato:**
- niente sulla vera AWS, né su una vera FPGA;
- le prove lunghe (senza `--quick`) e il giro `--sweep` degli errori AWS non li ho rifatti;
- i guasti di `run_faults.py` dal 26 in poi: non li ho eseguiti;
- le pagine di `docs.aws.amazon.com` le ho lette da copie salvate, non in diretta.

## Rilievi

### 1. ALTO: se `tar` dà un avviso, i risultati finali non vanno su S3 e la macchina si spegne
`aws/on_machine.sh:24`

`if tar -czf ...; then` tratta come fallimento qualsiasi codice diverso da 0. Ma GNU tar esce con 1 anche quando l'archivio c'è e un file è solo cambiato durante la copia ([manuale](https://www.gnu.org/s/automake/manual/tar/Synopsis.html): "some files were changed while being archived"). In quel caso si saltano il salvataggio **e** i 60 minuti di nuovi tentativi (righe 27-29), che `PIANO.md` §2 promette "se il salvataggio non è riuscito".

**Prova.** Un programma di corsa lascia acceso un processo in una sessione sua (`setsid`), che scrive in `$FNX_OUT`:

```
FNX|run|4s|ok
FNX|SAVE|4s|ok
FNX|END|ok|non salvato
shutdown -h +10 f2 exchange: done
file su S3: ['dcp/probe']
on_machine.log: tar: out/monitor.log: file changed as we read it
sul disco della macchina: results.tar.gz c'è
```

Nessuna riga "riprovo". Con la correzione, stessa prova: `END|ok|salvato in results/...`, e su S3 ci sono `DONE` e `results.tar.gz`.

**Perché non CRITICO:** serve un processo sfuggito alla chiusura del gruppo, e in una corsa lunga resta la copia parziale, al più vecchia di circa un'ora. Un errore vero di `tar` (codice 2) prende la stessa strada nel codice; quel caso l'ho letto, non provato.

**Correzione:** `tar ...; if [ $? -le 1 ]; then` (provata). Per il codice 2: scriverlo sulla console e ritentare per `HOLD_MIN`, invece di spegnere subito.

### 2. ALTO: la prova "ordine spegni e mappa" non controlla l'ordine alla chiusura
`tests/platform_test.c:191-202`, caso `order`

Il commento dice che la FPGA vera è spenta "before it is let go". La riga 199 guarda però solo lo stato **alla fine**: spenta, e 5 pagine lasciate. Se le pagine si lasciano prima di spegnere, passa lo stesso. È la prova 3 di `PIANO.md` §4.

**Prova.** Guasto 8 di `run_faults.py` (`release_fakes(m)` prima di `xs_close`):

```
UNSEEN   8 mixed_platform.c, platform: the pages let go before the real one is off  <- every test passes
```

Il codice di oggi è giusto (`host/mixed_platform.c:118-120` spegne prima). Manca la prova che lo protegge.

**Correzione, provata:** come si fa già per `fpga_dma_mem_map`, aggiungere `--wrap=fpga_dma_mem_unmap` in `run_tests.py:98`, contare le chiamate con `fake->fpga[0].on` acceso, e chiedere che siano 0. Il codice giusto passa, e il guasto 8 diventa `seen ... FAILED order:206: unmapped_on == 0`.

### 3. MEDIO: `collect.sh` può terminare una corsa che va avanti
`aws/collect.sh:46`, contro la promessa della riga 2 ("it never stops a run that is going")

"Mai partita" vuol dire: nessuna riga `FNX|` nella console. Ma AWS tiene solo gli [ultimi 64 KB](https://docs.aws.amazon.com/sdk-for-ruby/v2/api/Aws/EC2/Instance.html), e la corsa scrive una riga ogni 60 minuti.

**Prova.** Macchina accesa da 5 ore, con `START` e `PROGRESS`, poi circa 73 KB di altre righe:

```
== macchina i-00000000000000001: running, accesa da 300 min
   la termino: mai partita
   terminata
```

**Perché MEDIO:** servono 64 KB di altre righe fra due `PROGRESS`. Che succeda davvero su una F2 non l'ho dimostrato.

**Correzione:** all'avvio scrivere su S3 `results/<corsa>/STARTED`, e dire "mai partita" solo se manca anche quello.

### 4. MEDIO: dopo aver cancellato un'immagine fallita, `FNX_RIPROVA=si` non riprova più
`aws/make_afi.sh:43` e `:47`

Il `client-token` usa **quante** immagini fallite esistono adesso. Se se ne cancella una, il conto torna indietro, il token è uno già usato, e AWS ridà l'immagine vecchia fallita.

**Prova.** Due tentativi falliti, `delete_afi.sh` sul primo, poi due volte `FNX_RIPROVA=si` con il finto che ora farebbe riuscire l'immagine. Tutte e due le volte:

```
immagine chiesta: afi-00000000000000002
== AWS NON HA FATTO L'IMMAGINE afi-00000000000000002: UNKNOWN_BITSTREAM_GENERATE_ERROR
```

Si resta bloccati finché non si cancella anche la seconda o non si cambia file. Non si spende niente.

**Correzione:** fare il token con i **nomi** delle immagini fallite, non con il loro numero.

### 5. MEDIO: macchina accesa senza allarme, e il messaggio non lo dice
`aws/launch.sh:77-78`

Se la risposta di `run-instances` si perde, lo script cerca la macchina **una volta sola e subito**. AWS avverte che una risorsa appena creata ["might not be immediately visible"](https://docs.aws.amazon.com/ec2/latest/devguide/eventual-consistency.html).

**Prova.** Risposte perse, e macchina visibile solo dopo 60 secondi (ritardo aggiunto da me al finto):

```
ERRORE: accensione:
An error occurred (InternalError) when calling the RunInstances operation
macchine: [('i-00000000000000001', 'running')]   allarmi: {}
```

**Perché MEDIO:** devono perdersi tutti i tentativi della CLI, e i freni dentro la macchina restano (tetto di 50,84 €). Manca però il freno esterno, e chi legge crede che non sia partito niente.

**Correzione:** cercarla più volte per 1-2 minuti; se non si trova, scrivere "potrebbe essere accesa" con il comando `collect.sh`, che rimette l'allarme.

### 6. MEDIO: sette guasti di `run_faults.py` fra i primi 25 non provano quello che dicono
`run_faults.py`, prova 6 di `PIANO.md` §4. Oltre all'8 (rilievo 2):

| Guasto | Esito |
| --- | --- |
| 5: indirizzo fisico 0 accettato | tutte le prove passano |
| 12: registri mai scritti, si accende lo stesso | tutte le prove passano |
| 22: messaggio del giro prima accettato se il CRC è giusto | tutte le prove passano |
| 25: campanello mai ripetuto quando non si manda niente | tutte le prove passano |
| 9: più pagine di quelle riservate | non compila (`unused variable 'file'`) |
| 20: un credito perso quando sono tanti | non compila (`misleading-indentation`) |
| 23: CRC non guardato | non compila (`'crc' set but not used`) |

**Prova.** 5, 9, 12, 22 e 25 eseguiti da me con `run_faults.py`; 20 e 23 compilati da me con `-Wall -Wextra -Werror`. Nel codice giusto questi controlli ci sono: mancano le prove.

**Correzione:** riscrivere 9, 20 e 23 in modo che compilino. Per 5, 12, 22 e 25 aggiungere un caso, oppure scrivere perché il guasto non cambia niente (per il 5, `xs_open` ferma già l'indirizzo 0 prima).

### 7. BASSO: con due depositi `collect.sh` si ferma prima di guardare le macchine
`aws/collect.sh:64`

**Prova.** Due depositi e una macchina accesa da 2.000 minuti, oltre il tetto: `ERRORE: c'è più di un deposito: ... Scegli con: export FNX_BUCKET=<nome>`, e la macchina resta `running`. Il messaggio dice come andare avanti, e gli altri freni restano.

**Correzione:** guardare prima le macchine, e chiedere il deposito solo per i risultati.

### 8. BASSO: `delete_afi.sh` dice "rimaste: 1" quando sono 0
`aws/delete_afi.sh:31`

`grep -cv` conta come 1 la riga vuota. **Prova.** Cancellata l'unica immagine: `Immagini nostre rimaste: 1`, e l'elenco nel finto è `{}`.

**Correzione:** `grep '^afi-' <<<"$OUT" | grep -cv unavailable`.

### 9. BASSO: l'esempio del README butta via l'esito della ripetizione
`README.md:39`

L'esempio chiama `replay_many(...)` senza guardare cosa torna. `host/replay.h:70-71` dice: "Stops at the first thing wrong [...] Returns the rounds that went right". **Prova:** le due righe citate. Chi copia l'esempio non vede un errore.

**Correzione:** `if (replay_many(...) != rounds) die(r.error);`.

## Passaggi degli specialisti

| Specialista | Rilievi |
| --- | --- |
| sicurezza | nessuno: deposito chiuso al pubblico, il ruolo può solo scrivere in due cartelle, nomi dei file controllati, workflow in sola lettura e senza segreti |
| dati | 1 |
| stati | 3, 4, 5, 7 |
| contratti fra i pezzi | 9; `peers.c` confrontato con `SCAMBIO.md`: nessuna differenza trovata |
| prove | 2, 6 |
| manutenzione, semplicità | 8 |
| prestazioni | nessuno |
| aspetto grafico | non si applica |
| temi trasversali | nessuno oltre a quelli sopra |

**Rispetto al piano:** i file nuovi stanno nelle due cartelle previste, più il workflow autorizzato.

## Conto

| CRITICO | ALTO | MEDIO | BASSO |
| --- | --- | --- | --- |
| 0 | 2 | 4 | 3 |

**NON PULITO.** Dopo le correzioni serve un giro con un revisore nuovo.
