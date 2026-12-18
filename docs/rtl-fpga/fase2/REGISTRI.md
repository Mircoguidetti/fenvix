# T3 passo 5: registri oltre 2.048 al carico di lr10 (17/12/2026), piano

Base: `PROGETTO-fase2.md` T3 passo 5 ("Registri: scansione lineare; se servono più di 2.048 registri si salva in
memoria locale") e `NUMERI.md` §3 punto 1 (prerequisito della stima di lr10). Misura: `analisi/registri.py`, uscita in
`lab/rtl-fpga/fase2/risultati/registri-k80.txt`.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO** (`risultati/registri-k80.txt`, Rocket a 64 core, F = 8, k 80 per FPGA, compilatore di oggi): la
  compilazione si ferma alla FPGA 0 sul core 28 con 2.604 registri (`ErroreCalendario`). Composizione del core 28: 188
  parole di stato, 29 costanti, **2.049 ingressi**, temporanei al picco 338 (la prima versione dello script contava
  un registro in più, corretta: ora dà 2.604 come il compilatore). Gli altri 79 core della FPGA 0 stanno al più a
  1.169. Gli ingressi
  del core 28 sono `reset` e i 2.048 registri da 1 bit `ldut/mbus/coupler_to_memory_controller_port_named_axi4/
  tl2axi4/count…count_2047`, che stanno in un'altra FPGA e arrivano come `x:` (una parola ciascuno a ogni Vcycle);
  li legge un albero di 2.047 `mux` (1.024 foglie) che sta nella FPGA 0 (letto nel FNX dai due revisori del giro 1).
  **Corretto il 17/12 notte (MISURATO, §6 punto 10):** le 1.165 operazioni (`mux`, `ne`, `eq`) che leggono i contatori (di `mbus` e di `sbus`) sono
  copiate in tutte e 8 le FPGA, non solo nella 0 (gli `add` dei contatori stanno solo nel padrone).
- **MISURATO:** le altre 7 FPGA non sono state misurate (la corsa si ferma alla prima FPGA che fallisce, come il
  compilatore); la corsa k 96 non è stata fatta. **Superato il 17/12 sera dal codice del riparto (commit 9407c5b e
  0534d2e):** 64 core F 8 k 80 compila, tutte e 8 le FPGA riparate in 1 giro (prima 2.273-2.606 registri, core 28
  della FPGA 0 a 2.604 come sopra; dopo al più 1.894), VCPL 6.084 con e senza spostamento; k 96 compila, 7 FPGA su 8
  riparate (la 3 non ne ha bisogno), VCPL 5.376 senza spostamento e 5.135 con (`risultati/t8-64core-k80-riparato.txt`,
  `t8-64core-k80-sposta.txt`, `t8-64core-k96-senza-sposta.txt`, `t8-64core-k96-sposta.txt`).
- **Dal contratto (ISA.md §2 passo 4, §5, §6):** l'host scrive ingressi e valori dello scambio fra FPGA nei
  **registri** prima del ciclo 0 di ogni Vcycle; lo stesso valore può andare in più posti (lista di (FPGA, core,
  registro)).
- **Dal codice:** ingressi e costanti non fanno iperarchi nella divisione (`COMPILATORE.md`, riga 168; `dividi.py`),
  quindi KaHyPar non vede quanti ingressi legge un core.
- **NON verificato (misura A2, §6 punto 10):** in nessuna FPGA dove stanno i nodi interni dell'albero (quelli che
  non leggono un contatore); dove stanno i lettori dei 2.048 contatori di `mbus` nella FPGA 3 (il loro padrone, la
  più lenta) e quelli dei 194 di `sbus` nella FPGA 6 (il loro padrone). Quindi non è misurato se l'albero intero pesa
  sul VCPL. MISURATO: i core che leggono copie dei contatori (`mbus` nelle 7 FPGA diverse dalla 3, `sbus` nelle 7
  diverse dalla 6) non sono il core più lento della loro FPGA.
- **NON verificato** (scritto prima del codice; il piano A basta sul Rocket a k 80 e k 96, sopra; la vecchia corsa F = 4
  k 256 non è rifatta; il modello C++ sulla corsa k 80 dà 300 cicli uguali all'interprete, `risultati/t8-64core-k80-cpp.txt`): che il piano A basti per questo caso (servono circa 5 sottoalberi da 128 nodi per togliere
  621 registri, stima di un revisore); che la causa sia la stessa nella vecchia corsa F = 4 k 256 (core 194, 3.082 registri, prima
  delle catene) e a k 96; lo dirà la prima corsa del codice nuovo.

## 1. Perché non il salvataggio in memoria scritto nel piano
Il salvataggio in memoria toglie registri ai **temporanei** (valori vivi a lungo che si scrivono con `LST` e si
rileggono con `LLD`). Qui i temporanei sono 338 al picco: anche portandoli tutti a 0 il core 28 resterebbe a
2.604 − 338 = 2.266 registri, sopra 2.048. Il grosso sono gli ingressi, che l'host scrive nei registri prima del ciclo
0: sono tutti vivi nello stesso istante, quindi nemmeno i "buchi" aiutano (colonna `con-buchi` 2.602). Metterli in
memoria vorrebbe dire cambiare il contratto dell'ISA (l'host che scrive nella memoria locale): è il piano D, sotto.
Quindi il passo 5 si fa prima **spostando chi legge gli ingressi**, non salvando in memoria (*deciso da Claude, da
rivedere*).

## 2. Piano A: riparto dei lettori di ingressi (`compilatore/registri.py`, nuovo)
1. **Conto senza tetto.** `calendario.pianifica(..., solo_conto=False)` (nuovo argomento sì/no; di serie il codice
   di oggi non cambia; con `True`) fa il calendario e la scansione lineare e scrive `P.registri_usati` per ogni core senza fermarsi.
   L'errore dei registri diventa `ErroreRegistri`, figlia di `ErroreCalendario` (stesso testo: chi oggi prende
   `ErroreCalendario` continua a prenderla); così si riconosce senza leggere il testo.
2. **Core da riparare:** quelli con `registri_usati > 2.048 − M`, con M = 64 di margine per i temporanei che cambiano
   dopo lo spostamento (*deciso da Claude, da rivedere*).
3. **Che cosa si sposta:** sottoalberi come in `sposta.taglia` (al più S = 128 nodi `op`, gruppi interi, gruppi con
   memoria mai), ma presi da **tutti** i pezzi connessi del core, nodi singoli compresi (`taglia` guarda solo il pezzo
   più grande e sottoalberi di almeno 2 nodi, `sposta.py` righe 26, 87-89, 97: qui non basta). Per ogni candidato si
   conta il **guadagno**, una stima dei registri fissi che il core non tiene più: ogni ingresso, costante o parola di
   stato (di cui il core non è padrone) letto dal candidato vale 1 / (nodi del core che lo leggono), così due
   candidati che leggono gli stessi ingressi hanno guadagno > 0 tutti e due; più 1 per ogni parola di stato di cui il
   candidato scrive il `next` se nessun altro nodo del core la legge (il padrone segue chi scrive
   il `next`, `calendario.py` righe 128-136 e 266-269: spostando il candidato il core perde la parola; misura del
   revisore del giro 4: 2.200 registri con `next = r + r` in un core, 4.401 registri, spostandone 300 a mano −599); gli ingressi che sono anche uscite o
   che nessuno legge restano nel primo core usato (`c0`, righe 65-66 e 151-165) e non contano. Una stima sbagliata costa solo un giro in più:
   il giro dopo ricalcola sul calendario vero. Si spostano i candidati con il guadagno più alto, uno alla volta, ricalcolando
   il conto stimato del core e il guadagno dei candidati rimasti dopo ogni spostamento, finché il conto stimato scende
   sotto 2.048 − M. Se nessun candidato ha guadagno > 0 ci si ferma subito (caso dei temporanei, come
   F_LARGO: va alla voce E).
4. **Dove:** uno qualsiasi dei NX × NY core entro V = 4 salti, anche vuoto (registri usati 0; `sposta.taglia` invece
   esclude i core vuoti, riga 98: qui no) con il conto stimato più basso: registri usati + ingressi, costanti e parole di
   stato che il candidato porta lì (anche il posto padrone di una parola di stato, se il candidato ne scrive il
   `next`, `calendario.py` righe 128-136); un core d'arrivo non può superare 2.048 − M con quello che riceve.
   Se c'è un candidato con guadagno > 0 ma nessun core d'arrivo ammesso, il candidato si salta; se nessun candidato
   del core si può spostare, il giro finisce per quel core; un giro che non sposta niente ferma il ciclo subito
   (`ErroreRegistri` con il motivo, senza rifare 8 calendari uguali).
5. **Ciclo:** si rifà il calendario con la divisione nuova; se un core è ancora sopra 2.048 (il tetto vero; 2.048 − M
   è solo il traguardo dentro un giro) si ripete, al più 8 giri; se non
   basta, `ErroreRegistri` (figlia di `ErroreCalendario`) con il motivo ("riparto dei registri: dopo n giri il core c ha m registri").
6. **Dove si chiama:** subito dopo `dividi`, dentro `compila_k`, in tutti e due i rami (`sposta=False` e
   `compila_spostando`), **prima** dello spostamento (`SP.sposta` chiama
   `prova(div)` fuori dal suo try, `sposta.py` riga 130), e solo quando `pianifica` dà `ErroreRegistri`: si prova la
   divisione di KaHyPar; se dà `ErroreRegistri` si ripara e si riprova; se non c'è errore il compilatore fa
   esattamente quello di oggi (nel ramo con lo spostamento la prima prova è quella che oggi fa `sposta.py` alla riga
   130, quindi nessuna compilazione in più quando non serve: si passa il risultato già fatto). La divisione riparata è quella che va in `info['div']` e
   da cui parte lo spostamento, così il controllo di `sposta_piu_lente` (`core_dividi` uguale a quello della
   scansione, `compila_fpga.py` riga 173) resta vero. Lo spostamento scarta già i passi che rompono il tetto
   (`errori=(ErroreCompila, ErroreCalendario)`).
7. **Differenze volute dal compilatore di oggi:** la scansione dei k passa da `compila_k`, quindi un k che oggi fallisce
   sui registri ora può riuscire, e `scegli_k` può scegliere un k diverso. Casi noti che oggi falliscono sui registri:
   F_LARGO a k 1-16 in `test_compila_fase1.py` (`risultati/compilatore.txt` righe 163-172; la lista che cambia è `non_stanno` di
`test_compila_fase1.py`, mentre `SALTATI_ATTESI` di `test_casi_fase1.py` riguarda `in_fila` e non cambia) e il circuito di `prova_scelta_di_k` in
   `test_compila.py` (2.200 `xor` che leggono un ingresso e lo stato); F_LARGO in `test_compila_fpga.py --fase1` (F 2
   k 2, F 4 k 1, F 8 k 1: `risultati/catene-mux.txt` riga 13). Questi casi si elencano nella prova con l'esito di oggi
   e quello nuovo, con un'asserzione (oggi `test_compila_fpga.py` non ne ha: un cambio passerebbe senza vederlo). Per questi le prove si aggiornano con i valori
   misurati del codice nuovo, scritti come differenza voluta; tutti gli altri casi restano bit per bit.
8. **Info:** chiave nuova `info['riparto_registri'] = {'giri': n, 'candidati': n, 'istruzioni': n, 'prima': {core: n},
   'dopo': massimo, 'stima_finale': {giro: {core: n}}}` (assente se non
   serve); `info['registri']` resta {core: registri} come oggi (lo leggono `mgen.py`,
   `test_compila.py`, `test_compila_fase1.py`, `analisi/sposta_regressione.py`, `analisi/fpga_lenta.py`). Stampa in
   `mgen.py` e `analisi/misura_fra_fpga.py`.

## 3. Prove (`test/test_registri.py`, `test/test_guasti_registri.py`)
1. **Circuito che rompe il tetto oggi, con k > 1.** Un albero di OR su 2.500 ingressi da solo non basta: KaHyPar lo
   divide fra i core (k 4: registri per core 736-800, si compila già oggi; misura del revisore del giro 1). Due casi:
   (a) lo stesso albero con 3 catene da 1.600 operazioni, k 4, `sposta=False`: oggi si ferma ancora sui registri
   (core 3, 3.527) e i programmi stanno sotto `P_MAX` (al più 3.086 parole), misure del revisore del giro 3 (con
   catene da 2.400 i core delle catene superano già 4.096 parole, 4.291: il riparto finirebbe su `ErroreCompila`); la
   prova controlla tutte e due le cose prima del codice nuovo: è il quadro del
   Rocket (l'albero sta sotto il carico medio di un core); (b) una `dividi.Divisione` fatta a mano che mette tutti i
   lettori di ingressi in un core. Per tutti e due: prima del codice nuovo la prova controlla che oggi si fermi sui
   registri; con il riparto si compila e il modello di riferimento dà le stesse uscite dell'interprete della fase 1
   per 50 cicli con ingressi a caso. Con k = 1 resta l'errore (nessun core dove spostare) con il messaggio nuovo.
   (c) lettori singoli: 2.200 `xor` che leggono ciascuno un ingresso diverso, messi in un core da una divisione a mano.
   (d) **dal punto di chiamata vero:** il caso (a) con `sposta=True`; un caso con `k=None` in cui il k scelto è un k
   riparato; un caso F = 2 (`compila_fpga`) con una FPGA che oggi si ferma sui registri. Questi passano da `compila_k`
   e prendono il guasto "riparto dopo lo spostamento". Per "`info['div']` non riparata" il controllo è diretto, non
   affidato a `sposta_piu_lente` (riga 173 gira solo sulla FPGA più lenta): in ogni caso riparato la prova controlla
   che `info['div'].core` sia la divisione del programma uscito (core di ogni istruzione nel programma) e che sia
   diversa da quella di KaHyPar.
2. **Bit per bit:** sui 300 circuiti a caso di `test_sposta.prova_casuali` e sui chip della fase 1 il programma è
   identico a quello di oggi (commit di partenza), tranne i casi del §2 punto 7, controllati a parte.
3. **Stato:** (e) 2.200 registri separati da 16 bit, `next = r + r`, **senza ingressi**, tutti nel core 0 di una
   divisione a mano con **k 4** (con k 2 nessuna divisione sta: 2.202 registri a metà, misura del revisore del giro 7; con un solo registro largo le istruzioni fanno un gruppo unico che non si può spostare): oggi
   4.401 registri; con il riparto si compila. Limite noto, scritto nella prova: il guadagno stimato è 1 per nodo
   (la parola) e quello vero 2 (anche il temporaneo), quindi il riparto sposta più del necessario (tutti i 2.200
   invece di circa 1.209), e anche il core d'arrivo può superare 2.048 − M (con guadagno stimato 1 e vero 2 il conto
   d'arrivo sbaglia della metà): il giro dopo lo rimette a posto; la prova stampa il VCPL prima e dopo e i giri.
   **Gruppi:** (oggi sopra il tetto, controllato nella prova, e con almeno un gruppo di riporto mosso intero) un albero con catene di riporto e una memoria: i gruppi si spostano interi, la memoria no.
4. **Guasti esistenti da aggiornare:** `test_guasti_sposta.py` riga 45 cerca il testo di `compila_k` (righe 87-89),
   che cambia: si riscrive sul testo nuovo. `SP.sposta` prende un argomento in più, `primo=None` (il risultato già
   fatto della prima prova), con il comportamento di oggi quando manca; lo passa `compila_spostando` (`compila.py`
   riga 97, chiamata anche alla riga 200), che prende anche lui `primo=None`. Le chiamate di `SP.sposta` in
   `test_sposta.py` (righe 272, 286, 293) e di `compila_spostando` (`test_sposta.py` riga 120,
   `analisi/sposta_regressione.py` riga 35) non cambiano. `_registri(P, W)` resta com'è (firma e errore, che diventa
   `ErroreRegistri`); il suo corpo senza il controllo diventa `_conta_registri(P, W)`, che `pianifica` usa solo con
   `solo_conto=True`. Così i 4 script che sostituiscono o chiamano `calendario._registri` (`analisi/registri.py`,
   `avanti_indietro_prova.py`, `attese.py`, `limite_calendario.py`) vedono lo stesso comportamento di oggi.
   `compila.py` ha la costante di modulo `RIPARO_REGISTRI = True`; `analisi/registri.py` la mette a `False`, così
   misura ancora la divisione di KaHyPar come in `registri-k80.txt`. `test_guasti_compila.py` riga 74 cerca il testo `if n > 2048:`, che resta in
   `_registri`: il guasto "limite dei registri largo" resta com'è e deve essere ancora preso (oggi lo prende
   `prova_scelta_di_k`). `FILE` di `test_guasti_compila.py` riga 16 prende anche
   `registri.py`, e `registri.py` usa il `calendario` della stessa copia (import nel modulo, niente percorsi propri).
   **Casi per i guasti** (perché ogni guasto cambi qualcosa): (f) un circuito che oggi si compila con un core fra
   1.985 e 2.048 registri (il riparto non deve partire: programma bit per bit uguale; i 300 circuiti a caso arrivano
   al più a 21 registri per core e i chip della fase 1 a 806, quindi da soli non lo vedono); (g) un ingresso letto da
   due candidati diversi nello stesso core; (h) un caso che non converge in 8 giri: (e) con k 2 (misura del revisore del giro 7: il core d'arrivo va a 3.968
   e il riparto va avanti e indietro), esito atteso misurato dal revisore del giro 9 (simulazione del riparto): il ciclo si ferma al giro 6, quando
   tutti e due i core sono sopra 2.048 − M e nessun candidato ha un arrivo, con `ErroreRegistri` "giro senza
   spostamenti"; per il tetto dei giri la prova chiama il riparto con `giri_max=3` (argomento di `registri.py`, di
   serie 8) e si aspetta `ErroreRegistri` "dopo 3 giri"; (i) un candidato che scrive il
   `next` di una parola di stato che non legge (letta in un altro core) e un core d'arrivo a 1 registro dal limite
   2.048 − M: il conto d'arrivo deve contare la parola e scegliere un altro core; (j) molti ingressi letti tutti da
   due candidati dello stesso core; (k) margine, sul caso (c) (lettori singoli, guadagno stimato 1 ciascuno):
   `info['riparto_registri']['stima_finale']` = {giro: {core: conto stimato a fine giro}}, e la prova controlla che
   al giro 1 sia esattamente 2.048 − M − 1 = 1.983 (senza margine sarebbe 2.047). Esiti attesi: (g) e (j) riparati in 1 giro, i due candidati spostati (gli ingressi in comune vanno nei
   core d'arrivo di tutti e due).
   **Regola:** la lista dei casi è il punto di partenza; un guasto del §3.5 che la prova dei guasti non prende
   (esecuzione vera, non lettura) fa aggiungere un caso finché tutti sono presi.
   In tutti i casi riparati la prova controlla anche `info['riparto_registri']`: `giri` uguale al valore atteso del
   caso e `dopo` ≤ 2.048 (il tetto; il traguardo 2.048 − M vale dentro un giro, §2 punto 5).
5. **Guasti nuovi (almeno 12, ognuno in una copia del compilatore, timeout pari a 3 volte il tempo misurato della prova senza guasti, contato come "preso"):** margine ignorato, guadagno contato male (ingressi
   letti anche fuori dal sottoalbero), parole di stato non contate nel guadagno, padrone che segue il `next` ignorato
   nel core d'arrivo, core d'arrivo oltre il tetto, giri senza fine, ingresso non portato nel core
   nuovo, gruppo spezzato, memoria spostata, `solo_conto=True` lasciato di serie, info sbagliate, riparto chiamato anche
   senza errore, riparto fatto dopo lo spostamento invece che prima, `info['div']` non riparata, candidati solo dal
   pezzo più grande. Un guasto preso solo da un KeyError/NameError/TypeError non conta.
6. **Corse vere (MISURATO):** 64 core F = 8 con k 80 e k 96 (operazioni per core come lr10 a 266 e 320 core per FPGA,
   `NUMERI.md` §3 punto 2), con e senza spostamento; la k 80 anche nel modello C++ contro l'interprete per 300 cicli
   (`modello/prova_rocket_cpp.py`). Da qui R misurato al carico di lr10, che entra in `numeri/dati.txt` come riga
   nuova (non sostituisce R a 718 operazioni per core).

## 4. Catena se il piano A non basta (dalla meno cara)
- **A2 (da misurare insieme ad A, non al posto):** il piano A toglie il problema dei registri ma non lo scambio: i
  2.048 contatori stanno in un'altra FPGA e passano tutti a ogni Vcycle (almeno 2.048 delle 4.693 parole d'ingresso
  della FPGA 0, `risultati/registri-k80.txt`). Tenere l'albero nella FPGA dei contatori (peso degli ingressi `x:` nella
  divisione fra FPGA, passo X2 di `FRA-FPGA.md`) toglierebbe tutti e due. Dopo A si misura quante parole scambiate e
  quanto VCPL costa quell'albero; se è il collo, si pianifica A2 con la sua plan-eng-review. +1-2 g. **Misurata
  (§6 punto 10):** i core che leggono copie dei contatori non sono il core più lento della loro FPGA (non misurati: i nodi interni
  dell'albero in tutte le FPGA, i lettori locali nei padroni, FPGA 3 per `mbus` e FPGA 6 per `sbus`); i contatori sono il 45% delle parole scambiate; A2 aspetta la misura di
  t_x della fase 3a.
- **B:** ingressi presi "in ritardo": l'host scrive l'ingresso in un core vicino con posto, che lo manda con `SEND` al
  core che lo legge poco prima della lettura (il registro è vivo solo dall'arrivo all'ultima lettura). Costa invii e
  traffico sulla rete; nessun cambio al contratto. +1 g.
- **C:** peso degli ingressi nella divisione: il peso di un vertice per KaHyPar = istruzioni + ingressi letti solo da
  lui, così la divisione stessa non mette 2.049 ingressi in un core. Cambia tutte le divisioni (nessun bit per bit). +1 g.
- **D:** host che scrive ingressi nella memoria locale (`LLD` al momento della lettura): cambio del contratto ISA e del
  modello di riferimento e C++; si sceglie solo se A, B e C non bastano, con plan-eng-review sul contratto. +3 g.
- **E:** salvataggio dei temporanei in memoria (il passo 5 come scritto), se dopo A-C i temporanei restano il limite.
  +2 g.
Tutte gratis.

## 5. Stima (da senior, lavoro per lavoro)
| Lavoro | Ore | Motivo |
| --- | --- | --- |
| `solo_conto` in `calendario.py` e conto per core | 0,5 | una condizione e un dizionario già calcolato |
| `registri.py`: guadagno per sottoalbero, scelta del core, ciclo | 2,5 | riusa i sottoalberi di `sposta.taglia`; nuovo solo il conto degli ingressi |
| integrazione in `compila.py`/`compila_fpga.py`, info, stampe | 1 | un punto di chiamata, prima dello spostamento |
| prove 1-3 e aggiornamento dei casi del §2 punto 7 | 2,5 | tre circuiti nuovi (albero con catene, divisione a mano, lettori singoli), bit per bit con l'harness di `test_sposta`, F_LARGO e `prova_scelta_di_k` rimisurati (la scansione rifà fino a 8 calendari per ogni k che oggi fallisce) |
| guasti (almeno 12 nuovi, 1 da riscrivere) e casi (f)-(k) | 3,5 | stesso schema di `test_guasti_sposta.py` |
| corse vere k 80, k 96 con e senza spostamento (4 corse da 34-41 min a k 256, più il riparto, che con lo spostamento si fa due volte per la FPGA più lenta) e modello C++ k 80 (circa 50 min) | 4,5 | tempi misurati delle corse di oggi (2.058-2.440 s a k 256) |
| review completa + revisore esterno, giri di correzione | 2 | come T6 e voce C |
| **Totale** | **16,5** | |
Se il lavoro finisce sotto 8 h o sopra 33 h, si rilegge tutto da capo (regola del progetto).

## 6. Cambi durante il codice (17/12, da rileggere nella review del codice)
1. **Uscite nel guadagno.** Il guadagno conta anche le uscite del chip scritte dal candidato e lette da nessun altro
   nodo del core (vivono fino alla fine del Vcycle, come un valore fisso) e il core d'arrivo le conta fra quello che
   riceve. Misura che l'ha chiesto: caso (c), 2.200 `xor` con un'uscita ciascuno, guadagno vero 2 per lettore; senza
   questo conto il core 0 scendeva solo a 2.202 stimati e non si riparava. Contare tutti i temporanei invece (prova
   fatta) faceva rimbalzare gli spostamenti fra due core nel caso (d), perché i temporanei corti di un albero non
   contano davvero: tolto.
2. **Esiti attesi aggiornati con le misure:** (e) sposta 1.209 nodi (ne servono 1.208, ognuno ne toglie 2; prima del
   punto 5 qui sotto li spostava tutti e 2.200), VCPL 4.413 → 1.995; (j) 1 giro;
   (h) "giro 8 senza spostamenti" con 8 giri (prima del punto 5 "giro 2"), e il tetto dei giri si prova con `giri_max=1` ("dopo 1 giri"): con il
   conto nuovo nessun caso semplice arriva a 3 giri; (k) sul caso (c) il conto stimato finale è fra 1.982 e 1.983 (ogni
   lettore toglie 2).
3. **(d) con la divisione fra FPGA fissata** (`dividi_fpga(..., fissa=...)`): albero e catene nella FPGA 0, un
   registro piccolo nella FPGA 1, così la FPGA riparata è la più lenta e `sposta_piu_lente` la ricontrolla.
4. **Limite trovato, non nel piano (MISURATO):** con F > 1 la FPGA 0 tiene tutti gli ingressi del chip
   (`compila_fpga.pezzo`, "rilievo 4"), e `calendario` mette gli ingressi che nessuno nella FPGA legge nel primo core
   usato. Con l'albero nella FPGA 1 (divisione di KaHyPar sullo stesso circuito) il core 0 della FPGA 0 ha 2.502
   registri, 2.500 dei quali ingressi non letti: il riparto non li può spostare (non hanno lettori) e si ferma dopo 8
   giri. Non è la causa del Rocket (core 28 con 2.049 ingressi letti, `registri-k80.txt`), ma lo diventa per un chip
   con migliaia di ingressi di primo livello. Correzione possibile (non fatta, chiede la sua plan-eng-review):
   tenere nella FPGA 0 solo gli ingressi che nessuna FPGA legge.
5. **Valori `next` nel conto (MISURATO).** Il valore `next` di una parola di stato vive dalla sua scrittura fino alla
   `scrivi` alla fine del Vcycle (`calendario._alloca`, `fine_lettura` del nodo `scrivi`), come un'uscita. Caso nuovo
   (m) `scrive_stato` (registri con `next = i xor q`, letti da altri nodi): senza contarlo un core d'arrivo stimato a
   1.984 ne aveva 2.718 e il riparto si fermava al giro 4. Ora guadagno e core d'arrivo contano anche i `next` scritti
   dal candidato e letti da nessun altro nodo del core (`lunghi = uscite | next`); sul caso (m) a k 8 la stima dei
   core d'arrivo è uguale al vero (1.101 in tutti e 8, prima della versione finale del caso).
6. **Tre guasti non presi alla prima corsa dei 16** ("guadagno contato male", "padrone ignorato nel core d'arrivo",
   "memoria spostata") e uno perso dopo il punto 5 ("parole di stato non contate nel guadagno"): regola del piano,
   si aggiungono casi finché ogni guasto è preso. Casi nuovi in `test_registri.py`: (l) 300 lettori di ingressi
   condivisi da 24 che non si spostano prima dei lettori singoli; (m) chi scrive il `next` senza leggere la parola,
   k 8: si spostano solo gli `xor` e il conto stimato di ogni core d'arrivo non è sotto il vero (chiave nuova
   `info['riparto_registri']['stima_arrivo']`); (n) memoria con 40 porte di scrittura (il guadagno più alto del core)
   che resta ferma; (o) (e) più 300 `xor` su ingressi condivisi da due: si spostano gli `add` che scrivono il `next`.
   Esito: 16 guasti, tutti presi (MISURATO, `test_guasti_registri.py`).
7. **Casi del §2 punto 7 (MISURATO):** F_LARGO in `test_compila_fase1.py` non sta nelle stesse 11 combinazioni di
   prima (cambia il motivo: riparto senza spostamenti o dopo 8 giri; k 16 L 1 ora sui programmi oltre 4.096
   parole); in `test_compila_fpga.py --fase1` le stesse 3 (F 2 k 2, F 4 k 1, F 8 k 1), fermate dal riparto. Tutte e due
   le liste ora hanno un'asserzione. F_LARGO ha registri pieni di temporanei che il riparto non conta: resta alla voce E.
8. **Prove più strette dopo il revisore esterno (MISURATO):** casi (p) margine del core d'arrivo con k 2, (q) uscite
   lette da altri nodi, (r) k 64 e arrivo entro V salti; in ogni caso riparato a mano si controllano giri, salti,
   margine d'arrivo e istruzioni spostate, e nei casi di lettori semplici i conti stimati contro il vero. 22 guasti,
   tutti presi (`gstack/28-review-registri.md`).
9. **Rilettura da capo (il passo è finito in circa 4 ore contro 16,5 stimate; revisore nuovo su ogni voce del piano,
   `gstack/28-review-registri.md` in fondo).** Mancavano tre pezzi del piano, ora fatti (MISURATO):
   - **(g)** come scritto nel piano: il caso di prima (un ingresso letto da un `and` e da un `or`) non spostava i due
     candidati, perché i 2.200 lettori singoli bastavano prima. Caso nuovo `coppie`: 450 ingressi letti ciascuno da un
     `and` e da un `or` con un ingresso proprio. Spostate tutte e due 53 coppie, 35 delle quali in due core d'arrivo
     diversi (l'ingresso va in tutti e due: modello di riferimento uguale all'interprete, conti stimati dei core
     d'arrivo uguali al vero); una coppia spezzata.
   - **(i)** come scritto nel piano, con una differenza: il core d'arrivo è a 2.048 − M − 2, non − 1. Con la scelta
     del core d'arrivo di oggi (il più scarico dopo l'arrivo) un core a − 1 respinge sia chi scrive il `next` (3
     registri nuovi) sia lo stesso nodo contato senza il padrone (2), quindi non distingue il guasto. Caso
     `padrone_vicino`, k 16 con V = 1 (vicini del core 0: 3 e 12): il core 3 a 1.982 prende un `sub` (2 registri) e
     nessuno `xor`; con il guasto "padrone ignorato nel core d'arrivo" uno `xor` va nel core 3, che arriva a 1.985
     contro 1.984 stimati.
   - **Misura A2:** al punto 10.
   Prove più strette: `giri` controllato anche in (a) con e senza spostamento, nella scansione dei k e nei due casi
   forzati, e in (d) F = 2; (h) controlla "giro 8 senza spostamenti"; in (d) F = 2 `info['div']` della FPGA riparata
   si controlla direttamente (ricompilata dà lo stesso programma, ed è diversa dalla divisione di KaHyPar), non
   tramite `sposta_piu_lente`; `prova_scelta_di_k` (`test_compila.py`) ora controlla la differenza voluta del §2
   punto 7 (misurata sui due commit: k 2 scartato prima con "core 0: 3301 registri", ora con il messaggio del
   riparto; stessi k provati {4, 8, 16} e stesso k scelto 16). Chip della fase 1 contro il compilatore di `cbcccf9`
   in uno script salvato (`analisi/registri_base_fase1.py`, chiede CIRCT e Verilator, 15 minuti; `risultati/registri-base-fase1.txt`):
   2.240 compilazioni, 2.176 uguali bit per bit, le 64 diverse tutte di F_LARGO, ferma sui registri prima e dopo
   (cambia il messaggio; nei casi che il riparto non ripara il core indicato è quello dopo i suoi giri, che può
   avere più registri di prima: per esempio F_LARGO bilanciato k 8 L 1 con LUT, 5.353 contro 2.260). Due guasti ("`solo_conto` lasciato di serie", "tetto dei registri largo") restano presi
   dal codificatore ISA (`ErroreISA`, registro oltre 2.047) e non da un'asserzione della prova: la regola del §3.5
   li ammette (non sono KeyError, NameError o TypeError) e il codificatore è il controllo vero che fermerebbe un
   programma con registri oltre il tetto. Guasti: 24, tutti presi.
10. **Misura A2 (§4; MISURATO, `analisi/albero_contatori.py`, `risultati/a2-contatori-k80.txt` e `-k96.txt`).**
   L'albero che legge i 2.048 contatori `mbus/.../tl2axi4/count*` (padrone la FPGA 3; con i 194 di `sbus`, padrone
   la FPGA 6, sono 2.242) non sta in una FPGA sola: la divisione fra FPGA copia in **tutte e 8** le FPGA le 1.165
   operazioni che leggono i contatori di `mbus` e di `sbus` (1.161 `mux`, 2 `ne`, 2 `eq`); gli `add` dei contatori (2.242) stanno solo nel
   padrone. Per questo ognuna delle altre 7 FPGA riceve tutti i 2.048 contatori e ha un core oltre 2.048 registri prima
   del riparto (la FPGA 3 è il padrone: a k 80 è riparata per un altro core, il 33; a k 96 non ne ha bisogno).
   - **Parole scambiate:** i contatori sono 15.694 delle 34.865 parole scambiate a ogni Vcycle (45%); ognuna delle 7
     coppie (3, x) porta 2.539-2.545 parole, 2.048 delle quali contatori (80-81%); la coppia più carica è (3, 6) con
     2.545. Uguale a k 80 e k 96 (la divisione fra FPGA non dipende da k).
   - **VCPL:** in nessuna FPGA, né a k 80 né a k 96, il core che finisce per ultimo (quello che dà il VCPL della
     FPGA) tiene copie dei contatori. Il core dell'albero (1.408-1.536 copie, quello riparato) finisce fra 3.546 e
     3.967 a k 80 (VCPL della macchina 6.084: al più il 65%) e fra 3.554 e 3.998 a k 96 (VCPL 5.376: al più il 74%).
     Il core con contatori che finisce più tardi è il core 6 della FPGA 3 a k 80 (194 contatori di `sbus`, 5.220).
   - **Cosa la misura NON vede:** lo script trova i core dalle copie dei contatori (ingressi `x:`), quindi vede i
     core che leggono copie dei contatori: di `mbus` nelle 7 FPGA diverse dalla 3, di `sbus` nelle 7 diverse dalla 6.
     Non vede dove stanno nei padroni gli `add` e i lettori locali (FPGA 3 per `mbus`, FPGA 6 per `sbus`), né, in nessuna FPGA, i nodi interni dell'albero che non leggono un contatore (il loro
     numero nel FNX-IR compilato non è contato; lo script non ricostruisce il legame fra i nodi del FNX-IR e le
     istruzioni dopo legalizzazione e LUT, che servirebbe per localizzarli). Il
     core 24 della FPGA 3, che dà il VCPL della macchina a k 80, non ha copie di contatori, ma non è misurato se
     tiene parte dell'albero.
   - **Esito:** i core che leggono copie dei contatori non sono il core più lento della loro FPGA; per i lettori
     locali nei padroni (FPGA 3 e 6) e per i nodi interni dell'albero resta aperto (sopra). L'albero è il collo dello scambio solo se il tempo di scambio t_x cresce con le
     parole: nel conto di oggi (`NUMERI.md`) t_x è un valore per Vcycle (2-10 µs), lo misura la fase 3a. A2 non si
     pianifica ora (*deciso da Claude, da rivedere*); si pianifica, con la sua plan-eng-review, se la misura di t_x in
     fase 3a dipende dalle parole della coppia più carica: tenere l'albero solo nella FPGA 3 toglierebbe fino a 14.336
     parole (le 7 × 2.048, meno le uscite dell'albero che andrebbero mandate) e il riparto in 7 FPGA.
11. **Differenza dal §2 punto 3 trovata alla revisione di fine fase (MISURATO dal revisore, script in
   `/tmp/rev-fine-comp/s/`, non salvato nel repo):** il piano dice che gli ingressi che sono anche uscite del chip restano
   nel primo core usato e non contano; il codice (`registri.py`, `guadagno` e `liberati`) li conta invece come liberati
   quando il loro lettore si sposta. Caso del revisore: k 16, tutto nel core 0, 2.200 ingressi letti ciascuno da uno
   `xor` dentro un albero di `or`, 1.100 dei quali anche uscite: stima a fine giro 1 2.032, vero 3.219 (senza le
   uscite, stesse mosse, vero 2.119). Effetto: solo giri in più o un `ErroreRegistri` dopo i giri; il programma non
   diventa sbagliato, perché il tetto vero lo controlla `calendario._alloca` dopo il riparto. Sul Rocket i riparti
   chiudono in 1 giro a k 80 e k 96, quindi lì non ha dato giri in più (MISURATO). Non corretto ora (*deciso da Claude, da rivedere*): la
   correzione cambia il riparto e chiede il suo giro di review; si fa se un chip si ferma per questo.
