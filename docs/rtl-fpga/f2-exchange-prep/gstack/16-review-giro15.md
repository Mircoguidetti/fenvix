# Esito: PULITO — critici 0, alti 0, medi 1, bassi 1

Revisione gstack `review`, giro 15 (25/12/2026), di `git diff 3c715969..HEAD` (`04081b1e`). L'alto del giro 14 è risolto per le corse che rispettano la regola dei 5 GB compressi. Resta un caso più raro, fuori da quella regola.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo** (nessun AWS vero; GitHub solo in lettura):

| Prova | Esito |
| --- | --- |
| `test_aws.py` machine_archive e machine_too_much | 2 su 2 |
| rimesso, in una copia, il limite di 5 minuti all'archivio finale | `machine_archive` fallisce: la prova nuova vede l'errore del giro 14 |
| `run_faults.py 73 93 94` (il 73 ha il testo cambiato) | 3 visti su 3; il testo di tutti gli 11 difetti di `on_machine.sh` c'è una volta sola |
| `on_machine.sh`, un minuto = 1 s, 95 minuti prima del tetto: `tar` intero di 30, poi 12 per il ridotto | salvato, 1 file fuori |
| lo stesso, `tar` intero di 55 minuti, con il codice di adesso e di `f3597de0` | rilievo 1 |
| `stuck.py --check` | `ok: 8 cuts, the widths, the lists`, 2 min 47 s |
| tutte le 925 assegnazioni del circuito: quali azzeramenti salta adesso `stuck.py` | 19 registri; ognuno ha un'altra scrittura che copre tutti i suoi bit. **Nessun registro e nessun bit sparisce** |
| conteggi | 566 voci, 559 registri, 27 programmi `matrix`, 24 programmi: giusti |
| la prova dell'elenco vecchio del giro 14 (`x: 9-12` su 4 bit, `y: never written` falso) | adesso la parte 0 li dice tutti e due, exit 1 |
| passo `look` del workflow con un `gh` finto, 8 casi | giusti; senza risposta di GitHub parte tutto |
| i 4 nomi nuovi di `not_shown.txt`, nel registro della corsa GitHub 51730452251 | tutti e 4 `UNDECLARED`, con "harmless" nei programmi letti |
| gli altri `UNDECLARED` e `STALE` di quella corsa | tutti a posto nell'elenco. Manca solo "agenda: ciclo a 10 bit", ed è giusto: adesso il programma `code` lo vede (2 su 4) |

**Verificato leggendo:** tutto il diff, `on_machine.sh`, `save_dcp.sh`, `limits.sh`, `stuck.py`, il workflow.

**NON verificato:**
- la prova larga, `not_seen.txt`, i segnaposto `@@`: si fanno dopo;
- se una parte di `held` sta nei 340 minuti;
- la velocità di `tar` su una f2.6xlarge: qui 299 MB di testo in 13,1 s, cioè 22,9 MB/s;
- le altre prove AWS (`machine_brakes`, gli `--sweep`) e il resto di `run_faults.py`: non eseguiti;
- una corsa vera del workflow nuovo: l'ordine dei lavori l'ho letto dal file;
- due difetti di `not_shown.txt` riprovati qui: fermati dal limite di 5 minuti, senza risposta. Vale il registro di GitHub;
- secondo modello: Codex non è installato. Non posso lanciare altri agenti, quindi la revisione trasversale l'ho fatta io: non è un parere indipendente.

## I rilievi del giro 14

| Rilievo | Adesso |
| --- | --- |
| archivio finale fermato a 5 minuti (alto / medio 1) | risolto fino a circa 50 GB di testo; oltre, rilievo 1 |
| copia di ogni ora che salta senza dirlo | risolto: lo scrive, e la prova lo controlla |
| `[only held …]` e parti 12-13 (medio 2 / medio 3) | risolto: tolto |
| modifica del circuito che non fa partire le prove | dichiarato nel commento |
| azzeramenti contati come bit non visti (medio 2) | risolto, tranne 2 bit: rilievo 2 |
| più di 4 macchine | risolto per un push; due push di fila dichiarati |
| elenco vecchio detto giusto | risolto |
| 28 programmi, `--programs 23`, 585 registri | corretti |

## Risposte alle domande
- **I risultati si possono ancora perdere?** Sì, solo con circa 50 GB di testo o più: rilievo 1.
- **La macchina può restare accesa oltre il tetto?** No. `poweroff -f` parte dai dati di avvio e `on_machine.sh` non lo tocca. L'archivio finale smette comunque prima del tetto.
- **Un archivio lento può fermare il controllo della corsa?** Solo per poco: al massimo 6 minuti di `tar` e 3 di S3 per ogni copia, circa 9 invece di 12. Resta tempo: 80 minuti fra la fine più tarda della corsa e il limite dell'archivio.

## Rilievi

### 1. MEDIO: se l'archivio intero vuole più di metà del tempo che resta, non si salva niente
**Dove:** `lab/rtl-fpga/f2-exchange-prep/aws/on_machine.sh:23-26`, `:30`, `:51`.

**Che cosa succede:** il primo `tar` ha metà del tempo fino al minuto 1.325. Se non basta, `pack` esce, e la scelta dei file da lasciare fuori non parte. Ogni nuovo tentativo rifà lo stesso `tar` intero con **meno** tempo, quindi non può riuscire. Il commento dice il contrario ("so that another try … still fit").

**Prova** (`gstack-work/pack2.py`: un minuto = 1 s, tetto 96, quindi circa 90 minuti per salvare; `tar` intero di 55, ridotto di 5):

| Risultati | `f3597de0` | Adesso |
| --- | --- | --- |
| sotto il limite di S3 | `END\|ok\|salvato`, dopo 57 s | `END\|ok\|non salvato`, dopo 95 s |
| sopra il limite di S3 | salvato, 1 file fuori con il suo nome | `END\|ok\|non salvato` |

Adesso su S3 resta solo `STARTED`, e le righe sono cinque volte `archivio dei risultati non riuscito`.

**Conto:** una corsa di 20 ore finisce al più tardi al minuto 45 + 1.200 = 1.245. Restano 80 minuti, quindi 40 per il primo `tar`: a 22,9 MB/s sono circa 55 GB di testo (50 a 20,7 MB/s). Il disco è di 300 GB, quindi ci stanno.

**Perché non è alto:** la regola per i programmi è meno di 5 GB compressi, cioè circa 14 GB di testo e 10 minuti di `tar`. Per arrivarci bisogna superarla di oltre 3 volte. Ma `RISULTATI.md:88` dice che in quel caso si perdono solo i file più grandi, e qui si perde tutto.

**Correzione:** se il primo `tar` scade, non uscire: passare subito alla scelta `plain`, che tiene al massimo 5 GB non compressi (circa 4 minuti). Aggiungere a `test_machine_archive` un `tar` intero che non finisce mai e uno ridotto veloce.

### 2. BASSO: due voci restano nell'elenco come "non viste" anche se non dicono niente
**Dove:** `lab/rtl-fpga/f2-exchange-prep/tests/stuck.py:76-82`.

L'azzeramento si salta solo se lo stesso nome ha un'altra scrittura. Due registri prendono i loro valori dentro una scrittura più grande, che ha un altro nome:
- `fnx4_raccolta.sv passo[].v`: riga 106 scrive `1'b0`; il valore arriva da `passo[d] <= passo[d-1]`, riga 103;
- `fnxs_send.sv g_first`: riga 398 scrive `1'b0`; il valore arriva da `{g_bell, g_first, g_rest, g_w, g_c} <= …`, riga 404.

**Prova:** fra le 925 assegnazioni sono le sole due voci con tutti i valori zero. In 4 programmi (`dense 0 2`, `many`, `stop`, `code`) nessuna delle due riceve mai un 1. L'elenco dirà `passo[].v: 0` e `g_first: 0`. Sono 2 bit su circa 20.000, dalla parte prudente: non nascondono niente.

**Correzione:** considerare anche i nomi dentro le graffe e il registro intero (`passo` per `passo[].v`); oppure scrivere le due voci fra le eccezioni.

## Pre-Landing Review
2 rilievi: 0 critici, 2 informativi. `gstack-review-precision gate` non serviva: nessun critico.

- [INFORMATIONAL] (9/10) `lab/rtl-fpga/f2-exchange-prep/aws/on_machine.sh:30` - archivio intero troppo lento: non si salva niente
- [INFORMATIONAL] (9/10) `lab/rtl-fpga/f2-exchange-prep/tests/stuck.py:78` - due voci costanti contate come non viste

**Nota sul voto:** gstack segna come critica ogni perdita di dati provata. Qui il rilievo 1 è medio perché serve un programma che viola la regola scritta nelle righe 8-9 dello stesso file.

**Gate edits:** none da correggere. `gstack-gate-diff 3c715969` ha segnalato modifiche in 4 file:
- workflow: tolti `[only held …]` e `[machines N]`, come chiesto dai rilievi; `not_seen.txt` non fa più partire `held`, e il commento lo dice;
- `test_aws.py`: la prova è più severa;
- `not_shown.txt`: 4 nomi aggiunti, con la prova nella corsa GitHub 51730452251;
- `stuck.py`: salta gli azzeramenti; controllati uno per uno.
