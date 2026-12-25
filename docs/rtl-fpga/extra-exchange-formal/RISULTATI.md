# Prova formale dello scambio fra FPGA: risultati (24/12/2026, lavoro in corso)

**Nello scambio finora no: nessun errore trovato. Nella consegna del core sì: un errore vero, di gravità BASSA** (un reset troppo corto, qui sotto in "Errori"). I moduli finiti sono provati per sempre, cioè per qualunque numero di cicli, con le ipotesi scritte sotto. Il lavoro non è finito: la tabella dice che cosa manca.

Codice provato: commit 48655716, file originali mai toccati. Contratto: `scambio-pcim/SCAMBIO.md`. Prove e comandi: `lab/rtl-fpga/extra-exchange-formal/`. Spesa: 0 €. Tutti i numeri qui sotto sono MISURATI.

## Stato
| Modulo | Che cosa è provato | Esito | Profondità | File |
| --- | --- | --- | --- | --- |
| `exchange_skid` | niente perso, doppio o fuori ordine; dati fermi finché non sono presi; al più 2 posti; non si ferma senza motivo | provato | per sempre (larghezze 8 e 577 bit) | originale |
| `exchange_ocl_tap` | ogni accesso ha una risposta sola e giusta e va dalla parte giusta; una lettura non passa davanti alle scritture già viste | provato | per sempre | originale |
| `exchange_ocl_tap` | non si blocca: se fuori si aspetta al più 2 cicli, una scrittura ha risposta entro 18 cicli e una lettura entro 36 | provato | per sempre | originale |
| `fnxs_exchange` da solo | registri, errori, contatori, accendere e spegnere; righe e crediti verso sé stessa; unione delle due uscite | provato | per sempre | originale; i due moduli dentro sono sostituiti da uscite libere |
| tabella del CRC (`fnxs_crc.svh`) | uguale alla definizione di CRC-32C per ogni riga e ogni registro | provato | tutti i casi | originale |
| `fnxs_send` | regole del bus, posti nell'anello, testate, campanelli, righe, crediti, CRC | provato: 213 proprietà su 213, in un giro unico da zero sul file finale | per sempre | originale, misure vere |
| `fnxs_send` | ogni campanello attivo si ripete: al più 512 cicli per ogni partecipante attivo, più 11 | provato | per sempre | originale |
| `fnxs_send` | errore 1 per ogni risposta di scrittura non buona; contatori di righe e campanelli; `letto` si chiede di ridirlo quando è passato un quarto d'anello | provato | per sempre | originale, misure vere |
| `fnxs_send` | regola AXI4: il primo dato si offre anche se il bus non prende mai l'indirizzo (provato sul primo campanello dopo l'accensione) | nessuna violazione | 30 cicli dal reset | originale, misure vere |
| `fnxs_receive` | regole del bus, letture, campanelli, righe, crediti, CRC | provato: 170 proprietà su 170, in un giro unico da zero sul file finale | per sempre | originale, con **8 letture in volo invece di 24** (parametro `NID` del modulo) |
| `fnxs_receive` | nessuna riga esce due volte; crediti dati quanti ne dice la testata e non di più; errori 2, 5 e 6 segnalati quando servono; contatori | provato: 15 proprietà su 15 | per sempre | come sopra |
| `fnxs_receive` | le stesse, con le 24 letture vere | in coda | | originale, misure vere |
| `fnx4_raccolta`, `fnx4_consegna`, `fnx4_passo` | proprietà scritte; prime corse, fermate a metà: nessuna violazione fino al ciclo 10 circa (raccolta), 12 (consegna, con reset di 3 cicli), 13 (passo) | in corso | limitata | originali, con parametri piccoli |

Guasti messi apposta: @TOT@. Non sono tutti visti allo stesso modo:
- @REAL@: una corsa vera, dal reset, arriva a violare proprio la proprietà pensata per quel guasto (8 `exchange_skid`, 22 `exchange_ocl_tap`, 33 `fnxs_exchange`, 20 `fnxs_send`, @CORE@ `fnx4_*`);
- @STEP@ (8 di `fnxs_send`, 12 + @MT@ di `fnxs_receive`): la prova di quella proprietà non passa più;
- @INNER@ (15 di `fnxs_send`, 20 + @MI@ di `fnxs_receive`): la prova si rompe in un'altra proprietà, quasi sempre una di dentro su cui quella si appoggia. La prova intera quindi vede il guasto, ma non è dimostrato che la proprietà pensata lo vedrebbe da sola. L'elenco è in `results/step-faults.tsv`.

**Le prove non sono vuote.** Un'ipotesi sbagliata può rendere vera qualunque cosa. Due controlli:
- Per `fnxs_send` e `fnxs_receive`: due FPGA vere (file originali, 24 letture in volo) si parlano attraverso una memoria simulata in Verilator, con le mie prove intorno. La memoria fa tutto quello che il contratto permette: scritture che si vedono tardi e non in ordine, letture mescolate, righe rovinate, spegnimenti con dati in viaggio, e alla fine errori apposta. In 403 corse e 1,2 milioni di cicli (150.480 righe, 19.630 crediti, 3.989 riletture) **nessuna ipotesi e nessuna proprietà è stata violata, e tutti i 19 casi interessanti sono successi**. Se la memoria infrange una regola, un'ipotesi lo segnala. È una prova a caso, non formale. Prima avevo provato a far trovare quei casi al risolutore: ci metteva troppo o finiva la memoria.
- Per gli altri moduli i casi interessanti li ha trovati il risolutore, tutti.
- `lint.sh` controlla che nessun segnale delle mie prove sia rimasto scollegato. L'ho aggiunto dopo aver trovato il difetto di `fnx4_passo` qui sotto.

**Come leggere "per sempre".** Due pezzi: (1) la prova controlla i primi 3 cicli dopo il reset; (2) da qualunque stato in cui valgono tutte le proprietà, valgono anche al ciclo dopo. Insieme fanno una prova per qualunque numero di cicli. Per il pezzo 2 servono anche proprietà "di dentro" (nomi `i_…`), che guardano i registri del modulo. Quelle che contano per chi sta fuori si chiamano `a_…`.

## Ipotesi sull'ambiente
Se una di queste non è vera nella macchina reale, la prova non vale per quel caso.
- **Tutti:** reset solo all'inizio (3 cicli per `fnx4_consegna`: con meno c'è l'errore 1); dopo lo spegnimento si riaccende solo quando il modulo dice `quiet`; numero della FPGA, anello, sessione, partecipanti e indirizzi non cambiano mai; anelli da 512 a 32.768 righe; una FPGA non è fra i propri partecipanti.
- **`fnxs_send`:** nessun credito verso sé stessa alla porta del modulo (lo garantisce `fnxs_exchange`, provato); la risposta di scrittura arriva solo dopo l'indirizzo e l'ultimo dato; chi legge dice di aver letto solo righe già scritte; dall'altro anello non arrivano più righe di quante ne stanno oltre l'ultima testa detta.
- **`fnxs_receive`:** la memoria può rispondere in qualunque ordine, con qualunque ritardo, mescolando le letture, con **qualunque contenuto** (vecchio, sbagliato, scritto a metà) e con errori di lettura (per controllare che testa e coda vengano da un campanello vero si scelgono due valori qualunque e si suppone che nessun campanello li porti: vale per ogni coppia di valori); il mittente della stessa FPGA avanza al più di 256 righe per ciclo e mai oltre un anello (queste due cose sono proprietà di `fnxs_send`).
- **`fnxs_exchange`:** dei due moduli dentro si usano solo proprietà provate su di loro.

**Un difetto della mia prova, trovato da un guasto apposta e corretto.** Per `fnxs_receive` avevo scritto un'ipotesi ("quello che ho scritto e non è ancora letto sta in un anello") usando la testa che il modulo dà in quello stesso ciclo. Così una testa sbagliata veniva scartata come "impossibile" invece di essere segnalata: il guasto `head-to` non si vedeva. Ora l'ipotesi usa la testa del ciclo prima, ed è esattamente ciò che è provato per `fnxs_send` (`a_tail_room`). Il guasto adesso si vede. Ho riletto tutte le altre ipotesi delle prove cercando lo stesso difetto: nessun'altra lo ha.

**Un secondo difetto della mia prova, trovato dal controllo "non è vuota" e corretto.** In `fnx4_passo` avevo lasciato scollegato il segnale che sceglie il posto della parola della fermata: per il risolutore quella parola non arrivava mai, e una parte delle proprietà era vera per niente. Avevo anche supposto che la parola arrivi solo a periodo finito, mentre il contratto le permette di arrivare prima. Corretti tutti e due e rifatto tutto: prove, casi interessanti e guasti.

**Che cosa ha trovato il revisore esterno (giro 1): niente di sbagliato nei moduli, sei cose nella mia prova o nel testo, tutte corrette.**
- ALTO: "nessuna riga esce due volte" non era provato per `fnxs_receive`. Un guasto che ripete l'ultima riga (81 righe invece di 2) passava. Ho aggiunto le proprietà: il modulo originale le rispetta, il guasto ora si vede.
- MEDIO: in `fnxs_exchange` un'ipotesi (nessun credito preso nel primo ciclo dopo l'accensione) non era vera. Tolta: le 37 proprietà si provano lo stesso.
- MEDIO: errori 1, 2, 5 e 6, `letto` ogni quarto d'anello e "i dati non aspettano l'indirizzo" non erano controllati né dichiarati. Aggiunti e provati, con le profondità scritte in tabella.
- MEDIO: la memoria dei risultati di `ind.py` non teneva conto di quali ipotesi usa ogni proprietà; in teoria poteva unire due prove che si appoggiano l'una all'altra. Corretto; i risultati scritti qui non ne erano toccati.
- BASSO: un'ipotesi non dichiarata e una prova di "non vuoto" non scritta. Ora ci sono ("Le prove non sono vuote", sopra).

## Errori
**1. BASSO: `fnx4_consegna` scrive ancora per 1 o 2 cicli dopo un reset corto dato durante una consegna.**
- **Che cosa succede** (MISURATO in Verilator sul file originale):

| Cicli di reset | Cicli con una scrittura dopo il reset |
| --- | --- |
| 1 | 2 |
| 2 | 1 |
| 3 o 4 | 0 |

- **Perché:** `e2_cv` ed `e3_cv` (righe 240 e 247) non hanno `rst`, mentre i registri accanto sì; l'uscita (righe 256-257) guarda solo `e3_cv`. Una scrittura può portare fino a 8 parole.
- **Quanto conta:** poco. Nella macchina intera (2×2 core) la scrittura tardiva arriva nelle cassette solo se il comando di partenza arriva nel ciclo subito dopo il reset; senza partenza, 0. Il contratto chiede di ricaricare tutto dopo `rst`, e il caricamento riscrive le cassette. Provato con una sola tabella e un solo momento del reset, non con tutti i casi.
- **Perché sistemarlo adesso:** il bit di comando per il `rst` dei soli core non è ancora costruito (`exchange-shell/RISULTATI.md`), e nessun documento dice quanto deve durare. I banchi esistenti usano spesso 2 cicli.
- **Soluzione:** mettere `rst` a quei due registri. In una copia di prova dà 0 scritture con ogni durata; non ho rifatto con quella copia le altre prove del core. Oppure scrivere nel contratto "almeno 3 cicli" e farlo garantire dal nuovo comando.
- **Come rifarlo:** `replay/run.sh consegna_reset`. Rifatto da un controllo indipendente, con altri tre banchi suoi.

## Osservazioni (BASSO, non sono errori)
1. `fnxs_send.idle` ("niente da mandare") resta acceso per un ciclo dopo che un credito è stato preso. Nessuna regola del contratto usa `idle` per decidere, ma chi lo legge da fuori deve guardarlo due volte. Soluzione, se serve: aggiungere `!cr_v` alla riga di `idle`, come c'è già `!tx_v`.
2. `fnxs_receive`: il parametro `NID` deve essere un multiplo di 8, perché i sondaggi si liberano con i 3 bit bassi del numero di lettura. Il solo valore usato, 24, va bene. Soluzione: una riga di controllo nel modulo che si ferma con un messaggio.
3. I registri di configurazione scritti dopo lo spegnimento ma prima di `stopped` sono accettati, mentre sul bus possono ancora uscire campanelli che usano numero e sessione. L'ordine della regola 7 del contratto lo evita già. Soluzione, se si vuole più sicurezza: rifiutare la scrittura finché `stopped` è 0.

## Che cosa non è provato
- I due moduli insieme, con la memoria in mezzo: ognuno è provato da solo, e le ipotesi dell'uno sono proprietà dell'altro, ma non c'è una prova formale unica di tutta la catena. Insieme sono solo simulati ("Le prove non sono vuote").
- Il guscio `exchange_shell` intero, il collegamento vero con AWS, i tempi del circuito.
- Il CRC non prende tutti gli errori possibili (32 bit): è provato che è calcolato e controllato bene, non che nessuna riga sbagliata possa mai avere lo stesso CRC.
- "Non si blocca" per `fnxs_send` e `fnxs_receive`: ancora da fare, sarà una prova fino a un numero di cicli.

## Come rifarlo
Serve OSS CAD Suite 2026-12-23 nel PATH; per `sim/`, `replay/` e `lint.sh` serve anche Verilator. Tutto da `lab/rtl-fpga/extra-exchange-formal/`:
- `run.py` fa le prove e i casi interessanti, `run.py --faults` i guasti, `run.py NOME` una sola; `step_faults.py NOME` i guasti delle prove per sempre di `fnxs_send` e `fnxs_receive`;
- `sim/run_pair.py`: le due FPGA in Verilator, circa 2 minuti; `replay/run.sh consegna_reset`: l'errore 1; `lint.sh`: segnali scollegati.
