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
| Memoria del core: O7 (lr10 così com'è non sta in 64 KiB; ci sta con la soluzione A, banco di prova a 64 KiB, confermata dalla corsa A4), O8 (memoria dati solo in 1 core su N, sì di Mirco 18/12), O5 (programma condiviso: no per ora) | `docs/rtl-fpga/n4-memoria/N4-MEMORIA.md`, `RISULTATI-A4-A2.md` | W resta ≤ 32.768 parole (2 URAM); memoria dati come parametro per core (O8), programma uno per core (O5 no) |
| Modello Python di riferimento v1 | `lab/rtl-fpga/fase2/motore/modello_rif.py`, `isa.py`, prove in `motore/test/` (27 prove, 67 guasti) | copia in `fase3/modello/` e porta alla v2 |
| Modello C++ v1 (controllato + veloce) | `lab/rtl-fpga/fase2/modello/motore.cpp`, `veloce.py`, `esporta.py`, `corri.cpp`, prove in `modello/test/` | copia in `fase3/modello/` e porta alla v2; aggiungo la traccia degli effetti ciclo per ciclo |
| Compilatore v1 (scrive `isa` = 1; sceglie i registri dei `SEND` senza guardare la parte) | `lab/rtl-fpga/fase2/compilatore/` (`calendario._alloca` r. 278-320) | usato da fuori, non cambiato: un file mio sostituisce, solo nel mio processo, la scelta dei registri con una a due parti (§3, P2) |
| Programmi veri e banchi | `fase2/modello/prova_pico_cpp.py`, `prova_rocket_cpp.py`, `fase1/banco/`, `installa.sh`, `installa-rocket.sh` | PicoRV32 e Rocket piccolo. I numeri dei file della fase 2 (PicoRV32 k 4 VCPL 635; Rocket k 64 VCPL 1.232, RIPORTATO da `t8-pico-oggi.txt` e `confronto-verilator-oggi.txt`) non valgono più per oggi: il convertitore lo sta cambiando il thread N5 (oggi PicoRV32 dà 1.991 operazioni, k 8, VCPL 587, RIPORTATO da `gstack/02-plan-eng-review-giro2.md` M1). In P2 e P5 scrivo per ogni corsa lo sha256 del FNX-IR, k e VCPL misurati |
| ALU dell'ISA in Verilog, con banco che confronta ogni scrittura e il suo ciclo e 9 guasti | `lab/rtl-fpga/corsia-calendario/registri/corsia.v`, `tb_corsia.sv`, `guasti_corsia.py` | è un percorso dei dati di prova per la corsia veloce (non il core: niente `LLD`/`LST`, indirizzi da 12 bit); riprendo le espressioni della sua ALU (r. 160-185) nel core e lo cito |
| Generatore di programmi a caso | `lab/rtl-fpga/fase2/modello/test/test_fuzz.py` | base del generatore di P4: lo copio e lo cambio per avere programmi v2 validi |
| Parole strette (CPU, giro 5) | `docs/rtl-fpga/luce-giro5-ia/RISULTATO-parole-strette.md` | è un lavoro sulla CPU, non sul core FPGA: non lo rifaccio e non serve qui |
| N1 descritto | `docs/rtl-fpga/controllo-piano/CONTROLLO.md` §N1 (2,5-4 g) | lo faccio in questo thread |
| Core RTL del motore | **non esiste** (cercato: nessun `.v`/`.sv` del core in `lab/rtl-fpga/`, a parte la corsia sopra; nessun `CL.md`) | lo scrivo |

## 2. Cosa vuol dire "stessi risultati del modello, ciclo per ciclo"

Due confronti, tutti e due a ogni corsa:
1. **Ogni ciclo del core:** il core RTL scrive una traccia di ogni effetto (registro della pipeline, arrivo di un
   `SEND`, scrittura in memoria, casella di `XSEND`) con il ciclo in cui diventa visibile; la copia v2 del modello C++
   scrive la stessa traccia. Per ogni ciclo l'insieme degli effetti deve essere uguale, ordinato per (ciclo visibile,
   core, tipo, registro o indirizzo): l'ordine dentro un ciclo non conta, perché il modo veloce del modello li produce
   in ordine di emissione e il core in ordine di arrivo (un `SEND` con h = 3 al ciclo 0 e un `ADD` al ciclo 1 escono
   rovesciati, RIPORTATO dai rapporti del giro 2). Il banco tiene gli effetti del modello in una coda di L + h_max + 1
   cicli.
2. **Ogni Vcycle:** a fine Vcycle il banco confronta **tutto** lo stato di ogni core (V e C dei 2.048 registri, le W
   parole di memoria) con il modello, leggendolo direttamente dalle memorie simulate (accesso del simulatore, senza
   cicli). In più lo stesso stato si legge con la porta dell'host N1 e deve essere uguale. La porta è una per FPGA e
   legge un core alla volta (una parola per ciclo): una lettura completa costa k · (R + W) / VCPL Vcycle, cioè circa
   251 Vcycle su PicoRV32 (k 8, VCPL 587) e 957 su Rocket (k 64, VCPL 1.232) con W = 16.384 (STIMATO, numeri dei
   rapporti del giro 3). Quindi: sulle prove a caso e dirette (pochi core, W piccolo) a ogni Vcycle; sui chip veri
   al Vcycle 0, all'ultimo e ogni N, con N scelto perché le letture ogni N costino al più il 10% della corsa. Le due
   fisse su Rocket costano da sole circa l'8% di 24.000 Vcycle: la quota vera di N1 si scrive con la corsa.

La traccia non va su file: il banco la confronta nello stesso processo, ciclo per ciclo, mentre la produce (su
PicoRV32 sarebbero circa 34 GB per corsa, RIPORTATO da `gstack/revisore-esterno-piano-giro1.md` R4). La traccia del
core esce dai segnali veri di scrittura del banco dei registri, della memoria e dei buffer, non da segnali fatti
apposta. Nel modello C++ il modo veloce applica le scritture alla fine del ciclo di emissione (`lab/rtl-fpga/fase2/modello/motore.cpp` r. 7-9; nella copia della fase 3 r. 12-14):
lì la traccia porta il ciclo vero, calcolato dal programma (t + L per pipeline, memoria e caselle, t + L + h + 1 per un
`SEND`, con h dal toro); il modo controllato la porta già dal suo ciclo.

Il core RTL non controlla le regole strette (ISA §2 punto 5): si provano solo programmi che il modello v2 accetta. Un
programma sbagliato lo ferma il modello, non il core. Il core è costruito con parametri fissi (R, Rn, L, W, NX, NY):
il banco rifiuta un programma con parametri diversi da quelli del core, e il core vuole L ≥ 6 (lettura del banco 1
ciclo, prodotto e memoria 3-4 stadi; il modello accetta L ≥ 1 e le prove v1 usano L 2-3). Le prove a caso girano con
il core costruito a L = 6, 8 e 14.

## 3. Le parti del lavoro, stima da senior e piano B

Stime STIMATE, in giorni di lavoro di un ingegnere senior (come `PIANO-v4.md`). Il piano dava 10,5 g per "core in RTL
provato con Verilator" e 2,5-4 g per N1; la porta del modello alla v2 è nuova (non c'era perché il core doveva nascere
sulla v1).

| Parte | Cosa | Stima | Motivo | Piano B |
| --- | --- | --- | --- | --- |
| P0 | Strumenti da `installa.sh` (Verilator 5.054 da sorgente, CIRCT, KaHyPar) e `installa-rocket.sh` (JDK, rocket-chip, FIRRTL di Rocket piccolo per P5), gstack | 0,5 g | macchina nuova (regola della sezione 5); `installa.sh` finito oggi in questo thread (MISURATO: Verilator 5.054, CIRCT firtool-1.165.0, KaHyPar ok) | se una versione non si scarica: la stessa da un'altra fonte con lo sha256 fissato, chiedendo prima |
| P1 | Copia v2 dei modelli: `isa` = 2 e `Rn` nel file; regola v2 (pipeline solo sotto R − Rn, `SEND` solo sopra) nel Python e nel C++ (modo controllato); traccia degli effetti nel C++; prove v1 ricopiate su tutti e due e **riscritte** dove serve (in `test_modello.py` i `SEND` vanno a registri sotto 1.792, che in v2 sono errori: per esempio r. 187) + prove e guasti della regola nuova; poi revisione gstack e revisore esterno **prima** di usarla come riferimento | 1,5 g | il cambio è piccolo (una regola, un parametro), il grosso sono le prove e il C++ in due modi | la v2 cambia solo una regola, non la semantica: il modello v1 originale esegue un programma v2 uguale (campo `isa` riscritto in una copia del file) e la regola v2 la controlla un programma a parte. Il v1 originale non ha la traccia e non si cambia: in questo piano B la traccia ciclo per ciclo la dà la copia del modello **Python** (lenta: solo programmi piccoli e a caso), e sui chip veri resta il confronto a ogni Vcycle |
| P2 | Programmi v2 veri: file mio che usa il compilatore da fuori e sostituisce solo nel suo processo `calendario._registri` con una scansione lineare a due parti (valori della pipeline e padroni sotto 1.792; arrivi dei `SEND` e copie dello stato sopra); prova: nello stesso processo e sullo stesso FNX-IR (sha256 scritto), con k fissato, `_registri` originale e quello a due parti danno lo stesso VCPL e lo stesso calendario; modello v2 uguale all'interprete su PicoRV32 e Rocket piccolo | 1 g | l'allocatore di oggi è una funzione sola (`calendario.py` r. 278-320); la regola nuova non sposta il calendario | se un core non sta nelle due parti: k più alto; se no, programmi v1 riscritti da un rinomina-registri statico sul file (più lento da scrivere, +1 g) |
| P3 | Core RTL (con la porta dell'host di base: caricamento, scrittura e lettura di registri e memoria, che servono già a P4 e P5): lettura delle istruzioni con una piccola coda (per i `NOP #n`), decodifica, 26 istruzioni (somme e catene, prodotti, logica, spostamenti, fette, confronti, scelta, `LUT` con la tabella da 32 voci), memoria locale (`LLD`/`LST` con predicato), banco N4, uscita dei `SEND` al ciclo t + L, rete del toro senza code (il compilatore garantisce un messaggio per collegamento e un arrivo per core per ciclo), buffer degli `XSEND`, macchina NX × NY con il contatore del Vcycle; ALU dalle espressioni di `corsia.v` | 5 g | 4 g il core: in ordine senza salti e senza blocchi, con L fisso, semplice ma con molte istruzioni; la rete senza arbitri è piccola. 1 g la porta di base dell'host, presa dalla stima di N1 (`CONTROLLO.md` §N1: 1-2 g di porta RTL) | se L = 14 non basta a qualche unità in simulazione (non succede: il prodotto e la URAM vogliono 3-4 stadi, STIMATO), L è un parametro; la frequenza si vede solo con la sintesi (fase 3 a pagamento) |
| P4 | Banco Verilator in C++: carica il `.fnxp` con la porta dell'host, corre i Vcycle, scrive la traccia, legge lo stato; confronto con la copia v2 del modello C++; prove dirette per ogni istruzione e valori limite; generatore di programmi v2 a caso **validi e densi**, costruiti già validi (tiene conto di registri in volo, collegamenti e arrivi, finestre delle `LST`) invece di filtrare `test_fuzz.py` (filtrato, solo 4-5 programmi su 2.000 hanno due istruzioni in volo nello stesso core e nessuno legge un valore proprio a t + L: RIPORTATO, `gstack/revisore-esterno-piano-giro2.md` M1); il modello v2 li ricontrolla tutti. Soglia di copertura, contata dal banco e scritta con la corsa, per ognuno dei tre L: ognuna delle 26 istruzioni, letture proprio a t + L e a t + L + h + 1, almeno L − 1 istruzioni in volo nello stesso core, `LLD` a t + L dopo una `LST` dello stesso indirizzo, collegamenti x e y e giro del toro, registri 1.791 e 1.792, ognuna almeno 1.000 volte; da 1 a 16 core, toro diversi, core costruito a L 6, 8 e 14 | 3 g | il banco è la parte che trova gli errori; programmi a caso validi coprono tempi e rete che le prove dirette non vedono | se il banco C++ è lento da scrivere, il primo giro passa da Python con `ctypes` (più lento, stesse prove) |
| P5 | Chip veri sul core RTL: PicoRV32 con il firmware intero (fino a "ok", 621.533 cicli RTL, RIPORTATO dalla fase 1) e Rocket piccolo (k e VCPL misurati nella corsa; 24.000 cicli come la fase 1, o quanti ne bastano in tempo); stato uguale al modello v2 e all'interprete | 1 g | i programmi veri hanno forme (catene lunghe, molti `SEND`) che il caso non genera | se Rocket è troppo lento in Verilator: meno cicli (dichiarato) e Verilator a più thread (`verilator-veloce/`) |
| P6 | N1 completo: porta dell'host (fra due Vcycle, a motore fermo) su registri V e C, memoria locale, programma, tabella delle funzioni; un comando a motore in corsa non fa niente e accende un errore leggibile; prove: lettura di tutto lo stato uguale al modello, scrittura e rilettura, fotografia ripristinata e corsa uguale; testo della regola per l'ISA e bozza della voce in `CL.md` (in `docs/rtl-fpga/fase3/`, da passare al padrone) | 1,5 g | `CONTROLLO.md` §N1 stima 2,5-4 g, di cui 1-2 g di porta RTL; qui 1 g di porta è già in P3: restano 0,5 g di testi, 1 g di prove | se la URAM non ha una porta libera: l'host usa le stesse porte del core con un selettore, solo a motore fermo (è già il progetto qui, nessuna porta in più); se anche questo non va, il programma di "scarico" con `XSEND` di `CONTROLLO.md` §N1 |
| P7 | Guasti messi apposta nel core RTL (uno per istruzione, rete, tempi, memoria, porta dell'host), tutti presi dalle prove | 1 g | regola del progetto: nessuna prova senza un errore che prenderebbe | se un guasto non è preso: prova nuova, poi di nuovo tutti |
| P8 | gstack (`plan-eng-review` su questo piano, `review` completa sul codice) e revisore esterno, giri fino a PULITO | 2,5 g | come `PIANO-v4.md` fase 3 | — |
| **Totale** | | **17 g, 0 €** (STIMATO) | | |

Il controllo delle stime (`PIANO-v4.md` §5, ±30%) vale parte per parte. Nei lavori di questo progetto fatti da Claude
la durata vera è stata molto più corta della stima da senior (per esempio 3 g stimati e 2,5 ore fatte,
`luce-giro5-ia/RISULTATO-parole-strette.md`, RIPORTATO): se succede anche qui, il codice si rivede da capo con la
`review` completa e il revisore esterno prima di chiuderlo, come dice la regola.

**Ordine:** P0 → P1 → P2 → P3 → P4 → P5 → P6 → P7 → P8. Ogni parte passa da gstack (`review` completa con
`--all-specialists` sui file della parte) e dal revisore esterno prima della parte dopo (regola di `CLAUDE.md`); P8 è
la revisione finale da capo di tutto il codice. Dopo ogni parte: commit e push su `claude/agenti`.

## 4. Scelte del core (deciso da Claude, da rivedere)

- **Tempi uguali all'ISA, senza blocchi.** Un'istruzione emessa al ciclo t legge i registri al ciclo t; il risultato
  entra nel banco al ciclo t + L − 1, quindi è visibile dal ciclo t + L (il banco N4 legge il valore vecchio nello
  stesso ciclo della scrittura). Un `SEND` esce dal core al ciclo t + L e fa un salto per ciclo: arriva al ciclo
  t + L + h e scrive la parte della rete in quel ciclo, visibile da t + L + h + 1. `LST` scrive al ciclo t + L − 1.
  `LLD` legge la memoria qualche ciclo dopo t: con un programma valido è lo stesso valore (una `LST` che cambiasse
  quell'indirizzo in quei cicli sarebbe in volo al ciclo t, che è un errore per ISA §2).
- **Rete senza code né arbitri:** in ogni nodo il collegamento x prende il messaggio nuovo o quello che arriva da x − 1
  che devono ancora andare in x; il collegamento y prende quello, fra il messaggio nuovo con dx = 0, quello arrivato da
  x − 1 che ha finito x e quello arrivato da y − 1, che deve ancora andare in y; l'arrivo è quello, fra i tre, che non
  deve più muoversi (al più uno). Il compilatore garantisce
  che non ci siano scontri (ISA §4); il banco lo controlla in simulazione con un'asserzione.
- **`XSEND`:** ogni core mette i suoi valori in un buffer in ordine di emissione; l'host li legge fra due Vcycle e sa
  dal programma a quale casella va ognuno. Con 1 FPGA (fase 3) non ce ne sono; si provano con due macchine nel banco.
- **Porta dell'host (N1):** a motore fermo l'host usa le porte che il core ha già (scrittura della pipeline per i
  registri 0-1.791, scrittura della rete per 1.792-2.047, una porta di lettura, le porte della memoria e del programma).
  Nessuna porta in più sulle URAM.
- **Parametri:** R = 2.048, Rn = 256, L = 14, W, P = 4.096, NX, NY come nel contratto; la memoria dati per core è un
  parametro (O8: un core senza memoria non ha la URAM). Nell'ISA v2 W è uno solo e il modello dà la memoria a ogni core:
  nelle prove di questo lavoro tutti i core hanno la memoria; il banco rifiuta un programma con `LLD`/`LST` in un core
  costruito senza memoria (una prova lo controlla). La forma O8 vera si prova quando ISA e compilatore hanno W per core.

## 5. Cosa NON è in questo lavoro

- Sintesi (frequenza, LUT, BRAM veri), shell F2, DMA, simulazione con il kit AWS: fase 3 a pagamento, con il sì di Mirco.
- La "parte 2" del giro di N Vcycle nel core (`PIANO-v4.md` fase 3): serve prima la regola `isa` = 3 dal padrone
  dell'ISA. La propongo a Mirco alla fine, con il core pronto.
- Il compilatore portato alla v2 per davvero: lavoro a parte (ISA §9). Il file di P2 è uno strumento di prova, dichiarato.
- O8 nel compilatore e nell'ISA (W per core): il core lo regge come parametro, il resto è lavoro a parte.

## 6. Revisione

Skill: gstack 1.113.1.0 (clonato oggi da github.com/garrytan/gstack in `~/.claude/skills/gstack`, commit `814dd5a`,
non modificato), `plan-eng-review` completa, eseguita da un'altra istanza di Claude. Revisore esterno: a ogni giro
un'istanza di Claude nuova con solo i file e la domanda (Codex non è installato).

| Giro | gstack `plan-eng-review` | Revisore esterno | Correzioni |
| --- | --- | --- | --- |
| 1 | PULITO: 0 CRITICO, 0 ALTO, 5 MEDIO (lettura di tutto lo stato con N1 a ogni Vcycle troppo cara; N1 serve già a P4-P5 ma nasceva in P6; Rocket piccolo con k vecchio; copia del modello rivista solo alla fine; `corsia.v` non citato), 5 BASSO (totale 17,0 non 17,5; strumenti; O7 scritto male; piano B di P1 senza traccia; `test_fuzz.py` non usato) — `gstack/01-plan-eng-review.md` | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO (L minimo del core e parametri del programma non controllati; piano B di P1 senza traccia), 4 BASSO (`installa-rocket.sh` mancante; volumi di traccia e lettura; ciclo della traccia nel modo veloce; prove v1 da riscrivere per i `SEND`) — `gstack/revisore-esterno-piano-giro1.md` | tutte: §2 (lettura diretta a ogni Vcycle e con N1 ogni N, traccia confrontata nello stesso processo, ciclo vero nel modo veloce, L ≥ 6 e parametri controllati), §1 (O7, Rocket k 32, `corsia.v`, `test_fuzz.py`), §3 (P0, P1 con prove riscritte e revisione subito, piano B con la traccia del Python, porta di base in P3, totale 17 g, revisione dopo ogni parte) |
| 2 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (numeri di PicoRV32 e Rocket vecchi: il convertitore cambia con N5; "stesso VCPL" da fissare su FNX-IR e k), 4 BASSO (lettura con N1 contata senza la memoria e senza dire com'è la porta; 1 g di porta contato in P6 invece che in P3; ordine della traccia dentro un ciclo; O8 non provabile) — `gstack/02-plan-eng-review-giro2.md` | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO (generatore filtrato quasi senza istruzioni in volo; Rocket k 32 VCPL 1.531 non è di oggi), 2 BASSO (ordine della traccia; O8 nel banco) — `gstack/revisore-esterno-piano-giro2.md` | tutte: numeri della fase 2 dichiarati vecchi, sha256 del FNX-IR, k e VCPL scritti a ogni corsa, prova di P2 sullo stesso FNX-IR e k; porta N1 una per FPGA, un core alla volta, N scelto per il 10%; P3 5 g e P6 1,5 g (totale 17 g); traccia confrontata per insiemi ordinati per ciclo; generatore costruito valido con soglie di copertura; O8: tutti i core con memoria e rifiuto nel banco |
| 3 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (costo di N1 fatto con Rocket a k 32: con k 64 le letture fisse passano il 10%) — `gstack/03-plan-eng-review-giro3.md` | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (stesso costo di N1, con il conto), 1 BASSO (collegamento y senza il messaggio che arriva da y − 1 e senza il nuovo con dx = 0) — `gstack/revisore-esterno-piano-giro3.md` | tutte: formula del costo con i numeri, due letture fisse, 10% solo per quelle ogni N, prove piccole a ogni Vcycle; collegamento y completo. Rilette dai revisori della parte P1 |
