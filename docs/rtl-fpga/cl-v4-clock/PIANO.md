# Piano E3: i core a un clock scelto, le porte di AWS a 250 MHz (24/12/2026)

Lavoro E3 di `lab/rtl-fpga/tabella-di-marcia/works.csv`. Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-e2.md`, §2 e testo 2.
Codice, in inglese: `lab/rtl-fpga/cl-v4-clock/`. Costo 0 €. Circuito di partenza: E2 al commit b1b6b9a1, che non si modifica. Le scelte sono "decise da Claude, da rivedere".

**Che cosa si fa:** i core girano alla frequenza che si scrive quando si costruisce il circuito (per esempio 200 MHz); le porte di AWS restano a 250 MHz, che è fisso.
**Che cosa non si fa:** sintesi, server, spese, programma host (H1). I file comuni si toccano solo all'ultimo passo, quando `cl-v4-merge/RISULTATI.md` dice chiusi riporto e K1.

Parole: **passaggio** = il pezzo dove un segnale va da un clock all'altro; **coda** = memoria piccola scritta con un clock e letta con l'altro; **lato 250** e **lato core** = le due parti del circuito; **MMCM** = il generatore di clock dentro la FPGA; **ponte** = il pezzo che porta le richieste dell'host ai core; **guasto** = errore messo apposta.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** top, ponte, macchina, scambio, presa dei registri, banchi e shell finta di E2; script del kit AWS al commit c0671419 (quali file di vincoli leggono, e con che nome); regole della shell F2 (clock disponibili).
- **MISURATO in simulazione:** quanto dura uno scambio se va piano anche lui (§1). **MISURATO con Yosys, STIMATO per Vivado:** il percorso più lungo di core e scambio (§1). Programmi e risultati delle misure entrano nel repository al primo passo del codice (`measure_forms.py`, `results/forms.txt`).
- **NON verificabile gratis:** il clock vero, se Vivado accetta i vincoli, se lo scambio tiene 250 MHz, il comportamento elettrico vero dei passaggi. Le prove usano un modello del passaggio e del MMCM scritti da noi: Verilator non fa girare i pezzi di Xilinx.
- **Primo giro di revisione** (`gstack/01-*`, `01b-*`): 0 critici, 1 alto, 6 medi, 5 bassi, tutti con prova (molti trovati da tutti e due); corretti qui sotto.
- **Secondo giro** (`02-*`, `02b-*`): **pulito**, 0 critici e 0 alti; 4 medi e 7 bassi corretti qui sotto, li rilegge il revisore del codice.

## 1. Dove passa il confine
| | A: scambio a 250, ponte e core lenti | B: tutto lento, confine alle porte della shell |
| --- | --- | --- |
| Un giro di scambio a 200 MHz, ritardi di una FPGA (MISURATO senza i passaggi) | 2.628 ns, come oggi | 2.780 ns (+5,8 %) |
| Lo stesso a 187,5 MHz | 2.628 ns | 2.816 ns (+7,2 %) |
| Righe al secondo dello scambio, a 200 e a 187,5 MHz (MISURATO) | come oggi | −6 % e −12 % |
| Con i ritardi STIMATI per otto FPGA | come oggi | circa +2 % |
| Passaggi che un messaggio attraversa | 2: uscita dalla macchina, entrata nella macchina (STIMATO 40 ns in tutto) | almeno 4: scrittura, campanello, lettura chiesta, lettura arrivata |
| Regole della porta PCIM (`RREADY` sempre alto, mai 16 cicli senza `WVALID`) | non cambiano | vanno riprovate: fra scambio e shell c'è una coda |
| Azzerare i core con lo scambio acceso (registro 0x30) | va fatto un comando apposta (§3) | il confine non c'entra |
| Clock che deve tenere lo scambio | 250 MHz | quello dei core |

**Scelta: A.** Costa meno tempo e non tocca la parte PCIe già provata.
**Il rischio di A:** lo scambio deve tenere 250 MHz. Per Yosys il suo percorso più lungo va da 0,84 a 1,07 volte quello del core (secondo il ritardo messo per i fili). Il core in Vivado ha fatto 229,9 MHz, quindi lo scambio starebbe fra 215 e 275 (STIMATO). (Conti con il core di prima di K1: con quello di oggi, che per Yosys è più lento, sono da 0,79 a 0,99 volte.) Lo dice solo la prossima sintesi, che va fatta comunque.
**Se non li tiene:** prima registri in più dentro lo scambio; se non bastano, B, con le stesse code spostate alle porte della shell.

## 2. Chi genera il clock lento
| | MMCM nostro | AWS_CLK_GEN |
| --- | --- | --- |
| Pezzi in più | uno, scritto nel nostro codice | 6 IP da scaricare, righe da accendere nello script della sintesi |
| Passo dell'host prima di usarlo | aspetta che 0x34 dica "attivo" (fino a 100 µs) | toglie il reset dalla porta SDA (oggi spenta) e poi aspetta |
| Frequenze | ogni 2,5 MHz o meno, vicino a 200 | 187,5, 200, 225 e altre fisse |

**Scelta: MMCM nostro** (primitiva `MMCME4_ADV`), dall'ingresso `clk_hbm_ref` a 100 MHz, che è lo stesso che usano i generatori di AWS.
- Un programma, `make_clock.py --mhz 200`, trova i numeri del MMCM (oscillatore interno fra 800 e 1.600 MHz), scrive il file letto dal top e quello dei vincoli, e **si ferma se la frequenza non viene esatta** o non è un multiplo di 0,1 MHz. I vincoli e il circuito vengono dallo stesso numero.
- Valore scritto oggi: **200 MHz**. A 324 core per il 5,5× ne servono 190-198 (STIMATO, `CONTROLLO-24-12-sintesi.md`). Si cambia con un comando.
- **Frequenza minima 170 MHz, massima 250**, controllata da `make_clock.py`: più in basso la richiesta PCIS più lunga (1.137 cicli a 250 MHz, MISURATO) si avvicina al limite di 8 µs della shell (6,1 µs a 187,5 MHz MISURATO, circa 6,7 a 170 STIMATO; `RISULTATI.md` §2).
- **Passaggio acceso o spento è un'altra scelta, separata dalla frequenza.** Spento: niente MMCM e niente code, il circuito è quello di E2. Acceso a 250: due clock veri con la stessa frequenza.

## 3. Il passaggio
```
shell PCIM ◄──► exchange_shell (250) ◄── tx, cr ──┤code├── ponte + core (clock scelto)
shell OCL  ───► exchange_shell (250) ─── rx, cred ─┤code├─►
                                     ─── OCL ──────┤code├─►
shell PCIS ────────────────────────────────────────┤code├─►
```
- **Un solo tipo di coda per tutto:** memoria nelle LUT (le Block RAM sono la risorsa che manca), 32 posti (i crediti di più, vedi sotto), contatori in codice Gray (cambia un bit alla volta), 3 registri di sincronizzazione con l'attributo `ASYNC_REG` (senza, Vivado può spostarli o fonderli), uscita da registro. La scriviamo noi, perché quelle di Xilinx in Verilator non girano.
- **Crediti (`cred`):** lo scambio non può aspettare, quindi la coda non si deve mai riempire. Un core ha al più 7 crediti in viaggio per lotto (`fnx4_passo.sv:66`, contatore a 3 bit): con `NLOT × 8` posti (512) ci stanno sempre; con 32 no, ed è uno dei guasti. Se si riempisse, la prova si ferma.
- **Righe in arrivo (`rx`):** la coda usa `rx_pronto`. La macchina prende sempre, quindi l'attesa è corta e non dipende dagli altri.
- **PCIS:** al lato 250 si accetta **una richiesta alla volta**, come fa oggi il ponte: una lettura non sorpassa una scrittura già presa, e la shell non si trova con molte richieste prese e lente. Costa qualche ciclo in più a richiesta: si misura.
- **`avvio` con una scrittura PCIS non finita** va rifiutato (`CL.md`, regola 10), e anche il bit 4 di 0x08 guarda le scritture non finite. Il ponte da solo non vede più quelle ferme al lato 250 (era il rilievo alto). Quindi il lato 250 mette **insieme a ogni scrittura OCL un bit**: "in questo momento c'è una scrittura PCIS presa e non finita, o in attesa alla porta". Il ponte lo unisce a quello che vede lui. Prova con 1-5 scritture in fila e `avvio` in ogni momento: con una sola passa anche un circuito sbagliato.
- **OCL:** la presa dei registri fa già una richiesta alla volta, quindi bastano una coda di andata (indirizzo, dato, il bit di sopra) e una di ritorno.
- **Se il clock dei core non c'è** (MMCM non ancora partito, o fermato):
  - il lato 250 **non** si azzera, perché lo scambio può avere il bus PCIe in uso. Va in reset solo il lato core;
  - il segnale "clock perso" chiude **nello stesso ciclo** tutte le uscite delle code verso il lato 250: se no, azzerandosi i contatori, una riga vecchia uscirebbe di nuovo. Quello che arriva dallo scambio si butta;
  - il lato 250 risponde da solo a ogni richiesta OCL per il ponte: le letture danno `0xBAADC1DF`, che non è l'ID, non è zero e accende tutti i bit di errore di 0x08. 0x34 e i registri dello scambio (0x200-0x3FF) rispondono come sempre, così l'host può spegnere lo scambio;
  - finisce da solo, con risposta di errore, anche le richieste PCIS, compresa quella già presa: una richiesta PCIS scaduta può costringere a ricaricare l'immagine;
  - un clock perso **a code aperte** resta "perso" fino al reset della shell, che fa ripartire anche il MMCM. Se si perde prima che le code si aprano, anche proprio mentre finisce il reset, non c'è niente da perdere: il MMCM si resetta e si ricomincia da capo, finché parte (rilievo alto del giro 3). Resta una finestra: se si perde nei 4 cicli (16 ns) prima dell'apertura, il lato 250 non lo sa ancora, apre e poi lo dà per perso. Il reset del MMCM dura almeno 4 cicli: ne servono 5 ns. Un MMCM che ha perso l'aggancio non torna da solo (UG974): se dopo un reset della shell il clock non c'è, il reset del MMCM si ripete ogni 262 µs finché parte (rilievo alto del giro 1 sul codice).
- **Registro nuovo 0x34**, sola lettura, dato dal lato 250 (oggi quel numero è libero e legge 0): bit 0 il lato core è attivo, bit 1 il clock è stato perso, bit 31-16 la frequenza chiesta in decimi di MHz (2000 = 200 MHz). Con il passaggio spento legge 0, come E2.
- **Registro 0x30 (reset dei soli core), il caso più delicato.** Spento lo scambio, nelle quattro code sue possono restare righe vecchie. Quindi 0x30 le svuota: il lato core chiede, il lato 250 azzera e risponde, il lato core toglie la richiesta, il lato 250 riparte e toglie la risposta, e **solo allora** riparte il lato core. Finché non è finito la macchina non può mandare; quello che arriva dallo scambio si butta, come fa oggi la macchina in reset. Finché non è finito il ponte non riceve la richiesta OCL dopo: quindi quando l'host ha riletto 0x30 le code sono pronte, a ogni frequenza (prima era solo questione di tempo, e con una FPGA sola non bastava: 17 casi su GitHub). Le code di OCL e PCIS non si toccano, perché il comando passa da lì.
- **Reset della shell:** azzera tutti e due i lati. Entra subito, esce a tempo con il clock di ciascuno, e il lato core resta in reset almeno 8 cicli.
- **Modifiche ai file di E2:** solo due, con sostituzioni scritte (`make_rtl.py`, come E2): il top, e il ponte, con due porte in più: fuori il bit di 0x30, dentro il bit delle scritture non finite. Nomi e livelli `u_exchange` e `u_fnx/u_m/u_m4` restano.

## 4. Vincoli per Vivado
- Nel file che il kit legge per nome, `cl_timing_user.xdc`. Lo legge **solo la sintesi** (`synth_CL_TEMPLATE.tcl:92`); al piazzamento i vincoli arrivano dentro il file della sintesi.
- Il clock dei core ha un nome, `clk_core`, preso dall'uscita del MMCM.
- Ogni passaggio ha un limite di ritardo e ogni contatore Gray, con una riga sua, un limite di differenza fra i bit. **Niente `set_clock_groups`:** nasconderebbe un filo dimenticato. A 200 MHz un filo dimenticato esce anche come errore di tempo; **con i core a 250 no**, e lì proteggono solo la lista dei fili e il controllo qui sotto.
- **Lo stesso controllo in quattro momenti:** prima di accendere la macchina (sul circuito di Yosys), dopo la sintesi, dopo `link_design` e prima del piazzamento, e sul circuito finito. Guarda che `clk_core` esista con la frequenza chiesta, che ogni riga trovi i suoi registri, che i registri di sincronizzazione abbiano `ASYNC_REG` e che nessun passaggio sia senza limite o escluso dai conti (`report_exceptions`: il kit ha un `set_clock_groups` suo in `cl_ddr_timing_aws.xdc`). Se manca qualcosa si ferma. Qui si scrive e si prova con comandi finti; si aggancia ai comandi AWS nell'innesto.

## 5. Prove (numeri dell'incarico)
| # | Prova | Come |
| --- | --- | --- |
| 1 | i 271 programmi con due clock veri | banco di E2 (top con le porte AWS vere) più il secondo clock, con il tempo in picosecondi e i fronti in ordine; core a 250 (passaggio acceso), 225, 200, 187,5 e a caso fra 170 e 250, fasi a caso. Il MMCM è un modello con lo stesso nome della primitiva: il top provato è quello che si sintetizza |
| 1b | passaggio spento | il nostro top e quello di E2 affiancati, stessi ingressi: ogni uscita uguale a ogni ciclo |
| 2 | il passaggio da solo | ≥ 100 milioni di cicli, rapporti e fasi a caso (anche fuori da 170-250), code da 32 e da 512, piene e vuote, svuotamenti e clock persi nel mezzo (nessuna riga vecchia o mai mandata deve uscire). Ogni bit che passa arriva a caso un ciclo prima o dopo; una riga letta troppo presto dopo la scrittura esce sbagliata apposta |
| 3b | collegamenti del top | programma sul circuito di Yosys: ogni porta attorno al passaggio va dove deve, bit per bit. Vede i fili che i programmi non vedono (ID del PCIS, attese della shell, coda `rx` piena) |
| 3 | lista dei fili fra i due clock | programma sul circuito di Yosys: per ogni registro e memoria risale a chi lo alimenta. Ammessi solo i registri dei moduli del passaggio. Fili messi fuori apposta (dato, comando, reset, dentro una logica) devono farlo fallire |
| 4 | spegnimento e reset | i 32 casi di E2 con lo scambio pieno e i due clock; senza `rst` devono fallire, e **anche con `rst` ma senza svuotare le code**. Reset della shell in mezzo a un trasferimento, di ogni durata da 1 ciclo in su. MMCM fermato in mezzo a una raffica PCIM e a una PCIS: i bus finiscono puliti, l'host (con le funzioni vere di `fnx_host.c`) non resta appeso e vede da 0x34 che il clock è perso, spegne lo scambio; poi reset e una corsa giusta. Il modello del MMCM rifiuta un reset sotto i 5 ns |
| 5 | vincoli | le righe si provano con `tclsh` e comandi finti sul circuito di Yosys: ogni riga trova registri veri, ogni passaggio della lista 3 ha un limite. Tolto uno, si ferma. Tolto il clock, si ferma |
| 6 | top e spazio | `lint.sh` con le porte AWS vere; Yosys conta LUT e memorie, con e senza passaggio |
| 7 | cicli in più | lo stesso scambio di E2, a ogni frequenza: ns e cicli dei core in più, il più lento di molte fasi; quanto costa caricare dal PCIS, e i µs della richiesta PCIS più lunga e della chiamata da 8 KB |
| 8 | guasti | uno alla volta in ogni riga nuova (code, svuotamento, reset, generatore, vincoli, programmi di controllo). Tutti visti, o scritto perché non cambiano niente |
| 9 | dopo l'innesto | di nuovo 1, 3, 4, 6, 8 sui file veri; comandi AWS; elenco dell'incarico, punto 9 |
| 10 | gstack e revisore esterno | a ogni passo, fino a zero critici e alti |

**Regola per tutte:** guardano il circuito costruito, non il testo di un file, e ognuna si vede fallire con il suo errore messo apposta.
**Dove girano:** le lunghe su GitHub Actions, al massimo 6 macchine gratuite insieme (`.github/workflows/cl-v4-clock.yml`, parte solo quando cambia `lab/rtl-fpga/cl-v4-clock/github/run.txt`). Le corte qui.

## 6. Ordine
1. Coda, svuotamento, reset; prove 2 e 8 su di loro.
2. Generatore, top, ponte; prove 1, 1b, 3, 4, 6, 7, 8.
3. Vincoli e controlli; prova 5.
4. Revisione, `RISULTATI.md`, modifiche pronte per i file comuni.
5. Quando riporto e K1 sono chiusi: innesto e prova 9, revisione.

## 7. Rischi
| Rischio | Che cosa si fa |
| --- | --- |
| Lo scambio non tiene 250 MHz | §1: registri in più, poi la forma B con le stesse code |
| Vivado chiama i registri in un altro modo e un vincolo non trova niente | il controllo dentro la sintesi si ferma; i passaggi senza limite escono come errori di tempo, non in silenzio |
| Il MMCM non parte o si ferma | i core restano in reset, 0x34 lo dice, le altre letture OCL danno `0xBAADC1DF`, le letture PCIS danno tutti 1 con risposta di errore: niente richieste scadute. **La shell vera non passa l'errore all'host**, quindi dopo ogni DMA l'host legge 0x34 prima di usare i dati (regola per H1 e per `CL.md`) |
| Il `set_clock_groups` del kit, con la DDR spenta, esclude i nostri limiti | il controllo si ferma dopo la sintesi, che però è già pagata. Quindi nell'innesto la riga si toglie dalla copia usata dalla macchina, se la DDR è spenta |
| Il nostro MMCM prende il clock da un altro MMCM, quello della shell, e Vivado si rifiuta di piazzarlo | il kit ha una riga pronta per questo, `mmcm_cascade.xdc`, ma nel suo script è spenta, e i generatori di AWS usano lo stesso ingresso. Non si sa finché non si prova: nell'innesto la riga resta pronta da accendere, e il piazzamento che la chiede si ferma nei primi minuti |
| Il clock si perde durante una corsa | l'host butta la corsa, spegne lo scambio e ricarica l'immagine: su F2 non ha un comando per il reset della shell (README) |
| Il modello del MMCM finisce nella sintesi vera | sta in `bench/`, e un controllo guarda che non sia nella lista per Vivado |
| Un file di partenza cambia (riporto, K1) | `make_rtl.py --check` si ferma; l'innesto si rifà con le stesse sostituzioni |
