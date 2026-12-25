# Sintesi di prova del core v4 (piano, 23/12/2026)

**Richiesta.** Mirco, 23/12 07:28 UTC, sulla scheda: "Sì, core v4 con sintesi di prova" (preparo la sintesi a 0 €, poi la lancia Mirco, 9-20 €; se il clock è sotto il 95 % della strada B si fa la B). È il passo 1 di
`CONFRONTO-D4.md` §5; il passo 2 (la sintesi) lo lancia Mirco. Io non lancio niente su AWS.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato nel codice:** il ponte di oggi (`fase3/rtl/fnx_cl.sv`) parla con la macchina solo con la porta dell'host e la traccia, che nel core v4 sono uguali di forma; quel filo lento nella v4 c'era uguale; il kit AWS al commit `c0671419` legge tutti i
  `design/*.sv` e `*.v` e fa `synth_design` senza cambiare i nomi (gerarchia "rebuilt", quella predefinita).
- **Verificato con prove** (`lab/rtl-fpga/core-v4-shell`, tutte rifacibili con i comandi del suo `LEGGIMI.md`): i punti 1-5 di §3 e l'area di §6.
- **NON verificato, e gratis non si può:** che Vivado legga il codice della v4, quanto dura, il clock, il posto vero. Li dice la corsa.
- **RIPORTATO (dal coordinatore, 23/12):** la sintesi del core di oggi dà 112,9 MHz (MISURATO su AWS). Il percorso peggiore va dal ponte dell'host (`p_riga`) a un registro dei core (`plen`). Il rapporto non è nel repository.

## 1. La domanda a cui la corsa deve rispondere
Il clock della v4 è almeno il 95 % di quello della B? (`CONFRONTO-D4.md` §5 passo 2, ogni clock conta al più 250 MHz.) Servono, dalla stessa corsa, il percorso peggiore di ogni pezzo, diviso fra
quello che ha solo la v4 e quello che la B avrebbe uguale. La regola che ne tira fuori sì o no è in §4.

## 2. Come si attacca
Il top di AWS `fnx_cl_f2.sv` della fase 3 si usa **così com'è**. Al posto di `fnx_macchina` si mette un modulo con lo stesso nome e le stesse porte, scritto qui, con dentro `fnx4_macchina` e l'anello
(`SENZA_MEM` è `MEM_MASK` al contrario; `o_corre`, `o_ciclo` e `t_xslot`, che la v4 non ha, servono solo al banco e il top li lascia scollegati). Il ponte è una copia di quello di oggi con pochi cambi scritti in un programma:

```
 shell AWS ── fnx_cl_f2.sv ── fnx4_cl.sv ────────── fnx_macchina (nuovo: fnx4_per_cl.sv)
 (non cambia)  (non cambia)    (fnx_cl.sv, con la    ├─ fnx4_macchina, 8 × 8 core, L 14, W 16.384, registri sulla porta dell'host
                               risposta 7 cicli dopo) └─ fnx4_anello: righe in uscita → fila → righe in arrivo
                                                                     crediti in uscita → fila → crediti in arrivo
```
- **I fili larghi (aggiunto il 23/12, dopo il risultato del core di oggi).** Il core di oggi si ferma a 112,9 MHz perché un registro del ponte arriva a tutti i 64 core in un ciclo solo, e i core sono sparsi su tutto il chip. Nella v4
  c'era lo stesso filo, e altri con lo stesso difetto. Ora **nessun registro arriva dentro tutti i core, e nessuno dipende da tutti**: lo controlla `stima_yosys.py` (`larghi` in `tempi_yosys.py`) sulla rete di Yosys. Una sola eccezione, stampata a parte:
  `r_addr`, che nel codice ha una copia per core e che Yosys unisce perché le letture sono uguali (in Vivado `keep` le tiene separate).
  Resta, per scelta, il salto da un registro solo alle 64 copie: è lungo quanto il chip, ma con al più 3 livelli di logica, e Vivado può copiare il registro di partenza. Se basta lo dice la corsa.

| Filo | Prima | Ora |
| --- | --- | --- |
| host → core (indirizzo, dati, comando) | dal ponte ai registri di tutti i core, con la scelta fra i due ponti in mezzo | tre registri: uno vicino al ponte, uno che ha già scelto il core, uno per core |
| core → host (letture) | una scelta fra 64 core, fino ai registri del ponte | tre registri: uno per core, uno per riga di 8 core, uno in fondo |
| `av`, `fine` (i core emettono, fine del periodo) | l'ultimo dei DP registri, uno per tutti | l'ultimo dei DP registri è di ogni core: stessi cicli |
| motore non fermo, preparazione, `Rnd`, bit basso di j | dai registri del passo a tutti i core | un registro per core: stessi cicli. Solo la fine della corsa si vede un ciclo dopo |
| reset | dal registro del top ai core (con le copie nuove; prima non ci arrivava) | un registro in mezzo, che arriva alle copie di ogni core e ai registri per core di raccolta e consegna (`togli`, `cv`); errori e richieste dei core non lo usano |
| errori dei core | 64 core in un registro | un registro per core e uno per riga: si vedono 2 cicli dopo, sempre prima che la corsa sia finita |

  Le copie sono registri uguali fra loro: `keep` dice alla sintesi di non unirli (UG901), e il kit passa già `-keep_equivalent_registers`. Chi piazza può ancora copiarli.
- **Il ponte: le letture si chiedono in fila.** Con la risposta 7 cicli dopo, il ponte di oggi, che aspetta ogni battuta, farebbe 16 cicli per battuta invece di 10: una lettura da 8 KB passerebbe i 2.000 cicli (8 µs) dopo i quali la shell
  si blocca. L'hanno trovato le prove. Ora si chiede una battuta mentre arrivano le risposte di quella prima: 8 KB in 1.125 cicli, contro circa 1.300 del ponte di oggi (MISURATO in Verilator con la shell finta di P9). Per le
  scritture non cambia niente. `fai_ponte.py` applica i cambi a `fnx_cl.sv` e si ferma se quello cambia; tutto il resto, e quello che l'host vede (`CL.md`), è uguale.
- **Cosa resta scomodo.** I registri diretti dell'OCL arrivano a 16 dei 21 registri della macchina v4: gli altri passano dall'accesso indiretto, che c'è già. Il ponte crede che ogni indirizzo di macchina che finisce per 1 sia
  l'`avvio` e lo rifiuta se una scrittura PCIS non è finita: rifiuta anche qualche scrittura innocua, mai il contrario. Per la prova va bene; il contratto della CL v4 si scrive con la CL vera (PCIM, passo 3 di D4).
- **L'anello.** Con le porte ferme a zero il sintetizzatore toglie raccolta e consegna. L'anello rimanda alla FPGA quello che manda, con un registro in entrata, una fila da 32 righe e un registro in uscita. `tx_pronto` e `cr_pronto`
  dipendono davvero da quanto è piena la fila, così resta anche la logica che ferma le uscite. Le righe per l'host (`tx_a` = 255) non hanno nessuno che le prenda: l'anello le butta, le conta e restituisce il credito
  con il numero che portano. Quel numero lo sceglie chi carica: le prove ci scrivono il numero locale del lotto (il caricatore di oggi ci mette quello globale, e il credito andrebbe a un altro lotto). I crediti delle righe per l'host
  passano prima; gli altri aspettano nella loro fila.
  Quattro registri nella zona 6 della macchina: freno (cicli fra una riga e l'altra, per riempire la fila nelle prove), righe passate, righe per l'host, fila piena almeno una volta. È logica solo della prova.
- **Due parametri diversi da quelli di partenza:** DT = 2 e DP = 3 (erano 1 e 2). Sono i registri fra raccolta o consegna e core, e fra passo e core: con 64 core sparsi sul chip un registro solo per verso è poco. Con la decisione
  in due cicli della consegna (sotto) costano al più 13 cicli per Vcycle con 7 lotti in arrivo (STIMATO), solo quando lo scambio decide la durata: su 749-1.401 cicli al più l'1,8 %. La decisione da sola, con le quantità di Rocket, ne costa 1
  se i valori partono insieme (788 contro 787) e 6 se sono sparsi (387 contro 381; MISURATO con `scambio_a2.py`). E le prove del core coprono DT 1-12 e DP 1-16. *Deciso da Claude, da rivedere.*
  Un registro in più serve solo se resta un registro: la sintesi ne può trasformare alcuni in una memoria a scorrimento (`SRL16E`), che sta in un punto solo. `r_via`, `r_fine` e `r_j` del passo, `togli`, `testa` e `passo` della raccolta, le scritture della
  consegna hanno `shreg_extract = "no"`, l'attributo che AMD dà per questo caso (UG901, UG1387). Yosys non lo guarda: la conferma la dà la corsa.
- **Due catene di logica del core v4 accorciate prima di pagare** (trovate in revisione con Yosys: 28 e 21 livelli, contro i 7 della ALU): la scelta del lotto nella consegna è ad albero, la parola di un core nella raccolta si prende
  con un indice. Fanno quello che facevano prima: dimostrato per tutti gli ingressi (`equivalenze.py`) e con le prove del core (`prove4.py`).
- **Due cambi al tempo della consegna, prima di pagare** (terzo giro di revisione): fra lei e le cassette dei 64 core c'era un registro solo, ora DT; e la decisione su un lotto (13 livelli) ora prende due cicli. I valori non cambiano; un
  lotto in arrivo costa un ciclo in più (`PROGETTO-core-v4.md` §2.4). Due prove nuove cercano i cicli precisi in cui la decisione potrebbe sbagliare (`prove4.py attimi`), e i guasti messi apposta lì sono presi.

## 3. Prove gratis
1. **La CL v4 fa girare un programma vero**, con la shell finta di P9 e le letture e scritture dell'host in C di P9 (da fuori); avvio e attesa sono nuovi, perché nella v4 l'avvio porta il numero di corsa e una corsa fa N Vcycle.
   Lo stato (registri, memorie, cassette) si legge con XDMA e deve essere uguale al modello C++ dopo ogni corsa. Due tipi di programmi, a caso e densi:
   - **a specchio:** la v4 non vuole lotti di stato di una FPGA verso sé stessa, quindi il modello fa 2 FPGA con programma e stato uguali che si scambiano lotti uguali, e la CL ne fa 1. Ognuna riceve quello che ha mandato, cioè
     proprio quello che fa l'anello. Qui la fermata non ci può essere (nasce in una FPGA sola);
   - **con 1 FPGA e la fermata,** che va a sé stessa e all'host: maschera a zero e maschera che ferma la corsa, uscite verso l'host.
   Taglie piccole con molti semi, 8 × 8 con le misure della sintesi, freno basso e alto, comandi vietati. L'anello si prova anche da solo, con righe e crediti a caso.
2. **Il ponte da solo**, con tutte le prove del ponte di P9 (`fase3/banco/test_cl.py`, usate da fuori): dentro c'è la macchina di oggi con davanti gli stessi registri. In più i cicli di una chiamata da 4 e 8 KB, e un banco
   a caso con una macchina finta: letture, scritture, OCL e reset insieme, con la shell che si ferma quando vuole. Un altro banco a caso prova la porta della macchina da sola, con un comando a ogni distanza dall'avvio.
   **Guasti messi apposta** nel ponte, nell'adattatore, nell'anello e nei registri della porta: le prove devono accorgersene.
3. **Lint** del top con i file veri di AWS, e lettura con Yosys (`read_slang`: `read_verilog -sv`, usato per il core di oggi, sulla v4 dà errore o toglie pezzi senza dirlo): è un secondo lettore del codice prima di Vivado.
4. **I rapporti** girano in un Tcl vero con i comandi di Vivado finti. Ogni registro e memoria del progetto (elenco preso da Yosys) deve finire in un pezzo, e in uno solo, anche con i nomi che Vivado dà alle macchine a stati (`FSM_…`).
5. **I comandi AWS** con `aws` finto e la macchina finta, come in P10.

I conti di ogni prova si rileggono lanciandola; nessuno è copiato qui.

**Dove girano:** tutte in questo contenitore (4 core Xeon a 2,10 GHz, 15 GB). Tempi MISURATI il 23/12:

| Prova lunga | Durata qui | Si divide? | Perché dura |
| --- | --- | --- | --- |
| `guasti4.py`, i guasti del core | 42 min (22/12, 167 guasti, da sola); 83 min (23/12, 170 guasti, con 2 processi e altre prove in corso); circa 2 ore (23/12, 179 guasti, circuito nuovo, quasi sempre con 2 processi e con le revisioni in corso) | sì, un guasto per volta: già in parallelo sui 4 core | 179 guasti, e ognuno ricompila il core per ogni taglia |
| chip veri, `chip4.py` | PicoRV32 19 min, Rocket 7,5 min (22/12, da soli); 53 e 28 min (23/12, circuito nuovo, con altre prove in corso) | no: un Vcycle dopo l'altro; i due insieme sì | 625.000 e 24.000 Vcycle, ognuno confrontato con l'interprete |
| `prove_ponte.py --guasti` | 19 min, 58 guasti | sì, un guasto per volta (`--parte K/N`) | ogni guasto ricompila la CL di P9 e rifà il banco a caso o le prove dirette |
| `guasti_cl4.py` | 25 min, 45 guasti, con altre prove in corso | sì, un guasto per volta: già in parallelo sui 4 core | ogni guasto ricompila la CL con Verilator |
| `stima_yosys.py`, e `--prova-larghi` | 9 min tutti e due, con altre prove in corso | sì, un pezzo per volta: già 2 insieme | la CL intera 2 × 2 da sola ne chiede 3 |
| `test_collect.py` | 1 min | già in parallelo | lancia `raccogli.sh` 756 volte |
| `test_macchina.sh` | 5 min | sì, per casi | copia il kit AWS vero |
| `prove4.py` (2.022 casi), `prove_cl4.py`, `prove_ponte.py` | 4-33, 3-16 e 14-28 min, secondo le altre prove in corso | già in parallelo | molte compilazioni piccole |

- GitHub Actions non conviene: ogni macchina deve prima compilare Verilator 5.054 (4-5 minuti, MISURATO in `n5-clock/PROVA-DIVISORE.md` e `piano-b-uvm/TEMPO.md`; esiste un'immagine già pronta, `verilator/verilator:v5.054`, che li toglie, ma qui non è provata) e scaricare Yosys o il kit AWS. Anche con i guasti divisi su molte
  macchine si passerebbe da 11 minuti a circa 6 per la CL e da 42 a circa 12 per il core (STIMATO: 20 macchine, preparazione compresa), contro un file workflow da scrivere, rivedere e controllare con un caso uguale nei due posti.
  Il conto regge se la macchina è libera. Il 23/12 non lo era: guasti, chip veri e revisori insieme hanno allungato tutto di 3-4 volte. Quindi se il core cambia ancora, i guasti del core si spostano su GitHub Actions prima di
  rifarli (il repository è pubblico, le macchine standard sono gratuite). *Deciso da Claude, da rivedere.* La memoria qui basta: tutte sono arrivate in fondo nei 15 GB.
- I risultati sono passa o non passa e conteggi: non dipendono dalla macchina. I tempi della tabella sì, e non si confrontano con altri.
- Solo la sintesi non può girare gratis: Vivado con la VU47P e la shell F2 non c'è né qui né su GitHub (`CONFRONTO-D4.md` §5). Va su AWS e la lancia Mirco.

## 4. I rapporti pezzo per pezzo e la regola
**Dal 25/12 la macchina ha due clock** (E3, `docs/rtl-fpga/cl-v4-clock/`): i core e il ponte vanno alla frequenza chiesta al lancio (`FNX_MHZ`, da 170 a 250), lo scambio fra le FPGA e le porte di AWS a 250 fissi. Le classi qui sotto valgono per i percorsi **sul clock dei core**. Gli altri si guardano a parte (*deciso da Claude con gstack, da rivedere*):
- **sul clock di AWS** (lo scambio, il lato AWS del passaggio, la shell) conta solo il peggiore: è `aws=` nella riga della regola, e deve tenere 250. Sotto, quel circuito non si può usare, qualunque sia il core: `regola.py` non applica la tabella, dice di correggere lì, e la sintesi non conta come tentativo;
- **da un clock all'altro** ogni percorso ha il suo limite di 4 ns e non entra nei conti. `check_crossings.tcl` guarda che i limiti ci siano tutti, dopo la sintesi, prima del piazzamento (se no Vivado si ferma lì) e sul circuito finito. Se lì un limite c'è ma non è rispettato la riga dice `passaggio=lento`, e vale come `aws=` sotto 250.

Un percorso va da un registro (o memoria) a un altro. Ogni registro sta in un pezzo, riconosciuto dal nome. Dai due pezzi viene la classe del percorso, nell'ordine:
1. **host:** parte dal ponte, o arriva nel ponte o nelle risposte all'host, cioè tutto quello che passa per il ponte. È uguale in tutte le strade e si corregge uguale (un registro in più, a motore fermo): si stampa e non entra nel conto.
2. **memoria:** parte o arriva nelle due memorie grandi di un core, i dati e il programma, che dal 24/12 stanno nelle URAM. Ha un numero suo nella riga della regola (`memoria=`), fuori dal confronto con la strada B, che non le avrebbe uguali (*deciso qui, da rivedere*).
   Resta nel clock vero, e non si tace: se è sotto il 95 % di C, `regola.py` aggiunge che prima si corregge la memoria; se però il passo della tabella è la strada B, dice che quel caso non è previsto e che lo decide Claude con gstack prima di cambiare strada o di pagare. L'host che legge una URAM sta in "host", non qui.
3. **solo v4:** parte da passo, cassetta o coda, o arriva in stato, passo, emissione, cassetta o coda; e da stato, emissione o stadi a errori, che nella v4 hanno qualche condizione in più. Anche tutto quello che i nomi non riconoscono.
4. **oggi:** parte e arriva in pezzi che ci sono uguali nel core di oggi: stato, emissione (solo come partenza), banco, ALU, stadi, rete, errori. Il segnale di inizio periodo, da stato a emissione, **non** è qui: il credito della fila nella v4 guarda anche se comincia il periodo, e con
   Yosys sono 10 livelli contro 8 (5,49 contro 4,49 ns con fili da 0,4 ns; la ALU è a 6,62).
5. **scambio:** il resto, cioè raccolta, consegna e il lato dei core del passaggio fra i due clock: anche la strada B li avrebbe. Lo scambio fra le FPGA (`exchange`) non è più qui: va al clock di AWS.

| Pezzo | Cosa |
| --- | --- |
| shell | la parte di AWS |
| ponte / porta | la CL di P9, con i due registri del reset nel top / i registri della macchina e le risposte all'host |
| stato / passo | fermo, preparazione, corsa, scolo (oggi c'è uguale) / tempo, agenda, pause, crediti, fermata |
| memoria / programma | i dati e il programma di un core, nelle URAM |
| emissione | l'istruzione letta, fila, istruzione in testa, zone doppie. Da qui a banco e stadi la strada è quella di oggi |
| banco, alu, stadi, rete, errori | come nel core di oggi |
| cassetta / coda | gli arrivi / gli `XSEND` da mandare |
| raccolta / consegna | i lotti che escono / che entrano |
| passaggio | le code fra i due clock (`u_crossing`): di un registro si chiede a Vivado su che clock sta |
| exchange | lo scambio fra le FPGA (`exchange_shell`), al clock di AWS |

L'anello, che rimandava alla macchina i suoi lotti, non è più nel circuito: al suo posto c'è lo scambio vero (`docs/rtl-fpga/cl-v4-merge/`). Un nome nostro che non si riconosce finisce in "altro", che conta "solo v4", e si stampa.

Nel dubbio un percorso conta "solo v4", cioè contro la v4: per esempio la B avrebbe anche lei una coda che parla con la raccolta.

**La regola** è quella di D4 (`CONFRONTO-D4.md` §5, come scritta il 23/12), con un conto in più, aggiunto da me. Ogni clock conta al più **la frequenza chiesta** (`clock=` nella riga della regola; 250 nella corsa del 24/12, che non ce l'ha), perché quando un percorso la tiene Vivado smette di migliorarlo:
- S = peggiore "solo v4"; C = peggiore fra "oggi" e "scambio", cioè i pezzi che ha anche la B. **C è il clock della B.**
- **Il numero del core di oggi, 112,9 MHz, non entra.** Quel percorso è nel filo fra il ponte dell'host e i core, che la B correggerebbe come la v4. Il percorso dopo non si conosce: i rapporti di quella corsa ne danno uno solo.
- **Regola:** min(S, C) / C. Almeno 95 %: v4. Meno: "sotto", cioè si corregge una volta il pezzo peggiore, seconda sintesi, poi B (tabella "Cosa si fa").
- **Un "V4" con una frequenza chiesta sotto 250 vale fino a quella.** Esempio: chiesti 200, S 190 e tutto il resto a 200 o più: la regola passa (95 %), ma a 250 la B poteva andare a 240 e la v4 sarebbe stata sotto. Con S sotto 237,5 e un pezzo comune al tetto `regola.py` scrive "V4 fino a 200 MHz". Un "sotto" invece non lo inventa mai (provato su tutta una griglia di casi).
- **Conto severo:** S / oggi. Se la regola passa ma questo no, raccolta o consegna vanno più piano dei pezzi di oggi e nascondono una S lenta. Esempio: S 125, scambio 120, oggi 240: 100 % e 52 %. È **incerto**: la proposta è tenere la v4,
  correggere raccolta o consegna insieme al pezzo peggiore "solo v4", e rifare il conto con la sintesi dopo.
- **Incerto anche se la regola passa ma i pezzi di oggi, dentro la v4, vanno meno del 95 % di 112,9 MHz**, che hanno già fatto da soli: la proposta è guardare perché, prima di decidere.
- **I casi incerti li decide Claude con gstack**, con i numeri davanti; a Mirco si dice cosa si è deciso e perché. Prima li decideva Mirco: è cambiato con il controllo del piano del 23/12 (decisione 3, RIPORTATO dal coordinatore). In un caso
  incerto la proposta è sempre di restare sulla v4, la strada che Mirco ha già scelto; si passa alla B solo con "sotto".
- **Cosa si fa** dopo ogni sintesi di questa prova a 64 core. Per quella di lr10 non vale: lì c'è `CONFRONTO-D4.md` §5 punto 4. Il tentativo unico si conta dalla prima sintesi andata male, cioè "sotto" o non riuscita (non ci sta, non si collega tutto, oltre 16 ore): se la prima dice "v4" e si corregge solo la porta dell'host, resta intero. La tabella la stampa `regola.py --tabella`, e `regola.py --prova` controlla che sia
  uguale a questa e che ogni caso abbia un passo solo; l'ultima riga copre tutto quello che non è previsto. L'eccezione (host più lento dopo la correzione) è *decisa da Claude, da rivedere*: costa al più una sintesi in più, dentro le 5 e solo se Mirco dice sì.

| Risposta | Il più lento di tutti è la porta dell'host? | Sintesi fatte dopo la prima andata male, contando questa (SENZA NUMERI non si conta) | Cosa si fa |
| --- | --- | --- | --- |
| V4 | no | qualsiasi | si tiene il core v4 |
| V4 | sì | qualsiasi | si tiene il core v4 e si corregge la porta dell'host. Nessuna sintesi in più: la porta si riguarda nella prossima già in programma |
| INCERTO | no | qualsiasi | non si passa alla B: decide Claude con gstack, con la proposta del programma |
| INCERTO | sì | qualsiasi | non si passa alla B: decide Claude con gstack, con la proposta del programma, e si corregge anche la porta dell'host |
| SOTTO | no | 0 | si corregge il pezzo peggiore solo v4 (1-2 giorni) e si rifà la sintesi |
| SOTTO | sì | 0 | si correggono il pezzo peggiore solo v4 e la porta dell'host (1-2 giorni) e si rifà la sintesi |
| SOTTO | no | 1 | strada B |
| SOTTO | sì | 1 | si corregge la porta dell'host e si chiede a Mirco un'altra sintesi, dentro le 5; se dice no, strada B |
| SOTTO | sì o no | 2 o più | strada B |
| NON RIESCE | sì o no | 0 | si corregge il punto che l'ha fermata (1-2 giorni) e si rifà la sintesi |
| NON RIESCE | sì o no | 1 | strada B |
| NON RIESCE | sì o no | 2 o più | strada B |
| SENZA NUMERI | sì o no | qualsiasi | si corregge quello che è andato storto e si rilancia, con un sì di Mirco. Non conta come tentativo |
| un caso che qui non c'è | sì o no | qualsiasi | non si paga niente e non si cambia strada: decide Claude con gstack, e una sintesi in più la lancia solo Mirco |

Come è finita la corsa lo legge `python3 regola.py --corsa FILE [rifatte]` dalle righe FNX, in quest'ordine: (1) il file non è intero o non si capisce (più di una corsa o quella di un altro commit, manca FNX|FINE, le righe FNX non sono quante ne dice righe=, il loro testo non dà l'impronta= scritta dalla macchina, instradamento non letto), oppure il circuito è arrivato in fondo (c'è un post_route e non risulta scollegato) ma la riga finale della regola manca, non ha i numeri o ha errori= diverso da 0, o la build è stata fermata dal tempo massimo: il programma si ferma e lo dice, non si decide niente; (2) build fermata dal tempo massimo: NON RIESCE; (3) la riga finale della regola con i numeri di un circuito instradato e collegato tutto ("post_route: collegato tutto" o "post_route.VIOLATED: collegato tutto"): V4, SOTTO o INCERTO; (4) Vivado dà un errore di posto (DRC UTLZ), piazzamento o instradamento, o il circuito instradato non è collegato tutto: NON RIESCE, tranne quando non riesce a piazzare i clock: se l'unico errore di posto, piazzamento o instradamento è un generatore di clock dietro un altro (cascata di MMCM) ed era senza FNX_MMCM_CASCADE=1 è SENZA NUMERI, se no il programma si ferma e non si decide niente; (5) tutto il resto: SENZA NUMERI. Una corsa SENZA NUMERI non si conta fra le sintesi rifatte, ma conta nelle 5 e nei soldi.

- **Il secondo numero è 140 MHz** (`PIANO-v4.md` passo 5): quello che serve per 3 volte Verilator con i numeri di oggi. Si confronta con il clock vero di questa v4, il più basso di S, oggi, scambio, memoria e host. Se la regola passa ma il clock è sotto
  140, si resta sulla v4 e si corregge il punto lento prima del resto del circuito (0 €). Con il compilatore finito la soglia si rifà: (VCPL + 707) / 29,6 MHz (`CONFRONTO-D4.md` §5): prima si rifà quel conto.
  3 volte vuol dire che il motore funziona; per andare in vendita ne servono 5,5 (Mirco, 23/12). Su lr10, con 266 core per FPGA e 250 MHz, la v4
  ne fa 4,9-8,6, secondo quando il programma manda i valori alle altre FPGA (STIMATO, `conti-d4/lr10_vero.txt`): servono il clock e il compilatore, e questa corsa risponde solo per il clock.
- **La porta dell'host non entra nel conto:** la B l'avrebbe uguale. Se è la più lenta di tutti cambia solo il passo dopo (tabella). La riga della regola la stampa (`host=`) e `regola.py` la conta nel clock vero.
- **"Sotto" per un percorso dalla consegna alle cassette, dal passo alla consegna, fra raccolta e code, o dallo stato o dal passo alle copie di ogni core (`k_…`):** conta contro la v4, ma anche la B ne avrebbe uno simile (nel core di oggi lo stato arriva a tutti i core). `regola.py` lo ricorda: lì la correzione si fa comunque.
- **I numeri valgono solo se il circuito è collegato tutto.** Se la corsa si ferma prima, o l'instradamento non riesce, i ritardi dei fili sono stime: la riga della regola finisce con "collegato tutto" o con "NON COLLEGATO TUTTO, numeri solo
  indicativi" (`report_route_status`, UG835). In quel caso "non ci sta" è una delle risposte di D4, non un clock.

- **Due strade nella stessa corsa, che si controllano:** prima i 20.000 arrivi peggiori, messi in classe uno per uno (se poi il tempo finisce restano questi, ma sono parziali: un arrivo mostra solo il suo percorso più lento, e uno lento di un'altra classe può restare nascosto. Con questi soli il programma non decide); poi il peggiore di ogni pezzo. Vale sempre il più lento.
- **Limite dichiarato:** Vivado lavora prima sui percorsi peggiori; quando uno resta fuori, gli altri possono non essere tirati al massimo. I numeri dei pezzi sono quindi minimi, non il meglio possibile: un pezzo di oggi
  tirato poco può far sembrare S più vicino di quanto è. Se S è sotto il 95 % del migliore fra "oggi" e "scambio" e la risposta non è già "sotto", `regola.py` lo dice.
  Vale anche al contrario: se il più lento di tutti è la porta dell'host, S e C possono essere tutti e due più bassi del vero. Per questo la tabella "Cosa si fa" guarda anche lei.
- **Altro limite:** le misure che l'host scrive a motore fermo (`rnd`, `vcpl`, `n_vcycle`, `ha_fermata`, `maschera`, `fermi`, `n_agenda`, `n_passi`, `n_stato`, `q_max`, e nei core `plen`, `rd_doppi` e la copia di `rnd`, `k_rnd`) stanno nella porta, ma arrivano al passo e all'emissione, quindi un loro percorso conta "solo v4" anche se durante la corsa sono ferme. Se il peggiore parte da lì (riga `FNX|da_a`: `u_m4/g_core[n].k_rnd_reg` e così via), si dice
  prima di chiamarlo "sotto" e si guarda se è un percorso vero.
- L'area per pezzo esce da `report_utilization -hierarchical` sulla stessa corsa (dei 64 core se ne stampa uno).
- **Le memorie si contano nel circuito** (righe `FNX|memorie`): quanti core ci sono, quante URAM ha ognuno per i dati e per il programma, quali core non hanno i dati, e per le URAM di un core quale porta legge e quale scrive.
- **La taglia costruita** (riga `FNX|taglia_costruita`): core, URAM per core e quali core hanno la memoria, contati nel circuito, accanto a quelli chiesti a `lancia.sh`. Se sono diversi è un errore: i numeri della corsa sarebbero di un altro circuito, e la regola non decide.

## 5. I comandi AWS
Copie di quelli di P10 (`fase3/aws`, rivisti in 4 giri), fatte da un programma che applica sostituzioni scritte e controllate: se l'originale cambia, il programma si ferma e lo dice. Cambia solo questo:
- la taglia e la frequenza dei core si danno al lancio, senza valori di serie. Sulla macchina `make_clock.py` scrive insieme il file del circuito e i vincoli di Vivado, e `kit_clock.py` li mette dove il kit li legge, toglie la riga del kit che nasconderebbe il passaggio fra i due clock e mette il controllo negli script del kit;
- niente simulazione XSIM (il ponte è quello della corsa di P10 con pochi cambi, provati con le sue prove; qui la domanda è il clock): fino a 180 min in meno;
- etichetta, allarme e cartella propri (`core-v4-sintesi`, `fnx-v4-…`), così le due corse non si toccano;
- elenco dei file; rapporti della §4, con 60 minuti al massimo invece di 35;
- tetto: 5 file + 30 kit + 2 CL + 960 build + 60 rapporti = 1.057 min, + 7 dei `timeout -k`, + 15 di avvio, + 21 di margine = **1.100 min** (P10: 1.260).

Costo (0,94 €/h, conto di P10): tipico 9 h, circa 8-9 €; al tetto (1.115 min) circa 17 €. Sta nei 9-20 € già detti a Mirco e nelle 5 sintesi approvate.

## 6. Area con Yosys
Ogni pezzo da solo, con le sue porte libere (così niente viene tolto): core, raccolta, consegna e passo con 64 core, nodo, anello. Somma per 64 core. Il ponte e i registri della macchina escono dalla differenza fra la CL intera
2 × 2 e la somma dei suoi pezzi, che è anche il controllo della somma. Il core di oggi si rifà con lo stesso lettore
(`read_slang`), perché il numero di P10 viene da un altro. Yosys non è Vivado: serve a sapere se ci sta, prima di spendere.

**Risultato** (`core-v4-shell/risultati/stima-yosys.txt`, MISURATO con Yosys, per Vivado STIMATO): **ci sta.** 8 × 8 core vogliono 1.429,5 BRAM36, l'85,1 % delle 1.680 libere con la shell (STIMATO, D4), e circa 143.000 LUT, l'11 % del
chip. Controllo: la CL 2 × 2 intera ha 169,5 BRAM36, la somma dei pezzi 169,5; di LUT (comprese quelle usate come memoria e registri a scorrimento) 504 in più, il ponte e i registri. Il core di oggi vuole 1.280 BRAM36 (76 %) e 342.000 LUT. **Soglia: 90 %.** Sopra, prima dei comandi, coda e cassetta passano nelle LUT (64 BRAM in meno, circa 500 LUT in più per core, STIMATO con Yosys), come servirà comunque per lr10.

**Percorsi troppo lunghi, visti prima di pagare.** Dalla stessa rete di Yosys si stima il percorso peggiore di ogni pezzo, e di ogni classe della regola nella CL 2 × 2 (`tempi_yosys.py`). Sono numeri STIMATI, buoni solo per confrontare i
pezzi fra loro. Quanto costa un filo a ogni salto lo sa solo Vivado: si prova con 0,2, 0,3 e 0,4 ns. Il metro è il core di oggi con lo stesso filo, dove il peggiore è la ALU.

| Volte il core di oggi, con filo | 0,2 ns | 0,3 ns | 0,4 ns | Limite |
| --- | --- | --- | --- | --- |
| solo v4 (passo) | 0,85 | 0,92 | 0,98 | 1,05 (il 95 % della regola) |
| scambio (raccolta) | 0,91 | 0,99 | 1,06 | 1,10 |
| passo 8 × 8, da solo | 0,85 | 0,92 | 0,98 | 1,10 |
| consegna 8 × 8, da sola | 0,77 | 0,89 | 0,98 | 1,10 |
| porta dell'host (prima dei registri 1,21 con 0,4 ns) | 0,72 | 0,83 | 0,91 | non conta (§4) |

Niente è oltre il limite, ma con i fili lunghi il margine finisce: passo e raccolta hanno più livelli della ALU (10-11 contro 7), quindi un chip affollato pesa di più su di loro. È quello che la corsa deve dire. Yosys non vede però
la lunghezza dei fili sul chip: il difetto dei 112,9 MHz qui non si sarebbe visto dai tempi, e per questo c'è anche la ricerca dei fili larghi (§2).

## 7. Stima (senior) e piano B
| Lavoro | Giorni | Perché |
| --- | --- | --- |
| Adattatore e anello | 0,25 | 150-200 righe nuove; il ponte è quello di oggi (il 23/12 si sono aggiunti i registri di §2) |
| Prove della CL (banco, specchio, guasti) | 0,75 | è la parte lunga: caricamento con XDMA, confronto dello stato, 8 × 8 |
| Rapporti pezzo per pezzo e loro prova | 0,5 | Vivado qui non c'è: si prova con comandi finti |
| Comandi AWS e prove | 0,5 | copie controllate, senza XSIM |
| Yosys | 0,25 | |
| Revisioni | 0,5 | |
| **Totale** | **2,75** | in D4 erano 3: il ponte quasi uguale toglie un quarto di giorno |

**Se va male:**
- *Vivado non legge il codice:* la corsa finisce in meno di un'ora, ma la macchina resta accesa finché non si lancia `raccogli.sh`: al controllo delle 2 ore sono circa 2 €. Si corregge e si rilancia, con un sì di Mirco ("senza numeri" in §4: non conta come tentativo). Prima lo leggono Verilator e Yosys, quindi è poco probabile.
- *La v4 sta sotto il 95 %, non ci sta o supera le 16 ore:* un tentativo solo sul pezzo indicato dai rapporti (altri registri con DP e DT, o la logica di quel pezzo), poi la strada B (`CONFRONTO-D4.md` §5). L'unica eccezione è nella tabella di §4.
- *Il pezzo peggiore è nella porta dell'host* (adesso ha sei registri): si corregge con un altro registro, uguale per tutte le strade, e vale la tabella di §4.
- *Il pezzo peggiore è raccolta o consegna:* si corregge, servirebbe anche alla B; se nasconde una S lenta (conto severo sotto il 95 %) è il caso "incerto" di §4.

## 8. Revisione
Ogni giro: skill gstack completa più un revisore esterno nuovo (un'altra istanza di Claude, solo file e domanda). Critici/alti/medi/bassi.

| Giro | Cosa | gstack `plan-eng-review` | Esterno | Dopo |
| --- | --- | --- | --- | --- |
| 1 | questo piano | 0/1/3/4 | 0/1/3/1 | NON PULITO. I due alti sono lo stesso punto: con anello e porta dell'host fra i "comuni" la regola poteva dare 100 % per costruzione. Corretto in §4, con gli altri |
| 2 | piano e codice, `cc6515b2` | `plan-eng-review` 0/2/2/0; `review` completa 0/0/3/2 | 0/1/0/2 | NON PULITO. Alti: (1) O mancante o preso dalla porta dell'host cambiava la risposta; (2) due catene di 28 e 21 livelli in consegna e raccolta. Corretti in §2 e §4. Medi: inizio del periodo contato "solo v4", righe dell'area tagliate, raccolte di Vivado oltre 500 oggetti, `-quiet` che nasconde gli errori, fila dei crediti mai piena nelle prove. Corretti tutti, con i bassi |
| 3 | piano e codice, `0a96ded8` | `plan-eng-review` 0/0/3/1; `review` completa 0/0/1/2 | 0/0/2/1 | PULITO per tutti e tre, ma con medi: per la regola si corregge e si rifà. Medi: il consiglio di "incerto" nominava il pezzo sbagliato; numeri di un circuito non collegato presi per buoni; un registro solo dalla consegna ai 64 core; margine dei percorsi visto con un filo solo. Corretti tutti, con i bassi. Il core è cambiato (tempo della consegna): rifatte tutte le sue prove |
| 4 | piano e codice, `20cfc500` | `plan-eng-review` 0/0/1/4; `review` completa 0/0/0/3 | 0/0/0/2 | PULITO per tutti e tre, con un medio, sulla regola: P10 non entrava nel clock della B come scritto in D4, e il piano non lo diceva. Ora i conti sono tre e quello di D4 alla lettera c'è. Corretti i bassi (numeri e frasi vecchie, tabella dei tempi, consiglio). La lista intera dei guasti del core, finita durante il giro, ne ha preso 169 su 170: aggiunta la prova che mancava |
| 5 | piano e codice, `071af0f1` | `plan-eng-review` 0/0/0/2; `review` completa 0/0/1/1 | 0/0/0/2 | PULITO per tutti e tre, con un medio, sulla regola: con P10 fermo nella porta dell'host il programma chiamava "D4 alla lettera" un conto che la escludeva, e diceva "sotto" senza passare da Mirco. Ora è "incerto". Corretti i bassi (nome del conto sulla console, tempi della tabella, percentuali con due decimali) |
| 6 | piano e codice, `4f28b495` | `plan-eng-review` 0/0/2/2; `review` completa 0/0/0/3 | 0/0/0/2 | PULITO per tutti e tre, con due medi, sulla lettura del risultato: (1) "v4" senza avviso se i pezzi di oggi vanno, dentro la v4, molto meno che in P10: ora è "incerto"; (2) tre percorsi contati "oggi" (dallo stato all'emissione, da stato e stadi agli errori) nella v4 hanno logica in più: ora contano "solo v4". Corretti i bassi, con tre prove nuove |
| 7 | piano e codice, `10c44f19` | `plan-eng-review` 0/0/1/1; `review` completa 0/0/0/2 | 0/0/0/1 | PULITO per tutti e tre, con un medio: il programma diceva "v4" senza nominare la porta dell'host, che può essere il pezzo più lento della v4 costruita. Ora il clock vero si chiede e si dice sempre. Corretti i bassi, con una prova in più sull'anello |
| 8 | piano e codice, `d4a04250` | `plan-eng-review` 0/0/0/3; `review` completa 0/0/0/2 | 0/0/0/1 | PULITO per tutti e tre, solo bassi: corretti, prove automatiche rifatte, revisione chiusa (regola del 22/12) |
| 9 | dopo il risultato del core di oggi: registri sui fili larghi, ponte con le letture in fila, regola nuova; `aace7b41` | `plan-eng-review` 0/0/2/4; `review` completa 0/0/2/4 | 0/0/1/1 | PULITO per tutti e tre, con medi: (1) il reset arrivava ancora in un ciclo a tutti i core, e il controllo non lo vedeva (trovato da tutti e tre); (2) due guasti della lista non presi; (3) un promemoria che mancava nella regola. Corretti tutti. Per i guasti si è cambiato metodo: due banchi a caso, uno per il ponte e uno per la porta dell'host, al posto di altre prove scritte a mano |
| 10 | piano e codice, `2d80fd0b` | `plan-eng-review` 0/0/1/4; `review` completa 0/0/4/2 | 0/0/0/2 | PULITO per tutti e tre; il circuito è a posto, i medi sono buchi delle prove: la ricerca dei fili larghi non guardava gli ingressi né i nodi, i banchi a caso non vedevano un blocco né un reset con richieste in viaggio, un guasto fermava la lista. Corretti tutti. Metodo cambiato: anche i controlli si provano con difetti messi apposta (`--prova-larghi`, 8 guasti nuovi di reset e di blocco) |
| 11 | piano e codice, `d588ba8a` | `plan-eng-review` 0/0/1/2; `review` completa 0/0/4/1 | 0/0/0/3 | PULITO per tutti e tre, nessun errore nel circuito nuovo. Medi: un avviso che mancava nella regola (se il più lento è l'host, gli altri numeri possono essere più bassi del vero) e quattro buchi delle prove, corretti. Metodo cambiato: la ricerca dei fili larghi si ferma da sola se trova un registro che non sa dove mettere |
| 12 | piano e codice, `3763e9ae` | `plan-eng-review` 0/0/2/2; `review` completa 0/0/1/2 | 0/0/1/2 | PULITO per tutti e tre, nessun errore nel circuito (13,7 milioni di cicli uguali a prima). Medi: se il più lento è l'host, piano, programma e documenti non dicevano la stessa cosa; la ricerca dei fili larghi non si fermava sui vettori di registri sconosciuti. Metodo cambiato: la frase sull'host è una sola e una prova controlla che i tre documenti e il programma la dicano uguale; l'avviso si prova su 14.641 combinazioni di numeri |
| 13 | solo le correzioni del giro 12, `cb37252d` | `plan-eng-review` 0/0/2/2; `review` completa 0/0/0/4 | 0/0/0/4 | PULITO per tutti e tre. I due medi: due casi della seconda sintesi non dicevano con chiarezza il passo dopo. Metodo cambiato: al posto delle frasi c'è una tabella con tutti i casi (§4), stampata dal programma; `--prova` controlla che ogni caso abbia un passo solo, che la B arrivi solo dopo un "sotto" già corretto e che il piano abbia la stessa tabella |
| 14 | solo le correzioni del giro 13, `b2e9332e` | `plan-eng-review` 0/0/1/1; `review` completa 0/0/0/2 | 0/0/1/3 | PULITO per tutti e tre. Il medio, uguale per i due revisori: la tabella non aveva il caso della sintesi che non riesce. Aggiunto. La prova ora ha la tabella attesa scritta una seconda volta a mano: 11 guasti messi apposta, 11 presi |
| 15 | solo le correzioni del giro 14, `24589f3f` | `plan-eng-review` 0/0/2/1; `review` completa 0/0/0/2 | 0/0/1/2 | PULITO per tutti e tre. Medi: la tabella valeva anche per la sintesi di lr10, dove D4 dice altro, e mancava la corsa senza numeri. Metodo cambiato: invece di aggiungere un caso per volta, la tabella vale solo per questa prova e la sua ultima riga copre tutto il resto |
| 16 | correzioni del giro 15 e numeri finali, `cb49f7b9` | `plan-eng-review` 0/0/1/2; `review` completa 0/0/1/0 | 0/0/2/2 | PULITO per tutti e tre. Medi: due righe della tabella valevano insieme quando il circuito non ci sta, e non era scritto che una corsa senza numeri non si conta. Ora c'è l'ordine in cui si leggono le righe, uguale in tre posti e controllato dalla prova |
| 17 | solo le correzioni del giro 16, `f355fa1f` | `plan-eng-review` 0/0/1/1; `review` completa 0/0/1/2 | 0/0/3/2 | PULITO per tutti e tre. I medi sono un punto solo: a parole, alcuni finali della corsa si leggevano in due modi. Metodo cambiato: la fine della corsa la legge il programma (`regola.py --corsa`), provato sui finali e sulle righe vere di `rapporti.tcl` |
| 18 | solo le correzioni del giro 17, `896aa66f` | `plan-eng-review` 0/0/0/3; `review` completa 0/0/0/3 | 0/0/1/3 | PULITO per tutti e tre. Il medio: con una riga spezzata incollando, il programma diceva di rilanciare anche se i numeri erano buoni. Ora, se il file non si capisce, si ferma e non dice nessun passo. 17 modifiche apposta alla lettura della corsa, 17 prese. Finita anche la lista dei guasti del core: 179 su 179 |
| 19 | solo le correzioni del giro 18, `e9306203` | `plan-eng-review` 0/0/0/2; `review` completa 0/0/0/2 | 0/0/2/1 | PULITO per tutti e tre. Terzo giro di fila sullo stesso tipo di problema (un file non intero letto come una corsa senza numeri): **cambiato metodo**. Il programma controlla che ci siano tutte le righe che la macchina dice di avere scritto. La prova rovina ogni finale in ogni punto (righe tolte, a capo in ogni carattere): la risposta è la stessa o "non si decide niente". `test_macchina.sh` fa leggere a `regola.py` la console di ognuno dei suoi casi, passata dal filtro vero di `raccogli.sh` |
| 20 | solo le correzioni del giro 19, `5cd5c826` | `plan-eng-review` 0/0/0/1; `review` completa 0/0/0/2 | 0/0/1/2 | PULITO per tutti e tre. Il medio è nuovo: il comando di raccolta serve ore dopo il lancio, e nessuno lo dava già pronto. Ora lo stampano `lancia.sh` e `raccogli.sh`, e il LEGGIMI ha i tre passi. Contro le righe rovinate sulla console la macchina scrive l'impronta di tutte le sue righe: se non torna, non si decide niente |
| 21 | solo le correzioni del giro 20, `93cd5e47` | `plan-eng-review` 0/0/0/1; `review` completa 0/0/0/3 | 0/0/1/3 | PULITO per tutti e tre. Il medio: il comando di raccolta usciva solo alla fine del lancio, e se la pagina di CloudShell si chiude prima non c'è. Ora sta nel LEGGIMI e `lancia.sh` lo stampa appena la macchina è accesa |
| 22 | solo le correzioni del giro 21, `1e870d7e` | `plan-eng-review` 0/0/1/1; `review` completa 0/0/1/2 | 0/0/1/3 | PULITO per tutti e tre. I due medi sono nei passi della persona. Non deve più scegliere niente: `raccogli.sh` dice una sola ora a cui rifarlo, in ora italiana e mai dopo l'ora limite; trova da solo la macchina accesa e dice se le righe sono di un altro commit |
| 23 | solo le correzioni del giro 22, `090ad7c9` | `plan-eng-review` 0/0/1/0; `review` completa 0/0/1/3 | 0/0/1/1 | PULITO per tutti e tre. Terzo giro di fila con un medio nella raccolta: **cambiato metodo**. `aws/test_collect.py` prova `raccogli.sh` in tutte le situazioni insieme, 720: ore, cartelle di altre corse, macchina accesa, spenta o dimenticata, corsa finita o no, errori di AWS. Quello che deve valere è scritto una volta sola: mai toccata un'altra macchina, corsa finita raccolta e spenta, e se resta qualcosa di acceso le ultime parole sono il comando e l'ora |
| 24 | solo le correzioni del giro 23, `627f5299` | `plan-eng-review` 0/0/1/1; `review` completa 0/0/1/4 | 0/0/1/1 | PULITO per tutti e tre. Tolta una strada invece di aggiungerne: il programma decide solo con la riga finale, completa e senza errori. Con numeri parziali si ferma |
| 25 | solo le correzioni del giro 24, `4e038253` | `plan-eng-review` 0/0/1/1; `review` completa 0/0/1/3 | 0/0/1/1 | PULITO per tutti e tre. Stesso tipo di problema del 24: **cambiato metodo**. Adesso la domanda è una sola: il circuito c'è? Se sì, decide solo la sua riga finale completa, e un'altra sintesi non si propone mai per numeri mancanti. `regola.py --prova` controlla tutte le 1.728 combinazioni di quello che gli script possono scrivere contro la regola scritta una seconda volta |
| 26 | solo le correzioni del giro 25, `5bc93213` | `plan-eng-review` 0/0/0/2; `review` completa 0/0/0/3 | 0/0/0/2 | PULITO per tutti e tre, solo bassi: **revisione chiusa** (regola di Mirco del 22/12). I bassi sono corretti e le prove automatiche rifatte: `regola.py --prova`, `prova_rapporti.py`, `test_aws_finto.sh`, `test_collect.py` (756 situazioni), `test_macchina.sh` (tutti i casi), `equivalenze.py`, `lint_f2.sh`, `fai_ponte.py` e `fai_aws.py --controlla` |
