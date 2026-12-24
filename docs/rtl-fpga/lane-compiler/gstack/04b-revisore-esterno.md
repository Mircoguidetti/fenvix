Esito: PULITO. 0 / 0 / 1 / 5

("Pulito" secondo la regola del progetto: zero critici e zero alti. Il medio va corretto o motivato.)

# Revisore esterno, giro 2 del codice, 24/12/2026

## Risposta alla domanda
- **Può scrivere un programma che calcola una cosa diversa dal chip?** Non ho trovato nessun caso.
- **I controlli possono dire giusto un programma sbagliato?** Non ho trovato nessun caso, con i due controlli insieme (`compile_lane.check`).
- **Rifiuta chip che dovrebbe compilare?** **Sì** (M1, B1). Succede con le opzioni normali, dalla riga di comando: il programma con la corsia non sta nei registri e il compilatore si ferma, anche se lo stesso chip si compila con meno istruzioni nella corsia o senza corsia. Sono chip fatti apposta; PicoRV32 e Rocket piccolo non ci arrivano vicino.
- Nessun `CheckFailed` su un chip giusto.

## Che cosa ho verificato (MISURATO)
Script miei in `/tmp/rv2b`, un processo alla volta. Il confronto l'ho scritto io (`gen.py`): interprete del FNX-IR in modo "tabella" contro `fast_run.py` e contro la macchina di riferimento, a ogni ciclo: uscite, registri con le copie, memorie. Metà dei cicli parte da uno stato a caso.

| Prova | Quanto | Risultato |
| --- | --- | --- |
| Chip strani a caso (`a1.py`): uscite che sono ingressi, stato o costanti, la stessa parola in più uscite, stato che copia stato, parole da 1 a 160 bit, più porte, indici fuori dalla memoria, banchi da 1 a 256, con e senza corsia | semi 0-80, 81-139, 1000-1090, 2001-2086 | 634 programmi, 0 diversi, 0 rifiutati |
| Forme scelte (`a8.py`): riporti fino a 640 bit, file di registri da 1 bit, memorie fino a 200 bit con 2-6 scritture, stato che carica costanti; dal 50 al 100% delle istruzioni ammesse messe a forza nella corsia | semi 1-334 e 5001-5195 | 358 programmi, 0 diversi; 171 scelte non stanno nei banchi piccoli (`ScheduleStuck`, giusto) |
| Programmi rovinati (`sp.py`): un bit di una parola, due parole scambiate, un punto qualunque del documento | semi 1-34, 1001-1044, 2001-2042 | 6.880 guasti, 582 accettati, 0 sbagliati. 4 non eseguiti: `F` = 2, che `fast_run` non accetta |
| Tabella a mano di `tests.py` (`SPOILED`), riga per riga contro il contratto e contro l'esecuzione (`tab.py`) | 58 righe | risposte attese giuste. Una riga "giusta" (`SEND` al registro 100) il contratto la rifiuta per K7: è voluto, quella regola la guarda solo il contratto |
| `equal_changes.txt`, righe di `schedule.cpp`, eseguite contro l'originale (`eq.py`, `eq2.py`) | 27 cambi su 778 grafi; uno su altri 9.600 | un motivo falso (B3) |
| Le altre righe di `equal_changes.txt` | lette una per una | nessun altro motivo falso trovato |
| I due chip ricompilati con il codice di adesso | 8 × 8, semi 1 2 3 | `.fnxp.bin`, `.fnxc.bin` e `.fnxp.json` **uguali byte per byte** a quelli in `/tmp/work`. Conta, perché P7 è girata prima delle ultime modifiche: vale ancora |
| Gli stessi due programmi contro l'interprete | 300 e 30 cicli | uguali |
| `tests.py`; `sources.py check` | 31 test; 70 file | tutti passano; tutti uguali |

**Bozza dei risultati.** I numeri del §1 sono quelli di `/tmp/work/*/program.report.json`, `/tmp/p7-pico.txt` e `/tmp/p7-rocket.txt`: li ho ritrovati tutti. Due frasi vanno precisate (B4).

## Che cosa NON ho verificato
- P7 e P8 non li ho rifatti: ho letto le uscite. Non ho usato Verilator.
- P1, P2, P3, P5 e P6 dell'autore: letti, non rilanciati. P4 era ancora in corso: in `/tmp/m6.jsonl` c'erano cambi non visti e non ancora spiegati. Non do un giudizio sul suo esito.
- lr10, i Rocket grandi, più FPGA, il circuito vero.
- I numeri fra @ nella bozza, e che i file siano quelli del commit 3e218e8e (qui non c'è git).

## Rilievi

### M1 — MEDIO. Se il programma scelto non sta nei registri, il seme si butta, anche quando un altro calendario già trovato sta
**Dove:** `compile_lane.py:127-129`, `search.py:90`.
**Che cosa succede:** la ricerca rende un calendario solo, il più corto. I registri si contano dopo, in `finish`. Se non stanno, il seme è rifiutato: non si prova il calendario di prima né quello senza corsia, che è già pronto (`plain`). Il piano dice il contrario (`PIANO.md:43`): "Se un passo non sta nei banchi si tiene il migliore trovato fin lì". Due modi per arrivarci:
1. **Più di 2.048 parole di stato lette dalla corsia e scritte altrove.** Il calendario non conta che le copie fisse superano il banco. `tests.py` ("`LaneFull` never comes") e P2 non lo vedono: il test non ha registri del chip, e P2 conta `LaneFull` fra i rifiuti buoni (`proofs.py:325`).
2. **Più di 256 valori mandati dalla corsia allo stesso core.**

**Prova 1:** `a4.py 2100` fa un chip di 2.100 registri da 16 bit con una catena che li legge tutti. `compile_lane.py copies.fnx --torus 4x4`:
`CompileError: no seed fits: seed 1: lane bank 0: 263 registers, more than 256`, uscita 1.
Con `--no-lane`: uscita 0, VCPL 29.648. Con le ultime 1.900 istruzioni nella corsia (`a5.py`) sta: `isa` 5, VCPL 10.437, controlli passati, uguale all'interprete.
**Prova 2:** `net.fnx` (300 registri, `a7.py`) `--torus 1x1 --seeds 1 2`: `registers: core 0 needs (2, 300, 2)`, uscita 1. Con `--no-lane`: uscita 0, VCPL 4.229.
**Correzione:** in `Search.with_lane` tenere tutti i calendari trovati, in ordine di VCPL; in `compile_chip` provare `finish` su ognuno e per ultimo su `plain`, e scrivere nel rapporto quale si è usato. In `schedule.cpp` fermarsi con `STUCK` se un banco ha più valori fissi di `depth`. Aggiungere i due chip a `tests.py`.

### B1 — BASSO. Una catena lunga riempie due posti della corsia e lascia vuoti gli altri
**Dove:** `schedule.cpp:130`: il posto si sceglie solo guardando quanti registri sono vivi, mai quante parole ha già.
**Prova:** `long.fnx` (`a3.py 5000`, 5.000 istruzioni in fila), `--torus 2x1`: `a program of 5000 words, more than the 4096 of a core`. Istruzioni per posto: 2, 2.500, 2.500, 0, 0, 0, 0, 0. Con gli stessi cicli e i posti a turno (`a6.py`): 1.250 parole per posto, VCPL uguale (20.047), controlli passati, uguale all'interprete.
**Correzione:** a parità di registri vivi, il posto con meno parole. Cambia anche il riferimento di P1: se non si vuole, scriverlo fra i limiti nei risultati. Sul Rocket il posto più pieno ha 530 parole, quindi oggi non tocca nessun chip vero misurato.

### B2 — BASSO. Un'attesa oltre 65.535 cicli esce con un errore Python e non con il motivo
**Dove:** `emit_v5.py:101` e `:105`; `compile_lane.py:128` e `:210` non prendono `ErroreISA`.
**Prova:** `a3.py 12000`, poi `--torus 8x1 --no-lane`: traceback, `isa.ErroreISA: NOP: n = 109281 fuori 1-65535`. Nessun file scritto. Il chip andrebbe rifiutato lo stesso (VCPL sopra 65.535), ma così si perdono anche gli altri semi.
**Correzione:** in `finish`, prima di `emit`, `CompileError` se il VCPL supera 65.535.

### B3 — BASSO. In `equal_changes.txt` un motivo è falso
**Dove:** `equal_changes.txt:22-23`, il cambio `ready_at(n, 0)` → `ready_at(n, 1)` di `schedule.cpp:58`. Dice che un nodo con predecessori non è mai pronto prima del ciclo 1. Una `copia` ha archi da 0 cicli (`fase2/compilatore/calendario.py`, `collega(r, s, 0)`): se il valore nuovo è una costante, è pronta al ciclo 0.
**Prova:** `eq2.py`: 18 grafi su 9.600 hanno un calendario diverso. Seme 301: 10 nodi su 129 partono in un altro ciclo (`eq3.py`). Il calendario resta valido, ma il cambio non è "uguale".
**Correzione:** togliere la riga e mettere in P1 un circuito con registri che caricano costanti: P1 confronta i cicli nodo per nodo e lo vede.

### B4 — BASSO. Due frasi della bozza dicono un po' più del vero
**Dove:** `RISULTATI.md:22` e `:15`.
- **Rocket senza corsia, 1.272.** È il valore del seme 3, quello che vince con la corsia. Con gli stessi tre semi `--no-lane`, che il README chiama il confronto giusto, dà **1.226** (seme 2, MISURATO). Il rapporto passa da 2,33 a 2,25. La riga 33 dice "gli stessi core", ma chi legge la tabella non capisce che esiste un valore migliore.
- **"Se si toglie la regola, la compilazione si ferma."** Sul Rocket sì (seme 1). Sul PicoRV32 no: semi 1, 2 e 3, la ricerca arriva in fondo (`c4.py`), perché lì la regola non cambia niente.

**Correzione:** scrivere 1.226 accanto a 1.272 con i semi; aggiungere "sul Rocket" alla seconda frase.

### B5 — BASSO. P4 promette "ogni" condizione e chiamata anche in C++, e conta come visto un processo ucciso
**Dove:** `mutations.py:3-4` e `:180`.
**Prova:** in `schedule.cpp` non si cambiano mai le condizioni fatte di un nome solo (`if (lane)`, `if (pass)`, `if (link)`, `lane ? SLOTS : 1`: 8), 5 chiamate su 8 e le moltiplicazioni. Ne ho provate tre a mano (`mu.py`): tutte viste, quindi non ho trovato un buco vero. In più ogni uscita diversa da 0 vale "visto", anche un processo ucciso dal sistema per memoria: in `/tmp/m3.jsonl`, una corsa vecchia, ce ne sono 9 con `exit code -9`. Nella corsa di adesso erano 0.
**Correzione:** aggiungere questi cambi, o scrivere nel testo che in C++ non si fanno; rifare i cambi finiti con `-9` invece di contarli.

## I rilievi dei giri prima (03 e 03b)
| Rilievo | Stato |
| --- | --- |
| 03-1 e M2: P4 con risultati vecchi o ambiente rotto | risolto: impronta della cartella, copia senza cambi sempre per prima, tempi scaduti contati a parte. Resta B5 |
| 03-2: operatori mai cambiati | risolto in Python, in parte in C++ (B5) |
| 03-3: P5 con `--chip` che passa a vuoto | risolto (`CHIP_NEEDS`) |
| 03-4: memoria in un core senza memoria | risolto, con il test |
| 03-5 e B1: file rimasti dopo un errore | risolto, con il test |
| 03-6: toro troppo grande | risolto, con il test |
| 03-7 e B3: file mancanti in `sources.txt` | risolto |
| 03-8: librerie in una cartella di tutti | risolto, con il test |
| M1: ingresso che è anche uscita | risolto, con il test; nei miei chip il caso c'è spesso e non torna |
| B2: file vecchi con un'opzione sbagliata | risolto dichiarandolo: con uscita 2 non si tocca niente |
| B4: `verify_program` prometteva troppo | risolto nel testo e nel piano |
| B5: opzioni che non esistono, file non UTF-8 | risolto |
