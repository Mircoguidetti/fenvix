Esito: PULITO. 0 / 0 / 2 / 4

("Pulito": zero critici e zero alti. Ordine dei voti: critici / alti / medi / bassi.)

# Revisore esterno, giro 4 del codice, 24/12/2026

## Risposta alla domanda
1. **Può scrivere un programma che calcola una cosa diversa dal chip?** Non ho trovato nessun caso.
2. **I controlli possono accettare un programma sbagliato?** Non ho trovato nessun caso, con i due controlli insieme (`compile_lane.check`).
3. **Rifiuta un chip che potrebbe compilare?** **Sì, in due casi** (M1, M2), tutti e due con uscite o ingressi molto larghi. Per tutti e due ho provato una correzione piccola: i programmi escono e passano i controlli.
4. **Il rapporto dice cose false?** I numeri del programma scritto sono sempre giusti. Il `null` dell'altro programma a volte non vuol dire quello che dice il testo (B1), e un motivo di rifiuto è falso (B2).

## Che cosa ho verificato
Script miei in `/tmp/rv4b`, un processo alla volta. Generatore di chip mio (`gen.py`, scrive il testo FNX-IR a mano). Confronto mio: interprete del FNX-IR contro la macchina di riferimento e contro `fast_run.py`, uscite a ogni ciclo, poi registri e memorie. I rapporti vecchi li ho aperti solo dopo aver trovato i miei rilievi.

| Prova (MISURATO) | Quanto | Risultato |
| --- | --- | --- |
| Chip a caso (`fuzz.py`): larghezze 1-130, tutte le operazioni tranne le divisioni, memorie da 1 a 64 voci, registri che si scambiano, ingressi e stato come uscite, uscite ripetute; tori da 1x1 a 4x4, 1x9, 7x1; più semi; con e senza corsia | 279 programmi, 1.696 cicli | 0 diversi |
| Toro 1x1 (`tori.py`) | 164 programmi, 988 cicli | 0 diversi |
| Tori 2047x1, 1x2047, 89x23, 23x89 (`long.py`), con i posti dei core scelti a caso da me, perché la scelta vera è troppo lenta (B4) | 18 programmi, 112 cicli | 0 diversi |
| Chip da 300 e 800 operazioni (`big.py`) | 43 programmi, 260 cicli | 0 diversi |
| Banchi della corsia da 1 a 9 registri (`depth.py`): la ricerca si ferma 101 volte per banchi pieni | 140 programmi, 784 cicli | 0 diversi |
| Riga di comando, file scritti, **riletti dal disco** ed eseguiti (`rt.py`) | 200 programmi, 4 cicli l'uno | 0 diversi; stampa uguale al rapporto; nessun file vecchio rimasto |
| Rapporto: `vcpl` uguale al documento, al numero dalla parte giusta e al minimo fra i semi | i 644 programmi delle prime cinque righe | sempre vero |
| Programmi rovinati (`mut.py`): un bit di una parola, parole scambiate, un numero qualunque del documento | 224 programmi, 12.128 guasti, 1.534 accettati ed eseguiti per 5 cicli | 0 sbagliati |
| Casi minimi: chip vuoto, senza uscite, solo costanti, ingresso = uscita, due registri scambiati, semi negativi o enormi, opzioni sbagliate | 10 chip con 3 opzioni, più 7 righe di comando | nessun errore Python; B2 |
| `schedule.cpp`, quando rinuncia: attesa di tutto il toro 2047x1, e 2.046 invii verso un core solo | 2 forme | non rinuncia a torto |
| VCPL alzato ai passi di raccolta | uscite da 200 a 4.000 | scritto giusto dove il programma sta; M2 |
| `sources.py check` | 71 file | tutti uguali |

**LETTO:** tutti i file del compilatore tranne `proofs.py`, `chips.py` e parte di `mutations.py` e `tests.py`; `modello_v5.py`, `carica4.py`; il contratto della corsia; l'inizio di ISA-v4; il piano fino al §5 e la bozza dei risultati.

## Che cosa NON ho verificato
- `tests.py`, P1-P8 e la corsa dei guasti in corso: non li ho rilanciati. Non giudico il loro esito.
- PicoRV32 e Rocket: non ricompilati. Nessun confronto con Verilator.
- Un chip vero su tori da 2.047 core con la scelta vera dei posti: non finisce in tempo (B4).
- Più FPGA, circuito vero, divisioni (il compilatore le rifiuta e lo dice).

## Rilievi

### M1. MEDIO. Più di 256 parole di ingresso che vanno dritte in uscita: rifiutato su ogni toro e con ogni seme
**Dove:** `graph.py`, `_add_inputs_and_outputs`: usa `P.posto_uscita` così com'è. `calendario.pianifica` (fase 2) mette **tutte** le uscite che sono parole di ingresso nel primo core, e una cassetta ha 256 posti.
**Prova:** un ingresso da 4.112 bit (257 parole) collegato a un'uscita, più un contatore.
`compile_lane.py pass257.fnx --torus 8x8 --seeds 1 2 3` dà `no seed fits: seed 1: core 0 reads more than 256 input words`, e lo stesso per i semi 2 e 3. Anche con `--no-lane` (300 parole). Sessantatré core restano vuoti.
**Effetto anche sotto il limite:** con 256 parole su 4x4 il programma c'è ma fa 302 cicli, quasi tutti di un core solo.
**Correzione provata** (`fix1.py`): distribuire quelle uscite fra i core. 257 parole su 4x4: compilato, **47 cicli**; 300 parole: 51 cicli. Passano tutti i controlli e 20 cicli sono uguali all'interprete. Nel codice: in `graph.py`, per una parola di ingresso che è uscita, scegliere un core che la riceve già, se no quello con meno lavoro. Aggiungere il chip a `tests.py`.

### M2. MEDIO. Con moltissime uscite il programma si rifiuta ancora, e il piano dice di no
**Dove:** `emit_v5.py`, ordine delle `voci` del lotto di uscita; `compile_lane.py`, `finish`, che alza il VCPL solo al numero di passi. `PIANO.md` §3 punto 7: "con moltissime uscite il programma aspetta, non si rifiuta". Non è vero.
**Che cosa succede:** la raccolta prende insieme solo parole della stessa riga del lotto. Le righe seguono l'ordine dei nomi, non quello in cui le parole partono: la coda di un core passa i 512 posti.
**Prova 1** (`multi3000.fnx`): 3.000 uscite da 16 bit, `--torus 2x2 --seeds 1 2 3`. Con la corsia `544 valori in una coda degli XSEND, il massimo è 512`; con `--no-lane` 520. Rifiutato con tutti i semi. Qui allungare il periodo non serve (provato fino a 4 volte).
**Prova 2** (`gap.fnx`, 3.800 uscite, 2x2, `--no-lane`): rifiutato, 520 valori con VCPL 2.795. Lo **stesso programma** con VCPL 2.895 passa il caricatore (495 valori). Quindi il numero di passi non è sempre un periodo abbastanza lungo.
**Correzione provata** (`reorder.py`): mettere le `voci` nell'ordine in cui le parole partono, con lo stesso calendario e le stesse istruzioni. Accettato da tutti i controlli:

| Chip, senza corsia | Oggi | Con le voci in ordine di partenza |
| --- | --- | --- |
| `multi3000`, 2x2 | rifiutato | 813 cicli, coda 6 |
| `gap`, 2x2 | rifiutato | 2.795 cicli, coda 6 |
| 3.000 registri e uscite, 8x8 | 699 cicli | **375** cicli |

È una riga in `emit_v5.py`, e accorcia anche programmi che oggi escono. Se non si fa, va scritto fra i limiti in `RISULTATI.md` e va corretta la frase del piano.

### B1. BASSO. `vcpl_with_lane: null` non vuol dire sempre "nessun programma con la corsia sta"
**Dove:** `compile_lane.py`, testo di `compile_chip` ("None when there is no such program that fits") e `PIANO.md` §3 punto 8 ("vuoto se da quella parte nessuno sta").
**Prova:** `shuf3000.fnx`, 8x8, opzioni normali, corsia chiesta: esce `isa` 4 con `vcpl_with_lane: null`. Ma nella riga del seme c'è un passo da 169 cicli, che è un calendario con la corsia. `n5.py` compila un calendario così (1 istruzione nella corsia): sta e passa tutti i controlli, 704 cicli contro 699.
**Correzione:** scrivere "vuoto se nessuno sta, o se la ricerca non ne ha trovato uno più corto di quello senza", oppure mettere il motivo nel rapporto.

### B2. BASSO. "Senza lo stato morto non resta niente" è falso se un'uscita dipende solo dagli ingressi
**Dove:** `compile_lane.py`, `front_end`.
**Prova:** `comb_plus_dead.fnx`: uscita `s = a + b`, e un registro che nessuna uscita legge. Con le opzioni normali: `no output depends on a register or a memory, so without the dead state nothing is left`. Ma `s` resta. Con `--keep-dead-state` compila. Nei miei chip a caso è l'unico motivo di rifiuto: 28 casi.
**Correzione:** se c'è almeno un'uscita, togliere lo stato e compilare il resto; oppure cambiare il motivo in "tutto lo stato è morto: usa `--keep-dead-state`".

### B3. BASSO. In `equal_changes.txt` il motivo su `idle` non vale più
**Dove:** `equal_changes.txt` righe 94-96 e riga 4: "far more than the longest wait of a node, one more or half of them changes nothing". Adesso il limite è `longest`, cioè l'attesa più lunga esatta.
**Prova** (`eq.py`): con `idle + 2` un toro 40x1 dà `no node can issue any more, the lane banks are full`; l'originale dà 55 cicli. Con `idle = 1` in partenza non cambia niente. Non nasconde un guasto: `test_wait_as_long_as_the_torus` ha la stessa forma e lo vede (LETTO, non rilanciato).
**Correzione:** togliere la riga con `idle + 2` e riscrivere il motivo delle altre due.

### B4. BASSO. Sui tori molto grandi la compilazione può non finire in un tempo utile, e non è scritto
**Dove:** `o8-memorie/o8.py`, `posti`, chiamata da `dividi4.dividi`. È codice di un'altra cartella, ma il limite dichiarato qui è 2.047 core.
**Prova:** un chip da 20 operazioni: 200x1 in 1,3 s, 400x1 in 6 s, 800x1 in 48 s. 2047x1 non finito in 45 s (due chip). In un'altra corsa sui tori da 2.047 core uno dei primi chip era ancora in corso dopo più di 2 minuti. Le misure sono fatte con altri processi accesi.
**Correzione:** scrivere il limite, oppure non cercare i posti dei core vuoti.

## I rilievi del giro 3 (`05` e `05b`)
| Rilievo | Stato |
| --- | --- |
| `05` 1, `05b` M1: rifiuto con molte uscite e periodo corto | **Risolto nei casi scritti lì:** 200 e 400 uscite da 16 bit su 2x2 e 4x4 si compilano, con e senza corsia (MISURATO; quelle da 1 bit non rifatte). Resta M2, con circa 3.000 uscite |
| `05` 2: `--no-lane` con le stesse correzioni | Risolto (LETTO: test e guasto a mano ci sono) |
| `05` 3: guasto che non si compila | Risolto (LETTO): il guasto è quello proposto allora, e quelli che non si compilano si contano a parte |
| `05` 4, `05b` B1: una catena lunga usa due posti | Dichiarato fra i limiti in `RISULTATI.md` |
| `05` 5: "minuscoli", "the shortest" | Risolto nel testo del piano e nei limiti |
| `05b` B2: VCPL di un programma che non esiste | **Risolto:** i due numeri sono di programmi controllati. Resta il senso di `null` (B1) |
| `05b` B3: nessuna prova del ripiego sui calendari trovati | Risolto in parte (LETTO): `tests.py` r. 804 ora vede se `found` non si riempie. Non ho rifatto il guasto |
| `05b` B4: limite `IDLE` sui tori lunghi | **Risolto** nel codice (MISURATO su 2047x1). Il motivo in `equal_changes.txt` è rimasto vecchio (B3) |
