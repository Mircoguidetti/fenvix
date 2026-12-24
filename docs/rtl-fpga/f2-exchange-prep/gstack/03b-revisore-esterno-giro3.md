# Revisore esterno, giro 3 (codice e documenti): f2-exchange-prep (24/12/2026)

Revisore: un'altra istanza di Claude, che ha ricevuto solo i file e la domanda. Codice al commit 4ebbfb6d, più `PIANO.md` e `RISULTATI.md` com'erano nella cartella di lavoro (i segni `@@...@@` non sono giudicati).

**Verdetto: NON PULITO.** 0 critici, 3 alti, 1 medio, 4 bassi.
Non ho trovato un modo in cui i comandi spendono senza il sì, o perdono un risultato già salvato. I tre alti: una prova di chiusura non passa, la ripetizione non vede una FPGA che ignora i crediti, e una prova dà esiti falsi dopo il primo giro di difetti.

## Cosa ho letto e lanciato
- **Letto:** tutto `f2-exchange-prep/` (comandi, AWS finto, `host/`, `bench/`, `tests/`, `run_tests.py`, `run_faults.py`), `PIANO.md`, `RISULTATI.md`, il workflow, l'incarico, `SCAMBIO.md`, `fnxs_host.h`, `exchange_platform.*`, i comandi della sintesi in `core-v4-shell/aws/`, `encrypt.tcl` e i nomi dei file nel kit AWS.
- **Lanciato sul codice com'è:** le 19 prove AWS (18 passate, 1 fallita: rilievo 3); `run_faults.py` sui difetti 12, 20, 40, 42 e 75 (5 visti su 5, per il motivo giusto).
- **Lanciato su una copia in `/tmp`:** il gruppo `platform` con un caso in più; `--sweep` con una riga che segna se l'errore è davvero scattato; la ripetizione con il core v4 guastato apposta.
- **NON lanciato o non finito:** lo sweep è stato fermato dal mio tempo massimo. `create`, `live`, `delete`, `afi`, `delete_afi` e parte di `launch` non sono arrivati in fondo, quindi su quelli non dico niente. Non ho rifatto `peers`, le ripetizioni lunghe, tutti i 77 difetti, né le pagine grandi vere su GitHub (il numero di corsa non l'ho controllato). Mai il vero AWS.

## Rilievi

### 1. ALTO: la prova "un errore di AWS a ogni chiamata" non passa, perché `collect.sh` lascia accesa una macchina che ha finito
`aws/collect.sh:70` e `:47`

Se la prima ricerca del deposito fallisce una volta sola, il comando va avanti con il deposito vuoto. Allora non guarda se c'è `DONE`, scrive "Non ancora finita" e dice di tornare quasi un giorno dopo. Subito sotto scarica i risultati di quella stessa corsa, la segna come raccolta ed esce con codice 0.

**Prova 1**, `test_aws.py --sweep collect`: 4 errori su 42 danno `FAILED`: `ListBuckets` 3 e `GetBucketTagging` 2, ognuno prima e dopo l'effetto. Restano macchina, disco e allarme.

**Prova 2**, codice com'è, corsa finita con `DONE` nel deposito, `FAKE_FAIL=ListBuckets:<prossima>:InternalError`:
```
== macchina i-00000000000000001: running, accesa da 0 min
   Non ancora finita. Finisce al più tardi il 25/12 alle 13:14 (ora italiana) e si cancella da sola: rilancia da quell'ora.
== risultati 20261224-135947-74c2: esito "ok", 0 min, impronta giusta
macchine nostre: 1   allarmi: 1   dischi: 1          (codice di uscita 0)
```
Rilanciato subito, la termina ("ha finito e i risultati sono nel deposito").

**Quanto pesa:** poco in soldi, perché la macchina si spegne da sola 10 minuti dopo il salvataggio e l'allarme resta. È alto perché è la prova di chiusura 5 e fallisce, e perché il comando dice una cosa falsa.

**Correzione:** se la prima ricerca fallisce, tenere le macchine accese, ma dopo `results` (che ritrova il deposito) riguardare quelle con `DONE`. Oppure uscire con codice 1 e scrivere "non so se ha finito, rilancia adesso".

### 2. ALTO: la ripetizione dà per buona una FPGA che ignora i crediti
`host/replay.c:151-173` (`arrived`)

Il credito dice quante copie di un lotto possono essere in viaggio (contratto §2, `cr[16]`). Le finte controllano valori, numero di corsa e doppioni, ma non contano le copie arrivate senza credito. Fra FPGA vere lo stesso errore riempie i posti di chi riceve: `fnx4_consegna.sv:39` ha un segnale apposta, "il credito non è stato rispettato".

**Prova 1**, macchina giocattolo di `platform_test.c` senza il controllo del credito, 3 FPGA, host che riceve soltanto e guarda ogni 500 giri:
```
FPGA respects the credits: 5 rounds of 5 right, most copies of one lot not yet given back 2 (allowed 2)
FPGA IGNORES the credits: 5 rounds of 5 right, most copies of one lot not yet given back 30 (allowed 2)
```
**Prova 2**, il core v4 vero in Verilator con una riga cambiata (`fnx4_passo.sv:68`, `lib_credito = 1'b1`), programma `dense 22`, 2 FPGA, vera la 1, finta 0 rallentata di 100 e di 400:

| Programma host | RTL giusto | RTL che ignora i crediti |
| --- | --- | --- |
| com'è | 5 giri su 5 | **5 giri su 5** |
| con il conto delle copie | 5 giri su 5 | fermato: `lot 6 for FPGA 0: 3 copies without a credit` |

La seconda riga mostra che la regola è violata davvero, e che il controllo non ferma l'RTL giusto. Con `circuit 1 2` e `dense 3 3`, rallentando tutti di 300, il difetto non si vede nemmeno con il conto: lì ogni FPGA aspetta le altre. Serve un programma con una coppia a senso unico.

**Correzione:** in `replay.c` contare, per ogni lotto, le copie arrivate dall'ultimo `peers_flush`/`fnxs_flush` di quel partecipante; oltre `copies` è un errore. Aggiungere un tipo di guasto alla macchina giocattolo e un programma a senso unico con una finta lenta. Fino ad allora la frase "la prova dice se lo scambio è giusto" (`RISULTATI.md` §5, `PIANO.md` §5) va limitata.

### 3. ALTO: dopo `run_faults.py`, `test_machine_brakes` fallisce sempre e conta come "visti" difetti che non ci sono
`aws/tests/test_aws.py:470-471`, `run_faults.py` difetto 74

La prova cerca con `pgrep` i processi `sleep 98765` o `sleep 0.0123` **di tutta la macchina**, non solo i suoi. Il difetto 74 toglie proprio la riga che ferma il programma scappato, quindi ne lascia uno acceso per sempre. Da lì in poi la prova trova quello.

**Prove:**
- su questa macchina c'è il processo 513, nato alle 13:38. Il suo `on_machine.sh` è diverso dal nostro solo per il `kill` tolto dal difetto 74;
- codice com'è, `test_aws.py machine_brakes` da solo: `FAILED ... a process of the payload is still there`. Fallisce uguale nella corsa completa in corso (`19 tests, 1 failed`);
- stessa prova, ma cercando solo i processi con la propria cartella: `ok`. Quindi il codice è sano, è la prova che sbaglia;
- `run_faults.one` con un "difetto" che cambia solo la maiuscola di un commento: `(1, True, '... a process of the payload is still there')`, cioè **visto**.

**Conseguenza:** su questa macchina "19 prove, 0 fallite" oggi non si ottiene, e ogni difetto affidato a `machine_brakes` risulta visto comunque. Nel giro precedente (`faults-2.log`) i motivi erano giusti: il processo è rimasto solo alla fine. Non l'ho fermato perché non è mio.

**Correzione:** cercare in `/proc/*/environ` solo i processi con la cartella della prova, e fermarli alla fine anche quando la prova fallisce. Poi rifare i difetti con `machine_brakes`.

### 4. MEDIO: con due depositi, scegliere quello sbagliato fa spegnere una corsa sana
`aws/collect.sh:50`, `aws/common.sh:72-80`

Con due depositi nostri il comando si ferma e chiede di sceglierne uno, senza dire quale è della corsa. Se si sceglie l'altro e la console è muta, "nessun segno" diventa "mai partita".

**Prova:** corsa accesa da 600 minuti, con `STARTED` e una copia parziale nel primo deposito, console vuota. `FNX_BUCKET=<il secondo>` e `collect.sh`: `la termino: mai partita`, macchina `terminated`, codice 0. Senza scelta non la tocca.

È medio perché due depositi nostri sono rari: `storage.sh create` riusa quello che c'è.

**Correzione:** scrivere il nome del deposito in un'etichetta della macchina quando la si accende, e cercare i segni solo lì.

### 5. BASSO: 30 dei 70 errori "di `launch`" non succedono mai
`aws/tests/test_aws.py:592-601` e `:628-632`

L'elenco delle chiamate comprende quelle di `collect.sh`, lanciato dentro lo stesso scenario senza `FAKE_FAIL`. **Prova:** con una riga in più nel finto AWS, 30 prove su 70 finiscono con `NOT FIRED` (per esempio `ListBuckets` 3, `DescribeAlarms` 2, `DescribeVolumes` 1). `collect` ha il suo sweep, quindi manca poco; ma il totale da scrivere in `RISULTATI.md` sarebbe gonfiato.
**Correzione:** fermare l'elenco alla fine di `launch.sh`, e far fallire la prova se l'errore non è scattato.

### 6. BASSO: due numeri dei documenti non tornano
- `RISULTATI.md:52` dice "12 programmi". In `run_tests.py:30-32` le righe `matrix` sono **10**, e `faults`, `halfway` e `long` usano due di quegli stessi programmi. Da scrivere anche che uno dei due programmi a 8 FPGA (`dense 4 8`) copre **1** solo ciclo: `8 FPGAs, 1 Vcycles`.
- `PIANO.md:23` dice che il `client-token` contiene il "numero del tentativo". In `make_afi.sh:49-50` ci sono i nomi delle immagini fallite e l'ora.

### 7. BASSO: le finte accettano campi che il contratto vuole a 0
`host/peers.c:262`. **Prova:** messaggio con i byte 18, 24 e 40 diversi da 0, `crediti` = 0 e CRC giusto: `received 1, lot 7, register 4 = 0`. La regola 3 non chiede a chi riceve di guardarli, quindi le finte sono a norma; ma una FPGA vera che li sbaglia passa.
**Correzione:** un controllo in più in `replay`, o una riga nei limiti.

### 8. BASSO: `storage.sh delete` cancella un profilo IAM senza guardare di chi è
`aws/storage.sh:91`. **Prova:** nessun ruolo nostro e un profilo vuoto `fnx-afi-writer` fatto da altri: `profilo cancellato: fnx-afi-writer`. Il ruolo si controlla con l'etichetta, il profilo no.
**Correzione:** leggere l'etichetta del profilo prima di cancellarlo.

## Conteggio

| Critici | Alti | Medi | Bassi | Verdetto |
| --- | --- | --- | --- | --- |
| 0 | 3 | 1 | 4 | **NON PULITO** |
