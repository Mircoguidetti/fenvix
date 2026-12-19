# Revisore esterno del passo 2 (PIANO-v4, Piano B UVM anticipato)

Ogni giro: un'istanza nuova di Claude con solo i file e la domanda. Rapporti delle skill gstack nella stessa cartella.

## Giro 1 (19/12/2026, commit 2dbad82)

Domanda 1 (piano): **PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO). Rifatti `margine.py` e `margine.awk` (uguali), la
prova slang con `pyslang==9.1.0` (uguale), i conteggi 29/26/3 dai log, `gruppi.py`; lette UG900, licenze AMD, forum
Altair; rete verso AMD: 403.
- M1 U5c "con il Verilator del momento" non può dare un dato nuovo (`installa.sh` fissa la 5.054 con l'hash) e "con il
  guscio" contraddice "così come sono". Corretto: parte 1 con l'ultimo tag in una cartella a parte, parte 2 (guscio)
  nella 5b.
- B1 rimando alla sezione 9 voce 8 che non parlava della riga di vendita. Corretto (voce 8 ora la nomina).
- B2 C1 è "UVM o simulatore a pagamento". Corretto (81 con UVM, 21 con simulatore nominato).
- Nota: UG973 dà il limite di xsim in BASIC (50 K istanze). Usato.

Domanda 2 (mercato, correzioni del giro 10): **PULITO** (0/0/0/1).
- B1 frasi del 18/12 su "Piano B" al presente e "riga 498". Corrette.

gstack (stesso giro, `01-plan-eng-review.md`, `02-plan-ceo-review.md`): **NON PULITO**, 1 ALTO in tutte e due: il chip
della UART di OpenTitan ha il reset asincrono attivo basso (14 `negedge rst_ni`, ricontato), che FNX-IR v0 ferma: U5c
con il guscio, P2 e P3 sulla UART dipendono da N5. Corretto: U5c parte 2 dopo N5, P3 prima su un banco di U5.

## Giro 2 (19/12/2026, commit 1b6e92e)

Revisore esterno: **NON PULITO** (0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO). Rifatti `margine.py` e `.awk` (uguali), la prova
slang, la prova di P1 su due librerie, i conteggi di C1; lette UG973, UG900, licenze AMD, guida AWS F2, Altair.
- A1 ALTO: il banco della UART legge 4 segnali interni (`dut.uart_core.*`, `tb.sv` r. 84-87; ricontrollato): con un
  guscio fatto solo di porte l'elaborazione si ferma in ogni simulatore. Difesa cercata: U3 copre solo `uvm_hdl_*`, U4
  solo `bind`; nessuna voce lo copre. Corretto: G5 (4-8 h, nella 5b) e dipendenza di U5c parte 2 da G5.
- M1 U5c parte 1 rimetteva Verilator 5.054 per `ambiente.sh`. Corretto: opzione `VERILATOR_BIN` in `prova1.sh` ed
  `esegui.sh`, versione in `log/versione.txt` (provato con un `verilator` finto).
- B1 ore di f2 per P3 sull'host assenti da §7 e §9. Corretto.

gstack (`03-plan-eng-review-giro2.md`, `04-plan-ceo-review-giro2.md`): **PULITO** 0/0/3/3 e 0/0/3/2. Corretti: convertitore
fermato per memoria sulla UART (misurato dalla revisione; ora dipendenza scritta, da chiedere a Mirco); stesso M1;
fermate del reset di FNX-IR v2 §5 nel guscio della UART (U5c parte 2 ora 4-8 h); §1 senza le aggiunte del 19/12;
ore di f2 per P3; prova di P1 su due librerie.

## Giro 3 (19/12/2026, commit 8aa7aca)

Revisore esterno: **PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO). Rifatti margine (uguale), la prova `obj_12b` con
Verilator vero (3 errori), slang, i conteggi di C1; lette UG973, UG900, licenze AMD, guida AWS F2, Altair.
- M1 G5: `rx_enable` e `rx_sync` sono fili, che la ricerca dei nomi non conosce. Corretto: sonda `out` nel convertitore,
  da stimare con la sua correzione.
- B1 `esegui.sh` senza `LOG` sovrascrive i riassunti di 5.054. Corretto: istruzioni con `LOG`.
- B2 il totale della 5b non diceva le ore del rimedio. Corretto.

gstack (`05-plan-eng-review-giro3.md`, `06-plan-ceo-review-giro3.md`, `07-review-giro3.md`): **NON PULITO**, 1 ALTO in
tutte e tre: `VERILATOR_BIN` è già letta da Verilator come nome del suo programma (`bin/verilator` r. 219, ricontrollato
sul 5.054 installato), quindi l'opzione falliva con il Verilator vero. Corretto: `FNX_VERILATOR_DIR`, resa assoluta prima
del `cd`, uscita 2 se la cartella non c'è; `rm -rf obj_ex` prima della compilazione di Antmicro. Provato il 19/12 con un
`verilator` finto (usato da tutte e 5 le compilazioni) e con il Verilator vero passato per una cartella relativa: stessi
esiti 29/26/3 e UVM_ERROR 0. Bassi corretti: sonda di G5, convertitore sui chip di U5, totale della 5b.

## Giro 4 (19/12/2026, commit f40c67a)

Revisore esterno: **PULITO** (0/0/0/4). Rifatti gli script con un `verilator` finto e con il vero per cartella relativa
(29/26/3/33, UVM_ERROR 0, uscita 2 se la cartella manca), margine, costi, slang, P1, conteggi di C1; letta UG973 e la
guida AWS. Bassi corretti: chiavi AWS anche alla 5b; dipendenze di G5 (sonda) e di P2/P3 (un banco di U5) in §3; N2
non contato nel totale della 5b (ora detto); U3 e C6 rimandano a N1.

gstack (`08-plan-eng-review-giro4.md`, `09-plan-ceo-review-giro4.md`, `10-review-giro4.md`): **PULITO** 0/0/2/3,
0/0/2/3, 0/0/1/2. Corretti: la sonda di G5 cambia il contratto (`controlla_porte` la ferma: ora scritto, con versione
nuova e padrone); `esegui.sh` ripiegava in silenzio se la cartella non conteneva `verilator` (ora esce con 2; provato
con il prefisso `inst` senza `bin`), `--version 2>&1`, `cd "$W" || exit 2` (provato), commenti con `$LOG`; riga di G5
in §3.

## Giro 5 (19/12/2026, commit 000847e)

Revisore esterno: **PULITO** (0/0/0/2). Rifatti gli script con Verilator vero e finto, cartelle relative, uscite 2
(29/26/3/33, UVM_ERROR 0), margine, costi, calendario, slang, P1 su tre librerie, conteggi di C1; lette UG973, licenze
AMD, guida AWS, Altair.
- B1 `esegui.sh` con la cartella di lavoro relativa dava riassunti sbagliati con uscita 0. Corretto: `W` resa assoluta
  subito, uscita 2 se non c'è (provato: relativa dà 29/26/3; inesistente esce con 2).
- B2 P1: `nm` vede le funzioni usate, non `verilated.h` incluso. Corretto il testo (regola sui simboli, libreria di
  prova che chiama `Verilated::time()`).

gstack (`11-plan-eng-review-giro5.md`, `12-plan-ceo-review-giro5.md`, `13-review-giro5.md`): **PULITO** 0/0/0/3,
0/0/0/3, 0/0/0/2. Corretti: frase "esce con 2 dopo `ambiente.sh`" (i controlli sono prima); `W` relativa (stesso B1);
§9 voce 10 ora nomina anche il contratto FNX-IR, `controlla_porte` e il generatore del guscio per la sonda.

## Giro 6, rilettura (19/12/2026, commit 76496e8)

Revisore esterno: **PULITO** (0/0/0/2). Rifatti `esegui.sh` con tutte le cartelle relative (Verilator vero: 29/26/3,
UVM_ERROR 0; finto: 6 chiamate), le uscite 2, P1 su quattro librerie, la "riga 498" del 18/12 (commit 95f13e0).
- B1 senza argomento usciva con 1, con argomento vuoto lavorava nella cartella corrente. Corretto.
- B2 RISULTATI-UVM.md citava al presente il testo del 18/12. Corretto.

gstack (`14-plan-eng-review-giro6.md`, `15-review-giro6.md`): **PULITO** 0/0/0/1 e 0/0/0/3, tutti sugli stessi casi
limite di `esegui.sh` (CDPATH, argomento vuoto, spazi nel percorso, `cd` senza controllo). Corretto: `unset CDPATH`,
argomento obbligatorio, `cd --`, uscita 2 con spazi, `cd "$W" || exit 2`, `rm -f obj_*.log` prima delle corse.
Provati il 19/12: senza argomento, argomento vuoto, CDPATH esportata e spazi escono con 2 senza cancellare nulla; l'uso
normale con cartella relativa dà ancora 29/26/3 e UVM_ERROR 0.

## Giro 7, rilettura (19/12/2026, commit 8dbd55c)

Revisore esterno: **PULITO** (0/0/0/3). Rifatti gli script con cartelle relative e casi limite.
- B1 `LOG` che non si può usare (un file al posto della cartella): lo script andava avanti. Corretto: uscita 2.
- B2 `FNX_VERILATOR_DIR` con dentro una cartella chiamata `verilator`: passava il controllo. Corretto: `-f` e `-x`.
- B3 `prepara.sh` con percorso relativo e senza argomento. Corretto: argomento obbligatorio, cartella resa assoluta,
  controllo dei caratteri.

gstack (`16-review-giro7.md`): **PULITO** 0/0/0/2 (caratteri jolly come `[` nel percorso; `LOG` non controllato,
stesso B1). Corretto: `esegui.sh` e `prepara.sh` accettano solo lettere, cifre e `/ . _ + -` nel percorso (uscita 2).
Provati il 19/12 (MISURATO): `LOG` = file, cartella `verilator`, percorso con `[1]`, `prepara.sh` senza argomento
escono tutti con 2; l'uso normale con cartelle relative dà ancora Verilator 5.054, 29/26/3 errori e UVM_ERROR 0.

## Giro 8, rilettura (19/12/2026, commit f48feaa)

Revisore esterno: **PULITO** (0/0/1/1).
- M1 l'esempio di Antmicro girava senza il risolutore z3 nel PATH (`ambiente.sh` non mette `venv/bin`): `randomize()`
  falliva in silenzio, lo scoreboard non confrontava nulla (fine a 95, 4 UVM_INFO), e in 11 lanci su 40 fatti 8 alla
  volta la corsa finiva con 141. Con z3: 10 confronti "are the same", fine a 835. Preesistente dal 18/12; i conteggi di
  OpenTitan non dipendono da z3. Corretto: `esegui.sh` mette `/home/claude/strumenti/venv/bin` nel PATH per quella
  corsa, esce con 2 prima di compilare se z3 manca, e il riassunto riporta le righe "SAT solver"/"execvp" e il numero
  di confronti uguali. RISULTATI-UVM, MERCATO §10 e PIANO-v4 (U5c parte 1) lo dicono.
- B1 `prepara.sh` dopo uno scaricamento interrotto saltava la cartella con il solo `.git` ed usciva con 0. Corretto:
  la cartella è pronta solo se `HEAD` esiste, se no si cancella e si scarica di nuovo.

gstack (`17-review-giro8.md`): **PULITO** 0/0/0/2 (la skill si dichiara INCOMPLETE: l'istanza non aveva lo strumento
Agent e ha applicato i 10 specialisti da sola).
- R1 `$(cd -- "$X" && pwd)` toglie gli a-capo in fondo al nome e `-` è la cartella di prima: con `"W"$'\n'` lo script
  lavorava nella sorella `W`, con `LOG=-` usciva con 1. Corretto: `[ "$W" -ef "$1" ]`, lo stesso per `LOG`,
  `FNX_VERILATOR_DIR` e `prepara.sh`.
- R2 `FNX_VERILATOR_DIR` con `:` spezzava il PATH e usava il Verilator vecchio con uscita 0. Corretto: stesso controllo
  dei caratteri della cartella di lavoro.

Prove del 19/12 (MISURATO): corsa vera `bash esegui.sh /home/claude/uvmprova` uscita 0 in 94 s, esempio di Antmicro
UVM_ERROR 0 e 10 confronti uguali, `obj_core`/`obj_12a`/`obj_12b`/`obj_v1` uguali a quelli salvati tolti percorso e
secondi; con un `verilator` finto: a-capo, `LOG=-` e `dp:x` escono con 2, uso normale 6 chiamate e uscita 0; una
cartella con il solo `git init` non risulta pronta.

## Giro 9, rilettura (19/12/2026, commit 67c75ca)

Revisore esterno: **PULITO** (0/0/1/1). Rifatta la corsa vera (uscita 0, 29/26/3, 10 confronti, 5 riassunti uguali),
40+40 lanci dell'esempio con e senza z3, uscita 2 se z3 manca, controlli `-ef` e `:`, ripresa di `prepara.sh`.
- M1 "confronti uguali" contava le righe "are the same", che lo scoreboard di Antmicro stampa anche dopo un confronto
  fallito (prova: confronto rotto a mano, `UVM_ERROR : 10` e "10 uguali"). Corretto: il riassunto scrive "confronti
  dello scoreboard: N, diversi: D" (oggi 10 e 0).
- B1 "randomize() falliva in silenzio": Verilator stampa un avviso ("SAT solver"). Corretto in `esegui.sh` e
  RISULTATI-UVM: "senza errori UVM (solo un avviso di Verilator)".

gstack (`18-review-giro9.md`): **PULITO** 0/0/0/1 (skill INCOMPLETE per lo stesso motivo del giro 8).
- R1 `prepara.sh` cancellava con `rm -rf` anche una cartella con uno dei 5 nomi che non era uno scaricamento, o un
  checkout di un altro utente che git rifiuta. Corretto: cancella solo una cartella che git legge e che non ha HEAD;
  negli altri casi esce con 2 senza toccare nulla.
- Note: messaggio "non trovata" anche quando la cartella c'è ma non si può usare (corretto: "non trovata o non
  utilizzabile"); 141 senza z3 anche in sequenza, di rado (1 su 60 per il revisore esterno).

Prove del 19/12 (MISURATO): corsa vera uscita 0, riassunto "confronti dello scoreboard: 10, diversi: 0"; `prepara.sh`
con `ex` senza `.git` e un file dentro esce con 2 e il file resta; con `ot` dopo il solo `git init` riscarica e arriva a
`77efd231` con `uart_abs.f` di 268 righe (uscita 0).

## Giro 10, rilettura (19/12/2026, commit ec6999c)

Revisore esterno: **PULITO** (0/0/1/1). Rifatta la corsa vera (uguale al repo: "confronti dello scoreboard: 10,
diversi: 0"), scoreboard rotto a mano ("10, diversi: 10"), casi nuovi di `prepara.sh`.
- M1 `prepara.sh` cancellava anche un repo git dell'utente senza commit con uno dei 5 nomi (provato: `git init ex`,
  file dentro, uscita 0 e file perso). Corretto: si cancella solo se l'origine (`config --get remote.origin.url`) è
  quella che mette lo script; se no uscita 2 senza toccare nulla (superato al giro 11: lo script non cancella più).
- B1 senza z3 gli avvisi di Verilator sono più di uno. Corretto: "solo avvisi di Verilator".

gstack (`19-review-giro10.md`): **PULITO** 0/0/0/1 (skill INCOMPLETE come ai giri 8-9: niente strumento Agent
nell'istanza), stesso rilievo M1 del revisore esterno con lo stesso rimedio, provato.

Prove del 19/12 (MISURATO) sulla copia del banco: repo dell'utente senza commit in `ex` → uscita 2, file intatto;
scaricamento interrotto dopo `remote add` → riscaricato a `e2c9b49`, uguale all'originale, uscita 0; tutto pronto →
uscita 0.

## Giro 11, rilettura (19/12/2026, commit cba68ad)

Revisore esterno: **PULITO** (0/0/0/2). gstack (`20-review-giro11.md`): **PULITO** 0/0/0/1 (skill INCOMPLETE come ai
giri 8-10). Il rilievo comune: `prepara.sh` cancellava ancora una cartella dell'utente con la stessa origine e HEAD
senza commit (ramo orfano, o `git init` + `remote add` a mano). Il secondo basso del revisore: due frasi del giro 10 qui
sopra imprecise (corrette).
Correzione: dopo quattro giri di casi sempre più stretti, `prepara.sh` **non cancella più nulla**. Se una delle 5
cartelle c'è ma non è uno scaricamento finito (HEAD assente), esce con 2 e chiede di toglierla a mano; uno scaricamento
interrotto si riprende così. Prove del 19/12 (MISURATO) su una copia: tutto pronto → 0 (268 righe); `ex` con
`git init`, origine giusta e un file dell'utente → 2, file intatto; `ex` tolta a mano → riscaricata a `e2c9b49`, uguale
all'originale, uscita 0.

## Giro 12, rilettura (19/12/2026, commit 408bd23)

Revisore esterno: **PULITO** (0/0/0/2). gstack (`21-review-giro12.md`): **PULITO** 0/0/0/1 (skill INCOMPLETE come ai
giri 8-11). Confermato che `prepara.sh` non cancella nulla in 11 stati diversi di `ex`. Bassi, preesistenti:
- dentro un altro repo git con commit, un `.git` vuoto era preso per pronto (git sale al repo padre);
- una cartella d'altri con un checkout finito (altro repo o altro commit) era presa per pronta.
Corretto: pronta solo se `rev-parse --show-toplevel` è proprio la cartella e HEAD è il commit fissato; se no uscita 2
con il percorso intero. Prove del 19/12 (MISURATO): pronta → 0; `uvmv` copiata al posto di `ex` → 2; `.git` vuoto dentro
un repo padre → 2; assente dentro un repo padre → scaricata a `e2c9b49`, uguale all'originale, 0; rilancio → 0.

## Giro 13, rilettura finale (19/12/2026, commit 9261a5e)

Revisore esterno: **PULITO** (0/0/0/1). 13 stati di `ex` provati (fra cui checkout ucciso con KILL in 20 istanti: solo
"nessun HEAD, 0 file" o "HEAD al commit, 16 file"; `.git` vuoto dentro un repo esterno allo stesso commit → 2), nessun
contenuto toccato. Basso preesistente, **non corretto, con motivo**: se le cartelle sono di un altro utente git le
rifiuta ("dubious ownership") e lo script esce con 2 dicendo di toglierle a mano anche se sono buone. Non si perde
nulla (lo script non cancella, si riscarica in 16 s), e l'uso scritto è una cartella nuova dello stesso utente.

gstack (`22-review-giro13.md`): **PULITO** 0/0/0/0 (skill INCOMPLETE come ai giri 8-12: niente strumento Agent
nell'istanza, i 10 specialisti applicati uno per uno). R1 del giro 12 chiuso (`.git` vuoto dentro un repo padre → 2).

## Seconda passata e citazioni ISA, giro 1 (19/12/2026, commit a096980 e 8db6bf8)

Revisore esterno: **PULITO** (0/0/2/6). gstack `plan-ceo-review` (`23-plan-ceo-review-seconda-passata.md`): **PULITO**
0/0/4/1. gstack `review` full (`24-review-seconda-passata.md`): **PULITO** 0/0/1/3. Conti rifatti da tutti e tre: uguali
byte per byte; R4 e R5 confermate sulle pagine. Rilievi comuni, corretti nel commit f70c6dd:
- durata dei giri "6-15 minuti" falsa per il piano (veri 6-43, mediana 14) e "6-11" per il ricontrollo (veri 6-12);
- compilazione di Verilator "circa 30 minuti": era circa 5 (date dei file con `stat`), ora con l'ordine dei primi minuti;
- fine del passo 2: ultimo commit `e4016c2` alle 12:49, non `9261a5e`;
- R4 non applicata in MERCATO r. 344 ("7 in A e 11 in B") e §10-bis; RICONTROLLO "In breve", §1, §4, §5, §6, §8 non
  aggiornati;
- ricerche della seconda passata non salvate (ora in `campione-d1.csv` e `ricerche-seconda-passata.md`);
- "ISA v2" rimasto a CONTROLLO r. 210 (andava a capo);
- annuncio di Western Digital "senza data": scritto prima del 21/02/2025 (elenca SanDisk; 10-K FY2025, RIPORTATO).
Scritti con il motivo, non corretti qui: la prova di Tenstorrent del 17/12 resta nel file del 17/12, che non è di questo
lavoro (R5, nessun effetto); citazioni vecchie fuori dall'elenco di Mirco (`capacita/calcoli/dati.txt` r. 10-13 su ISA
r. 34-37 della v1; ISA.md §9 su PIANO-v4 r. 396; righe di PIANO-v4 citate da CONTROLLO, che dichiara il commit `924dc4a`
come base delle sue righe): segnalate a Mirco.

## Seconda passata, giro 2 (19/12/2026, commit 21d2e8d)

Revisore esterno: **PULITO** (0/0/1/4). gstack `review` full (`25-review-seconda-passata-giro2.md`): **PULITO** 0/0/1/4
(INCOMPLETE come prima: niente strumento Agent nell'istanza). Rilievi del giro 1 chiusi. Corretti:
- STIMA.md "Tempo reale" diceva ancora 6-15 minuti e `9261a5e` (ora 6-12 / 6-43, `e4016c2`);
- il ";" messo nella nota di Western Digital spezzava la riga del CSV e tagliava la data in `prove.csv` (ora ",";
  `prove.csv` rifatto: le 6 righe hanno la data intera, gruppi uguali);
- ricerche del gruppo D: 15 su 13 aziende, 9 "extended" (TEMPO diceva 13, RICONTROLLO 11 extended);
- "92 s" senza fonte tolto da TEMPO; prova UVM rifatta da 4 revisori esterni e una gstack (TEMPO e RICONTROLLO §2);
- Fractile: 1 ricerca e 2 annunci; orari di TEMPO con l'etichetta giusta (chat, STIMA, `stat`); richiesta alle 14:39:48.
Scritto con il motivo: Neuchips e Flex Logix restano in D1 (base del conto del §4; spostarle rafforza la conclusione,
soglie 27 e 69, conto in RICONTROLLO §3-bis).

## Seconda passata, giro 3 (19/12/2026, commit 1858dbd)

Revisore esterno: **PULITO** (0/0/0/3). gstack `review` full (`26-review-seconda-passata-giro3.md`): **PULITO** 0/0/0/1.
Rilievi del giro 2 chiusi. Corretti: STIMA "6-12" per i giri 1-5 (sono 6-11; 6-12 su tutti i 10); riga di Nordic nel
CSV con un ";" nella citazione (preesistente, nessun effetto sui conti); conto con anche Flex Logix in C1 (C1 84, D1 97,
soglie 28 e 70); "le revisioni gstack del giro 1" → la sola `02-review`. Riletti nell'ultimo giro, insieme a §3-ter.

## Seconda passata: ricerche GitHub (19/12/2026)

594 ricerche rifatte (14:42-15:50 UTC), confrontate con quelle del 18/12 da `ricontrollo/confronta_github.py` e da una
riga awk: nessuna differenza fra "zero" e "non zero", stessi repo fra i primi 10 file. Lo rilegge il giro 4 insieme ai
bassi del giro 3.

## Seconda passata, giro 4 (19/12/2026, `git diff 1858dbd 2005cf6`)

Revisore esterno: **PULITO** (0/0/0/1). gstack `review` full (`27-review-seconda-passata-giro4.md`): **PULITO** 0/0/0/3
(INCOMPLETE: niente strumento Agent nell'istanza). Tutti e due hanno rifatto il confronto GitHub in un secondo modo
proprio (594 ricerche, 0 passaggi fra zero e non zero, stessi repo), le soglie con Neuchips e Flex Logix (27/69, 28/70)
e gli orari (14:42:22-15:50:00 con `stat`). Corretti:
- le ricerche del 19/12 e il secondo modo non erano nel repo: ora `ricontrollo/github-codice-19-12.csv`,
  `github-codice-2-19-12.csv`, `confronta_github.awk` e le sue uscite `_awk`;
- "cambiano solo i totali": in 2 ricerche cambia anche un file fra i primi 10, nello stesso repo (detto in §3-ter);
- `confronta_github.py` nascondeva chiavi doppie e ricerche fallite nel file vecchio: ora le conta (provato con file
  finti: doppia e "-1 → 5" segnalate; sui dati veri 0);
- "circa 45 min di rete" (TEMPO 1a, RICONTROLLO §1): ora "stimate 45, misurate 68";
- dubbio del revisore esterno su chi ha rifatto la prova UVM nel giro 1: in questo giro scritto "l'ha rifatta
  `01-plan-ceo-review` (r. 153)", che era sbagliato; corretto nel giro 5 (vedi sotto).

## Seconda passata, giro 5 (19/12/2026, `git diff 2005cf6 68b036a`)

Revisore esterno: **PULITO** (0/0/2/1). gstack `review` full (`28-review-seconda-passata-giro5.md`): **PULITO** 0/0/1/1
(INCOMPLETE come prima). Corretti:
- la prova UVM del giro 1 non l'ha rifatta nessuna revisione gstack: `01-plan-ceo-review` r. 20 e 33 dice "ho
  confrontato i log", `02-review` r. 62-63 i riassunti; l'hanno rifatta i revisori esterni dei giri 1-3 e 8
  (RICONTROLLO §2 e §8, TEMPO 1e corretti; lo dicevano sbagliato anche il giro 2, "4 revisori esterni e una gstack",
  e il giro 4 qui sopra);
- "stimate 45, misurate 68" confrontava 1 comando con 2: i 45 minuti di MERCATO r. 409 sono per le 420 ricerche del
  primo comando, misurate 48 (47 min 50 s); 68 per tutte e 594 (RICONTROLLO §1, TEMPO 1a);
- il secondo modo non guardava i repo e i numeri "7 totali" e "2 file" non uscivano da un programma: ora
  `confronta_github.py` e `confronta_github.awk` contano tutti e due totali cambiati (5 + 2), repo cambiati (0) e file
  cambiati nello stesso repo (2), con gli stessi numeri; provati su file finti (repo cambiato, solo ordine diverso).

## Seconda passata, giro 6 (19/12/2026, `git diff 68b036a dc030ff`)

Revisore esterno: **PULITO** (0/0/0/3). gstack `review` full (`29-review-seconda-passata-giro6.md`): **PULITO** 0/0/0/2
(INCOMPLETE come prima). Tutti e due hanno rifatto le 4 uscite (uguali), un terzo modo proprio (stessi numeri) e 12-13
casi su file finti. Corretti: "totale cambiato" e "fallite nella nuova" avevano definizioni diverse nel .py e nell'awk
(uguali solo sui dati veri): ora le stesse, uscite rifatte; docstring del .py; registro qui sopra (giri 2 e 4);
RICONTROLLO §8: chi ha rifatto, chi ha confrontato e chi non ha guardato la prova UVM.

## Seconda passata, giro 7 (19/12/2026, `git diff dc030ff 8c52fb6`)

Revisore esterno: **PULITO** (0/0/0/2). gstack `review` full (`30-review-seconda-passata-giro7.md`): **PULITO** 0/0/0/3
(INCOMPLETE come prima). Uscite vere uguali, numeri di §3-ter e §8 veri. I bassi erano tutti su file finti: l'awk
contava due volte una chiave doppia nel file vecchio, sbagliava con un file vecchio vuoto e univa in "stato cambiato"
tre voci del .py. (Qui era scritto anche "confrontava il totale come testo": non era vero, lo hanno provato i due revisori
del giro 8: awk confronta come numeri due campi che sembrano numeri.) Corretto: awk riscritto con le stesse voci e le stesse definizioni
del .py; nuova prova `ricontrollo/prova_confronta_github.py`, 400 coppie di file finti a caso, 0 diversi; RICONTROLLO
§8 "non la nominano" (non preciso, corretto nel giro 8); TEMPO 1e con i giri 1-2 e i revisori esterni 4 e 7.

## Seconda passata, giro 8 (19/12/2026, `git diff 8c52fb6 404ab2a`)

Revisore esterno: **PULITO** (0/0/0/3). gstack `review` full (`31-review-seconda-passata-giro8.md`): **PULITO** 0/0/0/5
(INCOMPLETE come prima). Uscite vere e prova rifatte uguali; altri casi a caso: 0 diversi (il 31 ne conta 10.300, ma "nawk" qui è un
collegamento a mawk: sono fra 5.300 e 5.800 casi diversi, secondo il seme dei 500, che il 31 non scrive, con un awk
solo).
Bassi, tutti fuori dai dati veri o nel testo. Corretti: lo stesso file passato due volte (l'awk lo leggeva come un file
solo); l'awk ora stampa anche le chiavi (vecchie, nuove, in comune) e la prova le confronta; la prova usa org e parola a
caso, totali "00", "03", "+3" e lo stesso file due volte (il mutante "chiave = solo azienda" ora dà 320 diversi su 400);
RICONTROLLO §8: gli altri giri non l'hanno né rifatta né confrontata; "6-11 minuti" detto per i giri 1-5; la riga del
giro 7 qui sopra. Scritti come limiti in testa all'awk, non gestiti: CRLF, virgolette, colonne in altro ordine, nomi di
file con spazi, totali oltre 2^53 (nei 4 CSV veri non ci sono: sempre 5 campi, 0 virgolette, 0 \r). Il mutante
"`x != y`" non è un errore: con campi letti dal file awk confronta già come numeri, quindi è uguale al programma.

## Seconda passata, giro 9 (19/12/2026, `git diff 404ab2a e62fd4b`)

Revisore esterno: **PULITO** (0/0/0/1). gstack `review` full (`32-review-seconda-passata-giro9.md`): **PULITO** 0/0/0/1
(INCOMPLETE come prima). Uscite e prova rifatte uguali; altri casi a caso, 0 diversi (il 32 ne conta 9.000, ma sono 4.500
casi rifatti due volte con lo stesso awk: "nawk" qui è mawk, e gawk e busybox non ci sono). Unico basso, uguale nei due: l'elenco dei limiti in testa all'awk non bastava (righe vuote, nomi che non sono
org/repo:percorso, virgolette che `github_codice.py` scriverebbe con un ";" in un percorso, " (fork)"). Corretto
l'elenco, e il .py e RICONTROLLO lo richiamano senza dire "file come li scrive github_codice.py". Nessun numero cambia.

## Seconda passata, giro 10 (19/12/2026, `git diff e62fd4b 8a8095c`)

Revisore esterno: 0/0/1/1, che per la regola è **PULITO** (0 critici e 0 alti; il revisore ha scritto "NON PULITO"
per il medio). gstack `review` full (`33-review-seconda-passata-giro10.md`): **PULITO** 0/0/0/2 (INCOMPLETE come prima).
Corretti:
- medio: i registri dei giri 8 e 9 contavano due volte gli stessi casi e un secondo awk che non c'è (`readlink -f
  /usr/bin/nawk` → `/usr/bin/mawk`); scritto qui sopra;
- bassi: l'elenco dei limiti continuava a non bastare (righe con meno di 5 campi, BOM, "1_000", cifre non ASCII, la
  spiegazione delle virgolette). Invece di allungarlo, ora tutti e due i programmi controllano il formato e si fermano
  con codice 2 se un file non lo rispetta; la prova mette anche righe fuori formato e BOM (51 casi su 400: si fermano
  tutti e due) e 15 casi fuori formato provati uno per uno (comandi non salvati; 13 sono nella lista `fuori` della
  prova di quel commit, gli altri 2 erano il BOM e un campo file che comincia con " | "); sui 4 CSV veri nessuno si ferma e le uscite sono uguali.

## Seconda passata, giro 11 (19/12/2026, `git diff 8a8095c aa7f80e`)

Revisore esterno: **PULITO** (0/0/0/1). gstack `review` full (`34-review-seconda-passata-giro11.md`): **PULITO** 0/0/0/2
(INCOMPLETE come prima). Uscite e prova rifatte uguali; 3.000 casi a caso in più a testa, 48 casi fuori formato a mano:
stessi file accettati e rifiutati, stessi numeri. Bassi, solo su file finti: il .py usciva con codice 1 (non 2) su byte
non UTF-8 o campi oltre 131.072 caratteri, mentre l'awk dava numeri (e su file UTF-16 con BOM, dove l'awk si fermava
con 2); la prova non teneva il divieto di
virgolette (i mutanti senza quel controllo passavano). Corretto: il formato chiede solo caratteri ASCII stampabili e
tutti e due lo controllano; il .py legge le righe da sé (niente limite di 131.072); la prova ha 5 righe fuori formato
in più (virgolette nella chiave, Latin-1, é, tab; la riga "Latin-1" in
realtà era scritta in UTF-8: corretto nel giro 12): ora 54 casi su 400 fermati da tutti e due, 0 diversi, e i due mutanti
senza il controllo delle virgolette danno 3 diversi. Nota "5.800 casi" corretta in "fra 5.300 e 5.800".

## Seconda passata, giro 12 (19/12/2026, `git diff aa7f80e f58bf28`)

Revisore esterno: **PULITO** (0/0/0/2). gstack `review` full (`35-review-seconda-passata-giro12.md`): **PULITO** 0/0/0/1
(INCOMPLETE come prima). Uscite e prova rifatte uguali; ogni byte da 0 a 255 in 10 punti del file, come vecchio e come
nuovo (5.120 prove), più 3.500 e 4.500 casi a caso e 56 casi a mano: i due programmi accettano e rifiutano gli stessi
file e danno gli stessi numeri, 0 diversi. Bassi: la riga "Latin-1" della prova era scritta in UTF-8, quindi un .py che
torna a leggere in UTF-8 passava la prova (ora la prova scrive il byte 0xE9 vero; il "3 diversi" scritto qui prima era misurato
sulla correzione proposta dal 35 (riga aggiunta alla lista, 48 fermati), non sulla prova applicata; vedi giro 13); il registro del giro 11 diceva "file UTF-16" in modo non preciso (corretto sopra). Nome di variabile `fuori` nel
.py cambiato in `buone`.

## Seconda passata, giro 13 (19/12/2026, `git diff f58bf28 e32a911` e `35cd43c`)

Revisore esterno: **PULITO** (0/0/0/1). gstack `review` full (`36-review-seconda-passata-giro13.md`): **PULITO** 0/0/0/1
(INCOMPLETE come prima). Uscite e prova rifatte uguali; byte 0xE9 vero nel file (`od`); registro dei giri 10 e 11
vero. Unico basso, uguale nei due: "quel mutante dà 3 diversi" era falso. Il mutante del 35 (legge in UTF-8 con
`newline=''`) dava 1 diverso, perché la riga con 0xE9 contava in un solo caso su 400; il 3 era dello stesso mutante
sulla correzione proposta dal 35 (riga aggiunta alla lista: 48 fermati, casi 10, 220, 374), non sulla prova applicata. Corretto: la prova ha un caso fisso (caso 1) con la riga 0xE9 nel file nuovo, che
non cambia la sequenza a caso. Misurato: programmi veri 55 fermati, 0 diversi; mutante del 35 2 diversi (casi 1 e 157);
mutante senza `newline=''` 4 diversi (1, 157, 199, 255).

## Seconda passata, giro 14 (19/12/2026, `git diff 35cd43c 354efff`)

Revisore esterno: **PULITO** (0/0/0/1). gstack `review` full (`37-review-seconda-passata-giro14.md`): **PULITO** 0/0/0/1
(INCOMPLETE come prima). Tutti e due: la sequenza a caso è la stessa di prima in 399 casi su 400 (confronto dei 790 file
generati), il caso 1 ha il byte 0xE9 vero, la prova dà 55 fermati e 0 diversi, i mutanti danno 2 e 4 diversi come
scritto. Unico basso, uguale nei due: la frase sull'origine del vecchio "3" era sbagliata (era lo stesso mutante, misurato
sulla correzione proposta dal 35, non un altro mutante). Corretta con le parole provate dai due revisori.

## Seconda passata, giro 15 (19/12/2026, `git diff 354efff a28fbcb`)

Revisore esterno: **PULITO** (0/0/0/0). gstack `review` full (`38-review-seconda-passata-giro15.md`): **PULITO** 0/0/0/0
(INCOMPLETE come prima). Tutti e due hanno rifatto la correzione proposta dal 35: programmi veri 48 fermati e 0 diversi,
mutante con `newline=''` 3 diversi (casi 10, 220, 374); e la prova applicata: 55 fermati, mutanti 2 e 4 diversi. Nessun
rilievo: la seconda passata è chiusa.

## Citazioni ISA vecchie (19/12/2026, commit 8334817, con il sì di Mirco delle 18:39 UTC)

`capacita/calcoli/dati.txt` r. 10-13 citano ora le righe della v2 di ISA.md (42, 46, 48) con quelle della v1 fra
quadre; ISA.md §9 cita PIANO-v4 r. 406 (era 396) e "ISA v4". Conti di capacità uguali (`cmp`). Revisore esterno:
**PULITO** (0/0/0/1). gstack `review` full (`39-review-citazioni-isa-vecchie.md`): **PULITO** 0/0/0/1 (INCOMPLETE come
prima). Corretto: §9 cita anche f70c6dd, che ha finito il cambio di nome in CONTROLLO. Scritto con il motivo, non
corretto: `n4-memoria/RISULTATI-A4-A2.md` r. 148 dice "ISA.md r. 123" senza "v1" (la r. 123 di oggi è un'altra regola);
è un registro dei giri del lavoro N4, nessun numero dipende da lì, e non era fra le citazioni approvate: proposto a Mirco.
Rilettura della correzione (commit cb151ca): revisore esterno **PULITO** (0/0/0/0), gstack `review` full
(`40-review-citazioni-isa-giro2.md`) **PULITO** 0/0/0/0. Chiuso.
