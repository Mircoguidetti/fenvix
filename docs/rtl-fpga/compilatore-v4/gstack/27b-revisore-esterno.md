# Compilatore v4, prima parte: revisore esterno, giro 12 (commit 9dfee42e)

**Esito: NON PULITO. Critici 0, alti 1, medi 2, bassi 2.**

Nessun programma sbagliato trovato. Il rilievo alto è una regola del §3 che si può togliere con tutte le prove verdi: il compilatore di oggi la rispetta.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (eseguito qui):** `golden.py`, `coverage_check.py rules`; un generatore di chip scritto da me (`/tmp/x12-w/fuzz.py`) contro l'interprete; il confronto con il commit a5e90ee0; un guasto messo da me contro tutte le prove di `prove.py` tranne `guasti`; la ricerca che sposta le memorie fra le FPGA, da sola e dentro il compilatore; i numeri di `memory_limits` su altre forme di toro.
- **Letto:** `dividi4.py`, `fronte.py`, `compila4.py`, `documento.py`, `morti.py`, `registri4.py`, l'inizio di `controlla4.py`, §3 del piano, LEGGIMI, RISULTATI (stato, prove, §4-§5).
- **NON verificato:** P3, P7 e P8 (chip grandi, non rifatti); `guasti`, `mutants`, `reasons`, `errors` (corse in corso, come detto nella domanda); la riga di comando con più processi solo attraverso `disco` e `comando`; i tempi sono presi con altri lavori sulla stessa macchina, quindi sono più lunghi che a macchina libera.
- Non ho letto i rapporti in `gstack/`.

## ALTO 1. §3.4: la seconda prova "con tutti i semi" si può ridurre al primo seme, e tutte le prove restano verdi
**Dove:** `compila4.py:216` (in memoria) e `:298` (su disco); prove in `prove.py`, `level_memories` (r. 899), `DISK_CASES`, `second_try` (r. 958).

**Regola:** "Lo stesso si prova, **con tutti i semi**, nelle FPGA dove nessun seme ci sta perché un core ha troppe istruzioni o troppi registri."

**Guasto messo** (copia in `/tmp/x12-w/mut`), nelle due strade:
```
for s in o.semi      ->      for s in (o.semi[:1] if level else o.semi)
```
**Prove con il guasto:** tutte verdi.

| Comando | Esito |
| --- | --- |
| `golden.py` | 563 uguali, ALL GOOD |
| `prove.py mano` | TUTTO BENE |
| `prove.py room --quanti 1600` | 160 su 160, TUTTO BENE |
| `prove.py caso --quanti 2000` | TUTTO BENE |
| `prove.py disco --quanti 1000`, `comando`, `divisione`, `uguale --quanti 1200`, `riparto --quanti 1200`, `morti` | TUTTO BENE |
| `coverage_check.py rules` | ALL GOOD |

**Il guasto ha un effetto vero** (`/tmp/x12-w/two.py`): due chip validi, N 1, toro 2 × 1, semi 1 2 3, `many_memories(grandi, [], piccole, True)`:

| Chip | Codice di oggi | Con il guasto |
| --- | --- | --- |
| grandi 9353, 7481, 5923; 270 piccole | compila (alla seconda prova solo il seme 2 ci sta), VCPL 3.788, uguale all'interprete | RIFIUTATO, `registri: nessun rimedio` |
| grandi 5551, 7252, 6805; 284 piccole | compila (solo il seme 3 ci sta), VCPL 3.975, uguale all'interprete | RIFIUTATO, `registri: nessun rimedio` |

**Perché sfugge:** tutti i chip di prova della seconda prova usano un seme solo, `(1,)`, e `second_try` guarda quali FPGA la fanno, non con quali semi. In `rules.txt` la frase ha 7 guasti, nessuno sui semi.

**Correzione:** mettere uno dei due chip in `level_memories` e in `DISK_CASES`, con semi `(1, 2, 3)`; aggiungere il guasto (uno per strada) a `GUASTI` e a `rules.txt`.

## MEDIO 1. Chip valido rifiutato perché la ricerca fra le FPGA si ferma, e né il messaggio né il LEGGIMI lo dicono
**Dove:** `fronte.py`, `spread_memories` / `_spread` (`SPLIT_STEPS = 1000`), `prepara`; LEGGIMI r. 38 e r. 40.

**Prova** (`/tmp/x12-w/nf2.py`), memorie da 16 bit senza legami, N 4, tre semi:

| Chip | Compilatore | Stesso chip con una divisione fatta a mano |
| --- | --- | --- |
| 21 memorie, 8 FPGA, toro 4 × 1, piene al 90 % | RIFIUTATO: `le memorie (33961 parole) non stanno in 1 core da 32768 parole` | compila, VCPL 150, uguale all'interprete |
| 21 memorie, 4 FPGA, toro 8 × 1, piene al 92 % | RIFIUTATO: `le memorie (61334 parole) non stanno in 2 core da 32768 parole` | compila, VCPL 141, uguale all'interprete |

Il primo si rifiuta uguale dalla riga di comando (`nf8.fnx --F 8 --toro 4x1`).

**Quanto spesso** (`nf.py`, 36 chip per riga, 2-3 memorie grandi per core, una sistemazione c'è per costruzione):

| Memorie piene al | Divisione non trovata |
| --- | --- |
| 88 % | 0 su 36 |
| 90 % | 1 |
| 92 % | 5 |
| 94 % | 18 |
| 97 % | 33 |

**Che cosa non va nel testo:** dentro una FPGA la ricerca che si ferma lo dice ("none found in 100000 steps: there may be one"). Fra le FPGA no: esce "non stanno", che il LEGGIMI mette fra i rifiuti dove "nessuna sistemazione esiste, con quella divisione fra le FPGA", e consiglia un'altra divisione solo "se la divisione è data".

**Perché medio e non alto:** la frase è vera alla lettera ("con quella divisione"), il limite dei 1.000 passi è scritto nel piano §3.2, capita solo con le memorie quasi piene, e il primo rimedio scritto funziona: lo stesso chip con `--memorie-ogni 2` compila (VCPL 133). Se per voi un limite conta solo quando è nel LEGGIMI, questo è un alto.

**Correzione:** quando `spread_memories` torna `None`, dirlo nel rifiuto e nel LEGGIMI: "le memorie non sono state spostate: nessuna divisione trovata in 1.000 passi, può esistere; più core con memoria, o `--divisione`".

## MEDIO 2. Lo spostamento delle memorie fra le FPGA può durare minuti, in silenzio
**Dove:** `fronte.py`, `spread_memories` (un giro di `_spread` per ogni tetto, fino a 1.000 passi, ognuno con fino a F chiamate a `memories_fit`, ognuna fino a 1.000 passi di `_pack`).

**Prova dentro il fronte** (`/tmp/x12-w/slowchip.py`): chip da 12.000 operazioni, 8 FPGA, toro 12 × 8, N 4; memorie da 11.000-12.000 parole più una piccola con metà delle operazioni.

| Chip | Memorie piene al | `spread_memories` | Tutto il fronte |
| --- | --- | --- | --- |
| 385 memorie | 70 % | 184 s o 189 s | 186 s o 191 s |
| 377 memorie | 69 % | 189 s o 184 s | 191 s o 186 s |

(I due chip giravano insieme; l'uscita non dice quale dei due tempi è di quale.) Il resto del fronte dura 2 secondi.

**La sola ricerca su macchine più grandi** (`slow2.py`, gruppi di memorie finti):

| Caso | Tempo |
| --- | --- |
| 8 FPGA, 18 × 18, N 4, 1.297 memorie, piene al 70 % | 374 s, 126.286 chiamate a `memories_fit` |
| 8 FPGA, 18 × 18, N 1, 5.185 memorie | non finita dopo 573 s, fermata da me |

Il tempo ha un tetto (i passi sono contati), quindi non è infinito; ma non è scritto da nessuna parte e intanto non esce nessuna riga.

**Correzione:** saltare i tetti che non possono andare (partire almeno dal gruppo con più operazioni: `max(n)` più quelle libere della FPGA più scarica) e un numero di passi solo per tutti i tetti, non per ognuno (cambia anche la frase del §3.2 sul tetto). In più una riga di avviso quando la ricerca parte.

## BASSO 1. Due log in `risultati/` sono di prima delle ultime prove e non sono nell'elenco di quelli vecchi
`prove-mano.txt` e `prove-disco.txt` sono del commit 6863ab5a; `prove.py` è cambiato dopo (41914539). RISULTATI §1 racconta prove che nei log non ci sono:

| RISULTATI dice | Nel log | Rifatto qui |
| --- | --- | --- |
| seconda prova con 4 chip | `compiled and equal: 3`, nessun chip con N 4 o due FPGA | 6 |
| 5 chip con memorie spostate davvero | `compiled and equal: 4`, nessun `moved` | `moved, compiled and equal: 5` |
| "le due cose anche dalla riga di comando" | riga assente in `prove-disco.txt` | passa |
| — | mancano le righe `ceilings` e `who gets the second try` | passano |

Le frasi sono vere sul codice di oggi: `mano` e `disco` rifatti qui nella copia con il guasto dell'ALTO 1, che queste righe non vedono. **Correzione:** rifare i due log.

## BASSO 2. "400 memorie piccole ... con il chip pieno in media al 31 %" non si riproduce
**Dove:** LEGGIMI r. 43. Nessun programma del repo dà quel numero. Con `many_memories([], [], 400)`, 4 core, N 4 il rifiuto c'è, ma la media dei quattro programmi è 36,8 % (423, 451, 511 e 4.641 parole su 4.096) e contando solo le istruzioni 34,2 % (5.601 su 16.384). Con un registro per memoria le istruzioni, senza contare i `SEND`, sono già il 49,1 %. La conclusione della frase resta vera. **Correzione:** scrivere il numero misurato e con quale comando esce.

## Punti provati e confermati
- **Programmi giusti.** 595 chip a caso del mio generatore compilati ed eseguiti 8 cicli contro l'interprete: 0 diversi, 0 crash. F 1, 2, 3, 4, 6 e 8, N da 1 a 5, tori non multipli di N, L 1-14, R 128-2.048, memorie da 1 a 64 bit con profondità qualunque, indirizzi oltre la fine, fino a 3 scritture, moltiplicazioni e spostamenti. In 201 le memorie si sono spostate fra le FPGA.
- **Rifiuti per posto.** Nei 595 più 49 rifiutati: 27 per i registri (R piccolo apposta, coperto dal LEGGIMI) e 22 per le memorie, tutti con F > 1 e memorie legate fra loro. Guardati tutti e 22: in ognuno un gruppo legato è più grande di una FPGA, o nessuna divisione esiste (provate tutte dove si poteva). Senza gruppi legati da un ingresso: 0 rifiuti per posto su 436 chip.
- **Nessuna regressione.** 448 chip compilati con a5e90ee0 e con 9dfee42e: 316 compilavano già e danno documento e programma identici; 92 rifiutati prima ora compilano; nessuno che compilava ora si rifiuta.
- **Numeri di `memory_limits`.** 60 per core con N 4 e 120 con N 1 compilano anche con 1, 2, 3, 4, 8, 16 e 24 core con memoria, su tori con più righe (4 × 4, 8 × 4, 12 × 8), con 2 e 4 FPGA, e con memorie grandi accanto: 23 compilazioni su 23.
- **"Nessuna sistemazione esiste" dentro una FPGA è vero:** la scorciatoia di `memories_fit` (`somma <= posti * (posto - massima)`) è giusta, e `_pack` senza tetto prova tutto, saltando solo posti uguali.
- **Parole e non voci.** Contare le memorie larghe in voci invece che in parole quando si spostano fra le FPGA (guasto mio in `fronte.py`): lo prendono `golden.py` e `room`.
- **Numeri dei documenti:** 221 guasti con 221 nomi diversi; 74 pezzi del §3, 63 e 11; 563 casi fissati; 2.059 + 341 = 2.400 circuiti; 160 chip di `room`; 211 + 29 = 240 di `disco`.
