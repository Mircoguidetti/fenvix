# Revisione del codice dell'ISA v4: modello, prove, guasti, conti (22/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 2 ALTI, 4 MEDI, 4 BASSI (più 1 nota facoltativa). Nessuna correzione applicata.

In breve:
- **La macchina descritta dal contratto regge.** Nei casi provati non ho trovato un programma giusto che dia un valore
  sbagliato. Un mio fuzz, che non usa il loro compilatore, ha fatto 29.598 confronti con ritardi e pause a caso: zero differenze.
- **I numeri scritti nel contratto sono quelli delle uscite**, rifatti da me.
- **Non regge invece la frase "38 guasti, uno per regola, tutti presi"** (A1), e il modello ha perso controlli che la v2
  chiede e che la v4 eredita (A2).

## Skill e metodo

- Skill gstack `review`, versione 1.0.0, gstack 1.113.1.0 (commit db6adbd), full review con `--all-specialists`.
- Al percorso indicato (`/home/claude/.claude/skills/gstack/review/`) la skill **non c'è**. Ho usato la copia in
  `/home/claude/garrytan/gstack/review/`: non ho potuto confrontare le due.
- Bersaglio: commit `1adec95e` contro il suo genitore `e530fe6d` (2.058 righe, 12 file). I file del repo sono uguali a quelli provati (`cmp`).
- Prove fatte in copie sotto `/tmp/rev-codice`; Python 3.13.18; al più 2 processi.

| Passo della skill | Come è andato |
| --- | --- |
| Script `bin/` | girati su un clone in `/tmp`: `gstack-gate-diff`, `gstack-review-precision select` e `gate`, `gstack-banned-terms`, `gstack-state-matrix detect`. `gate-diff` ha scritto il suo elenco in `/root/.gstack` (fuori dal repo) |
| `gstack-approval-classes` | non ha controllato niente: vuole una base `origin/...`, qui la base è un commit |
| Avvio, telemetria, registro (`skill-start`, `review-log`, `learnings`) | non eseguiti: scrivono fuori dal rapporto. Questo file è il registro |
| Aggiornamento della base (`git fetch`) | non fatto, per non toccare il repo |
| Specialisti e controllo dei casi limite | fatti da me uno dopo l'altro, come chiesto: **non sono agenti indipendenti** |
| Revisore esterno (Codex) | non installato: copertura mancante |
| Commenti dei bot, coda delle versioni, ricerca web | non applicabili: nessuna PR, nessun file VERSION; nessun rilievo dipende da una fonte esterna |
| Correzioni (Step 5) | non fatte, per ordine. Sotto ogni rilievo c'è la raccomandazione ("deciso da Claude, da rivedere") |

**Scope Check: CLEAN.** Il piano (`PIANO-v4.md` r. 302) chiede due Vcycle in volo, doppia copia e consegna "valore per
valore": le prime due ci sono, la terza è diventata "a lotti", ed è scritto nel contratto (§5.1). Diff letto per intero.

**Gate edits:** 2 elencati, 2 letti, 0 rilievi (due `# noqa`, in `guasti_v4.py` r. 100 e `modello_v4.py` r. 17: non
spengono nessuna prova).

## Rilievi ALTI

### A1. Guasti veri che le prove non vedono, e uno dei 38 fa il contrario del suo nome
`guasti_v4.py` r. 55; contratto r. 18 ("38 guasti messi apposta (uno per regola), 38 presi").

Ho messo guasti miei con la stessa macchina di `guasti_v4.py` (tutte le prove, 120 programmi). Il controllo senza guasti passa.
**Questi 9 rompono una regola e passano tutte le prove:**

| Regola | Guasto | Esito |
| --- | --- | --- |
| §5.2, apertura della fermata | `return self.j >= k + voli - 2` → `return True` | NON PRESO |
| §5.4, credito Q | `_pieno` torna sempre `False` | NON PRESO |
| §5.3, pausa minima | `hmax = NX + NY - 3` | NON PRESO |
| §5.4, scadenza di stato | tolto X (`fine <= vcpl + scadenza`) | NON PRESO |
| §2.2, `SEND` nell'ultimo stadio | t + L + h invece di t + L + h + 1 | NON PRESO |
| §3, latenza di `XRCV` | valore visibile a t + L − 1 | NON PRESO |
| v2 §2, latenza di `LLD` | valore visibile a t + L − 1 | NON PRESO |
| §6, registri larghi | `leggi_registro` non sposta le parole alte | NON PRESO |
| §8, ingressi larghi | si manda sempre la parola 0 | NON PRESO |

- **Il guasto "credito mai esaurito né controllato"** sostituisce `return any(... and` con `return all(True or ...`. Il
  risultato è sempre `True`: la macchina si mette in pausa per sempre e risulta "bloccata". Quindi prova il contrario, e
  il credito tolto davvero non lo vede nessuno. Nel modello sano la regola funziona: su 20 + 300 programmi tentati,
  70.489 pause per credito e mai più di Q lotti in viaggio.
- **Il guasto "vite oltre II in registri singoli"** (r. 59) è preso solo da un contatore (`temporanei in doppia copia`).
  Così com'è non produce nessun programma sbagliato (194 entrano, 46 no, 0 errori). Scritto bene, togliendo anche il
  `raise NonSta`, sbagliano 84 programmi su 240: la doppia copia serve davvero, ma quel guasto non lo dimostra.
- **`prova_pausa_minima`** scrive `hmax` a mano (`prove_v4.py` r. 309) e non passa da `_pausa`: non controlla la formula
  del modello. Il valore del contratto è però giusto: con `NX + NY - 3` il mio fuzz trova 21 scontri che senza pausa non ci sono.
- Tutte le prove usano registri e ingressi da 16 bit.

Perché ALTO: questo modello farà da riferimento per l'RTL (§10), e un errore in quelle regole oggi passerebbe. Le regole
nel modello sono giuste adesso: manca la prova.

**Raccomandazione:** riscrivere i due guasti e aggiungere le prove qui sotto. Le ho scritte e provate: passano sul
modello sano e ognuna fallisce sul suo guasto (8 su 9).
- `LLD` a 0 e lettura a 2, e lo stesso per `XRCV`, con L = 3 → "scrittura in volo";
- `SEND` con h = 1, `u` = 1, a 16, con VCPL 20 → "ultimo stadio dopo la fine";
- lotto di stato con `XSEND` a 9, `u` = 1, scadenza 12 → "scadenza prima dell'arrivo" (33 > 32);
- in `spedisci`, mai più di Q lotti in viaggio;
- registro e ingresso da 32 bit;
- `p.hmax == 3` sul toro 3 × 2 e `_pausa` che dura 3 cicli.

Per l'apertura della fermata non basta una prova. Il modello tiene le fermate in un dizionario senza limite
(`self.fermate`), quindi la regola lì non ha effetto: o si modella il posto vero, o il contratto dice che non è provata.

### A2. Il modello ha perso i controlli sui valori che la v2 chiede
`modello_v4.py` r. 508 (`_valore`), r. 225 (`init`), r. 479 (ingressi).

Il contratto (r. 7-8) dice che la "forma dei valori" resta quella della v2. La v2 (`ISA.md` §6) dice: "Il modello lo
controlla quando legge un nome: un bit acceso sopra w è un errore". Il modello v4 non lo fa.

| Caso | Modello v2 (fase 3) | Modello v4 |
| --- | --- | --- |
| registro da 4 bit scritto con 0xFFFF, poi letto per nome | `ErroreModello`: "bit accesi sopra la larghezza 4" | torna **65535**, nessun errore |
| ingresso da 4 bit con valore 0xFFFF | c'è il controllo (`modello_rif.py` r. 315) | arriva **0xffff** al core |
| valore iniziale 70000 in un registro da 16 bit | non provato | accettato, il registro contiene **70000** |

Perché ALTO: è una regola scritta, il modello di prima la controllava e questo tace. Serve a scoprire una maschera
dimenticata dal compilatore. Le prove non se ne accorgono perché tutto è largo 16 bit.

**Raccomandazione:** rimettere i tre controlli e provare con larghezze non multiple di 16.

## Rilievi MEDI

### M1. Una costante nella zona doppia si può sovrascrivere, e cambia da sola
`modello_v4.py` r. 94 e 152; contratto §2.5.
Il controllo confronta i **nomi**, ma nella zona doppia conta il registro **fisico**. Due programmi accettati senza errori:
- costante r10 = 7 e un `SET` sul nome 11: il fisico r10 passa da 7 a **99** già alla prima corsa;
- V = 1, costante r10 = 7 copiata in un registro a ogni Vcycle: si legge **7, 0, 7, 0**.

Il contratto non dice che le costanti devono stare fuori dalle zone doppie. **Raccomandazione:** scriverlo in §2.5 e rifiutarle nel controllo del programma.

### M2. Il riporto di un registro di stato si perde nella fotografia
Contratto §2.5, §6.3 e §6.4; `modello_v4.py` r. 516 e 534.
§2.5 permette di passare un valore al Vcycle dopo attraverso un posto di architettura, e ogni registro ha anche il
riporto C. La fotografia salva solo il valore e il deposito mette C = 0. Prova: `ADD` scrive lo stato, al Vcycle dopo
`GETC` ne legge il riporto. Uscita del Vcycle 1: **1** senza fotografia, **0** dopo fotografia e ripristino.
Il compilatore di prova non lo mostra perché scrive lo stato sempre con `OR` o `SEND`, che danno C = 0.
**Raccomandazione:** una riga in §2.5, "il C di un posto di architettura non si legge", e il controllo nel modello.

### M3. La spiegazione dei 50 programmi che non entrano è sbagliata
Contratto r. 30: "due registri singoli che si scambiano il valore ... chiedono un temporaneo che lui non mette".
- In tutti e 50 il ciclo più corto è di **una sola istruzione**: un registro singolo che **tiene il proprio valore** (`r2 <= r2`).
  Gli scambi puri non sono la causa: 80 programmi che ne contengono uno entrano.
- La causa è `genera_v4.py` r. 283: mette un vincolo da un'istruzione a sé stessa. Leggere e riscrivere lo stesso
  registro con la stessa istruzione è permesso (v2 §2).
- Con `(q is not w) and` davanti a quell'`append` entrano **860 programmi su 860**, tutti giusti (18.479 Vcycle).

**Raccomandazione:** correggere la riga, rifare le uscite e togliere la frase.

### M4. I lotti di fermata non sono controllati abbastanza
`modello_v4.py` r. 190 e 208; contratto §5.1 ("la parola della fermata di k"), §5.4 ("Non può bloccarsi") e r. 19-20.
Tre programmi accettati dal controllo del programma:
- due FPGA che ricevono la fermata da due caselle diverse della stessa FPGA, con valori diversi → **"macchina bloccata"**;
- ogni FPGA con la sua fermata, valori diversi → **"FPGA non ferme insieme"** (r. 413). Quindi non è vero che i 4
  controlli non visti "scattano solo se è rotto il modello stesso";
- un lotto di fermata con dei `posti`, e un `XRCV` che ne legge uno: la corsa finisce **senza errore**, ma quel posto non
  lo riempie nessuno.

**Raccomandazione:** tutti i lotti di fermata devono avere la stessa FPGA e la stessa casella, e niente `posti`; correggere la frase a r. 19-20.

## Rilievi BASSI

- **B1. "Se non vale, la corsa si bloccherebbe"** (contratto r. 197) non è sempre vero. Dei 37 programmi non reattivi della
  prova se ne bloccano 20; gli altri **17 vanno fino in fondo**, con ritardo 1 e con ritardo 300. Il controllo è prudente
  ed è giusto tenerlo: va scritto "potrebbe bloccarsi".
- **B2. `leggi_memoria` a motore acceso non segnala niente** (r. 530), contro §6.1. Chiamata dall'host durante una corsa torna
  i valori; `leggi_registro` e `scrivi_registro` danno errore.
- **B3. Un temporaneo che porta un valore al Vcycle dopo non viene segnalato** (vietato da §2.5). Lo stesso programma, 6 Vcycle:
  **7** in una corsa sola, **12** in sei corse. L'intestazione del modello (r. 8) dice "Ogni regola stretta violata è un
  `ErroreV4`, mai un risultato sbagliato in silenzio": va detto quali regole non controlla.
- **B4. Documenti malformati.** Registro iniziale 5000 → `IndexError`; scadenza mancante → `KeyError`, invece di `ErroreV4`.
  Accettati senza errore: due registri RTL nello stesso posto (scrivo 1 nel primo e 2 nel secondo, il primo legge 2), e
  una mappa dei nomi senza le cassette di un registro (§6.3 dice che "li elenca tutti").

**Nota facoltativa (non conta):** variabili mai lette `scambi_core` e `posti_stato` in `genera_v4.py`, `usati` in `prove_v4.py`.

## Specialisti

| Specialista | Esito |
| --- | --- |
| testing | A1, M3 |
| api-contract (qui: contratto contro modello) | A2, M1, M2, M4, B1, B2 |
| cross-cutting | M2 (riporto e fotografia), M4 |
| maintainability, simplification | nota facoltativa |
| security | nessun rilievo: niente rete né ingressi esterni; `exec` gira solo sui sorgenti del repo |
| performance | nessun rilievo: prove in 29 s, come scritto in `LEGGIMI.md` |
| state-machines | `SCOPE_STATE_MACHINE=false`: nessuna macchina di approvazioni nel diff |
| data-migration, design | non applicabili: nessun database, nessuna interfaccia (la lista del design non l'ho letta) |
| casi limite (fatto da me) | B3, B4 |

## Cosa ho controllato e regge

- **Uscite salvate:** `prove.txt` e `conti.txt` identici, byte per byte. Dei 38 guasti, stesso esito e stesso motivo; dei 51 controlli, 47 visti e gli stessi 4 non visti.
- **Numeri del contratto:** 810 programmi (373 + 437), 860 tentati, 17.386 Vcycle, 59 programmi sbagliati, 51 controlli;
  §9 uguale a `conti.txt`, Python e awk uguali; i dati di partenza sono in `RISULTATI-A2.md`; le somme di §10 tornano (12,5 g e 5,5 g).
- **Interprete e modello usano la stessa funzione `alu`**, ma non è un buco: `prova_alu` la confronta con il modello v2 della fase 3, scritto a parte.
- **Il risultato non dipende dai ritardi (§2.1, §5.3):** programmi a caso scritti in istruzioni, senza il loro compilatore.
  9.866 validi (4.008 con V = 2, 2.390 con lotti), 29.598 confronti di registri, riporti, memorie e cassette, oltre 1,5 milioni di pause: zero differenze.
- **Durata N + V − 1 periodi (§2.6):** misurata per N = 1, 2, 5 e V = 1, 2.
- **Altri guasti miei, presi:** pausa di un ciclo, X tolto dalla fermata, L tolto dalle scadenze, deposito con C = 1, rete prima
  y poi x, `LLD` con `LST` in volo un ciclo prima, costante non protetta, copia sbagliata con V = 1.

## Cosa non ho controllato

- Le due fonti esterne citate nel contratto (arXiv 2301.09413 e Lotus) e le stime di §10: non sono nel codice.
- Il comportamento su chip veri: come dice il contratto, serve il compilatore vero.

## Per arrivare a PULITO

Bastano A1 e A2: due guasti riscritti, le prove già pronte qui sopra e tre controlli rimessi nel modello. I medi sono una
riga di codice (M3) o una riga di contratto con il suo controllo (M1, M2, M4). Nessun rilievo tocca l'idea della v4.
