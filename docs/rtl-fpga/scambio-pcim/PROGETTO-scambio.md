# Progetto: lo scambio fra FPGA avviato dalle FPGA (PCIM), 23/12/2026

Lavoro: `PIANO-v4.md`, fase 3, passo 3 della tabella D4 (0 €). **La stima è salita da 5 a 7 giorni:** 5 per questo modulo con le sue prove (§6) e 2 per l'innesto, che non è qui; il piano ne dava 5 in tutto. Sì di Mirco: 23/12, 09:08 UTC, "Sì, tutti e tre". Contratto (formato, porte, registri): `SCAMBIO.md`. Codice: `lab/rtl-fpga/scambio-pcim/`.
Qui si fa il **modulo a sé**, provato in Verilator. L'innesto nella CL viene dopo la sintesi di prova (§7). Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO. Le scelte sono "decise da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (lettura):** porte e regole di `fnx4_macchina.sv` r. 39-47, `fnx4_raccolta.sv`, `fnx4_consegna.sv`; ISA v4 §5; `CL.md`; la spec della shell r. 245-304 e `AWS_Shell_ERRATA.md`
  (aws-fpga, commit c0671419). Cercato nel repository (`grep` di PCIM, scambio, campanell, anello in `docs/` e `lab/`): nessun circuito nostro che usa PCIM. Ci sono il generatore di AWS (3a) e i conti (`otto.py`).
- **Un fatto nuovo, che la 3a non aveva scritto:** la shell non regge due letture in volo con lo stesso ID, e ne regge al più 32 (`AWS_Shell_ERRATA.md`, RIPORTATO). Le risposte possono quindi tornare
  in ordine sparso, e il modulo le rimette in ordine. La memoria finta della 3a risponde sempre in ordine: da sola non basta come banco.
- **NON verificato, e Verilator non può dirlo:** la shell vera (ordine delle scritture viste da un'altra FPGA, tempi con 8 FPGA insieme, l'altro socket) e il clock. Latenze e bande sono quelle MISURATE su 1 FPGA
  (`lab/rtl-fpga/fase3a/RISULTATI.md` r. 49-53), messe nella memoria finta: non si rifanno.

## 1. Le scelte
1. **Un anello per coppia e una riga di campanelli per lettore.** Un solo scrittore e un solo lettore per anello: nessuna gara. Una sola lettura da 64 B guarda tutti i mittenti, come contava il piano della 3a (§5).
2. **Sguardi in fila.** Il conto della 3a aspettava uno sguardo prima di fare il prossimo: da 1 a 2 letture di attesa (288-576 cicli). Qui ne parte uno ogni 48 cicli, fino a 8 in
   volo: l'attesa scende a una lettura più 0-48 cicli. Costa 1,3 byte per ciclo su 50 di banda in lettura.
3. **Testata per lotto, con i crediti dentro.** Un credito aspetta al più 64 cicli un messaggio su cui salire; poi parte da solo, appena il canale di scrittura è libero e nell'anello c'è un posto.
4. **Controllo CRC-32C e rilettura.** Costa circa 4-8 mila LUT (STIMATO, si misura con Yosys) e i cicli per leggere il lotto intero prima di darlo alla macchina. In cambio la correttezza dei dati non dipende da un ordine che AWS non garantisce,
   e il contatore delle riletture dirà sulla F2 se l'ordine c'è. *Piano B:* se il CRC tiene basso il clock, più registri nel suo albero (un ciclo in più, niente altro cambia).
5. **Il lotto intero nel modulo prima di scrivere e prima di consegnare.** I lotti sono corti (sul Rocket a 64 core 252-625 parole per coppia, cioè 8-20 righe, MISURATO, `a2-misura/A2-k96-a-a0.txt`), quindi costa pochi cicli.
   In cambio la macchina non può mai far scadere gli 8 µs del bus. Due buffer da 512 righe: circa 16 BRAM36 per FPGA (STIMATO).
6. **Un campanello si ripete** anche se non è cambiato niente, uno ogni 512 cicli. Costa 128 byte ogni 512 cicli (lo 0,4 % della banda in scrittura) e toglie un'ipotesi sull'ordine delle scritture.
7. **L'host usa gli stessi anelli.** Così non serve una seconda strada (BAR4) per ingressi e uscite, e la parte host sta in un solo file di C.

## 2. Come è fatto
```
macchina tx ─┬─(a me stesso)─────────────────────────────► rx macchina
             └► buffer 512 righe + CRC ► messaggio ► AW/W ► memoria host (anello della coppia, poi campanello)
macchina cr ──► crediti in attesa, per partecipante ─┘ (salgono sulla testata, o partono da soli)

memoria host ► AR/R ► sguardi (ID 24-31) ► coda e letto di ogni partecipante
                    ► righe (ID 0-23) ► buffer 512 righe ► controllo (testata, CRC) ─ buono ► rx macchina, crediti
                                                                                    └ no ► rilegge da lì
```
| File | Cosa |
| --- | --- |
| `rtl/fnxs_scambio.sv` | il modulo: registri, contatori, ritorno verso sé stesso, unione delle due uscite |
| `rtl/fnxs_manda.sv` | righe e crediti della macchina → messaggi e campanelli (AW, W, B) |
| `rtl/fnxs_ricevi.sv` | sguardi, letture, riordino, controllo, consegna (AR, R) |
| `rtl/fnxs_crc.svh` | tabella del CRC per una riga da 512 bit, scritta da `rtl/genera_crc.py` e controllata da una prova |
| `host/fnxs_host.h` | la parte host, in C: disposizione degli anelli, manda, ricevi, crediti. La usa il banco, e la userà il programma host |

**Chi manda.** Le righe entrano nel buffer mentre si calcola il CRC. Con `tx_ultima` il lotto va in fila; se una riga era fuori ordine si butta tutto il lotto. Il messaggio parte se nell'anello c'è posto per tutto; la testata prende i crediti che aspettano per quel
partecipante. Si scrive a raffiche spezzate ai 4 KB, poi il campanello. Un solo `AWID`. Se un anello è pieno il lotto in testa aspetta, ma i campanelli per tutti continuano a partire, e anche i crediti, finché chi non ha posto non ne deve ricevere più di 16: allora aspettano tutti, e si sblocca quando lui legge (regole 4 e 5 del contratto).

**Chi riceve.** Un campanello nuovo alza `coda[p]`. Un partecipante alla volta, a giro, si chiede tutto il tratto da dove si era arrivati fino a `coda[p]`, a raffiche da al più 64 righe, ognuna con un ID
suo e il suo posto già riservato nel buffer. Le risposte arrivano in qualunque ordine. Il controllo scorre le righe in ordine appena ci sono, una per ciclo, usando un riassunto di ogni riga (32 bit di CRC e i campi della testata) tenuto in una
memoria piccola, così la porta di lettura del buffer grande resta alla consegna. Se un messaggio non va bene, quel partecipante si rilegge dal messaggio in poi; quello che era già in volo si butta. Per questo basta un bit di generazione per partecipante:
il controllo scorre i posti nell'ordine in cui sono stati riservati, quindi quando un messaggio nuovo fallisce quelli della generazione prima sono già passati tutti.
**Un posto del buffer si libera solo quando la sua risposta è arrivata, anche se è della generazione vecchia:** se no una risposta in ritardo coprirebbe righe nuove già controllate, e la macchina riceverebbe un valore sbagliato senza nessun errore.

## 3. Perché non si blocca e non perde niente
- **Leggere non aspetta mai di scrivere.** Le righe buone vanno alla macchina, che le accetta sempre (il credito della v4 garantisce il posto); i crediti ricevuti pure. Quindi ogni anello prima o poi si svuota.
- **`letto` torna sempre:** viaggia nel campanello, che non ha bisogno di posto in nessun anello e passa davanti ai messaggi. Con il resto di 2^A / 4 non detto, chi manda vede almeno 3/4 di anello libero: 384 righe con A = 9, più del messaggio più lungo (256).
- **I crediti tornano sempre:** il messaggio di soli crediti vuole un posto, che si libera per il punto sopra.
- **Buffer in arrivo:** 512 righe, un messaggio al più 256. I messaggi interi escono, quindi quello a metà trova posto.
- **La corsa dopo:** lo scambio resta acceso fra una corsa e l'altra. Il numero di corsa passa e basta: chi butta i lotti vecchi è la consegna della v4 (ISA v4 §5.2).

## 4. Quanto dura (STIMATO; si misura al §5, prova "durata")
Da quando esce l'ultima riga di un lotto di n righe a quando la prima entra nella macchina che riceve, senza altri lotti in mezzo:
circa 10 (CRC e testata) + n + 3 (scrittura e campanello) + attesa perché si veda (non misurata; fra 0 e 52 cicli, la conferma misurata) + 0-48 (sguardo) + 288 (lettura dei campanelli) + 5 + lettura di n righe + 10. La lettura
è misurata: 288 cicli per 1 riga, 315 per 8, 334 per 16, 344 per 32, 416 per 64 (M1, `corsa-21-12.txt` r. 20-26). Quindi per un lotto da 8 righe **circa 640-740 cicli**, da 20 righe circa 670-770.
Il trasporto che i calendari usano è 890 (leggero) e 1.878 (pesante). Con le 8 FPGA tutte insieme e le quantità vere lo dice la prova.
**Banda:** il buffer da 512 righe tiene al più 8 letture da 4 KB in volo, che la 3a non ha provato (4 → 9,74 GB/s, 16 → 12,60). Con 4 in volo il giro dura 4 × 64 righe / 0,609 righe per ciclo = 420 cicli; con 8 il buffer
permette 512 / 420 = 1,22 righe per ciclo, sopra le 0,79 di 12,60 GB/s: il buffer non è il collo (STIMATO).
*Se servisse meno:* leggere le righe insieme ai campanelli, senza aspettarli, toglie una lettura (288 cicli) e costa banda. Non si fa adesso: sul Rocket a 64 core il periodo non migliora sotto X = 1.700 (`quota-scambio/RISULTATI.md` §3).

## 5. Prove
**Memoria host finta (`banco/`), nuova:** riprende dalla 3a le latenze a scelta e la fotografia dei dati, e aggiunge quello che serve qui: più FPGA e host sulla stessa memoria; risposte in ordine sparso e mescolate fra ID; `ready` a caso su ogni canale; banda di
lettura e scrittura limitata; scritture che si vedono in ritardo, anche **fuori ordine, a metà lotto** (il campanello prima delle righe) **e a pezzi da 8 byte dentro una riga**; errori `SLVERR`. Fa da arbitro delle regole del §5 del contratto: un ID già in volo, più di 32 letture, un confine di 4 KB,
`WSTRB` sbagliato, un `AWADDR` che non è il primo byte scritto, un segnale che cambia mentre `valid` aspetta, `RREADY` o `BREADY` basso, `WVALID` che manca per più di 16 cicli dopo l'indirizzo (la shell ne dà 2.000), una scrittura fuori dalla memoria data o su un posto non ancora letto sono errori della prova.

| Prova | Cosa guarda |
| --- | --- |
| a caso | 1-8 FPGA più l'host, lotti a caso (1-255 righe), crediti, ritardi, sessioni, A 9-15: ogni riga e ogni credito arriva una volta sola, giusto, in ordine per coppia |
| me stesso | tutti e 9 i bit `attivo` a 1, l'host suona una volta e tace: il suo campanello resta, il lotto di fermata verso sé stessa arriva |
| risposte lontane | riletture con letture fra 20 e 2.000 cicli, righe che si vedono fino a 3.000 cicli dopo, lotti da 1-20 righe, almeno 100 corse; e un caso diretto: un messaggio che fallisce, dietro una lettura da 2.000 cicli, righe nuove in 20 cicli, consegna fermata da `rx_pronto` finché arriva la risposta vecchia, almeno 512 righe da leggere dopo il fallimento (il buffer deve fare il giro): nessuna risposta vecchia copre righe nuove (con un guasto apposta che toglie l'attesa) |
| fuori ordine | campanello visto prima delle righe: riletture > 0 e dati giusti; due campanelli dello stesso posto invertiti e poi silenzio: arriva tutto lo stesso |
| `rx_pronto` a caso | la macchina che riceve si ferma per tempi corti a caso: niente perso, `RREADY` sempre alto |
| anello pieno | lettore lento, anello da 512 righe, lotti da 255: nessun blocco, nessun posto riscritto prima di `letto` |
| giro di `pos` | partenza vicino a 2^24 (parametro solo per le prove) |
| errori | ognuno dei 7 bit; `SLVERR`; scritture dei registri da acceso; un lotto con le righe mescolate si butta e quelli dopo arrivano; spegnere in mezzo al traffico: il modulo arriva a `fermo`, e dopo `rst` dei core, caricamento e sessione nuova la corsa dà i valori giusti, senza niente di quella vecchia; dopo un `SLVERR` la stessa strada; host che cade con un ingresso già consegnato e non ancora usato: quello nuovo spegne (dopo `fermo` nessuna scrittura), azzera, dà `rst`, carica, e la corsa dopo dà i valori giusti (macchina v4 vera). Lo stesso con l'AFI ricaricata (registri a 0) e lo stesso file, con un guasto apposta: l'host non azzera |
| CRC | la tabella contro un CRC-32C scritto a parte e contro il valore noto di "123456789" (`0xE3069283`) |
| **macchine v4 vere** | 2-3 `fnx4_macchina` con il loro scambio e l'host C: i programmi a caso di `core-v4` (usati da fuori), uscite, fermata e stato finale uguali al modello C++ |
| durata | latenze e bande MISURATE nella 3a, quantità di Rocket a 64 core e lr10 (`a2-misura`, `lr10-fnxir/risultati`): cicli dall'ultima riga uscita all'ultima entrata, accanto a 890 e 1.878 |
| guasti | una riga dell'RTL rotta alla volta: almeno una prova se ne accorge |

### Dove girano (regola di Mirco del 23/12): nel contenitore di Claude
| Prova | Durata qui, 4 processi (STIMATO) | Si divide? | Su GitHub Actions |
| --- | --- | --- | --- |
| a caso, fuori ordine, me stesso, risposte lontane, `rx_pronto`, anello pieno, giro di `pos`, errori, CRC | 2-4 min: circa 1.000 corse da 50.000 cicli, a 0,1-0,2 M cicli/s per processo (IPOTESI, si misura alla prima prova), più 1-2 min di compilazione | sì, per seme | stessa macchina (4 vCPU, 16 GB, RIPORTATO dalla documentazione di GitHub) più l'installazione degli strumenti, circa 5 min (MISURATO in questo contenitore, non su GitHub): più lento |
| macchine v4 vere | 5-10 min (le 2.009 prove del core v4: 475 s, MISURATO) | sì, per seme | uguale |
| guasti, circa 70 | 15-25 min (i 167 del core v4: 2.528 s, MISURATO) | sì, per guasto | con 4 macchine circa 5 + 5 min: 5-15 min risparmiati, meno di quanto costa scrivere e provare il flusso |
| durata, Yosys | 2-5 min: poche corse da meno di 100.000 cicli, e una sintesi di due moduli senza core | no | uguale |

**Memoria:** meno di 2 GB per processo (STIMATO: 8 moduli piccoli e una memoria finta da pochi MB), su 15. **Il risultato è lo stesso nei due posti:** Verilator fissato a 5.054, semi fissi, e le durate sono in cicli simulati, non in secondi.
Yosys conta celle, anche lui uguale ovunque. **Quando si cambia idea:** se una prova vera supera 1 ora, il conto si rifà; se allora conviene GitHub, un file workflow solo per questa cartella e un caso uguale nei due posti prima di fidarsi.

**Area:** Yosys 0.72 come negli altri lavori (`fase3/aws/stima_yosys.sh`). Non è Vivado: non dice il clock.

## 6. Stima

| Parte | g | Motivo | Piano B |
| --- | --- | --- | --- |
| Contratto e progetto | 0,5 | questi due file | — |
| Chi manda | 0,75 | buffer, CRC, raffiche ai 4 KB, crediti, campanelli | un messaggio alla volta, senza preparare il prossimo |
| Chi riceve | 1,25 | è la parte difficile: riordino, controllo, rilettura | una lettura in volo per partecipante: più lento, molto più semplice |
| Parte host in C e memoria finta | 1 | host e arbitro del bus | host in C++ solo per il banco |
| Prove a caso, dirette, durata, guasti | 0,75 | si riusa lo schema di `prove4.py` e `guasti4.py` | — |
| Macchine v4 vere attaccate | 0,5 | caricatore e modello ci sono già | solo programmi con lo stato fra FPGA, senza host reattivo |
| gstack e revisore | 0,25 | | — |
| **Totale di questo lavoro** | **5** (più 2 di innesto) | 0 €. Se il lavoro finisce molto prima vale la regola di Mirco: il codice si rilegge tutto da capo | |

**Se il PCIM non funziona sulla F2:** resta il piano B di `CONFRONTO-D4.md` §5 (sposta l'host, con la barriera attiva). Il formato dei messaggi e la parte host servono anche lì.

## 7. Che cosa serve per l'innesto nella CL (dopo la sintesi di prova; non in questo lavoro)
Si scrive nei risultati, con i numeri. L'elenco di partenza: gli anelli in un file di pagine grandi e un programma host che appena parte spegne tutte le FPGA (contratto, regola 8); un `rst` del core separato da quello del modulo, con un comando nell'OCL; collegare le porte a `cl_sh_pcim_*`; un posto per i registri nell'OCL (`CL.md` §2, padrone la fase 3); `rx_pronto` = 1; un registro AXI (`axi_register_slice`) verso la shell come fa AWS
in `cl_pcim_mstr.sv`; pagine grandi, indirizzi fisici e bus master nel programma host (già fatti nella 3a, `misura/piattaforma_vera.c`).

## 8. Revisione
Un giro = skill gstack 1.113.3.0 (commit 25e7792) e un revisore esterno (un'altra istanza di Claude, nuova, con solo i file e la domanda; Codex non è installato). Rapporti in `gstack/`. Voti: critici / alti / medi / bassi, solo con la prova.

| Giro | Skill | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | `plan-eng-review`: 0 / 2 / 3 / 2 NON PULITO (`gstack/01`) | interrotto dallo stop del 23/12 prima del rapporto | corretti tutti: indirizzo dei campanelli, lotti interi per la strada B, regola di `rx_pronto`, campanelli ripetuti, spegnimento e `rst` separato, tempi di lettura misurati, CRC. Aggiunto dove girano le prove |
| 2 | `plan-eng-review`: 0 / 0 / 4 / 4 PULITO (`gstack/02`) | 0 / 0 / 3 / 3 PULITO (600 corse su 600 buone nel suo modello; senza ripetere i campanelli 27 bloccate su 300) | corretti tutti (tre erano gli stessi per i due): me stesso, posto liberato solo dopo la risposta, elenco unico per accendere e spegnere, memoria da non liberare, che cosa fare dopo un errore, registri scrivibili da acceso, stima 7 giorni e non 5, prove e motivi delle durate |
| 3 | `plan-eng-review`: 0 / 0 / 1 / 4 PULITO (`gstack/03`) | 0 / 0 / 1 / 2 PULITO (1.500 corse, 2,29 M lotti nel suo modello, 0 blocchi, 0 errori) | corretti tutti. Il medio è lo stesso per i due: un host che riparte dopo una caduta dà sempre `rst` e caricamento. Poi: errori azzerati dall'accensione, errore 6 a tempo, memoria liberata dopo 1 ms, prova "risposte lontane" più dura |
| 4 | `plan-eng-review`: 0 / 0 / 0 / 2 PULITO (`gstack/04`) | 0 / 0 / 1 / 1 PULITO (1.900 corse su 1.900 buone nel suo modello) | corretti tutti. Il medio: chi riparte azzera sempre la memoria, perché la sessione può ripetersi dopo una ricarica dell'AFI. Poi: `coda` solo a fine messaggio, righe viste a pezzi, caso diretto per le risposte lontane |
| 5 | `plan-eng-review`: 0 / 0 / 0 / 2 PULITO (`gstack/05`) | 0 / 0 / 0 / 2 PULITO (900 corse su 900 buone nel suo modello, 3,9 M lotti, 3.147 riaccensioni con `rst`) | corretti i 4 bassi. **Progetto chiuso** |
