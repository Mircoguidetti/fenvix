# Revisore esterno del piano `small-cl/PIANO.md` (25/12/2026)

Domanda: chi esegue il piano ottiene tutto quello che chiede l'incarico, senza buttare soldi su AWS e senza prove che passano e non provano niente?

**Risposta: non ancora.** Due errori alti, tutti e due nella strada che porta dalla sintesi all'AFI. Si correggono nel piano, a 0 €.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** letti il piano, l'incarico, i comandi della sintesi, quelli di `f2-exchange-prep`, il caricatore `carica4.py`, `aws.c` del programma host (cf7e81b5) e gli script del kit AWS. Eseguiti solo piccoli controlli qui: una condizione copiata da `make_afi.sh`, una ricerca di testo, i conti dei costi.
- **NON fatto:** nessuna chiamata ad AWS, nessuno script delle cartelle `aws/` lanciato, nessuna simulazione rifatta. Non ho controllato di nuovo le pagine di AMD e di AWS citate dal piano.

## ALTO 1. Nella strada (a) il freno sui tempi violati è sempre spento
- **Piano:** r. 15, l'AFI si chiede con `FNX_FORZA=si`; r. 20, la copia di `make_afi.sh` aggiunge solo il rifiuto di `constraints=unproved`.
- **Prova:** `f2-exchange-prep/aws/make_afi.sh` r. 37-41 ha un solo permesso per due cose diverse, "in chiaro" e "tempi violati". Ho eseguito quelle righe con `timing=violated encrypted=no FNX_FORZA=si`: scrive `ATTENZIONE: forzata con tempi=violated, cifrata=no` e va avanti.
- **Danno:** in (a) il file è sempre in chiaro, quindi la forzatura c'è sempre. Un circuito che non tiene i tempi diventa un'AFI e fa partire le 20 ore (circa 45 €), con risultati che non dicono niente.
- **Correzione:** nella copia due permessi separati. Quello per il file in chiaro non deve mai far passare `timing` diverso da `met`. Guasto da aggiungere alla prova 6: tempi violati **con** la forzatura attiva, rifiutato.

## ALTO 2. La riga scelta come prova dei vincoli esce prima che il circuito sia finito
- **Piano:** r. 20, "La prova è la riga `FNXK CROSSING ok` nel log".
- **Prova:** `core-v4-shell/aws/kit_clock.py` mette quel controllo in due punti soli: dopo la sintesi e prima del piazzamento. Dice che i limiti ci sono, non che sono rispettati. `cl-v4-clock/aws/try_constraints.py` r. 66-67 lo conferma: con `Slack (VIOLATED) : -3.217ns` sullo scarto fra i bit dei puntatori (skew), la riga `CROSSING OK` esce lo stesso, ed è giusto così in quel momento.
- Il controllo sul circuito finito è un altro: `fnxk_late` (`check_crossings.tcl` r. 82-95), chiamato solo da `rapporti.tcl` (`passaggio=ok|lento`). Il piano non lo nomina. I tempi del kit non lo sostituiscono: `check_timing_path` di `build_all.tcl` r. 37-57 guarda solo setup e hold, e negli script del kit la parola "skew" non c'è. `check_crossings.tcl` r. 7-8 dice che nessun altro rapporto lo mostra.
- **Danno:** un circuito con `passaggio=lento` avrebbe `timing=met` e vincoli "provati", e diventerebbe un'AFI. `rapporti.tcl` (commento prima di `proc passaggio`) dice che un circuito così "non si può usare".
- **Correzione:** `constraints=proved` solo se sul file `post_route` `fnxk_check` è vuoto **e** `fnxk_late` è vuoto. Il file si salva subito dopo la build, come adesso, ma il suo `.info` si scrive (o si aggiorna) dopo questo controllo. Guasto nuovo: vincoli presenti ma skew violato, AFI rifiutata.

## MEDIO 1. Il testo cercato non è quello che Vivado stampa
- **Prova:** il piano cerca `FNXK CROSSING ok`; `check_crossings.tcl` r. 103 stampa `FNXK CROSSING OK (fase): …`. Sulle due righe vere `grep -c 'FNXK CROSSING ok'` dà 0, con `OK` dà 2.
- **Danno:** con il Vivado vero ogni sintesi pagata uscirebbe `constraints=unproved` e verrebbe rifiutata anche con la forzatura. Un Vivado finto scritto con il testo del piano farebbe passare la prova 6.
- La stessa riga esce anche per un circuito senza i due clock (`no crossing, one clock`): va controllata anche la frequenza.
- **Correzione:** testo giusto, frequenza di 210 MHz compresa, e nella prova 6 la riga prodotta dal vero `check_crossings.tcl`, non scritta a mano.

## MEDIO 2. La strada (a2) non arriva a un file che `make_afi.sh` accetta
- **Piano:** r. 16, Vivado scrive una copia cifrata e "si salva anche quella".
- **Prova:** `save_dcp.sh save` salva solo `<tag>.Developer_CL.tar`, e controlla che il file dentro abbia l'impronta del manifesto. Il kit fa quel pacchetto dal file in chiaro (`aws_build_dcp_from_cl.py` r. 123-166). Per la copia cifrata servono un manifesto e un pacchetto nuovi, che il piano non prevede.
- In più `encrypted=` si calcola dai **sorgenti** (`src_post_encryption`), non dal file: per (a2) direbbe `no`, cioè il falso, e la prova "cifratura diversa da quella scelta" non la distinguerebbe da (a).
- **Danno:** se AWS rifiuta (a), la copia salvata non si può usare così com'è e si torna a pagare la sesta sintesi (9-20 €).
- **Correzione:** scrivere nel piano pacchetto, manifesto e impronta per (a2), con un nome suo e un campo `strada=chiaro|file_cifrato|sorgenti_cifrati`. Provarlo con il vero script del kit e il Vivado finto.

## MEDIO 3. Il caso peggiore supera già il tetto di 68 €
- `QUOTA-AWS.md` r. 21: il tetto di 68 € vale per la sintesi **più** le ore.
- **Prova, dai prezzi di `costo.py` e `cost.py`:** sintesi al tetto 17,40 € + corsa al tetto 50,84 € = **68,24 €**. Con i 45 minuti di (a2), 0,70 € in più: **68,95 €**. La prova 8 del piano "si ferma sopra 68", quindi si fermerebbe sui numeri di oggi.
- Anche i minuti non bastano, se ogni passo usa il suo massimo: 5 + 30 + 2 + 960 + 60 = 1.057; con due salvataggi da 15 e i 45 di (a2) sono 1.132, e la macchina si spegne a 1.100.
- **Correzione:** abbassare i tempi massimi per questa forma piccola (la build ha 960 minuti, pensati per circuiti molto più grandi), oppure chiedere un tetto nuovo. (a2) parte solo se resta tempo prima dello spegnimento.

## MEDIO 4. La rilettura del caricatore non prova la memoria
- **Piano:** r. 69, la memoria oltre le prime 64 parole la provano "`l-index` e la rilettura del caricatore".
- **Prova:** `core-v4/modello/carica4.py` r. 311 scrive **zero** in tutta la memoria. `limite_indice` (`prove4.py` r. 634-644) usa un core solo e nove indirizzi. Le altre registrazioni si fermano a 64 parole.
- **Controesempio:** negli altri 11 core, una memoria che ignora il bit 14 dell'indirizzo rilegge zero dappertutto e passa. Sono 22 delle 24 URAM dei dati (le altre 12 delle 36 tengono i programmi).
- **Correzione:** in `prepare`, una volta, scrivere in ogni parola di ogni core un valore che dipende da core e indirizzo, rileggere tutto, poi rimettere a zero. Sono 393.216 parole. Guasto: un bit dell'indirizzo ignorato, visto.

## BASSO
1. **Il comando da rilanciare porta all'originale.** `common.sh` (`RAW`) e `make_afi.sh` r. 71 stampano l'indirizzo di `f2-exchange-prep`. Una copia che li usa così direbbe a Mirco di rilanciare il `make_afi.sh` senza il controllo sui vincoli. Va cambiato nella copia, con una prova sul testo stampato.
2. **Manca un pezzo della prova 4.** L'incarico (r. 52) vuole in due modi quante ripetizioni stanno in 20 ore e se si superano 16.777.216 righe. Nella tabella del piano "due modi" c'è solo per il costo.
3. **"Persi meno di 2 €" non è il massimo.** Se il driver blocca `prepare` fino al suo limite: 45 + 10 di salvataggio + 10 di spegnimento = 65 minuti, 2,46 €.

## Che cosa regge
- Ordine delle strade sulla cifratura, `0xF010` (`cl_id_defines.vh` del kit), pezzi da 8 KB, lettura di 0x34 dopo ogni DMA.
- Lo script del kit accetta quel numero: `install_xdma_driver.sh -d 0xf010` lo aggiunge alla tabella del driver.
- I registri 18-20 dicono core, stadi, code e tabelle: bastano a rifiutare una registrazione di un'altra forma.
- Lo stop provato sul circuito, i programmi riscritti validi solo se il loro guasto si vede, l'innesto solo dopo il coordinatore.

Critici 0, alti 2, medi 4, bassi 3.

**non pulito**
