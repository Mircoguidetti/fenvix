# Piano: kit della seconda corsa breve su una f2.6xlarge (Q1, 25/12/2026)

Incarico: `../lavori-lanciabili/CONTROLLO-25-12-orologio.md`, paragrafo 2. Codice in `lab/rtl-fpga/f2-short-run/`, in inglese; i messaggi che legge Mirco in italiano. Costo di questo lavoro: 0 €. Le scelte sono "decise da Claude, da rivedere".

**In breve:** Mirco lancia due comandi da CloudShell: `launch.sh` accende e misura, `collect.sh` raccoglie, prova l'allarme e controlla che non resti niente. Serve prima il suo sì alla spesa.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (documentazione AWS):** `set-alarm-state` fa partire l'azione solo se lo stato cambia, e l'allarme torna allo stato vero in pochi secondi, quindi si guarda la storia ([SetAlarmState](https://docs.aws.amazon.com/AmazonCloudWatch/latest/APIReference/API_SetAlarmState.html)). AWS distingue una macchina spenta da sola (`Client.InstanceInitiatedShutdown`) da una spenta con una chiamata AWS (`Client.UserInitiatedShutdown`) ([StateReason](https://docs.aws.amazon.com/AWSEC2/latest/APIReference/API_StateReason.html)).
- **Riportato da utenti, non dalla documentazione:** nella storia l'azione EC2 ha `"actionState": "Succeeded"` o `"Failed"`; e c'è chi ha visto "completed successfully" con la macchina ancora accesa ([re:Post](https://repost.aws/questions/QUVb5AEuaeTeeUyD80JtQ8jg/cloudwatch-action-says-successful-but-not-actioned)). Per questo si guardano tutte e due le cose. Il testo esatto si vede solo nella corsa: `collect.sh` salva la storia intera.
- **NON verificabile gratis:** tutto quello che riguarda AWS vero e la FPGA vera; se la seconda macchina è un computer diverso da quello del 21/12 (AWS non lo dice).

## 1. File
| File | Che cosa fa | Da dove viene |
| --- | --- | --- |
| `aws/limits.sh` | tutti i tempi, un posto solo | `fase3a/aws/tetto.sh` |
| `aws/files.txt` | l'elenco unico dei file che la macchina scarica, con il percorso intero: la macchina rifà lo stesso albero di cartelle, che `huge_pages.sh` vuole. Le impronte si calcolano da qui (il 21/12 gli elenchi erano due) | nuovo |
| `aws/common.sh`, `aws/launch.sh` | controlli, prova a secco, accensione zona per zona, allarme, attesa della partenza. Senza `FNX_SPENDO=si` scrive il costo e si ferma | `fase3a/aws/lancia.sh`, con la richiesta ripetibile e gli errori di `f2-exchange-prep/aws/` |
| `aws/on_machine.sh` | gira sulla macchina | `fase3a/aws/sulla_macchina.sh` |
| `aws/collect.sh`, `aws/judge.py` | raccoglie, prova l'allarme, termina, controlla; `judge.py` legge le risposte di AWS e dà l'esito della prova | `fase3a/aws/raccogli.sh` |
| `compare.py`, `compare.awk` | confronto con il 21/12, in due modi | nuovo |
| `aws/cost.py`, `aws/cost.awk` | costo in due modi | `fase3a/costo.*` |
| `tests/` | AWS finto dietro la vera AWS CLI, macchina finta, guasti | `f2-exchange-prep/aws/tests/`, `fase3a/aws/test_macchina.sh` |

`misura.c`, `barriera.c`, `prepare_machine.sh` e i programmi delle FPGA finte **non si copiano**: la macchina li scarica dalle loro cartelle allo stesso commit. Una prova controlla che i sorgenti della misura siano quelli del commit del 21/12 (`fb19a1f2`): se cambiano, il confronto non vale.

I dati utente sono piccoli: mettono i freni e scaricano `on_machine.sh` e i file, ognuno con la sua impronta. Limite 16 KB, controllato.

## 2. Che cosa gira sulla macchina, in ordine
1. Tutte le misure del 21/12, uguali e nello stesso ordine (M9; M8 e M6; M5, M1-M4; driver XDMA e M7).
2. Poi le quattro cose nuove, ognuna con il suo tempo massimo. Se una fallisce scrive `FNX|ERRORE` e si passa alla seguente:
   - **barriera:** `stdbuf -oL barriera 8 100000`, tre volte (senza `stdbuf` un tempo scaduto butterebbe anche la riga già misurata). Un controllo rifiuta ogni uscita che non ha le due righe, lenta e veloce, con `thread=8` e `barriere=100000`. Qui, con 4 processori, si prova con 200 barriere: conta la forma, non il tempo;
   - **`aws`:** c'è? quale versione? conosce l'opzione `--checksum-sha256` che usa `save_dcp.sh`? Si lancia il comando vero senza credenziali e senza rete: "Unknown options" è no, l'errore di credenziali è sì, altro è "non so" (con `help` un disco senza `groff` direbbe no a torto). Cercato con il PATH con cui parte la macchina, non con quello cambiato dalla prova;
   - **pagine grandi:** si azzerano quelle della misura, poi `prepare_machine.sh` com'è: 9 pagine e la cartella montata;
   - **programmi delle FPGA finte:** `huge_pages.sh --build-only` com'è, più i quattro file host collegati alla libreria vera di AWS.
3. `FNX|END` con il numero di righe e l'ora in cui la macchina si spegnerà da sola.

**Tempi massimi:** ogni chiamata di misura 5 minuti invece di 20 (il 21/12 tutta la corsa ne ha presi 2). La somma di tutti i massimi sta sotto il tetto: lo controlla una prova.

## 3. La prova dell'allarme (`collect.sh`)
Il 21/12 la macchina si spegneva da sola 15 minuti dopo la fine: con un allarme morto la prova sarebbe passata lo stesso. Adesso si spegne **90 minuti** dopo la fine, mai oltre il tetto di 120 dall'avvio. `launch.sh` scrive l'ora italiana entro cui raccogliere.

In quest'ordine, e ogni passo chiede che il precedente sia riuscito:
1. risultati salvi in CloudShell e completi (il conto delle righe torna);
2. mancano almeno 30 minuti allo spegnimento da sola;
3. l'allarme è `OK`, con le azioni accese, la soglia, la macchina e l'azione giuste, non è mai scattato prima, e AWS ha **almeno una misura vera** di CPU di quella macchina: con i punti mancanti contati come buoni, `OK` da solo non prova niente. Si aspetta al più 15 minuti, poi "NON FATTA";
4. si scrive su un file un codice unico e l'ora, e si lancia `set-alarm-state` con quel codice nel motivo;
5. si guarda per al più 10 minuti. **Riuscita** solo se nella storia c'è il nostro codice e, dopo, un'azione `ec2:terminate` con `Succeeded`, **e** la macchina è `terminated`, **e** il motivo è `Client.UserInitiatedShutdown`, **e** l'ora della terminazione sta entro 10 minuti dallo scatto (se manca o è più tardi: "DA LEGGERE", può averla terminata qualcuno a mano). Se il motivo è `Client.InstanceInitiatedShutdown` (si è spenta da sola) è "NON RIUSCITA". Se è un altro ancora è "DA LEGGERE": la documentazione non dice quale motivo lascia un allarme, e la storia salvata serve a deciderlo;
   Se la macchina **si sta ancora spegnendo** (`shutting-down`) non si scrive nessun esito e si chiede di rilanciare: può durare più di 10 minuti (il 21/12 almeno 6 e mezzo) e non si paga. Conta l'ora in cui lo spegnimento è cominciato;
6. **l'esito si scrive su un file prima di ogni terminazione nostra, e un esito scritto non si ricalcola**: la nostra terminazione lascia lo stesso motivo di quella dell'allarme. Poi terminazione normale se serve. L'allarme si cancella solo a macchina terminata.

**Se la pagina si chiude** (CloudShell lo fa dopo 20-30 minuti senza tasti): si rilancia lo stesso comando. Con l'esito scritto, finisce il lavoro. Con il codice nella storia, giudica quella prova. Con il codice sul file ma non nella storia, e la macchina ancora accesa, la prova non era partita e si rifà. Se intanto la macchina si è spenta da sola senza nessuno scatto nella storia, è "NON FATTA". Se si torna dopo più di un'ora AWS ha dimenticato la macchina: "DA LEGGERE", con la storia. Se AWS non risponde non si scrive nessun esito e non si termina niente: si chiede di rilanciare. Lo stesso comando in due pagine insieme rovinerebbe la prova: il secondo si ferma subito. Si ferma anche se CloudShell è aperta in un'altra regione, perché lì la cartella è un'altra. Ogni attesa sta sotto i 15 minuti e il comando ricorda di premere un tasto.

Se i risultati sono incompleti non si tocca niente e si chiede di rilanciare; se si ripete, `FNX_COMUNQUE=si` termina senza provare l'allarme.

**Resta non provato:** che la misura superi la soglia da sola dopo 24 punti. Far scattare a mano prova l'azione, non il conteggio.

## 4. Il confronto con il 21/12, deciso prima
**Regola:** quanto può scostarsi un numero lo dicono i numeri di quel giorno. "Diverso" non è un errore della corsa: è la risposta.

| Misure | Quanto può scostarsi | Perché |
| --- | --- | --- |
| M1, M2 (7 grandezze ciascuna), M5, M6 (64 B e lettura OCL) | la nuova mediana sta fra il minimo e il p99 di quel giorno, e mai oltre −12,4% / +18,0% | è la variazione vista in quella corsa. Il limite in più è quello di M5: serve dove il p99 è molto lontano (M6 a 64 B, 3.330 contro 1.920 ns) |
| M6 a 4 KB | come sopra | il p99 è 2,17 volte la mediana: da solo lascerebbe passare un tempo raddoppiato |
| M3 (8 punti), M4 (2) | ±1,1% dei cicli | la stessa misura fatta due volte quel giorno (indirizzo fisso e che cresce): lo scarto più grande è 54.409 contro 53.838, 1,06% |
| M8, barriera lenta | ±13,5% | quel giorno un numero solo. Lo scarto è quello di tre corse sulla macchina di sviluppo: preso in prestito |
| M7, driver XDMA (8) | da −12,4% a +18,0% | quel giorno solo mediane. In prestito da M5, che passa dalla stessa PCIe con lo stesso orologio |

In tutto 37 numeri. Le soglie esatte le scrive `compare.py` in `expected.txt` prima della corsa. Una chiamata di misura con errori si butta intera, come fa `otto.py`. Si buttano anche le misure fatte con l'immagine di riserva (`base=0x1100`), che ha un'altra shell: allora l'esito è "INCOMPLETO".

**Tre esiti:** "SI RIPETONO" solo con 37 su 37 dentro; "DIVERSI", con l'elenco; "INCOMPLETO: N su 37" se ne manca anche uno.

**Il conto a 8 FPGA si rifà sempre**, con qualunque esito, con i numeri nuovi. Se ne manca uno che serve si scrive "NON CALCOLATO" e quale manca: mai un numero vecchio al suo posto. Si decide con lr10 e l'obiettivo di oggi, 5,5 volte: un ciclo ogni 19,61 µs (1/(5,5 × 9.270 Hz)). I byte sono quelli veri di lr10 (`lr10-fnxir/risultati/compila-10x10-senza-morti-k320.txt`, 320 core, 2.607 cicli). Con i numeri del 21/12 fa così:

| | a 250 MHz | a 229,9 MHz |
| --- | --- | --- |
| Tempo che resta per lo scambio | 9,19 µs | 8,27 µs |
| Strada scelta, diretta: da 2,74 a **6,38 µs** | ci sta | ci sta |
| Strada di riserva, con l'host: barriera al massimo, caso leggero e pesante | 6,64 e **5,34 µs** | 5,72 e **4,42 µs** |

- **Strada diretta:** se nel caso pesante supera il tempo che resta, si dice subito a Mirco;
- **barriera veloce** (oggi si stima 1-2 µs): sotto 4,42 µs la riserva basta anche a 229,9 MHz; sopra 6,64 non basta mai; in mezzo dipende dal caso. La strada scelta non dipende da questo numero;
- **manca `aws`, o non si compila, o l'allarme non spegne:** si corregge prima di Q2, che altrimenti si fermerebbe o resterebbe senza l'ultimo freno.

**Aggiornamento del 25/12, dopo il piano:** Mirco ha detto che Verilator su lr10, misurato su un server AWS con 64 core, fa circa **19,9 kHz** e non 9,27. La misura non è ancora sul ramo comune: non l'ho potuta controllare. Con 5,5 volte un ciclo deve durare 9,14 µs, e il motore di oggi ne usa 10,43 per il solo calcolo (a 250 MHz): per lo scambio non resta tempo, e la tabella qui sopra vale solo per la velocità vecchia. `compare.py` usa 19,9 e lo dice; accetta un'altra velocità come secondo argomento. I 37 numeri e le loro soglie non cambiano, perché non dipendono dal motore. I lanci a pagamento sono fermi finché Mirco non li riapre.

**Limiti:** i 2.607 cicli vengono dal compilatore di prima, senza le memorie vere. La barriera si misura su un processore solo: per la macchina da 8 FPGA, che ne ha due, è un minimo. Il 9,27 kHz di Verilator nella tabella viene da un articolo.

## 5. Costo (STIMATO)
Prezzi già usati nel progetto. Tipico 60 minuti, **2,27 €**; massimo 135 minuti, **5,10 €**, con IVA: uguali a prima. Le cose nuove prendono circa 5 minuti sulla macchina e, di solito, 10 per la prova dell'allarme (al massimo 25); il 21/12 la corsa intera è costata 18-25 minuti contro i 60 previsti, quindi ci stanno. Se Mirco non lancia mai `collect.sh`, la macchina si spegne da sola 90 minuti dopo la fine: circa 3,60 € in tutto.

## 6. Prove che lo chiudono
Le 8 dell'incarico. In più: ogni comando rilanciato arriva alla stessa fine; una risposta di AWS persa non accende due macchine; una lista di guasti messi uno alla volta nei nostri file, ognuno visto da almeno una prova.

## 7. Revisione del piano
| Giro | Chi | Critici / alti / medi / bassi | Dopo |
| --- | --- | --- | --- |
| 1 | gstack `plan-eng-review` (`gstack/01-plan-eng-review.md`) | 0 / 2 / 5 / 3, **non pulito** | corretti tutti: esito dell'allarme scritto prima di terminare, soglie rifatte per lr10 a 5,5 volte |
| 1 | revisore esterno (`gstack/01b-revisore-esterno.md`) | 0 / 0 / 2 / 0, pulito | corretti tutti e due |
| 2 | revisore esterno nuovo (`gstack/02-revisore-esterno-giro2.md`) | 0 / 0 / 2 / 1, **pulito** | corretti tutti e tre |
