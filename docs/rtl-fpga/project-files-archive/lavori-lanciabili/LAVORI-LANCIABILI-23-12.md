# Quali lavori del piano possono partire adesso (23/12/2026, 09:06 UTC, ramo `claude/agenti` al commit 5b37bf53)

**In breve: possono partire in tre, e nessuno pesta i piedi a qualcuno. Il più urgente è la corsia, dal suo contratto (C1): se la corsia entra nel progetto, nel caso
peggiore non può aspettare nemmeno un giorno senza spostare la fine.** Gli altri due sono quelli fermati stamattina: lo scambio diretto fra FPGA (PCIM), come modulo a sé, che può aspettare almeno
3 giorni del piano, e il nucleo del programma host, che ne può aspettare almeno 9 (STIMATI). Al ritmo vero di Claude il PCIM può aspettare circa un giorno, il programma host circa 15.

**Che cosa decide la data.** Con i giorni del piano e la v4 è la seconda parte del compilatore, che non può ancora partire: aspetta la consegna della prima, prevista per oggi. Al ritmo vero di Claude è la **sintesi di prova della v4**:
è tempo di macchina e non si accorcia. I suoi comandi vanno chiusi per primi, e conviene che Mirco la lanci appena sono pronti e c'è il risultato della sintesi in corso.

**Serve il sì di Mirco per tutti e tre.** Sono a 0 €, ma dopo lo stop di stamattina anche i passi gratis aspettano il suo sì (`CLAUDE.md`, "Autorizzazione"). Per il programma host vale anche come sì a cominciare un pezzo della
fase 4 (r. 860-861): il nucleo soltanto, senza spese.
Con questi tre i thread di costruzione insieme passano da 3 a 6; il calendario del piano ne prevedeva al massimo 3 (r. 190). Il sì vale anche per questo.

È solo un controllo: niente lanciato, nessun messaggio ai thread, nessuna misura, nessun commit.
Etichette: MISURATO, STIMATO, DICHIARATO (dai thread), RIPORTATO. "g" = giorni da senior del piano. Righe del piano = `docs/rtl-fpga/PIANO-v4.md`.

**Regola usata.** Parte solo se: gli ingressi sono sul ramo; nessuno sta cambiando i file che scrive; quelli che legge sono fermi, o c'è un modo scritto
per non farsi male se cambiano; non è già fatto; non chiede spese né scelte ancora aperte. Un lavoro aspetta un altro solo se ne usa il risultato (§3 del piano).
Nel dubbio aspetta.

## Chi sta lavorando

| Lavoro | File che cambia | A che punto è (DICHIARATO) |
| --- | --- | --- |
| UVM | `lab/rtl-fpga/g1-g2/`, `lab/rtl-fpga/g0-u0/` | giro 17 di revisione |
| Preparazione della sintesi di prova del core v4 | `lab/rtl-fpga/core-v4-shell/`, `docs/rtl-fpga/core-v4/`; ha fatto anche "due ritocchi" al core, non ancora sul ramo | secondo giro di revisione, poi i comandi |
| Compilatore v4, prima parte | cartella non ancora sul ramo | terzo giro di revisione, poi la consegna |
| Sintesi del core di oggi, su AWS | nessuno | in corso (r. 125) |

La rimisura della corsia sui tre Rocket è finita alle 08:46 (commit cd46040b): **la scelta di Lf 4 è confermata** (`riporti-corsia/RIMISURA.md`, "In breve" punto 3).
Fuori dal progetto: una correzione di `lab/rtl-fpga/fase1/fnxir/converti.py` aspetta la chiusura di UVM. Nessuna delle tre parti qui sotto lo usa: lo userà il resto
del programma host, nella prova con PicoRV32 (`chip4.py` passa da `lab/rtl-fpga/fase1/prova_pico.py`), che oggi non parte.

## Quanto accorcia la fine

Conto con le stime e le dipendenze del piano (`calcolo-23-12/`: si rifà con `sh fai.sh`; programma `catena.py`, rifatto in `catena.awk` con un altro metodo, stessi numeri a meno dell'arrotondamento).
Margine = quanti giorni il lavoro può aspettare senza spostare la fine. Il primo numero è con la v4 (`lavori.txt`), il secondo con la strada B (`lavori_b.txt`),
contando prima la correzione della v4 e la seconda sintesi che il piano chiede (r. 471).

| Lavoro | Se la sintesi alla taglia di lr10 non aspetta la corsia | Se aspetta la prova gratis e poi Mirco dice no | Se aspetta anche il circuito della corsia |
| --- | --- | --- | --- |
| Corsia, contratto (C1) | fuori strada | **0,6** / **0** | **0,6** / **0** |
| Compilatore v4, seconda parte | **0** / 3,4 | **0** / 3,4 | **0** / 3,4 |
| Scambio fra FPGA (PCIM) | 4,1 / 3,5 | 7,1 / 6,5 | 15,1 / 14,5 |
| Programma e memoria nelle URAM | 6,6 / 4,0 | 9,6 / 7,0 | 17,6 / 15,0 |
| Programma host | 9,6 / 12,0 | 12,6 / 15,0 | 20,6 / 23,0 |

**Al ritmo vero.** I lavori di Claude vanno molto più veloci delle stime, le sintesi no. Contratto v4: 2,5 g stimati, 5 ore e mezza vere (`ISA-v4.md` r. 528), cioè 0,09. Con quel ritmo e le sintesi ferme al loro tempo (`lavori_ritmo.txt`, `lavori_b_ritmo.txt`, STIMATO):

| Lavoro | Senza aspettare la corsia (v4 / B) | Aspettando la prova gratis | Aspettando anche il circuito |
| --- | --- | --- | --- |
| Sintesi di prova della v4 | **0** / **0** | **0** / **0** | **0** / **0** |
| Compilatore v4, seconda parte | 0,8 / 3,4 | 0,6 / 2,9 | 0,6 / 2,9 |
| Corsia, contratto (C1) | fuori strada | 0,7 / 2,7 | 0,7 / 2,7 |
| Scambio fra FPGA (PCIM) | 1,2 / 3,5 | 1,8 / 3,8 | 2,5 / 4,5 |
| Programma host | 15,4 / 17,9 | 15,9 / 18,2 | 16,6 / 18,9 |

L'ordine dei tre lavori che partono è lo stesso.

Con i giorni del piano e la v4, aspettare la corsia sposta la sintesi alla taglia
di lr10 di 3 g (se poi è no) o di 11 g (con il circuito). La scelta è già prevista nel piano (r. 518-525) e si fa quando il resto è pronto.

Tre cose da sapere su questi margini (STIMATO; stesso conto, casi salvati nella cartella):
- **O8.** La tabella lo dà già tutto dentro la prima parte del compilatore, come dice quel thread (DICHIARATO). Se invece restassero da fare tutti i 3 g del piano, con la v4 la fine si allunga di 3 g e C1 può aspettare 3,6 g; con la B, se si aspetta la corsia, C1 resta a 0.
- **UVM.** Continua in parallelo come adesso, quindi non cambia niente, nemmeno al ritmo lento della fase 2 (al più 72 ore che restano). Diventerebbe critico, e il programma host con lui, solo se lo si fermasse fino a dopo i riscv-tests.
- **La strada B con la corsia.** Non è contato il passaggio di C1-C3 all'ISA v2 e C5a da rifare (r. 527-528): allunga la corsia, quindi C1 resta a 0 e gli altri margini crescono.

**La corsia va fatta da due thread, non da uno.** C3 (la corsia nell'interprete) usa le regole di C1, non il compilatore: può partire appena C1 è chiuso, insieme a C2.
Con un thread solo, se si aspetta la corsia, la fine si allunga di 1,4 g con la v4 (STIMATO, stesso conto).

## POSSONO PARTIRE ADESSO, in ordine

### 1. Corsia: il contratto (C1)

- **Cosa fa.** Scrive le regole della corsia per il core v4: posti, ritardi, banchi dei registri, codifica delle istruzioni, passaggio dei valori con i core normali, riporti (r. 495). È il primo passo della prova gratis a cui Mirco ha detto
  "Sì, nel piano" stamattina (r. 953).
- **Perché è il primo.** È quello con meno margine: se la sintesi alla taglia di lr10 aspetta la corsia, dopo 0,6 giorni di attesa (0 con la strada B; 3,6 se O8 è ancora tutto da fare) ogni giorno perso qui è un giorno in più sulla fine. E da C1 dipendono C2 e C3.
- **Ingressi, tutti sul ramo.** Contratto v4: `docs/rtl-fpga/isa-v4/ISA-v4.md`. Forma scelta: r. 483-489 e `docs/rtl-fpga/riporti-corsia/RIMISURA.md`. Ritardi, banchi e circuito della corsia: `docs/rtl-fpga/corsia-calendario/registri/RISULTATI.md` e
  `lab/rtl-fpga/corsia-calendario/registri/corsia.v`. Regola dei riporti: r. 505-511. Attenzione: in quel `RISULTATI.md` i VCPL dei due Rocket e un conto dei banchi sono superati; valgono quelli di `RIMISURA.md` §3.
- **Dove mi scosto dal piano, e perché.** La r. 126 fa aspettare a tutto C1-C5a la prima parte del compilatore, perché "partire prima vuol dire inseguire file che cambiano". Vale per C2, che usa il compilatore. C1 è un testo e non lo usa. Quindi parte
  solo C1; **C2 resta ferma fino alla consegna del compilatore.** Se Mirco vuole il piano alla lettera, C1 parte oggi stesso, subito dopo quella consegna.
- **Già fatto? No.** Cercato "corsia" in `docs/rtl-fpga/isa-v4/`, `docs/rtl-fpga/contratti/`, `lab/rtl-fpga/isa-v4/`, `lab/rtl-fpga/core-v4/`: nessuna regola della corsia. `corsia-calendario/registri/RISULTATI.md` r. 39 dice che la codifica non è verificata; il piano (r. 503) che non è scritta.
- **File che scrive:** una cartella nuova, `docs/rtl-fpga/corsia-v4/`, che nessun altro usa. **Non** tocca `ISA-v4.md`, che è del thread del core v4: la versione nuova del contratto si unisce quando quel thread chiude. In più, solo le righe di `RIMISURA.md` §3 nei quattro documenti detti sotto.
- **Se si sceglie la strada B:** posti, ritardi, riporti e parole delle istruzioni restano; pausa e zone doppie della v4 no. Circa 0,5-1 g su 2 (STIMATO); il piano prevede già il passaggio all'ISA v2 (r. 527-528).
- **Dove gira: contenitore di Claude.** È un testo, con al più piccole prove della codifica.
- **Stima: 2 g, 0 €** (r. 495: come l'ISA v1 in fase 2).
- **Da fare insieme, nello stesso thread:** correggere i numeri superati della corsia, già elencati riga per riga in `RIMISURA.md` §3 (in `corsia-calendario/registri/RISULTATI.md`, `corsia-calendario/RISULTATO.md`, `o8-memorie/RISULTATI-O8.md`, `lr10-fnxir/RISULTATI-LR10.md`).
  Sono documenti di lavori chiusi, che nessuno dei lavori in corso cambia (ultimo commit alle 01:02 di oggi). Poche ore (STIMATO), non sposta la fine e non si butta con la B.

### 2. Scambio diretto fra FPGA (PCIM), come modulo a sé

- **Cosa fa.** Il circuito con cui una FPGA scrive da sola nella memoria dell'host e le altre leggono. Serve in tutte le strade (r. 472). Solo il modulo, provato in
  Verilator; attaccarlo alla shell vera è un passo dopo.
- **Ingressi, tutti sul ramo.** Regole dei lotti: `docs/rtl-fpga/isa-v4/ISA-v4.md` r. 195-337. Le porte a cui si attacca: `lab/rtl-fpga/core-v4/rtl/fnx4_macchina.sv` r. 39-47. La shell di oggi, con
  il PCIM spento: `lab/rtl-fpga/fase3/f2/fnx_cl_f2.sv` r. 66 e seguenti. Tempi del PCIM su una FPGA vera: `lab/rtl-fpga/fase3a/RISULTATI.md` r. 71-77.
- **Già fatto? No.** Cercato "PCIM", "pcim", "awvalid" in `lab/` e `docs/`, e nel `git log`: la 3a ha misurato il PCIM con il generatore di traffico di AWS, non con un circuito
  nostro; `CONFRONTO-D4-stime.md` r. 137 dice "serve a tutti e non esiste". I tempi non vanno rimisurati.
- **File che scrive:** due cartelle nuove, `lab/rtl-fpga/scambio-pcim/` e `docs/rtl-fpga/scambio-pcim/`. Non le usa nessuno. **Non** tocca `contratti/CL.md`, `fase3/`, `core-v4/`: il contratto
  sta nella sua cartella e si porta in `CL.md` all'innesto.
- **Se si sceglie la strada B:** si butta poco, circa 0,5 g su 5 (STIMATO). La B riusa raccolta e consegna della v4 (`CONFRONTO-D4.md` r. 125), quindi le porte sono le stesse. Una condizione, trovata dalla
  revisione di stamattina (DICHIARATO): la B deve mandare ogni gruppo di righe tutto di fila.
- **Rischio da tenere d'occhio:** i "due ritocchi" al core v4. Se cambiano le porte r. 39-47 il modulo si adatta: si controlla quando quel lavoro arriva sul ramo, prima delle prove con le macchine vere.
- **Dove gira: contenitore di Claude.** Il risultato è "passa o non passa" e non dipende dalla macchina. Gli strumenti si installano in circa 5 minuti (MISURATO il 15/12, `docs/rtl-fpga/STIMA-fasi-0-1.md` r. 45).
  Per il core v4, più grande, le 2.009 prove durano 475 s e i 167 guasti messi apposta 2.528 s, con 4 processi (MISURATO, `lab/rtl-fpga/core-v4/risultati/prove4.json` e `guasti.txt`). Su GitHub si risparmierebbe poco. Solo se una
  prova di questo lavoro supera circa 1 ora il suo piano rifà il conto, con un caso uguale nei due posti.
- **Stima: circa 3 g, 0 €**, dei 5 della r. 472 (la divisione 3 + 2 è mia, STIMATO). Gli altri 2 sono l'innesto nella shell, che aspetta.
- **È secondo perché** se non si aspetta la corsia può aspettare solo 3,5-4,1 giorni.
- **Ordine:** `CONFRONTO-D4.md` §5 lo mette dopo la sintesi di prova. Si può anticipare perché serve a tutte le strade e non usa niente di quella sintesi.
- **Come ripartire:** dal thread già aperto, che ha tre bozze solo sul suo disco e un primo giro di revisione con 2 rilievi alti da correggere (DICHIARATO). Un thread nuovo le perderebbe.

### 3. Programma host: solo il nucleo

- **Cosa fa.** La parte della libreria C che non dipende dal core: lettura del programma, nomi, valori, deposito, registri derivati, fotografia, divisione delle corse. Si prova su una macchina finta.
- **Il piano lo permette:** r. 131, "La parte sul modello software può partire prima".
- **Ingressi, tutti sul ramo.** `ISA-v4.md` §2.6 (r. 142), §5.5 (r. 280), §6 (r. 339), §8 (r. 369), e il suo progetto `docs/rtl-fpga/runtime-host/PROGETTO-runtime.md` (giro 1 corretto, giro 2 da fare).
  Un buco già noto del contratto: nei `derivati` le costanti non hanno larghezza (`PROGETTO-runtime.md` r. 113). Non blocca: il progetto rifiuta i casi ambigui e lì il compilatore usa un nodo `const`.
- **Già fatto? No.** Cercato "runtime host", "programma host", "fnx_host", "fnxrt" in `lab/` e `docs/`, e nel `git log`: c'è solo `lab/rtl-fpga/fase3/host/fnx_host.c`, per il core di oggi, un Vcycle alla volta e senza nomi.
  I pezzi vicini non bastano: `carica4.py` e `modello_v4.py` sono in Python, `g1-g2/nomi.cpp` cerca i nomi per il guscio UVM. Il progetto li conosce già.
- **File che scrive:** `lab/rtl-fpga/runtime-host/` (nuova) e `docs/rtl-fpga/runtime-host/`. Nessun altro le usa.
- **Condizione per partire:** fino all'esito della sintesi di prova si ferma al nucleo. Restano fuori i tre pezzi in `src/v4/` (r. 47-51 del progetto) e le due macchine di prova (§7 del progetto), che servono solo alla v4. Così, se si sceglie la B, non si butta quasi
  niente. Senza questa condizione si butterebbero circa 4-5 g su 9,5 (STIMATO).
- **Dove gira: contenitore di Claude.** Passa o non passa, prove di un programma C piccolo: secondi o minuti (STIMATO).
- **Stima: circa 4 g, 0 €** (STIMATO: nucleo 2, corsa ed errori senza la v4 0,5, prove 0,75, revisioni 0,75), dei 9,5 del progetto (r. 153).
- **È terzo perché** ha il margine più grande.

## PARTONO APPENA ARRIVA UNA CONSEGNA

| Lavoro | Cosa aspetta | Note |
| --- | --- | --- |
| **Compilatore v4, seconda parte** (circa 9 g: i 10 di `PROGETTO-core-v4.md` §4 meno 1 dei registri, già nella prima parte) | la prima parte sul ramo, con la revisione chiusa: prevista oggi | **con i giorni del piano è il lavoro che decide la data con la v4.** Conviene lo stesso thread. Cominciare dai lotti e dall'ordine degli invii (3 g), che servono anche alla B. Le `XRCV` e le regole della v4 (3 g, più circa 1 di prove) si buttano con la B: dopo la sintesi di prova |
| **Corsia, C3** (2 g): nell'interprete | solo C1 chiuso | in un secondo thread, in file nuovi; le regole sono già scritte per la prova del Verilog (r. 497) |
| **Corsia, C2** (5 g), poi C4 e C5a | C1 e la prima parte del compilatore sul ramo (r. 126); C4 e C5a anche C3 | non aspetta la sintesi di prova. La rimisura del VCPL dentro C5a è già fatta (`RIMISURA.md` §1). Usa la prima parte a un commit fissato, perché la seconda parte cambia il compilatore |
| **Resto di O8** (il piano dice 2,5-3 g) | la prima parte del compilatore sul ramo: contiene già le memorie in 1 core su N (DICHIARATO) | **nello stesso thread della seconda parte, in fila e non in parallelo:** cambia gli stessi file del compilatore (`RISULTATI-O8.md` r. 223). Nel core il parametro c'è già (`fnx4_macchina.sv` r. 26): alla consegna si riconta che cosa manca |
| **Programma e memoria nelle URAM, coda degli `XSEND` nelle LUT** (1 g e poco più) | l'**esito** della sintesi di prova della v4 | cambia `lab/rtl-fpga/core-v4/rtl/`: se il clock non basta lì si fa prima una correzione, e con la B si lavora su un altro circuito. Aspettare l'esito non sposta la fine: dopo restano almeno 4 g di margine |

## DEVONO ASPETTARE

| Lavoro | Cosa aspetta |
| --- | --- |
| G3, G4 (con P0 e P1 sul guscio generato), U3, U4, U5 con il guscio, U5b | la chiusura di G1-G2 (r. 137, 138) |
| Pacchetti UVM | la chiusura del lavoro UVM (r. 140, 748). Il piano mette anche la scelta del chip e del banco come primo passo di quel lavoro, non prima |
| G5, U5c parte 2, P2, P3 | G4 e altri pezzi di UVM, più il sì di Mirco (r. 139, 141, 142) |
| cocotb, N2 | la prova finale della fase 5 (r. 143, 925) |
| Sintesi di prova della v4 | i suoi comandi, il risultato della sintesi in corso, e la lancia Mirco (r. 125) |
| Scambio veloce dentro il core di oggi; giro "corri da solo" nel core di oggi | servono solo se si sceglie la strada B (r. 472, 136). In quel caso, se non si aspetta la corsia, lo scambio veloce è il lavoro che decide la data: va lanciato subito |
| Innesto del PCIM nella shell; parte del programma host che parla con la shell | la scelta fra v4 e B, la chiusura di `core-v4-shell`, il modulo PCIM; per il programma host anche la simulazione della CL (r. 131) |
| Corsia C5b, C6, poi C7 | il compilatore per 8 FPGA e la scelta fra v4 e B; per C7 il sì di Mirco (r. 127, 128) |
| Sintesi alla taglia di lr10, poi le 30 | tutto quello che sta in r. 129 e 130; le lancia Mirco |
| Misura dello scambio su 8 FPGA | la quota AWS da 192 vCPU e il sì alla spesa (r. 122) |
| Prove su 1 FPGA, Gemmini su FPGA, fase 4 | le 30 sintesi (r. 133) e il resto del programma host (dipendenza messa da me: senza, il programma host avrebbe ancora più margine) |
| riscv-tests e `$display` sul modello | il programma host (r. 134); in più Mirco ha fermato quel thread il 22/12 e lo riapre solo lui |
| Simulazione della CL con il kit AWS | per la v4, la CL con il core scelto e lo scambio; è a pagamento (r. 448) |
| Gemmini rimisurato (N6a) e limiti del compilatore su Gemmini (N6c) | il compilatore v4 finito: oggi andrebbe rifatto. Ieri era l'unico lanciabile, ma già allora il consiglio era di aspettare |
| Guscio con più clock (ultimo pezzo di N5) | G1-G4 (`CONTROLLO.md` r. 277) |
| C6 del guscio (UVM con "corri da solo" su FPGA) | il programma host e la FPGA (r. 636) |
| N9, pacchetto chiuso | la fase 6; nel programma host è già una regola di disegno (r. 932) |
| N7 (Lotus) | la fase 4; i due chip non sono nel codice pubblico (DICHIARATO il 22/12) |
| N8 | la fase 4: i tempi pubblicati dagli altri, raccolti ora, andrebbero riletti (r. 931) |
| Due cicli in volo, banco della rete da 512, clock più lento nella CL | servono solo se i numeri lo chiedono (r. 402, 473, 474) |
| Leve di velocità in riserva | nessun lavoro finché i numeri non le chiedono (r. 934) |
| Riga di comando, CI, prova di un estraneo | le sintesi della fase 4 e la fine della fase 5 (r. 144, 145) |

**Già fatti, quindi non in elenco:** N1 sul core di oggi (commit dd33b9a7) e nel contratto v4 (`ISA-v4.md` §6); N3 per la parte su una FPGA (`lab/rtl-fpga/fase3a/RISULTATI.md`; la barriera ad attesa attiva si misura insieme alle 8 FPGA, r. 160), compresa la matrice 8 × 8 (`lr10-fnxir/RISULTATI-LR10.md` r. 36); N4 (`n4-memoria/`); N5 (commit 5b6af70b), tranne il guscio; P0 e P1 sul guscio a mano e U5c parte 1 (`g0-u0/RISULTATI.md` r. 209 e seguenti). Le misure gratis di `CONFRONTO-D4-stime.md` §6 non vanno fatte: quella procedura è superata (sua intestazione).

**Fuori dal piano, gratis ma non accorcia la fine:** aggiungere in `luce-giro4` il VCPL del Rocket a 6 core senza stato morto (2.187, già misurato) e rifare gli altri Rocket di Parendi (`lr10-fnxir/RISULTATI-LR10.md` r. 198). Non lo propongo adesso.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** dipendenze lette nel piano di stamattina; file e ultimi cambi con `git log`; ricerche dei doppioni scritte sopra; il conto dei margini in due modi.
- **NON verificato, perché non è sul ramo:** i "due ritocchi" al core v4, la prima parte del compilatore, le tre bozze del PCIM. Quello che ne scrivo viene dai messaggi dei thread.
- **NON verificato:** l'ora delle consegne "di oggi": dipende dalle revisioni in corso.
- **Vale adesso.** Va riguardato a ogni consegna dei quattro lavori in corso.

## Revisione

| Giro | gstack `review` completa (critici/alti/medi/bassi) | Revisore esterno nuovo | Esito |
| --- | --- | --- | --- |
| 1 | 0 / 1 / 5 / 4 | 0 / 1 / 3 / 3 | non pulito, corretto |
| 2 | 0 / 0 / 2 / 4 | 0 / 0 / 2 / 1 | nessun critico o alto; i medi (C3 in parallelo, margini con la strada B, numeri superati della corsia) sono corretti |
| 3 | 0 / 0 / 1 / 6 | 0 / 0 / 0 / 4 | il revisore esterno dà pulito; il medio di gstack (O8 e seconda parte del compilatore scrivono gli stessi file) e i bassi sono corretti |
| 4 | 0 / 0 / 2 / 2 | 0 / 0 / 1 / 0 | i medi (UVM messo per errore dopo i riscv-tests; con la B mancavano correzione e seconda sintesi) e i bassi sono corretti |
| 5 | 0 / 0 / 1 / 3 | 0 / 0 / 0 / 1 | nessun critico o alto; medio (mancava il conto al ritmo vero) e bassi corretti |

**Dopo il giro 5 mi sono fermato, come dice la regola.** La correzione dell'ultimo medio, cioè la tabella "Al ritmo vero", è controllata con i due programmi ma non riletta da un revisore nuovo. In tutti i giri dal secondo in poi i tre lavori e il loro ordine sono stati confermati.
