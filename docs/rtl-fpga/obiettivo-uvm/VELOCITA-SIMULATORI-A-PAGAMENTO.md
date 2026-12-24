# Come sapere quanto va un simulatore a pagamento prima di andare da un cliente

Domanda di Mirco (24/12/2026): non si può andare dal cliente e scoprire lì che il suo VCS va più veloce di noi. Come si misura prima, senza comprare licenze?

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i numeri di GEM salvati in `lab/rtl-fpga/mercato/dati/velocita-commerciale-verilator.csv`; Verilator a un thread sul nostro Gemmini 16×16, MISURATO in `../luce-giro5-ia/RISULTATO.md` §4; i calcoli (`lab/rtl-fpga/obiettivo-uvm/paid_simulator.py`, uscita in `paid_simulator.txt`; rifatti in awk con `paid_simulator.awk`, stessi numeri).
- **Letto solo con lo strumento che riassume le pagine:** le condizioni di Synopsys, Siemens e EDA Playground. Gli originali non si scaricano da qui. Non è un parere legale. Per Siemens ho letto la V8.0; esiste una V8.2, non confrontata.
- **NON verificato:** la nostra velocità su una FPGA vera; la velocità di un simulatore a pagamento sui nostri chip; quale simulatore abbia usato NVIDIA; le condizioni di Cadence (Xcelium) e di una licenza VCS comprata fuori dal cloud; se la prova di Synopsys Cloud comprende VCS.

## Risposta
**Oggi non lo sappiamo, e i dati pubblici non bastano per saperlo.** Sul chip Gemmini 16×16 (una FPGA, solo chip, senza banco UVM):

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

## Proposta (deciso da Claude, da rivedere; la scelta del cliente è di Mirco)
Prima di parlare con un cliente si controllano quattro cose:
1. la nostra velocità su una FPGA vera;
2. quanto andiamo più di Verilator su chip pubblici grandi, banco compreso (4 volte);
3. quanto pesa il banco UVM;
4. solo per chi paga un simulatore: che il collegamento funzioni con xsim (P2 di `../PIANO-v4.md`).

**Il lancio parte da chi usa Verilator.** Con chi paga VCS, Xcelium o Questa niente gara dal vivo: il cliente dice quanto dura il suo test e quanto pesa il banco, se la sua licenza lo permette; noi calcoliamo in casa la nostra velocità sul suo tipo di chip; sotto la soglia della sua taglia non ci presentiamo. Sopra, il confronto lo fa il cliente in privato, se la sua licenza lo permette.

**Limite:** oggi non si può dire nemmeno "più veloci di Verilator": prima serve la misura su FPGA, contro il Verilator più veloce. Dopo quella misura, senza una licenza, si può dire "battuto Verilator", mai "battuto VCS" (`../PIANO-v4.md` §2).

**Attenzione al piano:** P3 (`../PIANO-v4.md`) prevede di misurare una volta VCS, Xcelium o Questa con una licenza. Con le condizioni lette (Synopsys Cloud, prova Synopsys, Siemens) non si fa senza un permesso scritto del venditore. Quelle di Cadence (Xcelium) e di una licenza VCS comprata fuori dal cloud non le abbiamo lette: prima di P3 si leggono. Se non arriva, "battuto VCS" (obiettivo 2) può dirlo solo un cliente, se il suo contratto lo permette. Decide Mirco.

## Revisione
| Giro | gstack `plan-ceo-review` | Revisore esterno |
| --- | --- | --- |
| 1 | 1 critico, 2 alti, 3 medi, 2 bassi (`gstack/15-plan-ceo-review-velocita-a-pagamento.md`) | 0 critici, 2 alti, 3 medi, 1 basso (`gstack/16-revisore-esterno-velocita-a-pagamento.md`) |
| 2 | revisore nuovo con la skill `review`: 0 critici, 1 alto, 3 medi, 5 bassi (`gstack/17-rilettura-velocita-a-pagamento-giro2.md`) | corretti tutti |
| 3 | – | revisore nuovo, **PULITO**: 0 critici, 0 alti, 1 medio, 4 bassi (`gstack/18-rilettura-velocita-a-pagamento-giro3.md`), corretti con il suo testo |

Il critico: la prima versione confrontava i nostri kHz con quelli di GEM e trovava 5,6-14,3 volte. Era sbagliato, ora si usano i rapporti.
