# Che cosa può partire il 26/12/2026, e che cosa fare per la velocità

**Cinque lavori a 0 € possono partire adesso**, accanto al circuito della corsia, che è già partito con il sì di Mirco del 26/12. Delle idee nuove una è già dentro il risultato, due restano in riserva.

**A che punto è la velocità** (cicli MISURATI, clock mai ottenuto, `../multi-fpga/RISULTATI.md`): a 250 MHz lr10 fa 5,6 volte Verilator senza corsia e 6,1 con la corsia. A 229,9 MHz, il massimo visto finora, 5,2 e 5,6. **Quindi adesso il lavoro più importante è il clock, non un'altra idea sul compilatore.**

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i documenti citati, i file cambiati nei quattro rami dell'altro account (traduttore `txxx7j`, più orologi `ocfkiu`, controllo dei pacchetti `n71r3k`, scambio `4odp16`), e che il numero di stadi oggi è 14 nel circuito e manca nei comandi di lancio (`lab/rtl-fpga/core-v4-shell/aws/lancia.sh`). I conti in "volte" sono rifatti in due modi: 250 MHz ÷ cicli ÷ 19,96 kHz.
- **RIPORTATO dal coordinatore:** il sì di Mirco alla corsia e i file che quel thread cambia.
- **STIMATO da me:** i giorni, dove non è scritta un'altra fonte.
- **NON verificato:** quale percorso ferma il core a 229,9 MHz: serve il file intero della sintesi del 24/12, che è sul computer di Mirco. Quanti clienti hanno un banco che risponde a ogni ciclo: nel repository non c'è un numero, e il lavoro 5 comincia da lì.

## 1. Da far partire adesso
| # | Lavoro | Scrive solo in | Giorni | Che cosa dà |
| --- | --- | --- | --- | --- |
| 1 | **Core a 5 stadi pronto per la sintesi, verso 250 MHz** | `core-v4-shell/`, `cl-v4-merge/`, `clock-250/` (nuova) | parte A 3-5; parte B da stimare nel suo piano | toglie il dubbio più grande dalla parte gratis. Senza, la sintesi proverebbe il core sbagliato (14 stadi) |
| 2 | **lr10 dal reset alla fine con i programmi nuovi**, con e senza corsia | `lr10-v4-run/` (nuova), un file nuovo in `.github/workflows/` | 3-4 | la prova più forte che il compilatore nuovo è giusto: oggi ogni programma è provato da stati a caso per 30-100 cicli |
| 3 | **Più divisioni del chip**, con la corsia e poi senza | `more-splits/` (nuova), un file nuovo in `.github/workflows/` | 1 | margine sul clock: ogni 1% di cicli in meno toglie circa 2,3 MHz a quelli che servono (227 con la corsia, 245 senza) |
| 4 | **Istruzioni più ricche, solo la prova del guadagno** | `rich-instructions/` (nuova) | 2-3 | dice se vale cambiare il formato, prima di mettere le mani al circuito |
| 5 | **Banco che risponde a ogni ciclo, studio** | `reactive-bench/` (nuova) | 1-2 | quali banchi ci cadono dentro, e come alzare il 2,5× |

Le cartelle sono in `lab/rtl-fpga/`, con i documenti nella cartella dello stesso nome in `docs/rtl-fpga/`. Nessuna è toccata dai quattro rami dell'altro account, né dal thread della corsia.

**File del thread della corsia, che nessuno di questi lavori cambia:** in `core-v4/`: `rtl/fnx4_macchina.sv`, `rtl/fnx4_passo.sv`, `rtl/fnx4_core.sv`, `modello/carica4.py`, `banco/banco4.cpp`; e la cartella `lane-circuit/`.

**Lavoro 1, parte A (3-5 giorni).**
- Numero di stadi nei comandi di lancio, senza valore di riserva, e nei rapporti: se il circuito costruito ne ha un numero diverso è un errore.
- Tutte le prove del core e del circuito lanciate a 5 stadi, guasti compresi. Finora c'è solo la versione corta: 305 casi, 256 eseguiti davvero (`RISULTATO-MENO-STADI-25-12.md`). Le configurazioni fisse di `core-v4/prove4.py` non hanno mai 5 stadi: il programma che lancia le prove a 5 sta in `clock-250/` e usa `prove4.py` e `guasti4.py` senza cambiarli.
- La forma da 324 core senza corsia: pronta. Quella da 306: solo griglia, maschera e parametri. Si chiude dopo l'innesto della corsia, e lo spazio con la corsia va ancora contato. **Nessuna sintesi parte.**
- Un comando nuovo in `lancia.sh` fa fallire il controllo di `small-cl/` (`make_commands.py --check`, provato da gstack): si prepara la modifica per quella cartella e si consegna senza applicarla.
- Lo spazio: `../multi-fpga/RISULTATI.md` scrive Block RAM al 92-95%, ma è il conto di prima. Con le forme nuove del 25/12, a 324 core, sono all'85,0% (`../fewer-bram/RISULTATI.md`, STIMATO).

**Lavoro 1, parte B: i percorsi lenti.** Sono **quattro**, tutti sotto 250 MHz (`SINTESI-V4-24-12.md`, 64 core): core 229,9; porta dell'host 230,5; raccolta e consegna 232,9; i pezzi che ha solo la v4 238,4. Conta il più lento: accorciarne tre e lasciare il quarto fermerebbe la strada senza corsia a 5,4 volte.
- Con la corsia il 5,5× chiede 227 MHz, o 236 con lo scambio lento: tutti e quattro sono già sopra 227, ma con 64 core e 14 stadi, non con 306 e 5.
- Adesso si lavora, **su una copia in `clock-250/`**, su raccolta e consegna, porta dell'host e reset troppo corto. I pezzi nei file della corsia aspettano che la corsia sia sul ramo comune.
- L'innesto si fa dopo quello della corsia. Prima si rilanciano le prove dello scambio del ramo `4odp16`: cercano righe esatte di `fnx4_passo.sv` e `fnx4_consegna.sv`.
- Il file intero della sintesi del 24/12 direbbe qual è il percorso lento vero. È sul computer di Mirco, 0 €: conviene chiederglielo. La parte A non lo aspetta.

**Lavoro 2.** Si fa girare lr10 su 8 FPGA dal reset alla fine e i segnali devono essere uguali a Verilator a ogni ciclo (491.400 cicli, come `../lr10-all-cores/`).
- **Le corse intere** usano il modello veloce, che non conta i ritardi. gstack ha stimato 14-17 ore con quello di `core-v4/`: si fa a pezzi, con lo stato salvato. Per prima cosa si misura quanto dura, anche con quello di `multi-fpga/`, che esegue la corsia.
- **I ritardi dello scambio** si provano a parte, su finestre corte e sul chip a 6 core: il modello che li conta ci metterebbe mesi (circa 325 giorni, STIMATO da gstack).
- Il programma senza corsia passa anche dal caricatore vero e dal programma host con 8 FPGA: le sue prove arrivano a 3. Quello con la corsia non può ancora: il programma host accetta solo il formato 4, la corsia è il 5.
- Parte insieme al lavoro 3. La corsa lunga aspetta la divisione scelta lì.

**Lavoro 3.** Prima con la corsia, 306 core: 6 divisioni nuove con 3 semi. Regola scritta prima: si cambia se la migliore batte `words-1` di almeno il 2% come mediana, e lo riconferma su tre semi nuovi. Poi, senza corsia, solo `words-1` e la migliore, con tre semi in più: lì il seme pesa molto (da 2.228 a 2.414 cicli). Macchine gratuite di GitHub: i lavori 2 e 3 insieme al massimo 12, perché il limite di 20 è in comune con l'altro account.

**Lavoro 4 e lavoro 5:** paragrafi 3 e 4.

## 2. Già partito: il circuito della corsia
0 €, circa 8 giorni. Abbassa il clock che serve da 245 a 227 MHz (236 con lo scambio lento). La corsia da sola regge 250 MHz in Vivado (`../corsia-lr10/RISULTATI.md`).
- **Consiglio per quel thread:** nei primi 2 giorni guardare con Yosys la corsia con gli incroci verso i core, spazio e percorso più lungo. Se rallenta il core o i 306 core non ci stanno, fermarsi e dirlo.
- **Prima del suo innesto** anche quel thread rilancia le prove dello scambio del ramo `4odp16`, che mettono guasti in `fnx4_passo.sv`.
- **La sintesi con la corsia** (9-20 €) è un altro sì di Mirco, dopo.
- **Dopo il circuito serve** il programma host per il formato 5 (`host-v4/src/check.c` accetta solo il 4): giorni non stimati.

## 3. Istruzioni più ricche: sì alla prova, non ancora al compilatore
**Che cosa sono:** spostare e tagliare bit dentro la stessa istruzione, invece di usarne due.
- **Perché adesso ha senso:** lo scambio è quasi nascosto, frena il calcolo (2.064 cicli contro 2.059 con la corsia). Ogni istruzione tolta ora può valere.
- **Quanto può dare:** il conto fatto finora toglie il 14% delle istruzioni su un chip a 6 core (`STRADA-5.5x-25-12.md`). Se diventasse tutto velocità, senza corsia a 229,9 MHz si andrebbe da 5,2 a circa 6,0 volte. **È il massimo, non una stima:** il calendario può essere fermato dalle catene, non dal numero di istruzioni. Sul chip a 6 core, a 5 stadi, i calendari già fatti danno −11% con 160 core, −1,6% con 324 e −6% su 8 FPGA (`lab/rtl-fpga/lavori-lanciabili/road/results/`). lr10 riempie i core più di quel chip: quale dei tre numeri gli somiglia lo dice solo la prova.
- **Non si scontra con la corsia** finché è modello e compilatore. Ma la corsia ha una sua unità di calcolo (`corsia.v`) e una sua tabella (`corsia-v4.csv`): la prova deve dire se l'istruzione nuova serve anche lì. Il circuito verrebbe dopo la corsia, perché tocca `fnx4_core.sv` e `fnx4_alu.sv`.
- **Perché non tutto subito:** 8-12 giorni per modello e compilatore, più contratto e circuito mai stimati. Il passo in più cade nello stadio più lento del core, quindi può togliere clock, cioè proprio quello che manca. E cambia il formato, che usano anche la corsia e il programma host.
- **La prova, 2-3 giorni:** si parte da `road/fuse.py`, che fonde già le coppie; su lr10 si rifà solo il calendario con il compilatore di stanotte, con e senza corsia, 3 semi. In più, in Yosys, il percorso più lungo del core con l'istruzione nuova. `multi-fpga/`, `lane-compiler/` e `core-v4/` si leggono e basta.
- **Regola scritta prima:** si propone il lavoro intero se (meno cicli) meno (clock perso) fa almeno l'8% come mediana. Fra 4 e 8% resta in riserva. Sotto 4% si chiude la prova e si scrive.

## 4. Il banco che risponde a ogni ciclo: sì, uno studio breve
Oggi la stima è circa 5.050 cicli, 2,5 volte a 250 MHz: il ciclo deve aspettare due viaggi dello scambio.

**Chi ci cade dentro:**
| Banco | Ci cade? | Fonte |
| --- | --- | --- |
| UVM con i nostri pacchetti | in generale no: gli agenti stanno accanto al chip, UVM legge i pacchetti e si ferma ogni tanto | `../uvm-attach/RISULTATI.md` |
| UVM attaccato ai segnali, senza pacchetti | sì, se il pilota aspetta le uscite a ogni ciclo | `../testbench-clienti/STIMA.md` |
| cocotb attivo a ogni ciclo | sì. Lì pesa anche il banco stesso, 20-200 µs per ciclo | come sopra |
| Programma che gira nella memoria del chip, come lr10 | no | `../multi-fpga/RISULTATI.md` |

**Quanti clienti:** non si sa. Il dato più vicino sono gli annunci di lavoro di 19 aziende: 15 usano soprattutto UVM, 2 cocotb. Non dicono quanti banchi rispondono a ogni ciclo.

**Che cosa può alzarlo, da misurare nello studio:**
- portare la parte che risponde dentro la FPGA, come fanno i pacchetti: è la strada più forte, perché toglie il viaggio;
- leggere senza aspettare il campanello (idea 2). **Qui toglierebbe cicli veri, ma su un viaggio solo dei due:** quello che va dal computer alla FPGA. Nell'altro è il computer che legge il campanello, dalla sua memoria. Sono 288 cicli (MISURATI, una lettura) o 533 (STIMATI per otto FPGA), al massimo: da 5.050 a 4.762 o 4.517, cioè da 2,5 a 2,6-2,8 volte;
- far partire prima le uscite che il banco guarda.

**Lo studio, 1-2 giorni:** contare nei banchi UVM e cocotb pubblici quanti piloti dipendono dalle uscite del ciclo prima; dire per ognuno se i pacchetti bastano; rifare il conto con i cicli nuovi. **Per il 4× con UVM questo studio non è una condizione.**

## 5. Le idee dell'altro account, con i numeri nuovi
| Idea | Adesso | Perché |
| --- | --- | --- |
| 1. Provare più divisioni | già usata (`words-1`); continua nel lavoro 3 | ha dato il 5,2% sui semi mai visti |
| 2. Leggere senza campanello | **riserva** | i ritardi permessi nascondono già lo scambio: con 1.919 cicli resterebbero da prendere 5 cicli su 2.064. Serve se lo scambio vero è lento (con la corsia al massimo il 4%) o per il banco del paragrafo 4. Tocca il circuito dello scambio, dell'altro account. Si riapre con la prima misura su FPGA vera |
| 3. Perché certi dati partono tardi | **riserva** | per lo stesso motivo: oggi quei dati non allungano più il ciclo |

## 6. Che cosa aspetta
| Lavoro | Che cosa aspetta |
| --- | --- |
| **Pacchetti UVM su lr10 intero** (3 giorni, più rifare `native_gen.cpp` per il formato nuovo, non stimato): dice se con gli agenti dentro il motore resta sopra il 5,40× che serve per il 4× con 22 agenti | che il controllo dei pacchetti (`n71r3k`) sia sul ramo comune. È il primo da far partire dopo questi |
| Innesto C delle memorie da file, primi 25 chip, banchi UVM pubblici | il traduttore; i banchi anche il guscio con più orologi |
| Circuito piccolo e scambio su una FPGA | l'altro account, poi il sì alle 32 vCPU |
| Resto del lavoro A3 del compilatore | `multi-fpga/` ne ha fatto la parte grande: programmi in formato 4 per 8 FPGA, 200 casi sul circuito. Che cosa manca rispetto a `../compilatore-v4/PASSAGGIO.md` §5 lo dice il lavoro 2, che usa il caricatore vero |
| Scrivere una memoria per nome dal banco UVM | il guscio con più orologi (`ocfkiu`) |
| Stampa, fine del test, prove RISC-V | il sì di Mirco |
| Sintesi di lr10 | il lavoro 1, il circuito della corsia, il sì alla spesa |

**Le date del lancio** vanno rifatte con questi risultati: lo fa il thread della tabella di marcia. La novità: il controllo del 5,5× ha adesso anche una strada senza corsia, se il clock arriva a 245 MHz.

## 7. Per chi apre i thread
Ordine se non si possono aprire tutti: 1, 2, 3, 4, 5. Ogni thread legge `CLAUDE.md`, questo documento e i documenti citati nel suo paragrafo, lavora dalla punta di `claude/agenti`, passa da gstack e da un revisore esterno, e salva sul ramo comune solo la sua cartella. Il lavoro 1 è l'unico che cambia file già in uso: prima dell'innesto controlla che nessun ramo aperto li abbia cambiati.

## 8. Revisioni
| Giro | Chi | Critici / alti / medi / bassi |
| --- | --- | --- |
| 1 | gstack: `plan-ceo-review`, `plan-eng-review` e `review` (`gstack/34-gstack-26-12.md`) | 0 / 1 / 7 / 5. Corretti tutti |
| 1 | revisore esterno nuovo | 0 / 1 / 2 / 3. Corretti tutti. Il rilievo alto è lo stesso: i percorsi lenti sono quattro |
| 2 | revisore esterno nuovo, sul testo corretto | **pulito**: 0 / 0 / 1 / 2. Corretti tutti con le parole del revisore |
