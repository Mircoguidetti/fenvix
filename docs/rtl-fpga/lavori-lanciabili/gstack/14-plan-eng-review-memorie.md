# plan-eng-review: riaprire le memorie riempite da file (24/12/2026)

gstack 1.114.1.0, commit 225af3000430, skill `plan-eng-review`, seguita a mano: script e Codex non installati. Oggetto: `../CONTROLLO-24-12-memorie.md`, ramo al commit c63cefc3, traduttore al commit 30076969.

## Scope
Quando e dove parte un solo lavoro, quello a cui Mirco ha detto sì. Stampa, fine del test e prove RISC-V fuori. Ambito accettato.

## Architecture
- Il contenuto iniziale attraversa tutta la catena, con padroni diversi: traduttore, contratti (versioni 2 e 0), interpreti, compilatore, modello. Darlo tutto a un thread di quelli in corso vuol dire toccare file di altri due.
- Il circuito non cambia: la porta dell'host scrive già le memorie a motore fermo.
- Scelta: una catena intera in copia, adesso, e innesto pezzo per pezzo dei padroni.
- Alternativa scartata: tutto al thread del traduttore quando chiude. Non ha una data, e l'errore silenzioso sta nel compilatore, non nel traduttore.
- Alternativa scartata: innesto subito. Il traduttore è alla sesta lettura del giro 12: codice nuovo la fa ricominciare.
- Alternativa scartata: aggiungere le memorie al convertitore di oggi. Lo usa UVM e va sostituito.

## Code quality
Copie dei file degli altri: doppione voluto e a termine. La consegna è una modifica per padrone, non la copia.

## Tests
Provato qui prima di decidere: 6 circuiti nei due traduttori e le letture anticipate con una memoria piena (`lab/rtl-fpga/lavori-lanciabili/memory_check/`). Le prove di chiusura vanno contro Verilator a ogni ciclo, più tre prove che devono fallire o fermarsi (5, 6, 7).

## Performance
Una memoria con contenuto oggi diventa registri: 5.129 operazioni invece di 1 a 32.768 bit. Tenerla come memoria è anche velocità.

## NOT in scope
Lanciare il lavoro, scrivere ai thread, cambiare contratto, W o tabella di marcia; memorie oltre 64 KiB divise fra core; O2.

## What already exists
`init_array` in `front/netlist.py` calcola già i contenuti iniziali e si ferma perché il formato non ha posto; `fnxrt_deposit` rifà i registri derivati; `m4_scrivi_mem` nel modello del core v4. Si riusano.

## Failure modes
| Guasto | Come si vede |
| --- | --- |
| Un programma vecchio ignora il contenuto iniziale | prova 6 |
| Prima lettura anticipata a 0 | prove 3 e 5 |
| File letto diversamente da Verilator | prova 1 |
| Immagine cambiata, valori vecchi nei registri anticipati | prova 4, con 2 FPGA |
| Memoria sparita perché nessuno la scrive | prova 2 |
| Il traduttore cambia e la modifica non entra | consegna 8: circuiti con esito atteso, da rifare dopo l'innesto |
| Innesto a metà, contenuto perso | il traduttore apre per ultimo; prova d'apertura |

## Corsie
| Lavoro | Cartella | Aspetta |
| --- | --- | --- |
| Memorie da file, in copia | `memory-images/` | niente |
| Innesto, pezzi 1-6 | quelle dei padroni | R2 per il primo, poi ognuno il suo |
| Apertura nel traduttore, pezzo 7 | `traduttore-radice/` | prova d'apertura passata |

Rivisto dopo i giri del revisore esterno: la catena ha più pezzi di quelli contati all'inizio, e l'ordine dell'innesto è rovesciato. Due cancelli: il traduttore apre per ultimo per le immagini scritte nel circuito, e chi carica un'immagine data da fuori la rifiuta se il programma non dichiara di saperla ricevere. L'ordine definitivo lo consegna il lavoro, con la sua revisione.
