# Revisore esterno, giro 4 (24/12/2026)

Revisore nuovo: ha avuto solo i file e la domanda. Non ha letto gli altri rapporti di questa cartella. Tutte le prove sono state fatte su una copia in `/tmp`; l'AWS vero non è mai stato chiamato.

## Verdetto: NON PULITO

| Critici | Alti | Medi | Bassi |
| --- | --- | --- | --- |
| 0 | 1 | 0 | 2 |

Nei comandi AWS e nei freni non ho trovato errori provati.

## Che cosa ho letto
- Tutto `lab/rtl-fpga/f2-exchange-prep/`, tranne `tests/huge_pages*` che ho solo compilato; `PIANO.md`, `RISULTATI.md` (senza i numeri fra `@@`), il workflow.
- L'incarico, il contratto `SCAMBIO.md`, `fnxs_host.h`, una parte di `exchange_platform.c`.
- Del kit di AWS: `encrypt.tcl`, i nomi dei file in `aws_build_dcp_from_cl.py` e `build_level_1_cl.tcl`, la guida dei comandi.

## Che cosa ho eseguito
| Prova | Esito |
| --- | --- |
| `run_tests.py --quick lint platform` | tutto a posto, 13 casi della piattaforma |
| `run_tests.py --quick peers replay` | tutto a posto |
| `test_aws.py launch_and_collect` e `collect_does_not_know` | 2 su 2 |
| Core vero che ignora i crediti, con le finte alla velocità normale | **non visto**: rilievo 1 |
| FPGA giusta con un anello corto e pieno | **fermata per sbaglio**: rilievo 2 |

**Non eseguito:** gli altri 19 test AWS, le prove con un errore a ogni chiamata, `run_faults.py`, le prove lunghe, le pagine grandi vere. La corsa su GitHub citata in `RISULTATI.md` non l'ho controllata.

## Rilievi

### 1. ALTO: con l'uso normale, una FPGA che ignora i crediti passa come giusta
**Dove:** `host/replay.c` r. 169-171 (`held`) e r. 233 (`flushes`); esempio in `README.md` r. 38-40; `RISULTATI.md` §3 (riga "Un core vero, cambiato apposta"), §5 ("rispetta crediti") e §7 ("adesso la ferma"); `PIANO.md` r. 61.

**Che cosa succede:** `held` conta le copie arrivate mentre i crediti sono ancora fermi nella coda della finta. Ma una finta a velocità normale li spedisce nello stesso passo in cui riceve i lotti, quindi il conto riparte quasi sempre da zero. L'errore si vede solo se una finta è rallentata apposta con `slow[]`. Le due prove che lo cercano la rallentano sempre (`tests/replay_tests.py`, `credits`: 100 e 400; `tests/platform_test.c`: 60). `slow` parte da 0, l'esempio del `README.md` non lo tocca, e nessun documento dice che serve.

**Prova:** ho usato il core guasto della prova `credits` (`lib_credito = 1'b1`). Ho aggiunto solo una stampa in `fnx4_passo.sv`, che scatta quando un lotto parte e ne sono già in viaggio Q copie senza credito tornato (`partito_v && viaggio[partito_l] >= q_max`, escluso il credito che arriva in quel colpo di clock). FPGA vera numero 1, programma `dense`, `slow` tutto a 0, 100 giri.

| Seme, FPGA | Cicli fra due passi (al più) | Lotti partiti senza credito, core guasto | Giri dati per giusti, core guasto | Lotti senza credito, core giusto |
| --- | --- | --- | --- | --- |
| 22, 2 | 20 | 1.877 | **100 su 100** | 0 |
| 22, 2 | 200 | 2.440 | **100 su 100** | 0 |
| 3, 3 | 20 | 5.603 | **100 su 100** | 0 |
| 3, 3 | 200 | 5.657 | **100 su 100** | 0 |

Con passi molto più lenti (fino a 1.000 cicli) lo stesso guasto si vede, al giro 0 o al giro 2. Quindi che si veda o no dipende dalla velocità del programma, e su una FPGA vera non si sa prima.

**Perché conta:** con FPGA vere, più lente a ridare i crediti, lo stesso core potrebbe scrivere sopra lotti non ancora usati (questo è un ragionamento, non una prova). È uno degli errori che questa prova promette di trovare. È l'alto del giro 3, corretto solo in parte.

**Correzione proposta:**
- `replay_many` trattiene da sola i crediti, senza che chi la usa debba saperlo: per esempio a ogni giro un partecipante diverso (host compreso) li tiene fermi per un tempo misurato con `now_us`, più lungo di un andata e ritorno, e in altri giri nessuno;
- una prova che chiama `replay_many` come nel `README.md`, senza toccare `slow`, e pretende che il core guasto sia visto e quello giusto no;
- nei documenti: scrivere che cosa si vede e in quali giri.

### 2. BASSO: una FPGA giusta può essere fermata, se l'anello è corto e pieno
**Dove:** `host/replay.c` r. 233 (`if (!owes(r, p)) r->flushes[p]++`) insieme al controllo di r. 169-171.

**Che cosa succede:** se l'anello è pieno, i crediti partono solo in parte. `held` riparte da zero soltanto quando sono partiti **tutti**, quindi conta come senza credito anche copie il cui credito è già arrivato.

**Prova:** in `platform_test.c`, 2 FPGA, la vera è la 0, `a = 9` (512 righe), Q = 2. 40 lotti da una riga dalla vera alla finta, 2 lotti da 255 righe dalla finta alla vera: due messaggi riempiono l'anello e portano 32 crediti su 40. La FPGA simulata rispetta i crediti (contati: 0 copie di troppo), ma `replay` la ferma: "round 0 (run 1), replay: lot 0 for FPGA 1, Vcycle 2: 3 copies without a credit, 2 allowed". Con lotti da 200 righe: 5 giri giusti su 5.

**Perché è basso:** serve un anello più corto di quello normale (2.048 righe). Il core v4 di oggi non ci arriva: raccoglie al più 4.096 parole in uscita (`NRAC`), cioè 128 righe. Può succedere con un altro core o con un'altra registrazione.

**Correzione proposta:** contare i crediti partiti lotto per lotto, invece di aspettare che la coda sia vuota. Oppure rifiutare in `replay_open` una registrazione che può riempire l'anello.

### 3. BASSO: numero superato in `RISULTATI.md`
**Dove:** `RISULTATI.md` r. 54: "12 casi su 12".
**Prova:** `run_tests.py --quick platform` stampa "13 cases"; in `platform_test.c` i `CASE(...)` sono 13.
**Correzione proposta:** scrivere 13 su 13.

## Le altre domande
- **Comandi AWS:** leggendoli non ho trovato un modo provato per lasciare qualcosa acceso senza dirlo, spendere senza `FNX_SPENDO=si`, fermare una corsa sana, perdere un risultato pagato o toccare cose di altri. È una lettura, più i 2 test eseguiti: non una prova completa.
- **Differenze fra AWS finto e vero:** nessuna provata. Restano da vedere sull'AWS vero le cose che `RISULTATI.md` già dichiara.
- **FPGA finte e contratto:** nelle prove rapide si comportano come il modulo vero, registri compresi.
- **Le prove provano quello che dicono?** Sì in quelle che ho eseguito, tranne la prova dei crediti: rallenta una finta e non lo dice nei documenti (rilievo 1).
