# Risultati: tutto pronto per provare lo scambio su una sola FPGA vera (24/12/2026)

**Lavoro chiuso il 26/12/2026.** Le prove sono passate e l'ultima revisione è pulita: zero critici e zero alti.

**Sì, i tre pezzi ci sono e passano le prove che si possono fare senza AWS e senza una FPGA.** Sono i comandi per ottenere la nostra immagine FPGA, i freni di spesa per una corsa di circa 20 ore, e il programma che fa la parte delle altre 1-7 FPGA. Spesa: 0 €. Non è stato creato niente su AWS.
Codice, in inglese: `lab/rtl-fpga/f2-exchange-prep/` (parte da `README.md`). Piano: `PIANO.md`. Le scelte sono "decise da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo i programmi qui o su GitHub:**
- i comandi AWS e i freni, contro un AWS finto che ricorda che cosa è stato creato. Davanti c'è la **vera** AWS CLI, e il pacchetto della sintesi lo fa il **vero** script del kit di AWS con un Vivado finto;
- il modulo dello scambio vero, simulato, con 1-7 FPGA finte: da solo e dietro le porte della shell di AWS;
- una corsa registrata con 2-8 FPGA simulate e ripetuta con una sola simulata e le altre finte: ogni valore uguale;
- il programma che accende e spegne, su una macchina finta e sulle pagine di memoria grandi **vere** (GitHub).

**NON verificato, perché serve AWS (una spesa o il sì di Mirco):**
- che AWS accetti il nostro file e quanto ci mette a fare l'immagine;
- che nel disco dell'FPGA Developer AMI ci sia il comando `aws`: se manca, `save_dcp.sh check` e `on_machine.sh` si fermano subito, prima di spendere. Si vedrà nella corsa breve Q1;
- che l'allarme di AWS termini davvero la macchina: finora nessuno l'ha visto scattare;
- tutto quello che riguarda la FPGA vera: shell, orologio a 250 MHz, tempi del PCIe.

**Cercato e non trovato:** un prezzo per tenere un'immagine FPGA nell'account (pagina F2 di AWS e guida delle AFI).

## 1. Che cosa si crea su AWS e come si cancella
Ogni comando si lancia solo da Mirco. Il ruolo IAM chiede un sì a parte (`FNX_SI=si`), la macchina un altro (`FNX_SPENDO=si`).

| Che cosa | Chi lo crea | Chi lo cancella |
| --- | --- | --- |
| Deposito S3 `fnx-afi-…`, privato | `storage.sh create` | `storage.sh delete`. I file della sintesi scadono da soli dopo 30 giorni |
| Ruolo e profilo IAM `fnx-afi-writer`: possono solo scrivere in due cartelle di quel deposito | `storage.sh create` | `storage.sh delete` |
| Immagine FPGA (AFI) | `make_afi.sh` | `delete_afi.sh`, a parte, con il nome scritto a mano |
| Macchina f2.6xlarge e il suo disco | `launch.sh` | si cancellano da soli; altrimenti l'allarme o `collect.sh` |
| Allarme `fnx-f2x-…` | `launch.sh` | `collect.sh`, quando la macchina non c'è più |
| Ruolo di servizio `AWSServiceRoleForCloudWatchEvents` | `launch.sh`, solo se manca | **resta**: è gratis e lo vuole AWS per gli allarmi. Si toglie da IAM, a mano |

`storage.sh delete` si ferma se butterebbe via una sintesi non ancora diventata immagine, o risultati mai scaricati. Non viene creato nessun avviso di spesa ("budget").

## 2. Quanto costa una corsa
Calcolato in due modi (`cost.py` in dollari al minuto, `cost.awk` in centesimi voce per voce), con lo stesso risultato. Prezzi già usati nel progetto: 1,98 $ l'ora la macchina, 0,08 $ per GB al mese il disco, 0,005 $ l'ora l'indirizzo; cambio 1,0855, IVA 22%.

| Caso | Minuti | Costo |
| --- | --- | --- |
| 20 ore di corsa | 1.200 | **45,36 €** |
| Corsa intera, con preparazione e salvataggio | 1.270 | 48,00 € |
| Peggior caso, fino al tetto | 1.345 | 50,84 € |

S3 non è nel conto: sono centesimi al mese per ogni GB tenuto. I file della sintesi scadono dopo 30 giorni, i risultati delle corse restano finché non si lancia `storage.sh delete`. Il limite di QA era 68 €. I freni, dal più vicino: tempo massimo di ogni passo; corsa ferma da 20 minuti; spegnimento a fine lavoro; due spegnimenti programmati al tetto; allarme di AWS da fuori. Una copia parziale dei risultati va su S3 ogni ora.

## 3. Risultati delle prove
Righe stampate: `lab/rtl-fpga/f2-exchange-prep/results/`.

| Prova dell'incarico | Esito |
| --- | --- |
| 1. Un modulo vero e 1-7 finte, lotti e crediti a caso | 960 corse (4 modi per 240), 0 fallite. In ogni modo circa 89.000 lotti e 86.000 crediti. In due modi i contatori fanno il giro |
| 2. Corsa registrata e ripetuta: 27 programmi, 2-8 FPGA, ogni FPGA a turno fa la vera | 27 su 27: ogni valore mandato e ogni stato finale uguale alla registrazione |
| 2. La stessa registrazione ripetuta di fila, senza spegnere, con il numero di corsa che fa il giro dei 16 bit | 200 giri con 3 FPGA e 150 con 6: 6.000 e 4.500 Vcycle di fila, 82.500 lotti controllati, 0 errori |
| 3. La piattaforma con 1 FPGA elencata e 1-7 finte: accende, scambia, spegne, viene uccisa a metà | 14 casi su 14, con i controlli di memoria del compilatore (ASan, UBSan) |
| 3. La stessa su pagine grandi vere (GitHub Actions, corsa 51805479202) | tutto a posto: 9 pagine ritrovate uguali dopo un `kill -9`; 2 difetti su 2 visti |
| 4. Guasti: CRC sbagliato, sessione vecchia, credito perso, finta lenta, spegnimento a metà, più altri 6 | tutti visti; la finta lenta rallenta e basta |
| 4. Il circuito vero rotto apposta, un difetto alla volta: 305, cioè tutti i 286 delle liste già fatte che stanno dentro la FPGA (179 del core e 107 dello scambio) più 19 trovati dai revisori, con 24 programmi da 2, 3 e 8 FPGA. Gli altri 30 della lista dello scambio stanno nel programma del computer, non nella FPGA. "Visto" vuol dire che almeno un programma, con una delle FPGA al posto della vera, fa fermare la ripetizione. Se passa, si rifà la stessa corsa con tutte le FPGA simulate, per sapere se quel difetto fa danni | corsa 51805479202, 25/12: 199 visti su 305. **Rifatta il 27/12 sul circuito verso 250 MHz (corsa 52065210872), con due difetti in più: 198 visti su 307** (2 parti su 20 ancora in corso il 27/12: numero **da ricontrollare**). Gli altri 109 non li fa vedere nessun programma e sono tutti dichiarati (paragrafo 7). Nessun difetto che fa danni in questi programmi passa la ripetizione. Righe in `results/circuit_faults.txt` (25/12) e `results/circuit_faults_new_circuit.txt` (27 e 28/12) |
| 5. Comandi AWS e freni | 27 prove, 0 fallite |
| 5. Un errore di AWS a ogni chiamata di ogni comando, prima e dopo che abbia effetto | 214 prove, 0 fallite |
| 6. Un difetto alla volta nel nostro codice | 115 difetti, 115 visti |

**Quanto copre e quanta memoria usa la registrazione:** la registrazione sta in memoria una volta sola e si ripete. Con 3 FPGA pesa 8.820 byte, e 200 giri coprono 3.071.589 cicli della macchina; con 6 FPGA pesa 31.176 byte, e 150 giri ne coprono 1.315.442. La più pesante delle prove, 300 Vcycle con lotti lunghi, è di 668.118 byte. La memoria quindi non cresce con la durata della corsa.

Un errore di AWS "prima" vuol dire che il comando non ha avuto effetto; "dopo" che ha avuto effetto ma la risposta si è persa. In tutti i casi rilanciare lo stesso comando arriva alla stessa fine, senza doppioni e senza niente di dimenticato.

## 4. Che cosa va aggiunto ai comandi della sintesi, che sono di altri
Senza queste righe la sintesi resta una misura e **non** può diventare un'immagine. Valgono per `core-v4-shell/aws/` e `fase3/aws/`; io non li ho toccati.
1. In `lancia.sh`: `--iam-instance-profile Name=fnx-afi-writer` in `run-instances`, `save_dcp.sh` fra i file da scaricare, e il nome del deposito passato alla macchina.
2. In `sulla_macchina.sh`, prima della build: `bash save_dcp.sh check <deposito>`. Se dice no, si ferma tutto prima di spendere la sintesi.
3. Nella riga della build: togliere `--no-encrypt`. AWS non fa un'immagine da un file in chiaro.
4. Subito dopo la build, prima dello spegnimento: `bash save_dcp.sh save <deposito> $CL fnx`.

Le sintesi di prova usano `--no-encrypt` e non salvano il file: restano valide come misura.

## 5. Limiti
- Le FPGA finte ripetono una corsa registrata, non calcolano. Venti ore si coprono ripetendo molte volte una corsa corta: un errore che nasce solo dopo milioni di cicli diversi non si vede.
- Le finte sono più veloci di FPGA vere. La prova dice se la FPGA vera manda i valori giusti e rispetta crediti, campanelli e testate; non dice quanto è veloce lo scambio con 8 FPGA.
- `launch.sh` e `collect.sh` riconoscono una macchina dalle nostre etichette. Se la risposta di AWS si perde e la macchina tarda a comparire negli elenchi, `launch.sh` lo dice e chiede di rilanciare `collect.sh`, che le rimette l'allarme. Intanto valgono i freni interni.
- Un bit sbagliato in un valore che il programma non usa non si vede a metà corsa. Nei valori mandati dalla FPGA vera si vede sempre.
- Una corsa vera deve fare almeno 24 giri. Nei primi 24 un partecipante trattiene i crediti, uno, di solito un altro, manda tardi, anche solo il lotto di fine corsa. In un giro su tre tutte le finte mandano all'ultimo momento, in metà dei giri i primi lotti arrivano prima della partenza e in 12 giri una finta manda un messaggio sbagliato (CRC, sessione o posizione, in tre giri in un messaggio di soli crediti) che poi corregge. È così che si vede una FPGA che non aspetta o non controlla. Per questo il registro 22 della FPGA vera (le riletture) non è 0 dopo quei giri.
- Quello che si vede dipende dal programma registrato: una sola registrazione non basta. La prova con la FPGA vera va fatta con tutte le registrazioni della prova larga e, per ognuna, dando alla FPGA vera ogni numero a turno, almeno 24 giri ogni volta, partendo una volta dalla corsa 65527 e una dalla 32759: così il numero di corsa, che ha 16 bit, fa il giro. Se la FPGA vera riceve lotti solo dall'host, i messaggi sbagliati non ci sono: li mandano le finte.
- **Le registrazioni di qui non si caricano su una FPGA vera.** Sono fatte per quattro forme piccole del circuito (da 4 a 12 core) e un'immagine FPGA ha una forma sola: il caricatore rifiuta le altre e lo dice. Quando la forma dell'immagine è decisa, i 24 programmi si rifanno per quella e si ripassano `sizes` e `stuck.py`. È un lavoro ancora da fare.
- **La prova larga su GitHub è del commit `cfb1ab14`.** Fino al 26/12 nel core è cambiato solo dove Vivado mette una memoria, non il comportamento: `run_tests.py`, rifatto su quel core, dava gli stessi cicli. Il 27/12 il core e i pezzi intorno sono cambiati davvero (`../clock-250/`): le due prove lunghe sono state rifatte. Due parti dei bit dei registri (0 e 5) si erano fermate su GitHub per un errore dello strumento: corretto, e rifatte qui.
- **109 difetti del circuito su 307 e 7.121 bit dei registri su 21.525 la ripetizione non li vede** con questi programmi. Rifatti il 27/12 sul circuito verso 250 MHz; prima erano 106 su 305 e 6.693 su 20.191. Gli elenchi sono `not_shown.txt` e `not_seen.txt`.
- La posizione negli anelli ha 24 bit e va avanti da un giro all'altro. Per provarla tutta, almeno una corsa vera deve continuare finché `replay_positions` supera 16.777.216 righe. Qui una prova di 200 giri arriva solo oltre i 16 bit.
- **La ripetizione non sostituisce le prove simulate.** Dice se la FPGA vera si comporta come il circuito simulato, con programmi grandi fin dove dice la tabella del paragrafo 7. Oltre quelle misure, e per i difetti elencati in `not_shown.txt`, valgono solo le prove simulate del core e dello scambio.
- I risultati di una corsa stanno in un archivio solo, al massimo 5 GB. Se è più grande, o se comprimere tutto non sta in metà del tempo rimasto, i file più grandi restano fuori finché il resto ci sta, e si perdono con la macchina: i loro nomi finiscono in un elenco e `collect.sh` lo dice. La copia di ogni ora si salta, e la macchina lo scrive, quando 3 minuti non bastano a comprimerla (qui sono circa 5 GB di testo) o quando supera i 5 GB.
- Se la FPGA vera scrive nei campanelli di altri, o negli anelli dove leggono le altre, la ripetizione la ferma. Non guarda gli anelli dove legge la vera stessa: se copre una riga non ancora letta se ne accorge il CRC, se è già letta non cambia niente. Non guarda nemmeno la parte della pagina grande che il contratto non usa, né la memoria del computer fuori dalle nostre pagine: su una FPGA vera nessuno segnala una scrittura fuori posto.
- I campi a 0 della testata si controllano nei messaggi per le finte, non in quelli per l'host.
- Se si cambia core (strada B) si rifà la registrazione.
- Il programma che `launch.sh` deve lanciare per le 20 ore (carica i core, chiama `replay_many`) non c'è: dipende dal caricatore, che è un altro lavoro.

## 6. Da dire con chiarezza
Mentre scrivevo l'AWS finto, due comandi di prova sono arrivati per sbaglio all'AWS vero. Erano due letture (`iam get-role`) con credenziali inventate: AWS le ha rifiutate e non è successo niente. Adesso ci sono due blocchi: la chiamata in rete è sostituita, e in più l'indirizzo di uscita è finto.

## 7. Revisione
Un giro = skill gstack fatta da un'altra istanza di Claude, più un revisore esterno nuovo (solo file e domanda; Codex non è installato). Rapporti in `gstack/`. Ordine dei voti: critici / alti / medi / bassi.

| Giro | Skill gstack | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1, piano | `plan-eng-review`: 0 / 0 / 6 / 6, pulito | 0 / 0 / 4 / 5, pulito | corretti tutti |
| 2, codice | `review` completa con tutti gli specialisti: 0 / 2 / 4 / 3, **non pulito** | 1 / 1 / 5 / 1, **non pulito** | corretti tutti, ognuno con una prova nuova |
| 3, codice | `review` completa: 0 / 0 / 4 / 4, pulito | 0 / 3 / 1 / 4, **non pulito** | corretti tutti, ognuno con una prova nuova |
| 4, codice | `review` completa: 0 / 0 / 1 / 4, pulito | 0 / 1 / 0 / 2, **non pulito** | corretti tutti, ognuno con una prova nuova |
| 5, codice | `review` completa: 0 / 0 / 0 / 2, pulito | 0 / 1 / 1 / 1, **non pulito** | corretti tutti, ognuno con una prova nuova; **cambiato metodo** |
| 6, codice | `review` completa: 0 / 0 / 1 / 2, pulito | 0 / 1 / 3 / 1, **non pulito** | corretti tutti, ognuno con una prova nuova; **prova automatica allargata** |
| 7, codice | `review` completa: 0 / 2 / 0 / 4, **non pulito** | 0 / 1 / 1 / 0, **non pulito** | corretti tutti, ognuno con una prova nuova; **prova larga senza l'arbitro del bus** |
| 8, codice | `review` completa: 0 / 0 / 1 / 2, pulito | 0 / 1 / 0 / 3, **non pulito** | corretti tutti, ognuno con una prova nuova; **programma con lotti lunghi** |
| 9, codice | `review` completa: 0 / 1 / 0 / 2, **non pulito** | 0 / 2 / 1 / 0, **non pulito** | corretti tutti, ognuno con una prova nuova; **le misure dei programmi hanno una prova loro** |
| 10, codice | `review` completa: 0 / 2 / 2 / 1, **non pulito** | 0 / 3 / 0 / 1, **non pulito** | corretti tutti, ognuno con una prova nuova; **scritto fin dove arriva la ripetizione** |
| 11, codice | `review` completa: 0 / 1 / 2 / 1, **non pulito** | 0 / 2 / 0 / 4, **non pulito** | corretti tutti, ognuno con una prova nuova; **i limiti li elenca il simulatore** |
| 12, codice | `review` completa: 0 / 2 / 0 / 2, **non pulito** | 0 / 1 / 1 / 1, **non pulito** | corretti tutti, ognuno con una prova nuova; **l'elenco dei bit conta solo i movimenti dopo il reset, di tutte le FPGA** |
| 13, codice | `review` completa: 0 / 1 / 0 / 2, **non pulito** | 0 / 1 / 0 / 4, **non pulito** | corretti tutti, ognuno con una prova nuova; **cambiato metodo**: ogni bit dei registri tenuto a 0, uno alla volta. Il metodo è passato da `plan-eng-review`: 0 / 1 / 5 / 3, corretti prima di usarlo |
| 14, codice | `review` completa: 0 / 1 / 1 / 3, **non pulito** | 0 / 0 / 3 / 3, pulito | corretti; l'alto: con molti risultati il salvataggio finale aveva solo 5 minuti e si perdeva tutto |
| 15, codice | `review` completa: 0 / 0 / 1 / 1, pulito | 0 / 0 / 1 / 2, pulito | corretti |
| 16, solo il salvataggio dei risultati | non fatta: era la rilettura di una correzione | 0 / 1 / 1 / 1, **non pulito** | l'alto era nella correzione del giro 15: la copia di ogni ora poteva prendere il posto di una migliore. **Cambiato metodo**: una prova passa per tutti i casi del salvataggio |
| 17, codice | `review` completa: 0 / 0 / 1 / 3, pulito | 0 / 0 / 1 / 1, pulito | corretti |
| 18, codice | `review` completa: 0 / 0 / 0 / 2, pulito | 0 / 0 / 0 / 6, pulito | tre corretti, tre scritti con il motivo nel rapporto |
| 19, documenti, elenchi e merge | `review` completa: 0 / 0 / 2 / 2, pulito | 0 / 0 / 1 / 4, pulito | corretti tutti: lo stato del lavoro, le durate, la riga sul commit della prova larga, le righe della prova larga in `results/`, e un commento di `host/replay.h` rimesso com'era perché cambiava l'archivio di `small-cl`. Rilettura delle correzioni (`gstack/21`): 0 / 0 / 1 / 2, pulito, corretti: i motivi dei 106 difetti, le righe intere in `results/circuit_faults.txt`, una frase di `PIANO-metodo.md`. Rilettura di queste: 0 / 0 / 0 / 2, pulito; due frasi cambiate con le parole proposte dal revisore, senza un altro giro |

**Il critico del giro 2:** `collect.sh`, il comando che raccoglie i risultati, poteva spegnere una corsa sana se la console di AWS non mostrava le nostre righe. Adesso la macchina lascia un segno anche su S3 appena parte. Il comando la ferma come "mai partita" solo se mancano tutti e due i segni e AWS ha risposto a tutte e due le domande.

**I tre alti del giro 3:** `collect.sh` poteva dire "non ancora finita" di una corsa finita, se AWS perdeva una risposta (adesso dice che non lo sa e chiede di rilanciare); la ripetizione non vedeva una FPGA vera che manda senza aspettare i crediti (adesso la ferma); una prova dei freni trovava un processo lasciato da un'altra prova e falliva sul codice buono.

**L'alto del giro 4:** il controllo sui crediti del giro 3 funzionava solo se qualcuno era lento. Con le finte veloci una FPGA che ignora i crediti faceva 100 giri giusti su 100. Adesso `replay_many` trattiene i crediti da solo.

**L'alto del giro 5 e il cambio di metodo:** la ripetizione dava per buona una FPGA che non aspetta i lotti degli altri. È lo stesso tipo di difetto dei giri 3 e 4: con le finte veloci chi non aspetta non si nota. Invece di correggere un caso alla volta, è nata una prova automatica: il circuito vero rotto in 14 modi scelti da noi.

**L'alto del giro 6:** la ripetizione dava per buona una FPGA che usa un lotto arrivato in anticipo, perché le finte non mandavano mai in anticipo. I 14 modi scelti da noi non bastavano. Adesso la prova usa le 207 rotture delle liste che il progetto aveva già, e il confronto lo fa la macchina intera: se una rottura fa sbagliare la macchina intera e la ripetizione non la vede, la prova fallisce.

**I tre alti del giro 7:** due rotture passavano ancora, perché le finte mandavano sempre appena potevano: adesso in un giro su tre mandano all'ultimo momento. La terza era una FPGA che scrive sopra i campanelli degli altri: se ne accorgeva solo l'arbitro del bus simulato, che su una macchina vera non c'è. Adesso lo controlla la ripetizione, e la prova larga gira con l'arbitro zitto. Rifacendola è uscito un errore del banco: il circuito simulato nasceva prima del sorteggio, quindi i registri senza reset partivano spesso da zero invece che da un valore a caso. Corretto.

**L'alto del giro 8:** nessun programma registrato aveva lotti più lunghi di una riga, mentre i circuiti grandi ne hanno da 8-20. Due rotture dei lotti lunghi passavano, e la prova larga le chiamava innocue perché nemmeno la macchina intera, con quei programmi corti, sbagliava. Adesso c'è un programma con lotti lunghi e quello che nessun programma fa vedere è elencato qui sotto invece di restare nascosto.

**Gli alti del giro 9 e il secondo cambio di metodo:** i programmi registrati erano ancora piccoli. Il lotto più lungo era di 10 righe, e il programma da 8 FPGA si fermava dopo un solo ciclo della macchina (Vcycle). Invece di allungare un programma alla volta, le misure hanno una prova loro, che fallisce se non arrivano a quelle dei circuiti grandi:

| Misura | Quanto fanno i programmi | Massimo del circuito |
| --- | --- | --- |
| FPGA insieme | 8, per 30 Vcycle | 8 |
| Righe di un lotto | 255 | 255 |
| Righe in arrivo, e in partenza, con tutte le copie | 1.020 e 1.020 | 1.024 e 1.024 |
| Lotti in arrivo, e in partenza, di una FPGA | 64 e 64 | 64 e 64 |
| Copie dello stesso lotto | 4 | 4 |
| Passi della tabella per ricevere, e per mandare | 2.912 e 3.000 | 4.096; i circuiti grandi ne hanno fino a 2.666 e 3.685 |
| Cicli di un Vcycle | 65.535 | 65.535 |
| Vcycle di una corsa che finisce con il numero chiesto | 300 | 2³² |
| Vcycle di una corsa che finisce con la fermata decisa dal programma | 300 | 2³² |
| Parole del programma di un core | 3.008, e 4.096 in un altro programma | 4.096 |
| Lotti in tutto, di tutte le FPGA | 520 | 1.024: 64 in arrivo e 64 in partenza per ognuna delle 8 FPGA |
| Scadenza più lontana di cui si vede il taglio | 4.104 | 65.535: per i tagli a 13-15 bit nessun programma |
| Righe passate in un anello, nella prova da 200 giri | più di 65.536 | contatore a 24 bit |

La tabella dice fin dove arrivano le misure, una alla volta.

**Che cosa la ripetizione non prova lo scrive la macchina, in `tests/not_seen.txt`.** `stuck.py` tiene a 0 ogni bit di ogni registro del circuito, uno alla volta, e rifà le ripetizioni: se nessuna si ferma, il bit va nell'elenco. Un registro scritto un posto o un bit alla volta (nell'elenco ha `[]` nel nome) è tenuto a 0 in tutti i suoi posti insieme: un posto solo guasto non è provato. **Dei 20.191 bit del circuito del 25/12, 13.498 si vedono e 6.693 no** (i numeri di adesso sono in fondo a questo punto). Di questi, 2.291 non valgono mai 1 con i nostri programmi, quindi tenerli a 0 non cambia niente; gli altri 4.402 cambiano, ma nessuno se ne accorge. Stanno soprattutto nello scambio: invio 2.283, ricezione 1.371, resto dello scambio 951. Poi i registri che lo collegano alla shell 961 e il core 1.127. Undici voci non vengono mai scritte. Le parti 1-4 e 6-11 della prova vengono dalla corsa GitHub 51805479202; la 0 e la 5 le ho rifatte qui, perché lì si erano fermate per un errore dello strumento, poi corretto. La correzione riguarda solo i bit che bloccano il circuito nei primi cicli, quindi le altre parti restano valide.
- L'elenco sbaglia per eccesso: ogni bit ha 6 giri invece di 24 (2 per `l-code`, `l-index` e `l-period`), e al posto della vera ci sono solo la prima e l'ultima FPGA. Un bit che risulta visto è stato provato da solo.
- **Rifatto il 27/12, dopo il lavoro verso 250 MHz (`../clock-250/`): 7.121 bit non visti su 21.525.** Di questi 2.290 non valgono mai 1. Lo scambio e il collegamento alla shell sono identici a prima, tranne un registro (`free_t`: prima non si vedeva il bit 2, ora lo 0). L'aumento è tutto nel core e intorno: da 1.127 a 1.555. I registri nuovi del core diviso lavorano solo con 5 stadi o più, e quasi tutti questi programmi ne hanno 4: la ripetizione li prova poco, li provano le prove del core. Le voci mai scritte sono 26: 11 di prima, quelle della corsia, che qui è spenta, e due dei pezzi nuovi. La parte 0/12 è stata fatta in due metà.
- "Visto" vuol dire che almeno un programma si ferma. Non vuol dire provato con ogni valore.
- **L'elenco non dice niente su:** bit fermi a 1; due guasti insieme; una copia sola fra tante (il guasto è messo in tutti i core, le corsie o i posti di una tabella); confronti che ignorano dei bit; fili e ingressi che non passano da un registro. Quattro registri non sono provati, e nell'elenco c'è scritto: `e1`, `l2`, `passo[1]` e `testa[d]`.
- Vale per le forme piccole del circuito e per questi 24 programmi: per la forma dell'immagine vera si rifà.
- Per tutto questo, per le corse più lunghe e per i difetti di `not_shown.txt` valgono solo le prove simulate del core e dello scambio.

`not_moved.txt`, l'elenco di prima, è superato: contava come movimento una parte dell'accensione.

**I cinque alti del giro 10:** ancora misure. Le tabelle dei programmi erano corte, nessuna corsa si fermava dopo tanti cicli, nessun messaggio di soli crediti arrivava sbagliato, e nessuna prova andava oltre i 16 bit della posizione. Tre programmi nuovi e una prova lunga li coprono. Uno dei tre fa vedere anche due rotture della pausa dei core che sembravano fuori portata.

**I tre alti del giro 11 e il terzo cambio di metodo:** ancora misure mancanti (due memorie usate solo in piccola parte), e una rottura dichiarata con un motivo falso. Non aggiungo più una misura alla volta. La ripetizione usa adesso anche i programmi con cui il core prova i propri limiti, che arrivano al massimo del circuito. E l'elenco di quello che non viene provato non lo scrivo più io: lo scrive il simulatore, bit per bit.

**I tre alti del giro 12:** l'elenco dei bit mai mossi era sbagliato, perché contava anche il salto dell'accensione e solo la prima FPGA di ogni programma: ne dichiarava 9.483 invece di 23.968. E tre rotture semplici passavano: il contatore dei Vcycle della corsa tagliato a 8 bit, un bit della lunghezza del programma, un bit del numero del lotto. Adesso le fanno vedere `early` allungato e due programmi nuovi, `code` e `host`. Con `code` si vede anche una rottura dell'agenda della lista del core (ciclo a 10 bit), che prima non si vedeva.

**I due alti del giro 13 e il quarto cambio di metodo:** una FPGA che taglia a 12 bit le scadenze dell'agenda passava tutti i programmi, e l'elenco dei bit mai mossi contava ancora come movimento il primo caricamento delle tabelle. Il primo lo fa vedere `code`, con una scadenza al ciclo 4.104. Per il secondo non ho corretto il conto un'altra volta: "mosso" non vuol dire "guardato". Adesso ogni bit si guasta davvero e si vede se qualcuno se ne accorge. Lo strumento ritrova da solo i tagli che i revisori avevano trovato a mano (`stuck.py --check`).

**Quello che nessun programma fa vedere.** Sono 109 difetti su 307 (fino al 26/12 106 su 305). Rifatta la corsa con tutte le FPGA simulate, non fanno danni in nessuno dei 24 programmi: per questo non si vedono. Con altri programmi potrebbero farne. Per motivo: 36 un controllo che serve solo per errori del core, di un'altra FPGA, del computer o del bus che questi programmi non fanno (le FPGA finte sbagliano solo CRC, sessione e posizione), 19 si vedono solo fermando tutto con qualcosa ancora in viaggio, 14 rallentano soltanto, 16 toccano pezzi che i programmi non usano, 9 chiedono memorie più piene, 8 una coincidenza di tempi, 2 regole del bus, 2 corse troppo lunghe, e uno ciascuno: molti giri, fuori dalle nostre pagine, un messaggio che resta sbagliato per 2 millesimi di secondo. L'elenco è in `tests/not_shown.txt`. I gruppi in cui è diviso dicono come leggiamo il circuito, non sono provati. Se ne compare una fuori dall'elenco, o se una dell'elenco si vede, la prova fallisce. Quelle che vengono dalle liste sono viste dalle prove simulate del core e dello scambio (181 su 181 per il core, 137 su 137 per lo scambio, 30 dei quali nel programma del computer), ma non lo sarebbero sulla FPGA vera. **I tre nuovi:** un credito perso quando la porta non è pronta, che prima si vedeva: ora fra due crediti ci sono almeno 2 cicli, e per perderne uno serve una coincidenza, oppure 16 crediti già in attesa per la stessa FPGA; e due della raccolta che cadevano nel ramo per `DT` = 1, mentre il circuito vero ha `DT` = 2. Gli stessi due nel ramo giusto sono i due in più della lista (`(gruppi)`), e si vedono.
