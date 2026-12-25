# E3, i core a un clock scelto: revisore esterno, giro 2 sul codice (25/12/2026, commit 3f973bcb)

**Esito: pulito.** Critici 0, alti 0, **medi 3, bassi 4**.
Non ho trovato nessun ordine di eventi in cui il circuito perde, raddoppia, scambia o inventa dati, blocca un bus o non riparte. I tre medi sono due buchi delle prove (il circuito di oggi è giusto, ma se quelle righe si rompessero nessuna prova lo direbbe) e una procedura che manca nel README.

Parole: **MMCM** = il generatore di clock dentro la FPGA; **lato 250** = la parte del circuito sul clock della shell; **giro** (nelle prove) = una simulazione con il suo caso.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con programmi lanciati in una copia:**
- **Banco mio** (`sweep.cpp`, scritto da zero, non loro): due o tre reset della shell di 1-6 cicli a distanza di 1-260, 0x30 a caso ogni poche centinaia di cicli, clock perso per qualche ciclo o per sempre attorno al reset, cinque frequenze da 170 a 250 MHz, fasi a caso, bit che arrivano un ciclo dopo. 1.400 giri, 5.576 aperture delle code, 72.840 reset dei core o loro fine, 10,9 milioni di righe `tx`, 11,6 milioni `rx`, 11,6 milioni di crediti, 1,33 milioni di letture OCL: **0 errori**. Con un guasto apposta (il lato 250 non aspetta il lato core) fallisce al primo giro.
- Il loro banco `crossing_alone` con semi che loro non usano (101 e 102, 4 milioni di cicli l'uno): 0 errori.
- La CL intera con semi fuori dalle loro liste, frequenza a caso: `clock lost` 47 e 52, `shell reset` 44 e 51, `full` 3: giusti; `full no rst` 1 fallisce come deve.
- `fnxk_control` da solo con i numeri veri (ripetizione ogni 65.536 cicli, MMCM che ci mette 100 µs): riparte sempre, nei 180 casi provati.
- `make_clock.py` su tutti gli 801 valori da 170,0 a 250,0 MHz: 65 li fa e sono esatti e nei limiti, 736 li rifiuta.
- Letto: gli script del kit al commit c0671419. `cl_timing_user.xdc` è letto per nome solo dalla sintesi, che usa `-keep_equivalent_registers`; `clk_hbm_ref` è a 100 MHz e il kit gli dà già un clock.

**NON verificato:**
- Vivado vero: qui non c'è. Che accetti i vincoli, che scriva `set_bus_skew` nella forma che il controllo cerca e che i nomi siano quelli, si vede solo alla prima sintesi.
- La primitiva vera del MMCM. I 100 µs sono quelli scritti nel loro codice (che cita DS923): la scheda tecnica non l'ho riaperta.
- Le corse lunghe su GitHub, le liste intere dei guasti (`run_faults.py`, `crossings.py --faults`), i 271 programmi.

## MEDIO 1. Nessuna prova guarda ogni quanto si ritenta l'accensione del clock
**Dove:** `rtl/fnxk_crossing.sv:19` (`RETRY = 16`), `rtl/fnxk_control.sv:13,32`; `bench/crossing_alone.sv:50` mette 12 al suo posto; `bench/clock_cores.py:78` ha un MMCM che parte in 300 cicli (1,2 µs) invece di 100 µs.
**Prova:** in una copia ho messo `RETRY = 10`, cioè un reset del MMCM ogni 4 µs.
- Passano tutte (rc 0): `lint`, `wires`, `connections`, `constraints`, `crossing`, `headers`, `clock lost:0`, `shell reset:0`, `shell reset:1`.
- Con un MMCM che ci mette 100 µs, il mio banco dice: `kind 0 never up`. Il clock non parte mai, nemmeno appena caricata l'immagine. Con 16 parte.

**Danno:** oggi nessuno, il valore è giusto. Se cambia nell'innesto, le prove restano verdi e la scheda non parte: sintesi pagata e buttata. È la correzione del rilievo alto del giro 1, e il suo numero non è provato.
**Correzione:** una prova di `fnxk_control` con il valore preso dal circuito e un MMCM da 100 µs (25.000 cicli), che gira in pochi secondi; nella lista dei guasti, `RETRY` a 10.

## MEDIO 2. I fili fissi del MMCM non li guarda nessuno
**Dove:** `rtl/fnxk_clock.sv:23-24`; `bench/xilinx_models.sv:8` ha le porte ma non le usa; `bench/crossings.py:131-134` guarda solo `CLKIN1` e il ritorno.
**Prova:** due guasti, uno alla volta.
- `.PWRDWN(1'b1)` (MMCM spento): passano `lint`, `wires`, `connections`, `constraints`, `headers`, `mirror:0`, `clock lost:0`, `shell reset:0`.
- `.CLKINSEL(1'b0)` (prende l'altro ingresso, legato a 0): passano `lint`, `wires`, `connections`, `mirror:0`, `clock lost:0`.

**Danno:** oggi nessuno, i valori sono giusti. Il punto 8 dell'incarico e la riga 8 del piano ("in ogni riga nuova: ... generatore") chiedono però che questi guasti si vedano; nella scheda vera il clock non partirebbe mai.
**Correzione:** in `crossings.py` controllare i valori costanti di tutte le porte del MMCM (`CLKINSEL` 1, `PWRDWN` 0, `DEN`, `DWE`, `PSEN`, `CDDCREQ` 0), con due guasti in lista; oppure il modello non dà `LOCKED` se sono sbagliati.

## MEDIO 3. Il README non dice che cosa fare quando il clock è perso
**Dove:** `README.md:23-28`.
**Prova:**
- Il README dice che il clock resta perso "until the next reset of the shell", ma non dice come l'host lo ottiene, né che prima va spento lo scambio. In tutto il file non ci sono le parole "stopped" o "reload" (cercate con `grep`).
- Il banco la procedura la sa: `bench/clock_cores.py`, `break_it(2)`, fa `turn_off()` e poi `shell_reset()`.
- Secondo la guida AWS (`AWS_Shell_Interface_Specification.md:210`), `rst_main_n` unisce il reset della scheda e quello del collegamento PCIe: non è un registro che l'host scrive. E `AWS_Shell_ERRATA.md:27` dice che il reset di funzione (FLR) su F2 oggi non c'è.

**Danno:** chi scrive H1 aspetta un reset che non arriva, oppure ricarica l'immagine con lo scambio acceso e richieste ancora sul bus.
**Correzione:** nel README, i passi: spegnere lo scambio su tutte le FPGA, aspettare `fermo`, ricaricare l'immagine (da confermare che basti), aspettare il bit 0 di 0x34, poi la sequenza di 0x30 e caricare da capo.

## BASSO 1. "La prossima richiesta OCL aspetta" non vale per tutte
**Dove:** `README.md:30`; `rtl/fnxk_crossing.sv:219-220`.
**Prova:** 0x34 risponde senza passare dal ponte. Nel mio banco 0x34 ha risposto 33.234 volte, di cui **1.264 con le code ancora chiuse** da 0x30. I registri 0x200-0x3FF li serve `exchange_ocl_tap.sv` (stato `OWN`), che del ponte non aspetta niente.
**Danno:** chi scrive 1 in 0x30 e poi legge 0x34 o accende lo scambio crede che le code siano pronte. La sequenza di E2 (1, rilettura, 0, rilettura) resta giusta.
**Correzione:** "la prossima richiesta **ai registri del ponte**", e dire di rileggere 0x30.

## BASSO 2. Dopo un clock perso servono fino a 200 µs, non 100
**Dove:** `README.md:24-25`; `rtl/fnxk_control.sv:31-32`: in `LOST` il contatore non riparte da zero, quindi il nuovo tentativo può cadere mentre il MMCM sta già partendo.
**Prova:** peggiore di 60 casi ciascuno, MMCM da 100 µs: appena caricata 100 µs; clock perso 12 µs prima del reset **199 µs**; perso durante il reset 357 µs. Il README scrive 100, o 400 se il clock è perso "near the reset": non dice che anche un clock perso da tempo può costare il doppio, perché il ritardo non dipende da quando si è perso.
**Danno:** quasi nessuno: il README dice anche di aspettare fino a 1 ms.
**Correzione:** azzerare `cnt` finché il MMCM è in reset, oppure scrivere 200 µs.

## BASSO 3. Con il passaggio spento il controllo ferma sempre la sintesi
**Dove:** `aws/check_crossings.tcl:24`.
**Prova:** file fatti con `make_clock.py --mhz 250 --crossing 0`, che è una scelta prevista, e controllo lanciato con il loro Vivado finto su un circuito senza passaggio: `the crossing is not in the circuit: no u_flush registers ... stop`, rc 1.
**Danno:** se l'innesto lo chiama sempre, una sintesi buona a clock unico si ferma dopo essere stata pagata.
**Correzione:** passare al controllo se il passaggio c'è. Se è spento, verificare che il circuito abbia un clock solo e che il passaggio non ci sia davvero.

## BASSO 4. Una riga del kit sui MMCM in cascata non è nominata da nessuna parte
**Dove:** kit, `hdk/common/shell_stable/build/constraints/mmcm_cascade.xdc:19-22`, e `build_level_1_cl.tcl:61-62`, dove la sua lettura è commentata.
**Prova:** il file del kit dice che serve "as a workaround for MMCM cascading when using AWS_CLK_GEN IP" e agisce sul filo di `clk_hbm_ref`, lo stesso che alimenta il nostro MMCM. In piano, README e `aws/` non compare (cercato con `grep`).
**Che cosa non è provato:** che senza quella riga il piazzamento fallisca. Nel kit è spenta anche per l'esempio che usa AWS_CLK_GEN.
**Correzione:** scriverlo fra i rischi del piano e decidere nell'innesto se accenderla.
