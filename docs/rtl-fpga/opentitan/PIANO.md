# OpenTitan come misura contro VCS: come si fa e quando

Richiesta di Mirco, 24/12/2026, 18:51: "Quindi possiamo usare questo chip che hai menzionato per misurare contro di noi!"

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, fatto qui il 24/12:** il chip intero nella stessa versione delle prove pubblicate (commit `9f20940d`) si scarica e Verilator 5.054 lo legge tutto (`lab/rtl-fpga/opentitan/prepare.sh`, rifatto due volte); il nostro traduttore lo carica e non accetta una sola istruzione; la traduzione intera qui si ferma per memoria (§2); quali test pubblicati sono programmi semplici, letto nei file di OpenTitan.
- **Verificato dopo, O1a, 24/12 sera:** i due programmi girano interi in Verilator con PASS (`RISULTATI-O1a.md`).
- **NON verificato:** la nostra velocità su questo chip, di cui non c'è nemmeno una stima (§6); quante FPGA servono davvero; quanto pesa il banco UVM di OpenTitan.
- **Letto solo con lo strumento che riassume le pagine:** le ore di VCS.

## 1. In breve
**Sì, si può usare, ma dice quanto siamo veloci in ordine di grandezza. Non prova il 5×.** Le ore pubblicate comprendono il banco UVM e la copertura, su una macchina non dichiarata. Il 5× lo prova solo chi ha la licenza (`../obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md`).

Quello che ci dà, gratis e prima di andare da un cliente:
- un chip vero, intero, con le ore di VCS già scritte;
- un confronto con Verilator misurato da noi sullo stesso chip;
- un segnale presto: sui due programmi scelti (404 e 425 cicli al secondo in VCS) il 5× chiede un motore da almeno 3,5 kHz, scambio con il computer compreso, se il banco pesa il 20% e con i pacchetti (STIMATO). Se la stima di O3 sta sotto 2,1 kHz, il 5× su questi due programmi non c'è, qualunque sia il peso del banco. Fra 2,1 e 3,5 kHz dipende dal peso del banco, che non conosciamo. Sopra non è provato. **Vale solo contro VCS:** Verilator gratis va già più forte di 3,5 kHz, e fa circa 24,6 kHz sul server più nuovo che abbiamo provato, con 4 thread su 2 core (`RISULTATI-O1a.md`). O3 si legge contro tutti e due, con le soglie del §6.

## 2. Che cosa manca al traduttore
Il traduttore nuovo (`lab/rtl-fpga/traduttore-radice/front`, usato senza cambiarlo) carica il chip in 25-30 secondi e 4,6 GB, poi si ferma. Provando ogni processo da solo (`lab/rtl-fpga/opentitan/survey.py`):

| | |
| --- | --- |
| Processi provati | 387.773: 4.819 iniziali, 14.045 su un fronte, 368.909 combinatori |
| Forme che il traduttore non accetta | **una sola**, `$value$plusargs`, 23 volte: legge un'opzione della riga di comando per stampare i nomi delle memorie. Non è circuito: si può togliere o farla valere 0 |
| Bit scritti su un fronte, memorie comprese | 12,9 milioni, quasi tutti memorie |
| Condizioni diverse che fanno partire un processo | 24.457 |

(`lab/rtl-fpga/opentitan/survey.txt`, MISURATO.) **È meglio di quanto ci si aspettava, ma non vuol dire che il chip si traduce:** qui ogni processo è provato da solo, senza i clock fatti dentro, l'ordine e i cicli di logica fra processi.

**Traduzione intera, con quell'istruzione neutralizzata** (`full.py`): i segnali da fuori che fanno partire qualcosa sono 5 (clock principale, clock e selezione della porta SPI, reset, ricezione UART) e si trovano in 3 minuti, con 6,8 GB. Poi si ferma: il file con l'ordine dei processi (2,6 GB) non si apre entro 13 GiB di memoria (`MemoryError`, MISURATO). Quanta ne serve, e se dopo il chip si traduce, non si sa ancora.

**Manca anche il modo di caricare il programma.** Il file preparato da `prepare.sh` è il chip senza banco: ROM, flash e OTP partono vuote, e il segnale di PASS sta nel banco di Verilator (`chip_sim_tb.sv`), che non traduciamo. Per O2 servono le memorie riempite da file, riaperte con il sì di Mirco del 24/12, partite lo stesso giorno e non ancora finite, e un modo di leggere l'esito dal chip.

Poi viene il confronto con Verilator, non ancora provato.

## 3. Più clock (U6)
Per la prova si usa la versione del chip che OpenTitan fa per Verilator, `chip_earlgrey_verilator`: **da fuori entra un clock principale solo** (più quello della porta SPI). Tutti gli altri nascono dentro, da divisori e porte che lo spengono. Il chip delle prove con VCS (`chip_earlgrey_asic`) ne ha invece quattro, fatti dentro da oscillatori simulati (100, 96 e 48 MHz e uno lento): quel modello non è un circuito e il nostro motore non lo può tradurre.
- N5 oggi accetta solo clock che arrivano da fuori (`../n5-clock/PROGETTO-n5.md`). Il traduttore nuovo tratta anche clock fatti dentro, ma su questo chip non è provato.
- **Conseguenza per il confronto:** i due chip non sono identici. Nel nostro i clock di ingressi/uscite e USB partono da quello principale (molte periferiche a un quarto), in quello di VCS da 96 e 48 MHz. Si confrontano i cicli del clock principale e lo stesso programma, e lo si scrive accanto.

## 4. Quante FPGA
**Non lo sappiamo ancora.** Il conto delle porte con Yosys non è finito in 23 minuti, e l'abbiamo fermato. Il numero che serve davvero sono le operazioni del nostro motore (lr10 ne ha 2,45 milioni su 8 FPGA), e si ha solo quando il chip si traduce: è il passo O3.
Le memorie contano: 1 MiB di flash e 128 KiB di memoria principale sono più di quello che sta in un core del motore (64 KiB): vanno divise fra più core, e oggi il compilatore si ferma con un messaggio (`legalizza.py`, più di 32.768 parole da 16 bit). Con i bit di controllo la flash sono 131.072 parole da 76 bit, cioè 655.360 parole nostre: **almeno 20 core solo per lei**, e altri 3 per la memoria principale (39 bit per parola). È un lavoro della tabella di marcia dal 24/12, stimato in 3 giorni.

## 5. Quali programmi girano senza VCS
- Nella cartella principale dei test (`sw/device/tests/BUILD`) 178 programmi su 221 dichiarano anche Verilator, senza UVM.
- **12 dei 26 test lunghi letti usano la sequenza UVM di base** (`chip_sw_base_vseq`): carica un programma e aspetta la fine. Sono quelli da rifare. VCS ci fa 276-425 cicli al secondo.
- Si parte da **due**: `chip_sw_csrng_edn_concurrency` (2,46 ore in VCS) e `chip_sw_otp_ctrl_dai_lock` (1,95 ore). OpenTitan scrive che in Verilator durano più di 60 e più di 40 minuti. Si fa una corsa intera per programma, fino a PASS; per confrontare i thread bastano gli stessi primi 500.000 cicli. Poi gli avvii dalla ROM, che usano immagini preparate per ogni stato del chip.
- Non si rifanno senza VCS quelli dove il banco comanda le porte (UART, USB, passaggi di stato) e quelli sui registri (`chip_csr_*`).
- I programmi si compilano per l'ambiente di VCS con un clock dichiarato di 100 MHz e per Verilator con 500 kHz: le attese cambiano. Si confrontano quindi i cicli al secondo, non la durata del programma.

## 6. Quanto vale il confronto
| Possiamo dire | Non possiamo dire |
| --- | --- |
| "Su OpenTitan il nostro motore fa X cicli al secondo; le prove pubblicate con VCS, con banco e copertura, ne fanno 276-425" | "siamo X volte VCS" |
| quante volte il miglior Verilator, sullo stesso chip e programma, misurato da noi | che il 5× è provato |

Per avvicinarsi di più: far pesare anche da noi la copertura, e togliere il banco stimato (al 20% un quinto delle ore, al 50% la metà).

### Quanto dobbiamo essere veloci su OpenTitan, contro Verilator
**Il 5,5× non è la soglia di questo chip.** È la condizione di lancio decisa da Mirco per il motore da solo, sul chip grande (lr10) e su 8 FPGA: non cambia e si prova lì. Per la taglia di OpenTitan vale la regola di `../obiettivo-uvm/COSTO-CLIENTE.md` §2 (decisa da Claude, da rivedere), e la soglia dipende da quante FPGA servono, che non sappiamo ancora (O1b). STIMATO, banco compreso, con `lab/rtl-fpga/opentitan/threshold.py`, rifatto con `threshold.sh`:

| FPGA che servono | Soglia, test da 4 ore; da 8 ore | In kHz, server più nuovo (24,6) | In kHz, server più vecchio (10,7) | Cicli del motore per ciclo del chip, al massimo, test da 4 ore, banco al 20% con i pacchetti (senza scambio; con 2,5 µs di scambio con il computer; server più nuovo, 229,9 MHz misurati con 64 core) |
| --- | --- | --- | --- | --- |
| 1 | **2,1×**; 1,8× | 51; 45 | 22; 20 | 4.237; 3.663 |
| 2 | 2,4×; 2,1× | 58; 52 | 25; 23 | 3.601; 3.026 |
| 4 | 3,0×; 2,7× | 74; 66 | 32; 29 | 2.727; 2.152 |
| 8 | **4,3×**; 4,0× | 105; 98 | 45; 43 | 1.751; 1.176 |

- **La soglia e i kHz sono del test intero, banco compreso; il Verilator misurato qui non ha il banco UVM. Al motore da solo serve di più:** con un banco al 20% e i pacchetti 2,2-2,6× con una FPGA e 5,3-7,9× con otto; con un banco al 50% 2,8-3,4× con una, e da 22,6× in su con otto, cioè non ci si arriva (STIMATO).
- 1 e 8 FPGA sono le righe "medio" e "grande" di `COSTO-CLIENTE.md`; 2 e 4 sono lo stesso conto con i prezzi in proporzione; una macchina AWS con 4 FPGA nel listino che abbiamo non c'è: pagandone 8 vale la riga 8. Per confronto, 5,5× sarebbe 135 kHz.
- Il conto fa pagare a Verilator una macchina da 32 core, ma qui è misurato su 2. Con una macchina da 2 core le soglie salgono: 2,3× con una FPGA e 4,7× con otto, test da 4 ore. Con più thread Verilator potrebbe andare più forte: non misurato.
- **Vale per test lunghi.** I due programmi provati durano 14 e 3 minuti con il miglior Verilator, meno della nostra compilazione (42 minuti, MISURATI su lr10; su OpenTitan non si sa). Su quelli, ricompilando a ogni corsa, perdiamo a qualunque velocità. Un test da 4 ore sul server più nuovo sono circa 355 milioni di cicli.

**Quanto farebbe il nostro motore su OpenTitan: una stima non c'è, nemmeno larga.** Cercato in tutto `docs/` e `lab/`: ci sono solo stime su altri chip. Manca il numero di operazioni, che esce da O1b. Le stime vicine non si possono riportare qui, perché dipendono da quanto lavoro del chip va in fila: il Rocket a 6 core, in una FPGA, chiede 3.889 cicli del motore per ciclo del chip (1.851 con la corsia, che non c'è ancora), e lr10 su 8 FPGA 2.862 più lo scambio. Dicono solo che con una FPGA i numeri sono dello stesso ordine, mentre con otto quelli di lr10 oggi non basterebbero: il risultato può cadere sopra o sotto.

## 7. Dove entra nella tabella di marcia
| Passo | Quando | Costo | Prova che lo chiude |
| --- | --- | --- | --- |
| **O1a. Verilator:** i due programmi compilati e fatti girare, velocità misurata | **FATTO il 24/12** (`RISULTATI-O1a.md`) | 0 € | i due programmi finiscono con "PASS", con cicli e tempo scritti |
| **O1b. Traduzione intera** fino in fondo, o fino a un motivo di arresto che non sia la memoria | dopo O1a, quando il thread del traduttore legge l'albero con meno memoria (oggi oltre 13 GiB) | 0 € | numero di operazioni, oppure l'elenco dei motivi con un circuito piccolo per ognuno |
| **O2. Traduttore:** le forme che mancano, le memorie riempite da file, quelle grandi divise fra più core e la lettura dell'esito | dopo che il traduttore è pulito (tappa 1) e con due lavori della tabella di marcia: memorie da file (in copia fatte dal 25/12; per cominciare bastano le copie) e memorie più grandi di 64 KiB (in copia 28/12, o 31/12; nei file veri 09/01, o 19/01, STIMATO). In più il traduttore deve leggere l'albero con meno memoria. Ogni pezzo lo fa il suo thread, non questo | 0 € | stesso chip, stesse immagini di ROM, flash e OTP: uguale a Verilator sui due programmi, fino a PASS |
| **O3. Sulla carta:** cicli del motore, FPGA che servono, memorie | dopo O2 e dopo la tappa 3 (per il solo numero di operazioni basta O1b) | 0 € | una stima dei nostri cicli al secondo, con l'intervallo, contro la soglia del §6 per il numero di FPGA che servono |
| **O4. Sulle FPGA** | dopo O3, con i clock fatti dentro il chip e le memorie grandi già provati sul modello; poi dopo la tappa 5 se sta in una FPGA, dopo la tappa 6 se ne servono di più | ore di F2, **da stimare in O3, con un sì di Mirco** | stesso risultato di Verilator e velocità misurata |

Non sposta le date delle tappe: da O1a a O3 corrono accanto. O4 non è una condizione per il lancio.
**Attenzione alla tappa 7b:** un chip usato per correggere il traduttore non può stare nell'esame sui 60 mai visti. OpenTitan passa quindi fra i 150 di preparazione, e occupa uno degli 8 posti dei grandi di lavoro. Il conto non cambia: 31 nomi per 28 posti; tolto OpenTitan, 30 nomi per gli altri 27.

## 8. Il testo con cui è partita O1a (fatta il 24/12, `RISULTATI-O1a.md`)
In un thread suo, senza toccare i file di nessuno: scrive solo in `lab/rtl-fpga/opentitan/` e `docs/rtl-fpga/opentitan/`, più un file nuovo in `.github/workflows/` se serve.
Testo per il thread:

> Fai O1a di `docs/rtl-fpga/opentitan/PIANO.md` (ramo `claude/agenti`). `lab/rtl-fpga/opentitan/prepare.sh` scarica il commit giusto di OpenTitan. 1) Compila `csrng_edn_concurrency_test` e `otp_ctrl_mem_access_test` per l'ambiente Verilator con gli strumenti di OpenTitan; se qui la rete non lascia scaricarli, o la memoria non basta, usa una macchina gratis di GitHub Actions (regola 4 del progetto) con un solo file nuovo, `.github/workflows/opentitan.yml`, che parte con un push su `claude/agenti` quando cambia `lab/rtl-fpga/opentitan/run.txt`. 2) Per farli girare non usare `all.sv`: è fatto con `SYNTHESIS`, senza caricamento delle memorie e senza esito. Costruisci con Verilator 5.054 il banco di OpenTitan `lowrisc:dv:chip_verilator_sim`, target `sim` (`chip_sim_tb`). OpenTitan usa Verilator 4.210. Per la 5.054, nella copia scaricata di `hw/top_earlgrey/dv/verilator/chip_sim.core`, cambia `-std=c++11` in `-std=c++17` e aggiungi `--no-timing` (lo fa anche la versione più nuova di OpenTitan). Se escono altri errori correggili nella copia e scrivili. Solo se non basta misura con la 4.210, e scrivi che non è il miglior Verilator. Carica ROM, OTP e flash e arriva a "PASS", prima con le opzioni di OpenTitan, poi senza traccia e senza RVFI e con `-O3`, con 1, 2 e 4 thread. Una corsa intera per programma; per confrontare i thread bastano gli stessi primi 500.000 cicli. Il numero che conta è il più veloce. Scrivi macchina, opzioni, cicli, secondi e cicli al secondo, e le differenze dal chip di `all.sv`; misura solo quando sulla macchina non gira altro. 3) Non rilanciare `full.py` su questa macchina: la memoria non basta (O1b). Non modificare `lab/rtl-fpga/traduttore-radice/`, `converti.py`, `n5-clock/` e `g1-g2/`. I file di OpenTitan non entrano nel repository. Costo 0 €. gstack e revisore esterno come da `CLAUDE.md`.

## 9. Revisione
| Giro | gstack | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 4 / 6 / 2 (`gstack/01`) | 0 / 1 / 3 / 1 | corretti tutti, tranne uno: tutti e due chiedevano il sì di Mirco per GitHub Actions, ma la regola 4 del progetto (24/12) lo dà già per le macchine gratuite |
| 2 | – | 0 / 1 / 2 / 1 | corretti: Verilator 5.054 vuole due opzioni diverse da quelle di OpenTitan, conto dei chip grandi, limite di memoria di `full.py`. Il 2,45× rimasto in `LAVORI-24-12.md` e `CRITERI.md` lo aggiornano i loro thread |
| 3 | – | 0 / 0 / 1 / 1 **PULITO** | corretti con il testo del revisore: soglia di velocità, e come parte la macchina di GitHub |
| 4, soglia contro Verilator | 0 / 1 / 2 / 4 (`gstack/06`) | 0 / 0 / 2 / 0 **PULITO** | corretti tutti: i cicli permessi ora contano banco e scambio, chi ha deciso il 5,5×, nota in `RISULTATI-O1a.md` |
| 5, rilettura | – | 0 / 0 / 0 / 1 **PULITO** | corretto: tre righe di cicli uguali all'uscita di `threshold.py` |
