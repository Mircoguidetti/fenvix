# gstack review (full, --all-specialists): legalizzazione (`fase2/compilatore/`)

- Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`, 16/12/2026 (sessione
  `409-1797391498-be4b8717`). Diff `0b6e3e2..e3c8d97` (codice `legalizza.py`, `in_fila.py`, `conta_legalizza.py`,
  prove, piano e risultati).
- 10 specialisti (testing, api-contract, maintainability, simplification, performance, security, data-migration,
  design, state-machines, cross-cutting) in tre agenti, più l'audit dei casi limite. Codex non installato: il revisore
  esterno di CLAUDE.md è un'istanza nuova di Claude (solo file e domanda).
- Approvazioni dentro la skill: *deciso da Claude, da rivedere*; nessuna rientra nei casi 1-5.

## Giro 1
Pre-Landing Review: **0 CRITICAL** (nessun risultato sbagliato in silenzio: 4.300 + 5.200 circuiti casuali dei
revisori, 0 differenze). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 3 BASSI (6.300 circuiti casuali e
Rocket interi con un suo valutatore, 0 differenze).

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | testing | `test_casi_fase1.py` trasformava ogni `ErroreInFila` in "saltato" ed usciva con 0 | salta solo "più di 2.048 registri" e fallisce se i saltati non sono `['F_LARGO']` |
| 2 | testing | L11-bis (memoria oltre 32.768 parole) senza prova | prova con 5 memorie al confine; guasto nuovo, preso |
| 3 | testing | nessuna memoria con P = 2^wA − 1 | caso (16, 7, 3) e (1, 1, 1); guasto nuovo, preso |
| 4 | audit | due memorie insieme oltre 32.768 parole: `in_fila` le passava al modello | `ErroreInFila` |
| 5 | api-contract + cross-cutting + esterno | L13 diceva "nient'altro", il codice piega di più (tutto esatto) | L13 elenca tutte le piegature |
| 6 | cross-cutting + esterno | 35.296 / 35.293 nello stesso piano | spiegato (conversione vecchia con la memoria esterna da 256 MB) |
| 7 | cross-cutting | L5 parlava di `GETC`, il codice porta il riporto con `ADDC` | testo corretto |
| 8 | esterno | L1 prometteva maschere per `repl` e `xor` con costante, che non servono | testo corretto (servono per `extract`) |
| 9 | esterno | L7 confondeva "s ≥ w" con "un bit da ⌈log2 w⌉ in su" | testo corretto (w ≤ s < 2^J lo fanno gli stadi) |
| 10 | maintainability + cross-cutting | `RIPORTO` mai usata; commento di `in_fila` superato; "valori" contava quelli tolti | tolta; commento corretto; conteggio dei valori vivi |
| 11 | simplification (advisory) | catena `ADD`/`ADDC` scritta 4 volte | **non fatto**, *deciso da Claude, da rivedere*: 6 righe in meno, ma rompe 2 guasti di `test_guasti_legalizza.py` |
| 12 | performance | 1,4 GB in più a 1,52 milioni di operazioni (tabella `_cse`) | **non fatto**, *deciso da Claude, da rivedere*: sta nei 10,7 GB; si guarda quando divisione e ordine girano nello stesso processo (Rocket a 64 core) |
| — | security, data-migration, design, state-machines | NO FINDINGS | — |

Dopo le correzioni (MISURATO, `risultati/legalizzazione.txt`): 7 prove (601 programmi), 27 guasti tutti presi,
33 casi della fase 1 uguali (F_LARGO saltato, atteso). Le correzioni vanno a un revisore nuovo (giro 2).

## Giro 2 (passata completa sulle correzioni `e3c8d97..b8230cd`, 10 specialisti + audit, e revisore esterno nuovo)
Pre-Landing Review: **0 CRITICAL**, 4 INFORMATIONAL. Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 1 MEDIO,
2 BASSI (25.000 circuiti casuali suoi, 0 differenze; memorie al confine eseguite, uguali).

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | esterno MEDIO + testing | 7 piegature di costanti (`FSHR`, `SRA`, `SLICE`, `SLTU`, `AND` di costanti, `MUX` con rami uguali, `LST` con abilitazione 0) si potevano rompere senza che una prova lo vedesse | prova nuova con 1.500 circuiti a caso salvata in `test_legalizza.py`; 12 guasti nuovi sulle piegature, tutti presi (39 in tutto) |
| 2 | esterno BASSO | L13 non elencava `SLTU` di costanti, `AND`/`OR`/`XOR`/`SEQ` di costanti, `memw` con abilitazione 0 | L13 completo |
| 3 | esterno BASSO + testing | il piano metteva le memorie al confine fra i programmi eseguiti, ma la prova controlla solo accetta/rifiuta | testo corretto |
| 4 | testing | il controllo di `in_fila` sulle memorie insieme oltre 32.768 parole senza prova | prova nuova |
| 5 | maintainability | due righe oltre 120 caratteri | spezzate |
| — | gli altri specialisti | NO FINDINGS | — |

Dopo le correzioni (MISURATO, `risultati/legalizzazione.txt`): 8 prove (2.101 programmi), 39 guasti tutti presi,
33 casi della fase 1 uguali (F_LARGO saltato, atteso). Le correzioni vanno a un revisore nuovo (giro 3).

## Giro 3 (passata completa sulle correzioni `b8230cd..ccb1903`, specialisti + revisore esterno nuovo)
Pre-Landing Review: **0 CRITICAL**, 2 INFORMATIONAL. Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO.
Tutti e due hanno contato 2.102 chiamate a `confronta` (2.101 + quella che deve fallire) e messo guasti propri sulle
piegature senza guasto salvato: tutti presi dalle prove.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | esterno BASSO + specialisti | L13 diceva "ognuna ha un guasto", ma 9 piegature non lo avevano | 13 guasti nuovi, 52 in tutto, tutti presi |
| 2 | specialisti | righe oltre 120 caratteri in `test_guasti_legalizza.py` | spezzate (0 righe lunghe nel Python) |

Scoperto correggendo: `SHL`/`SRA` di 0 posizioni e `SLICE` da 0 a 16 bit non sono mai raggiunti (MISURATO,
`test/piegature_raggiunte.py`: 0 chiamate; i chiamanti passano 1-15 posizioni). Restano come difesa, scritto in L13.
Le righe lunghe nei `.md` (tabelle e testo) restano: stile, nessun effetto. Le correzioni vanno al giro 4.

## Giro 4 (passata completa sulle correzioni `ccb1903..2856f20`, specialisti + revisore esterno nuovo)
Pre-Landing Review: **NO FINDINGS** (0 CRITICAL, 0 INFORMATIONAL). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI,
0 MEDI, 1 BASSO. Tutti e due hanno confermato, leggendo i chiamanti, che `SHL`/`SRA` di 0 e `SLICE` intera non sono
raggiungibili.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | esterno BASSO | `x and x` e `x or x` non avevano un guasto proprio: i guasti salvati cambiano `return b` in `return a`, uguali quando a == b | 2 guasti nuovi che separano il caso a == b, presi (54 in tutto) |

Nota del giro 3 chiarita: i 13 guasti del giro 3 coprono le 9 piegature segnalate più 4 punti vicini (riuso, `SHR`
di 0, `MUX` con condizione costante, `SEQ x x`). Le correzioni vanno al giro 5.

## Giro 5 (passata completa sulle correzioni `2856f20..ee01817`, specialisti + revisore esterno nuovo)
Pre-Landing Review: **NO FINDINGS**. Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | esterno BASSO | `AND` con 0 a sinistra e `OR` con 1...1 a sinistra: il guasto salvato separava solo il lato destro | 2 guasti che separano il lato sinistro, presi |

Per chiudere la serie, controllo di tutte le condizioni con `or` in `legalizza.py` (`grep " or "`, 7 righe): ogni
lato di ogni condizione ha ora un guasto che lo separa, compreso il salto dei prodotti parziali con parola 0 (L5,
2 guasti nuovi, presi). 58 guasti in tutto, tutti presi. Le correzioni vanno al giro 6.

## Giro 6 (passata completa sulle correzioni `ee01817..e070a31`, specialisti + revisore esterno nuovo)
Pre-Landing Review: 0 CRITICAL, 1 INFORMATIONAL. Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 1 MEDIO, 0 BASSI.
Tutti e due: la frase del giro 5 "ogni lato di ogni condizione con `or` ha un guasto" era vera per 5 righe su 7, non
per la riga della piegatura delle costanti né per il lato destro della pulizia dei valori inutili (`d['rd'] in vivi`).

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | esterno MEDIO + specialisti | piegatura delle costanti: togliere la piegatura non era preso (è solo ottimizzazione: il risultato resta giusto) | prova nuova in `prova_costanti` che conta le istruzioni (solo `SET` e la copia); guasti "operazioni di costanti non piegate", "piegata male solo con argomenti costanti", "const piegata male", presi |
| 2 | esterno MEDIO | pulizia dei valori inutili: il lato `d['rd'] in vivi` senza guasto | guasto "valori usati tolti come inutili", preso |

Il controllo `nome != 'memr'` sulla stessa riga non si può separare: una memoria non è mai fra le costanti (solo
`legalizza.py:349` scrive `self.costante`, e solo per risultati di operazioni). Scritto in L13. Ora la frase del giro 5
vale per tutte e 7 le righe, tranne quel controllo di difesa. 62 guasti, tutti presi. Le correzioni vanno al giro 7.

## Giro 7 (passata completa sulle correzioni `e070a31..8635bdb`, specialisti + revisore esterno nuovo)
Pre-Landing Review: 0 CRITICAL, 1 INFORMATIONAL. Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO.
Il revisore ha confermato con un guasto che il controllo `nome != 'memr'` non si può separare (tutte le prove passano
senza) e ha spiegato perché: gli id delle memorie non sono mai fra le costanti.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | esterno BASSO | "Cosa ha verificato" diceva 2.101 programmi; con la prova nuova sono 2.117 (contati) | corretto |
| 2 | specialisti | anche il controllo `args` sulla stessa riga non ha guasto (l'unica operazione senza argomenti è `const`) | scritto in L13 come difesa |
| 3 | specialisti, nota | la prova sui conteggi accettava qualsiasi `OR` | ora accetta solo la copia (`OR` di un valore con sé stesso) |

Provato e lasciato: un `OR` di costanti non piegato a livello di FNX-IR non arriva mai a `self.OR`, perché la riga 347
lo piega prima; a livello di parola il guasto "OR di costanti" c'era già ed è preso.

## Giro 8 (passata completa sulle correzioni `8635bdb..95f3b00`, specialisti + revisore esterno nuovo)
Pre-Landing Review: **NO FINDINGS**. Revisore esterno: **PULITO**, 0 rilievi di nessun voto. Tutti e due hanno contato
2.117 programmi più quello che deve fallire, e hanno confermato che il controllo `args` resta senza guasto per il
motivo scritto (solo `const` è senza argomenti; `concat` vuoto è rifiutato da `fnx.py`).

**Review della legalizzazione chiusa.** Riepilogo: 8 passate gstack (0 CRITICAL in tutte), 8 giri del revisore esterno
tutti PULITI (rilievi per giro: 1) 3 BASSI; 2) 1 MEDIO, 2 BASSI; 3) 1 BASSO; 4) 1 BASSO; 5) 1 BASSO; 6) 1 MEDIO;
7) 1 BASSO; 8) nessuno), tutti corretti.
