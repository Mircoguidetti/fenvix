# Il circuito piccolo per una FPGA vera: piano corto (25/12/2026)

Incarico: `../lavori-lanciabili/CONTROLLO-25-12-orologio.md`, paragrafo 1 e testo 1. Qui c'è solo **come** si fa; le prove di chiusura sono le dieci di quel foglio.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo il codice** (73e28dc2; programma host a cf7e81b5): i formati dei file, i registri, i passi dei comandi AWS citati qui sotto. La nostra scheda si presenta con il numero PCI `0xF010` (`cl_id_defines.vh` del CL_TEMPLATE, che la sintesi usa), non `0xF001` come l'immagine pubblica: il driver va installato per quello.
- **Verificato sulle fonti:** AMD scrive che senza `xilinx_schematic_visibility` i nomi dentro un circuito cifrato escono come `<hidden>` in rapporti e log ([diritti](https://docs.amd.com/r/en-US/ug1118-vivado-creating-packaging-custom-ip/AMD-Tool-Rights)); la chiave del kit AWS non lo nomina. AMD scrive anche che si può cifrare un file di progetto già fatto, con `write_checkpoint -encrypt` ([pagina](https://docs.amd.com/r/2025.2-English/ug1118-vivado-creating-packaging-custom-ip/Encrypting-a-Checkpoint-with-Vivado)); se vale dopo l'instradamento la pagina non lo dice.
- **Verificato nel kit:** `--no-encrypt` salta solo la cifratura dei sorgenti (`encrypt.tcl`, r. 36-42). Il kit non cifra mai il file finale con un comando suo.
- **NON verificabile gratis:** se AWS accetta un file in chiaro per F2 (una sua risposta dice che cifrare è [facoltativo](https://repost.aws/questions/QU2xno6l9lS7ixQj7SNBhnRg/tradeoffs-of-enabling-amp-disabling-source-encryption-in-encrypt-tcl), un'altra dice che senza la creazione fallisce); se `write_checkpoint -encrypt` riesce sul nostro circuito e se AWS prende quel file; tutto quello che riguarda la FPGA vera.
- **Stato:** lavoro in corso, a 14 stadi (sì di Mirco del 25/12/2026). Che cosa è provato e che cosa manca sta in `PASSAGGIO.md`.

## 1. La cifratura: le due strade, e una via di mezzo
| Strada | Che cosa si fa | Quando | Costo in più |
| --- | --- | --- | --- |
| **(a) in chiaro** | si costruisce in chiaro, come oggi, con tutti i controlli per nome; si salva il file; si chiede l'AFI con un permesso apposta, `FNX_CHIARO=si` (`FNX_FORZA` da sola toglierebbe anche il controllo dei tempi) | per prima | 0 |
| **(a2) cifrare il file già fatto** | nella **stessa** macchina, come ultimo passo (dopo i rapporti e il salvataggio di (a)), Vivado riapre il file e ne scrive una copia cifrata, con pacchetto, manifesto e impronta suoi (`encrypted=checkpoint`) | si usa solo se AWS rifiuta (a) | al massimo 45 minuti di macchina, circa 0,70 € (`costo.py`). Parte solo se resta tempo. Con l'opzione il tetto della macchina passa da 1.100 a 1.160 minuti: massimo 18,34 € invece di 17,40 €; lo stesso tetto lo legge `raccogli.sh`, se no spegnerebbe la macchina prima. Se non riesce si scrive e basta: il file di (a) è già salvo |
| **(b) cifrare i sorgenti** | sintesi nuova con i sorgenti cifrati e `xilinx_schematic_visibility` = "true" aggiunto alla copia della chiave sulla macchina | solo se AWS rifiuta (a) e (a2) | **un'altra sintesi, 9-20 €**. È la sesta: serve un altro sì di Mirco |

- (a2) non era nell'incarico: è un'aggiunta decisa da Claude, da rivedere. Costa poco e può evitare la seconda sintesi. I controlli sui nomi valgono anche per lei: il circuito è quello di (a), già controllato in chiaro.
- **Mai un'AFI senza la prova che i vincoli ci sono e sono rispettati.** `constraints=proved` vuole tre cose: le due righe `FNXK CROSSING OK (...): cores at 210 MHz` (dopo la sintesi e prima del piazzamento) **e**, sul circuito finito, `fnxk_check` e `fnxk_late` tutti e due senza rilievi (li chiama già `rapporti.tcl`). Il pacchetto si salva subito dopo la build, in `dcp/unproved/` e senza `.info`: così anche il `make_afi.sh` di `f2-exchange-prep` lo rifiuta. Solo dopo i rapporti va in `dcp/` con il suo `.info`, e solo se anche i tempi sono rispettati. Rapporti interrotti: resta non provato. Anche `storage.sh delete` si copia, perché conosca la cartella nuova.
- La copia di `make_afi.sh` rifiuta **sempre**, senza modo di forzare, tempi violati e vincoli non provati. I comandi "rilancia" che stampa puntano alla copia, non all'originale.
- `check_crossings.tcl` si ferma già se non trova i pezzi. La copia distingue "il passaggio non c'è" da **"nomi nascosti dalla cifratura"**. Le righe che le prove leggono le stampa il programma vero, non un testo scritto a mano nel Vivado finto.
- La sintesi a 324 core resta una misura in chiaro: senza l'opzione i comandi fatti sono uguali a quelli di oggi, tranne le righe che leggono l'opzione, scaricano gli stessi 31 file e non chiedono deposito né ruolo.

## 2. I cinque pezzi
Tutto in `lab/rtl-fpga/small-cl/`. Una sola fonte per la forma, `shape.json`: 4 × 3 core, L 14, DP 3, DT 2, 32.768 parole, memoria in tutti, XF 512, tabelle 4.096, 210 MHz.

```
programs.py ─> record.py ─> *.fnxr (traffico)  ┐
                       └──> *.fnxw (parole)    ├─ recordings.tar.xz ─> on_machine.sh ─> payload.sh prepare/run
shape.json ─────────────────────────────────────┘                                          └─> small_cl (C): board.c + mixed_platform + replay
fai_aws.py (di oggi) ─> make_commands.py ─> lancia.sh, sulla_macchina.sh ... con l'opzione AFI ─> save_dcp.sh ─> make_afi.sh
```

- **A. Forma.** `shape.py` legge `shape.json` e dà la forma a tutti: registrazioni, prove, programma C, comandi della sintesi. `moved.py` e `circuit_faults.py` rilanciano sé stessi e tornerebbero alla forma vecchia: un solo ingresso nostro, `shaped.py`, mette la forma in `Recorded`, sostituisce i programmi, fa passare da sé ogni figlio e tiene gli elenchi `not_moved` e `not_shown` nella nostra cartella. Ogni figlio stampa la forma del circuito che ha costruito, e la prova conta una riga per figlio.
- **B. Registrazioni.** `record.py` parte da `one_shape.py`. I quattro programmi impossibili (`l-agenda`, `l-long`, `l-period`, `random 2`) e i due da ritarare (`pauses`, `long`) si riscrivono in `shape_programs.py` con le durate vere. Accanto a ogni traccia, un file di parole per ogni FPGA che può essere vera (`.fnxw`): indirizzo, valore e "si rilegge / non si rilegge" di ogni parola da caricare, stato atteso alla fine, forma, impronta della traccia e impronta di sé stesso. Così una registrazione di un'altra forma, o con una parola cambiata, si rifiuta **prima** di toccare la scheda.
- **C. Caricatore.** `board.c`, piccolo, sopra `aws.c` del programma host (copia identica, con l'impronta controllata). Le parole vengono da `carica4.py`: lui non decide niente.
  - *Prima di partire:* AFI, versione, misure (registri 18-20), frequenza e orologio pronto (0x34); poi `mx_open`, reset dei core (0x30), errori azzerati (0x08), 1 ms, accensione, carico. Gli indirizzi degli anelli si rileggono **prima** di accendere lo scambio.
  - *Carico:* pezzi da 8 KB al massimo, conto delle parole (0x0C) con un'attesa massima, 0x34 dopo ogni DMA, una lettura tutta a 1 si ricontrolla e poi vuol dire scheda persa. Si rileggono i core e i registri della macchina. Le tabelle dei lotti (zone 1-5) sono di sola scrittura: le coprono il conto e la corsa.
  - *Memoria:* una volta sola, in `prepare`, in tutte le 393.216 parole un valore che dipende da core e indirizzo; si rilegge e si azzera. Le registrazioni da sole lascerebbero quasi tutta la memoria a zero, e un filo dell'indirizzo rotto non si vedrebbe.
- **D. Programma delle 20 ore.** I sorgenti viaggiano in un archivio solo, con le cartelle vere e l'impronta (`on_machine.sh` mette ogni file in una cartella piatta, e così non si compilano).
  - `payload.sh prepare`: pagine grandi, kit AWS a c0671419, compilazione, AFI, driver XDMA per `0xF010`, controllo di `/dev/xdma*`, memoria, corsa breve. Ogni passo ha un tempo massimo, in tutto sotto i 45 minuti.
  - `payload.sh run`: ogni registrazione × ogni posto della FPGA vera × partenza da 65527 e 32759, almeno 24 giri. Poi **poche chiamate lunghe** di `replay_many`: prima la registrazione che consuma più posizioni, fino a oltre 16.777.216 righe, poi le altre. Ogni chiamata nuova rifà i 24 giri di prova, che un computer fermo 1 ms può far fallire: per questo non si fanno molte chiamate corte. Progresso (uno al minuto) e stop passano dalle funzioni della scheda. Si ferma da solo prima dei 1.200 minuti.
  - *Se un giro fallisce:* si salva tutto (registrazione, posto, giro, errore, registri 4, 0x08, 0x34), si spegne, si azzerano i core, si va avanti con le altre. **L'esito finale resta "fallito".** Una sola eccezione: se nel registro 4 c'è solo il bit 6 **e** il programma ha misurato una propria pausa oltre 1 ms, è un disturbo del computer: si conta, si scrive e si ripete, al massimo 3 volte.
  - A SIGTERM spegne lo scambio, chiude la scheda e scrive il riassunto con riletture e posizioni.
- **E. Sintesi per l'AFI.** `make_commands.py` prende i comandi scritti da `core-v4-shell/aws/fai_aws.py` e aggiunge un'opzione, `FNX_AFI=chiaro` o `cifrato`, con `FNX_BUCKET`. È già nella forma (testo vecchio, testo nuovo, quante volte) di `fai_aws.py`, quindi l'innesto è copiarla lì. Con l'opzione: ruolo IAM nel lancio, prova di scrittura sul deposito prima di pagare la build, controllo dei nomi, file salvato prima dello spegnimento.

## 3. Come si prova (numeri = prove di chiusura dell'incarico)
| Prova | Come | Guasti che si devono vedere |
| --- | --- | --- |
| 1, 2 | `test_recordings.py` in simulazione. La maggior parte dei programmi si simula con 64 parole per core (il circuito vero ne ha 32.768: il caricatore accetta una memoria più grande); `l-index` e la prova 3 usano 32.768. `sizes` e `moved.py` con la forma nuova, elenco dei bit persi con motivo | altra forma; una parola cambiata; un figlio rimasto sulla forma vecchia |
| 3 | `cl_bench`: il top `fnx_cl_f2` con i due orologi (base: `cl-v4-clock/bench/clock_cores.py`), `board.c` vero sopra un SDK finto, FPGA finte vere attorno. Solo dalle porte di AWS | scrittura persa; indirizzo sbagliato, anche dentro una tabella; filo dell'indirizzo della memoria rotto; lettura tutta a 1; indirizzo di un anello perso; errori 0x08; orologio perso a metà; AFI sbagliata; 0x34 mai letto dopo un DMA; driver assente |
| 4 | `on_machine.sh` com'è, S3 finto (quello di `f2-exchange-prep`), scheda finta | AFI che non si carica; driver che non si installa; corsa ferma; stop a metà con lo scambio ancora acceso; risultati troppo grandi; programma fermo 5 ms durante una prova (ripetuto e contato); un errore vero in mezzo (le altre registrazioni vanno avanti, l'esito resta fallito). In più il conto, in due modi, di quante ripetizioni stanno in 20 ore e se si passano 16.777.216 righe |
| 5 | da una cartella vuota, con i soli file che scarica `on_machine.sh`: user-data, impronte, compilazione; su GitHub una compilazione breve in Rocky 8 (**dopo** aver chiesto le macchine al coordinatore) | file cambiato |
| 6 | Vivado e AWS finti | cifratura diversa da quella scelta; deposito muto; tempi violati, anche con `FNX_FORZA=si`; passaggio lento sul circuito finito; rapporti interrotti; nomi nascosti; altra frequenza; (a2) che non riesce |
| 7 | `prova_design.py --taglia "4 3 32768 fff 512 bram 14 0"` | già nella prova |
| 8 | `../small-cl/RISULTATI-Q2.md`: che cosa vuol dire ogni esito, scritto prima; `cost.py` in due modi | due tetti: 68 € per le ore di FPGA (oggi al massimo 50,84 €), 20 € per la sintesi. Sopra, si ferma |

I 301 guasti di `circuit_faults.py` girano una volta sola, alla fine, sulle macchine di GitHub che il coordinatore assegna.

**Lo stop si prova sul circuito, non sul programma:** dopo SIGTERM la prova legge nel circuito simulato che lo scambio è spento e che nessuna scrittura parte più. Un programma che dice solo "spento" non passa.

## 4. Ordine
1. A e B, con le prove 1 e 2 senza i 301 guasti. 2. C con la prova 3. 3. E con 6 e 7: non dipende da C. 4. D con 4. 5. Prova 8 e conti. 6. Rocky 8 e 301 guasti su GitHub. 7. Quando `f2-exchange-prep` chiude: file nuovi, registrazioni rifatte (un comando), prove 1-7 di nuovo. 8. Prima dell'innesto, quando il coordinatore dice che le tre condizioni sono vere e il programma host è **chiuso**: prove da 1 a 7 sui file di quel giorno, con le code scelte (`FNX_CODA`, `FNX_CASSETTA`). 9. Innesto di E; poi di nuovo 3, 6 e 7 sui file veri e le prove dei comandi di chi li ha scritti (prova 9).

Ogni pezzo passa da gstack `review` e da un revisore esterno nuovo prima del successivo che lo usa.

## 5. Che cosa può andare storto
| Rischio | Che cosa facciamo |
| --- | --- |
| AWS rifiuta (a) | si prova (a2), già salvata; poi (b), con un altro sì |
| Il driver XDMA non conosce il nostro numero | prova finta qui; sulla macchina `prepare` si ferma in pochi minuti e la macchina si spegne: persi al massimo circa 2,50 € |
| Un programma riscritto passa ma non prova più il suo limite | per ogni programma si scrive il limite e il guasto che lo dimostra; se il guasto non si vede, il programma non è valido |
| L'innesto dei 324 core cambia le code | la forma sta in un file solo: si cambia, si registra di nuovo. Il caricatore rifiuta le registrazioni vecchie |
| `f2-exchange-prep` o `host-v4` cambiano | i file loro si usano dal loro posto o come copie con impronta: una differenza ferma la prova |

## 6. Che cosa resta fuori
- La memoria oltre le prime 64 parole la provano solo `l-index` e la prova di memoria di `prepare`, non un programma intero. Va nei limiti.
- Una FPGA sola: il traffico fra due schede vere non lo prova nessuno di questi pezzi.
- Niente server, depositi, ruoli o immagini. I comandi vanno al coordinatore.

## 7. Revisione
| Giro | Chi | Critici / alti / medi / bassi |
| --- | --- | --- |
| 1 | gstack `plan-eng-review` completa (`gstack/01-plan-eng-review.md`) | 0 / 3 / 6 / 3, corretti tutti |
| 1 | revisore esterno nuovo (`gstack/01b-revisore-esterno.md`) | 0 / 2 / 4 / 3, corretti tutti tranne uno: "il caso peggiore passa i 68 €" somma la sintesi a un tetto che è solo delle ore (`QUOTA-AWS.md`: 5,10 + 68 + 20 = 93 €) |
| 2 | revisore esterno nuovo (`gstack/02b-revisore-esterno.md`) | **pulito**: 0 / 0 / 1 / 3. Corretti tutti e quattro; li rilegge il revisore del primo pezzo di codice |
