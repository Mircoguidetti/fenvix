# Controllo del piano del weekend 24-27 dicembre (23/12/2026)

Documento controllato: "Piano del weekend 24-27 dicembre", versione 30. Ramo `claude/agenti` al commit 6f345825 (14:43 UTC). Stato dei lavori letto alle 15:05 UTC.
Etichette: MISURATO, STIMATO, RIPORTATO, DICHIARATO (dai thread). "Piano" = `docs/rtl-fpga/PIANO-v4.md`. "g" = giorni da senior.

**Esito: il piano regge, ma va corretto in 5 punti prima di giovedì sera.**

1. **La sintesi del v4 non si lancia così com'è.** La sintesi del core di oggi è finita: 112,9 MHz (MISURATO, RIPORTATO dal coordinatore), e ne servono almeno 140 (piano r. 474). Il punto lento è un filo diretto fra il ponte dell'host e i core, e nel codice v4 sul ramo la metà del filo che sta nei core è uguale; l'altra metà si controlla quando arriva la versione collegata alla shell. Prima si mette un registro in mezzo, poi si lancia.
2. **"Sì, push adesso" va tolto dalle cose da fare giovedì.** Quella correzione non è mai passata pulita in revisione e il lavoro sul traduttore copre già tutte le sue forme.
3. **Mancano dei casi e la soglia di 140 MHz** nella tabella "Dopo il risultato della sintesi".
4. **Test RISC-V e K1 non sono nella lista** "Cosa gira da solo", ma solo nelle tabelle delle fasi. La regola dice "i lavori scritti qui sopra" e resta ambigua: conviene aggiungerli, con U3, U4 e U5b. Il controllo tecnico dice sì a tutti e due; partono con il sì di Mirco al documento corretto.
5. **I lavori sulla parte che parla con AWS (la CL) vanno in fila**: registro sul filo lento, collegamento dello scambio, clock più lento.

## Tabella finale

| Lavoro | Nel weekend? | Quando parte | Con chi non deve stare insieme | Cosa correggere nel documento |
| --- | --- | --- | --- | --- |
| **Registro sul filo lento del ponte host, nel v4** (manca nel documento) | **Sì, è il primo** | appena il thread del core v4 si ferma (settimo giro in corso) | collegamento dello scambio, clock più lento | aggiungerlo prima della sintesi: 1-2 g (STIMATO, `P10-kit-sintesi-piano.md` §7) |
| **Sintesi di prova del v4** | Sì, 9-20 € (STIMATO), la lancia Mirco | registro messo, prove rifatte, giro di revisione chiuso | nessuno: lavora su un commit fissato | "giovedì se la correzione è chiusa". Aggiungere i comandi e le ore (sezione "I comandi che incolla Mirco") |
| **Traduttore** | Sì | già in corso | l'innesto nel convertitore vero, non la prova | l'obiettivo vale **su una copia** del convertitore. L'innesto è un passo dopo, con il sì di Mirco |
| **Correzione "Sì, push adesso"** | **No** | solo se il traduttore non riesce (piano B) | UVM, K1, test RISC-V, traduttore | toglierla da "Da fare insieme entro giovedì sera" |
| **Compilatore, seconda parte: lotti e ordine degli invii** | Sì | si chiude la prima parte | nessuno, stesso thread della prima | scrivere quali pezzi sono: circa 2-3 g su 7,5 (STIMATO) |
| **Compilatore, seconda parte: il resto** (`XRCV`, formato v4, prove sul circuito) | Sì, se resta la v4 | risultato della sintesi, dopo i lotti | nessuno, stesso thread | nella tabella della fase 3 il "sì" diventa "metà sì, metà dopo la sintesi" |
| **Resto di O8** (memorie solo in alcuni core; manca nel documento) | Sì | dopo i lotti, stesso thread, in fila | compilatore, seconda parte: stessi file. Il pezzo nel contratto ISA va in fila con la CL e i contratti | aggiungerlo alla lista. Al più 2,5-3 g (STIMATO, piano r. 472): una parte è già nella prima parte del compilatore, il thread conta prima cosa manca |
| **Corsia C2** | Sì | si chiude la prima parte del compilatore, usata a un commit fissato | nessuno: file suoi, usa il compilatore da fuori | aggiungere: gli ingressi del chip passano da `XRCV`, che la prima parte non fa. C2 lo fa da fuori |
| **Corsia C4 e C5a** | Sì | si chiude C2, stesso thread | nessuno | la rimisura del VCPL dentro C5a è già fatta (`riporti-corsia/RIMISURA.md`): toglierla |
| **UVM G3, poi G4** (con dentro P0 e P1, i controlli sul guscio) | Sì | si chiudono G1-G2 (giro 22 pulito, ultime prove in corso) | U3, U4 e U5 (stessi file, stesso thread); push di `converti.py` | "poi i banchi di prova veri": i banchi sono già chiusi; con il guscio, dopo G4, si può provare al più l'adder |
| **U3, U4, U5b** (14-23 h in tutto, STIMATO) | Se avanza tempo | si chiude G4 | in fila nello stesso thread | separarli dai banchi di U5, già fatti. Manca solo U5b, le prove per ogni caso di G3 (6-10 h) |
| **U5, banchi con il guscio** | Se avanza tempo, al più l'adder | si chiude G4 | in fila nello stesso thread | regfile e MMU no: il convertitore li ferma, e nel weekend non si cambia. Anche l'adder non è sicuro: ha il reset asincrono e chiede G3 più un passaggio in più (`g1-g2/RISULTATI.md`, "Più clock e reset asincrono") |
| **cocotb K0** | Sì | già in corso | nessuno | niente |
| **cocotb K1** | **Sì** | K0 chiuso e riuscito, G1-G2 chiusi, sì di Mirco al documento | nessuno, se legge `g1-g2/` a un commit fissato | metterlo nella lista. Vale per 13 uscite su 18 di PicoRV32 (10 registri e 3 costanti) |
| **cocotb K2** | No | si chiude G3 | UVM | niente |
| **Test RISC-V, parte su PicoRV32** | **Sì** | appena Mirco dice sì al documento, o a questo lavoro. Per il resto non aspetta niente | nessuno: cartella nuova, legge a un commit fissato | metterlo nella lista, "solo PicoRV32, sul modello" |
| **Test RISC-V su Rocket, `$display`, benchmark** | No | dopo la parte su PicoRV32 e la seconda parte del programma host | – | scriverlo come "dopo" |
| **Scambio diretto: collegamento alla shell** | Sì | risultato della sintesi | registro o correzione del clock, clock più lento: **stessa CL** | aggiungere "in fila con gli altri lavori sulla CL", circa 2 g (STIMATO). Vale anche con la strada B |
| **URAM** (1 g, STIMATO) | Sì | risultato della sintesi, anche insieme al collegamento | una correzione dentro il core (`fnx4_core.sv`); con la strada B, lo scambio veloce (`fase3/rtl/fnx_core.sv`) | "se resta la v4" è troppo stretto: il piano (r. 472) dice che serve a tutte le strade |
| **Clock più lento nella CL** (manca nel documento) | Se avanza tempo | dopo il collegamento, se il clock è sotto 250 MHz | collegamento dello scambio: stessa CL | aggiungerlo: 3 g (STIMATO, piano r. 474). Serve a tutte le strade |
| **Programma host, seconda parte** | Sì, se resta la v4 | la parte sul modello: risultato della sintesi. La parte che parla con la CL: dopo il collegamento dello scambio (piano r. 131) | nessuno: cartella sua. La riga che manca nel contratto ISA §8 la scrive chi ha il core | dividerlo in queste due parti |
| **Pagine del sito** | Sì | home approvata | un thread solo: lo stile è in comune | niente |
| **C5b, C7, pacchetti UVM, sintesi di lr10, 30 e 20 sintesi, misura su 8 FPGA, fase 6, prova finale** | No | dopo | – | giusto così |

## Quanti lavori insieme
**Fino a 8, se ognuno scrive solo nelle sue cartelle.** Adesso ne lavorano 7 senza pestarsi i piedi (MISURATO, lista dei thread delle 15:05 UTC). Ogni thread ha la sua macchina, quindi il limite non è il processore. Gli 8 sono: core v4, compilatore, corsia, UVM, traduttore, cocotb, test RISC-V, sito. Il programma host parte dopo la sintesi e prende il posto di sito o K1, che finiscono prima. Se 8 sono troppi da seguire, aspetta K1. Dove si va in fila:

- **La CL e i contratti** (`CL.md`, contratto ISA): **un lavoro alla volta**. Ordine: registro sul filo lento, sintesi, eventuale correzione, collegamento dello scambio, clock più lento. Le URAM stanno dentro il core: vanno insieme al collegamento, dopo l'eventuale correzione.
- **Il convertitore** (`converti.py`): fermo per tutto il weekend. Lo leggono UVM, K1, i test RISC-V e la prova del traduttore.
- **`PIANO-v4.md`**: lo cambia solo il coordinatore.
- **GitHub**: il traduttore usa fino a 16 macchine gratuite su 20. Un altro lavoro su GitHub può usarne 4.

Il piano ne prevedeva 3 insieme (r. 190); non è un divieto, era un calendario. Non verificato: i limiti d'uso dell'account di Claude.

**Ordine consigliato**
1. **Oggi e domani, appena si ferma il lavoro prima:** registro nel v4, G3, compilatore (lotti), C2. Sono gratis e sono i passi dopo già scritti nel piano, quindi li copre la regola di autonomia del 21/12.
2. **Con il sì di Mirco al documento corretto:** test RISC-V su PicoRV32 e K1.
3. **Giovedì:** home e pagine con Mirco; sintesi quando la correzione è chiusa.
4. **Venerdì:** Mirco incolla il comando che raccoglie il risultato.
5. **Dopo il risultato:** la fila della CL; in parallelo URAM, resto del compilatore e programma host.

## I comandi che incolla Mirco
La decisione 2 ne copre due nel weekend: il risultato di venerdì e un eventuale rilancio. Anche raccogliere il risultato del rilancio è un comando suo, e il documento non lo dice.

| Quando si lancia | Comandi di Mirco |
| --- | --- |
| **Giovedì, entro le 20 (consigliato)** | giovedì: lancio, poi un controllo dopo 2 ore. Venerdì: raccolta, **fra 14 e 20 ore dal lancio**. Se è tardi o la corsa non è finita, il comando si rilancia subito, fino all'ora ultima che stampa (circa 21 ore). Nel weekend è un comando, due se la corsa è lenta |
| Venerdì, se la correzione non è chiusa giovedì | lancio, controllo dopo 2 ore, raccolta con la stessa regola: 3 comandi. Se Mirco non può, si lancia lunedì |
| Seconda sintesi | rilancio, controllo, raccolta: **si rilancia solo se Mirco può raccogliere entro 20 ore dal lancio**, se no lunedì. Una corsa non raccolta è persa e costa fino a 19,90 € (STIMATO) |

Esempi per giovedì: lancio alle 20, raccolta venerdì fra le 10 e le 16. Lancio alle 17, fra le 7 e le 13. Lancio alle 14, fra le 4 e le 10: scomodo. **Conviene lanciare fra le 18 e le 20.**

## Dopo il risultato della sintesi: la tabella corretta
I numeri da guardare sono due. **95 %**: v4 contro strada B (piano r. 471). **140 MHz**: quello che serve per 3 volte Verilator con i numeri di oggi (piano r. 474).

Il piano usa i 140 MHz più avanti, per la sintesi alla taglia di lr10. Qui li uso in anticipo, come avviso (deciso da Claude, da rivedere). La soglia si rifà con il compilatore finito: con i primi numeri della prima parte (VCPL 2.556, ancora in revisione) scenderebbe a circa 110-116 MHz (STIMATO). Prima di fermare i lavori per una correzione si rifà quel conto.

| Risultato | Cosa parte |
| --- | --- |
| Almeno 95 % e almeno 140 MHz | si resta sulla v4: collegamento dello scambio, URAM, resto del compilatore, programma host |
| Almeno 95 % ma sotto 140 MHz | si resta sulla v4, e si corregge il punto lento (0 €) prima del resto del circuito. Compilatore e programma host vanno avanti. Non è un motivo per passare alla B |
| Sotto 95 %, o non sta nella FPGA, o supera 16 ore | una correzione sola (1-2 g), poi la seconda sintesi: la lancia Mirco. Intanto vale l'elenco della riga "Nessun risultato". Se non c'è una correzione da fare, strada B |
| Dopo la correzione è ancora sotto 95 %, o non sta, o supera 16 ore | strada B. Primo lavoro: **lo stesso registro sul filo lento nel core di oggi** (1-2 g, STIMATO), se no resta a 112,9 MHz. Si fermano `XRCV`, formato v4 e seconda parte del programma host. Lo scambio veloce nel core di oggi (5 g) e il collegamento dello scambio vanno in fila (stessi file di `fase3/`). C1-C3 della corsia si riportano sul formato di oggi, C5a si rifà e C7 si ristima |
| **Nessun risultato** (corsa fallita, o raccolta tardi) | vanno avanti: lotti e ordine degli invii, resto di O8, C2, C4, C5a, UVM, K1, test RISC-V, traduttore, sito. Aspettano: `XRCV` e formato v4, collegamento, URAM, clock più lento, programma host. Il rilancio lo decide Mirco |

**Un cambio di regola da scrivere prima di lanciare** (deciso da Claude, da rivedere). Il piano (r. 471) e `CONFRONTO-D4.md` §5 prendono come clock della B il più basso fra il core di oggi e i pezzi in comune. Presa alla lettera la regola dà 112,9 MHz: alla v4 basterebbero 107 MHz per "vincere", ma solo perché a lei il filo è stato corretto e alla B no.
- Soluzione: dal core di oggi si tolgono il percorso del ponte host, perché anche la B avrebbe il registro, **e, come già dice il piano, il buffer degli `XSEND`**. Vale il percorso peggiore dopo quei due, se il rapporto di AWS lo dà. Quasi certamente non lo dà: `rapporti.tcl` stampa un percorso solo. Allora si usano solo i pezzi della v4 che la B avrebbe uguali, come il piano fa già quando il numero manca.
- Il resto della regola non cambia: soglia del 95 %, un clock sopra 250 MHz conta 250, decisione 3. Il coordinatore lo scrive nel piano, in `CONFRONTO-D4.md` e nel documento, con il giro di gstack, e lo dice a Mirco in una riga.
- Nella regola del thread v4 va tolta la frase "se i conti non sono d'accordo decide sempre Mirco" (dalla sua lista dei lavori, 13:17 UTC): la decisione 3 dice che decide Claude con gstack.

## I motivi, lavoro per lavoro

**Il filo lento.** Letto sul ramo: `p_riga` (`fase3/rtl/fnx_cl.sv` r. 141 e 154) dà l'indirizzo, che senza registri passa dalla scelta fra i due ponti (r. 103) e arriva a `plen` (`fnx_core.sv` r. 309). Nel v4 la seconda metà è uguale: `fnx4_macchina.sv` r. 170, `fnx4_core.sv` r. 323.
- La versione v4 collegata alla shell non è ancora sul ramo: il thread deve prima guardare se il registro c'è già.
- Non basta un registro solo sulla scrittura: la risposta alle letture arriva un ciclo dopo (`fnx_cl.sv`, `p_atteso`), e lo stesso vale per l'altro ponte (`O_RISPOSTA`, OCL). Si spostano tutte e due e si rifanno le prove.
- Il tempo: 1-2 g da senior. Al ritmo visto finora sono poche ore più le revisioni (STIMATO), quindi per giovedì sera è possibile ma non sicuro.
- Tolto quel filo, il prossimo punto lento non si conosce: 140 MHz non sono garantiti.

**Il risultato si può perdere.** Con i comandi di oggi la macchina si cancella da sola circa 21 ore dopo l'accensione, e le righe non raccolte sono perse (`P10-kit-sintesi-piano.md` §4). La fine è attesa fra 6 e 14 ore (STIMATO). L'ora limite è circa 20 ore dopo l'accensione e la stampa il comando (`fase3/aws/tetto.sh`). Serve anche un controllo 2 ore dopo il lancio: una corsa fallita subito altrimenti costa fino a 19,90 € (STIMATO). I numeri del kit v4 vanno riletti quando esce. **Sintesi:** "1 usata su 5" è giusto. Con prova, correzione e lr10 si arriva a 4: nel caso peggiore (4 × 19,90 €) si passano i 75 € approvati e serve un altro sì, ma non in questo weekend.

**"Sì, push adesso".** Per il coordinatore la scheda riguarda `n5-clock/correzione-prova-mirata.patch`; il legame è una sua deduzione, la scheda non l'ho vista.
- La patch si applica ancora al ramo (provato con `git apply --check`), ma ha avuto 5 giri di revisione, nessuno pulito, e restano 4 forme critiche aperte (`PROVA-MIRATA.md`).
- Ferma con un messaggio 10 forme sbagliate. Quelle 10 e le 4 aperte sono tutte fra i casi del traduttore, che le toglie alla radice (`traduttore-radice/PIANO.md` §1).
- Cambia `converti.py`, che nel weekend leggono 4 lavori.
- Fino all'innesto quelle forme restano sbagliate in silenzio nel convertitore del ramo: è così anche oggi. Per i chip di prova non cambia niente.

**Traduttore.** Lavora su una copia e l'innesto chiede il sì di Mirco (`PIANO.md`, inizio). Lunedì Mirco trova la proposta pronta. La sua regola "dopo 2 giri si torna da Mirco" è superata dalla decisione 1.

**La decisione 1 va scritta anche in `CLAUDE.md`.** Lì c'è ancora "se dopo 5 giri non è ancora pulito, mi fermo". Oggi il compilatore si è fermato proprio per questo (commit dd873bf8, 13:36). Nel weekend un lavoro resterebbe fermo fino al controllo delle 4 ore. Prima di giovedì sera il coordinatore allinea quella riga, oppure scrive la decisione 1 nel messaggio di avvio di ogni lavoro.

**Compilatore.** Il suo piano (§2) dice "seconda parte, solo se D4 dice v4". Ma la strada B ha bisogno delle tabelle dei lotti e dell'ordine degli invii (3 g, `CONFRONTO-D4-stime.md` §4). Quindi si comincia da lì, senza le scadenze legate a `XRCV`. `XRCV` e formato aspettano il risultato anche se la sintesi slitta: è quello che dice il suo piano, e con la B sarebbero 2,5 g buttati (STIMATO). Finiti i lotti, il thread può chiudere nel frattempo quello che resta di O8, che serve a tutte le strade.

**Corsia C2.** Il contratto (`CORSIA-v4.md` r. 91 e 157) fa entrare gli ingressi del chip con `XRCV`, anche con una FPGA sola. La prima parte del compilatore produce il formato di oggi, che non lo ha. Non blocca: `core-v4/chip/chip4.py` fa già da fuori lo stesso passaggio per PicoRV32 e Rocket. Però allunga il programma, quindi il VCPL di C2 si dà con questa nota.

**UVM.** Giro 22 pulito per tutti e due i revisori, solo bassi (DICHIARATO dal thread, 15:05 UTC). G1-G2 erano stimati 11-17 ore e ne sono passate circa 31. Con lo stesso rapporto G3 e G4 (16-25 ore, STIMATE) finiscono fra venerdì e sabato.

**K1.** Il piano (r. 143) chiede G1-G4 come motivo tecnico, e per ordine la fine di UVM: "prima UVM, poi cocotb" l'ha deciso Mirco il 17/12. Partire dopo il solo G1-G2 anticipa cocotb, quindi vale con il suo sì al documento. Tecnicamente va bene perché K1 usa solo porte già provate, e il guscio approvato si fissa a un commit. Dopo G4 le stesse prove si rilanciano. Durata 3-5 ore (STIMATO), 0 €.

**Test RISC-V.** Il piano (r. 134) li fa aspettare il programma host, perché `$display` e `$finish` passano da lì. Per PicoRV32 non serve:
- la memoria sta nel nostro banco (`fase1/banco/banco_pico.py`), che già riceve i caratteri a 0x10000000;
- il repository di PicoRV32 che già usiamo, allo stesso commit, contiene 45 programmi di prova, quasi tutti presi da riscv-tests, che scrivono "OK" o "ERROR" proprio a quell'indirizzo (contati e letti oggi);
- 37 vanno sul chip già convertito. Gli altri 8 (moltiplicazioni e divisioni) vogliono PicoRV32 con due opzioni accese, cioè una seconda conversione, da provare.

Su Rocket il programma sta nella ROM dentro il chip, quindi ogni test vuole una conversione nuova: dopo. Non è già stato fatto: cercato `riscv-tests`, `rv32ui`, `rv64ui`, `tohost` in `lab/` e `docs/`, ci sono solo righe di piano. Gira nel contenitore: sono programmi corti. Tempo per i 37: circa 3-6 ore con le revisioni (STIMATO). Manca solo un piccolo file di avvio, perché ogni programma finisce con un salto da scrivere. Il sì di Mirco del 23/12 (14:19 UTC) valeva per metterli in questo controllo, non per lanciarli.

## L'obiettivo di domenica è realistico?
Quasi. Quattro righe cambiano e se ne aggiungono tre.

| Pezzo | Scritto | Corretto | Fiducia |
| --- | --- | --- | --- |
| Core v4 | sintesi fatta, scelta chiara (alto) | filo lento corretto, sintesi fatta, scelta fra v4 e B fatta. Se serve la seconda sintesi, il risultato può arrivare dopo domenica | **medio** |
| Traduttore | errori tolti, migliaia di test passati (medio) | lo stesso, **sulla copia**; innesto da approvare lunedì | medio |
| Compilatore | seconda parte molto avanti (medio) | lotti e ordine degli invii chiusi; il resto avanti se resta la v4 | medio |
| UVM | G3 e G4 in costruzione (medio) | G3 chiuso, G4 chiuso o in revisione | medio |
| Corsia | C2 chiuso (medio) | uguale | medio |
| Sito | bozze pronte (alto) | uguale | alto |
| Collegamento dello scambio e URAM | non c'erano | iniziati, se la prima sintesi basta. Con la seconda sintesi slittano | medio |
| Test RISC-V | non c'erano | 37 programmi uguali fra motore e Verilator | alto |
| K1 | non c'era | chiuso, se K0 riesce | medio |

La fiducia è una STIMA di Claude.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** il documento parola per parola; le righe citate dei piani; date e cartelle con `git log`; il filo lento nel codice di oggi e del v4; la patch con `git apply --check`; i 45 programmi di prova; lo stato dei thread.
- **NON verificato:** 112,9 MHz e il percorso peggiore (li riporta il coordinatore, il rapporto di AWS non è sul ramo); il codice v4 collegato alla shell e i suoi comandi AWS (non ancora sul ramo); il contenuto della scheda "Sì, push adesso"; che gli 8 programmi con moltiplicazioni si convertano; i limiti d'uso dell'account.
- Nessun lavoro lanciato, nessun file degli altri toccato, nessuna misura rifatta, 0 €.

## Revisione
Skill gstack `plan-eng-review` completa (versione 1.113.3.0, senza le parti interattive) e un revisore esterno: un'altra istanza di Claude con solo i file e la domanda, perché Codex non è installato. Voti: critici / alti / medi / bassi.

| Giro | gstack | Esterno | Esito |
| --- | --- | --- | --- |
| 1 | 0 / 0 / 6 / 5 | 0 / 0 / 5 / 3 | puliti tutti e due, ma con dei medi: corretti tutti, quindi si rifà il giro. I più importanti: il filo lento da correggere anche con la strada B; il cambio di regola sul clock della B detto apertamente; i comandi che incolla Mirco, contati uno per uno; i test RISC-V aspettano il sì di Mirco |
| 2 (revisori nuovi) | 0 / 0 / 3 / 4 | 0 / 1 / 2 / 2 | non pulito per l'esterno. L'alto: l'orario per raccogliere il risultato valeva solo per un lancio alle 20, e con un lancio prima si perdeva la corsa. Corretti tutti: orario legato al lancio, buffer degli `XSEND` nella regola della B, U5 solo con l'adder, resto di O8 aggiunto, decisione 1 in `CLAUDE.md` |
| 3 (revisori nuovi) | 0 / 0 / 0 / 4 | 0 / 0 / 0 / 4 | **puliti tutti e due, solo bassi**: corretti, e chiuso qui per la regola del 22/12 |
