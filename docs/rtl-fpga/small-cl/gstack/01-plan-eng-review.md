# gstack `plan-eng-review` sul piano del circuito piccolo (25/12/2026)

Oggetto: `docs/rtl-fpga/small-cl/PIANO.md`. Incarico: `CONTROLLO-25-12-orologio.md`, paragrafo 1 e testo 1. Il piano non è stato cambiato: qui ci sono i rilievi e la correzione da fare.

**Esito: NON PULITO. 0 critici, 3 alti, 6 medi, 3 bassi.** La strada è giusta e non serve un altro disegno. I tre alti riguardano i soldi e il valore del risultato: due lascerebbero fare un'immagine da un circuito che può sbagliare, uno può fermare le 20 ore per un falso allarme.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** il piano contro il codice di oggi, il programma host a cf7e81b5 e il kit AWS a c0671419. Eseguiti qui: `make_clock.py --mhz 210` (riesce: moltiplica 10,5, divide 5, 2100 nel registro), i conti dei costi, la compilazione della piattaforma mista con i file in una cartella sola, la forma vista dai programmi dopo aver cambiato `CONF`.
- **NON verificato:** niente su AWS, Vivado o FPGA vera; le pagine AMD e AWS citate dal piano non le ho riaperte; le prove lunghe non sono state rilanciate.
- **Passi della skill:** saltati telemetria, aggiornamenti, rete e domande. Il revisore esterno gira a parte. Registro di gstack, piano delle prove e lista JSONL **non salvati**: potevo scrivere solo questo file.

## Alti
**A1. `FNX_FORZA=si` toglie anche il controllo dei tempi.** [CRITICAL] (9/10) PIANO r. 15 e 20.
- Prova: `f2-exchange-prep/aws/make_afi.sh` r. 37: `if [ "$timing" != met ] || [ "$encrypted" != yes ]`, e una sola `FNX_FORZA` passa tutti e due. La strada (a) la usa sempre. Quindi un circuito con i tempi violati diventa un'immagine con un solo avviso. Il piano aggiunge un blocco solo per `constraints=unproved`.
- Correzione: nella copia, un permesso apposta per il chiaro (`FNX_CHIARO=si`). Tempi violati: rifiuto sempre, senza nessun modo di forzare. Guasto nuovo nella prova 6: chiaro + tempi violati + `FNX_FORZA=si` = rifiutato.

**A2. La prova dei vincoli scelta dal piano guarda il circuito prima del piazzamento, non quello finito.** [CRITICAL] (9/10) PIANO r. 20.
- Prova: `kit_clock.py` mette `fnxk_check_or_stop` in due punti soli, "after the synthesis" e "before the placement". Se i limiti sono **rispettati** lo dice solo `fnxk_late`, che `rapporti.tcl` r. 181-183 chiama dopo la build, sul circuito finito. `check_crossings.tcl` r. 7-8 dice che nessun altro rapporto lo dice per lo scarto fra i bit: il `timing=met` del kit non basta. `regola.py` r. 16 dice che con il passaggio "lento" il circuito non si può usare.
- In più la riga vera è `FNXK CROSSING OK (...)`, maiuscola. Il piano cerca `FNXK CROSSING ok`: con `grep` trova 0 righe, e ogni file risulterebbe non provato.
- Correzione: `constraints=proved` vuole tre cose: le due righe `OK` (dopo la sintesi, prima del piazzamento) e il passaggio `ok` sul circuito finito. Il pacchetto si salva subito; il suo `.info` si scrive **dopo** i rapporti. Se i rapporti non finiscono il `.info` dice `unproved`. Guasti: passaggio lento, rapporti interrotti, una sola riga `OK`.

**A3. La rotazione fino alla fine ripete per ore le prove che un computer fermo 1 ms fa fallire, e il piano non dice che cosa fare quando un giro fallisce.** [CRITICAL] (8/10) PIANO r. 36.
- Prova: `replay.c` fa i 24 giri di prova a ogni chiamata di `replay_many` (`round < REPLAY_TRIALS`, contato da 0). In 12 di quei giri una finta manda un messaggio sbagliato e lo corregge dopo 1 ms. `replay.h` r. 13: "Only at the beginning: a host that sleeps 1 ms in that moment gives error 6". `f2-exchange-prep/PIANO.md` r. 61: "Dopo, mai [...] a corsa avanzata costerebbe tutto". Al primo errore `replay_many` si ferma, e un `payload.sh run` che esce con un errore fa chiudere tutto (`on_machine.sh`, ultima riga).
- Correzione: scrivere in D tre regole.
  1. Dopo il giro largo, poche chiamate lunghe, non molte corte. Progresso e stop passano dalle funzioni della scheda (`load`, `now_us`), senza spezzare `replay_many`.
  2. Un fallimento si salva (registrazione, posto, giro, errore, registro 4, 0x34, 0x08), si spegne, si azzerano i core, si riaccende e si va avanti con le altre. L'esito finale resta "fallito".
  3. Se nel registro 4 c'è **solo** il bit 6 e il programma ha misurato una sua pausa oltre 1 ms, è "disturbo del computer": si conta e si ripete, al massimo 3 volte. Ogni altro errore è un fallimento.
- Prove nuove: programma fermato apposta 5 ms in quel momento; un errore vero in mezzo che non ferma le altre registrazioni e non sparisce dall'esito.

## Medi
**M1. "Rilegge tutto" non si può fare: le tabelle dei lotti sono di sola scrittura.** (10/10) PIANO r. 35.
- Prova: `fnx4_macchina.sv` r. 20-21: zone 1-5 "solo scrittura, tranne 5 che in lettura dà le copie in viaggio". `carica4.py` r. 313-330 scrive proprio lì agenda, raccolta, consegna, arrivi e partenze.
- Correzione: si rileggono core e registri della macchina. Per le zone 1-5 si dice che c'è solo il conto (0x0C) e poi la corsa. Nel file `.fnxw` ogni parola ha il segno "si rilegge / non si rilegge". Il guasto "indirizzo sbagliato" si prova anche dentro una tabella, e lo deve fermare la ripetizione.

**M2. La forma per variabile d'ambiente non arriva ai figli.** (10/10) PIANO r. 33.
- Prova: `moved.py` r. 95 e `circuit_faults.py` (`child`) rilanciano sé stessi, non un nostro programma, e chiamano `rr.Recorded(d, kind, seed, n, VCYCLES)` senza forma. Provato: anche cambiando `CONF` come fa `one_shape.py`, `programs.OURS` resta a 2 × 2 L 4 per dodici programmi, a 3 × 2 per `long`, a 2 × 3 per `pauses`. Inoltre `moved.py --write` scrive in `f2-exchange-prep/tests/not_moved.txt`, cartella vietata.
- Correzione: un solo ingresso nostro (`shaped.py`) che mette la forma di serie in `Recorded`, sostituisce i programmi, fa rilanciare sé stesso ai figli e sposta in `small-cl/` gli elenchi `not_moved` e `not_shown`. La prova conta le righe di forma: una per ogni figlio.

**M3. `aws.c` da solo non ha le protezioni del programma host.** (9/10) PIANO r. 35.
- Prova: in cf7e81b5 `aws.c` chiama solo l'SDK. Stanno in `cl.c`, come funzioni private: lettura tutta a 1 controllata due volte (`peek`), registro scritto e riletto (`write_and_look`), indirizzi degli anelli riletti prima di accendere (`write_exchange`: "the FPGA would write anywhere in the memory of the host"), attesa massima delle parole, errori 0x08. Il piano non le nomina.
- Correzione: elencarle in C come obbligatorie, più l'ordine di partenza: 0x34 pronto, `mx_open`, 0x30 a 1 e a 0, 0x08 azzerato, 1 ms, accensione, carico. Guasti: lettura tutta a 1, indirizzo di un anello perso, 0x08 acceso.

**M4. Sulla macchina i file scaricati non si compilano così, e l'SDK di AWS non è nel piano.** (10/10) PIANO r. 36.
- Prova: `on_machine.sh` salva ogni file in una cartella sola (`$D/files/$(basename "$f")`). Compilato qui in quel modo: `mixed_platform.h:14: fatal error: ../../exchange-shell/host/exchange_platform.h: No such file or directory`. Servono anche `fpga_mgmt.h` e la libreria, che la corsa 3a prende dal kit (`fase3a/aws/sulla_macchina.sh` r. 61-63).
- Correzione: un archivio dei sorgenti con le cartelle vere, fatto da un programma e con impronta; in `prepare` il kit a c0671419, con un tempo massimo dentro i 45 minuti. La prova 5 parte da una cartella vuota e dagli stessi file che scarica `on_machine.sh`.

**M5. La strada (a2) non sta nei tempi, e i programmi di oggi la dichiarano "in chiaro".** (9/10) PIANO r. 16.
- Prova: `tetto.sh` dà 5 + 30 + 2 + 960 + 60 = 1.057 minuti su un tetto di 1.100: ne restano 43, meno dei 45 di (a2), e i salvataggi possono prenderne altri 15 ciascuno. `save_dcp.sh` decide `encrypted` dai **sorgenti**, che in (a2) sono in chiaro. Il manifesto porta l'impronta del file vecchio (`dcp_hash`), quindi va rifatto. Con due pacchetti `make_afi.sh` si ferma e chiede `FNX_DCP`.
- Correzione: (a2) è l'ultimo passo, dopo i rapporti e il `.info` di (a). Solo con l'opzione il tetto sale a 1.160 minuti (massimo 18,34 € invece di 17,40 €, STIMATI). Pacchetto suo, manifesto rifatto, campo `encrypted=checkpoint`. Il comando dato a Mirco contiene già `FNX_DCP`.

**M6. La copia di `make_afi.sh` manda a quella originale, che il blocco nuovo non ce l'ha.** (10/10) PIANO r. 20.
- Prova: `common.sh` r. 6 e 9: `RAW` punta a `f2-exchange-prep/aws` e `again` stampa quel comando. Lo stampano la riga "Rilancia più tardi, sempre questo" di `make_afi.sh` e `storage.sh delete` ("Per farne un'immagine"). L'originale non legge `constraints`.
- Correzione: la copia usa un indirizzo suo per i comandi da rilanciare. Un pacchetto non provato va in una cartella `dcp/unproved/` **senza** `.info`: così anche l'originale si ferma ("non ha il suo file .info"). Prova: l'originale, con `FNX_FORZA=si`, rifiuta quel pacchetto.

## Bassi
- **B1. Conto sbagliato e tetto poco chiaro** (10/10), r. 16 e 48. 45 minuti di m7i.4xlarge fanno 0,70 €, non 0,60 (`costo.py`, stessi prezzi). I 68 € valgono solo per le ore di FPGA (`cost.py`: "Not counted: [...] the synthesis"). Correzione: due tetti scritti, 68 € per la corsa (oggi 50,84) e 20 € per la sintesi.
- **B2. Mancano due richieste dell'incarico** (10/10), r. 39-50. Nella prova 4 non c'è il conto in due modi di quante ripetizioni stanno in 20 ore; nell'ordine non c'è la prova 9 (di nuovo 3, 6, 7 dopo l'innesto) né l'attesa del programma host **chiuso**. Correzione: aggiungerli. Per E, scrivere anche il numero dei file attesi: `fai_aws.py` lo calcola (`N`) e una prova lo confronta con 31. Senza opzione resta 31.
- **B3. L'ordine di `prepare` non è quello già provato** (9/10), r. 36. `prepare_machine.sh` dice di riservare le pagine grandi "right after boot", e la corsa 3a carica l'immagine **prima** del driver (r. 112-114). Correzione: pagine grandi, kit, compilazione, AFI, driver 0xF010, controllo di `/dev/xdma*`, corsa breve. E `run` si ferma da solo prima dei 1.200 minuti: se no l'esito è "tempo massimo" e non "ok".

## Le sezioni della skill
- **Ampiezza:** più di 8 file, quindi scatta il controllo di complessità. Cinque pezzi e una forma sola restano: togliere un pezzo lascia Q2 senza partenza. **Struttura originale accettata, deciso da Claude, da rivedere.** (a2) resta, con M5: **deciso da Claude, da rivedere**.
- **Architettura:** A1, A2, A3, M5, M6. Secondo disegno guardato: usare `cl.c` intero al posto di `board.c`. Scartato: `fnx_cl_open` apre solo FPGA vere e la sua struttura è privata.
- **Qualità:** M2, M3, B1. **Prestazioni:** nessun problema provato; le chiamate da 8 KB sono quelle del contratto.
- **Esiste già e si riusa:** l'SDK finto e la CL intera di `host-v4/machines/cl.cpp` (un orologio solo), i due orologi di `clock_cores.py`, l'S3 finto, `prova_design.py`, `one_shape.py`.

Percorsi e prove (LACUNA = da aggiungere):
```
sintesi ─ controlli ─ salva ─ rapporti ─ .info ─ make_afi ─ AFI ─ prepare ─ run ─ stop ─ risultati
          previsto   previsto LACUNA A2  LACUNA  LACUNA     prev.  LACUNA   LACUNA prev.  previsto
                                                 A1, M6            M4, B3   A3, M1, M3
figli di moved/circuit_faults: LACUNA M2          (a2): LACUNA M5
```
Lacune: 9. **Guasti silenziosi senza prova: 2** (A1 e A2: immagine fatta, valori sbagliati, nessun errore).

- **Cosa resta fuori:** traffico fra due schede vere, prestazioni, strada (b), 324 core. Va bene così.
- **In parallelo:** E (sintesi) non dipende da B e C. A viene prima di tutti; B, poi C, poi D sono in fila.
- **Verifica dei fatti del piano:** giusti 0xF010, `encrypt.tcl` r. 36, nessun `write_checkpoint -encrypt` nel kit, la chiave che non nomina il permesso, 210 MHz. Sbagliati: la riga `ok`, 0,60 €, "rilegge tutto", la variabile d'ambiente ai figli.

```
REALITY: premise-table finding unverified=2 (accettazione di AWS, write_checkpoint -encrypt) e 4 fatti sbagliati docs/rtl-fpga/small-cl/PIANO.md:20
REALITY: already-done pass nessuna cartella small-cl prima di questa docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-orologio.md:14
REALITY: surface-check finding FNX_FORZA copre due controlli lab/rtl-fpga/f2-exchange-prep/aws/make_afi.sh:37
REALITY: binding-decisions pass strada (a) prima di (b), come nell'incarico docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-orologio.md:61
REALITY: numbers finding 0,60 invece di 0,70 euro docs/rtl-fpga/small-cl/PIANO.md:16
REALITY: deferred-asks finding due richieste dell'incarico mancanti (B2) docs/rtl-fpga/small-cl/PIANO.md:39
REALITY: pr-count pass un ramo solo, un innesto docs/rtl-fpga/small-cl/PIANO.md:55
```

## Lavori da fare
- [ ] T1 (P1) cancello dell'immagine: A1, A2, M6, con i guasti. T2 (P1) regole della corsa lunga: A3.
- [ ] T3 (P2) caricatore: M1, M3. T4 (P2) forma ai figli: M2. T5 (P2) archivio dei sorgenti e SDK: M4. T6 (P2) tempi di (a2): M5.
- [ ] T7 (P3) conti, prove mancanti, ordine di `prepare`: B1, B2, B3.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN (non salvato nel registro) | 12 issues, 2 critical gaps |
| Outside Review | istanza separata, lanciata da chi ha chiesto | Independent 2nd opinion | 0 | non eseguito qui | nessuno |

- **VERDICT:** ENG NOT CLEARED. Si correggono A1, A2 e A3 nel piano prima del codice, poi lo rilegge un revisore nuovo.

**UNRESOLVED DECISIONS:**
- Le due scelte "deciso da Claude, da rivedere": cinque pezzi come sono, e (a2) tenuta con il tetto a 1.160 minuti
