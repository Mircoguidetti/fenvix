# La corsia su lr10 vero: piano della misura (23/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip.
Qui non ci sono numeri di mercato.

**Da dove viene:** `../o8-memorie/RISULTATI-O8.md` §6, scelta dal coordinatore il 23/12. **La corsia non è una voce di `PIANO-v4.md`:** questa è solo una
misura; se metterla nel piano lo decide Mirco.

**Domande:**
1. di quanto scende il VCPL della macchina di lr10 (8 FPGA, senza stato morto, memorie in 1 core su 4) con una corsia per FPGA e circa 315 core
   normali, rispetto ai **2.570** già misurati a 331 core senza corsia?
2. con la corsia, i core oltre 331 servono?

## Cosa ha verificato / cosa NON ha verificato (prima di misurare)

- Verificato: la misura non esiste. Cercato il 23/12 "corsia" con "lr10" o "10x10" in `docs/`, `lab/` e in `git log`: ci sono solo rimandi
  (`o8-memorie/RISULTATI-O8.md` §6, `lr10-fnxir/RISULTATI-LR10.md`, `divisione-urgenti/`, piani delle fasi). La corsia è misurata su PicoRV32, Rocket a 1 e 6 core e, con Lf 2,
  Rocket a 64 core (6 FPGA su 8 con i vincoli).
- Verificato: la forma da usare è Lf 4, 8 posti, 4 copie, salto 4 (`corsia-calendario/registri/RISULTATI.md` §1 e §5: Lf 2 non regge i 250 MHz da sola,
  Lf 4 sì; MISURATO con Vivado, senza gli incroci e senza i core normali accanto).
- Non verificato, e resta fuori: la frequenza con la corsia, gli incroci e i core normali nella stessa FPGA; la codifica delle istruzioni della corsia;
  il programma vero del motore (si costruisce il calendario, non le istruzioni).

## Come

1. **Stesso punto di partenza di O8:** i pezzi di lr10 in `/tmp/lr/sm/pezzi`, lo stesso `lr10.programma`, la stessa divisione in core di `o8.py` con lo
   stesso seme. Dove la forma è già in `o8-memorie/risultati/lr10sm/` (420 core, e 331 per le corse senza corsia) il programma si ferma se il VCPL senza
   corsia non è uguale: è il controllo che si parte dallo stesso programma, non una misura nuova.
2. **Corsia usata da fuori** (`lab/rtl-fpga/corsia-lr10/corsia_lr10.py`): `calendario_corsia.misura_fpga` con il calendario vincolato dai banchi, come
   `registri/vincolo.py`. Le opzioni sono quelle della corsa Lf 4 del Rocket a 6 core (`GRANDE`: 10 giri del piano B 1, 30 passi del
   piano B 2, pazienza 8, 2 giri per passo). **Una differenza (trovata dal giro 2):**
   `calendario_corsia.divisione_con_corsia` sposta le istruzioni una a una e può mettere un `ADDC` nella corsia e l'`ADD` che gli dà il riporto in un core normale; un `SEND` azzera il riporto (ISA §4), quindi
   il programma sbaglierebbe i conti. Qui, da fuori, la catena di riporto va nella corsia intera (`con_catene`). Nessun file di altri cambia; niente si scrive in `corsia-calendario/`.
3. **Corse** (0 €, questa macchina; seme 1, tutte e 8 le FPGA):
   - **315 core, N 4, con la corsia:** risposta alla domanda 1;
   - **420 core, N 4, con la corsia:** risposta alla domanda 2. Sono i core della logica snella (`RISULTATI-O8.md` §3, riga 3a);
   - **semi 2 e 3** sulle FPGA 5 e 6 e su quella che comanda, se è un'altra, uguali nelle tre forme (315 e 420 con la corsia, 331 senza);
   - **senza corsia, con la sola priorità corretta** (`migliora`, piano B 1) a 331 core: la corsia usa un calendario migliore di quello del
     compilatore. Senza questo confronto si darebbe alla corsia un merito che è del calendario.
4. **Una FPGA alla volta, un file per ogni corsa finita:** se la macchina si ferma si riparte da quella che manca. Prima la 6 (la più grande) e la 5
   (la più lenta). Memoria: FPGA 5 a 315 core 4,1 GB (MISURATO, con un passo solo del piano B 2); in O8 le altre chiedevano 5,5 GB a 331 core e 6,8-6,9 a 420. Due corse
   insieme a 315 core dopo aver visto il picco vero della 6; a 420 una alla volta, o due solo se la somma dei picchi misurati resta sotto 12,9 GB (l'80%). Piano B se una non ci
   sta: il grafo di oggi scritto su disco.
5. **Conto finale:** VCPL della macchina = quello della FPGA più lenta; velocità = f / (VCPL + f · t_x), f 250 MHz, t_x 0, 2,74 e 6,38 µs (STIMATI,
   `lr10-fnxir/RISULTATI-LR10.md` §4).
   La macchina del seme s è il massimo delle 8 FPGA, con il seme 1 dove s non c'è.
6. **LUT:** incroci rifatti con i core che su lr10 mandano e ricevono davvero (formula di `registri/costo.py`), poi core che restano =
   (1.086.400 − LUT della corsia) / 3.273. Se sono molto meno o molto più di 315, si scrive e si corregge con una corsa al numero giusto.
   A 420 core con la corsia restano circa 2.446-2.460 LUT per core invece di 2.586: la logica deve scendere di circa il 33% invece del 28% (STIMATO). Si scrive nella risposta 2.

## Cosa mi aspetto, scritto prima di vedere i numeri delle corse vere

*(Vista prima: solo la prova corta sulla FPGA 5, 315 core, un passo solo di `affina`: 2.687 senza corsia, 2.211 con la corsia, limite 1.725.)*

- Senza corsia, a 331 core la fila (90-99 istruzioni × 14 = 1.260-1.386 cicli) pesa più del lavoro (1.242-1.655 per core in media) solo nella FPGA 5; a 420 solo nelle FPGA 2 e 5 (senza contare gli invii, in tutte).
- Con la corsia la fila si accorcia e il lavoro resta: la corsia ne prende poco (sulla FPGA 5 l'1%). A 331 core il core più carico della FPGA 6 ha già 1.873 parole di programma; a 315 saranno
  circa 1.970 (STIMATO). Quindi a 315 core al massimo circa **1,3 volte** nel VCPL della macchina e 1,23 in velocità (t_x 2,74).
- Mi aspetto a 315 core 1,1-1,25 volte nel VCPL e, con la corsia, un guadagno da 315 a 420 core maggiore di quello senza corsia da 331 a 420 (0,96-1,05 fra i semi).

## Regola per decidere, scritta prima

Tutto sulla **velocità con t_x 2,74** (quella con 6,38 si riporta accanto), macchina dei semi 1, 2 e 3, confronto seme per seme.
1. **La corsia serve** se a 315 core batte il 331 senza corsia **con la priorità corretta** di almeno il 5% come mediana, e in tutti e tre i semi va più veloce. **Non serve** se in tutti e tre
   resta sotto il 5%. Il numero contro i 2.570 si riporta accanto.
2. **I core oltre 331 servono con la corsia** se 420 batte 315 di almeno il 5% come mediana, e in tutti e tre i semi va più veloce. **Non servono** se in tutti e tre resta sotto il 5%.
3. Altrimenti si aggiungono i semi 4, 5 e 6 sulle stesse FPGA e si rifà la regola con 6 semi: **serve** con mediana almeno 5% e almeno 5 semi su 6 sopra 1; **non serve** con mediana sotto il 5% e almeno 4
   semi su 6 sotto il 5%. Solo il resto è **non deciso**, e si scrive così. *(La parte "non serve" con 6 semi è stata aggiunta dopo aver visto le FPGA 5 e 6 del seme 1, su rilievo del revisore: prima non c'era modo di arrivarci.)*
4. Ogni VCPL con la corsia è un **limite alto**: il calendario è un'euristica. Entra nella regola il numero più basso trovato con la ricerca del §"Cosa è cambiato", la stessa per ogni FPGA, seme e
   numero di core. Accanto si scrive il `limite`, sotto il quale quel grafo non può scendere.

Perché: in O8, senza corsia, da 331 a 420 core la velocità va da 0,96 a 1,05 secondo il seme; un seme solo non dice niente.

## Prove che il numero è giusto

- `verifica` e `verifica_banchi` della corsia: zero errori su ogni calendario finale (la corsa si ferma se ce n'è uno); con la corsia vuota il
  calendario ridà nodo per nodo i tempi del compilatore (controllo già dentro `misura_fpga`).
- **Secondo modo, indipendente** (`ricontrolla.py`): dal calendario finale salvato (nodo, core, ciclo) e dal programma W (con le LUT fuse, `lut.fondi`), senza usare gli archi del
  compilatore né il codice della corsia, si rifanno: ogni istruzione una volta sola, arrivo dei valori letti, riporti nello stesso core, letture dello stato vecchio prima della scrittura, memorie nel loro core, solo in 1 core su 4 e in ordine,
  posti per ciclo, collegamenti del toro, arrivi per ciclo, **banchi della corsia** (posto e porta unici, un indirizzo per banco e campo per ciclo, al più 256 registri per banco), VCPL.
  Conta anche i **registri dei core normali** nelle due parti dell'ISA v2 (1.792 e 256): O8 era già a 234 su 256 nella rete della FPGA 2.
  Se un core li supera, accanto al VCPL si scrive quanti core sono: il numero vale solo con il riparto dei registri (`fase2/REGISTRI.md`).
- Un guasto messo apposta per ogni voce, nel calendario salvato: ognuno deve essere trovato.
- Tabelle finali da un programma, rifatte in awk.

## Tempo e piano B

MISURATO nelle prime due corse (poi rifatte per il difetto dei riporti): 18 minuti e 4,6 GB la FPGA 5, 27 minuti e 5,8 GB la 6. Due insieme ci stanno. 16 corse con il seme 1 e 8 con i semi 2 e 3: circa 10 ore di
macchina, 5-6 vere; più 12 corse corte senza corsia, e 2 ore di revisioni. Se servono i semi 4-6: altre 12 corse, 2,5-3 ore vere. Le corse più utili vanno per prime.
Se una corsa è troppo lunga: meno passi del piano B 2 (il numero che esce è un limite alto del VCPL, e si scrive). Se la corsia a 8 posti non basta (posti
pieni), si prova quella a 16 posti (`--nf 16`) solo nel calendario, scritta come "non sintetizzata".

## Cosa è cambiato dopo il giro 3 (23/12, 04:00 ora italiana), e perché

Il revisore esterno del giro 3 ha provato che cercando più a lungo il VCPL della FPGA 5 scende ancora di molto, più della soglia del 5%. In Python cercare a lungo su 8 FPGA non sta in una notte. Quindi:
- **`corsia.cpp`** rifà grafo, calendario e banchi con le stesse regole e nello stesso ordine, circa 30 volte più veloce. Controllo (`prove.py`, MISURATO): sulle FPGA 5 e 6, con e senza corsia, stessi VCPL,
  stesso limite e **stesso ciclo, posto, porta e banco per tutti i 965.142 nodi** della versione Python.
- **La ricerca è più lunga e parte da una corsia vuota**, invece che dall'insieme del modello del giro 4: a ogni passo vanno nella corsia le catene critiche dei C nodi che finiscono più tardi (prima solo una), 3
  giri di priorità per passo, fine dopo 40 passi senza migliorare. C è 16: con C 4 si trova quasi lo stesso (FPGA 5: 1.566 contro 1.578; FPGA 6: 2.202 contro 2.194) in
  1,7-2,8 volte il tempo. I valori sono stati scelti provando le FPGA 5 e 6 a 315 core, seme 1: lì il risultato è
  quindi un po' favorito; sulle altre FPGA, sugli altri semi e a 420 core no.
- **Tre semi su tutte e 8 le FPGA**, non più solo sulla 5 e sulla 6: 72 corse (315 e 420 core con la corsia, 331 senza).
- Il confronto senza corsia ha 30 giri di priorità: con 250 giri la FPGA 5, che comanda, resta a 2.549 e la 6 scende da 2.549 a 2.540: la macchina non cambia (MISURATO dal
  revisore del giro 4).
- **La regola:** le soglie e i punti 1-3 restano quelli. Il punto 4 è cambiato dopo aver visto le FPGA 5 e 6 a 315 core, seme 1 (rilievo M1 del giro 3): prima il numero rifatto con più giri si riportava
  accanto, ora decide il numero della ricerca lunga. Vale uguale per tutte le forme ed è stato scritto prima di ogni numero a 420 core.
- **Aggiunte dopo, fuori dalla regola** (alle 04:50 UTC, dopo i semi 1 e 2): le stesse 24 divisioni a 420 core anche **senza** corsia, con la stessa ricerca del 331. Dicono se i core in più servono
  per merito della corsia o della priorità corretta.
- **Superati da questa sezione:** i punti 2, 3 e 5 di "Come" (opzioni, semi su poche FPGA) e "Tempo e piano B".

## Revisioni del piano

| Giro | gstack `plan-eng-review` | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1 | 0 CRITICO, 1 ALTO, 5 MEDIO, 3 BASSO (`gstack/01-…`) | 0 / 0 / 2 / 3 (`gstack/02-…`) | NON PULITO: corretti tutti (regola per decidere, attesa, memoria, banchi, registri, nomi dei file, `--nf 16`) |
| 2 | 0 / 1 / 1 / 4 (`gstack/03-…`): la corsia spezzava 2 riporti su 879 nella FPGA 5 e il ricontrollo non lo vedeva | 0 / 0 / 2 / 3 (`gstack/04-…`) | NON PULITO: corretti tutti, le due corse fatte si rifanno |
| 3 | 0 / 0 / 0 / 3 (`gstack/05-…`) | 0 / 0 / 1 / 2 (`gstack/06-…`) | PULITO, con un medio (la ricerca troppo corta): cambiato il metodo come sopra, il nuovo codice passa dalla revisione dei risultati |

Le revisioni del codice e dei risultati (giri 4-6) sono in `RISULTATI.md` §7.
