# Piano E2: lo scambio fra FPGA nel circuito v4, e le memorie dei core nelle URAM (24/12/2026)

Lavoro E2 di `lab/rtl-fpga/tabella-di-marcia/works.csv`; ingressi, trappole e prove di chiusura in `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-sintesi.md`.
Codice, in inglese: `lab/rtl-fpga/cl-v4-exchange/`. Costo 0 €. Le scelte sono "decise da Claude, da rivedere". Base: ramo `claude/agenti`, file di partenza come al commit 48655716.

**Che cosa si fa:** (1) lo scambio vero al posto dell'anello di prova, con un bit che azzera solo i core; (2) programma e dati di ogni core in due URAM.
**Che cosa non si fa:** clock più lento (E3), coda degli `XSEND` nelle LUT e maschera delle memorie (K1), programma host (H1), sintesi, server, spese. I file degli altri non si toccano.

Parole: **CL** è la parte nostra dentro la FPGA di AWS; **ponte** è il pezzo della CL che porta le richieste dell'host ai core; **URAM** e **Block RAM** sono le memorie della FPGA, grandi e piccole; **guasto** è un errore messo apposta per vedere se le prove lo trovano.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** `fnx4_per_cl.sv`, `fnx4_cl.sv`, `fnx4_macchina.sv`, `fnx4_core.sv`, `exchange_shell.sv`, il top `fnx_cl_f2.sv`, i banchi di `core-v4/`, `core-v4-shell/`, `exchange-shell/`, `scambio-pcim/` e la shell finta `piattaforma_cl.cpp`; `CL.md`, `SCAMBIO.md` §4-5.
- **Verificato nella documentazione AMD** (UG901, Inference Capabilities): le due porte di una URAM lavorano in ordine, prima A e poi B. Se legge A e scrive B si ha il valore vecchio, al contrario quello nuovo; Le scritture a byte ci sono.
- **NON verificabile gratis:** il clock, che cosa fa davvero Vivado con queste memorie, la shell vera.
- **Primo giro di revisione** (`gstack/01-*`, `01b-*`): 2 alti, 4 medi, 6 bassi, tutti con prova; corretti qui sotto. Due valgono anche per il controllo: la trappola "stesso indirizzo" vale per la riga intera, e contare le URAM con `-uram` non prova niente.
- **Secondo giro** (`02-*`, `02b-*`): 0 critici, 0 alti, 1 medio, 3 bassi; corretti, e li rilegge il revisore del pezzo 1.
- **La lettura ufficiale della sintesi non c'è ancora** (`SINTESI-V4-24-12.md`: numeri RIPORTATI). Si riguarda prima del pezzo 2: se dice strada B il pezzo 2 non si fa.

## 1. I file
| File | Che cosa è |
| --- | --- |
| `make_rtl.py` | fa i file generati da quelli degli altri con sostituzioni scritte una per una (ognuna deve trovarsi una volta sola); `--check` dice se il risultato nel repository è quello. Le sostituzioni sono anche l'elenco dei cambi da riportare |
| `rtl/fnx4_cl.sv` (generato) | il ponte di `core-v4-shell`, con le porte dello scambio, i parametri e il bit di `rst` |
| `rtl/fnx_cl_f2.sv` (generato) | il top della fase 3: `exchange_shell` al posto della sezione PCIM di AWS, l'OCL passa da lui |
| `rtl/fnx4_core.sv` (generato, pezzo 2) | il core con le due memorie nuove |
| `rtl/fnx4_per_cl.sv` | la macchina v4 per il ponte, senza anello: porte dello scambio verso fuori |
| `sources.txt` | l'elenco dei file, uno solo per tutti gli strumenti |

Nomi dei moduli, dei file e dei livelli (`u_fnx/u_m/u_m4`) restano quelli di oggi: i comandi AWS e i banchi li cercano così. In `sources.txt` c'è l'impronta (sha256) di ogni file preso dagli altri, anche di quelli usati così come sono: `make_rtl.py --check` si ferma se uno cambia, e tutte le prove lo lanciano per primo.

## 2. Pezzo 1: lo scambio
```
shell OCL ──► exchange_shell ──► OCL del ponte (fnx_cl) ──► porta dell'host della macchina v4
                   │  ▲
shell PCIM ◄───────┘  └── tx, cr, rx, cred ──► macchina v4 (attraverso il ponte)
shell PCIS ─────────────► ponte
```
- **Collegamenti:** quelli di `exchange-shell/RISULTATI.md` §4; `rx_pronto` = 1. Lo scambio e il ponte hanno lo stesso reset, quello della shell passato da due registri.
- **Bit di `rst` dei soli core:** registro OCL **0x30**, bit 0, si scrive e si rilegge. A 1 tiene in reset la macchina v4, non il ponte e non lo scambio. 0x28, 0x2C e 0x3C no: `prova_registri_ocl` li vuole a 0. Da 0x34 a 0x38 restano liberi.
- **È un livello, non un impulso:** l'host scrive 1, rilegge, scrive 0, rilegge, e solo dopo carica (l'ordine fra OCL e PCIS non è garantito). Dura quanto vuole l'host, e si può rileggere. I registri senza reset lungo le strade dei core si svuotano in 35 cicli a 8 × 8 (`fnx4_passo.sv:50`): una prova usa anche il reset più corto che l'host riesce a fare.
- **Niente errori silenziosi:** a core in reset la macchina butta le richieste. Una scrittura, o una lettura di un core, in quel momento accende il **bit 4 di 0x08** (oggi libero). Senza, un host che dimentica di rimettere 0 caricherebbe nel vuoto. Il bit 4 si accende anche se il bit passa a 1 con una scrittura PCIS non finita, o con una richiesta appena partita: quella si perde nel registro d'ingresso della macchina.
- **Parametri** `DP`, `DT`, `CP`, `XF`, `CN`, `NLOT`, `NAG`, `NRAC`, `NCON`, `NRIGHE`, `P` dal top alla macchina, con i valori di oggi se non detti. `MEM_MASK` resta.
- La zona 6 dell'anello (freno, conti) sparisce: legge 0.
- **Regola per l'host, invariata:** il bit si usa solo con lo scambio spento e `fermo` (SCAMBIO §4, regola 7). Il circuito non lo controlla.

## 3. Pezzo 2: programma e dati nelle URAM
- **Programma:** 4.096 × 64, già della forma giusta: si chiede la URAM con `ram_style = "ultra"`.
- **Dati:** 16.384 parole da 16 bit diventano 4.096 righe da 64: riga = indirizzo / 4, quarto = i 2 bit bassi. Si scrive un quarto per volta (i permessi di scrittura della URAM sono a byte). In lettura il quarto si sceglie dopo la memoria, con i 2 bit bassi tenuti in un registro.
- **Lettura da 1 ciclo, come oggi,** senza registri in più e senza il parametro per averli: nessuno strumento gratis dice se serve. Se il file della sintesi dirà che serve, è una riga di E3 (con le trappole già scritte nel controllo).
- **Lettura e scrittura allo stesso indirizzo nello stesso ciclo.** Programma: succede solo quando scrive l'host, che quella lettura la butta. Dati: ISA §2.4 vieta una `LLD` con una `LST` in volo sulla stessa **parola**, e il modello la rifiuta. **La stessa riga con un'altra parola invece è permessa**, e la URAM lavora a righe: lì i tre quarti non scritti devono uscire giusti. Con le scritture a byte di AMD succede in tutti e due gli ordini delle porte, perché quei byte non cambiano.
- **Come si prova:** una memoria che, quando lettura e scrittura cadono sulla stessa riga, dà a caso **solo** il quarto scritto; una prova a mano con tutte le 12 coppie di quarti diversi, `LLD` a L − 2 cicli dalla `LST` (a cavallo di due periodi non può succedere: una scrittura finisce dentro il suo periodo, ISA §2.2; provato, il modello la rifiuta) (`prove4.py` da solo non ci arriva: 1.528 dei suoi 2.022 casi, provati dal primo revisore, nessuna volta); il guasto "tutta la riga a caso", che deve essere visto.
- **Misure piccole:** `W` non multiplo di 4 arrotonda le righe in su; oltre `W` si legge 0 e non si scrive, come oggi. Con 64 KiB per core sono due URAM.

## 4. Prove (i numeri sono quelli delle prove di chiusura del controllo)
| # | Prova | Come |
| --- | --- | --- |
| 1 | i 271 programmi "core v4 vero" dalla CL intera | il circuito simulato è **il top `fnx_cl_f2` con il `cl_ports.vh` di AWS**, 1-4 FPGA. L'host passa solo dalle porte della shell: caricamento, letture e avvio da OCL e PCIS con le sole funzioni di base di `fnx_host.c` (`fnxh_scrivi`, `_leggi`, `_blocco`, `_macch_*`: `fnxh_avvia` e `fnxh_aspetta` non vanno bene per la v4) e la shell finta della fase 3 adattata ai nomi del top; stato, j ed errori si leggono dai registri 2, 6 e 3, svuotando gli anelli mentre si aspetta; scambio con `exchange_platform.c`; `rst` con il bit nuovo; alla fine di ogni programma 0x08 deve essere 0. Si riusano `real_cores.cpp` e `patches.py`, copiati al momento. Così si provano anche i fili del top, che il lint non vede. In più il top si costruisce **senza nessun parametro detto da fuori** e si rileggono le misure dai registri 18-20: devono essere quelle di oggi (la sintesi usa proprio quei valori) |
| 2 | il core nuovo contro il modello e contro il core di prima | `prove4.py` intero con `FNX4_RTL` su una cartella con il core nuovo e il banco così com'è (non serve tradurre l'indirizzo di `mem`: righe da 64 bit e parole da 16 sono gli stessi byte nella memoria del PC). Poi le stesse prove con **i due core affiancati**: stessi ingressi e stesso contenuto di partenza (a caso, copiato dal primo al secondo), e a ogni ciclo si confrontano tutte le uscite e tutti i registri interni; delle memorie una riga per ciclo, girando sempre su tutto il contenuto. Nessuna eccezione: nel simulatore le due memorie danno lo stesso valore anche quando si legge e si scrive insieme. La memoria con il quarto a caso si usa contro il modello, non qui. Più la prova a mano del §3 |
| 3 | il ponte | copia di `prove_ponte.py` sul ponte nuovo, porte nuove nelle due macchine finte. Per 0x30 e il bit 4 una prova sua. Di `prove_cl4.py` una tabella gruppo per gruppo (resta, cambia, cade), e i gruppi che restano o cambiano **girano** sulla CL nuova con lo scambio e una memoria dell'host simulata, `grande` compreso (8 × 8 core, L 14, 16.384 parole: le misure della sintesi) |
| 4 | scambio pieno e regola 7 | con un **programma fatto apposta** (i 271 lasciano nell'anello al più 48 righe su 512): ogni FPGA manda all'host tante righe da riempire l'anello più piccolo (A = 9, 512 righe) e la memoria dello scambio (508), senza che lui legga: la macchina deve aspettare davvero (`tx_pronto` basso, contato) e tenersi in coda almeno un lotto vecchio intero. In più, gli stessi casi con l'host che **ricomincia a leggere**: ogni riga fermata deve arrivare ed essere quella del modello. L'host smette di leggere finché **ogni** FPGA ha un messaggio pronto e niente posto (registro 23 che cresce); l'attesa ha un tetto di cicli, e se scade la prova è fallita; poi spegnere, `fermo`, bit a 1 e a 0, 1 ms, anelli azzerati, sessione nuova, ricarica, e una corsa con lo stesso numero di corsa confrontata con il modello. Fra l'accensione e l'avvio non deve arrivare niente, e gli ingressi della seconda corsa sono diversi. **Senza `rst` deve fallire, e per il motivo giusto**: vale solo se all'host arriva davvero un lotto o un credito vecchio, non se la macchina è solo rimasta ferma. Si contano i casi, uno almeno con la macchina già ferma e righe vecchie in coda |
| 5 | guasti | uno alla volta in ogni riga nuova: macchina, ponte, top, memorie. Tutti visti, o scritto perché non cambiano niente |
| 6 | top e spazio | lint con le porte di AWS e il filtro della fase 3 (quello di `core-v4-shell` nasconde gli avvisi del top, che adesso ha righe nostre). Yosys **senza** `-uram`, così decide `ram_style` e non Yosys: per core al più 5 Block RAM e 2 URAM. **Devono fallire** il core di oggi e il core nuovo senza `ram_style`, una memoria per volta (con `-uram` passerebbero tutti). Percorso più lungo contro quello di prima (STIMATO) con copie di `stima_yosys.py` **e** `tempi_yosys.py`: la URAM conta come registro, con il ritardo preso da un documento AMD, e si controlla che ci siano partenze e arrivi da URAM |
| 7 | elenco dei cambi da riportare | in `RISULTATI.md`, senza farli: `core-v4/`, `core-v4-shell/`, `CL.md`, `fnx_cl_mappa.h`, comandi AWS. Dentro c'è anche: nel rapporto della prossima sintesi guardare le URAM per core e quale porta legge e quale scrive |
| 8 | gstack e revisore esterno | a ogni passo, fino a zero critici e alti |

**Dove girano:** le lunghe (1, 2, 3, 5) su GitHub Actions, al massimo 6 macchine gratuite insieme (`.github/workflows/cl-v4-exchange.yml`, parte solo quando cambia `lab/rtl-fpga/cl-v4-exchange/github/run.txt`), con Verilator tenuto in cache. Le corte qui. Niente chiavi, niente artefatti.

## 5. Ordine
1. Pezzo 1: `make_rtl.py`, macchina, top; prova 1 con il core di oggi; prove 3 e 4; guasti; revisione; push.
2. Si riguarda `SINTESI-V4-24-12.md`.
3. Pezzo 2: core; prove 2 e 6; di nuovo 1 e 4 con il core nuovo; guasti; revisione; push.
4. `RISULTATI.md`, revisione finale.

## 6. Rischi
| Rischio | Che cosa si fa |
| --- | --- |
| Vivado non mette la memoria dati nella URAM | la forma è quella scritta da AMD; il rapporto della prossima sintesi conta le URAM per core. Piano B: la macro `xpm_memory_sdpram` |
| Il selettore del quarto allunga il percorso | Yosys dice di quanti livelli; la cura è un registro in più, in E3 |
| Simulare il top di AWS è troppo lento | stesso circuito, senza lo stub della DDR |
| Un altro thread cambia un file di partenza | `make_rtl.py --check` si ferma |
| La strada B | il pezzo 1 serve uguale: cambia solo chi sta dietro le porte `tx`, `cr`, `rx`, `cred` |
