# Passaggio del lavoro "errori silenziosi del traduttore" (25/12/2026)

> **Aggiornamento, 25/12/2026, 11:00 UTC: i 12 rilievi qui sotto sono corretti**, sul ramo `claude/project-thread-txxx7j`, insieme a quelli della ricerca a parte. Il foglio resta com'era quando il lavoro è cambiato di mano. A che punto è ogni cosa: `CONSEGNA.md`.

Per la sessione di Claude che riprende da qui e che vede solo il repository. Ramo **`claude/project-thread-onealv`**, codice del traduttore fermo al commit **`2f3b5b1d`**: il commit che aggiunge questo file aggiunge solo documenti, circuiti e
programmi di aiuto, non cambia `front/`. `claude/agenti` non ha ancora niente dei giri 11 e 12.

**In una riga:** il lavoro **non è finito**. La dodicesima lettura ha trovato 1 difetto critico e 7 alti, nessuno ancora corretto.

## Cosa ha verificato / cosa NON ha verificato

- Verificato: i difetti del giro 11, il circuito `chain_8003987` e i rilievi critici e alti delle letture 1-11 del giro 12 sono corretti; i circuiti sono in `lab/rtl-fpga/traduttore-radice/casi/known.tsv` (6.305).
- Verificato: ho rifatto i circuiti dei rilievi della dodicesima lettura segnati "rifatto" qui sotto, con lo stesso esito del revisore.
- NON verificato: le correzioni di prova dei revisori su tutti i casi noti. Le hanno provate solo sui circuiti dei loro rapporti.
- NON verificato: la quindicesima corsa, letta solo in parte.

## Prima di tutto

1. Leggere, in quest'ordine: `CLAUDE.md` del ramo, `CONSEGNA.md`, `PIANO.md`, `lab/rtl-fpga/traduttore-radice/LEGGIMI.md`, i rapporti `gstack/55`, `56`, `57`.
2. Installare: `bash lab/rtl-fpga/installa.sh` poi `source /home/claude/strumenti/ambiente.sh` (Verilator 5.054, non modificato). Per la skill: `git clone --depth 1 https://github.com/garrytan/gstack` (qui era il commit `225af30`; un clone nuovo può darne uno più recente, va bene), cartella `review/`.
3. Prova che tutto è a posto, da `front/`: `python3 -I by_hand.py` (11 circuiti, 0 differenze dal nostro valore) e `python3 -I known.py 7/160 4` (0 "not as expected"; lo stesso con `FRONT_PLAIN=all` davanti: in quella parte non c'è niente da riscrivere).

**Il compito, come l'ha scelto Mirco:** togliere gli errori silenziosi del traduttore. È finito quando il giro 12 è pulito, i difetti noti e il circuito sbagliato sono corretti con le prove, e `CONSEGNA.md` è aggiornato.
**Limiti:** scrivere solo in `lab/rtl-fpga/traduttore-radice/` e `docs/rtl-fpga/traduttore-radice/` (unica eccezione, se serve: il nome del ramo nel file della corsa, passo 4); non innestare niente in `converti.py`; Verilator non si modifica; i file di ChiBench dal numero 4.000 in poi (seme 20261223) restano chiusi fino all'esame;
nessuna spesa e nessuna cancellazione senza il sì di Mirco; ogni passo passa da gstack e da un revisore esterno nuovo; a Mirco si scrive in italiano semplice, sì o no per primo. Codice e commit in inglese.

## Cosa stavo facendo

Le tre letture della dodicesima erano appena finite. Ho salvato i rapporti, i circuiti (`casi/round12/pass12/reviewer_{a,b,c}/`) e le correzioni di prova (`casi/round12/pass12/proposed/*.diff`), e mi sono fermato lì.
Ho lasciato il codice com'era apposta, così la quindicesima corsa vale ancora per il codice del ramo.

## I rilievi aperti, nell'ordine in cui li correggerei

`A`, `B`, `C` sono i rapporti `gstack/55`, `56`, `57`.

| N. | Voto | Cosa | Circuito | Rifatto | Correzione |
| --- | --- | --- | --- | --- | --- |
| 1 | CRITICO | A-F1. Un `initial` scrive una variabile con `=` e poi con `<=`, e quella apre un latch o fa partire un processo: noi vediamo solo il secondo valore. Valore nostro sbagliato, nessun avviso | `reviewer_a/findings/in11.sv` | sì | di prova in `reviewer_a.diff`: ci si ferma. Ferma anche `in3` e `in8`, che oggi vanno bene. Meglio, se si riesce: tenere anche il valore di prima dei `<=` per la prima valutazione |
| 2 | ALTO | A-F8. `wire [7:0] w = 0; assign w = a & b;`: due guide, una costante. Verilator ne toglie una prima del passo che leggiamo | `md6.sv` | sì | da scrivere: contare le guide nell'albero `linkwith`, come fa `early.py` per le divisioni, e fermarsi |
| 3 | ALTO | A-F4. Un processo che parte da un segnale sempre 1: Verilator lo ha tolto prima del passo `active` | `ct3.sv`, `ct4.sv` | sì (`ct3`) | da scrivere, stessa strada del 2: cercare nell'albero `linkwith` i processi e i segnali spariti, e dare l'avviso |
| 4 | ALTO | A-F5. Primo istante: il segnale che fa partire il processo passa da un filo che Verilator tiene come variabile, e che la prima volta vale 0 | `cw1.sv`-`cw5.sv` | sì (`cw1`) | di prova in `reviewer_a.diff` (`beginnings()`) |
| 5 | ALTO | B-1. Due calcoli uguali: Verilator ne tiene uno e scrive `y = x`. L'avviso di `cxx.py` copre solo `x` | `reviewer_b/findings/f1/lockstep.sv` | sì | di prova in `reviewer_b.diff` (`Reader.reads`, togliere la condizione su `__V`) |
| 6 | ALTO | B-2 e A-F6. `always_equal` cresce col quadrato: una divisione con dietro una linea di ritardo di 2.000 passi, 238 s di giudizio | `reviewer_b/findings/f4/delay2000.sv` | 1.000 passi: 42 s | di prova in `reviewer_b.diff`: chiamare prima `tree.gone`. Non basta con molte divisioni sulla stessa riga (`dv_64_32.sv`): lì rifare a ogni giro solo i registri che leggono qualcosa di cambiato |
| 7 | ALTO | C-F1. Con `FRONT_PLAIN=all`, se il modello `-O0` non finisce mai, l'esito provvisorio `same` copre una differenza già vista | `reviewer_c/findings/s7.sv` (contro `s2.sv`) | sì | di prova in `reviewer_c.diff` (`without`) |
| 8 | ALTO | C-F2 e A-F7 (che gli dà MEDIO). L'avviso di `cxx.py` si lega al nome corto della variabile in tutto il circuito: un avviso su `v.y` scusa anche `u.y` | `reviewer_a/findings/nb1.sv`; dopo aver corretto il 4 `nb1` non distingue più, e serve `reviewer_c/findings/v3.sv`, giudicato con `reviewer_c/tools/apart.py -n "reads between two"` e `FRONT_PLAIN=1` (cambiare il percorso scritto dentro): deve dire `unwarned` | sì (`nb1`) | di prova in `reviewer_a.diff` e `reviewer_c.diff`: fra gli omonimi, quelli scritti sulla riga dell'avviso. **Va provata insieme alla 5**, che aggiunge altri nomi agli avvisi |
| 9 | MEDIO | A-F2 e C-F3. `self.steps` conta due cose in `execute.py`: una RAM azzerata da un `initial` si ferma da circa 80.000 posti, e il piano dice 131.072. Nato con l'ultima modifica, mia | `reviewer_a/findings/st1.sv` | sì | di prova in `reviewer_a.diff`: un contatore a parte |
| 10 | MEDIO | A-F3 e B-3. Fermata falsa: `integer i` del modulo usata da più `always`, o una `function` non `automatic` con un contatore, se nel circuito c'è anche un sommatore a catena | `pv15.sv`, `reviewer_b/findings/f3/chip.sv` | sì (`pv15`) | di prova, uguale nei due rapporti: togliere da `private()` la condizione "un solo processo" |
| 11 | MEDIO | C-F4. Due casi "written over" (`v04`, `w04`) escono senza avviso perché il processo muore prima | vedi `gstack/57` | no | di prova in `reviewer_c.diff` |
| 12 | BASSO | C-F5. `guarded.py` conta come errore anche "due risposte" con avviso | vedi `gstack/57` | no | solo descritta |

I tre `.diff` hanno in comune il contatore (9) e la riga di `about` (8): si applica una versione sola. Sono fatti con `diff -ru` sul codice di `2f3b5b1d`: dalla cartella sopra `front/`, `patch -p1 --dry-run < FILE` per vedere, poi senza `--dry-run`.

**Un consiglio sul metodo.** I rilievi 2 e 3 (e le divisioni dell'undicesima) hanno la stessa radice: Verilator toglie qualcosa **prima** del passo `active`, che è quello che leggiamo. Conviene un controllo solo che confronti l'albero `linkwith` con quello `active`
(processi, guide, segnali nelle liste) invece di una correzione per forma, e un generatore per tutta la famiglia. È la regola di `CLAUDE.md`: due giri sullo stesso tipo di problema, si cambia metodo.

## La corsa su GitHub

- **51745653411** (quindicesima, corta, commit `2f3b5b1d`, 41 parti): alle 08:29 UTC del 25/12 erano finite 6 parti. È l'unica ancora in giro. La quattordicesima (51730470859) è chiusa e letta.
- Per leggerla: `mkdir -p /tmp/cr/b3`, poi da `casi/round11/tools/`: `bash pull.sh 51745653411` (scarica i registri delle parti finite), `python3 tot.py 51745653411` (totali), `bash bad.sh 51745653411` (righe non uguali: sono migliaia, quasi tutte "two answers" giuste; in fondo i casi noti con un esito diverso dall'atteso, `instead of`). I percorsi `/tmp/cr/b3` sono scritti dentro.
- **Molte parti saranno "failure" ed è previsto.** È la prima volta che i casi noti si giudicano anche contro `-O0`: circuiti segnati `same` in `known.tsv` diventano `two answers` con un avviso giusto (12 nelle prime 4 parti). Quelle righe
  (`CASE ... | two answers instead of same`) vanno guardate e l'esito in `known.tsv` va riscritto. **Si riscrivono solo le righe `two answers instead of same`.** Le altre sono rilievi aperti: l'esito atteso resta com'è.
  **Da qui in poi gli esiti di `known.tsv` valgono con `FRONT_PLAIN=all`**, come li giudicano `corsa.txt` e `corsa_intera.txt`: dopo averli riscritti, `known.py` da solo (modo normale) darà degli "instead of" che non sono errori. `env.sh` accende `FRONT_PLAIN=all`.
- **Righe da non riscrivere, già viste:** `round12/pass10/reviewer_a/w04.sv` (rilievo 11) e `v14.sv` (rilievo 12), e quando usciranno `pos_800400009.sv` e `pos_800400014.sv` (rilievo 12, secondo `gstack/57`); `round12/pass9/reviewer_b/v_g3_comb.sv` è `unwarned` invece di `two answers`. È il rilievo 5: con `reviewer_b.diff` torna `two answers` (provato da chi ha riletto questo file). L'esito atteso non va cambiato.
- Ogni push che cambia `github/corsa.txt` o `github/parti.json` fa partire una corsa nuova e **cancella quella in corso sullo stesso ramo**. I semi usati non si riusano.

## I prossimi passi, in ordine

1. Leggere quello che la quindicesima corsa ha finito e correggere `known.tsv`.
2. Correggere i rilievi della tabella; ogni circuito dei revisori va in `known.tsv` con il suo esito, preso con `FRONT_PLAIN=all` e dopo la correzione (oggi quelli di `pass12/` **non** ci sono; quelli di `pass11/` sì).
3. Confronto di tutti i casi noti prima e dopo (`snap.sh` e `cmpo.py`, sotto). L'elenco "prima" si fa **prima di toccare il codice**, dopo il punto 1: `bash /tmp/snap.sh prima`. Nessuno deve passare da tradotto a fermato senza un motivo.
4. Aggiornare `CONSEGNA.md` e `PIANO.md`, riscrivere `github/corsa.txt` con semi nuovi (`casi/round12/tools/helpers/corsa.py` è quello che ha scritto l'ultima: cambiare il seme), controllo dei segreti sul diff, commit, push: parte la sedicesima corsa.
   **Permessi, come stanno:** Mirco ha detto il 24/12, nelle istruzioni del progetto, che le macchine gratuite di GitHub Actions si usano senza chiedere ogni volta, e che questo vale sopra `CLAUDE.md`. Il ramo `claude/project-thread-onealv` è quello assegnato alla sessione che ha lavorato
   qui, non un sì di Mirco scritto a parte: `CLAUDE.md` nomina solo `claude/agenti`. La sessione nuova lavora sul ramo che le viene assegnato, partendo da questo; se non ne ha uno, lo chiede.
   **Se il ramo ha un altro nome la corsa non parte**: va aggiunto alla riga `branches:` di `.github/workflows/traduttore-radice.yml`, che oggi nomina solo `claude/agenti` e `claude/project-thread-onealv`.
   Anche il permesso su GitHub Actions sta nelle istruzioni del progetto e non in un file del repository: controllare che ci sia nel progetto nuovo.
5. Tredicesima lettura: tre revisori **nuovi** che ricevono solo i file e la domanda. La pagina che ricevono è `casi/round12/tools/helpers/reviewers_page.md` (aggiornare numero della lettura, elenco delle letture passate, commit di base del diff `2f3b5b1d`, semi, e l'ultimo punto sugli esiti presi senza `-O0`). Uno segue la skill `review` completa con
   `--all-specialists`, uno è l'avversario esterno, uno segue `review/specialists/cross-cutting.md`. Ognuno ha la sua cartella con un clone senza remoto.
6. Si ripete finché tutti dicono `PULITO`. Allora: `github/corsa_intera.txt` copiato in `corsa.txt`, e la corsa intera deve essere a zero (regola sui "no witness" in `PIANO.md`, sezione 4).
7. **Come si chiude:** `CONSEGNA.md` e `PIANO.md` finali, merge normale in `claude/agenti` e push senza `--force` (regola 5 delle istruzioni del progetto, approvata da Mirco il 24/12, per i lavori finiti e revisionati: non sta in un file del repository, quindi va controllato che ci sia anche nelle istruzioni del progetto nuovo), breve messaggio a Mirco con giri, rilievi per voto ed esito dell'ultimo giro.
8. Dopo, non prima: esame ChiBench (una volta sola), chip interi, tempo su chip grandi, proposta di innesto a Mirco. Chiedere anche a gstack se e quando entrano due cose trovate provando il traduttore su OpenTitan Earl Grey intero
   (`docs/rtl-fpga/opentitan/PIANO.md` su `claude/agenti`): si ferma solo su `$value$plusargs` (23 volte), e gli servono più di 13 GiB di memoria.

## Programmi di aiuto (`casi/round12/tools/helpers/`)

Sono quelli che usavo da `/tmp`: vanno copiati lì (`cp *.py *.sh /tmp/` da quella cartella), perché si chiamano fra loro con quei percorsi. Poi `. /tmp/env.sh`, che crea le cartelle, accende `FRONT_PLAIN=all` e porta in `front/`: si lanciano da lì.
Se il repository non sta in `/home/claude/fenvix`: `export FENVIX=CARTELLA` prima di `env.sh`.

| File | Cosa fa |
| --- | --- |
| `env.sh` | ambiente e variabile `R` (cartella `traduttore-radice`) |
| `jd.py FILE...` | giudica dei file, 3 insieme, anche contro `-O0`; `N=600` davanti per vedere più testo |
| `gn.py GENERATORE SEME...` | riscrive in `/tmp/n/d` un circuito a caso dal suo seme |
| `red.py FILE TOP ESITO USCITA` | riduce un circuito finché il giudice dice ancora quell'esito (`KEEP="testo"` per tenere un pezzo) |
| `pass.py FILE TOP` | dice quale passo di Verilator, spento, toglie la differenza con il modello di un cliente |
| `snap.sh NOME`, `cmpo.py A B` | traduce tutti i casi noti (circa 20 minuti) in `/tmp/o2_NOME.txt` con una copia di `front/` (usa `outs2.py`), poi `python3 /tmp/cmpo.py /tmp/o2_A.txt /tmp/o2_B.txt` confronta. Alla fine il file deve avere una riga per ogni caso noto (6.305 quando è stato scritto questo foglio); se cambia solo il nome del registro in un messaggio di fermata non è una differenza; se resta vuoto, guardare `/tmp/o2_NOME.err`. Una copia di `front/` messa altrove ha bisogno di `n5-clock` e `fase1` due cartelle sopra: `snap.sh` fa i collegamenti |
| `add11.py ELENCO USCITA` | giudica righe nel formato di `known.tsv` e ci scrive l'esito |
| `un.py`, `kl.py`, `ed.py`, `corsa.py`, `doc_piano.py` | quali nomi non hanno avviso; rigiudica righe di `known.tsv` (`write` riscrive l'esito: **mai** per le righe "written over" e "no witness", che si giudicano con `known.py`, anche lì senza `write`); sostituzioni esatte; riscrive `corsa.txt` (**prima** cambiare lì semi, elenco e seconda riga); rimette i numeri di righe in `PIANO.md` |

## Trappole che non sono scritte altrove

- `FRONT_PLAIN` non messo confronta con il Verilator di un cliente; `FRONT_PLAIN=all` aggiunge `-O0`. Un circuito può essere `same` in un modo e `two answers` nell'altro: dire sempre quale.
- "no witness" conta come errore finché il conto a mano non è in `front/by_hand.py`. Il generatore `xa` ne fa circa uno ogni mille circuiti: si scrive la formula dal testo del Verilog, senza guardare il traduttore. Attenzione alle larghezze: `35'(~32'(x))` lavora su 35 bit.
- In `Netlist` alcuni attributi si mettono durante la traduzione: un metodo con lo stesso nome si rompe solo su certi circuiti (è successo con `alike`; l'ha trovato il confronto su tutti i casi noti, non le prove corte).
- Un avviso falso non sbaglia nessun valore, ma può scusare un errore vero: prima di allargare un avviso, provarlo anche su un circuito dove non deve uscire.
- `Runner.after` è un dizionario `{variabile letta: {variabile già scritta: quando}}`, non più un insieme.
- Gli errori di Verilator sono di quattro tipi e si trovano in posti diversi: passo `dfg` (sparisce con `-fno-dfg`), `life-post`, tipi del C++ (`cxx.py`), cose tolte prima di `active` (`early.py`, e i rilievi 2 e 3).
- Per i tempi: 3 o 4 giudizi insieme riempiono una macchina da 4 processori, e un circuito lento da solo può sembrare "slow" se la macchina è carica.
- Le prove con le asserzioni stampano moltissimo: filtrare sempre l'uscita. L'albero di Verilator di un circuito con migliaia di processi occupa GB di disco.
- I semi già usati, quando è stato scritto questo foglio (dopo: `github/corsa.txt` e `github/corsa_intera.txt`): fino a 286.200.000 circa per le prove e le corse, da 300.000.000 a 310.000.000 riservati alla corsa intera, 500-599 e 700-799 milioni dai revisori delle letture 11 e 12. Per la tredicesima vanno bene da 600.000.000 a 699.999.999.
