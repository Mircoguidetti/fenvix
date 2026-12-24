# Come sapere quanto va un simulatore a pagamento prima di andare da un cliente

Domanda di Mirco (24/12/2026): non si può andare dal cliente e scoprire lì che il suo VCS va più veloce di noi. Come si misura prima, senza comprare licenze?

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i numeri di GEM salvati in `lab/rtl-fpga/mercato/dati/velocita-commerciale-verilator.csv`; Verilator a un thread sul nostro Gemmini 16×16, MISURATO in `../luce-giro5-ia/RISULTATO.md` §4; i calcoli (`lab/rtl-fpga/obiettivo-uvm/paid_simulator.py`, uscita in `paid_simulator.txt`; rifatti in awk con `paid_simulator.awk`, stessi numeri).
- **Letto solo con lo strumento che riassume le pagine:** le condizioni di Synopsys, Siemens e EDA Playground, e il rapporto e la scheda di OpenTitan. Gli originali non si scaricano da qui. Non è un parere legale. Per Siemens ho letto la V8.0; esiste una V8.2, non confrontata.
- **Verificato, 24/12 sera:** i conti sui tempi pubblici di OpenTitan, in due programmi uguali.
- **NON verificato:** quanto pesa il banco UVM di OpenTitan; la nostra velocità su quel chip; la nostra velocità su una FPGA vera; la velocità di un simulatore a pagamento sui nostri chip; quale simulatore abbia usato NVIDIA; le condizioni di Cadence (Xcelium) e di una licenza VCS comprata fuori dal cloud; se la prova di Synopsys Cloud comprende VCS.

## Decisione di Mirco (24/12/2026): il concorrente è VCS
I dati del repository vanno nella stessa direzione: su 280 aziende, 83 nominano UVM o un simulatore a pagamento senza Verilator, 18 nominano Verilator (`../mercato/MERCATO.md` §3). Il numero che conta è quindi quello contro VCS: 5 volte su otto FPGA, circa 2,5 su una (`COSTO-CLIENTE.md` §1).

## Un dato vero di VCS su un chip intero con il suo banco UVM
OpenTitan, un chip aperto, pubblica i tempi delle sue prove fatte con VCS ([rapporto dell'8/2/2025](https://reports.opentitan.org/hw/top_earlgrey/dv/latest/report.html)). Il chip Earl Grey ha un clock principale di 100 MHz ([scheda](https://opentitan.org/book/hw/top_earlgrey/doc/specification.html)).

- **I test più lunghi durano da 1,6 a 5,8 ore.** Uno a clock ridotto, escluso dal conto, ne dura 6,0; altre 18 corse sono state fermate per tempo scaduto.
- **VCS fa 276-999 cicli al secondo, mediana 309**, chip e banco UVM insieme, su 26 test (`lab/rtl-fpga/obiettivo-uvm/vcs_public.py`, rifatto in awk). La mediana è bassa perché 15 sono avvii dalla ROM (mediana 299); gli altri 11 hanno mediana 574. I test più corti vanno più veloci.
- **Noi su quel chip non siamo stimati:** il nostro traduttore non lo legge ancora, e ha più clock, che il motore non fa ancora (U6 di `../PIANO-v4.md`). La tabella usa velocità ipotetiche del motore, scambio con il computer compreso, contro la mediana di 574:

| Se il motore fa | Guadagno sulla corsa, banco al 20% | Banco al 50% |
| --- | --- | --- |
| 5 kHz | 3,2×; 5,2× con i pacchetti | 1,6×; 2,6× |
| 20 kHz | 4,4×; 10,8× | 1,9×; 4,1× |
| 64 kHz | 4,8×; 14,4× | 2,0×; 4,7× |

"Con i pacchetti" vuol dire banco 4 volte più leggero, per noi e per VCS: è un'ipotesi. La tabella conta solo la corsa. La compilazione è a parte, e nei test da 2 ore pesa molto; le soglie di `COSTO-CLIENTE.md` la contano già. **Primo dato misurato (24/12 sera, `../uvm-packets/RISULTATI.md`):** con 22 agenti il banco di oggi, corretto, costa 17,1 µs per ciclo; con i pacchetti il lavoro di UVM costa 0,8-1,8 µs (da circa 10 a 20 volte meno), o 10,5 con la regola prudente (1,6 volte meno). Con il motore a 5,5× il 4× contro Verilator si raggiunge nel primo caso, non è provato nel secondo. Il banco è misurato in Verilator e portato su lr10 come stima, senza il motore vero.

**Che cosa vuol dire:** contano il peso del banco e la velocità del motore.
- Senza pacchetti, con un banco al 20% o più, 5 volte non si raggiunge con nessun motore.
- Con i pacchetti e un banco al 20% si raggiunge se il motore fa almeno 2,6 kHz sulla mediana di tutti, 4,8 su quella dei test non ROM, 8,3 sul test più veloce.
- Con un banco al 50% no: 5 è il tetto anche con un motore infinito. I pochi casi pubblici di banco pesano dal 45% in su (`COSTO-CLIENTE.md` §3).
- 5 volte però vale per test da 4 a 8 ore, e 24 di queste 26 prove durano meno di 4 ore. A 2,25 ore, la metà esatta, su 8 FPGA ne servono 6,3-7,0: con i pacchetti e un banco al 20%, circa 8 kHz sulla mediana dei test non ROM. Su una FPGA ne bastano 3,1-3,4. Quante FPGA servano per questo chip non si sa.

**Limiti:** un chip solo; macchina, carico e numero di core non dichiarati; VCS raccoglieva anche la copertura, che lo rallenta e che il cliente vorrà pure da noi; quanto pesa il banco non è scritto. I cicli sono contati a 100 MHz fissi: è un massimo, perché all'avvio e in alcuni test il clock è più lento. Le ore sono della corsa più lunga di ogni test e sono il tempo di CPU dichiarato da VCS (codice di OpenTitan, `util/dvsim`, letto dal revisore), senza compilazione né coda. Rapporto letto con lo strumento che riassume le pagine.

## Gli altri dati pubblici, sul solo chip
**Non bastano per dire quanto siamo più veloci.** Sul chip Gemmini 16×16 (una FPGA, solo chip, senza banco UVM):

| Dato | Velocità |
| --- | --- |
| Noi, STIMATO (3.368 cicli a 250 MHz, `../gemmini/RISULTATI-GEMMINI.md` L6) | 74 kHz |
| Verilator a un thread, MISURATO | 44-51 kHz: noi 1,5-1,7 volte |
| A pagamento, con i rapporti di GEM su Gemmini (2,11-5,20 volte Verilator) | 93-265 kHz: noi 0,28-0,80 volte, cioè più lenti |
| A pagamento, con i rapporti di Snyder, su un altro chip (0,23-0,42) | 10-21 kHz: noi 3,5-7,3 volte |

La soglia per vendere su una FPGA è 2,3-2,5 volte, su otto è 5 (`COSTO-CLIENTE.md` §1). La soglia conta anche il banco UVM, la tabella no. Con i rapporti di Snyder e un banco non alleggerito, 3,5-7,3 diventa 2,3-3,2 se il banco pesa il 20% e 1,6-1,8 se pesa il 50% (STIMATO). La risposta dipende quindi dalla fonte e dal peso del banco. Sui chip grandi vale lo stesso: `../mercato/MERCATO.md` §6, con il motore al traguardo di 3× Verilator e il banco compreso, stima 0,76-3,36 volte per un chip come OpenPiton a 8 core e 5,2-11,5 per uno come lr10 con la media di GEM (4,6-9,8 con la velocità stimata in fase 2).

I kHz di GEM non si confrontano con i nostri: il loro Verilator fa 2,5 kHz su Gemmini e il nostro 44-51, quindi il chip, il test o la macchina sono diversi. Si confrontano solo i rapporti.

## Perché non basta una licenza
| Strada | Esito |
| --- | --- |
| Comprare o provare una licenza | sconsigliato. Synopsys Cloud vieta l'uso "for benchmarking purposes" e per un prodotto concorrente ([condizioni](https://www.synopsys.com/cloud/service-agreement.html), §9.3.5 e §9.3.7). Il portale di prova serve solo a "deciding whether to purchase a license" ([condizioni](https://evalportal.synopsys.com/Account/TermsConditions)). Siemens vieta l'uso per un prodotto concorrente e considera riservati i confronti ([EULA V8.0](https://www.plm.automation.siemens.com/media/global/en/EULA-V8-0-online-EDA-ST-PN248002_FINAL_tcm27-94514.pdf), §3.3b e §8.1) |
| EDA Playground | 60 secondi e 100 MB per corsa ([FAQ](https://eda-playground.readthedocs.io/en/latest/faq.html)): inutile per un chip grande |
| Versioni gratis (Questa Starter, DSim) | non bastano: Questa Starter è rallentata apposta e ha un massimo di 5.000 istanze ([Altera](https://www.intel.com/content/www/us/en/docs/programmable/730191/25-3/comparing-simulator-versions.html)); DSim gratis era supportato fino al 1/9/2026 (`../mercato/MERCATO.md` §7) |
| Rifare i chip di GEM | solo in parte: il loro OpenPiton è un progetto interno di NVIDIA, e le configurazioni degli altri non sono scritte |
| Simulatore di AMD (xsim) | gratis: prova che il collegamento funziona, non dice la velocità di VCS |

## Condizione di lancio con UVM (sì di Mirco, 24/12/2026, 18:50)
**5 volte VCS sulla corsa, banco UVM compreso e compilazione esclusa, su un chip grande.** La compilazione è già contata nella soglia. Dal lancio al risultato, con la compilazione di lr10, sono circa 2,7 volte a 4 ore e 3,5 a 8 ore: al cliente si dicono tutti e due i numeri. Sostituisce il 2,45× contro Verilator. Vale per 8 FPGA, test da 4 a 8 ore, una corsa per compilazione, a 23 $/h. Fuori da qui la soglia cambia: circa 7-8 volte a 2 ore, 5-6 a 10 ore, 10-12 a 24 ore; su una FPGA, con test da 4 ore, 2,3-2,4 volte. VCS vuol dire il più veloce che il cliente può usare: a 1 core o su più core con HyperSim, con il banco di oggi o con gli stessi pacchetti nostri.

Sono due passaggi:
1. **Per andare da un cliente:** 4 volte il miglior Verilator, banco UVM compreso, misurato da noi su FPGA vera. Sotto il 4× non ci presentiamo.
2. **Per vendere sul chip grande:** 5 volte VCS, banco compreso, misurate da lui, in privato, se la sua licenza lo permette. Se non lo permette il 5× resta non provato: non si vende, e decide Mirco.

Fra i due passaggi (deciso da Claude, da rivedere): se il cliente può darci i suoi tempi e il peso del suo banco, facciamo prima il conto in casa. Se non dà 5×, la prova non si propone.

Che cosa controllare prima, in quest'ordine:
1. la nostra velocità su una FPGA vera;
2. quanto pesa un banco UVM e quanto lo alleggeriscono i pacchetti;
3. il collegamento con xsim (P2 di `../PIANO-v4.md`);
4. OpenTitan: far leggere il chip al traduttore, far girare gli stessi programmi e confrontare con le ore pubblicate. Quelle ore comprendono banco e copertura, quindi il rapporto è un massimo, non il nostro vantaggio.

**Limite:** oggi non si può dire nemmeno "più veloci di Verilator": prima serve la misura su FPGA, contro il Verilator più veloce. Dopo quella misura, senza una licenza, si può dire "battuto Verilator", mai "battuto VCS" (`../PIANO-v4.md` §2).

**Attenzione al piano:** P3 (`../PIANO-v4.md`) prevede di misurare una volta VCS, Xcelium o Questa con una licenza. Con le condizioni lette (Synopsys Cloud, prova Synopsys, Siemens) non si fa senza un permesso scritto del venditore. Quelle di Cadence (Xcelium) e di una licenza VCS comprata fuori dal cloud non le abbiamo lette: prima di P3 si leggono. Se non arriva, "battuto VCS" (obiettivo 2) può dirlo solo un cliente, se il suo contratto lo permette. Decide Mirco.

## Revisione
| Giro | gstack `plan-ceo-review` | Revisore esterno |
| --- | --- | --- |
| 1 | 1 critico, 2 alti, 3 medi, 2 bassi (`gstack/15-plan-ceo-review-velocita-a-pagamento.md`) | 0 critici, 2 alti, 3 medi, 1 basso (`gstack/16-revisore-esterno-velocita-a-pagamento.md`) |
| 2 | revisore nuovo con la skill `review`: 0 critici, 1 alto, 3 medi, 5 bassi (`gstack/17-rilettura-velocita-a-pagamento-giro2.md`) | corretti tutti |
| 3 | – | revisore nuovo, **PULITO**: 0 critici, 0 alti, 1 medio, 4 bassi (`gstack/18-rilettura-velocita-a-pagamento-giro3.md`), corretti con il suo testo |
| 4 (dopo la decisione su VCS) | 0 critici, 2 alti, 4 medi, 2 bassi (`gstack/19-plan-ceo-review-vcs.md`) | 0 critici, 1 alto, 1 medio, 3 bassi (`gstack/20-revisore-esterno-vcs.md`); corretti tutti |
| 5 | – | revisore nuovo, **PULITO**: 0 critici, 0 alti, 2 medi, 3 bassi (`gstack/21-rilettura-vcs-giro2.md`), corretti con il suo testo |

Il critico: la prima versione confrontava i nostri kHz con quelli di GEM e trovava 5,6-14,3 volte. Era sbagliato, ora si usano i rapporti.
