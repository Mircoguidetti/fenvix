# Revisione del codice dell'ISA v4, giro 7: modello, prove, guasti, conti (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO. Nessuna correzione applicata.

In breve:
- **Tutti i rilievi del giro 6 sono corretti.** Le correzioni del testo e dell'host reggono.
- **M1: il modello non controlla che un'uscita mandata all'host sia quella giusta.** Il lotto può portare un valore e il registro un altro, senza
  errore. Il buco c'era già, ma la correzione del giro 6 (un'uscita può fare da temporaneo) ne apre un caso in più.
- **Il modello non rifiuta più niente di quello che il compilatore di oggi produce:** 930 programmi su 930 accettati e giusti.
- I numeri del testo tornano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** quello che sotto ha un risultato, con comandi eseguiti su una copia di `5f0b9a76` (per questi file uguale a `3eef0dac`).
- **NON verificato:** le fonti esterne (arXiv 2301.09413, Lotus), i giorni di §10, RTL e chip veri, il compilatore vero con V = 2 o con più FPGA.
- `guasti_v4.py` non l'ho rifatto per intero (chiesto dal mandato): ho rifatto i 6 guasti nuovi e controllato l'uscita salvata contro il codice.
- La divisione fra i core del compilatore vero l'ho fatta a caso, perché KaHyPar qui non c'è.
- Dei rapporti `13` e `13b` di questo giro ho visto solo il nome.

## Rilievo MEDIO

### M1. Un'uscita a flusso diversa dal suo registro passa senza errore
`modello_v4.py` r. 696 (fine di `corsa`, dove manca il controllo); contratto §5.1, tabella dei lotti: "`uscita` | FPGA | host | O(k)"; §2.4: "conta l'ultima scrittura".

O(k) si legge in due modi: dal lotto durante la corsa, dal registro a motore fermo (§6). Per il contratto è lo stesso valore. Il modello non li confronta
mai. Per lo stato invece lo fa: `leggi_registro` confronta padrone, copie e cassette.

**Prova** (un core, VCPL 20, L 3, uscita `o` in r620): `SET r620 = 40` al ciclo 1, `XSEND r620` al ciclo 4, `ADD r620 = r620 + 1` al ciclo 5, `corsa(3)`.

| Modello | V | Uscita a flusso | Uscita da fermo | Errore |
| --- | --- | --- | --- | --- |
| di oggi | 1 e 2 | **40** a ogni Vcycle | **41** | nessuno |
| prima di `3eef0dac` | 1 | — | — | sì: "due volte nello stesso Vcycle" |
| con la correzione qui sotto | 1 e 2 | — | — | sì: "l'uscita a flusso non vale come il registro" |

Il caso più semplice c'era anche prima: se l'`XSEND` manda un altro registro (che vale 1), il flusso dà 1 e il registro 41, con il modello vecchio e con quello nuovo.

**Le prove del progetto ci cascano.** Con il controllo acceso, 5 prove scritte a mano falliscono, perché mandano all'host un valore diverso da quello del
registro: `prova_fra_corse`, `prova_basta`, `prova_rallenta`, `prova_pausa_minima`, `prova_host_bloccato`. Nessuno se n'era accorto.

**Ho provato a smentirlo:**
- forse lo dichiara già il testo. No: contratto r. 32 e intestazione del modello r. 8 dicono che la sola regola controllata a metà è lo stadio della `LUT`;
- forse le prove a caso lo vedono. Sì, ma solo perché confrontano flusso e registro con l'interprete RTL. Il modello da solo tace.

**Perché MEDIO e non ALTO:** ci vuole un errore del compilatore, e il confronto con l'RTL lo trova; oggi nessun programma del compilatore di prova lo
fa (`prova_caso`, `prova_banco` e `prova_rete` passano con il controllo acceso). **Perché non BASSO:** non è una prova che manca, è una regola scritta che il modello non fa rispettare. È lo stesso voto di `04` M4 (uscite a flusso senza il
controllo sulla larghezza).

**Correzione**, prima di r. 696:
```python
for (n, q), v in self.uscite.get(fine - 1, {}).items():     # §5.1: il lotto porta O(k), quello che resta nel registro
    esige(self.leggi_uscita(n) >> 16 * q & M16 == v, f'{n}: l\'uscita a flusso non vale come il registro (§5.1)')
```
- Nelle 5 prove il valore iniziale dell'uscita diventa quello che si manda: `[620, 1]` (r. 674, 688, 1001), `[610, 1], [611, 2]` (r. 788), `[600, 1]` in `prova_pausa_minima`.
- Fra le prove, il programma qui sopra: deve essere rifiutato, con V = 1 e V = 2. In `guasti_v4.py`, il controllo tolto si prova già da solo (i controlli diventano 100).

Provata in copia: `prove_v4.py` intero dà la stessa uscita di `risultati/prove.txt`, e 180 programmi su 180 del compilatore vero passano ancora.

## Rilievo BASSO

### B1. Nove regole si possono rompere senza che una prova se ne accorga
Il modello di oggi è giusto in tutti e nove i casi. Ogni prova è stata eseguita: passa sul modello sano e fallisce sul suo guasto.

| Regola | Guasto non preso | Prova che lo prende |
| --- | --- | --- |
| §2.4, l'uscita può fare da temporaneo | rifiutata se il posto è **doppio** | uscita in r20: `SET` 40 poi `ADD` 1. V = 1 (r20, r20) e V = 2 (r20, r20 con `u` = 0; r20, r21 nei due stadi): vale 41 |
| §2.4, lo stesso | rifiutata se la scrive un **`SEND`** | uscita in r2000 del core 1, due `SEND` ai cicli 4 e 9: conta il secondo |
| §2.5, una costante non si scrive | una `LUT` può scriverla | `LUT` in r600 che sta in `init`: "scrive la costante" |
| §8, pezzi | rifiutato il pezzo che arriva all'ultimo bit | 16 pezzi da 1 bit in un registro da 16: accettati. È quello che fa A2 |
| §8, memorie | rifiutate due memorie attaccate, se quella più alta è scritta prima | basi 4 e 0, 4 voci l'una: accettate |
| v2 §6, le copie valgono come il padrone | guardata solo la prima copia | due copie, sbagliata la seconda: "una copia non vale" |
| §1, Rnd | Rnd = Rn rifiutato | Rnd = Rn = 256: accettato |
| §1, tetto di Cp | Cp = 2.048 rifiutato | accettato |
| §2.6, maschera | 0xFFFF rifiutata | con la parola a 1 il motore si ferma a 1 |

Le prime due contano di più: sono la metà non provata della correzione del giro 6, che usa solo un posto singolo scritto dalla pipeline.
**Correzione:** le nove righe fra le prove, i nove guasti in `guasti_v4.py`.

## Rilievi del giro 6, uno per uno

"Guasto" = guasto nuovo di `guasti_v4.py`, rifatto oggi e preso (6 su 6).

| Rilievo | Stato | Prova |
| --- | --- | --- |
| `11` M1 e `12` M1: "una volta sola" anche per le uscite | corretto; resta un caso aperto, **M1** | §2.4 e r. 239; guasto. 930 programmi veri su 930 accettati, 0 differenze su 5.448 programmi a caso (sotto) |
| `11` B1 e `12` B1: parole vecchie anche quando la corsa finisce per N | corretto | §5.5: "Alla fine di ogni corsa, per la fermata o per N"; il modello lo faceva già |
| `11` B2: il motore riparte se l'host riprende | corretto | §2.6. Rifatto: l'host smette al gruppo 4 e poi riprende (almeno 459 cicli in più), 56 programmi su 56 giusti |
| `11` B3: 1,42 e non 1,39 | corretto | §5.5. Rifatto: N = 40 dà 1,388, N = 300 dà 1,418; limite 1,422 |
| `11` B4: `LST` di un altro core, due `SEND` | corretto | due prove, due guasti |
| `11b` B1: ordine delle parole e numero del lotto | corretto | §5.1. Con le parole di un ingresso in ordine inverso le prove falliscono |
| `12` B2: cinque regole senza prova | corretto | cinque prove e cinque guasti (due in comune con `11` B4) |
| Note di `12`: `prova_stimoli` a vuoto, messaggio "300 s" | corrette | ora chiede più di 30 casi (sono 99); il messaggio non dice più i secondi |

**Errori nuovi portati dalle correzioni:** solo il caso in più di M1.

## Le domande del compito

**Il modello fa rispettare ogni regola?** Sì, tranne M1 e la `LUT`, già dichiarata. Programmi a caso scritti istruzione per istruzione, con un generatore scritto da
me in questo giro: 5.448 accettati (4.034 con V = 1, 1.414 con V = 2), 5.163 con un'uscita scritta più volte (1.354 con V = 2). Ognuno rifatto 7 volte: corsa intera (due volte), divisa a caso, veleno, fotografia in
una macchina nuova, clock fermo, maschera. 38.136 confronti di stato e uscite: **0** differenze, e nessun errore che compare in un modo e non in un altro. La prova è
sensibile: senza il controllo su S(k) dà 827 differenze, senza la regola del posto singolo 339. Le `LUT` non ci sono.

**Rifiuta programmi giusti?** Non ne ho trovati. 310 circuiti di `test_legalizza.py` (semi 700-759 e 1000-1249) a k = 1, 2, 4, compilati con `compila_v2.py`: 930 programmi, V = 1. Questa volta
gli ingressi entrano **a flusso** (`XRCV` messi davanti) e le uscite escono **a flusso** (`XSEND` in fondo): **930 accettati, 930 uguali** all'interprete della fase 1 su 5.580
Vcycle, con pause, ritardi e veleno. Gli zeri li ho messi io in `init`, come chiede §2.5. Uscite sullo stesso posto di uno stato, che §8 vieta: 0 su 3.720.

**Le prove prendono i guasti che contano?** Quasi sempre. **36 guasti nuovi miei: 25 presi, 11 no.** Nove sono B1. Due non cambiano il risultato: S(0) scritto in
tutte e due le copie della cassetta, e il credito che torna subito (§5.4 ammette qualunque ritardo). Un altro guasto, scritto male, non è contato: l'ho riscritto ed è preso.
Fra i presi: parole della fermata non dimenticate all'avvio, scadenza più tarda invece della prima nella regola dell'host reattivo, `SEND` o `XSEND` non annullati nel
primo periodo, derivati rifatti prima delle memorie, uscite ripristinate nella copia di j, stato doppio scritto due volte.

**I numeri del testo tornano?** Sì. `prove.txt` rifatto: identico, 62 s. `conti.txt` rifatto in Python e in awk: identico. 131 righe "PRESO" su 131, nessuna "NON FINISCE". 99 controlli nel
modello = 90 visti + 2 che non finiscono + 7 non visti, e le 9 righe citate sono quelle giuste. 164 usi sbagliati, 856 (398 + 458), 457, 19.075, 242, 172, 321, 142, 116, 96, 22, 20 e
17 su 86: uguali alle uscite. La riga del giro 6 in §14 è uguale ai tre rapporti.

## Skill e passaggi

Skill gstack `review` 1.0.0, full review con `--all-specialists`. Bersaglio: `3eef0dac` contro il commit prima, più i file interi. Copia e programmi in `/tmp/rev7-codice` (i miei
in `mio/`: spariscono con la macchina, per questo i casi sono descritti sopra).

| Passo | Come è andato |
| --- | --- |
| Script `bin/` | su un clone in `/tmp`, stato in `/tmp`: `gstack-gate-diff` (0 elencati), `gstack-review-precision select` (10 specialisti), `gstack-state-matrix detect` (`false`), `gstack-banned-terms` (nessuna lista). `gstack-approval-classes` non eseguito |
| Avvio, telemetria, configurazione, registro, `learnings`, `git fetch` | non eseguiti, per ordine |
| Specialisti e casi limite | fatti da me uno dopo l'altro: **non sono agenti indipendenti** |
| Revisore esterno | gira a parte; Codex non usato: copertura mancante qui |
| Commenti dei bot, coda versioni, ricerca web, piano legato al ramo | non fatti o non applicabili: nessuna PR, nessun rilievo dipende da una fonte esterna |
| `gstack-review-precision gate` | non serve: zero critici |
| Correzioni (Step 5) | non fatte nel repo, per ordine; quella di M1 provata in copia. Le raccomandazioni sono "decise da Claude, da rivedere" |

`Pre-Landing Review: 2 issues (0 critical, 2 informational)`. **Scope Check: CLEAN**: il commit fa quello che dice.
**Gate edits:** nessuno segnalato dallo strumento. Letti a mano: la regola allargata alle uscite è voluta (`11` M1, `12` M1); in `prova_fermi` la corsa a flusso passa da 2 a 1 Vcycle, ed è più severa.

| Specialista | Esito |
| --- | --- |
| testing | B1; 5 prove che mandano un'uscita diversa dal registro (M1) |
| api-contract (contratto contro modello) | M1 |
| cross-cutting (regola allargata, chi la usa) | M1 |
| data-migration (fotografia e ripristino) | nessun rilievo |
| maintainability | l'intestazione del modello r. 8 ("una sola è controllata a metà") torna vera con la correzione di M1 |
| simplification, codice in comune | niente da togliere o da unire |
| security | nessun rilievo: niente rete né dati esterni; `exec` gira solo sui sorgenti del repo |
| performance | nessun rilievo |
| state-machines, design | non applicabili: nessuna macchina di approvazioni, nessuna interfaccia |
| casi limite | host che si ferma e riprende, maschera piena, posti ai limiti: B1 |

## Per chiudere

Il giro è pulito. M1 sono due righe nel modello, cinque valori nelle prove e una prova nuova; B1 sono nove prove. Le correzioni ripassano da un revisore nuovo.
