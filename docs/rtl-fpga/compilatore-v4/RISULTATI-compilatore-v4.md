# Compilatore v4, prima parte: risultati (24/12/2026)

**Stato: chiusa. Giri 19 e 20 puliti per gstack e per il revisore esterno.** Nessun programma sbagliato trovato. I giri 9, 10, 11, 13, 14, 15 e 16 hanno trovato chip validi rifiutati per come si sistemavano le memorie: corretto nel compilatore (§4).

**Esito: la prima parte c'è e passa le prove del piano.** Da un FNX-IR esce un programma ISA v2 per 1-8 FPGA, con stato morto tolto, parole che
nessuno legge non mandate, divisione fra i core in due passi con 3 divisioni, memorie in 1 core su N e registri in due parti.
Su lr10 intero (8 FPGA, 324 core l'una) il Vcycle è di **2.556 cicli**; sul Rocket a 64 core (8 FPGA, 96 core l'una) di **3.603**, sotto la soglia di 3.781.
Della seconda parte ci sono lotti e ordine degli invii (`RISULTATI-lotti-invii.md`, chiusi); `XRCV`, scadenze e formato v4 no. La scelta di D4 è arrivata il 23/12: core v4, con una sintesi di prova (`../PIANO-v4.md`).

Piano: `PIANO-compilatore-v4.md`. Codice e uso: `lab/rtl-fpga/compilatore-v4/LEGGIMI.md`. Rapporti e log: `lab/rtl-fpga/compilatore-v4/risultati/`.
Tutto su questa macchina (4 core, 16 GB) e, per le prove lunghe del giro 13, sulle macchine gratuite di GitHub Actions (`.github/workflows/compiler-v4.yml`), 0 €. Ogni numero è MISURATO qui, se non c'è scritto altro.

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i programmi girano sul modello dell'ISA v2 della fase 3 e danno a ogni ciclo le uscite, i registri e le memorie dell'interprete del
  FNX-IR (§1); un controllo scritto a parte rilegge ogni programma finito (P5); 261 guasti messi apposta nel codice, tutti presi, e un programma che cerca quello che le prove non guardano (P6; i suoi limiti sono nel §4).
- **NON verificato:**
  - **La velocità vera.** Il VCPL (cicli di un Vcycle) è quello del calendario. Clock, trasporto fra le FPGA e scambio non ci sono: qui lo scambio è a fine Vcycle e non è contato.
  - **I core per FPGA** (12 × 8 per il 64 core, 18 × 18 per lr10) sono parametri, non misure: li decidono le sintesi.
  - **Il core v4:** nessun programma di qui ci gira; quella è la seconda parte.
  - **lr10 con un programma vero:** è eseguito da stati e ingressi a caso, non dal reset con un software. Lo stesso il 64 core: 300 cicli dal reset.

## 1. Le prove del piano (§4)

| # | Prova | Esito |
| --- | --- | --- |
| P1 | Opzioni spente contro il compilatore della fase 2 | **passa**: 400 circuiti su 400 (128 con F = 1, 272 con F > 1), stesso VCPL e stesse istruzioni agli stessi cicli. Con F > 1 la divisione fra le FPGA è a caso, uguale per tutti e due, in 131; in 141 ognuno fa la sua, quella di serie. In 8 si spostano anche gli alberi. In nessuno è partito un rimedio |
| P2 | Circuiti a caso contro l'interprete | **passa**: 2.400 circuiti, 2.061 eseguiti, 0 sbagliati. 339 rifiutati: 290 perché nessun rimedio dei registri bastava (R è piccolo apposta, da 16 in su), 49 senza stato vivo. Il confronto è con il chip di partenza, e 1.133 FPGA girano anche da sole. Rimedio (a) provato in 139 e indispensabile in 67, rimedio (b) in 114, parole tolte in 510, alberi spostati in 38, scelta decisa dall'ultimo `XSEND` in 64 |
| P2 | Chip con tante memorie che ci stanno (`room`, nuova) | **passa**: 160 chip costruiti apposta perché una sistemazione ci sia, con 1-4 FPGA, memorie usate e no, tante memorie piccole, memorie legate fra loro con molte operazioni: tutti compilati e uguali all'interprete, nessuno rifiutato. In più 1.600 casi di sole memorie che ci stanno di sicuro in 2-8 FPGA, e 400 con lo stesso misto in tutti i core (fino al 75 % di pieno): posto trovato in tutti. Le memorie piccole con un registro ciascuna sono 30-45 per core: sopra si arriva al limite scritto nel LEGGIMI |
| P2 | Prove mirate | **passano**: registro di 3 parole letto in una sola (6 su 6); ai bordi (troppe istruzioni, troppa memoria, meno di N core, nessuna memoria, N 3, parametri fuori dall'ISA) si compila giusto o si rifiuta con il motivo di ogni seme; lavoro urgente in parti uguali e semi diversi (100 su 100); due tetti in ogni core dopo un riparto; chi va a quale rimedio, e i conti di padroni, copie e arrivi dei `SEND` uguali ai registri veri, e nessun ingresso o costante contato dove non c'è (894 riparti); chip che stanno solo con un rimedio, uno per (a) con R 2.048 e Rn 256 e 10 a caso; catene di 60 mux raccolte come nella fase 2 e anche quando dei registri morti ne leggono i gradini; memorie senza istruzioni dove c'è posto; memorie che stanno solo sistemandole da capo (14 chip, compilati ed eseguiti; la ricerca contro tutte le sistemazioni possibili di 2.000 casi piccoli, i tre modi insieme contro quelle di altri 3.000); istruzioni delle memorie in parti uguali; seconda prova quando un core è troppo pieno (6 chip, per istruzioni e per registri, con N 1 e 4 e con due FPGA); memorie spostate davvero fra le FPGA (7 chip compilati ed eseguiti; la ricerca contro tutte le divisioni di 1.500 casi piccoli); le due cose anche dalla riga di comando; N 3 e 5 su tori con più righe; ritardati solo i `SEND` verso un core che non stava (30.133 controllati nei 2.400 circuiti, contando anche quelli rifiutati); strada su disco contro strada in memoria (240 circuiti: 211 programmi uguali, 29 rifiuti uguali, tutti i candidati rimasti su disco), anche con programmi guasti, che si fermano in tutte e due senza lasciare un file; ogni opzione della riga di comando; al più i processi insieme chiesti; processo ucciso a metà |
| P3 | Chip veri | **passa**, tabella sotto |
| P4 | Stato morto contro `togli_morti.py` | **passa**: stesso testo su 57 circuiti a caso (in altri 3 non resta stato: `morti.py` si ferma, come vuole il piano, mentre `togli_morti.py` scrive un chip vuoto), PicoRV32, 3x3 e lr10 intero (12.631 fra registri e memorie tolti, stesso sha256). Il 3x3 **con** lo stato morto: VCPL 3.399 invece di 2.094 (un seme, senza `--sposta`, tutti e due). Con e senza, le uscite sono quelle del chip: 60 cicli con ingressi e registri a caso ogni 10, uguali all'interprete; delle 20 uscite ne cambiano 17 senza stato morto e 12 con (`p4-3x3-a-caso.txt`). Dal reset, in 100 cicli, è uguale ma non cambia nessuna uscita: lì contano solo registri e memorie |
| P5 | Controllo a parte del programma finito | **0 errori** su ogni programma di P2, P3, P7 e P8. Gira a ogni compilazione e ferma |
| P6 | Uscita uguale a quella rivista (`golden.py`, nuovo) | **passa**: 563 casi piccoli (753 da quando ci sono i lotti), tutto quello che si vede da fuori (programma, documento, candidati, file, righe stampate, motivi dei rifiuti, risposte del controllo) uguale impronta per impronta a quello fissato. Non dice se è giusto: dice che non è cambiato. Dura un quarto di minuto |
| P6 | Guasti messi apposta | **passa**: 261 su 261 presi, con due gruppi diversi di circuiti a caso (semi da 0 e da 5.000: `prove-guasti.txt`, `prove-guasti-5000.txt`, codice del commit `79b2b5df`). L'elenco, con la regola di ognuno, è in `prove-guasti.txt` |
| P6 | Che cosa le prove non guardano (`coverage_check.py`, nuovo) | **passa**. **Regole:** il §3 del piano, parola per parola, è diviso in 80 pezzi: 70 hanno i guasti che li rompono, 10 non sono regole (titolo, motivi, misure). **Errori del controllo a parte:** 20.130 programmi finiti rovinati apposta fanno uscire tutti i suoi 48 tipi di errore; i 1.278 che accetta li accetta anche il modello della ISA, con gli stessi risultati. **Codice:** le istruzioni cambiate a macchina, una alla volta, sono 3.838 nella prima parte, 4.866 con i lotti; una prova le deve vedere, o stanno in `mutants.txt` con il motivo (289; con l'innesto delle memorie da file sono 4.933 e 292). **Corsa intera su GitHub Actions, 25/12, commit `79b2b5df`** (`coverage-mutants.txt`): provati tutti i 4.577 fuori dall'elenco, visti 4.067 su 4.068 nelle 16 parti finite (le parti 2 e 15, altri 509, si rifanno: la prima volta uno scaricamento era fallito). Quello sfuggito lasciava passare un costo per riga con dieci decimali: chiuso con un caso in più. I 289 motivi rifatti su altri circuiti (`coverage-reasons.txt`): 267 danno lo stesso risultato, 22 righe non le raggiunge nessun circuito e resta solo la spiegazione. L'innesto delle memorie da file è entrato dopo: le sue righe le ha provate chi l'ha fatto |
| P7 | Rocket a 64 core, 8 FPGA, toro 12 × 8 | **passa**: VCPL **3.603** con N 4, 3.594 con N 1; soglia 3.781 (§2) |
| P8 | lr10 senza stato morto, 8 FPGA, toro 18 × 18, N 4 | **passa**: sta nei limiti, VCPL **2.556**, 0 errori del controllo, ogni FPGA da sola e la macchina intera uguali all'interprete. I due passi costano +1,2 %: non costano (§3) |

**P3, chip veri** (N 4, 3 semi; "cambiano" = registri e memorie che nella corsa prendono almeno due valori, senza contare quelli messi a caso dalla prova):

| Chip | FPGA | Toro | VCPL | Cicli | Registri confrontati (cambiano) | Memorie (cambiano) |
| --- | --- | --- | --- | --- | --- | --- |
| PicoRV32, firmware intero (testo "ok", fine 3331305460) | 1 / 2 / 4 / 8 | 4 × 4 | 597 / 616 / 586 / 666 | 621.533 | 102 (74) | 1 (1) |
| Rocket piccolo, programma intero (segno di fine 0xc0ffee01, valore 0x2d13de8, come nella fase 1), stato tenuto | 1 / 4 / 8 | 6 × 4 | 1.517 / 1.220 / 1.731 | 12.000 | 719 (260) | 41 (17) |
| 3x3 di lr10, dal reset | 8 | 6 × 6 | 1.996 (2.086 senza `--sposta`) | 100 | 12.474 (1.272) | 773 (73) |
| 3x3 di lr10, da registri a caso ogni 10 cicli (contro il chip con le letture anticipate, scritto dal compilatore) | 8 | 6 × 6 | 1.996 | 60 | 12.485 (7.952) | 773 (403) |

Con chip così piccoli più FPGA non sempre accorciano il Vcycle (Rocket piccolo: 1.220 con 4, 1.731 con 8): servono a provare lo scambio, non a correre.

## 2. P7: Rocket a 64 core (lo stesso caso di A2: compilazione a0, contatori impacchettati, stato tenuto)

| | N 4 | N 1 |
| --- | --- | --- |
| VCPL della macchina, il migliore di 3 semi | **3.603** | **3.594** |
| VCPL per FPGA | 3603, 3469, 3382, 3596, 3444, 3285, 3485, 3386 | 3592, 3528, 3472, 3594, 3445, 3302, 3485, 3442 |
| Registri nel core più pieno: pipeline (tetto 1.792) / rete (tetto 256) | 935 / 193 | 937 / 194 |
| Programma più lungo (tetto 4.096) | 3.190 | 3.195 |
| Rimedi dei registri partiti | 0 | 0 |
| Eseguito contro l'interprete | 300 cicli uguali | 300 cicli uguali |
| Compilazione, 3 processi | 594 s | 556 s |

- Confronto: 3.601 (stesso caso, due passi, 3 semi, senza scambio, RIPORTATO da `divisione-urgenti/risultati/oggi-a0/periodo-meglio.txt`). La catena intera costa 2 cicli in più.
- **Tenere le memorie in 1 core su 4 costa lo 0,25 %** (9 cicli su 3.594).
- In ogni corsa si confrontano 76.073 registri (9.410 cambiano) e 945 memorie (402 cambiano).
- **Lo spostamento di alberi (`--sposta`) sul 64 core non serve**: sulla FPGA più lenta il Vcycle non scende (3.603 con e senza, stesso programma). Sul 3x3 di lr10 invece toglie il 4 % (2.086 → 1.996).
  Può solo abbassare il VCPL, ma il guadagno sui chip grandi non è dimostrato: resta un'opzione, spento di serie.

## 3. P8: lr10 intero, senza stato morto (8 FPGA, toro 18 × 18, N 4)

VCPL, il migliore di 3 semi, stesso chip e stessa divisione fra le FPGA:

| Divisione fra i core | FPGA 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | Macchina |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| un passo | 2543 | 2545 | 2196 | 2531 | 2535 | 2457 | 2582 | 2542 | **2.582** |
| due passi | 2540 | 2526 | 2344 | 2549 | 2565 | 2614 | 2556 | 2523 | **2.614** |
| il migliore dei due, FPGA per FPGA (il programma uscito) | 2540 | 2526 | 2196 | 2531 | 2535 | 2457 | 2556 | 2523 | **2.556** |

- **I due passi non costano**: +1,2 % sulla macchina, contro la soglia del 5 % scritta prima di misurare. Lo stesso numero esce da due conti separati (`confronto_passi.py` sul rapporto e un `awk` sul log).
- Con un seme solo la macchina va da 2.614 a 2.961: **provare 3 divisioni serve**, e serve scegliere FPGA per FPGA.
- Con lo stesso N e 331 core `o8-memorie` aveva 2.510-2.568 per FPGA con un passo (RIPORTATO, `o8-memorie/risultati/lr10sm/`: il migliore di 3 semi per le FPGA 5 e 6, un seme per le altre): siamo lì.
- **Il banco diviso non costa niente qui:** 48 divisioni su 48 stanno nei limiti e nessun rimedio parte. Nel programma uscito al più 488 registri della pipeline (tetto 1.792) e 174 della rete (tetto 256); programma più lungo 1.939 istruzioni (tetto 4.096).
  Anche nella peggiore delle 48 divisioni la rete ne vuole 198 su 256.
- **Ogni FPGA eseguita da sola**, 100 cicli, ingressi a caso e registri a caso ogni 10 cicli: 8 su 8 uguali all'interprete, 20.791-23.878 registri e 1.185-1.366 memorie confrontati per FPGA (cambiano almeno 12.946 e 794).
- **La macchina intera, 8 FPGA insieme, contro il chip di partenza** (più di quello che chiedeva il piano): 60 cicli con ingressi a caso e registri a caso ogni 10 cicli, uguale a ogni ciclo su 172.138 registri
  (102.819 cambiano), 9.768 memorie (4.502 cambiano) e 20 uscite (12 cambiano). L'interprete esegue lr10 com'è prima del compilatore, quindi la prova copre anche stato morto e catene di mux. Le 8 FPGA da sole, invece, sono confrontate con i pezzi scritti
  dal compilatore: da sole non vedrebbero un errore in quei passi. L'interprete di serie, che genera codice Python, su lr10 è stato fermato a 12,94 GB, con tutta la macchina al tetto di 13,5 (`p8-lr10-interprete-memoria.txt`): qui si usa il suo modo a tabella, e modello e interprete corrono uno dopo l'altro (`esegui_grande.py`, 4,87 GB al massimo).
- Tempo e memoria: 4.081 s con 2 processi (le altre prove giravano insieme), di cui 1.093 s fino alle parole di 16 bit; 11,57 GB al massimo.

## 4. Il codice contro la stima
La prima parte era stimata 9 giorni da senior; il codice è pronto in circa mezza giornata di macchina. Per la regola di Mirco conta come "da junior": ogni giro
di revisione rilegge tutto il codice, e i giri sul codice sono qui sotto. Voti: critici / alti / medi / bassi, solo con la prova.

| Giro | gstack `review` completa | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 1 / 2 / 2 NON PULITO (`gstack/11`) | 0 / 1 / 2 / 3 NON PULITO (`gstack/11b`) | guasti per 3.4, 3.7 e 3.8 che mancavano; controllo con un `SEND` fuori dal toro e con le larghezze; un processo morto non blocca più; file vecchi e parametri |
| 2 | 0 / 1 / 1 / 2 NON PULITO (`gstack/12`) | 0 / 2 / 1 / 1 NON PULITO (`gstack/12b`) | le due strade (in memoria e su disco) usano le stesse funzioni di scelta e di controllo, e una prova le confronta; se muore il padre muoiono i figli, il nome occupato si rifiuta, e il programma esce solo con i parametri chiesti; prova diretta dei due tetti nel riparto; 9 guasti nuovi. Trovato da noi mentre si correggeva: `caso` accettava un errore di compilazione sconosciuto come un rifiuto normale |
| 3 | 0 / 1 / 2 / 4 NON PULITO (`gstack/13`) | 0 / 1 / 2 / 1 NON PULITO (`gstack/13b`) | chip che stanno solo con un rimedio dei registri; conti del riparto contro i registri veri; ogni opzione della riga di comando; programmi guasti che devono fermarsi anche su disco; 11 guasti nuovi; lr10 intero contro il chip di partenza; 3x3 con lo stato morto; "3 processi" al posto di "2" nella tabella di P7 |
| 4 | 0 / 1 / 2 / 5 NON PULITO (`gstack/14`) | 0 / 1 / 0 / 1 NON PULITO (`gstack/14b`) | nessun difetto nel compilatore, che non è cambiato: solo prove e frasi. Prove per le regole che non ne avevano (senza memorie N non conta, memoria di un core, motivo di ogni seme, candidati su disco, costanti prima nella pipeline, conti di ingressi e costanti, file scritto prima del controllo, parametri), 3x3 a caso con e senza stato morto, uscite contate anche per lr10. Poi abbiamo cambiato a macchina una alla volta le righe del compilatore e aggiunto i controlli che mancavano (casi proprio al limite, ultimo `XSEND` riletto dal programma, ultima porta, valori di serie). 42 guasti nuovi in tutto |
| 5 | 0 / 1 / 0 / 4 NON PULITO (`gstack/15`) | 0 / 4 / 1 / 4 NON PULITO (`gstack/15b`) | prove per i rilievi di sotto, poi riletto il §3 del piano cercando le altre regole senza un guasto (il giro 6 ne ha trovate ancora tre); frasi corrette; 19 guasti nuovi. Il compilatore non è cambiato |
| 6 | 0 / 1 / 1 / 1 NON PULITO (`gstack/16`) | 0 / 1 / 0 / 2 NON PULITO (`gstack/16b`) | cambio di metodo (sotto): le quattro prove mancanti, poi `coverage_check.py`, che ha trovato altre regole senza prova e tre controlli mancanti in `controlla4.py`. 47 guasti nuovi |
| 7 | 0 / 1 / 3 / 3 NON PULITO (`gstack/17`) | 0 / 5 / 5 / 2 NON PULITO (`gstack/17b`) | secondo cambio di metodo (sotto): uscite fissate (`golden.py`), cambiamenti a macchina da 1.359 a 3.162, più severo il controllo del programma finito. 9 guasti nuovi. Il compilatore non è cambiato |
| 8 | 0 / 1 / 2 / 3 NON PULITO (`gstack/18`) | 0 / 0 / 3 / 2 PULITO (`gstack/18b`) | terzo cambio di metodo (sotto): i motivi di `mutants.txt` si misurano invece di leggerli (`coverage_check.py reasons`). Prova nuova sullo spostamento di alberi, 8 guasti nuovi. Il compilatore non è cambiato |
| 9 | 0 / 0 / 1 / 4 PULITO (`gstack/19`) | 0 / 1 / 2 / 4 NON PULITO (`gstack/19b`) | **cambiato il compilatore** (`dividi4.py`): prima di rifiutare un chip perché le memorie non ci stanno, prova a sistemarle da capo. 12 guasti nuovi e 4 prove nuove (sotto) |
| 10 | 0 / 0 / 0 / 0 PULITO (`gstack/20`) | 0 / 2 / 1 / 1 NON PULITO (`gstack/20b`) | **cambiato il compilatore** (`dividi4.py`, `fronte.py`, `compila4.py`): le istruzioni delle memorie in parti uguali, le memorie spostate fra le FPGA, seconda prova quando il programma è troppo lungo. Quarto cambio di metodo (sotto). 14 guasti nuovi, 4 prove nuove |
| 11 | 0 / 4 / 1 / 3 NON PULITO (`gstack/26`) | 0 / 5 / 1 / 0 NON PULITO (`gstack/26b`) | **cambiato il compilatore** (`fronte.py`, `compila4.py`) e **scritto il limite** (sotto). 14 guasti nuovi, 3 prove nuove |
| 12 | 0 / 2 / 1 / 3 NON PULITO (`gstack/27`) | 0 / 1 / 2 / 2 NON PULITO (`gstack/27b`) | prove con più semi, limite rimisurato, ricerca fra le FPGA più veloce e che dice quando non trova (sotto). 3 guasti nuovi, 2 prove nuove |
| 13 | 0 / 1 / 1 / 4 NON PULITO (`gstack/28`) | 0 / 1 / 1 / 3 NON PULITO (`gstack/28b`) | quinto cambio di metodo (sotto): la ricerca del posto fra le FPGA si misura da sola, su gruppi di memorie che ci stanno di sicuro. Tre ricerche invece di una. 3 guasti nuovi, 1 prova nuova |
| 14 | 0 / 1 / 0 / 2 NON PULITO (`gstack/29`) | 0 / 1 / 1 / 1 NON PULITO (`gstack/29b`) | la ricerca si sceglie confrontandone sette sugli stessi casi (sotto): due al posto di tre. 9 guasti nuovi, 4 tolti |
| 15 | 0 / 1 / 0 / 2 NON PULITO (`gstack/30`) | 0 / 1 / 0 / 1 NON PULITO (`gstack/30b`) | sesto cambio di metodo (sotto): tre modi di sistemare le memorie nei core invece di uno, e scritto **dove il posto è certo**. 11 guasti nuovi, 3 prove nuove |
| 16 | 0 / 2 / 1 / 1 NON PULITO (`gstack/31`) | 0 / 2 / 0 / 0 NON PULITO (`gstack/31b`) | **cambiato il compilatore** (`fronte.py`): le letture anticipate non legano più memorie separate nel chip (sotto). 7 guasti nuovi, 1 prova nuova, un tipo nuovo di cambiamento a macchina |
| 17 | 0 / 2 / 1 / 2 NON PULITO (`gstack/32`) | 0 / 2 / 0 / 3 NON PULITO (`gstack/32b`) | nessun errore nel compilatore: corretta la frase sul posto certo, che ora si prova partendo dal chip, e provata per intero la regola nuova del giro 16. Il compilatore scrive il gruppo più grande. 5 guasti nuovi, 3 prove nuove |
| 18 | 0 / 2 / 0 / 3 NON PULITO (`gstack/33`) | 0 / 1 / 1 / 1 NON PULITO (`gstack/33b`) | la logica del compilatore non cambia: corretta una frase del LEGGIMI scritta al giro 17, e provato quali letture si anticipano nella seconda divisione. 2 guasti nuovi |
| 19 | 0 / 0 / 3 / 2 **PULITO** (`gstack/34`) | 0 / 0 / 2 / 1 **PULITO** (`gstack/34b`) | corretti medi e bassi: una prova per le letture lasciate fuori due volte (senza quel controllo il compilatore non finiva), 2 guasti nuovi, comandi d'uso che funzionano in una shell pulita, il rifiuto consiglia `--divisione` solo dove serve, numeri vecchi tolti da qui |
| 20 | 0 / 0 / 1 / 2 **PULITO** (`gstack/35`) | 0 / 0 / 1 / 0 **PULITO** (`gstack/35b`) | solo documenti: log dei guasti rifatti, come si prova PicoRV32, che cosa c'è della seconda parte. Con i lotti dieci guasti non entravano più nel codice: riscritti, e ora `coverage_check.py rules` controlla che ognuno ci entri |

In nessun giro è stato trovato un programma sbagliato uscito da una corsa normale.

### Dopo il giro 19: pulito, restavano medi e bassi
- **Una prova che mancava (medio).** `separate_reads` lascia fuori ogni lettura una volta sola. Senza quel controllo il compilatore girava all'infinito su un chip valido, e nessuna prova lo vedeva. Il codice era giusto; ora è scritto in modo che un doppione si ferma con un errore, e c'è il chip.
- **Rimedio sbagliato nel rifiuto (medio).** Se il gruppo più grande supera il posto di una FPGA, `--divisione` non può aiutare: accetta solo le due divisioni già provate. Il messaggio e il LEGGIMI ora dicono di mettere più core con memoria.
- **Comandi d'uso (medio).** In una shell pulita mancava `kahypar`: ora il LEGGIMI dice come si crea l'ambiente. Rifatti in una shell pulita con un ambiente nuovo.
- **Documenti (medio e bassi).** Righe P6 e log con i numeri vecchi; `NOME.lavoro` può tenere pezzi di una corsa vecchia, ed è scritto.

### Dopo il giro 18: una frase di troppo
- **"Quel chip con quei core non può starci" era falso (alto di tutti e due).** Il gruppo che il compilatore scrive è quello delle divisioni che ha provato; anticipando altre letture a volte si separa, e i revisori hanno chip che così compilano. Ora il messaggio dice il più piccolo dei due tentativi, e il LEGGIMI che non è una prova di impossibilità.
  Il compilatore continua a non provare le vie di mezzo: è un limite scritto nel LEGGIMI.
- **Quali letture si anticipano nella seconda divisione (alto di gstack).** Nei chip delle prove non se ne anticipava nessuna, quindi "le giuste" e "nessuna" erano uguali. Ora due chip ne hanno di tutti e due i tipi, con il guasto.
- **Medio e bassi.** Seconda prova dalla riga di comando con il solo terzo seme che ci sta; log di `disco` rifatto; percentuali e nomi riservati corretti nel LEGGIMI.

### Dopo il giro 17: il limite scritto si prova partendo dal chip
Il compilatore faceva la cosa giusta; erano sbagliate una frase e una prova.
- **"Dove il posto è certo" contava troppo pochi legami (alto di tutti e due).** Due memorie stanno insieme anche se una si scrive con quello che si legge dall'altra, e i legami passano da una all'altra. I chip rifiutati dei revisori non potevano stare in quei core (48.000 parole legate insieme, 32.768 per FPGA).
  Prima la prova partiva da gruppi già fatti; ora costruisce il chip, conta i legami da com'è fatto e chiede che il compilatore trovi posto: 1.492 chip su 1.492 (`certain_chip`, 60 a ogni corsa di `mano`). Quando non trova posto, il compilatore scrive quanto è grande il gruppo più grande.
- **La regola del giro 16 aveva una prova sola (alto di tutti e due).** Ora si guarda quando parte la seconda divisione, su quali letture e da dove, con 2, 3, 4 e 8 FPGA, con registri che possono tenere il valore, e dalla riga di comando. 5 guasti.
- **Medio.** Non solo le memorie oltre mezzo core: conta quante ne stanno in un core. Misurato per una, due e tre.
- **Bassi.** Frasi del LEGGIMI: quante ricerche, memorie con `--memorie-ogni 1`, letture anticipate a metà, nomi riservati.
- Il confronto dei modi di riempire i core (80.000 casi: 964, 846 e 8 mancati) ora ha il suo programma in `memory_limits.py`, e dà gli stessi numeri.

### Dopo il giro 16: non la ricerca, ma che cosa sta insieme
- **Chip valido rifiutato con le memorie piene al 13-26 % (alto del revisore esterno).** Una tabella letta a un indirizzo che arriva da un ingresso, i suoi dati in registri d'indirizzo, e un ciclo dopo ogni registro legge la sua memoria grande. Con più FPGA il compilatore anticipa le letture di un ciclo:
  così ogni memoria grande si portava dietro la lettura della tabella, e tutte insieme dovevano stare in una FPGA sola. Ora, se il posto non si trova, si rifà la divisione senza anticipare quelle letture (§3.2). I 3 chip rifiutati compilano e girano come l'interprete, e la divisione salvata si può ridare con `--divisione`.
  La prova nuova controlla la regola generale e non solo quel chip: su 496 circuiti nessuna memoria è legata a una che il chip non legge insieme a lei. Così il conto del LEGGIMI ("dove il posto è certo") parla del chip com'è scritto.
- **"Ci stanno?" si poteva rompere con le prove verdi (alto esterno, medio di gstack).** Una parentesi spostata, e quattro memorie da 17.000 parole "stavano" in 3 core. Ora ci sono i casi, il guasto, e i cambiamenti a macchina spostano anche le parentesi. La prova della divisione non chiede più il giudizio alla stessa funzione che controlla.
- **Le 100.000 scelte (alto di gstack).** Nessuna prova ne aveva bisogno: ora due chip compilano solo con quelle, con due guasti.
- **"La forma più difficile" era falso (alto di gstack).** Memorie oltre mezzo core, in banchi, con tutti i core occupati: lì contano i core, e il posto si trova meno spesso. Misura nuova in `memory-limits.txt` e nel LEGGIMI. Non abbiamo aggiunto una quinta ricerca: serve solo quando non resta nemmeno uno o due core con memoria liberi per FPGA.
- **Basso.** `room` prova con un seme e poi con i tre di serie.

### Dopo il giro 15: sesto cambio di metodo
Per la sesta volta un chip valido rifiutato per il posto delle memorie, con una forma nuova (una grande e due medie in ogni core, 87-91 % di pieno). Aggiungere quella forma alle prove non basta: ce n'è sempre un'altra. Trovare il posto è un problema senza un metodo veloce e sicuro, quindi:
- **Ricerca più forte (alto del revisore esterno).** Abbiamo confrontato più modi su 80.000 casi dove il posto c'è: con 1.000 scelte quello di prima ne manca 964, con cento volte più scelte ancora 846; tre modi diversi insieme ne mancano **8**. Ora il compilatore li usa tutti e tre (§3.4). I 5 chip rifiutati su 9 del revisore ora compilano, e il suo confronto con l'interprete torna.
- **Un limite che si può controllare.** Nel LEGGIMI c'è la regola che dice fin dove il posto è **certo**, con la sua prova, e quanto spesso si rifiuta oltre, anche sulla forma più difficile che conosciamo. Un rifiuto oltre quel limite è possibile, ed è scritto.
- **Più veloce.** Le domande ripetute si ricordano: 1.600 casi di divisione fra le FPGA in 40 secondi di macchina in tutto, dove prima uno solo poteva superarne 12.
- **Alto di gstack.** La quarta ricerca poteva perdere un pezzo con le prove verdi: ora una prova guarda che cosa chiede ogni ricerca e dove mette i gruppi, con due guasti.
- **Bassi.** Seconda prova con i due modi di dividere anche su disco; rifatti tre log più vecchi del codice.

### Prima del giro 15: provato a romperlo noi
- **La nostra prova larga ha trovato un posto mancato** (`prove.py room`, 1 caso su 1.600). Mettendo in ordine solo per parole quel caso si trovava, e se ne perdeva un altro. Due volte lo stesso tipo di problema: invece di scegliere un ordine li abbiamo misurati insieme su casi nuovi.
  Su 7.405 casi (semi 0-1.599, da 100.000 e da 200.000) l'ordine del giro 14 ne perde 2, l'altro da solo circa uno su sei (quasi tutti con N 1), i due insieme **nessuno**. Ora il compilatore fa quattro ricerche, le due di prima e le stesse due in ordine di parole (§3.2). Chi trovava già il posto trova lo stesso di prima.
- **Limite rimisurato** (`memory-limits.txt`): fino al 94 % delle parole posto trovato 300 volte su 300, al 97 % 294 (dopo il giro 15: 295). È una ricerca e non una garanzia: un caso che perde può sempre esserci.
- **14 regole rotte a mano**, di quelle che un revisore romperebbe: 9 viste subito dalle prove, per le altre 5 c'è ora un caso.
- **Cambiamenti a macchina di un tipo nuovo:** scambiare quello che viene prima (chiavi degli ordinamenti, risultati, elenchi). Sono 43: 40 visti, 3 non cambiano niente.

### Dopo il giro 14: la ricerca scelta con una misura
Ancora un chip valido rifiutato, con le memorie piene al 66-76 %: con `--memorie-ogni 1` una FPGA ha il doppio del posto solo se tiene una memoria oltre 16.384 parole, e un gruppo grande può starci solo accanto a quella. Nessuna delle nostre misure aveva questa forma.
- **Che cosa è cambiato.** Invece di aggiungere una quarta ricerca, ne abbiamo confrontate sette sugli stessi casi, fatti di forme miste e di quella del revisore. Con le tre di prima il posto non si trovava in 443 casi su 1.509 della forma del revisore. Ne bastano due, più semplici (§3.2): zero mancati fino al 90 % di pieno.
- **Misura nuova.** `sure_split` ora mescola le forme fra una FPGA e l'altra e dà a qualcuna il doppio del posto; `bank_beside` è la forma del revisore. `prove.py room` ne prova 1.600, e ogni "non trovato" è un errore. `memory_limits.py` misura dove si comincia a non trovare: fino al 92 % delle parole l'ha trovata 300 volte su 300, al 94 % 298, al 97 % 292.
- **Ordine delle ricerche provato (alto di gstack).** Si poteva cambiare con le prove verdi: ora una prova guarda che cosa chiede ogni ricerca, compresi i tetti delle operazioni.
- **Medio.** La seconda prova del §3.4 con una memoria senza istruzioni ha il suo chip e il suo guasto.
- **Bassi.** "Può essercene una" non si scrive più dove le parole sono più del posto; con una memoria sola oltre 32.768 parole non si cerca un'altra divisione, e il rifiuto dice solo quello.

### Dopo il giro 13: quinto cambio di metodo
Ancora un chip valido rifiutato, con le memorie piene al 52-65 %: un banco di 32 memorie piccole che devono restare nella stessa FPGA. Il LEGGIMI diceva "fino all'88 % una divisione si trova sempre", un numero preso dal revisore di prima su chip di un'altra forma e senza un programma nel repo.
- **Metodo nuovo.** Prima la forma dei chip la sceglievamo noi, una alla volta. `sure_splits` parte dalle memorie già sistemate nelle FPGA, in quattro forme (banchi, due o tre per core, tagli qualsiasi, una grande e tante piccole), le mescola e chiede al compilatore di ritrovare un posto: ogni "non trovato" è un errore.
- **Alto del revisore esterno, corretto (§3.2).** La ricerca partiva solo dal gruppo con la memoria più grande, e un banco di memorie piccole restava per ultimo. Ora le ricerche sono di più (cambiate ancora al giro 14, sopra). I 4 chip rifiutati compilano e girano come l'interprete. I chip che compilavano prima non cambiano (563 casi fissi).
- **Alto di gstack, tolto.** Il primo tetto delle istruzioni "o quello che serve comunque" (§3.4) non serviva a niente: nessun chip compilava grazie a quello. Tolto dal codice e dal piano, invece di aggiungere una prova.
- **Medi.** Una memoria sola oltre 32.768 parole non si compila: era nel piano, ora è anche nel LEGGIMI. In `room` le memorie piccole con un registro ciascuna sono state portate da 40-60 a 30-45 per core al giro 12, perché sopra si arriva al limite misurato: il chip con 54 è rifiutato con i semi di serie. È scritto qui e nel LEGGIMI.
- **Bassi.** Tetto dei registri della pipeline (1.792, non 2.048), numeri di P2, messaggio "there may be one" anche dove non ce n'è, frase del piano su dove girano le prove.
- **Cambiamenti a macchina rifatti tutti su GitHub Actions** (3.595 righe, 14 macchine). Sfuggiti 38, quasi tutti nel codice nuovo delle memorie: chiusi con prove nuove, con codice più semplice, o scritti in `mutants.txt` con il motivo. I log di quella corsa non sono nel repo: `coverage-mutants.txt` è la corsa intera del 25/12 (riga P6).

### Dopo il giro 12
Nessun difetto nuovo nel compilatore che faccia uscire o rifiutare qualcosa di sbagliato oltre al limite scritto. Il revisore ha confrontato 448 chip con il codice del giro 9: i 316 che compilavano sono identici, 92 rifiutati prima ora compilano, nessuno è peggiorato.
- **Alti.** La seconda prova si poteva fare con un seme solo e le prove restavano verdi: ora c'è un chip dove ci sta solo il secondo seme, in memoria e su disco. Il LEGGIMI prometteva troppo ("compilano tutte fino a 60 e 120"): misura rifatta con chip più vari, e scritto che non è una garanzia.
- **Medi.** Due guasti risultavano presi per un errore della prova: corretta, e `guasti` ora prova prima ogni prova senza guasto. Quando fra le FPGA non si trova un'altra divisione, il compilatore lo dice. Quella ricerca è più veloce: sul chip portato dal revisore da 184 a 13 secondi.
- **Bassi.** "Resta la divisione di prima" ha il suo guasto; numeri e log rifatti.
- **I 4 chip rimasti** dal giro 11 (sotto) sono stati riprovati: sono ancora rifiutati, come scritto nel LEGGIMI.
- **Trovato da noi con i cambiamenti a macchina:** due prove nuove, `rooms` (il posto per le memorie contro tutte le sistemazioni possibili, 3.000 casi) e `together` (che cosa si muove insieme a una memoria, contro la divisione della fase 2).

### Dopo il giro 11: che cosa vuol dire un rifiuto
Il giro 11 ha trovato altri chip validi rifiutati, sempre con tante memorie. Trovare la divisione migliore è un problema dove provarle tutte è impossibile: qualunque compilatore di questo tipo rifiuta qualche chip che ci starebbe.
Quindi due cose insieme: tolti i casi che si potevano togliere, e **scritto e misurato il limite che resta**, invece di promettere che non c'è.
- **Corretto.** Se nessun seme ci sta perché un core ha troppe istruzioni **o troppi registri**, si riprova con le memorie sistemate nell'altro modo (§3.4). Spostando le memorie fra le FPGA si tengono in parti uguali anche le operazioni, e si comincia dal gruppo con la memoria più grande (§3.2).
- **Misurato** (numeri rifatti dopo il giro 12, `risultati/memory-limits.txt`). Memorie piccole (2 parole di 64 bit, ognuna col suo registro) accanto a 0-4 grandi per core: fino a 60 per core con memoria compilano tutti i 96 chip provati, con 80 se ne rifiutano 2 su 32, con 100 3, con 120 12.
  Non è una garanzia. Rimedio: altri semi o più core con memoria. I chip veri di P3, P7 e P8 compilano senza nessuno di questi rimedi.
- **Che cosa resta.** 4 dei chip costruiti a mano dal revisore esterno (200 e più memorie piccole in 1, 2 o 4 core con memoria) sono ancora rifiutati: una divisione fatta a mano ci sta, la ricerca non la trova. È il limite scritto nel LEGGIMI, che prima diceva il falso ("sopra circa il 70 %": con N 4 conta il core con memoria, non la media).
- **Provato e scartato.** Una terza sistemazione, che ridivide tutto il resto attorno alle memorie ferme, salvava 4 chip su 100 fra i più difficili: non vale il codice in più.
- **Regole provate a metà.** 14 guasti nuovi e 3 prove nuove: seconda prova con N 4 e con più FPGA, memorie legate dalle scritture, riga di comando, primo tetto. I 4 chip che dovevano far spostare le memorie non le spostavano: sostituiti, e la prova ora controlla che si spostino.

### Dopo il giro 10: ancora chip validi rifiutati, quarto cambio di metodo
Due giri di fila con lo stesso tipo di difetto: **chip che ci stanno e il compilatore rifiuta**. Correggere ancora un caso alla volta non bastava, quindi si è cambiato il modo di cercarli.
- **Metodo nuovo.** Le prove di prima partivano da un chip qualsiasi, e se usciva un rifiuto non si sapeva se era giusto. `room` parte dalla fine: mette le memorie nei core, controlla che ci stiano, e da lì costruisce il chip. Ogni rifiuto è un errore.
  La sistemazione si confronta anche con la migliore possibile, calcolata provandole tutte su casi piccoli.
- **Alto 1, corretto (§3.4).** La seconda sistemazione metteva le memorie piccole tutte nello stesso core, e il suo programma superava le 4.096 istruzioni. Ora tiene le istruzioni in parti uguali fra i core. Lo stesso rimedio parte anche quando il programma è troppo lungo con la prima sistemazione.
- **Alto 2, corretto (§3.2).** Con più FPGA la divisione non guardava le parole di memoria: tre memorie grandi nella stessa FPGA e una vuota accanto. Ora prima di rifiutare si spostano. Con `--divisione` no: lì comanda chi la dà.
- **I chip portati dal revisore** ora compilano tutti e girano come l'interprete.
- **Quanto è buona la sistemazione** (`memory_limits.py`, `risultati/memory-limits.txt`). Su 5.992 casi piccoli a caso il core più carico ha al più 1,10 volte le istruzioni del migliore possibile.
- **Medio.** Prove e guasti anche con più FPGA. **Basso.** Numero dei casi nel LEGGIMI.
- **Che cosa non cambia.** Il codice nuovo parte solo dove prima c'era un rifiuto. Dei 560 casi fissati ne cambiano 4: tre erano già alla seconda sistemazione, e uno prima era rifiutato e ora compila. P3, P7 e P8 valgono ancora.

### Dopo il giro 9: chip validi rifiutati
Il revisore esterno ha trovato un difetto vero, non più una prova mancante: **il compilatore rifiutava chip che ci stavano**, anche con le memorie piene al 21 % (8 memorie da 3.000 parole usate e una da 30.000 che nessuno usa, in 8 core da 32.768).
Il LEGGIMI diceva "dalla più grande in giù", ma il codice metteva prima tutte quelle usate. Non usciva niente di sbagliato: usciva un rifiuto.
- **Corretto (§3.4).** Se la sistemazione di prima non basta, si rifà da capo con tutte le memorie insieme, dalla più grande in giù, tornando sulle scelte fatte. Si rifiuta solo se nessuna sistemazione esiste, o dopo 100.000 scelte cambiate, e allora lo si dice. I 9 chip rifiutati portati dai revisori nei giri 8 e 9 ora compilano e girano come l'interprete.
- **Che cosa non cambia.** Il codice nuovo parte solo dove prima c'era un rifiuto: i 553 casi fissati danno tutti la stessa impronta di prima, e PicoRV32 ricompilato è uguale byte per byte. Le misure di P3, P7 e P8 valgono ancora.
- **Cambiamenti a macchina su `dividi4` rifatti tutti.** 352: 324 visti subito, 25 già spiegati in `mutants.txt`, 3 sfuggiti. Uno (il core pieno fino all'ultima parola) ha ora un caso fisso in `golden.py`, che sono 560; gli altri due non cambiano niente, perché l'elenco è già in quell'ordine, e sono in `mutants.txt`.
- **Che cosa resta.** Con N 1 un core ha una sola URAM se la memoria più grande ci sta: è la regola della fase 2, scritta nel piano (§3.7) e ora nel LEGGIMI con un esempio.
- **Medi.** Il controllo che ferma un programma guasto è provato anche con due processi; un documento malformato non si scrive, con la sua prova; quattro righe di `mutants.txt` avevano un effetto: ora le vede una prova e sono uscite dall'elenco.
- **`reasons` più preciso.** Vede anche le righe che girano nei processi della riga di comando e quelle eseguite al caricamento. Quelle dove non passa nessun circuito le segna a parte: per quelle vale solo il motivo scritto, non una misura.
- **Bassi.** Corretti numeri e frasi, nel LEGGIMI i comandi con cui escono i numeri e il limite su divisione e resto; un circuito fisso per lo spostamento su più di due FPGA.

### Dopo il giro 8: terzo cambio di metodo
Il giro 8 non ha trovato difetti nel compilatore né programmi sbagliati. Ha trovato una regola provata a metà e, per la terza volta, **motivi falsi in `mutants.txt`**: "questo cambiamento non ha effetto" era scritto a mano e riletto a mano.
- **`coverage_check.py reasons`** adesso lo misura: ogni riga di `mutants.txt` si confronta con il compilatore di oggi su altri circuiti che passano davvero da quella riga: tutti se sono al più 2.500, se no 1.000 a caso; 380 se la riga gira in un altro processo o al caricamento, dove non si vede chi ci passa. Delle 246 righe, 11 un effetto ce l'avevano, comprese quelle trovate dai due revisori: i circuiti che lo mostrano sono entrati in `golden.py` (553 casi invece di 542). Altre 19 le vede una prova nuova. Ne restano 216, senza una differenza in 201.433 confronti.
- **Alto, §3.8, spostamento di alberi "come oggi"** (gstack): il guasto di prima cambiava i tre parametri insieme e di molto, e uno più piccolo sfuggiva. La prova nuova (`moves`) guarda che i parametri siano quelli della fase 2, qualunque siano, e su cinque circuiti dove contano che esca la stessa cosa: su quattro lo stesso programma, sul quinto lo stesso Vcycle (a parità resta la divisione di prima, come dice il piano). Un guasto per ogni parametro, 8 su 8 presi.
- **Medi.** A parità di Vcycle con una FPGA la fase 2 può tenere la divisione spostata, il v4 tiene quella di prima: programma giusto e lungo uguale, ora scritto nel piano e provato. Il limite sulle memorie grandi vale per tutte le memorie, non solo per quelle senza istruzioni: corretto nel LEGGIMI, con i numeri. Una prova lancia davvero due compilazioni insieme con lo stesso nome.
- **Trovato da noi, misurando:** se il compilatore muore nell'istante in cui fa partire un processo, è la seconda guardia di `processi.py` a fermare il figlio. L'elenco la dava per inutile; ora ha la sua prova.
- **Bassi.** Il log della ricompilazione di PicoRV32; "cambiamenti" e non "istruzioni"; la libreria costruita in una cartella vuota; `--passi 3`; i posti in una FPGA che non esiste. Trovato da noi: con più processi i motivi di un rifiuto escono nell'ordine in cui finiscono i candidati, e `golden.py` adesso non ne tiene conto.

### Dopo il giro 7: secondo cambio di metodo
Il giro 7 ha trovato ancora regole che si possono togliere con le prove verdi, e che `coverage_check.py` non vedeva: cambiava solo condizioni, confini, costanti, segni e chiamate, e guardava solo se una regola aveva **un** guasto, non se il guasto copriva tutta la frase.
Quindi, oltre alle prove che mancavano:
- **`golden.py`**: 542 casi piccoli con l'impronta di tutto quello che esce. Chi toglie una regola qualsiasi che ha effetto su uno di questi casi se ne accorge, anche se nessuno aveva scritto una prova per quella regola. Prende i guasti dei revisori del giro 7 su cui l'abbiamo provato.
- **`coverage_check.py`** prova anche istruzioni tolte o saltate, elementi, termini e argomenti in meno, ordini rovesciati, `not` tolti: 3.162 cambiamenti invece di 1.359. Prima di cominciare controlla che le prove passino senza cambiamenti, e i programmi rovinati che il controllo accetta li esegue.
- **`controlla4.py`** rifiuta anche i documenti malformati: 48 tipi di errore invece di 42. PicoRV32 ricompilato oggi con questo controllo su 1, 2, 4 e 8 FPGA: 0 errori, e programma e documento uguali byte per byte a quelli eseguiti in P3 (`p3-pico-recompiled.txt`).

| Voto | Regola | Trovato da | Prova nuova in `prove.py` |
| --- | --- | --- | --- |
| alto | §3.1: i nomi tolti, anche delle memorie, in `NOME.tolti.txt` | tutti e due | `disco`: i nomi nel file contro quelli tolti davvero, registri e memorie |
| alto | §3.1: senza stato vivo ci si ferma **e lo si dice** | esterno | `comando`: un chip con la sola uscita costante, e il motivo stampato |
| alto | §3.4: con F = 1 un passo solo, come oggi | esterno | `uguale` e `caso` con F = 1 |
| alto | §3.4: una memoria senza istruzioni va dove c'è posto **contando le sue parole** | esterno | `limiti`: memorie grandi e piccole insieme |
| alto | §3.8: lo spostamento di alberi come nella fase 2 | esterno | `uguale` con `--sposta` |

Rifacendo tutte le prove alla fine, uno dei 173 guasti (lavoro urgente senza legami dato a KaHyPar) è sfuggito: il codice è giusto, ma il circuito di prova non arrivava a quella riga. Corretto il circuito, il guasto è preso. I cambiamenti a macchina di quella riga li vedeva già un'altra prova.

I medi: motivi falsi in `mutants.txt` (rifatti tutti), `errors` verde anche con un controllo troppo buono, `mutants` verde anche con le prove rotte, il numero di parole del programma scritto nel documento, "ogni riga del codice" che non era vero.

**Che cosa resta fuori, detto prima che lo trovi qualcuno:** un cambiamento a macchina è un cambiamento piccolo, in un punto solo; i testi dei messaggi non si cambiano (quelli che escono nei 553 casi li guarda `golden.py`); e nessuno di questi controlli dice che il piano è giusto. Quello lo dicono P2, P3, P7 e P8, che eseguono i programmi contro l'interprete.

### Dopo il giro 6: cambio di metodo
I giri 5 e 6 avevano trovato lo stesso tipo di problema: una regola del piano che il codice rispetta ma che nessuna prova guarda. Cercarle a mano ne lasciava sempre qualcuna.
Per la regola di Mirco del 23/12 (due giri con lo stesso tipo di problema: si cambia metodo) ora le cerca un programma, `coverage_check.py`, che fallisce se una regola, un errore del controllo o una delle istruzioni che cambia a macchina restano senza prova.

**I rilievi del giro 6, chiusi:**

| Voto | Regola | Prova nuova in `prove.py` |
| --- | --- | --- |
| alto | §3.2: senza `--divisione`, la divisione fra le FPGA è quella della fase 2 | `uguale`: 141 circuiti con la divisione di serie, uguali istruzione per istruzione |
| alto | §3.6: al più 8 giri fra i rimedi | `caso`: i giri di ogni calendario contati da fuori |
| alto | §3.4: con N 1 i posti della fase 2 fino a 8 core compresi | `divisione`: quale funzione sceglie i posti con 8 e con 9 core |
| medio | `--processi` | il numero che arriva al compilatore, e quanti processi sono vivi insieme |

Bassi: corrette le due frasi del piano; la legalizzazione in processi separati ha la sua prova.

**Che cosa ha trovato in più il programma:** nessun difetto nel compilatore; altre regole senza una prova, ora coperte (i legami passati a KaHyPar, il lavoro urgente diviso a mano quando i core bastano per tutti, un core con la sola uscita costante,
i registri e i lettori contati nel riparto, il conto delle istruzioni spostate, la memoria più grande messa per prima, il tetto di 2.048 core, le righe di comando sbagliate, i file di passaggio cancellati) e **tre controlli che mancavano in `controlla4.py`**: il posto di un'uscita in un core non dichiarato, il posto di un'uscita in un registro che non esiste, un core fuori dal toro.
Nessun programma sbagliato poteva uscire per questo: il modello della ISA rifiuta tutti e tre i casi quando il file si scrive. Ora li rifiuta anche il controllo. Il resto del compilatore non è cambiato, quindi le misure di P3, P7 e P8 valgono ancora.

### I rilievi del giro 5, chiusi con una prova
Il codice rispettava già tutte queste regole: il rilievo era che si potevano togliere e `prove.py` restava verde. Ora ognuna ha il suo guasto, e viene preso.

| Voto | Regola | Trovato da | Prova nuova in `prove.py` |
| --- | --- | --- | --- |
| alto | §3.2: le catene di mux si raccolgono | gstack | `catene`: 60 mux, F 1 e 2, stesso programma della fase 2 |
| alto | §3.1: lo stato morto si toglie **prima** delle catene | esterno | `catene`: la stessa catena con ogni gradino letto da un registro morto |
| alto | §3.4: una memoria senza istruzioni va dove c'è posto | tutti e due | `limiti`: 4 memorie da 15.000 parole su 4 core, N 2 |
| alto | §3.4: per N diverso da 2, 4 e 8 il passo è 1 | tutti e due | `limiti`: N 3 e 5 su tori 6 × 4, 5 × 4 e 3 × 3, compilati ed eseguiti |
| alto | §3.6: si ritardano solo i `SEND` verso il core che non sta | esterno | `caso`: ogni ritardo passato ai tempi si confronta con i core che non stavano |
| medio | la divisione scritta è quella del programma | esterno | `caso`: si confrontano le divisioni, non solo i programmi |

Bassi: corretti i numeri e le frasi sbagliate; i tre guasti presi solo con i semi di serie hanno ora un caso fisso; i due rami che salvano chip validi hanno i loro semi in `rimedi`; il limite delle memorie quasi piene è nel LEGGIMI.

## 5. Cosa resta
1. **La seconda parte.** Lotti, ordine degli invii e maschera delle memorie per la sintesi ci sono e sono chiusi (`RISULTATI-lotti-invii.md`). `XRCV`, scadenze e formato v4 sono il lavoro A3 (`PASSAGGIO.md`).
2. **N = 4 è provvisorio**: è il parametro `--memorie-ogni`, si cambia senza toccare il codice.
