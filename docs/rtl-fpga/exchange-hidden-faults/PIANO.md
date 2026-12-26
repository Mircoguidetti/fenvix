# I 106 guasti che lo scambio nasconde: piano corto (26/12/2026)

**Che cosa si fa:** per ognuno dei 106 guasti dello scambio e del core che i 24 programmi di `f2-exchange-prep` non mostrano, si dice con una corsa che danno fa; poi si scrivono prove nuove che li vedano con **una sola FPGA vera** fra FPGA finte. Costo 0 €, nessuna macchina GitHub finora. Incarico: `../lavori-lanciabili/CONTROLLO-26-12-scambio-host.md`, §1.

**Cosa vendiamo e a chi:** ore di simulazione di chip più veloci di Verilator, a startup di chip. Qui nessun numero di mercato.

## Cosa ha verificato / cosa NON ha verificato
- Verificato (letto): il circuito (`core-v4/rtl`, `scambio-pcim/rtl`), i 106 nomi e le modifiche, la ripetizione di oggi, il contratto `SCAMBIO.md`, il documento del guscio AWS (commit c0671419: errori SLVERR, limiti).
- Non verificato finché non gira: tutte le previsioni del §3. La classe di ogni guasto la decide la corsa, non questa tabella.
- Mai verificabile qui: una FPGA vera. Le prove girano su un'FPGA simulata (Verilator) messa al posto di quella vera.

## 1. Il banco
`board.py` e `bench/board.cpp`, nella cartella nuova `lab/rtl-fpga/exchange-hidden-faults/`. Il banco C++ include quello di `f2-exchange-prep` senza cambiarlo e aggiunge solo quello che un programma sul computer della scheda può fare davvero:

| cosa | sulla scheda vera |
|---|---|
| leggere e scrivere la porta dell'host del core, anche in corsa | registri attraverso il guscio |
| leggere e scrivere i registri dello scambio, anche accesi | registri attraverso il guscio |
| scrivere e leggere righe e campanelli nelle pagine | memoria del computer |
| aspettare; reset dei core; spegnere e riaccendere | come oggi |

Le FPGA finte sono in Python (`party.py`): dicono la verità, oppure sbagliano in un modo scelto (intestazioni, campanelli, crediti, testa tenuta indietro). Le prove non guardano mai dentro il circuito. Quando serve qualcosa che solo il guscio può dare (SLVERR, attese del bus) la prova lo dice nel nome: `bus_...`.

Il testo dei guasti viene sempre da `all_faults()`. Gli attesi vengono dal modello C++ del core, con `Recorded` di `f2-exchange-prep`.

**Limite da scrivere nei risultati:** le stesse prove si possono portare sulla scheda, ma il collegamento con la scheda vera qui non si scrive.

## 2. Come si decide la classe
Ogni prova (`drill`) finisce in uno di questi modi, deciso dal programma:
- **silenzioso**: un valore, un numero di lotto o lo stato finale è diverso dall'atteso e nessun registro d'errore è acceso;
- **tace**: l'FPGA doveva accendere un errore, rifiutare un comando o dire "non ho finito", e non lo fa;
- **si ferma o segnala**: la corsa si blocca o si accende un errore;
- **tempi**: valori e ordine giusti, cambia quando succede;
- **niente**: nemmeno i segnali in uscita cambiano, ciclo per ciclo (confronto con il circuito giusto, stesso seme).

Un guasto prende la classe **peggiore** vista in una corsa. Per "tempi" e "niente" servono la ragione dal circuito e una prova fatta apposta per smentirla; se una delle due manca si scrive **dubbio**.

## 3. Le prove nuove, per ingrediente
| prova | che cosa fa | guasti che dovrebbe vedere |
|---|---|---|
| comandi in corsa | scritture e letture proibite, errori spenti uno a uno, registri riletti | porta dell'host (9) |
| programmi sbagliati | scontri x e y, due arrivi, coda vuota, piena, a secco, NOP oltre la fine, lotto oltre Q | errori muti (9) |
| partenze strane | j dispari, j vicino a 2^32, ingressi fermi, 65.541 Vcycle, parola di fermata riletta | 6 |
| messaggi sbagliati con CRC giusto | firma, mittente, 17 crediti, più lungo del campanello, campanello di altra sessione, testa e coda impossibili | 7 |
| registri proibiti | scritti da acceso; riacceso prima di `stopped`; partecipante spento o se stesso | 9 |
| anello pieno | la finta legge ma non restituisce la testa: messaggi, crediti e buffer al limite | 7 |
| lotti rotti a metà | macchina ferma a metà lotto, tabella delle partenze riscritta, scambio spento e riacceso, crediti falsi che fanno girare la coda | 9 |
| ripartenza subito | avvio scritto appena la macchina è ferma, con consegne, raccolta e crediti ancora in giro | 8 |
| `idle` e `stopped` | si legge lo stato mentre qualcosa è ancora in giro; si spegne quando dice `idle` e si conta | 9 |
| periodi corti | migliaia di Vcycle corti con arrivi a fasi diverse; code che finiscono a ogni distanza dalla fine | coincidenze (7) |
| contatori e tempi | registri 19 e 23, cadenza e attesa a 65.535 contro l'orologio, un lotto bloccato non ferma i crediti degli altri | solo più lenti (13) |
| errore 6 | messaggio che resta sbagliato 3 ms, e uno rimesso a posto con poi silenzio | 2 |
| `bus_...` | SLVERR, WLAST, scritture senza limite | 7 |

**Eccezioni previste** (nessuno può provocarle su una FPGA vera): i tre SLVERR "creduti", perché chi risponde SLVERR con dati giusti può essere solo il guscio. BRESP e RRESP ignorati invece forse si possono provocare: il documento AWS dice che il guscio risponde SLVERR se il *bus master* della scheda è spento.

## 4. Controlli
1. Ogni prova passa sul circuito giusto, con ogni FPGA al posto di quella vera e partendo dalle corse 65.527 e 32.759.
2. Ogni prova ha un ingrediente che si può togliere; senza, il guasto non si deve più vedere. Uno per gruppo.
3. `check.py` si ferma se un guasto dei 106 non ha riga, se la classe non viene da una corsa salvata, o se un guasto "silenzioso" o "tace" non ha una prova né un motivo di eccezione.
4. Alla fine tutto rifatto sul circuito che c'è allora su `claude/agenti`.
5. Per ogni programma nuovo è scritto di che misure ha bisogno (`needs`), così small-cl può rifarlo.

## 5. Ordine
Banco; prove sui valori silenziosi; errori muti; il resto; tabella; controlli; revisioni; `RISULTATI.md`. Si salva sul ramo dopo ogni gruppo. `not_shown.txt` non si tocca. Se si trova un difetto vero del circuito: si riproduce, si scrive e si dice subito, senza correggerlo qui.
