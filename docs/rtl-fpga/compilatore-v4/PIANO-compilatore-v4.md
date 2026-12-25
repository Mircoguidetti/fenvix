# Piano del compilatore per il core v4 (23/12/2026)

Sostituisce la stima di `../core-v4/PROGETTO-core-v4.md` §4 (10 g), scritta prima dei risultati della notte. Codice:
`lab/rtl-fpga/compilatore-v4/`. Tutto su questa macchina, 0 €. Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO.
Le scelte sono "decise da Claude, da rivedere".

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip.
Qui non ci sono numeri di mercato.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (letto il codice):** il compilatore della fase 2, i cinque lavori da cui si parte (§1), i contratti ISA v2 e v4, il
  modello v2 della fase 3 (`fase3/modello/`), che esegue già programmi v2 con più FPGA.
- **NON verificato:** che D4 scelga il core v4 (non è ancora consegnata): per questo il lavoro è in due tempi (§2). Clock, trasporto fra le FPGA e
  core per FPGA: non misurati, qui sono parametri.

## 1. Cosa esiste già, e come si usa
Cercato in `docs/rtl-fpga/*/RISULTATI*`, `lab/rtl-fpga/*/risultati/`, `/mnt/project-files/` e `git log`: un compilatore v4 non c'è.

| Pezzo | Dove | Uso |
| --- | --- | --- |
| Catene, letture anticipate, divisione fra FPGA, legalizzazione, LUT, grafo del calendario | `fase2/compilatore/` | da fuori, com'è |
| Registri in due parti, solo F = 1 | `fase3/programmi/compila_v2.py` | l'idea; il codice nuovo vale anche con F > 1 |
| Calendario in C++, tempi uguali al compilatore nodo per nodo | `quota-scambio/lista.cpp` | da fuori |
| Divisione in due passi | `quota-scambio/ridividi.py` | da fuori (`urgenti`, `_parti`) |
| Memorie in 1 core su N | `o8-memorie/o8.py` | da fuori (`assegna`, `posti`, `posti_memoria`) |
| Stato morto | `lr10-fnxir/togli_morti.py` | è un programma, non una funzione: si riscrive come funzione e una prova confronta le due uscite |
| Parole che nessuno legge | `lr10-fnxir/pezzi_lr10.py`, `togli_non_lette` | l'idea sola: quella funzione accorcia la lista delle parole e `unisci` ne ricava il numero dalla posizione, quindi insieme mandano la parola sbagliata senza errori (provato dai due revisori, `gstack/01` A1, `01b` 2) |
| Contatori impacchettati dentro ogni FPGA, a divisione già fatta | `fase3a/pacchi/compila_pacchi.py` | non serve alla prima parte; P7 usa la stessa strada (la divisione a0 di A2) |
| Lotti, scadenze, `XRCV` | `quota-scambio/rete.py`, `scambio.py`, `insieme.py` | seconda parte |
| Modello v2 (Python e C++) con F > 1 | `fase3/modello/` | per eseguire i programmi della prima parte |

**Misure che non si rifanno:** VCPL di A2, di O8 (217 compilazioni), di quota-scambio e di divisione-urgenti. Servono da confronto, dai loro file.

## 2. Due tempi
**Prima parte, adesso: vale con qualunque core.** Esce un programma **ISA v2 con F FPGA** (scambio a fine Vcycle), che si esegue nel modello della fase 3.
**Seconda parte, solo se D4 dice v4:** `XRCV`, lotti, scadenze, formato v4. Cambia l'ultimo passo (tempi e documento); divisione, stato morto, memorie e
registri restano. Se D4 dice core di oggi, la prima parte è il suo compilatore e la seconda non si fa.

## 3. La prima parte, passo per passo
`compila4.py CHIP.fnx --F 8 --toro 12x8 --memorie-ogni 4 --semi 1 2 3 [--tieni-stato-morto] [--osserva NOME ...] [--divisione FILE] --uscita NOME`
`--divisione` riceve la divisione fra le FPGA già fatta (come `divisione=` di `compila_fpga.py`, con lo stesso controllo dell'impronta); senza, la fa il compilatore.

1. **Stato morto** (`morti.py`). Si toglie quello che non arriva a un'uscita, nemmeno passando per altro stato, **prima** delle catene e delle letture anticipate.
   - `--tieni-stato-morto` tiene tutto (debug). `--osserva NOME ...` conta quei registri o quelle memorie come uscite: restano loro e quello che li calcola. Così per guardarne uno non si paga tutto lr10
     intero (31.918 cicli invece di 2.607, a 320 core per FPGA).
   - **I nostri Rocket hanno una sola uscita, la costante `vivo`** (`FnxRocket.scala` r. 71): senza `--osserva` si cancellerebbe tutto il chip. Se nessuna uscita dipende da uno stato il compilatore si ferma e lo dice.
   - I nomi tolti si scrivono in `NOME.tolti.txt`: il debug deve poter dire "tolto", non "non esiste".
2. **Fronte comune** (`fronte.py`): catene, letture anticipate, divisione fra FPGA, letture non tagliate tolte, pezzi, legalizzazione, bilanciamento, LUT: funzioni della
   fase 2 nello stesso ordine di `compila_fpga.py`. Un file per FPGA, poi si lavora una FPGA per processo (memoria).
   Se in una FPGA le memorie non ci stanno, prima di rifiutare si rifà la divisione fra le FPGA, un gruppo alla volta: le memorie che devono restare insieme, con quello che le legge e quello che scrivono. Prima i gruppi con una memoria oltre 16.384 parole (con N = 1 danno il doppio del posto a tutta la loro FPGA), poi quelli con più parole in tutto. Ogni gruppo resta dov'è se ci sta, se no va dove ci sono meno parole; quando uno non entra si cambia l'ultima scelta, fino a 1.000 volte. Se così non si trova si cerca una seconda volta, senza guardare dov'erano: i gruppi con una memoria oltre 16.384 parole dove ci sono meno parole, gli altri dove ce ne sono di più. Se ancora non si trova si rifanno le due ricerche mettendo in ordine solo per parole in tutto, e la seconda mette ogni gruppo dove ci sono più parole. Se nessuna ricerca trova posto si rifà tutto senza anticipare le letture che, spostate di un ciclo, legherebbero una memoria ad altre che il chip non legge insieme a lei. Le operazioni si tengono in parti uguali: un tetto per ogni FPGA, da 1,1 volte la media in su (o da quello che serve comunque), il 10 % alla volta, finché una divisione si trova.
   Una divisione data con `--divisione` non si tocca. Se non si trova niente resta la divisione di prima, e il rifiuto vale per quella.
3. **Parole non lette.** Dopo le LUT, per ogni FPGA, le parole `x:` che nessuna istruzione, nessun `next` e nessuna uscita legge non hanno un posto; una parola che non serve a nessuna FPGA non ha
   casella: niente `XSEND`. **Il numero della parola non cambia mai:** arrivi e caselle si tengono per (registro, numero della parola), non per posizione. Nelle copie della mappa resta il posto del padrone.
4. **Divisione fra i core** (`dividi4.py`). Primo passo: KaHyPar divide in k parti le sole istruzioni urgenti (da cui dipende un `XSEND`). Secondo: tutto il resto, con quelle
   ferme. Senza istruzioni urgenti (F = 1) resta un passo solo, uguale a oggi. Poi le memorie vanno in k // N core fissi (O8), con N parametro. N = 1 è la macchina di oggi e segue la strada di oggi (`dividi._memorie`,
   e `dividi._posti` fino a 8 core): `posti_memoria` di O8 con 1 non è definita. Una memoria senza `LLD` né `LST` (capita con lo stato morto tenuto; O8 lì si ferma) va in un core con memoria
   dove c'è posto, contando le sue parole. Se così le memorie non ci stanno, prima di rifiutare si sistemano da capo tutte insieme, usate e no, dalla più grande in giù (N = 1: in tutti i core; N > 1: nei k // N con memoria), con le loro istruzioni; quando una non entra si cambia l'ultima scelta. Si cerca in tre modi, perché ognuno manca posti che gli altri trovano: ogni memoria nel core più pieno dove entra; nel più vuoto; un core alla volta, riempito il più possibile (300 prove per core).
   Per mancanza di posto si rifiuta se non esiste nessuna sistemazione, o se nessuno dei tre la trova (i primi due cambiano al più 100.000 scelte ciascuno), e allora l'errore lo dice.
   Le istruzioni si tengono in parti uguali: un tetto per ogni core, contando anche quelle che ha già, da 1,1 volte la media in su, il 10 % alla volta, finché una sistemazione si trova; ogni memoria va nel core più vuoto. Lo stesso si prova, con tutti i semi, nelle FPGA dove nessun seme ci sta perché un core ha troppe istruzioni o troppi registri. È una ricerca, non una prova: un rifiuto per istruzioni o registri non dice che il chip non ci sta.
   Senza memorie N non conta; con memorie e meno di N core: errore.
   N può essere qualunque intero da 1: i posti di O8 per 2, 4 e 8 (sono quelli misurati), per gli altri il passo 1 (`x + y` multiplo di N), non misurato.
   **Il toro è un parametro (NX × NY) e i core sono tutti: k = NX · NY.** Il caricatore v4 vuole lo stesso toro del core costruito; con la regola di oggi k = 96 darebbe un toro 10 × 10 con 4 posti vuoti,
   diversi a ogni compilazione. Così non ci sono posti vuoti. Casi piccoli (meno vertici che core,
   o nessun iperarco, dove KaHyPar si ferma) come in `dividi.py`.
5. **Tempi:** `lista.cpp`, con gli arrivi pronti dal ciclo 0.
6. **Registri** (`registri4.py`), due parti: pipeline 1.792, rete 256 (R e Rn parametri). Pipeline: risultati, padroni, ingressi del chip, arrivi da altre FPGA. Rete: arrivi dei `SEND` e copie. Le **costanti** non le
   scrive il core durante la corsa, quindi stanno dove c'è posto: prima la pipeline, poi la rete. Se non basta:
   - rete piena di valori in arrivo: i `SEND` verso quel core partono più tardi (idea di `scambio.sfoltisci`), e si rifanno i tempi;
   - pipeline piena, o rete piena di copie (una copia occupa il registro per tutto il Vcycle, ritardarla non serve): si spostano istruzioni in core vicini. `registri.ripara` della fase 2 guarda un totale solo e
     riempirebbe la rete (341-350 su 256, `gstack/01` M1): si riscrive con **due conti e due tetti** anche per il core d'arrivo, spostando insieme chi calcola una parola di stato e chi la legge.
   - Si spostano solo **gruppi interi** di `dividi.Grafo` (una catena di riporto, tutte le `LLD`/`LST` di una memoria); quelli con una memoria restano fermi.
   - Al più 8 giri in tutto fra i rimedi, poi quel seme si scarta con il motivo.
7. **Scelta.** Semi 1, 2, 3 (`--semi`). Per ogni FPGA si butta quello che non sta nei limiti (due parti, 4.096 parole di programma, memoria: W = 32.768 parole per core con memoria se N > 1, la regola di oggi se N = 1) e si tiene il VCPL più corto; a
   parità, l'ultimo `XSEND` più presto. Se nessun seme sta: errore con il motivo di ognuno, mai un programma fuori limite. I candidati restano su disco: nella seconda parte la scelta si fa sul periodo.
   Con lo scambio a fine Vcycle scegliere FPGA per FPGA è ottimo, perché il VCPL della macchina è il massimo delle FPGA.
8. **Spostamento di alberi** (`sposta.py`) sulla FPGA più lenta, come oggi, con le regole nuove (memorie ferme, due parti). Si tiene solo se il Vcycle scende: a parità resta la divisione di prima (con una FPGA la fase 2 può tenere quella spostata, lunga uguale). Si misura con e senza sul 64 core, poi si decide se tenerlo di serie.
9. **Documento e programma** (`documento.py`): ISA v2, F FPGA, `Rn`, `scambi`. Scritto con `fase3/modello/modello_rif.scrivi_file`, che rifiuta un documento malformato ma non guarda i tempi: per quelli c'è il
   controllo a parte (P5), che gira a **ogni** compilazione.

**Parametri, non numeri fissi:** F, NX, NY, N, L, R, Rn, semi. Il programma (P, 4.096 parole) è il limite dell'ISA v2 e resta una costante. N = 4 è una scelta del coordinatore: Mirco può cambiarla.

## 4. Prove della prima parte

| # | Prova | Passa se |
| --- | --- | --- |
| P1 | Opzioni spente (N = 1, un passo, un seme, tutto lo stato, tutte le parole) contro il compilatore della fase 2 | stesso VCPL e stesse istruzioni agli stessi cicli, con F = 1 e F > 1, in ogni caso in cui nessun rimedio dei registri è partito; si scrive in quanti è partito. Solo sui tori che la regola di oggi sa dare (2 × 1, 2 × 2, 3 × 2, 4 × 3, 10 × 10…): 12 × 8 non lo dà |
| P2 | Almeno 1.000 circuiti a caso **eseguiti** (il generatore della fase 2), F 1-4, N 1, 2 e 4, L 3 e 14, opzioni a caso, **R e Rn piccoli e a caso** (se no i rimedi non partono mai) | uscite e stato uguali all'interprete a ogni ciclo, sul modello v2 della fase 3. Si scrive quanti sono rifiutati e perché. Non passa se uno dei rimedi, o le parole tolte, non capitano mai in un programma che poi gira. In più un caso a mano: registro di 3 parole letto solo in quella alta, poi solo in quella in mezzo |
| P3 | Chip veri: PicoRV32 con il firmware intero; Rocket piccolo, F 1, 4, 8; 3x3 di lr10, F 8, da stati a caso | come P2. I Rocket con lo stato tenuto, o con `--osserva`. Ogni prova scrive quanti registri e memorie ha confrontato e quanti cambiano: zero non passa |
| P4 | Stato morto: funzione contro `togli_morti.py`; 3x3 con e senza | stesso file; stesse uscite; chip senza uscite vere rifiutato |
| P5 | Controllo scritto a parte che rilegge il **programma finito** (documento e parole), senza dati: ogni registro porta il **nome del valore** che contiene, si seguono le istruzioni ciclo per ciclo e si confronta con il FNX-W preso **prima** di togliere le parole non lette. Guarda: (1) parti del banco, `LLD`/`LST` solo nel core della loro memoria (e quello è un core con memoria), lunghezza, letture e scritture in volo, effetti entro VCPL, collegamenti e arrivi della rete; (2) il **riporto**: chi lo legge lo trova in un registro scritto nello stesso core dall'istruzione che lo fa, mai da un `SEND` (che lo azzera, ISA §4); codice, costanti, `#base` e voce della tabella delle LUT di ogni istruzione (entrano nel nome del valore); (3) valori iniziali di padroni, copie, arrivi e costanti; (4) a fine Vcycle: padroni e copie **nella stessa FPGA** con il loro `next`, uscite col loro valore, costanti ancora al loro posto; (5) ogni casella scritta una volta e con il `next` della parola che chi la riceve usa (è la copia nelle altre FPGA: la riempie lo scambio dopo il Vcycle, ISA §6), letta da qualcuno se le parole non lette si tolgono; (6) per ogni memoria tutte le `LLD` prima della prima `LST`, e le `LST` nell'ordine del FNX-W | 0 errori, su ogni programma di P2, P3, P7 e P8 |
| P6 | Guasti messi apposta nel codice nuovo, almeno uno per ogni regola del §3, compresi "numero della parola preso dalla posizione" (questo deve prenderlo anche P5 da solo), "registro di un'uscita riusato", "`LLD` dopo una `LST`", "`LST` in ordine sbagliato", "costante cambiata", "`#base` sbagliata", "valore iniziale di un arrivo sbagliato", "catena di riporto spezzata", "`LLD` in un altro core" (da soli anche questi) e "un tetto solo". In più `coverage_check.py`: ogni frase del §3 ha un guasto o il motivo per cui non è una regola; ogni errore del controllo P5 esce davvero; ogni istruzione del compilatore, cambiata a macchina nei modi elencati nella classe `Mutant`, è vista da una prova, o è scritta in `mutants.txt` con il motivo. E `golden.py`: quello che esce da 563 casi è uguale, impronta per impronta, a quello fissato | tutti presi; `coverage_check.py` e `golden.py` passano |
| P7 | Rocket a 64 core con i contatori impacchettati e la divisione di oggi fra le FPGA (compilazione a0 di A2), toro 12 × 8, N 4 e N 1, **con `--tieni-stato-morto`** (il confronto è con il chip intero); eseguito 300 cicli contro l'interprete, scrivendo quanti registri e memorie cambiano | sta nei limiti, stato giusto, VCPL al più 3.781 con 3 semi (5 % sopra 3.601, stesso caso in due passi, 3 semi, FPGA per FPGA, senza scambio: `divisione-urgenti/risultati/oggi-a0/periodo-meglio.txt`) |
| P8 | lr10 senza stato morto, 8 FPGA, toro 18 × 18 (324 core: ci sta nei 331 del caso prudente), N 4. In più **ogni FPGA eseguita da sola** nel modello v2 contro l'interprete del suo pezzo: parole `x:` come ingressi a caso, registri che partono da valori a caso | sta nei limiti, P5 pulito, ogni FPGA uguale all'interprete. Se non ci sta in tempo o memoria si scrive quante FPGA e quanti cicli |

**Regola scritta prima di misurare (P8): i due passi costano?** Stessa catena, stessi semi, senza spostamento di alberi: divisione in un passo contro due passi, VCPL della macchina con il migliore di 3 semi. "Non costano" se
i due passi stanno al più il 5 % sopra (fra i semi, con N 4, la FPGA più lenta varia di 275 cicli su 2.570: `o8-memorie/risultati/lr10sm/p5-k331-N4-s2.json` e `-s3.json`). Lo spostamento di alberi si scrive a parte.
**Se costano di più**, deciso adesso: nella prima parte lo scambio è a fine Vcycle, mandare presto non serve e conta solo il VCPL, quindi anche la divisione in un passo diventa un candidato del §3.7 (vince il VCPL più corto). Nella
seconda parte restano candidati tutti e due e decide il periodo.
Il **banco diviso** da solo non si misura: a k 331, N 4, nessun core delle 8 FPGA supera un limite (al più 645 e 234 registri, `o8-memorie/risultati/lr10sm/`), quindi con la divisione in un passo non cambia il VCPL. Resta da vedere con i
due passi.

**Dove girano le prove** (regola del 24/12): su questa macchina, 4 core e 16 GB; le prove lunghe che si dividono in parti (`prove.py`, `coverage_check.py mutants`) anche sulle macchine gratuite di GitHub Actions (`.github/workflows/compiler-v4.yml`). I chip grandi solo qui. La più lunga è P8, 4.081 s e 11,57 GB (MISURATO); P7 circa un quarto d'ora per ogni N, fra compilazione ed esecuzione; `prove.py` circa un quarto d'ora; `coverage_check.py` circa 4 ore e mezza (3 h 11 min i cambiamenti, 1 h 35 min i motivi, MISURATE), da rifare solo quando cambia il codice o una prova. Gli strumenti
(KaHyPar, il modello, i chip in FNX-IR) sono già qui e i chip grandi non sono nel repo: portarli altrove costerebbe più di quello che si guadagna. I pezzi indipendenti (FPGA, semi, circuiti) corrono già in parallelo. I risultati sono cicli,
conteggi e passa / non passa: non dipendono dalla macchina. I tempi di compilazione sì, e valgono solo per questa.

## 5. La seconda parte (ferma fino a D4)
1. **`XRCV` nel calendario:** un nodo per parola in un core che la legge, `SEND` verso gli altri lettori (`rete.py`, `entrate` di `scambio.py`). La cassetta sta sotto 256 posti.
2. **Lotti e scadenze:** al più 6 per coppia di FPGA, trattati fra chi manda e chi riceve (`scambio.py`), con X, Q, latenza e trasporto parametri. X parte da trasporto + scambio **misurato** dentro la macchina, e decide l'RTL:
   si alza X solo se il periodo dell'RTL è più lungo del calendario (divisione-urgenti §4). Il conto del caricatore è un limite alto (3.713-4.031 contro 2.666): usarlo come X porterebbe a0 a circa 6.196 cicli.
   Le parole non lette qui non ci sono più (§3.3), quindi il lotto in più di quota-scambio sparisce.
3. **Ordine delle `voci`:** quello in cui partono i loro `XSEND` (PROGETTO-core-v4 §2.1): se no la raccolta non sta nelle 4.096 voci.
4. **Scelta fra quattro candidati** sul periodo: i tre semi e il migliore FPGA per FPGA (divisione-urgenti §3).
5. **Formato v4** (ISA §8): `lotti`, `cassetta`, costanti a 0 in `init`, uscite con l'`XSEND` dopo l'ultima scrittura, posti di stato non condivisi, `derivati` (letture anticipate), `pacchi`, `condizioni`.
6. **Prove:** controlli del modello Python v4, modello C++ e RTL del core v4 in Verilator, chip veri con 2-8 FPGA contro l'interprete.

## 6. Stima, rifatta (giorni da senior, STIMATO)

| Prima parte | g | Motivo | Piano B |
| --- | --- | --- | --- |
| Piano e revisione | 0,5 | questo file | — |
| Fronte, documento e unione con F > 1 | 1 | funzioni della fase 2 da rimettere in fila, documento nuovo | `compila_fpga.py` com'è con le sostituzioni a caldo di `misura.py` |
| Registri in due parti, con i due rimedi | 1,5 | l'allocatore c'è per F = 1; il riparto con due tetti va riscritto | senza rimedi: si prova un altro seme, poi più core |
| Due passi, N, tre semi, scelta | 1 | i pezzi ci sono; nuovo è farli stare insieme | un passo solo (il VCPL di oggi) |
| Stato morto, parole non lette, debug | 0,5 | 50 righe già scritte, più l'`XSEND` di chi manda | solo `togli_morti.py` prima del compilatore |
| Spostamento di alberi con le regole nuove | 0,5 | `sposta.py` c'è, da fuori | si lascia fuori: può solo abbassare il VCPL |
| Prove P1-P6 | 2 | chip piccoli, controllo a parte con i tempi, guasti | — |
| Misure P7-P8 | 1 | quasi tutto tempo di macchina | lr10 una FPGA alla volta |
| gstack e revisore sul codice | 1 | 2-4 giri | — |
| **Totale prima parte** | **9** | | |

| Seconda parte | g | Motivo | Piano B |
| --- | --- | --- | --- |
| `XRCV` nel calendario | 1 | erano 2: il grafo è già in `rete.py` | un `XRCV` per ogni core che legge |
| Lotti, scadenze, ordine delle voci, scelta | 2 | erano 3: la trattativa è già in `scambio.py`; l'ordine e l'X del caricatore no | un lotto per coppia: 5.001-5.072 cicli invece di 4.679-4.696 (MISURATO, quota-scambio §2) |
| Formato v4, ingressi, uscite, fermata, derivati, pacchi | 1,5 | era 1: `derivati`, `pacchi` e `condizioni` non erano contati | fermata e derivati in un secondo giro |
| Prove su modello e RTL, PicoRV32 e Rocket, 2-8 FPGA | 2 | erano dentro i 3 g di prove | solo modello C++ per 8 FPGA, RTL per 2 |
| gstack e revisore | 1 | | — |
| **Totale seconda parte** | **7,5** | | |

**Totale 16,5 g, contro 10.** I 10 g non contavano: due passi (quota-scambio §3) e tre semi (divisione-urgenti §3), 1 g, memorie in 1 core su N (1-1,5 g, `o8-memorie`), stato morto e parole non lette (1-1,5 g, `lr10-fnxir` §6). Con
questi sarebbero stati 13-14 g; il resto sono `derivati`, `pacchi`, `condizioni`, il riparto dei registri con due tetti e il controllo dei tempi. Come tempo di macchina gli altri lavori sono finiti molto prima della stima da senior (core v4: mezza giornata contro 18 g): per la
regola di Mirco il codice conta allora come "da junior", e ogni giro di revisione rilegge tutto il codice, non solo le parti nuove.

## 7. Cosa resta fuori
V = 2; impacchettare i contatori (si fa **dopo** aver diviso fra le FPGA, dentro ognuna: farlo davanti peggiora il 64 core, `../fase3a/a2/RISULTATI-A2.md` r. 66-67. Il passo c'è, `fase3a/pacchi/compila_pacchi.py`, e si aggancia con la divisione data; su lr10 non conviene, `../lr10-fnxir/RISULTATI-LR10.md` §3); la divisione fra le FPGA che conta il lavoro urgente (esito "non vale");
l'esportazione verso il runtime; la corsia.

## 8. Revisione
Un giro = skill gstack `plan-eng-review` (piano) o `review` completa (codice e risultati) e un revisore esterno nuovo, con solo i file e la domanda. Rapporti in `gstack/`. Voti: critici / alti / medi / bassi, solo con la prova.

| Giro | `plan-eng-review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 1 / 4 / 4 NON PULITO (`gstack/01`) | 0 / 1 / 3 / 3 NON PULITO (`gstack/01b`) | corretti tutti: numero della parola fisso, Rocket senza uscite vere, due tetti nel riparto, toro come parametro senza posti vuoti, tempi nel controllo a parte, R e Rn piccoli nelle prove, regola di P8 a parità di catena, X della seconda parte, numeri e stima |
| 2 | 0 / 0 / 0 / 5 PULITO (`gstack/02`) | 0 / 0 / 1 / 3 PULITO (`gstack/02b`) | c'è un medio, quindi si rifà il giro. Corretti: il controllo a parte guarda anche il valore letto, lr10 si esegue una FPGA alla volta, 64 core con lo stato tenuto, N = 1 con la strada di oggi, circuiti contati fra gli eseguiti, che cosa si fa se i due passi costano |
| 3 | 0 / 0 / 0 / 3 PULITO (`gstack/03`) | 0 / 0 / 1 / 2 PULITO (`gstack/03b`) | c'è un medio, quindi si rifà il giro. Corretti: dove vanno i contatori impacchettati, divisione data, memorie senza istruzioni con N > 1, soglia di P7 con 3 semi, da dove il controllo a parte prende il valore giusto, fonte dei 275 cicli |
| 4 | 0 / 0 / 0 / 0 PULITO (`gstack/04`) | 0 / 0 / 1 / 1 PULITO (`gstack/04b`) | c'è un medio, quindi si rifà il giro. Corretti: il controllo a parte guarda anche i valori di fine Vcycle e l'ordine delle memorie; N qualunque |
| 5 | 0 / 0 / 1 / 1 PULITO (`gstack/05`) | 0 / 0 / 0 / 3 PULITO (`gstack/05b`) | c'è un medio, quindi si rifà il giro. P5 riscritto: guarda anche codici, costanti, basi, tabelle e valori iniziali; copie nelle altre FPGA attraverso la casella. Più W, ingressi nella parte della pipeline, fonte dei tre semi |
| 6 | 0 / 0 / 1 / 0 PULITO (`gstack/06`) | 0 / 0 / 1 / 1 PULITO (`gstack/06b`) | lo stesso medio per tutti e due: il testo del §3.6 e di P5 non nominava le catene di riporto. Corretto; il codice lo faceva già, e la correzione si rilegge nel giro 1 del codice, che ha davanti piano e codice insieme (*deciso da Claude, da rivedere*) |

I giri sul codice e sui risultati sono in `RISULTATI-compilatore-v4.md` §4.
