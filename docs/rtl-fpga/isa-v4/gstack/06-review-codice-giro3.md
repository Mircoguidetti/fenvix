# Revisione del codice dell'ISA v4, giro 3: modello, prove, guasti, conti (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 5 MEDI, 4 BASSI. Nessuna correzione applicata.

In breve:
- **Tutti i 12 rilievi del giro 2 sono corretti**, rifatti uno per uno.
- **Nessun errore trovato nel comportamento della macchina** (corse, lotti, credito, fermata, ripartenza): 26.332 programmi
  di soli lotti a caso, 105.328 corse, zero errori e zero blocchi.
- **I rilievi nuovi** sono quattro regole che le prove non difendono, tre casi in cui il modello tace, un parametro delle
  prove che la v2 vieta e una frase sbagliata sul credito.
- **I numeri del contratto tornano**, ma quelli sui controlli tolti (84, 77, 7) non stanno in nessuna uscita salvata.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** tutto quello che è scritto sotto con un risultato, con comandi eseguiti su una copia uguale ai file del repo (`cmp`).
- **NON verificato:** le due fonti esterne (arXiv 2301.09413, Lotus), i giorni di §10, il comportamento su chip veri. I
  26.332 programmi a caso controllano blocchi, ordine, credito e regole strette, non i valori. Non ho letto i rapporti
  degli altri revisori del giro 3.

## Skill e metodo

- Skill gstack `review`, versione 1.0.0, gstack 1.113.1.0, full review con `--all-specialists`, copia in `/home/claude/garrytan/gstack/review/`.
- Bersaglio: `lab/rtl-fpga/isa-v4/` a `e6d46fec`, contro `7d00f185`: 351 righe aggiunte, 157 tolte, 7 file. File letti per intero.
- Copie e programmi di prova in `/tmp/rev3-codice` (i miei in `mio/`). Python 3.13.18.

| Passo della skill | Come è andato |
| --- | --- |
| Script `bin/` | girati su un clone in `/tmp`: `gstack-gate-diff`, `gstack-review-precision select`, `gstack-banned-terms` (nessuna lista), `gstack-state-matrix detect` (`false`) |
| `gstack-approval-classes` | non ha controllato niente: vuole una base `origin/...` |
| Avvio, telemetria, registro, `learnings`, `git fetch` | non eseguiti: scrivono fuori dal rapporto o toccano il repo |
| Specialisti e casi limite | fatti da me uno dopo l'altro, come chiesto: **non sono agenti indipendenti** |
| Revisore esterno (Codex) | non installato: copertura mancante qui |
| Commenti dei bot, coda delle versioni, ricerca web | non applicabili: nessuna PR, nessun rilievo dipende da una fonte esterna |
| `gstack-review-precision gate` | non serve: zero critici |
| Correzioni (Step 5) | non fatte, per ordine. Le raccomandazioni sono "decise da Claude, da rivedere" |

**Scope Check: CLEAN.** I cambi sono le correzioni del giro 2 (e il giro dei numeri, i lotti buttati da ferma, il credito di ritorno).

**Gate edits:** 2 elencati, 2 fuori dal bersaglio (`fase3/banco/rtl_cl.py`, `g0-u0/u5`), 0 nei file rivisti.

## Rilievi del giro 2, uno per uno

| Rilievo | Stato | Prova |
| --- | --- | --- |
| A1, memorie più larghe di 16 bit | corretto | memoria da 20 bit con base 2: scritta dal programma si legge `0x12222`; deposito di `0xFABCD` nelle parole giuste; fotografia e ripristino uguali |
| M1, credito e corsa prima | corretto | 238 macchine, 6 corse, partenze sfalsate: **0** con più di Q lotti uguali (erano 86 su 240), stato uguale all'interprete |
| M2, stato letto troppo presto | corretto per i tre casi | "legge lo stato r600 di un altro Vcycle"; con la lettura dopo la scrittura p = 5. Restano altri silenzi: M2 di questo giro |
| M3, uscita come posto di architettura | corretto | §2.5 ora dice "da un'uscita no"; il modello rifiuta la rilettura |
| M4, larghezza delle uscite a flusso | corretto | uscita da 4 bit, 0xFFFF: "bit accesi sopra la larghezza" |
| M5, sei regole senza prova | corretto | i sei guasti sono in `guasti_v4.py`, presi tutti e sei |
| B1, memorie fuori misura o sovrapposte | corretto | "fuori dalla memoria locale", "sovrapposte" |
| B2, mappe sbagliate | corretto | parola 5 e nome "boh" rifiutati |
| B3, posizioni di §7 | corretto | i tre cambi del giro 2 in `isa-v4.csv` ora fanno fallire `prova_codifica` |
| B4, giro dei numeri | corretto | `vicino` nel modello; 232 programmi partono vicino al giro; il mio guasto sul numero a 32 bit è preso |
| B5, L > VCPL | corretto | "L più lungo di VCPL"; nei 26.332 programmi a caso i controlli interni non scattano mai |
| B6, indirizzi dei derivati | corretto | i due guasti (indirizzo fuori, riporto) sono presi |

## Rilievi MEDI

### M1. Quattro regole del contratto si possono rompere senza che una prova se ne accorga
`prove_v4.py`. Guasti miei, con la stessa macchina di `guasti_v4.py` (tutte le prove). Passano tutti:

| Regola | Guasto | Perché passa |
| --- | --- | --- |
| §5.3, pausa di almeno NX + NY − 2 | `hmax = NX` | la durata è provata solo sul toro 3 × 2, dove NX + NY − 2 = NX. `prova_rete` (4 × 3) non incontra lo scontro |
| §5.3, la stessa durata quando si aspetta la **fermata** | lì la pausa dura 1 ciclo | nessun messaggio parte vicino alla fine del periodo |
| §6.3, derivati "nell'ordine del file" | ordine rovesciato | passa anche con 400 programmi. Nel giro 2 un guasto simile era preso con 400: ora non più |
| §6.3, derivati rifatti dopo ogni gruppo di depositi | non rifatti se si depositano solo memorie | le prove a caso depositano sempre anche un registro. Passa anche con 400 |

**Il modello oggi è giusto**: per questo è MEDIO. Ho misurato lo scontro su tori diversi: a 4 × 3 una pausa di 4 cicli fa
scontrare due messaggi e una di 5 no; a 2 × 4 e 1 × 5 si scontrano a 3 e non a 4. La formula del contratto regge.

Conta perché l'RTL si proverà contro queste prove: la durata della pausa è la regola più facile da sbagliare lì, e il
contratto scrive come MISURATO che "è quella giusta" con un toro solo.

**Raccomandazione:** quattro prove già scritte. Passano sul modello sano e ognuna fallisce sul suo guasto
(`/tmp/rev3-codice/mio/prove_nuove.py` e `prove2.py`):
- toro 4 × 3, core 0 → 11 al ciclo 0, core 11 → sé stesso al ciclo 1, dove si aspetta un ingresso con ritardi da 1 a 39;
- core 0 → 5 all'ultimo ciclo del periodo, core 5 → sé stesso al ciclo 0, fermata in ritardo;
- due derivati in catena (d1 = a[q], d2 = b[d1]), deposito di q e delle due memorie: d2 = 77;
- un derivato e il deposito della sola memoria.

### M2. Tre documenti sbagliati danno un risultato sbagliato senza errore
`modello_v4.py` r. 88-130 (caricamento) e r. 173 (`_statico`); intestazione r. 8; contratto r. 26.
L'intestazione dice che ogni regola violata è un errore, tranne la `LUT`. Non è così:

| Documento accettato | Atteso | Modello |
| --- | --- | --- |
| registro in un posto **doppio** che nessuna istruzione scrive, iniziale 5, V = 1 | 5 sempre | `leggi_registro` dà 5, **0**, 5, **0**; un registro che lo copia (`p <= q`) dà 5, 0, 5, 0 |
| valore S(0) che manca nella `cassetta` di chi riceve, somma su 3 Vcycle | 15 | **10** |
| copia di un registro con un iniziale diverso dal padrone, stessa somma | 15 | **10** |

Negli ultimi due casi l'errore esce solo se l'host legge quel registro **prima** della prima corsa. Dopo un Vcycle copie e
cassette valgono come il padrone e non resta traccia. Stessa famiglia: un'uscita mandata solo con i lotti, il cui posto non è
mai scritto, dà 1 a flusso e 0 letta per nome.

**Raccomandazione:** tre controlli al caricamento: ogni posto doppio di stato e ogni uscita hanno chi li scrive; copie e
cassette partono dal valore del padrone. Poi una riga in §2.4: "un posto doppio si riscrive a ogni Vcycle".

### M3. Una pausa nasconde uno scontro sulla rete
`modello_v4.py` r. 489-492 (`colleg`, `arrivi` contati nel tempo vero); contratto §4 ("si contano modulo VCPL") e §2.2 ("valgono
sul tempo logico").
Due `SEND` allo stesso core, ai cicli 19 e 0 con VCPL = 20: arrivano insieme, a cavallo di due periodi. Con un ingresso
che scade al ciclo 0:
- ingressi veloci (ritardo 1): "due arrivi insieme" in 30 corse su 30;
- ingressi lenti (ritardo 60-90): **30 corse su 30 senza errore**, perché la FPGA va in pausa a ogni periodo.

Lo stesso programma è giusto o sbagliato secondo il ritardo dello scambio. Un errore del compilatore vero può passare le prove
con lo scambio lento e perdere un messaggio sulla scheda.

**Raccomandazione:** controllare gli scontri al caricamento, modulo VCPL: `_statico` conosce già ciclo, core di partenza e di
arrivo. Il controllo nel tempo vero resta, perché prova la regola della pausa.

### M4. Metà dei programmi di prova usa un Rn che il contratto vieta
`genera_v4.py` r. 205 (`Rn = r.choice([256, 384])`); `modello_v4.py` r. 89.
La v2 §1 dice "Rn = 256 (parametro, potenza di 2, 1 ≤ Rn ≤ R / 2)" e la v4 eredita quello che non cambia. 384 non è una potenza
di 2. Contati: **450 programmi su 856**. Il modello v2 rifiuta questi valori, il modello v4 no (accetta anche Rn = 1500 con R = 2048).
Il risultato non cambia: con Rn a caso fra 256 e 512 e il controllo aggiunto, 240 programmi su 240 sono uguali all'interprete.

**Raccomandazione:** `[256, 512]` nel generatore e il controllo della v2 nel modello. Oppure scrivere in §1 che in v4 la potenza
di 2 non serve più: ma allora lo deve sapere chi fa l'RTL.

### M5. La frase sul credito "non rallenta nessuno" è falsa
Contratto §5.4, r. 228-229: "Non rallenta nessuno se consegna e ritorno stanno insieme in Q periodi". Misurato, VCPL = 40, L = 3, 50 Vcycle
(senza pause: 2.042 cicli con una casella, circa 2.050 con due):

| Q | Caselle del lotto | Consegna + ritorno | Limite della frase | Pause | Cicli |
| --- | --- | --- | --- | --- | --- |
| 1 | una | 36 | 40 | 0 | 2.042 |
| 1 | una | 38 | 40 | **50** | 2.192 |
| 1 | due, ai cicli 0 e 40 + 37 | 10 | 40 | **196** | 2.634 |
| 2 | due, ai cicli 0 e 40 + 37 | 60 | 80 | **168** | 2.575 (+26 %) |

Mancano due pezzi: L, e la distanza fra il primo e l'ultimo `XSEND` del lotto (chi manda si ferma già al primo). È una frase
su cui si sceglie Q. Con i numeri di §9 (periodo 17,8 µs, t_x 7,51 µs all'andata
e lo stesso, per ipotesi, al ritorno) e Q = 2 restano 20,5 µs fra il primo e l'ultimo `XSEND`: un lotto con le caselle nei due stadi può superarli.

**Raccomandazione:** "se L, la distanza fra il primo e l'ultimo `XSEND` del lotto, la consegna e il ritorno stanno insieme in Q periodi".

## Rilievi BASSI

- **B1. I numeri dei controlli tolti non hanno un'uscita salvata.** Il contratto (r. 20) dice 84, 77 e 7, "uscite in
  `risultati/`". `guasti.txt` finisce alla riga 73 con i 72 guasti: l'ultimo commit ha tolto la parte dei controlli. Li ho rifatti:
  **77 visti, 7 no**, quindi i numeri sono giusti. Basta salvare anche l'uscita di `--parte controlli`.
- **B2. Altri documenti malformati accettati, o fermati con un errore di Python.** Cp = 4096 (§1: tetto 2.048), R = 4096, W = 40000, F = 9 e
  istruzioni per un core che non c'è: accettati (il modello v2 rifiuta gli ultimi quattro). Tabella delle funzioni di 3 voci e lotto di stato senza `posti`
  verso la FPGA 7 di 1: `IndexError` durante la corsa. Un derivato scritto come dice §8, senza la chiave `tabella` che il
  modello vuole: `KeyError` al deposito.
- **B3. `Programma` cambia il documento che riceve.** `modello_v4.py` r. 118 aggiunge `fine` a ogni memoria. Se poi si cambiano le basi e si ricarica
  lo stesso documento, due memorie separate (0-7 e 10-17) sono rifiutate come "sovrapposte"; lo stesso documento senza `fine` è
  accettato. Basta tenere `fine` fuori dal documento.
- **B4. Altre regole senza prova, meno importanti.** Passano tutte le prove:
  - una scrittura un ciclo prima che l'altra arrivi (v2 §2);
  - lotto di fermata con V = 1 oltre VCPL (§5.4);
  - due `LLD` della stessa parola da Vcycle diversi, dove il controllo tiene solo l'ultima (§2.4);
  - il deposito che non azzera C (§6.3);
  - `ripristina` e `passa` a motore acceso (§6.1);
  - ingressi aperti un periodo più tardi (§5.2).

  Per le prime quattro ho una prova a mano che passa sul modello sano e fallisce sul guasto.

**Nota facoltativa (non conta):** `usati` in `un_programma` è ancora una variabile mai letta.

## Specialisti

| Specialista | Esito |
| --- | --- |
| testing | M1, B4 |
| api-contract (qui: contratto contro modello) | M2, M4, M5, B2 |
| cross-cutting | M3 (pause e rete) |
| data-migration (qui: fotografia e ripristino) | nessun rilievo: 298 programmi con ripristini di una foto vecchia sulla stessa macchina, lotti in viaggio e documento passato da JSON, tutti uguali all'interprete |
| maintainability | B1, B3, nota facoltativa |
| simplification | nessun rilievo |
| security | nessun rilievo: niente rete né ingressi esterni; `exec` gira solo sui sorgenti del repo |
| performance | nessun rilievo: prove in 50,6 s, come scritto in `LEGGIMI.md` |
| state-machines, design | non applicabili: nessuna macchina di approvazioni, nessuna interfaccia |
| casi limite (fatto da me) | B2, B3 |

## Cosa ho controllato e regge

- **Uscite salvate:** `prove.txt` e `conti.txt` identici; 72 guasti presi su 72, con gli stessi motivi, riga per riga.
- **Numeri del contratto:** 856 programmi (399 + 457), 19.228 Vcycle, 242 con letture anticipate, 102 usi sbagliati, 11 su 86, 116 su 116,
  98 e 20: uguali alle uscite. Da 7 a 38 operazioni e fino a 94: ricontate. I 4 programmi che non entrano sono i semi 2 e
  331, con V = 1 e V = 2, come scritto. §9 uguale a `conti.txt`; Python e awk uguali; le somme di §10 tornano (13 g e 6 g).
- **I 7 controlli non visti** sono davvero controlli del modello su sé stesso: non scattano nemmeno nelle 105.328 corse a caso.
- **Nessun guasto è "preso" per lentezza:** due soli `TimeoutError` fra i controlli tolti (corsa di 0 Vcycle e macchina bloccata), e lì la corsa
  non finisce davvero.
- **Guasti miei: 49, presi 33.** Dei 16 passati, 12 sono in M1 e B4 (due sono lo stesso errore su `hmax`). Gli altri 4: due
  non cambiano il risultato, uno toglie un controllo interno, uno allarga di 2 il tetto di Rnd. Fra i presi: credito mai reso per i lotti buttati, aperture della fermata un periodo prima e
  dopo, `S(k − 1)` accettato, riporto dello stato permesso, j scritto dopo i registri nel ripristino, uscite nella copia di j, rete prima y poi x,
  maschera a 15 bit, numero di corsa che non avanza, credito a Q + 1, scadenza un ciclo dopo, pausa di un ciclo solo,
  `LST` con un bit qualunque, `LUT` contata solo nello stadio 0, X − 1 nelle due regole di §5.4.

## Per chiudere

Il giro è pulito. I medi si chiudono con quattro prove già scritte (M1), tre controlli al caricamento (M2), un controllo
statico della rete (M3), una riga nel generatore e una nel modello (M4) e una frase del contratto (M5). Nessuno tocca
l'idea della v4 né il comportamento del modello sui programmi giusti.
