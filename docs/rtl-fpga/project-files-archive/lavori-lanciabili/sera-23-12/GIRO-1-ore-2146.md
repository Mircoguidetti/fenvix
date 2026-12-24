# Quali lavori possono partire adesso (23/12/2026 sera, ramo `claude/agenti` al commit 86e3ac6a)

**In breve: possono partire in tre senza pestare i piedi a nessuno. Uno subito, perché è già nel piano del weekend: la corsia C2. Gli altri due appena Mirco dice sì: la traduzione in inglese del programma host e la parte dell'innesto dello scambio che non dipende dalla sintesi.** Gli altri aspettano, con il motivo scritto.

**Aggiornamento 21:46 UTC.** Il coordinatore ha fatto partire i tre lavori alle 21:43, con le condizioni del primo giro. Il secondo giro conferma i tre sì ma corregge quattro condizioni:
1. **C2, commit da usare: 86e3ac6a, non 3e218e8e.** In 3e218e8e c'è il circuito v4 di prima della correzione del filo lento, e `chip4.py` lo fa girare. Compilatore, corsia, contratto, fase 1 e fase 2 sono identici nei due commit: non si perde niente.
2. **Traduzione: i conti dei guasti non resteranno uguali.** `guasti.py` r. 113 sceglie il guasto dal testo della riga: riga tradotta, guasto diverso. Rimedio: prima di tradurre, legare la scelta a file e numero di riga e rifare il conto di partenza; dopo, zero guasti non presi senza motivo scritto.
3. **Scambio: rifare le 271 prove così come sono non basta.** La CL usa il core con `HR` 1 e `DT` 2 (`core-v4-shell/rtl/fnx4_per_cl.sv` r. 21 e 57), il banco dello scambio non mette mai `HR`. Va aggiunto quel caso, in una copia del banco nella cartella nuova.
4. **Scambio: legge anche `core-v4/`**, al commit 86e3ac6a, e i file costruiti vanno nella cartella nuova con `FNXS_CARTELLA`.

È solo un controllo: niente lanciato da qui, niente misurato, nessun commit. È una lista di lavori, non un voto su chi li ha seguiti. Nessuno dei tre è in ritardo: C2 era prevista alla chiusura della prima parte del compilatore, la traduzione va fatta prima del lancio, l'innesto era previsto dopo la sintesi.
Etichette: MISURATO, STIMATO, DICHIARATO (dai thread), RIPORTATO. "g" = giorni da senior del piano. Righe del piano = `docs/rtl-fpga/PIANO-v4.md`.

**Regola usata.** Un lavoro parte solo se: gli ingressi sono sul ramo; nessuno sta cambiando i file che scrive; quelli che legge sono fermi o si leggono a un commit fissato; non è già fatto; non chiede spese o scelte aperte. Nel dubbio aspetta.

## Chi sta lavorando adesso

| Lavoro | File che cambia | Dove gira |
| --- | --- | --- |
| Compilatore v4, giro 7 di revisione, poi seconda parte | `lab/` e `docs/rtl-fpga/compilatore-v4/` | contenitore di Claude |
| Traduttore | `lab/` e `docs/rtl-fpga/traduttore-radice/` | contenitore e GitHub Actions (16 macchine) |
| UVM | `lab/` e `docs/rtl-fpga/g1-g2/` | contenitore di Claude |

Il thread del core v4 ha chiuso (7b10496d). La pagina Simulation del sito è ferma: aspetta che Mirco guardi la bozza (lista dei thread, 21:42 UTC). La sintesi la lancia Mirco, dal 24/12 sera o dopo. Le macchine della sintesi scaricano i file a un commit fissato: chi scrive sul ramo dopo non la tocca.

## Possono partire

### 1. Corsia C2 (la corsia nel compilatore): SÌ, adesso
- **Sì di Mirco:** il lavoro è nel piano approvato (`PIANO-v4.md` r. 126, 496 e 953; `CONTROLLO-WEEKEND.md` r. 25 e 53). Farlo partire un giro prima della chiusura del compilatore è **deciso da Claude, da rivedere**.
- **Perché non serve aspettare il giro 7:** r. 126 chiede "prima parte del compilatore v4 sul ramo", e c'è. `CONTROLLO-WEEKEND.md` r. 25 dice "si chiude la prima parte, usata a un commit fissato": qui si anticipa di un giro. I programmi del compilatore sono fermi dal commit 44b3d0f3 (23/12 09:18); dopo sono cambiati solo il controllo del programma finito e le prove (`controlla4.py`, che ora rifiuta tre errori in più, `coverage_check.py`, `prove.py`, `esegui.py`, `esegui_grande.py`). I giri 4, 5 e 6 non hanno trovato difetti nel compilatore.
- **Rischio e rimedio:** se il giro 7 trova un difetto nel compilatore, C2 sposta il commit e rifà le sue prove. All'inizio C2 scrive e fa rivedere il piano, quindi il codice comincia comunque dopo.
- **Rischio della sintesi:** se si va sulla strada B, C1, C2 e C3 si riportano sull'ISA v2 (r. 527). Il piano lo sa e dice lo stesso di non aspettare la sintesi. C2 tiene separate le parti solo v4 (ingresso da `XRCV`, pausa, formato dei file) da calendario e catene di riporto, che restano valide.
- **Scrive:** solo file nuovi, in una sua cartella con nome inglese, per esempio `lane-compiler/`, sotto `lab/` e `docs/rtl-fpga/`. Codice in inglese.
- **Legge, tutto al commit 86e3ac6a, con una copia intera del ramo** (il compilatore usa anche `fase1`, `fase2`, `fase3/modello`, `quota-scambio`, `o8-memorie`): `compilatore-v4/`; `corsia-calendario/registri/calendario_vincolato.py`, `corsia-lr10/corsia_lr10.py`, `corsia-v4/`, `core-v4/chip/chip4.py`.
- **Da scrivere nel compito:** gli ingressi del chip passano da `XRCV`, che la prima parte non fa: C2 lo fa da fuori, come `chip4.py`. Il VCPL si dà con questa nota.
- **Dove gira:** contenitore di Claude; il piano del thread lo controlla. **Stima:** 5 g del piano; alla velocità vista sul contratto v4 (0,09) circa mezza giornata (STIMATO).
- **Dopo, nello stesso thread:** C4 (0,5 g) e C5a (1 g, senza rimisurare il VCPL: è già in `riporti-corsia/RIMISURA.md`).

### 2. Traduzione in inglese di `runtime-host`: SÌ per i file, SERVE UN SÌ ALLA PARTENZA
- **Sì di Mirco:** la regola c'è (istruzioni del progetto: un pezzo alla volta, con le prove rifatte). Il metodo è nella chat del 23/12, 16:33-16:35 UTC: Mirco vuole tutto il codice in inglese e il coordinatore ha risposto che ogni pezzo si traduce quando chiude. Un sì chiaro a far partire questo lavoro non l'ho trovato, quindi serve.
- **Perché questo per primo:** chiuso (3f5c6861, 23/12 13:15); nessun programma di altre cartelle lo legge (cercato con grep in `lab/`, `docs/`, `.github/`); la sua seconda parte parte solo dopo la sintesi, e così nasce già in inglese.
- **Scrive:** solo `lab/rtl-fpga/runtime-host/`, più i percorsi e i nomi citati in `docs/rtl-fpga/runtime-host/`. **Legge:** `fase1/fnxir` e `fase2/compilatore`, al commit 86e3ac6a. I file in `docs/rtl-fpga/runtime-host/` non cambiano nome: `RISULTATI-scambio.md` §6 ne cita uno.
- **Non cambia:** comportamento, formato dei dati, numeri. Solo nomi, commenti, messaggi.
- **Attenzione, da scrivere nel compito:** `prove/guasti-noti.txt` ha 48 righe di codice copiate alla lettera e `guasti.py` (anche la lista `MIRATI`) le cerca nel sorgente. Si traducono insieme al codice. Partenza: 1.092 guasti, 1.041 presi, 48 noti, 3 che non compilano; dopo la traduzione i numeri cambiano se prima non si fissa la scelta (`guasti.py` r. 113). La regola è: zero guasti non presi senza motivo scritto.
- **Prove da rifare:** tutte: 25 secondi, 134 secondi con ASan, 21-33 minuti la lista dei guasti (MISURATI, `runtime-host`). **Dove gira:** contenitore di Claude.
- **Grandezza:** circa 5.170 righe in 18 file. **Stima:** 1 g (STIMATO).
- **Dopo, uno alla volta:** `fase5/riscv-tests-pico` (circa 600 righe, nessuno lo legge), poi `cocotb-k0` (circa 670 righe) con gli import di `cocotb-k1`, che è già in inglese e legge K0; prima di K2.

### 3. Innesto dello scambio, la parte che non dipende dalla sintesi: SÌ per i file, SERVE UN SÌ
- **Che cos'è:** due pezzi che servono uguali con la v4 e con la strada B.
  - (a) Host: le tre funzioni di `fnxs_piattaforma` (`leggi`, `scrivi`, `aspetta_us`) sull'OCL; gli anelli in un **file** di pagine grandi con `fpga_dma_mem_map` ("Questo è da scrivere", `RISULTATI-scambio.md` §6 punto 5); bus master con `setpci`; la chiamata all'avvio di `fnxs_spegni` su tutte le FPGA. `fnxs_spegni` c'è già e non si riscrive.
  - (b) Un modulo che avvolge `fnxs_scambio`: registro AXI in mezzo, segnali fissi, i 104 registri a 0x200-0x3FF (§6 punti 3 e 4).
- **Perché serve un sì:** il piano mette l'innesto dopo la sintesi. Questo è un anticipo non ancora concordato.
- **Che cosa resta dopo la sintesi:** collegare il modulo al core e alla CL. Quello tocca file che la correzione può cambiare.
- **Scrive:** solo una cartella nuova con nome inglese, per esempio `exchange-shell/`, codice in inglese, sotto `lab/` e `docs/rtl-fpga/`. Non tocca `fase3/`, `core-v4-shell/` né `CL.md`. **Legge:** `scambio-pcim/`, `core-v4/`, `fase3a/misura/piattaforma_vera.c`, `fase3/host/`, tutto al commit 86e3ac6a.
- **Prima cosa da fare:** rifare le 271 prove "core v4 vero" dello scambio con il core di oggi. Lo scambio è chiuso alle 14:16 (8127c472) e `core-v4/rtl` è cambiato dopo (8253f74d, d32e8751, 3763e9ae). Le porte sono uguali, l'interno no. In più il caso della CL, `HR` 1 e `DT` 2, con `vera_top.sv`, `vera.cpp` e `vera.py` copiati nella cartella nuova (con `HR` 1 la porta dell'host risponde più tardi). Si lancia solo il gruppo `vere`, con `FNXS_CARTELLA`.
- **Limite:** si prova con un SDK finto e in Verilator. `axi_register_slice` è un pezzo Xilinx che qui non c'è (`fase3a/banco/prove.sh` r. 35): si usa un sostituto nostro e lo si dichiara. Sulla F2 vera niente, finché non c'è una spesa approvata.
- **Rischio di lavoro perso:** se il PCIM non andasse sulla F2 resta il piano B dell'host, e i due pezzi si buttano. La posizione dei registri è una proposta: la conferma chi tiene `CL.md`.
- **Dove gira:** contenitore di Claude. **Stima:** 1 g dei 2 dell'innesto (STIMATO). **Fretta:** nessuna, lo scambio ha giorni di margine.

I tre insieme non si toccano: cartelle diverse, e nessun programma legge quella di un altro. Con i tre che già lavorano sono 6, sotto gli 8 di `CONTROLLO-WEEKEND.md` r. 43.

## Non possono partire adesso

| Lavoro | Motivo | Quando |
| --- | --- | --- |
| Lavori sulla CL | uno alla volta (`CONTROLLO-WEEKEND.md` r. 45): prima l'eventuale correzione, poi il collegamento dello scambio, anche insieme alle URAM, poi il clock più lento | dopo la sintesi |
| Memorie nelle URAM (1 g) | si cambiano `fnx4_core.sv` o `fnx_core.sv`, gli stessi file della correzione dopo la sintesi; e se funziona lo dice solo Vivado | dopo la sintesi |
| Clock più lento nella CL (3 g) | serve solo se il clock esce sotto 250 MHz; tocca la CL | dopo la sintesi, se serve |
| Collegamento dello scambio alla CL | porte e file dipendono dalla strada scelta | dopo la sintesi |
| Seconda parte del programma host | circa 5,5 g su 9,5 si buttano se si va sulla strada B (STIMATO) | dopo la sintesi |
| Compilatore seconda parte: lotti e ordine degli invii | stessi file della prima parte, stesso thread | quando chiude il giro 7, parte da sé |
| Resto di O8 | stessi file, stesso thread | dopo i lotti |
| Compilatore seconda parte: `XRCV`, formato v4, prove sul circuito | con la strada B si butta (circa 2,5 g, STIMATO) | dopo la sintesi, se resta la v4 |
| C4, C5a | usano C2, stesso thread | dopo C2 |
| UVM G3 e G4, con P0 e P1 | stesso thread di G1-G2 | quando chiude G1-G2 |
| U3, U4, U5b, U5 con il guscio, U5c parte 2, G5, pacchetti UVM (P2, P3) | stessi file di UVM | dopo G4 |
| cocotb K2; nuova corsa di K1 | aspettano G3; G3 e G4 | dopo |
| Test RISC-V su Rocket, benchmark, `$display` | aspettano la seconda parte del programma host | dopo |
| Pagina Simulation del sito | la bozza aspetta che Mirco la guardi; le altre pagine partono una alla volta, dopo quella approvata | non è un lavoro da lanciare |
| Correzione di `converti.py`, innesto del traduttore | file congelato finché lavorano traduttore e UVM | quando chiudono, e con il sì di Mirco |
| Traduzione di `scambio-pcim` | la leggerebbe il lavoro 3: mai insieme | prima o dopo il 3 |
| Traduzione di `corsia-v4`, `core-v4`, `core-v4-shell`, `isa-v4` | li leggono C2, il compilatore e la correzione dopo la sintesi | dopo |
| Traduzione di `fase1`, `fase2`, `fase3`, `g0-u0`, `g1-g2`, traduttore, compilatore | in uso adesso | alla fine |
| Unire `CORSIA-v4.md` in `ISA-v4.md` | C2 lo legge, e la v4 non è ancora confermata | dopo la sintesi e C2 |
| C5b, C6, C7, sintesi di lr10, 30 sintesi, misura su 8 FPGA, N2, N6a, N6c, N7, N8, N9, fasi 4-6 | aspettano la strada scelta, il compilatore finito o una spesa | come nella lista di stamattina |

## Non sono lavori da lanciare, ma correzioni di testo del coordinatore
- **Soglia di clock.** `PIANO-v4.md` passo 5 dice ancora 140 MHz, che vale per 3x. Per 5,5x, con le stesse formule di `core-v4/conti-d4/lr10_vero.py` (cambiato solo 3 in 5,5, fuori dal repository), lr10 a 266 core nel caso pesante e senza corsia vuole **165-298 MHz** con la v4 e 170-292 con la B; 309 con il programma più lungo del 7 % (STIMATO). A 250 MHz quindi 5,5x si raggiunge in una parte dei casi, non in tutti: contano quanto presto partono gli ultimi invii, O8 a 331 core e la corsia. `PIANO-sintesi-v4.md` r. 151 lo accenna già.
- **`CLAUDE.md` r. 56** dice ancora di fermarsi dopo 5 giri; la regola del 23/12 dice che non c'è un massimo.
- **`PIANO-v4.md` r. 472 e `CONFRONTO-D4.md` r. 88:** lo scambio è 5 g più 2 di innesto, non 5 in tutto.
- **`ISA-v4.md` r. 388:** le costanti `["k", v]` dei `derivati` non hanno larghezza. È una riga, la scioglie il compilatore nella seconda parte.

## Dove ho cercato se era già fatto
`git log` del ramo; cartelle `lab/` e `docs/rtl-fpga/` di ogni lavoro; `RISULTATI*`; `LAVORI-LANCIABILI-23-12.md`; `CONTROLLO-WEEKEND.md`; `controllo-piano/CONTROLLO.md`. Per C2: nessun programma mette la corsia nel compilatore v4. Per l'innesto: ci sono solo `fase3a/misura/piattaforma_vera.c` e `fase3/host/`, che usano pagine grandi senza file o un altro protocollo.

## Controlli fatti
| Giro | gstack `review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 critici / 0 alti / 5 medi / 5 bassi | 0 / 1 / 7 / 6 | corretti tutti |
| 2 | 0 / 0 / 4 / 2 | 0 / 0 / 4 / 3 | corretti tutti; ogni sì e ogni no confermato |

Il revisore esterno è un'altra istanza di Claude, con solo i file e la domanda (Codex non è installato). gstack 1.114.0.0, senza i suoi programmi. Tutti e due confermano: nessuna collisione fra i tre lavori, né con i tre in corso; nessun "no" da girare in "sì".

## Non verificato
- Un terzo giro sulle correzioni del secondo non è stato fatto: i tre lavori erano già partiti e ognuno fa rivedere il proprio piano. Il commit di C2, la scelta dei guasti e `HR`/`DT` li ho ricontrollati io sui file.
- Non ho rilanciato le prove di nessun pezzo: i tempi sono quelli scritti nei loro risultati.
- Il giro 7 del compilatore non era ancora sul ramo alle 21:42 UTC.
- Le stime dei lavori 2 e 3 sono mie, non del piano.
