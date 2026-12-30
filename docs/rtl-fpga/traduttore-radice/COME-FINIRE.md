# Come si arriva alla fine del traduttore (26/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- Verificato, letto nei rapporti `gstack/55`-`93` e nei tre della venticinquesima lettura: quanti difetti gravi per lettura e di che tipo.
- Verificato sul ramo comune (commit `270f477c`): quale versione del traduttore c'è, e che cosa aspetta l'innesto C (`docs/rtl-fpga/memory-images/PASSAGGIO.md`, paragrafo 2).
- NON verificato: quante letture mancano. Nei dati non c'è una tendenza che scende, quindi non si può calcolare.
- Verificato: la modifica 7 delle memorie da file, così com'è, non entra nel traduttore di oggi (`patch --dry-run` su `d2de953d`: 12 pezzi rifiutati, 10 in `netlist.py`). Va riportata a mano, come dice già il suo foglio.

## 1. I fatti
**Che cosa c'è oggi su `claude/agenti`:** il traduttore del 24/12 (`32104bed`), salvato con scritto NON FINITO: almeno 6 difetti critici aperti, i 5 del giro 11 e quello della ventiduesima lettura, che c'è anche lì (`C1_seven_segments.sv`: noi 0, Verilator 7f). Non è collegato a `converti.py`. Lo importano però alcuni programmi di prova: `opentitan/full.py` e `survey.py`, `memory-images/build_tree.py` e `proofs/`, `big-memories/proofs/`. Le 24 letture dopo hanno corretto quei difetti e tutti i critici trovati dopo.

**Le ultime letture** (tre lettori ciascuna; gravi = critici + alti diversi):

| Lettura | Critici | Alti | Avvisi che mancano | Programma che si rompe | Tempo troppo lungo |
|---|---|---|---|---|---|
| 13 | 0 | 6 | 2 | 1 | 3 |
| 14 | 0 | 4 | 2 | 0 | 2 |
| 15 | 0 | 7 | 5 | 1 | 1 |
| 16 | 0 | 7 | 6 | 0 | 1 |
| 17 | 0 | 7 | 7 | 0 | 0 |
| 18 | 0 | 8 | 8 | 0 | 0 |
| 19 | 0 | 4 | 3 | 0 | 1 |
| 20 | 0 | 4 | 4 | 0 | 0 |
| 21 | 0 | 5 | 3 | 1 | 1 |
| 22 | 1 | 9 | 7 | 1 | 1 |
| 23 | 0 | 5 | 4 | 0 | 1 |
| 24 | 0 | 6 | 6 | 0 | 0 |
| 25 | 0 | 5 | 4 | 0 | 1 |
| Totale | 1 | 77 | 61 | 4 | 12 |

- La colonna degli avvisi ne mescola due tipi. Fino alla lettura 19 molti sono "Verilator dà due risposte e noi non lo diciamo" (per esempio `gstack/73`, `gstack/76`); dalla 20 quasi tutti sono "Verilator non segue lo standard".
- **Che cos'è un avviso che manca** (tutti quelli delle letture 23, 24 e 25): Verilator non fa quello che dice lo standard, noi diamo lo stesso valore di Verilator, e non lo diciamo. Chi confronta noi con Verilator non vede differenze.
- **Il critico della 22** era un valore nostro sbagliato, diverso da Verilator, che c'era da sempre. È venuto fuori dopo le letture 17, 18 e 20, che avevano trovato solo avvisi.
- **Chi ha messo il voto ALTO agli avvisi che mancano:** la pagina per i revisori scritta in questo lavoro (`casi/round12/tools/helpers/reviewers_page.md`), non `CLAUDE.md`, che dice solo "zero critici o alti provati".
- **Un giro** (tre lettori, correzioni, prove, salvataggio) prende da una a due ore e mezza. La corsa corta su GitHub circa 4 ore con 4 macchine, quella intera di più.

**Che cosa aspetta l'altro lavoro (innesto C):** il suo foglio chiede quattro cose chiuse: lettura pulita, corsa intera a zero, esame ChiBench, chip interi. La modifica 7 cambia solo `front/`. Dalla lettura 22 a oggi le correzioni stanno quasi tutte in `standard.py`; `netlist.py` e `check.py` non sono cambiati, `execute.py` di 24 righe.

## 2. Le scelte
**Prima scelta: salvare prima una versione non finita?**
- **S1. No.** Su `claude/agenti` resta la versione con almeno 6 critici aperti fino a "pulito".
- **S2. Sì, con scritto NON FINITO**, dopo le correzioni della 25 e una corsa corta a zero. Non si collega a `converti.py`. L'altro account può riportare la modifica 7 e provarla; l'innesto C vero resta chiuso.
- **S3. Sì, e si apre anche l'innesto C** su quella versione.

**Seconda scelta: quando si dice "pulito"?**
- **P1. La regola di oggi:** tutti e tre i revisori a zero critici e zero alti, avvisi che mancano compresi.
- **P2. Contano i difetti nostri:** valore diverso da Verilator senza avviso, due risposte di Verilator senza avviso, programma che si rompe, minuti su codice normale, giudice che sbaglia. Un avviso che manca dove Verilator non segue lo standard si corregge lo stesso quando si trova, ma non ferma: diventa un limite scritto. Servono due letture di fila così, poi la corsa intera a zero.
- **P3. Come P2, con una lettura sola.**

## 3. gstack: `plan-ceo-review` (solo strategia, modo HOLD SCOPE, una decisione)
- **Il problema vero.** Il prodotto promette gli stessi valori di Verilator, mai uno diverso in silenzio. La regola di oggi misura anche un'altra cosa, l'elenco completo dei punti dove Verilator non segue lo standard, e quell'elenco non ha una fine nota.
- **Non fare niente costa:** l'altro account parte da una base con almeno 6 critici, e qui i giri continuano senza una data.
- **Che cosa c'è già:** il precedente del salvataggio NON FINITO del 24/12; tabelle e generatori che cercano gli avvisi senza bisogno di un lettore.
- **Architettura e dati:** S2 cambia solo `front/`, `casi/` e i documenti. `converti.py` non si tocca.
- **Che cosa può andare storto:** qualcuno prende la versione per finita (si scrive in cima e si avvisa il coordinatore); i programmi di prova elencati sopra cambiano risultato (si rifanno prima di salvare); due account cambiano `front/` insieme (chi prepara la modifica 7 lavora in una copia).
- **Sicurezza e segreti:** solo codice e circuiti di prova; controllo dei segreti prima del push, come sempre.
- **Prove:** corsa corta a zero prima di S2; corsa intera a zero prima di "finito".
- **Tempi e controlli dopo:** la corsa intera, ChiBench e i chip interi guardano i valori con il giudice, che il critico della 22 lo vede. Restano obbligatori.
- **Tornare indietro:** S2 è un merge normale, si annulla con un commit. P2 si cambia quando si vuole: gli avvisi trovati restano scritti.
- **Fuori:** innesto C, `converti.py`, ChiBench, chip interi.
- **Esito:** S2 e P2, con le quattro condizioni qui sotto. P3 no: con una lettura sola la 20 sarebbe bastata, e il critico è uscito due letture dopo.

## 4. Revisore esterno (un'altra istanza di Claude, solo i file e le domande)
Raccomanda anche lui S2 e P2. Ha provato 1 errore alto, 2 medi e 1 basso nei fatti (i critici sul ramo comune, i programmi che importano il traduttore, la colonna mescolata, `netlist.py` cambiato per la 22): i primi tre sono corretti sopra; il quarto riguarda `11` righe cambiate per la lettura 22, prima dell'intervallo che il testo conta. Le sue condizioni per P2:
1. Le due letture di fila valgono sullo stesso codice di traduzione: se cambia qualcosa oltre a `standard.py`, si riparte da zero.
2. Un avviso trovato si corregge prima di chiudere, e la correzione si rilegge.
3. I revisori continuano a cercare e a contare gli avvisi, con un voto a parte.
4. ChiBench e chip interi restano obbligatori prima dell'innesto C.

Con questa regola, delle letture dalla 13 alla 25 sarebbero passate solo la 20 e la 24, mai due di fila. La 25 no, per il tempo.

## 5. I limiti, se si dice sì
- "Pulito" vorrà dire: nessun valore diverso da Verilator senza avviso, nei circuiti provati. Non: uguale allo standard.
- Mancano ancora avvisi, e non si sa quanti: da 4 a 7 per lettura nelle ultime quattro. Chi confronta con Verilator non li vede, chi usa un altro simulatore sì.
- Al cliente va scritto: diamo i valori di Verilator 5.054, e l'elenco delle differenze dallo standard non è completo.
- Non c'è una data: un critico è uscito alla lettura 22, può uscirne un altro.
- S2 non apre l'innesto C, permette solo di prepararlo.

## 6. Decisione
**Presa da Mirco il 26/12/2026: S2 e P2.** Prima si salva su `claude/agenti` una versione con scritto NON FINITO, dopo una corsa corta a zero. Dalla ventiseiesima lettura "pulito" vuol dire due letture di fila senza difetti nostri, con le quattro condizioni del paragrafo 4, e poi la corsa intera a zero.

**Il conto delle letture di fila senza difetti nostri** (aggiornato a ogni lettura): 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42 e 43 non pulite. Il conto è a zero.
