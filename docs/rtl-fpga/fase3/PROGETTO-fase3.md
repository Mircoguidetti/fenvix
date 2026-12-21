# Fase 3, parte gratis: core del motore in RTL (ISA v2) provato con Verilator, più N1 (21/12/2026)

Richiesta: Mirco, 21/12 12:07 UTC, nel progetto ("Sì, i due thread non si sovrappongono... Puoi farli partire"), con
il punto da chiarire che il modello C++, il compilatore e il modello di riferimento sono ancora all'ISA v1: il modello
si porta alla v2 **con una copia in `lab/rtl-fpga/fase3/`**, senza toccare l'originale. Costo 0 €, su questa macchina
(4 core, 15 GB). Niente sintesi (se serve, mi fermo e chiedo). Scrivo solo in `lab/rtl-fpga/fase3/` e
`docs/rtl-fpga/fase3/`; non tocco `n5-clock`, né i file di motore, compilatore o interprete.

**Cosa vendiamo e a chi (`PIANO-v4.md` §2):** ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup
di chip (RISC-V, IA) che usano Verilator e non comprano emulatori. Qui non ci sono numeri di mercato: solo il core.

Etichette: MISURATO (misurato da noi), STIMATO (calcolo o giudizio nostro), RIPORTATO (altro file del repo o fonte
terza), DICHIARATO (detto da un venditore o da una macchina, non controllato).

## 1. Cosa esiste già (cercato nel repo prima di proporre)

| Cosa | File | Come lo uso |
| --- | --- | --- |
| Contratto ISA v2 (banco diviso, Rn = 256) | `docs/rtl-fpga/contratti/ISA.md`, `isa.csv` | il core lo esegue; non lo cambio (padrone: fase 2, cambio v2 fatto da N4) |
| Banco dei registri diviso, scelto e provato | `lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v` (4 RAMB36 + rete in LUTRAM, 799.992 letture uguali al modello, RIPORTATO da `n4-memoria/BANCO-DIVISO.md`) | lo uso così com'è, dal suo posto, senza copiarlo né cambiarlo |
| Memoria del core: O7 (lr10 sta in 64 KiB), O8 (memoria dati solo in 1 core su N, sì di Mirco 18/12), O5 (programma condiviso: no per ora) | `docs/rtl-fpga/n4-memoria/N4-MEMORIA.md`, `RISULTATI-A4-A2.md` | W resta ≤ 32.768 parole (2 URAM); memoria dati come parametro per core (O8), programma uno per core (O5 no) |
| Modello Python di riferimento v1 | `lab/rtl-fpga/fase2/motore/modello_rif.py`, `isa.py`, prove in `motore/test/` (27 prove, 67 guasti) | copia in `fase3/modello/` e porta alla v2 |
| Modello C++ v1 (controllato + veloce) | `lab/rtl-fpga/fase2/modello/motore.cpp`, `veloce.py`, `esporta.py`, `corri.cpp`, prove in `modello/test/` | copia in `fase3/modello/` e porta alla v2; aggiungo la traccia degli effetti ciclo per ciclo |
| Compilatore v1 (scrive `isa` = 1; sceglie i registri dei `SEND` senza guardare la parte) | `lab/rtl-fpga/fase2/compilatore/` (`calendario._alloca` r. 278-320) | usato da fuori, non cambiato: un file mio sostituisce, solo nel mio processo, la scelta dei registri con una a due parti (§3, P2) |
| Programmi veri e banchi | `fase2/modello/prova_pico_cpp.py`, `prova_rocket_cpp.py`, `fase1/banco/`, `installa.sh` | PicoRV32 (k 4, VCPL 635, RIPORTATO da `fase2/risultati/t8-pico-oggi.txt`) e Rocket piccolo (k 8, toro 3×3, RIPORTATO da `fase2/risultati/m-gen.txt`) |
| Parole strette (CPU, giro 5) | `docs/rtl-fpga/luce-giro5-ia/RISULTATO-parole-strette.md` | è un lavoro sulla CPU, non sul core FPGA: non lo rifaccio e non serve qui |
| N1 descritto | `docs/rtl-fpga/controllo-piano/CONTROLLO.md` §N1 (2,5-4 g) | lo faccio in questo thread |
| Core RTL del motore | **non esiste** (cercato: nessun `.v`/`.sv` del core in `lab/rtl-fpga/`, nessun `CL.md`) | lo scrivo |

## 2. Cosa vuol dire "stessi risultati del modello, ciclo per ciclo"

Due confronti, tutti e due a ogni corsa:
1. **Ogni ciclo del core:** il core RTL scrive una traccia di ogni effetto (registro della pipeline, arrivo di un
   `SEND`, scrittura in memoria, casella di `XSEND`) con il ciclo in cui diventa visibile; la copia v2 del modello C++
   scrive la stessa traccia. Devono essere uguali riga per riga, ciclo compreso.
2. **Ogni Vcycle:** a fine Vcycle l'host legge con N1 **tutto** lo stato di ogni core (V e C dei 2.048 registri, le W
   parole di memoria) e lo confronta con il modello. Così N1 si prova insieme al core.

Il core RTL non controlla le regole strette (ISA §2 punto 5): si provano solo programmi che il modello v2 accetta. Un
programma sbagliato lo ferma il modello, non il core.

## 3. Le parti del lavoro, stima da senior e piano B

Stime STIMATE, in giorni di lavoro di un ingegnere senior (come `PIANO-v4.md`). Il piano dava 10,5 g per "core in RTL
provato con Verilator" e 2,5-4 g per N1; la porta del modello alla v2 è nuova (non c'era perché il core doveva nascere
sulla v1).

| Parte | Cosa | Stima | Motivo | Piano B |
| --- | --- | --- | --- | --- |
| P0 | Strumenti da `installa.sh` (Verilator 5.054 da sorgente, CIRCT, KaHyPar), gstack | 0,5 g | macchina nuova (regola della sezione 5) | se una versione non si scarica: la stessa da un'altra fonte con lo sha256 fissato, chiedendo prima |
| P1 | Copia v2 dei modelli: `isa` = 2 e `Rn` nel file; regola v2 (pipeline solo sotto R − Rn, `SEND` solo sopra) nel Python e nel C++ (modo controllato); traccia degli effetti nel C++; prove v1 ricopiate su tutti e due + prove e guasti della regola nuova | 1,5 g | il cambio è piccolo (una regola, un parametro), il grosso sono le prove e il C++ in due modi | la v2 cambia solo una regola, non la semantica: il modello v1 originale esegue un programma v2 uguale; si confronta con quello (campo `isa` riscritto in una copia del file) e la regola v2 la controlla un programma a parte |
| P2 | Programmi v2 veri: file mio che usa il compilatore da fuori e sostituisce solo nel suo processo `calendario._registri` con una scansione lineare a due parti (valori della pipeline e padroni sotto 1.792; arrivi dei `SEND` e copie dello stato sopra); prova: stesso VCPL di oggi, modello v2 uguale all'interprete su PicoRV32 e Rocket piccolo | 1 g | l'allocatore di oggi è una funzione sola (`calendario.py` r. 278-320); la regola nuova non sposta il calendario | se un core non sta nelle due parti: k più alto; se no, programmi v1 riscritti da un rinomina-registri statico sul file (più lento da scrivere, +1 g) |
| P3 | Core RTL: lettura delle istruzioni con una piccola coda (per i `NOP #n`), decodifica, 26 istruzioni (somme e catene, prodotti, logica, spostamenti, fette, confronti, scelta, `LUT` con la tabella da 32 voci), memoria locale (`LLD`/`LST` con predicato), banco N4, uscita dei `SEND` al ciclo t + L, rete del toro senza code (il compilatore garantisce un messaggio per collegamento e un arrivo per core per ciclo), buffer degli `XSEND`, macchina NX × NY con il contatore del Vcycle | 4 g | un core in ordine senza salti e senza blocchi, con L fisso: semplice ma con molte istruzioni; la rete senza arbitri è piccola | se L = 14 non basta a qualche unità in simulazione (non succede: il prodotto e la URAM vogliono 3-4 stadi, STIMATO), L è un parametro; la frequenza si vede solo con la sintesi (fase 3 a pagamento) |
| P4 | Banco Verilator in C++: carica il `.fnxp` con la porta dell'host, corre i Vcycle, scrive la traccia, legge lo stato; confronto con la copia v2 del modello C++; prove dirette per ogni istruzione e valori limite; generatore di programmi v2 a caso **validi** (filtrati dal modello v2), da 1 a 16 core, L e toro diversi | 3 g | il banco è la parte che trova gli errori; programmi a caso validi coprono tempi e rete che le prove dirette non vedono | se il banco C++ è lento da scrivere, il primo giro passa da Python con `ctypes` (più lento, stesse prove) |
| P5 | Chip veri sul core RTL: PicoRV32 con il firmware intero (fino a "ok", 621.533 cicli RTL, RIPORTATO dalla fase 1) e Rocket piccolo (24.000 cicli come la fase 1, o quanti ne bastano in tempo); stato uguale al modello v2 e all'interprete | 1 g | i programmi veri hanno forme (catene lunghe, molti `SEND`) che il caso non genera | se Rocket è troppo lento in Verilator: meno cicli (dichiarato) e Verilator a più thread (`verilator-veloce/`) |
| P6 | N1: porta dell'host (fra due Vcycle, a motore fermo) su registri V e C, memoria locale, programma, tabella delle funzioni; un comando a motore in corsa non fa niente e accende un errore leggibile; prove: lettura di tutto lo stato uguale al modello, scrittura e rilettura, fotografia ripristinata e corsa uguale; testo della regola per l'ISA e bozza della voce in `CL.md` (in `docs/rtl-fpga/fase3/`, da passare al padrone) | 2,5 g | `CONTROLLO.md` §N1 stima 2,5-4 g; la parte bassa perché il caricamento del programma (P4) usa già la stessa porta | se la URAM non ha una porta libera: l'host usa le stesse porte del core con un selettore, solo a motore fermo (è già il progetto qui, nessuna porta in più); se anche questo non va, il programma di "scarico" con `XSEND` di `CONTROLLO.md` §N1 |
| P7 | Guasti messi apposta nel core RTL (uno per istruzione, rete, tempi, memoria, porta dell'host), tutti presi dalle prove | 1 g | regola del progetto: nessuna prova senza un errore che prenderebbe | se un guasto non è preso: prova nuova, poi di nuovo tutti |
| P8 | gstack (`plan-eng-review` su questo piano, `review` completa sul codice) e revisore esterno, giri fino a PULITO | 2,5 g | come `PIANO-v4.md` fase 3 | — |
| **Totale** | | **17,5 g, 0 €** (STIMATO) | | |

Il controllo delle stime (`PIANO-v4.md` §5, ±30%) vale parte per parte. Nei lavori di questo progetto fatti da Claude
la durata vera è stata molto più corta della stima da senior (per esempio 3 g stimati e 2,5 ore fatte,
`luce-giro5-ia/RISULTATO-parole-strette.md`, RIPORTATO): se succede anche qui, il codice si rivede da capo con la
`review` completa e il revisore esterno prima di chiuderlo, come dice la regola.

**Ordine:** P0 → P1 → P2 (in parallelo con l'inizio di P3) → P3 → P4 → P5 → P6 → P7 → P8. Dopo ogni parte: commit e push
su `claude/agenti`.

## 4. Scelte del core (deciso da Claude, da rivedere)

- **Tempi uguali all'ISA, senza blocchi.** Un'istruzione emessa al ciclo t legge i registri al ciclo t; il risultato
  entra nel banco al ciclo t + L − 1, quindi è visibile dal ciclo t + L (il banco N4 legge il valore vecchio nello
  stesso ciclo della scrittura). Un `SEND` esce dal core al ciclo t + L e fa un salto per ciclo: arriva al ciclo
  t + L + h e scrive la parte della rete in quel ciclo, visibile da t + L + h + 1. `LST` scrive al ciclo t + L − 1.
  `LLD` legge la memoria qualche ciclo dopo t: con un programma valido è lo stesso valore (una `LST` che cambiasse
  quell'indirizzo in quei cicli sarebbe in volo al ciclo t, che è un errore per ISA §2).
- **Rete senza code né arbitri:** in ogni nodo il collegamento x prende il messaggio nuovo o quello che arriva da x − 1
  e deve ancora andare in x; il collegamento y quello che ha finito x; l'arrivo al più uno. Il compilatore garantisce
  che non ci siano scontri (ISA §4); il banco lo controlla in simulazione con un'asserzione.
- **`XSEND`:** ogni core mette i suoi valori in un buffer in ordine di emissione; l'host li legge fra due Vcycle e sa
  dal programma a quale casella va ognuno. Con 1 FPGA (fase 3) non ce ne sono; si provano con due macchine nel banco.
- **Porta dell'host (N1):** a motore fermo l'host usa le porte che il core ha già (scrittura della pipeline per i
  registri 0-1.791, scrittura della rete per 1.792-2.047, una porta di lettura, le porte della memoria e del programma).
  Nessuna porta in più sulle URAM.
- **Parametri:** R = 2.048, Rn = 256, L = 14, W, P = 4.096, NX, NY come nel contratto; la memoria dati per core è un
  parametro (O8: un core senza memoria non ha la URAM).

## 5. Cosa NON è in questo lavoro

- Sintesi (frequenza, LUT, BRAM veri), shell F2, DMA, simulazione con il kit AWS: fase 3 a pagamento, con il sì di Mirco.
- La "parte 2" del giro di N Vcycle nel core (`PIANO-v4.md` fase 3): serve prima la regola `isa` = 3 dal padrone
  dell'ISA. La propongo a Mirco alla fine, con il core pronto.
- Il compilatore portato alla v2 per davvero: lavoro a parte (ISA §9). Il file di P2 è uno strumento di prova, dichiarato.
- O8 nel compilatore e nell'ISA (W per core): il core lo regge come parametro, il resto è lavoro a parte.

## 6. Revisione

(qui la tabella dei giri: gstack `plan-eng-review` sul piano, poi `review` completa sul codice, revisore esterno
nuovo a ogni giro)
