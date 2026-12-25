# Revisore esterno, piano E3 (orologio dei core), giro 2 (24/12/2026)

**Esito: pulito.** 0 critici, 0 alti, 3 medi, 2 bassi, tutti con prova. Ho avuto solo i file e la domanda; non ho letto gli altri rapporti di questa cartella.

## Cosa ha verificato / cosa NON ha verificato
- **Letto:** piano, incarico (§2 e testo 2), top, ponte, scambio, passo, raccolta e consegna, banchi di E2, script e vincoli del kit AWS al commit c0671419.
- **Provato:** una simulazione della coda quando il clock si ferma (rilievo 1), un conto sui fronti dei due clock (rilievo 5).
- **Non verificato:** Vivado e la FPGA. Il codice di E3 non esiste ancora: qui si giudica il piano. Le misure del §1 del piano non le ho rifatte.

## Rilievi

### 1. MEDIO: quando il clock si ferma, una coda può ridare una risposta vecchia, e nessuna prova la cerca
Il §3 dice: clock perso → "Va in reset solo il lato core, le code si svuotano". Non dice in che ordine. Se il reset azzera il contatore Gray del lato core, cambiano più bit insieme: il lato 250 può vedere la coda "non vuota" un ciclo prima di sapere che il clock è perso, e consegna una riga già consegnata.

**Prova** (`/tmp/rev02b/s2/t2.sv`, Verilator 5.054: coda core → 250 da 32 posti, Gray, 3 registri, uscita da registro, ogni bit un ciclo prima o dopo a caso; clock fermato a coda vuota):
```
trial 1: after 61 answers, all taken, clock lost: the 250 side hands over again answer 30
2000 losses of the clock with the queue empty, 837 hand over an old answer
```
Se l'uscita della coda viene chiusa anche dal segnale "clock perso", i casi sono 0 su 2.000 (`/tmp/rev02b/t.sv`). Quindi dipende da come si scrive, e il piano non lo dice.
**Danno:** una lettura OCL in attesa può prendere un valore vecchio invece del valore fisso; un credito vecchio può andare a un'altra FPGA. Contraddice "niente numeri sbagliati" (§7). La prova 4 guarda bus, 0x34 e host appeso, non questo. Non è alto: succede solo a clock perso, e 0x34 lo dice.
**Correzione:** scrivere che il "clock perso" chiude l'uscita di ogni coda verso il lato 250, nello stesso ciclo in cui si vede. Nelle prove 2 e 4: dopo la perdita, zero righe, crediti e risposte vecchie. Guasto: togliere la chiusura.

### 2. MEDIO: i registri di sincronizzazione non hanno `ASYNC_REG`, e nessun controllo se ne accorge
Il piano chiede "3 registri di sincronizzazione" (§3) e, nei vincoli, solo limiti di ritardo (§4). `grep -n ASYNC PIANO.md` non trova niente.
**Prova:** AMD, UG912, `ASYNC_REG`: con l'attributo il piazzatore tiene vicini i registri della catena, per l'affidabilità del passaggio. Senza (è il valore di serie) il registro "can be optimized away, or absorbed into a block such as SRL, DSP, or RAMB" e "No special simulation, placement, or routing rules will be applied to it".
Le prove 2, 3 e 5 e il controllo in quattro momenti passano anche senza.
**Correzione:** `(* ASYNC_REG = "TRUE" *)` su ogni catena, e una riga nel controllo dei quattro momenti: ogni passaggio finisce in registri con l'attributo. Guasto: toglierlo da uno.

### 3. MEDIO: a clock perso il PCIS resta senza risposta, e quello che dice il piano non è quello che dice la shell
§7: "Le richieste PCIS scadono dopo 8 µs, come dice la shell".
**Prova** (kit AWS, `hdk/docs`):
- `AWS_Shell_Interface_Specification.md:234-235`: "XDMA (DMA transactions) : 5 seconds", "PCIS (PCIe transactions initiated from the instance) : 8 us". Il caricamento passa da XDMA: l'host può aspettare fino a 5 s, non 8 µs.
- `How_To_Detect_Shell_Timeout.md:18`: "Once a timeout happens, the DMA/PCIS interface may no longer be functional and the AFI/Shell must be re-loaded".

Il lato 250 risponde a tutto l'OCL ma lascia scadere il PCIS. Lo stesso vale per una richiesta che arriva prima che il MMCM sia partito (fino a 100 µs, DS923): la porta può restare rotta anche se poi il clock parte.
**Correzione:** a lato core spento il lato 250 finisce anche le richieste PCIS, compresa quella già presa: scritture buttate con risposta, letture con il valore fisso. Correggere la riga del §7. Prova 4: clock fermato in mezzo a un DMA in scrittura e in lettura.

### 4. BASSO: un reset della shell di 1 ciclo è troppo corto per il MMCM, e la prova con il modello non lo vede
§3: il reset della shell "fa ripartire anche il MMCM". Prova 4: "di ogni durata da 1 ciclo in su".
**Prova:** AMD, DS923, `MMCM_RSTMINPULSE` = 5,00 ns. Un ciclo a 250 MHz dura 4,00 ns. Se il modello accetta 1 ciclo, la prova passa su un caso che il pezzo vero non garantisce.
**Correzione:** allungare il reset verso il MMCM ad almeno 2 cicli (meglio 8). Il modello si ferma con un errore se l'impulso dura meno di 5 ns.

### 5. BASSO: "Vivado lo segna come errore di tempo" non vale con i core a 250 MHz
§4 e §7: un filo dimenticato esce come errore di tempo.
**Prova** (distanza minima fra un fronte a 250 MHz e uno del clock dei core): 1,000 ns a 200 MHz, 1,333 a 187,5, 0,444 a 225, ma **4,000 ns a 250**, cioè un ciclo intero, come un filo normale. Lì un filo dimenticato può passare in silenzio. Resta il controllo "nessun passaggio senza limite", quindi il danno è piccolo.
**Correzione:** scrivere che a 250 MHz protegge solo quel controllo, e provarlo anche a 250 con un filo messo apposta.

## Che cosa ho cercato senza trovare errori
- **Crediti:** al più 7 in viaggio per lotto (`fnx4_passo.sv`, contatore `viaggio` a 3 bit); 512 posti bastano con 64 lotti.
- **`avvio` e scritture PCIS:** con il bit che viaggia insieme alla scrittura OCL, una scrittura già presa fa rifiutare `avvio`. Una che arriva dopo trova il motore non fermo, come in E2.
- **Registro 0x30:** a scambio spento `tx_pronto` e `cr_pronto` sono 0, quindi le righe vecchie restano nella coda e lo svuotamento serve. L'ordine scritto (chiede, azzera, risponde, toglie, riparte) è giusto.
- **Bus PCIM a clock perso:** lo scambio manda solo lotti già interi nel suo buffer (`fnxs_send.sv`), quindi una raffica iniziata finisce.
- **Tempi PCIS a 170 MHz:** 1.314 cicli fanno 7,73 µs, sotto gli 8.
- **Vincoli:** `cl_timing_user.xdc` lo legge davvero la sintesi. Le prove del piano coprono i punti 1-10 dell'incarico.

## Dubbi senza prova (non contano come rilievi)
- `cl_ddr_timing_aws.xdc` del kit ha un `set_clock_groups` con `clk_main_a0` e un secondo gruppo che, senza DDR, dovrebbe essere vuoto. UG835 dice che un gruppo solo vale contro **tutti** gli altri clock; di un gruppo vuoto non dice niente. Se Vivado lo legge così, i limiti sui passaggi non valgono. Il controllo del piano si fermerebbe, ma a sintesi già pagata: conviene decidere prima che cosa fare.
- Il kit ha una riga per due MMCM in cascata (`mmcm_cascade.xdc`), commentata in `build_level_1_cl.tcl:62`. Non so se serva al MMCM nostro.
- Il modello del MMCM si chiama come la primitiva: non deve finire fra i file copiati per Vivado.

Fonti AMD: [DS923, MMCM](https://docs.amd.com/r/en-US/ds923-virtex-ultrascale-plus/MMCM-Switching-Characteristics), [UG912, ASYNC_REG](https://docs.amd.com/r/2022.2-English/ug912-vivado-properties/ASYNC_REG), [UG835, set_clock_groups](https://docs.amd.com/r/en-US/ug835-vivado-tcl-commands/set_clock_groups).

## Verdetto
| Critici | Alti | Medi | Bassi |
| --- | --- | --- | --- |
| 0 | 0 | 3 | 2 |

**pulito** (zero critici e alti provati). I tre medi conviene scriverli nel piano prima del codice: sono poche righe.
