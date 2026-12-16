# gstack review (full, --all-specialists): `isa.py`, modello Python di riferimento e prove

- Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`, 16/12/2026 (sessione
  `409-1797388709-74f5581b`). Diff `c5b1271..9bb70d8` (1.191 righe: 576 di codice, 615 di prove).
- `REVIEW_MODE: multi-agent`. `Dispatching 10 specialists: security, data-migration, api-contract, design,
  performance, state-machines, testing, maintainability, simplification, cross-cutting` (cross-cutting dopo gli
  altri, perché il diff supera 200 righe), più l'audit dei casi limite (agente, "defensive-security and chaos
  engineer"). Codex non installato: nessuna voce esterna della skill; il revisore esterno di CLAUDE.md è sotto.
- Gate scan: `GATE_SUMMARY: listed=3 eligible=3 inspected=3 unread=0 tagged={RH-13:3}`: i tre file di prova sono
  nuovi (nessuna prova tolta o allentata). Banned terms: nessuna lista nel repo. Learnings: nessuno.
- Approvazioni dentro la skill: ogni AUTO-FIX e ASK qui sotto è *deciso da Claude, da rivedere* (CLAUDE.md; Mirco non
  vuole domande tecniche); nessuno rientra nei casi 1-5.

PR type: application

## Rilievi e cosa ne ho fatto (giro 1)

Pre-Landing Review: 0 CRITICAL (nessun risultato sbagliato in silenzio trovato da nessuno), 20 INFORMATIONAL.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | api-contract + state-machines + audit (3 conferme) | un core del toro non elencato in `core` passava i controlli e faceva `KeyError` durante la corsa | corretto: ogni riferimento a un core non elencato è `ErroreModello` al caricamento; ISA.md §8 lo scrive; prove |
| 2 | audit | dopo un errore a fine Vcycle lo stato resta a metà e si poteva rieseguire | corretto: la macchina si ferma per sempre (`rotta`), l'errore dice il Vcycle; prova |
| 3 | audit | `da_file` accettava programmi sovrapposti, buchi e parole in più; `scrivi_file` non atomico e cambiava `doc` | corretto: programmi contigui nell'ordine dei core e nessuna parola in più (ISA.md §8); scrittura su file temporanei e rinomina; `doc` copiato; prove |
| 4 | audit | numeri non controllati nel tipo (float, bool), `w` = 0 | corretto: `intero()` per ogni numero del documento, `w` ≥ 1; prove |
| 5 | audit + cross-cutting | valore iniziale ripetuto, caselle fuori intervallo, F > 8, due valori dell'host sullo stesso registro | corretto: tutti errori; posti dell'host unici e mai un padrone (ISA.md §6); prove |
| 6 | audit | un ingresso non riscritto teneva il valore di prima | corretto: ogni ciclo l'host scrive tutti gli ingressi, altrimenti errore (ISA.md §6); prova |
| 7 | audit + maintainability | riga di `isa.csv` malformata dava `ValueError`; lista dei registri copiata nel modello | corretto: `ErroreISA`; il modello usa `ISA.REGISTRI`; prove |
| 8 | audit | "Verificato" di ISA.md non aggiornato | corretto, con le prove e la velocità MISURATA |
| 9 | cross-cutting | chiave mancante nel documento → `KeyError` | corretto: ogni errore di forma del documento è `ErroreModello`; prove |
| 10 | testing | nessuna prova per l'invio al ciclo di emissione, per C = 0 da ingressi e scambi, per diversi controlli del caricamento | corretto: prove nuove e i guasti corrispondenti in `test_guasti.py` (da 31 a 48, tutti presi) |
| 11 | performance | il testo dell'errore si costruiva a ogni istruzione | corretto: costruito una volta al caricamento |
| 12 | performance | `LUT` bit per bit | corretto: somma dei mintermini a parole (stessa formula del contratto; prova e guasto) |
| 13 | maintainability | controllo `f ≥ 32` irraggiungibile; `Macchina.k` mai letto | corretto: tolto; `k` va nei messaggi e in `stato['vcycle']` |
| 14 | simplification (advisory) | 11 rami dell'ALU in un dizionario | **non fatto**, *deciso da Claude, da rivedere*: i rami espliciti sono il riferimento leggibile e `test_guasti.py` li cambia uno per uno |
| 15 | audit (INVESTIGATE) | il modello Python non regge le macchine grandi | atteso: è il modello C++ (PROGETTO-fase2 T4); misura in ISA.md |
| — | security, data-migration, design | NO FINDINGS | — |

Dopo le correzioni (MISURATO): `test_isa.py` 6 prove, `test_modello.py` 19 prove, `test_guasti.py` 48 guasti tutti presi.

Gate edits: 3 listed, 3 read, 0 findings (file di prova nuovi, nessun gate allentato).

## Rilievi e cosa ne ho fatto (giro 2, solo le correzioni 9bb70d8..e4374b2)

Audit dei casi limite sulle sole correzioni del giro 1 (agente indipendente). 0 CRITICAL, 10 rilievi:

| # | Rilievo | Azione |
|---|---|---|
| 1 | `scrivi_file` scriveva anche le istruzioni di un core non elencato, che poi il caricamento perdeva | corretto: `scrivi_file` prima controlla tutto con `Programma`; prova |
| 2 | un JSON vecchio con un binario nuovo (o il contrario) passava se le lunghezze tornavano | corretto: `bin_sha256` nel JSON, controllato al caricamento (ISA.md §8); prova e guasto |
| 3 | un'eccezione diversa da `ErroreModello` (anche un'interruzione) lasciava la macchina riusabile a metà | corretto: ogni eccezione ferma la macchina; prova e guasto |
| 4 | coordinate dei posti bool o float accettate | corretto: `intero()` anche qui; prova e guasto |
| 5 | `inizio`/`lunghezza` booleani accettati | corretto; prova e guasto |
| 6 | chiavi JSON ripetute: vinceva l'ultima in silenzio | corretto: errore; prova e guasto |
| 7 | `da_file` dava errori grezzi di Python (file mancante, JSON rotto) | corretto: `ErroreModello`; prova e guasto |
| 8 | parole sbagliate e file `.tmp` lasciati da una scrittura fallita | coperto dal punto 1: il controllo viene prima di ogni scrittura; la prova verifica la cartella vuota |
| 9 | un nome di ingresso sbagliato fermava per sempre la macchina | corretto: tutti i valori si controllano prima di scrivere; l'errore non cambia lo stato e non ferma; prova |
| 10 | codice negativo in `isa.csv` accettato | corretto: `0 ≤ codice`; prova in `test_isa.py` |

Dopo le correzioni (MISURATO): `test_isa.py` 6 prove, `test_modello.py` 22 prove, `test_guasti.py` 55 guasti tutti presi.

## Giro 3: review completa (10 specialisti + audit dei casi limite) e revisore esterno, su c5b1271..33778a0

Pre-Landing Review: 0 CRITICAL. Revisore esterno di CLAUDE.md (istanza nuova, solo file e domanda): **PULITO**,
0 CRITICI, 0 ALTI, 2 MEDI, 2 BASSI.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | esterno MEDIO + testing | ISA.md diceva "ogni regola stretta" provata: tetto di W, registro di `init`, parole per voce, core con FPGA ≥ F, C = 0 per 7 istruzioni, bordi della finestra di LST, invii in due FPGA nello stesso ciclo non avevano una prova che li prendesse | prove nuove per tutti; 9 guasti nuovi, tutti presi (i 12 guasti nuovi del giro sono questi 9 più quelli delle righe 2, 5 e 9); la frase di ISA.md ora dice "le regole che hanno un guasto" |
| 2 | esterno MEDIO | valore di XSEND provato solo con numeri piccoli (un taglio a 8 bit passava) | prova con 0xABCD e guasto "XSEND a 8 bit" |
| 3 | esterno BASSO | "64 bit scelta nostra": anche Manticore usa istruzioni da 64 bit | ISA.md corretto (RIPORTATO) |
| 4 | esterno BASSO + maintainability + testing | `test_guasti.py` diceva di mettere guasti anche in `isa.py` | testo corretto: `isa.py` ha le sue prove in `test_isa.py` |
| 5 | data-migration + audit | `isa` = `true` o `1.0` accettato | errore; prova e guasto |
| 6 | api-contract + data-migration | il formato §8 è cambiato restando versione 1 | *deciso da Claude, da rivedere*: la versione 1 resta aperta finché nessun altro la usa (nessun file `.fnxp` fuori dalle prove); dal primo utilizzatore ogni cambio la alza (ISA.md, in cima) |
| 7 | audit | JSON annidato molto in profondità → `RecursionError` | `ErroreModello`; prova e guasto aggiornato |
| 8 | audit | `decodifica` con una parola non intera → `TypeError` | `ErroreISA`; prova in `test_isa.py` |
| 9 | audit | la tabella delle funzioni restava legata al documento | copiata al caricamento; prova e guasto |
| 10 | audit | `scrivi_ingressi` con una lista, nomi di ingresso non testo → errori grezzi | `ErroreModello`; prove |
| 11 | performance | LLD dopo molti LST allo stesso indirizzo: costo quadratico | si tiene solo l'ultimo LST per indirizzo: un core emette un'istruzione per ciclo e le finestre hanno la stessa lunghezza, quindi un ciclo nella finestra di un LST di prima è anche nella finestra dell'ultimo; i guasti sui due bordi sono presi |
| 12 | simplification + maintainability | `ciclo_ora` inutile; `Istruzione.latenza`/`sintassi` mai letti; `importlib` non usato | tolti |
| 13 | security (nota, non rilievo) | `vcpl` senza tetto: un valore enorme fa girare a lungo | **non fatto**, *deciso da Claude, da rivedere*: i file li scrive il nostro compilatore e il modello gira in locale, non c'è un confine di fiducia; si mette un tetto se il modello leggerà file di altri |
| 14 | cross-cutting | manca la sezione del revisore esterno e la riga del registro | questa sezione; riga 49 del registro |
| — | design, state-machines | NO FINDINGS | — |

Dopo le correzioni (MISURATO): `test_isa.py` 7 prove, `test_modello.py` 27 prove, `test_guasti.py` 67 guasti tutti presi.
Le correzioni vanno a un revisore nuovo (giro 4).

## Giro 4: passata gstack sulle correzioni (33778a0..4fb26d5) e revisore esterno nuovo

- Passata fix-range (testing, maintainability, api-contract, audit dei casi limite): NO FINDINGS. Il cambio di
  `mem_volo` (solo l'ultimo LST) confrontato con la versione di prima (33778a0) su 100.000 programmi casuali (LST e
  LLD su 2 indirizzi, NOP 1-4, L 1-5): 0 differenze, il controllo "LST in volo" scatta in 22.304 programmi (22%)
  (MISURATO, programma salvato: `test/confronta_lst_in_volo.py`, 16 s).
- Revisore esterno nuovo: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO (il conteggio "12 guasti" alla riga 1 del
  giro 3 era il totale del giro): corretto.
- Revisore esterno nuovo sul testo di questo giro e sulla riga 49 del registro: **PULITO**, 2 MEDI (orari della
  riga 49 non misurati; i 100.000 programmi non si vedevano nel programma rimasto in `/tmp`): corretti con gli orari
  della timeline di gstack e dei commit, e con il confronto rifatto e salvato.
- Riepilogo dei giri del revisore esterno: giro 3 PULITO (2 medi, 2 bassi, corretti); giro 4 PULITO (1 basso,
  corretto); giro 5, sul solo testo, PULITO (2 medi, corretti). Review gstack: 4 passate (completa, fix-range, completa, fix-range).
- Giro 6 del revisore esterno, nuovo, su `c576f66` (testo dei giri 4 e 5 e riga 49 del registro): **PULITO**, 0 rilievi.
  Review del modello chiusa.
