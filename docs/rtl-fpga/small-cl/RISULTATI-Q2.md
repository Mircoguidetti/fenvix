# La prova su una FPGA vera: che cosa vorrà dire ogni risultato, scritto prima di pagare (25/12/2026)

La prova (Q2 in `../tabella-di-marcia/QUOTA-AWS.md`): una sintesi, un'immagine FPGA nostra, 20 ore su una f2.6xlarge. **Niente è stato lanciato.** Serve un sì di Mirco, e i comandi li dà il coordinatore.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato in simulazione:** le due strade del programma (`small_run` sul circuito intero; `small_payload.sh` dentro `on_machine.sh` com'è, con AWS e scheda finti). Ogni messaggio citato qui sotto è stato visto uscire almeno una volta in una prova, tranne quelli segnati (*): lì il messaggio è di `small_run`, che si è visto, ma non dentro la preparazione.
- **Verificato sul 21/12/2026, su una F2 vera:** i tempi di una chiamata DMA e di una lettura, e che il driver XDMA si installa (con l'immagine pubblica, numero PCI `0xf001`; il nostro è `0xf010`).
- **NON verificato:** tutto quello che la prova serve a sapere. I giri nelle 20 ore e i costi sono STIMATI.

## 1. Quanto costa e quanto fa
Il conto è `lab/rtl-fpga/small-cl/cost.py`, in due modi: dai file delle registrazioni, e da quello che il programma chiede davvero alla scheda simulata.

| | Previsto | Massimo | Tetto approvato |
| --- | --- | --- | --- |
| Sintesi | 8,56 € | 18,62 € | 20 € |
| Ore di FPGA | 48,72 € | 51,60 € | 68 € |

Previsti insieme **57,28 €**, massimo **70,21 €**, IVA compresa, con il cambio della BCE del 24/12/2026 ([1,0695 dollari per euro](https://www.bancaditalia.it/compiti/operazioni-cambi/cambio/cambi_rif_20261224); prima il conto usava 1,0855 e dava 56,43 e 69,18). Prezzi letti il 28/12: f2.6xlarge 1,98 $ l'ora ([Vantage](https://instances.vantage.sh/aws/ec2/f2.6xlarge)); m7i.4xlarge 0,8064 $ (`../clock-250/SINTESI-306.md`). Con il cambio vecchio gli euro escono uguali anche dai conti scritti da capo in `cost.awk` e `costo.awk` (a parte l'ora in più della sintesi per l'immagine, che là non c'è).

| Che cosa fa in 19 ore e 50 minuti (STIMATO) | Dai file | Dalle richieste contate |
| --- | --- | --- |
| Un giro della registrazione più veloce per i 24 bit | 7,83 ms | 8,40 ms |
| Un giro della più lenta | 94 ms | 96 ms |
| Minuti per passare 16.777.216 righe | 2 | 1 |
| Primo passaggio di tutte e 74 le combinazioni | 139 s | 142 s |
| Giri in tutto | 8,2 milioni | 7,4 milioni |

Non è contato il tempo del computer per preparare i messaggi: i giri veri saranno di meno.

Il numero che conta: i contatori di posizione degli anelli hanno 24 bit, e tornano a zero dopo 16.777.216 righe. Bastano pochi minuti, quindi le 20 ore non servono a quello: servono a vedere errori rari. Se in N giri giusti non se ne vede nessuno, la frequenza vera è sotto 3/N (al 95 %).

## 2. Quando passa
Passa **solo** se `summary.txt` dice tutte queste cose insieme:
1. `SMALL|long|OK`, e `SMALL|short|OK`, `SMALL|memory|OK` nella preparazione;
2. `failures|0`, e `images loaded again|0`;
3. `positions` sopra 16.777.216 (`more than 24 bits`);
4. le 74 combinazioni di registrazione e posto ci sono tutte in `results.jsonl`, dalle due partenze.

**Che cosa si saprà:** su una FPGA vera, a 210 MHz, il nostro core e il nostro scambio danno le stesse parole della simulazione, che a sua volta è uguale al modello. **Che cosa non si saprà:** quanto va veloce il motore, il traffico fra due schede vere, 324 core, i programmi interi nella memoria oltre le prime 64 parole.

Accanto al risultato si scrivono sempre: giri, parole confrontate, righe, messaggi riletti, disturbi del computer, pausa più lunga, secondi per giro di ogni registrazione.

## 3. Se non passa
| Dove si ferma | Che cosa dice | Che cosa vuol dire | Che cosa si fa | Perso |
| --- | --- | --- | --- | --- |
| Sintesi | `tempi violati`, o `limiti fra i due clock` | a 210 MHz il circuito non ci sta | niente immagine: non si può forzare. Si guarda il percorso più lento; una frequenza più bassa vuole un'altra sintesi e un altro sì | sintesi |
| Immagine | `AWS NON HA FATTO L'IMMAGINE` | AWS non prende il file in chiaro, o altro: lo dicono i log | si prova la copia cifrata, già salvata (`FNX_DCP=<quella che comincia con dcp/fnxenc->`): 0 €. Se rifiuta anche quella serve una sintesi con i sorgenti cifrati: un altro sì | 0 € |
| Preparazione | `prepare\|image` | l'immagine non si carica, o ha un altro numero PCI | si legge `prepare/image.log`; è gratis rifare l'immagine | circa 2,50 € |
| | `prepare\|driver`, `prepare\|card` | il driver non si compila o non prende la scheda | si leggono il log e `prepare/machine.txt` (scheda, driver, messaggi del sistema). È il passo meno provato: il numero `0xf010` non è mai stato su una macchina vera | circa 2,50 € |
| | `prepare\|memory` | una parola della memoria torna diversa | se è sempre lo stesso bit o indirizzo è il circuito (URAM o indirizzi); se cambia ogni volta sono i tempi o la porta DMA | circa 2,50 € |
| | `prepare\|short` (*) | il circuito sbaglia subito | come qui sotto. È il caso buono fra i cattivi: si è speso poco | circa 2,50 € |
| Corsa | una parola di un lotto diversa, o `state at the end` | il core o lo scambio ha dato un valore sbagliato | si guarda in `results.jsonl` se torna sulla stessa registrazione e nello stesso giro. **Sempre lì:** differenza fra sintesi e simulazione, si cerca con quella registrazione, gratis. **Sparso:** tempi, clock o alimentazione, e la frequenza va abbassata | ore |
| | `nothing moves` | un messaggio perso, o il circuito aspetta per sempre | il testo dice chi aspetta che cosa: si rifà in simulazione con lo stesso ritardo | ore |
| | `errors 0x.. of the CL`, `of the machine`, `register 4 of the real FPGA` | un controllo interno del circuito è scattato | il bit dice quale (`../contratti/CL.md`, `../scambio-pcim/SCAMBIO.md`) | ore |
| | `the clock of the cores has been lost` | il generatore del clock ha perso l'aggancio | il programma ricarica l'immagine e va avanti, al massimo 5 volte. Anche una sola volta la prova non è passata | ore |
| | `the FPGA does not answer` | la scheda è sparita | come sopra; se torna, si chiede ad AWS con l'ora scritta | ore |
| | `do not stop, load their AFI again` | lo scambio non si spegne | grave: a scambio acceso la scheda può scrivere nella memoria del computer. L'immagine si ricarica prima di tutto il resto | ore |
| | `STOPPED BEFORE THE END` senza errori | il tempo è finito prima dei 24 bit | **non è passata e non è fallita**: non si dice né l'uno né l'altro. Con questi conti non deve succedere | ore |
| Macchina | `ferma da 20 minuti`, `tempo massimo` | il nostro programma è fermo | i risultati salvati ogni ora ci sono; la macchina si spegne da sola | ore |

**Il disturbo del computer** (`disturbed`): il programma è rimasto fermo più di 1 ms, mentre un messaggio sbagliato apposta aspettava. Non è un errore del circuito: si conta, si scrive e si ripete, al massimo 3 volte. Molti disturbi vogliono dire che la macchina non era tranquilla, non che la prova è fallita.

**Un fallimento non chiude l'idea.** Dice quale pezzo correggere, e quasi tutto si può rifare gratis in simulazione con la registrazione che ha sbagliato.

## 4. Ordine dei comandi (li dà il coordinatore, con il commit)
Tutti con `export FNX_SHA=<commit>` davanti. In `lab/rtl-fpga/small-cl/aws/` se non è scritto altro.
1. `storage.sh create` con `FNX_SI=si`: il deposito e il permesso. Pochi centesimi.
2. `lancia.sh` con quello che stampa `python3 shape.py --exports` e `FNX_AFI=chiaro FNX_BUCKET=<deposito>`: **si paga**. Poi `raccogli.sh`.
3. `make_afi.sh` con `FNX_CHIARO=si` e `FNX_DCP=<quella che comincia con dcp/fnx->`: gratis. Se la sintesi è andata bene nel deposito ce ne sono due, e senza `FNX_DCP` il comando le elenca e si ferma. Dà il nome `agfi-...`.
4. `f2-exchange-prep/aws/launch.sh`, con `FNX_AGFI=<agfi>`, `FNX_PAYLOAD=lab/rtl-fpga/small-cl/aws/small_payload.sh` e `FNX_FILES="lab/rtl-fpga/small-cl/aws/small-sources.tar.xz lab/rtl-fpga/small-cl/aws/small-recordings.tar.xz"`. Senza `FNX_SPENDO=si` stampa solo il costo. Con: **si paga**.
5. `f2-exchange-prep/aws/collect.sh`: i risultati, e spegne quello che è rimasto.
6. `storage.sh delete` e `f2-exchange-prep/aws/delete_afi.sh`: solo con il sì di Mirco.

Prima di (2): `python3 aws/make_commands.py --check`, `python3 shape.py`, `python3 aws/pack.py --check <registrazioni>`, tutti verdi a quel commit.
