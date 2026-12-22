# Revisione del codice dell'ISA v4, giro 6: modello, prove, guasti, conti (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 2 BASSI. Nessuna correzione applicata.

In breve:
- **I rilievi del giro 5 sono corretti**, tutti e tre i rapporti. Due correzioni però vanno ritoccate (M1 e B1).
- **M1: la regola nuova "si scrive una volta sola" è troppo larga.** Vale anche per le uscite, dove non serve. Così il modello rifiuta
  392 programmi su 450 del compilatore che c'è oggi. Con la versione prima della correzione erano accettati tutti, e giusti.
- Non ho trovato programmi accettati con un risultato che dipende dalle corse: 5.124 programmi a caso, 0 differenze (resta la `LUT`, già dichiarata).
- I numeri del testo tornano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** quello che sotto ha un risultato, con comandi eseguiti su una copia di `97141f76` (per questi file uguale a `1040f1ed`).
- **NON verificato:** le fonti esterne (arXiv 2301.09413, Lotus), i giorni di §10, RTL e chip veri, il compilatore vero con V = 2 o con più FPGA.
- `guasti_v4.py` non l'ho rifatto per intero (chiesto dal mandato): ho rifatto i 20 guasti nuovi e controllato l'uscita salvata contro il codice.
  Non ho misurato i "circa 5 min" di `LEGGIMI.md`.
- La divisione fra i core del compilatore vero l'ho fatta a caso, perché KaHyPar qui non c'è.
- Non ho aperto i rapporti `11` e `11b` di questo giro.

## Rilievo MEDIO

### M1. "Una volta sola per Vcycle" vale anche per le uscite: il modello rifiuta i programmi del compilatore di oggi
`modello_v4.py` r. 238-239; contratto §2.4: "Un posto di **architettura** si scrive una volta sola per Vcycle: con due scritture, il Vcycle dopo
potrebbe leggere il valore provvisorio."

Il rilievo M1 del giro 5 parlava dei posti di **stato**. La correzione ha preso dentro anche le uscite. Ma il motivo scritto non vale per loro:
un'uscita non si rilegge nel Vcycle dopo (§2.5), e il modello lo controlla già. Il compilatore di oggi mette un'uscita in un registro che prima, nello
stesso Vcycle, ha tenuto un temporaneo (`calendario.py`, `_alloca`: i registri liberi si riusano). Per il modello sono due scritture.

**Prova.** 150 circuiti a caso di `test_legalizza.py`, compilati con `fase3/programmi/compila_v2.py` a k = 1, 2, 4; V = 1, 6 Vcycle, registri, uscite e
memorie confrontati con l'interprete della fase 1:

| Modello | Accettati | Uguali all'interprete |
| --- | --- | --- |
| prima della correzione (`1040f1ed^`) | 450 su 450 | 450 |
| **oggi** | **58 su 450** (392 "due volte nello stesso Vcycle") | 58 |
| regola solo per lo stato | 450 su 450 | 450 |

Gli ingressi sono tenuti fermi, come costanti, per tutta la prova.

Posti di stato scritti due volte: 0. Posti di uscita scritti due volte: 878 su 2.292.

**Ho provato a smentirlo:** forse la doppia scrittura di un'uscita fa danni in qualche caso. No: con la regola solo per lo stato, 1.003 programmi a caso
scritti istruzione per istruzione, 533 con un'uscita scritta due o più volte (314 con V = 2), 11.112 confronti fra corse divise in modo diverso, pause, clock
fermo, veleno e fotografia: **0** differenze. Un temporaneo dello stadio 0 in un'uscita singola resta rifiutato dalla regola di §2.5, che serve.

**Perché MEDIO e non ALTO:** l'errore è chiaro e al caricamento, nessun risultato è sbagliato, e testo e modello dicono la stessa cosa. **Perché non BASSO:**
V = 1 è il punto da cui il contratto consiglia di partire (§9), e il compilatore dovrebbe cambiare la scelta dei registri, e usarne di più, senza motivo.
Le prove non lo vedono, perché il compilatore di prova non riusa mai il registro di un'uscita: il guasto "uscita scritta due volte ammessa" non è preso.

**Correzione:**
- §2.4: "Un posto di **stato** si scrive una volta sola per Vcycle ... Il posto di un'uscita può tenere prima un temporaneo dello stesso Vcycle: conta
  l'ultima scrittura" (in un posto singolo, anche il temporaneo sta nell'ultimo stadio);
- r. 239: `esige(base not in self.scritti or base not in self.posti_stato, ...)`;
- una prova che deve essere **accettata**: uscita in r620, `OR` di 40 al ciclo 2, `ADD` di 1 in r700 al ciclo 7, `OR` di r700 in r620 al ciclo 13; l'uscita vale 41 con
  V = 1 e con V = 2 (`u` = 1). E il guasto che rimette la regola larga.

Provata su una copia: la prova dà 41 e 41, e `prove_v4.py` intero dà la stessa uscita di `risultati/prove.txt`.

## Rilievi BASSI

### B1. "Dopo la fermata" l'host butta le parole vecchie: serve anche quando la corsa finisce per N
Contratto §5.5, ultimo punto. In §2.6 la "fermata" è la parola con le condizioni: una corsa finisce "quando ha chiuso N Vcycle, **o** prima se scatta la
fermata". Con V = 2 il Vcycle buttato c'è in tutti e due i casi. Per le uscite il testo lo dice a parte ("si danno mai al banco"), per le parole no.

**Prova:** il programma di `prova_parola_vecchia`, dove la prima corsa finisce proprio per N (5 Vcycle, la condizione scatta al Vcycle 5). 40 semi, 50 cicli fermi fra le corse:

| Host | Ultima uscita vista dal banco (giusta: O(5)) |
| --- | --- |
| come il modello | O(5) 40 volte su 40 |
| alla lettera: butta le parole solo se è scattata la fermata | O(5) 27 volte, **O(6) 13 volte**, senza errore |

**Perché BASSO:** "con numero ≥ j ... sono del Vcycle buttato" fa capire l'intenzione, il modello è giusto e la prova c'è già.
**Correzione:** "**Alla fine di ogni corsa, per N o per la fermata,** l'host butta le uscite e le parole della fermata con numero ≥ j".

### B2. Cinque regole si possono indebolire senza che una prova se ne accorga
Il modello di oggi è giusto in tutti e cinque i casi. Ogni prova a mano è stata eseguita: passa sul sano e fallisce sul guasto.

| Regola | Guasto non preso | Prova che lo prende |
| --- | --- | --- |
| §2.5, `LST` in una memoria con un nome | vale anche la memoria di un **altro core** (la fotografia perderebbe il valore) | `LST` del core 0 nella parola 7, che ha un nome solo nel core 1: deve essere rifiutata |
| §2.4, una scrittura sola | due `SEND` nello stesso posto di stato ammessi | `SEND` in r1990 ai cicli 2 e 13, `u` = 1: "due volte nello stesso Vcycle" |
| §2.5, costanti fuori dalle zone doppie | controllo solo sulla zona della pipeline | costante in r1800: rifiutata |
| §8, memorie sovrapposte | contano anche due core diversi | stessa base 4 nei core 0 e 1: deve essere accettata |
| §5.5, ingressi fermi dopo un flusso | con N = 1 creduti ancora buoni | V = 1: fermi a 7, corsa(1) a flusso con 5, poi corsa ferma: rifiutata (sul guasto q = 17) |

**Correzione:** le cinque righe fra le prove, i cinque guasti in `guasti_v4.py`.

**Note, non contate:**
- `prova_stimoli` conta i gruppi già presi oltre la fermata (99) ma non controlla che siano più di 0: se i circuiti cambiassero, la prova potrebbe girare a vuoto.
- `guasti_v4.py` r. 206: per i controlli tolti il limite è 150 s, il messaggio dice 300. Il commento "in molto meno" lì è superato: una corsa sana dura circa 60 s.

## Rilievi del giro 5, uno per uno

"Guasto" = guasto di `guasti_v4.py` rifatto oggi e preso (20 su 20).

| Rilievo | Stato | Prova |
| --- | --- | --- |
| `10` M1, due scritture dello stesso stato | corretto, ma troppo largo: **M1** | rifiutati r600 e r10. La mia prova a caso trova di nuovo il difetto se tolgo il controllo (6 differenze), 0 con il controllo |
| `10` M2, "PRESO" quando la prova non finisce | corretto | con il limite a 6 s il modello sano dà `NON FINISCE`, che non è più "PRESO"; 0 casi in `guasti.txt` |
| `10` B1, undici regole senza prova | corretto | una prova e un guasto per ognuna |
| `10` B2 e `09b` B1, ingressi fermi dopo un ripristino | corretto | `prova_fermi`; guasti: ripristino, macchina nuova, corsa a flusso |
| `10` B3, valore in una parola senza nome | corretto | §2.5, controllo nella `LST`, `avvelena` riempie quelle parole; guasto. Un caso senza prova in B2 |
| `09` M1, parola della fermata vecchia | corretto nel modello e nelle prove; nel testo resta **B1** | `prova_parola_vecchia`, con e senza cicli fermi; due guasti |
| `09` M2, "per non rallentare" | corretto | `prova_rallenta` (soglia 176/177). Rifatto: VCPL 4.450, scambio 1.878: 255.808 contro 184.330 cicli = **1,39** |
| `09` B1, quattro controlli indeboliti | corretto | le quattro prove ci sono; guasti |
| `09b` A1 (ALTO), il gruppo di k deve partire | corretto | il testo ora dice quello che fa il modello; guasto: `macchina bloccata` |
| `09b` M1, gruppi già calcolati | corretto | §5.5, `prova_stimoli` (V = 1 e V = 2) |
| `09b` M2, finire prima di N | corretto | §2.6 e `prova_basta`: N = 2^32 − 1, fermo a 8 con V = 1 e V = 2 |
| Note del giro 5 | corrette | pezzi sovrapposti rifiutati, `"host"` in §8, durata in `LEGGIMI.md` |

**Errori nuovi portati dalle correzioni:** M1.

## Le domande del compito

**Il modello fa rispettare ogni regola?** Sì, tranne la `LUT`, già dichiarata. Programmi a caso scritti istruzione per istruzione, senza il compilatore di prova: 5.124 accettati (1.201 + 3.923),
52.516 istruzioni, 1.015 con lotti di stato, V = 1 e V = 2. Ognuno in 8 modi: corse divise in modo diverso, ritardi, pause, clock fermo, veleno, fotografia in una macchina nuova,
e tre maschere se ha la fermata. 60.704 confronti, **0** differenze e 0 errori. La prova è sensibile: senza il controllo su S(k) dà 298 differenze, senza la regola del posto singolo 1.089.

**Le prove prendono i guasti che contano?** Quasi sempre. **27 guasti nuovi miei: 20 presi, 7 no.** Dei 7: uno è M1, cinque sono B2, uno non cambia il risultato (con V = 2 aspettare anche lo
stato prima di fermarsi: è già arrivato entro la scadenza). Un altro guasto, scritto male, non è contato. Le prove nuove fanno il loro lavoro: ognuno dei 20 guasti del giro 5 è preso, e
`prova_parola_vecchia`, `prova_fermi` e `prova_una_parola_sola` sono quelle che prendono i loro.

**I numeri del testo tornano?** Sì. `prove.txt` rifatto: identico, 62 s. `conti.txt` rifatto in Python e in awk: identico. 125 guasti: 125 righe "PRESO", stessi nomi e stesso ordine del codice, nessuna
"NON FINISCE". 99 controlli nel modello = 90 visti + 2 che non finiscono + 7 non visti, e le 9 righe citate sono quelle giuste. 161, 856 (398 + 458), 457, 19.075, 242, 172, 321, 142, 116,
96, 22, 20 e 17 su 86: uguali alle uscite.

## Skill e passaggi

Skill gstack `review` 1.0.0, full review con `--all-specialists`. Bersaglio: `1040f1ed` contro il commit prima, più i file interi. Copia e programmi in `/tmp/rev6-codice` (i miei in `mio/`:
spariscono con la macchina, per questo i casi sono descritti sopra).

| Passo | Come è andato |
| --- | --- |
| Script `bin/` | su un clone in `/tmp`, stato in `/tmp`: `gstack-gate-diff` (1 elencato, letto), `gstack-review-precision select`, `gstack-state-matrix detect` (`false`), `gstack-banned-terms` (nessuna lista), `gstack-approval-classes` (**non riuscito**: vuole un ramo `origin/`) |
| Avvio, telemetria, registro, `learnings`, `git fetch` | non eseguiti, per ordine |
| Specialisti e casi limite | fatti da me uno dopo l'altro: **non sono agenti indipendenti** |
| Revisore esterno | gira a parte; Codex non usato: copertura mancante qui |
| Commenti dei bot, coda versioni, ricerca web, piano legato al ramo | non fatti o non applicabili: nessuna PR, nessun rilievo dipende da una fonte esterna |
| `gstack-review-precision gate` | non serve: zero critici |
| Correzioni (Step 5) | non fatte nel repo, per ordine; quella di M1 provata in copia. Le raccomandazioni sono "decise da Claude, da rivedere" |

`Pre-Landing Review: 3 issues (0 critical, 3 informational)`. **Scope Check: CLEAN**, con un cambio non dichiarato: la regola estesa alle uscite (M1).
**Gate edits:** il solo punto elencato (`guasti_v4.py`, limite di tempo e `TimeoutError`) è più severo di prima, non più largo.

| Specialista | Esito |
| --- | --- |
| testing | B2; nota su `prova_stimoli` |
| api-contract (contratto contro modello) | M1, B1 |
| cross-cutting (contratto contro compilatore di oggi) | M1 |
| data-migration (fotografia e ripristino) | nessun rilievo sul modello; il primo caso di B2 |
| maintainability | la nota su `guasti_v4.py` r. 206 |
| simplification, codice in comune | niente da togliere o da unire |
| security | nessun rilievo: niente rete né dati esterni; `exec` gira solo sui sorgenti del repo |
| performance | nessun rilievo |
| state-machines, design | non applicabili: nessuna macchina di approvazioni, nessuna interfaccia |
| casi limite | B1 |

## Per chiudere

Il giro è pulito. M1 è una parola nel contratto, una condizione nel modello e una prova; B1 è mezza frase; B2 sono cinque prove. M1 allarga una regola: la correzione va riletta da un
revisore nuovo, come le altre.
