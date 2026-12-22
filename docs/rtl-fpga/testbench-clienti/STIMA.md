# Quanto costa supportare cocotb e UVM, e quante aziende li usano (17/12/2026)

Richiesta di Mirco (17/12, thread "Capire quanto costa supportare UVM e cocotb"): solo ricerca e stima, a 0 €.
Programmi e dati: `lab/rtl-fpga/testbench-clienti/` (`mappa.py` + `mappa.awk`, `velocita.py` + `velocita.awk`, uscite
uguali nei due modi). Nessun file del motore, del compilatore, dell'interprete o della fase 2 è stato toccato.
Piano di riferimento: `PIANO-v4.md` (in vigore; fase 5 di 21,5 giorni con la catena B-E per i banchi C++/DPI).

**Nota (17/12, dopo il sì di Mirco):** i tre passi sono entrati in `PIANO-v4.md` (fasi 3, 4, 5 e 5b) con alcune
correzioni venute dalla sua revisione, che valgono sopra a questo file: su 8 FPGA il "corri da solo" sta nel runtime
host (non solo nel core) e ha ore sue; C6 si prova su 1 FPGA dentro le 40 h di f2.6xlarge e sul SoC grande dentro le
5 h di f2.48xlarge della prova finale, non con 11-22 € a parte.

**Cosa vendiamo e a chi (riga del CLAUDE.md):** un servizio a ore che fa girare la simulazione RTL di chip grandi più
veloce di Verilator, per startup di chip (RISC-V, IA) che usano Verilator e non comprano emulatori. Qui si conta solo
come le aziende di chip scrivono i test di verifica.

## In breve

1. **UVM domina.** È il metodo principale (chiesto come requisito o detto in uso) per 15 aziende su 19 (79%) e lo
   nominano 17 su 19 (89%). cocotb è metodo principale per 2 su 19 (11%), da solo solo per 1 (Fractile) (MISURATO sugli
   annunci letti; campione piccolo, vedi limiti). Lo studio Wilson va nella stessa direzione (RIPORTATO di seconda mano).
   Nel gruppo più vicino al nostro cliente (le 5 aziende che non nominano emulazione né prototipi) UVM è principale
   solo per 2 su 5; ma 5 aziende sono troppo poche per dire quale strada pesi di più lì.
2. **cocotb costa circa 42-67 ore di lavoro di Claude (5-8,5 giorni di lavoro da 8 h), a 0 €** sul modello C++ del motore (STIMATO,
   tabella §3), più 10-20 ore e 11-22 € su FPGA in fase 5. Di queste, 33-52 ore sono un "guscio" comune che serve
   anche a UVM e alla voce D della fase 5. Vale per chip con un solo clock, come tutto il motore oggi.
3. **UVM "a segnali" costa altre 26-43 ore (3-5,5 giorni di lavoro) sopra cocotb, o 59-95 ore da solo** (STIMATO, §4). Ha un
   prerequisito che non è in questa stima: il motore oggi ha un solo clock, e molti chip dei clienti ne hanno di più.
4. **Velocità (STIMATO, `velocita.py`): se il banco del cliente tocca il chip a ogni ciclo, il 3× su lr10 scende a
   1,25-2,3× con cocotb (1,4-1,5× con il banco misurato da coreblocks) e a 1,4-2,1× con UVM** (intervalli su tutti i
   viaggi host-FPGA, da 0 a 10 µs; esclusi i banchi che danno solo il clock: 2,2-2,8×). Se il banco interviene ogni 100 cicli o più (un test lungo che fa partire
   un sistema operativo e guarda solo la seriale), il 3× resta (2,9-3,0×). Serve un comando nel motore "corri N cicli o
   finché questo segnale cambia".

**Da CEO, quello che penso:**
- **Il primo prodotto non ha bisogno di UVM.** Il "test lungo" su cui ci misuriamo (avvio di un sistema operativo su un
  SoC) si fa con software sul core e banchi C/DPI (il flusso di Chipyard "heavily uses DPI calls", memo di verifica
  §5bis, da Parendi sez. 5.3), ed è già nella fase 5 del piano.
- **UVM serve per il lavoro di tutti i giorni dei team di verifica** (15 su 19 come metodo principale): regressioni corte sui blocchi. Lì il
  banco tocca il chip spesso e il nostro vantaggio scende a 1,4-2,1×. Non è da chiudere: è la strada per allargare il
  mercato dopo, con i numeri veri della fase 4.
- **Non sono d'accordo che cocotb sia la porta d'ingresso principale.** È la parte facile, e la propongo in fase 5
  perché il guscio serve comunque; ma da sola parla a 2 aziende su 19.
- **Un fatto scomodo da dire:** solo 1 annuncio su 19 nomina Verilator, 5 nominano simulatori commerciali e 14
  emulazione o prototipi. Dei 15 con UVM principale, 5 nominano un simulatore commerciale e nessuno Verilator; che gli
  altri usino VCS, Xcelium o Questa è probabile (Verilator regge UVM solo in parte, Antmicro) ma l'annuncio non lo dice. Per loro il
  confronto giusto è con il simulatore commerciale, la cui velocità non è pubblica (NON VERIFICATO). Il nostro
  cliente del piano ("usa Verilator") negli annunci di verifica si vede poco. Può darsi che Verilator lo usi chi
  progetta e non chi verifica, ma questo non l'ho provato.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO (da me, 17/12):** i 19 annunci letti (link e citazione per riga in `aziende.csv`); i conteggi
  (`risultato_mappa.txt` = `risultato_mappa_awk.txt`); i conti di velocità (`risultato_velocita.txt` =
  `risultato_velocita_awk.txt`; il secondo modo usa le frequenze invece dei tempi ma è lo stesso modello riscritto:
  controlla i conti, non il modello); l'interfaccia del motore
  letta nel codice: `fase2/modello/veloce.py` (`scrivi_ingressi`, `vcycle` che restituisce uscite, registri e memorie
  per nome, ma il nome si risolve in Python; la libreria C `libmotore.so` lavora per core e registro) e
  `contratti/FNX-IR.md` §1 (un solo clock, niente X e Z).
- **RIPORTATO:** studio Wilson (le percentuali sono solo nelle figure del rapporto, che da qui non si scarica: le ho da
  due fonti di seconda mano, con il loro anno); velocità di cocotb (discussione cocotb #3579, PR coreblocks #1110,
  tutte e due con cocotb 1.x); UVM in Verilator (Antmicro, ottobre 2025); speedup degli emulatori a transazioni (van der
  Schoot e Yehia, DVCon); requisiti di cocotb 2.0 (note di rilascio).
- **STIMATO:** le ore di lavoro (motivo per riga; i giorni sono giorni di lavoro da 8 h, ore divise per 8: non sono i
  giorni di calendario di PIANO-v4, che contano con un altro ritmo, per esempio nella fase 2: 26 g del piano più 7,5 g del
  progetto, 33,5 g, per circa 66 h); il viaggio host-FPGA per
  intervento del banco (0, 2, 10 µs: stesso ordine del t_x di `NUMERI.md`, ma è un'altra cosa: t_x è lo scambio fra FPGA
  già dentro i 35,96 µs del ciclo; il viaggio del banco si aggiunge); la quota del banco UVM nel tempo (20% e 50%).
- **NON verificato:** che un banco cocotb o UVM giri con Verilator su un guscio che chiama il motore via DPI (è il
  primo lavoro, G0); che Verilator accetti le funzioni `uvm_hdl_*` scritte da noi in C al posto del file C di UVM (U3); le licenze dei
  simulatori commerciali in un servizio cloud; quanto pesa davvero il banco dei clienti (non pubblico); la velocità dei
  simulatori commerciali.

## 1. La mappa: 19 aziende e 2 progetti pubblici

Metodo: un annuncio di "design verification" per azienda, letto per intero, più due progetti RISC-V con il codice
pubblico. Due regole di conto: **"nomina"** = lo strumento compare nell'annuncio, anche solo come requisito
desiderabile; **"metodo principale"** = quello che l'annuncio chiede come requisito o dice in uso.

| Cosa | Aziende | % | Etichetta |
| --- | --- | --- | --- |
| UVM metodo principale (anche insieme a cocotb) | 15 su 19 | 78,9% | MISURATO |
| cocotb metodo principale (anche insieme a UVM) | 2 su 19 (Olix, Fractile) | 10,5% | MISURATO |
| nessun metodo chiesto come requisito | 3 su 19 (Axelera, Codasip; Groq ha UVM solo fra i "Highly valued, not required") | 15,8% | MISURATO |
| UVM nominato | 17 su 19 | 89,5% | MISURATO |
| C/C++ nominato come linguaggio | 7 su 19 | 36,8% | MISURATO |
| banchi di prova in C/C++ o DPI detti esplicitamente | 3 su 19 (Axelera, Cerebras, Neurophos) | 15,8% | MISURATO |
| Verilator nominato | 1 su 19 (Fractile) | 5,3% | MISURATO |
| simulatore commerciale nominato (VCS, Xcelium, Questa) | 5 su 19 | 26,3% | MISURATO |
| emulazione o prototipo nominato (FPGA, emulatore o "prototyping platforms" come Ventana) | 14 su 19 | 73,7% | MISURATO |

- **cocotb da solo:** Fractile ("Cocotb (used for all our testbench collateral), Verilator, Icarus Verilog"); nomina
  UVM solo come competenza gradita. Olix chiede tutti e due.
- **Il gruppo più vicino al cliente del piano** (regola del CLAUDE.md: il cliente non compra emulatori). Le 14 aziende
  che nominano emulazione o prototipi hanno UVM principale in 13 su 14; le 5 che non li nominano (Tenstorrent,
  d-Matrix, Fractile, Axelera, Codasip) hanno UVM principale in 2 su 5, cocotb in 1 su 5, nessun metodo in 2 su 5; C/C++
  lo nominano tutte e 5 come linguaggio, ma solo Axelera parla di banchi in C (MISURATO, `risultato_mappa.txt`). Cinque
  aziende sono troppo poche per una percentuale, e "nominare l'emulazione" non vuol dire comprare un emulatore (Olix
  nomina prototipi su FPGA, Ventana "prototyping platforms"). Dice solo che lì UVM domina meno: non dice quale strada
  pesi di più.
- **Progetti pubblici:** OpenTitan usa UVM 1.2 con VCS per la firma, Verilator non per UVM; CORE-V-VERIF (OpenHW,
  CVA6) ha i banchi principali in UVM per simulatori commerciali e un banco "core" a parte per Verilator.
- **Wilson (RIPORTATO di seconda mano):** UVM "expected to saturate ... in the mid- to upper-70 percent range" (Harry
  Foster su semiengineering.com, maggio 2019, sui dati dello studio 2018: è una previsione, non un dato 2024); il 27%
  dei progetti ASIC usa Python per i test ma l'11% un metodo Python come cocotb (Lars Asplund, "GitHub facts", pagina
  scritta sui dati Wilson 2018-2020; l'anno esatto di questa frase la pagina non lo dice). Il nostro 79% e 11% sono
  nello stesso ordine.
- **Limiti del campione:** 19 aziende, un annuncio ciascuna; trovate con ricerche che contenevano "UVM cocotb", quindi
  c'è una spinta verso chi nomina questi strumenti; un annuncio dice cosa si chiede a chi entra, non tutto il flusso;
  SiFive e OpenAI non sono startup; Olix è l'azienda da cui siamo partiti. Va letto come "la grande maggioranza usa
  UVM", non come un numero preciso.

## 2. Il punto tecnico: dove gira il banco, e quanto costa in velocità

Oggi il motore fa un ciclo alla volta guidato da Python (`veloce.Macchina`). cocotb e UVM girano sulla CPU, il chip sul
motore: il tempo di un ciclo diventa chip + banco + viaggio host-FPGA. Il banco costa anche a Verilator, quindi il
nostro vantaggio si diluisce. Conto su lr10 (`velocita.py`; il chip costa sempre 107,87 µs in Verilator e 35,97 µs da
noi, cioè 2,999× senza banco, 3× arrotondato; PIANO-v3 e `NUMERI.md` scrivono 35,96 µs per lo stesso ciclo):

| Scenario | Velocità contro Verilator MT, viaggio 0 / 2 / 10 µs | Etichetta |
| --- | --- | --- |
| nessun banco esterno (obiettivo del piano) | 3,00 | STIMATO (traguardo) |
| cocotb attivo a ogni ciclo, banco 20 µs | 2,28 / 2,21 / 1,94 | STIMATO |
| cocotb attivo a ogni ciclo, banco 114 µs | 1,48 / 1,46 / 1,39 | STIMATO |
| cocotb attivo a ogni ciclo, banco 200 µs | 1,30 / 1,29 / 1,25 | STIMATO |
| cocotb attivo ogni 10 cicli, banco 114 µs | 2,52 / 2,51 / 2,47 | STIMATO |
| cocotb attivo ogni 100 cicli, banco 114 µs | 2,94 / 2,94 / 2,93 | STIMATO |
| cocotb che dà solo il clock, a ogni ciclo (4,7 µs) | 2,77 / 2,64 / 2,22 | STIMATO, pessimista |
| UVM a segnali, banco 20% del tempo totale di Verilator | 2,14 / 2,08 / 1,85 | STIMATO |
| UVM a segnali, banco 50% | 1,50 / 1,48 / 1,40 | STIMATO |
| nessun comando a blocchi, ma il runtime in C fa un viaggio per ciclo senza Python | - / 2,84 / 2,35 | STIMATO |

Da dove vengono i numeri del banco:
- **114 µs:** (5,116 − 1) s / 36.167 cicli nella prova coreblocks con cocotb e Verilator (RIPORTATO; 1 s fisso tolto
  come dice la PR). È il tempo totale della corsa, che comprende anche la simulazione del piccolo core coreblocks (la
  stessa prova con cxxsim fa 0,886 s): è un po' più alto del solo Python, quindi prudente. Per questo la tabella dà anche
  20 e 200 µs.
- **4,7 µs:** (580 − 17) s diviso 1,2·10^8 cicli; 580 e 17 s sono RIPORTATI (discussione cocotb #3579: cocotb che
  genera solo il clock contro Verilator in C++; il dato sicuro è il rapporto 580/17 = 34×). I 1,2·10^8 cicli sono
  un'ipotesi nostra: "10 s a 12 MHz" la discussione lo dice per la prova con Icarus, e le due prove dopo potrebbero avere
  un'altra durata. È cocotb 1.x: cocotb 2.0 ha il clock in C++ ("higher performance due to less handshaking"), quindi lo scenario è
  pessimista.
- **UVM 20%:** esempio di van der Schoot e Yehia (DVCon): con l'80% del tempo nel chip e il 20% nel banco anche un
  emulatore infinitamente veloce non supera 5×.

**Conseguenza:** il motore va fatto girare **a blocchi**: quando il banco aspetta N cicli o aspetta che un segnale
cambi, il motore corre da solo e si ferma solo lì. È un requisito nuovo da scrivere nel progetto del core RTL prima
della fase 3 (piccolo: un contatore e un confronto).

## 3. Stima cocotb (lavoro per lavoro)

**Strada scelta (cambiata dopo la revisione gstack, deciso da Claude, da rivedere):** un solo **guscio** per cocotb e
per UVM. Il guscio è un modulo SystemVerilog generato da noi con le stesse porte del chip; a ogni fronte di clock passa
gli ingressi al motore e prende le uscite via DPI-C. Lo si compila con Verilator così com'è, e cocotb gira con Verilator
così com'è (cocotb 2.0 vuole Verilator 5.036 o più nuovo; cocotb 1.9.2 diceva 5.022). Nessuno strumento esterno modificato. Costa meno di una libreria
VPI nostra (che resta come seconda versione, per vedere i segnali interni) e serve anche a UVM e alla voce D della fase 5.

| # | Lavoro | Ore | Perché |
| --- | --- | --- | --- |
| G0 | Prova di fattibilità: Verilator compilato da sorgente (come in fase 1), cocotb 2.0 a versione fissa in una cartella isolata, un test cocotb su PicoRV32 con Verilator, poi lo stesso test con un guscio a mano davanti al modello C++; misura del costo di cocotb per ciclo su questa macchina (diventa MISURATO) | 6-10 | toglie il rischio più grande prima di scrivere codice; Verilator si compila in circa 30 min |
| G1 | Generatore del guscio dal FNX-IR (porte e larghezze, anche oltre 64 bit) e codice C della DPI sopra `libmotore.so` | 8-12 | le porte sono già nel FNX-IR; servono un modulo SV e poche funzioni C |
| G2 | Ricerca per nome in C++: i nomi di registri e memorie esportati dal caricamento Python verso (core, registro), per leggere e scrivere lo stato da fuori | 3-5 | oggi il nome si risolve solo in Python |
| G3 | Tempi intorno al fronte (quando il guscio chiama `vcycle` nelle regioni di SystemVerilog) e uscite che dipendono da ingressi dello stesso ciclo: nel modello si fa fotografia dello stato, `vcycle`, lettura delle uscite, ripristino | 10-15 | è la parte dove si sbaglia in silenzio; la fotografia esiste già nel modello C++ (copia dello stato per nome) ma il ripristino no: NON VERIFICATO |
| G4 | Prove del guscio: stesso hash per ciclo fra chip tutto in Verilator e chip dietro il guscio, sui 3 chip della fase 1 | 6-10 | regola del progetto: nessuna prova senza un errore che prenderebbe |
| | **Guscio comune (serve a cocotb, UVM e voce D)** | **33-52** | |
| K1 | cocotb sul guscio: avvio con `cocotb_tools.runner` o Makefile di cocotb, solo porte visibili in v1 | 3-5 | è il flusso normale di cocotb con Verilator |
| K2 | Prove cocotb: test scritti apposta per ogni caso di G3 (attese di fronte, di tempo, ReadOnly), più i test di cocotb che usano solo le porte | 6-10 | i casi limite sono quelli di G3 visti da cocotb |
| | **Totale cocotb sul modello C++, a 0 €** | **42-67 (5-8,5 giorni di lavoro)** | |
| C6 | Su FPGA (fase 5): il guscio usa il comando "corri N cicli o finché il segnale cambia" quando il banco aspetta; prove sul SoC grande | 10-20 | il comando entra nel core già dal progetto della fase 3 e passa nelle sue sintesi (nessuna sintesi in più qui); restano il runtime e le prove: 5-10 h di f2.6xlarge = 11-22 € (prezzo di PIANO-v4: 100,14 € per 45 h). Se il comando va aggiunto dopo, servono 1-2 sintesi sue: +14,50-29 € (72,51 € per 5 sintesi in PIANO-v4) |
| v2 | Libreria VPI nostra, così cocotb vede anche i segnali interni (`dut.blocco.segnale`) | 30-45 | dopo, solo se un cliente lo chiede: circa 800-1.200 righe C++ e la semantica di G3 rifatta per la VPI |

**Il registro gstack** mostra che la fase 1 è finita molto prima della stima in settimane; qui stimo in ore come il
progetto della fase 2 (66 h, 46-86 h), e la regola "molto prima o molto dopo = codice da rivedere" vale anche qui.

**Piani B cocotb:**
- **Se G0 mostra che cocotb non regge il guscio** (per esempio Verilator non chiama la DPI dove serve): libreria VPI
  nostra (v2) che carica la libreria VPI di cocotb così com'è, come fanno Icarus e Verilator; +30-45 h.
- **Se anche quella non va:** adattatore Python con la stessa forma dei driver di cocotb sopra `veloce.Macchina`: non è
  compatibile al 100%, quindi lo dichiaro come ripiego, non come supporto a cocotb.
- **Se il comando a blocchi (C6) non entra nel core** (tempi della sintesi o spazio): il runtime in C fa un viaggio per
  ciclo senza Python: resta 2,35-2,84× (tabella §2), +4-6 h nel runtime, 0 € in più.
- **Se G3 (fotografia e ripristino) non va:** v1 aggiorna le uscite solo al fronte e ferma con un messaggio chiaro i
  test che leggono un'uscita nello stesso ciclo in cui scrivono l'ingresso.

## 4. Stima UVM (lavoro per lavoro)

UVM è fatto di classi SystemVerilog: non si può mettere nel motore. **Strada A, "a segnali":** il banco UVM gira in un
simulatore SystemVerilog sulla CPU della stessa macchina, con il guscio di §3 al posto del chip.

| # | Lavoro | Ore | Perché |
| --- | --- | --- | --- |
| G0-G4 | Guscio comune (se cocotb non è già fatto) | 33-52 | §3 |
| U0 | Prova con Verilator 5 e UVM 2017 (gratis): l'esempio UVM di Antmicro su un piccolo chip, prima tutto in Verilator, poi con il chip dietro il guscio | 6-10 | Antmicro dichiara che UVM 2017 si elabora, non che ogni banco funziona; il suo esempio usa `+define+UVM_NO_DPI` |
| U3 | Accesso "da dietro" ai registri che UVM usa (`uvm_hdl_read`, `uvm_hdl_deposit`, `uvm_reg`): UVM si compila **senza** `UVM_NO_DPI` (che spegne le `uvm_hdl_*` con un errore fatale, revisore giro 2 dal sorgente di UVM 2017), con le sole `UVM_REGEX_NO_DPI` e `UVM_CMDLINE_NO_DPI`; le funzioni C `uvm_hdl_*` le scriviamo noi sopra G2 e si collegano al posto del file C di UVM, senza toccare i sorgenti di UVM; `force` e `release` fermati con un messaggio | 5-8 | i banchi UVM usano spesso il backdoor; NON VERIFICATO che Verilator accetti questa variante |
| U4 | Asserzioni (SVA) legate al chip con `bind`: restano nel simulatore solo quelle sulle porte; quelle sui segnali interni si elencano e si dichiarano | 3-5 | metterle nel motore (come fanno gli emulatori) è un lavoro grande, 40-80 h STIMATO: dopo |
| U5 | Prove: stesso esito e stessa copertura del banco UVM tutto in Verilator e con il chip dietro il guscio, su 2-3 banchi UVM pubblici che girano in Verilator | 12-20 | trovare banchi UVM pubblici che girano interi in Verilator è già una parte del lavoro |
| | **Totale UVM sopra cocotb** | **26-43 (3-5,5 giorni di lavoro)** | |
| | **Totale UVM da solo (con il guscio)** | **59-95 (7,5-12 giorni di lavoro)** | |
| U7 | Su FPGA: lo stesso comando a blocchi di C6 | 0-4 | riuso di C6 |
| U8 | Simulatore commerciale (VCS, Xcelium, Questa) accanto al motore su AWS | da verificare | serve la licenza del cliente nel nostro cloud: NON VERIFICATO; senza, la strada gratuita è solo Verilator, con UVM parziale |
| U6 | Più clock e reset asincroni nel motore | prerequisito, non stimato qui | il motore ha un solo clock (FNX-IR §1); è un lavoro del motore, va stimato a parte prima della fase 5b |

**Strada B, "a transazioni" (quella degli emulatori, dopo):** i driver e i monitor del banco diventano logica
sintetizzabile dentro il motore, e UVM manda solo transazioni. Così gli emulatori arrivano a 60-491× sui banchi UVM (van
der Schoot e Yehia, tab. I, RIPORTATO: contro un simulatore commerciale, non contro Verilator multithread), ma il cliente deve dividere il banco in due e noi dovremmo compilare quei driver
nel motore. Stima larga: 80-160 h più il lavoro del cliente (STIMATO, molto incerto). Non prima dei numeri della fase 4.
(Superato il 22/12/2026: la strada B viene prima, vedi `../PIANO-v4.md` fase 5, "Pacchetti UVM". Vale anche per la riga della §5.)

**Piani B UVM:**
- **Se Verilator non regge i banchi UVM (U0 o U5):** stessa strada A con il simulatore commerciale del cliente (U8): il
  nostro lavoro non cambia, cambia chi paga la licenza. Ogni passo che costa si chiede prima a Mirco.
- **Se U3 non va** (Verilator non accetta le funzioni nostre, o un registro è stato tolto dal compilatore e non ha più un nome):
  il banco usa l'accesso "dal davanti" (scritture e letture sul bus del chip), che UVM ha sempre; si dichiara quali
  registri non si vedono. +2-4 h per l'elenco dei nomi persi.
- **Se la velocità a segnali è troppo bassa (1,4-2,1×):** si vende il test lungo, dove resta il 3×, e la strada B si
  valuta dopo la fase 4.
- Fermarsi è l'ultima opzione: anche con UVM parziale, cocotb, i banchi C/DPI e il test lungo restano.

## 5. Dove entra nel piano a fasi (PIANO-v4)

PIANO-v4 fase 5 (21,5 giorni) ha primitive ($display, $finish), riscv-tests, DPI sul SoC grande, e una catena: B solo
banchi sintetizzabili, C traduttore DPI (+14 g), **D parte C++/DPI sulla CPU che parla con le FPGA come i "bridge" di
FireSim (+21 g, 100,14 €)**. Il guscio di §3 è lo stesso meccanismo di D visto dal lato SystemVerilog: se si fa D, il
guscio comune (33-52 h) è in buona parte dentro D e non si conta due volte.

| Lavoro | Dove | Costo | Etichetta |
| --- | --- | --- | --- |
| comando "corri a blocchi / fino a un segnale" | progetto del core, prima della fase 3; passa nelle sintesi della fase 3 | una riga nel progetto, 0 € in più | STIMATO |
| cocotb sul modello C++ (G0-G4, K1-K2), solo chip a un clock | fase 5, in parallelo alle primitive (si può anche partire prima, a 0 €) | 42-67 h (5-8,5 g di lavoro), 0 € | STIMATO |
| cocotb su FPGA (C6) | fase 5, con la prova finale | 10-20 h, 11-22 € | STIMATO |
| più clock nel motore (U6) | prima della fase 5b | da stimare | - |
| UVM strada A (U0, U3-U5) | fase 5b, opzione, dopo cocotb | 26-43 h (3-5,5 g di lavoro), 0 € con Verilator | STIMATO |
| UVM strada B (transazioni) | dopo la fase 6, con i numeri della fase 4 | 80-160 h | STIMATO, molto incerto |

Il piano dice oggi "Non copre ... UVM" (PIANO.md §8). Proposta: cocotb dentro la fase 5 (52-87 h con C6, cioè 6,5-11 giorni di lavoro da 8 h, non giorni del piano), UVM come
fase 5b facoltativa con i numeri della fase 4 in mano. Decisione di Mirco.

## Revisione
- gstack `plan-ceo-review` completa, HOLD SCOPE (`gstack/01-plan-ceo-review-stima.md`): 0 critici, 4 alti, 5 medi,
  5 bassi, tutti corretti in questa versione (R1 modello UVM, R2 confronto con i simulatori commerciali, R3 PIANO-v4 e
  voce D, R4 il test lungo non ha bisogno di UVM, R5 ore UVM, R6 guscio come strada A, R7 piano B per G3, R8 più clock,
  R9 etichette del banco cocotb, R10 nomi in C++, R11 regola "nomina", R12 viaggio e t_x, R13 testi, R14 piani B).
- Revisore esterno giro 1: NON PULITO (1 alto: modello UVM; 3 medi: tre righe di `aziende.csv`, anno della fonte Wilson,
  ore UVM; 2 bassi: etichetta dei 114 µs, cicli di #3579), tutti corretti.
  Le tre righe: Fractile UVM nominato 0 → 1; Olix emulazione 0 → 1; Groq emulazione 0 → 1 (in più, controllando
  da me: Ventana emulazione 0 → 1 per "prototyping platforms").
- Giro 2: gstack `review` completa con tutti gli specialisti (`gstack/02-review-correzioni.md`): NON PULITO, 0 critici,
  1 alto (mappa non divisa per il cliente del piano), 4 medi (un clock anche per cocotb, giorni senza C6, sintesi di C6,
  riassunto cocotb 1,3-1,5), 7 bassi (rimando al memo, ipotesi dei 1,2·10^8 cicli, 2,999 e 35,96/35,97, casi limite dei
  programmi, secondo modo uguale al primo, versione di Verilator e base dei 60-491×, righe cambiate non nominate); tutti
  corretti in questa versione. Revisore esterno giro 2: PULITO (0 critici, 0 alti; 2 medi: Groq non è UVM principale
  per la regola del §1, U3 impossibile con `UVM_NO_DPI`; 1 basso: Neurophos nomina banchi in C), tutti corretti.
- Giro 3: gstack `review` completa con tutti gli specialisti (`gstack/03-review-correzioni-giro3.md`): PULITO, 0 critici,
  0 alti, 0 medi, 2 bassi (tre correzioni del giro 2 fatte a metà: rimando al memo, "ipotesi" in `velocita.py`, `%d`
  in `velocita.awk`; frase su C/C++ "5 su 5" troppo forte). Revisore esterno giro 3: PULITO (0 critici, 0 alti; 1 medio:
  la colonna C/C++ contava anche il C++ come semplice linguaggio, e su quella poggiava una frase del riassunto; 2 bassi:
  Ventana non dice "FPGA", giorni di lavoro diversi dai giorni del piano). Corretti tutti: colonna nuova `banco_c`
  (banchi in C/C++ o DPI detti esplicitamente: Axelera, Cerebras, Neurophos), frase del riassunto ridimensionata.
- Giro 4: gstack `review` completa con tutti gli specialisti (`gstack/04-review-correzioni-giro4.md`): PULITO, 0 critici,
  0 alti, 0 medi, 2 bassi (giorni del piano e giorni di lavoro ancora mescolati nel §5, e "33,5 g del piano" che sono
  26 g del piano più 7,5 g del progetto; etichetta "su FPGA" per Ventana). Revisore esterno giro 4: PULITO (0 critici,
  0 alti, 0 medi; 1 basso: la frase "chi usa UVM lavora quasi sempre con VCS, Xcelium o Questa" non aveva dati). Tutti e
  tre corretti nel testo (nessun numero cambia); la rilettura è il giro 5.
- Giro 5: gstack `review` completa (`gstack/05-review-correzioni-giro5.md`): PULITO, 0 critici, 0 alti, 0 medi, 1 basso
  (una riga del §1 diceva ancora "prototipi su FPGA"). Revisore esterno giro 5: PULITO (0 critici, 0 alti, 0 medi; 2
  bassi: intervalli di velocità del riassunto presi con criteri diversi, ora tutti su viaggi 0-10 µs; 35,96 µs è in
  PIANO-v3 e NUMERI.md, non in PIANO-v4). Corretti tutti e tre nel testo; nel riassunto cocotb passa da 1,3-2,3× a
  1,25-2,3× (il minimo della tabella con viaggio 10 µs), la tabella non cambia.
- **Esito: 7 giri; giri 3, 4, 5, 6 e 7 puliti sia per gstack sia per il revisore esterno; giro 2 pulito per il revisore
  esterno, non per gstack (1 alto). Rilievi per giro (critici / alti /
  medi / bassi), gstack + revisore: giro 1 0/5/8/7, giro 2 0/1/6/8, giro 3 0/0/1/4, giro 4 0/0/0/3, giro 5 0/0/0/3, giro 6 0/0/2/3, giro 7 0/0/0/0.**
- Giro 6 (rilettura dei bassi del giro 5): gstack `review` (`gstack/06-review-rilettura-finale.md`): PULITO, 1 medio
  (questa riga di esito diceva "giro 2 pulito per tutti e due"), 1 basso ("nessun numero cambia" non era vero per il
  riassunto). Revisore esterno giro 6: PULITO, 1 medio (lo stesso), 2 bassi (lo stesso rimando "sotto" senza seguito;
  lo scenario "solo clock" fuori dall'intervallo cocotb del riassunto, ora detto). Corretti tutti: sono frasi di questa
  cronologia e una mezza riga del riassunto; la rilettura è il giro 7.
- Giro 7: gstack `review` (`gstack/07-review-giro7.md`): PULITO, 0 rilievi. Revisore esterno giro 7: PULITO, 0 rilievi.
  Lavoro chiuso.

## Fonti
- Annunci: link per riga in `lab/rtl-fpga/testbench-clienti/aziende.csv` (letti il 17/12/2026).
- Progetti: `lab/rtl-fpga/testbench-clienti/progetti.csv`.
- Wilson: https://semiengineering.com/asic-ic-trends-with-a-focus-on-factors-of-silicon-success/ (2019, dati 2018);
  https://larsasplund.github.io/github-facts/verification-practices.html ; rapporto 2024 (solo figure):
  https://resources.sw.siemens.com/de-CH/white-paper-2024-wilson-research-group-ic-asic-functional-verification-trend-report/
- cocotb e Verilator: https://docs.cocotb.org/en/v1.9.2/simulator_support.html ;
  https://docs.cocotb.org/en/v2.0.0/release_notes.html ; https://github.com/cocotb/cocotb/discussions/3579 ;
  https://github.com/kuznia-rdzeni/coreblocks/pull/1110
- UVM in Verilator: https://antmicro.com/blog/2025/10/support-for-upstream-uvm-2017-in-verilator
- UVM ed emulazione: https://dvcon-proceedings.org/wp-content/uploads/uvm-and-emulation-how-to-get-your-ultimate-testbench-acceleration-speed-up.pdf
- Chipyard e DPI: `docs/memos/rtl-fpga-verifica-14-12.md` §5bis (Parendi, arXiv 2403.04714, sez. 5.3).
