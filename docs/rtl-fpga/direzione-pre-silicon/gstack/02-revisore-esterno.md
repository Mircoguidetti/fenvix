# Revisore esterno (istanze nuove di Claude, che ricevono solo i file e la domanda)

| Giro | Critici | Alti | Medi | Bassi | Verdetto |
| --- | --- | --- | --- | --- | --- |
| 1 | 0 | 3 | 7 | 7 | NON PULITO |
| 2 | 0 | 2 | 5 | 6 | NON PULITO |
| 3 | 0 | 1 | 5 | 7 | NON PULITO |
| 4 | 0 | 1 | 3 | 4 | NON PULITO |
| 5 | 0 | 0 | 5 | 6 | **PULITO** |

## Giro 1: che cosa ha trovato e che cosa è cambiato
| Gravità | Trovato | Esito |
| --- | --- | --- |
| alto | "banco normale = 4 volte" era il caso leggero (20%); i casi pubblici stanno sul 50% | corretto, con la tabella per 5,5, 4 e 2,8 volte |
| alto | mancava il limite di grandezza del nostro motore (18-28 milioni di porte); il miliardo di porte non è di chip AI | corretto |
| alto | il risparmio era di un test da 8 ore, i test di OpenTitan ne durano circa 2; contro Verilator siamo quasi pari; solo 12 banchi semplici | corretto: conto a 2,25 ore, e il pareggio è diventato il motivo contro |
| medio | memoria 140 MB e non 200; 110 kHz è un obiettivo; scambio nostro 112-316 kHz; vantaggio dei 42 minuti; prezzo VCS; stato vero del prodotto; parole difficili | corretti |
| basso | percentuale 33 e non 34, decine di MHz, fonti di Skymizer e S2C, SimpleMachines fuori dal conto, driver senza conto | corretti |

Conto nuovo nato dalla correzione: con dieci programmi per compilazione il risparmio su un test da 2,25 ore passa dal 24-28% al 53-55%.

## Giro 2
| Gravità | Trovato | Esito |
| --- | --- | --- |
| alto | il 53-55% vale solo per dieci attese separate; se i dieci programmi partono insieme con noi si spende di più | corretto: conto nuovo in due modi, tabella con i quattro casi nella risposta |
| alto | a 2,25 ore su 8 FPGA servono 6,3-7,0 volte per la nostra regola del terzo; a 5,5 non ci si arriva | corretto, scritto nella risposta |
| medio | due velocità diverse per OpenTitan; soglia 4 volte sbagliata e senza dire quando si misura; stato del traduttore; 140 MB rimasto a 200 in due punti; Verilator senza compilazione | corretti. Il fatto che cambia la scelta è diventato la stima O3, con le soglie del piano di OpenTitan |
| basso | "alle 9" non detto, 91 volte e non 100, HBM, stima sugli emulatori, frasi vecchie in gstack, 70 aziende senza fonte | corretti |

Dal suggerimento del revisore: il caso di una sola FPGA, il migliore per questa proposta (39-41% a 4 volte). Aggiunto e ricontato.

## Giro 3
| Gravità | Trovato | Esito |
| --- | --- | --- |
| alto | la soglia presa dal piano di OpenTitan vale per test da 4 ore con Verilator; i 26 test ne durano pochi minuti, e lì non conviene mai | corretto alla radice: la proposta diventa un criterio fra i test da 4-8 ore del piano, e la risposta dice che il test pubblico giusto non è stato trovato |
| medio | mancava il caso del banco leggero (4 volte); "una FPGA" con due grandezze; 140 MB sono di otto FPGA; capacità provata vecchia; test da 2 ore fuori dalla condizione di lancio | corretti; il conto della risposta ora è su 8 ore |
| basso | dieci programmi, FireSim, miliardo di porte, fonte degli emulatori, valuta, parole non spiegate | corretti |

## Giro 4
| Gravità | Trovato | Esito |
| --- | --- | --- |
| alto | "24 dei 26 sono così" confondeva i test con un programma (24) e quelli con il banco semplice (12) | corretto |
| medio | due test di OpenTitan stanno già fra 4 e 8 ore, uno solo per UVM; ipotesi dei pacchetti e soglia 5 volte VCS non dette nella risposta; 42 minuti di compilazione assenti dal §1 | corretti |
| basso | misure estese a test non misurati, prezzo degli emulatori, soldi del §3, parole | corretti |

## Giro 5: PULITO
| Gravità | Trovato | Esito |
| --- | --- | --- |
| medio | la tabella del risparmio mescolava VCS di oggi e VCS con i nostri pacchetti; "5,5 volte VCS" senza "se"; ore di VCS e di Verilator non alla pari; 8 FPGA nostre contro una sola dell'altro motore; costo dell'emulatore con l'obiettivo vecchio | corretti. La tabella ora ha una base sola, il VCS di oggi: numeri rifatti in Python e awk, uguali a quelli trovati dal revisore |
| basso | cliente e test confusi, candidato fuori dai 12, primo dato sui pacchetti, prezzo provvisorio, 43 aziende in tutti e due i gruppi, parole | corretti |

Queste ultime correzioni non sono state rilette da un sesto revisore: non toccano la scelta.

# Punti aperti: benchmark e valore dei mesi (`../PUNTI-APERTI.md`)

| Giro | Critici | Alti | Medi | Bassi | Verdetto |
| --- | --- | --- | --- | --- | --- |
| 1 | 0 | 2 | 6 | 7 | NON PULITO |
| 2 | 0 | 1 | 4 | 5 | NON PULITO |
| 3 | 0 | 0 | 4 | 5 | **PULITO** |

| Gravità | Trovato nel giro 1 | Esito |
| --- | --- | --- |
| alto | il "90% cost savings" di NeuReality riguarda il suo chip, non l'affitto dell'emulatore | tolto |
| alto | l'esempio dei chip a più blocchi è un caso in cui FireSim, gratis, è molto più veloce, e la tabella non lo diceva | corretto: riga FireSim, porte dei due chip, secondo bersaglio più stretto |
| medio | cicli di ResNet50 per blocco; modello dei tempi HBM non contato; VCS "più lento" non misurato; "nominare" non è "avere"; un mese di spesa non è un mese guadagnato; driver senza collegamento | corretti |
| basso | rapporto con il prezzo, ipotesi sulla memoria, segnali controllati, che cosa si costruirebbe, esempi non di startup AI, parole | corretti |

| Gravità | Trovato nel giro 2 | Esito |
| --- | --- | --- |
| alto | i 140 MB non valgono con i programmi che danno la nostra velocità: circa 40 MB in tutto e 5 per memoria | corretto in tutte le pagine, anche in RISPOSTA.md e DETTAGLI.md; la rete piccola intera passa da "sì" a "forse" |
| medio | Verilator a più thread quasi pari a noi; FireSim divide i chip e riusa i blocchi uguali; due fatti con azioni opposte; restrizione scritta come decisa da Mirco | corretti |
| basso | spesa e stipendi, giorni, prezzi, segnali che si muovono, passi | corretti |

Giro 3, PULITO. Corretti i 4 medi (dalla seconda prova siamo avanti a Verilator nel tempo ma non nel costo; 6-12 mesi dichiarati dai venditori; stipendio medio; secondo bersaglio scritto in un modo solo) e i bassi. Queste ultime correzioni non sono state rilette da un altro revisore: non toccano la scelta.
