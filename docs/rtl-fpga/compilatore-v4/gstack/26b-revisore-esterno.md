# Compilatore v4, prima parte: revisore esterno, giro 11 (commit 6863ab5a)

**Esito: NON PULITO. Critici 0, alti 5, medi 1, bassi 0.**

Nessun programma sbagliato trovato. I rilievi sono: chip validi rifiutati senza che sia scritto (A1, A2, A5), due regole del §3 che si possono rompere con le prove verdi (A3, A4), una prova e una frase che non dicono il vero (M1).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** letti il §3 del piano, LEGGIMI, RISULTATI, `compila4.py`, `fronte.py`, `dividi4.py`, `documento.py`, `tempi.py`, `registri4.py`, `processi.py`, `morti.py` e buona parte di `controlla4.py`. Eseguiti chip di quattro generatori miei contro l'interprete, i chip rifiutati anche con il compilatore di prima (a5e90ee0), e tre copie del compilatore con una riga cambiata contro le prove.
- **NON verificato:** P3, P7 e P8 (chip veri, 64 core, lr10): non rieseguiti. `guasti`, `mutants` e `reasons` interi: non rieseguiti (solo 4 guasti e la funzione `_fronte`). I log indicati come vecchi non sono stati giudicati. La fine di `controlla4.py` l'ho usata ma non riletta riga per riga.
- Programmi e chip delle prove: `/tmp/x11-w/`. Prima di tutto: `. /tmp/env.sh; ulimit -v 4000000; cd /tmp/x11-w`.

## Rilievi

### A1 — ALTO. Chip validi rifiutati per i registri, con i parametri di serie, e il limite non è scritto
**Dove:** `compila4.py:96-106` (la seconda prova parte solo per "programmi oltre"); `dividi4.py:129-160` (`_level` e `_repack` mettono ogni memoria nel core più vuoto senza guardare chi la usa); `LEGGIMI.md:39-42` (l'elenco dei motivi di rifiuto non nomina i registri).

**Prova** (`g.py`; chip in `fifo200.fnx` e `ring200.fnx`; R 2.048, Rn 256, L 14, semi 1 2 3):

| Chip | Macchina | Quanto è pieno | Compilatore | Stesso chip, divisione fatta a mano |
| --- | --- | --- | --- | --- |
| 200 memorie da 2 × 64 bit, ognuna con il suo registro | 1 FPGA, 8 × 1 (e 4 × 2), N 4 | istruzioni 17 %, memoria 1.600 parole su 65.536 | rifiutato con tutti e 3 i semi: `registri: nessun rimedio per i core [(0, (324, 327, 0)), (4, (324, 319, 0))]` | compila: programmi al più 3.115, registri 1.473 / 248, controllo 0 errori, 40 cicli uguali all'interprete |
| le stesse 200, più 2 memorie da 32.768 | 1 FPGA, 4 × 1, N 1 | istruzioni 34 % | rifiutato: rete 375 e 374 su 256 | compila: programmi al più 2.916, registri 1.017 / 248, 0 errori, uguale |

Comando: `python compila4.py fifo200.fnx --F 1 --toro 8x1 --memorie-ogni 4 --uscita X` → `NON COMPILATO`.
Nel secondo caso 4 parole di registro per memoria finiscono come copie nella rete perché le memorie si spargono senza guardare i legami; il rimedio (b) sposta un gruppo alla volta e si blocca.
Non è una regressione: anche a5e90ee0 li rifiuta (il primo per i registri, il secondo per le memorie).

**Correzione:** quando un candidato cade per i registri e ci sono memorie, un'altra prova che mette ogni memoria nel core con cui divide più valori (come fa O8), e i `next` dei suoi registri con lei. Se non si fa, scrivere nel LEGGIMI il quarto motivo di rifiuto con questi numeri.

### A2 — ALTO. "programmi oltre" esce con il chip al 31 %, e il LEGGIMI dice "più di circa il 70 %"
**Dove:** `dividi4.py:142-160` (si muovono solo le memorie; le altre istruzioni già nel core con memoria restano lì); `LEGGIMI.md:42`; `RISULTATI-compilatore-v4.md:120`.

Con N > 1 tutte le istruzioni delle memorie vanno in 1 core su N, sopra a quelle che KaHyPar ci ha già messo. Il core con memoria si riempie mentre gli altri sono quasi vuoti.

**Prova** (`a.py`, `a2.py`, `a3.py`, `avg.py`; 4 × 1, N 4, semi 1 2 3; memorie da 2 × 64 bit):

| Memorie / altre operazioni | Compilatore | Divisione fatta a mano: programma del core con memoria | Media dei 4 core |
| --- | --- | --- | --- |
| 400 / 0 | rifiutato: 4.647, 4.641, 4.752 parole | 3.969 | **31 %** |
| 400 / 500 | rifiutato: 4.583, 4.590, 4.576 | 3.969 | 44 % |
| 380 / 1.000 | rifiutato: 4.313, 4.314, 4.315 | 3.809 | 56 % |
| 400 / 1.500 | rifiutato: 4.483, 4.487, 4.505 | 3.969 | 69 % |

I programmi fatti a mano passano `controlla4.py` con 0 errori e sono uguali all'interprete per 40 cicli. A mano: nel core con memoria restano le `LLD`/`LST` e le istruzioni che mettono insieme quello che si legge lì; il resto va negli altri core.
La frase del 70 % porta a una decisione sbagliata: chi ha un chip al 31 % pensa che il rifiuto non dipenda dalla ricerca.
Anche a5e90ee0 rifiuta i due provati (400 / 0 e 380 / 1.000).

**Correzione:** nella seconda prova togliere dai core con memoria le istruzioni che non leggono e non servono a una memoria (KaHyPar con i vertici delle memorie fermi e un peso massimo per parte). In ogni caso correggere LEGGIMI e RISULTATI: con N > 1 conta quanto è pieno **il core con memoria**, non la media del chip.

### A3 — ALTO. §3.2: le memorie spostate fra le FPGA si possono spegnere nella riga di comando, e tutte le prove restano verdi
**Dove:** `compila4.py:259` (`_fronte`, `fits=o.fits`). È la strada che usa chi compila davvero.

**Prova:** copia in `mut7/` con solo `fits=o.fits` tolto da quella riga.
- Verdi: `golden` (563 su 563), `disco`, `comando`, `mano`, `room`, `divisione`, `riparto` (200), `caso`, `uguale`, `morti` (300).
- Ma chip di `room_case` che oggi compilano dalla riga di comando vengono rifiutati, 6 su 6 provati (semi 5, 6, 9, 11, 13, 17). Per esempio il seme 9: oggi `VCPL 41`; con la riga tolta `le memorie (92681 parole) non stanno in 3 core da 32768 parole`.
- Lo dice anche lo strumento del progetto: `coverage_check.py mutants --modules compila4 --functions _fronte` finisce con `NOT SEEN: compila4 | _fronte | without argument fits` e `FAILED`. Quella riga non è in `mutants.txt`.

**Correzione:** in `disco` (o in `golden`) almeno un chip in cui le memorie si spostano davvero, sulla strada su disco: per esempio `room_case(9)`. E un guasto con quel nome in `prove.py` e in `rules.txt`.

### A4 — ALTO. §3.4: la seconda prova quando il programma è troppo lungo si può spegnere per N > 1, e tutte le prove restano verdi
**Dove:** `compila4.py:99`. Il piano dice "lo stesso si fa quando il programma di un core esce troppo lungo", per ogni N. Il chip che lo prova (`many_memories([13458, 10068], [], 508)`) ha solo N 1, in `prove.py` e in `golden.py`.

**Prova:** copia in `mut1/` con `if not W.memorie or o.N > 1 or not str(e)...`.
- Verdi: `room` (200), `mano`, `golden` (563 su 563), `disco`, `comando`, `divisione`, `caso`, `uguale`, `morti`, `riparto` (300).
- Ma `retry61.fnx` (`many_memories([19224, 1811, 30466], [], 414)`, 8 × 1, N 4, seme 1): oggi `VCPL 2856`; con il cambiamento `programmi oltre 4096 parole: {0: 4167}`.
- Con il compilatore di oggi il mio generatore (`h.py`) trova 4 chip su 129 che si salvano solo così (semi 50, 61, 75, 100; N 4 e N 2).

**Correzione:** aggiungere `retry61` a `level_memories` e a `golden.py`, con un guasto per N > 1.

### A5 — ALTO. Con N 1 un chip che compila su 1 FPGA si rifiuta su 2, 3 e 4
**Dove:** `fronte.py:119-142` (`spread_memories`) con `dividi4.py:41-51` (`memories_fit`).

Con N 1 un core ha 16.384 parole, oppure 32.768 se nella FPGA c'è una memoria più grande di 16.384. Quindi **aggiungere** una memoria grande può far entrare le altre. La ricerca parte dal gruppo più grande e lo scarta subito, perché da solo non ci sta: non prova mai a metterlo insieme alla memoria grande.

**Prova** (`b2.py`, chip `tie.fnx`: tre memorie da 11.000 lette dalla stessa parola, una da 20.000; toro 2 × 1, N 1):
- `--F 1`: `VCPL 142`, uguale all'interprete per 200 cicli.
- `--F 2`, `3`, `4`: `NON COMPILATO: ... le memorie (33000 parole) non stanno in 2 core da 16384 parole`. Tenere tutto in una FPGA va bene, ed è quello che fa `--F 1`.
- Lo stesso con 3 × 9.000 + 17.000 e 3 × 8.200 + 16.400.
- Sulla sola ricerca (`b.py`): 4.000 casi a caso, 2.169 con una soluzione, 26 rifiutati.

Il LEGGIMI (riga 44) scrive la regola di una sola URAM, ma non che con più FPGA il chip può essere rifiutato mentre con una compila. È un caso raro, con N 1; il valore di serie è 4. Anche a5e90ee0 lo rifiutava.

**Correzione:** in `spread_memories`, durante la ricerca, usare per N 1 il posto da 32.768 finché resta da mettere una memoria più grande di 16.384, e fare il controllo vero alla fine. Oppure scriverlo nel LEGGIMI.

### M1 — MEDIO. I "4 chip con le memorie spostate fra le FPGA" non spostano niente, e il guasto "memories not moved between FPGAs" sfugge
**Dove:** `prove.py:929` (`split_memories`), `prove.py:2170`, `golden.py:115`; `RISULTATI-compilatore-v4.md:31` ("memorie spostate fra le FPGA (4 chip compilati ed eseguiti ...)").

**Prova:**
- `mk5.py` conta le chiamate a `spread_memories` nei 4 chip: 0, 0, 0, 0. La divisione della fase 2 li mette già a posto da sola.
- `mk6.py` esegue il guasto `memories not moved between FPGAs` con la prova che gli è assegnata: nessun `SBAGLIATO`, `compiled and equal: 4`. Quindi sfugge.
- Con lo stesso cambiamento (`mut9/`) `mano` resta verde. Se ne accorgono `room` e un solo caso di `golden`, `rich 109`; il caso `memories moved to other FPGAs` non cambia.

La regola sulla strada in memoria è quindi protetta (in `room`, 43 chip su 200 spostano davvero), ma la frase dei RISULTATI è falsa e il guasto non può risultare "preso" con quella prova.

**Correzione:** usare in `split_memories` chip che si spostano davvero (semi 5, 6, 9, 11 di `room_case`) e controllare nella prova che `spread_memories` sia stata chiamata e abbia trovato una divisione. Poi rifare la frase.

## Provato e confermato
- **Programmi giusti:** 1.492 circuiti del mio generatore (`d.py`: memorie da 1 a 64 bit, più letture e scritture, indirizzi da ingressi, F 1-8, N 1-4, L 1, 3 e 14, uno o due passi, stato tenuto o no): 1.305 eseguiti e uguali all'interprete, **0 sbagliati**, 0 cadute, nessuno oltre 10 s. 187 rifiutati o senza stato vivo.
- **Rifiuti per mancanza di posto:** su 3.000 semi (`d2.py`, solo R 2.048) 261 rifiuti confrontati con tutte le divisioni possibili dei gruppi: in **nessuno** esisteva una sistemazione. A5 viene da un chip costruito apposta.
- **Tempo:** `spread_memories` non esplode. 193 gruppi impossibili su 8 FPGA: 0,6 s. 2.180 gruppi al 94 %: 7 s. 5.640 gruppi su 8 × 324 core all'86 %: 145 s. `_pack` e `_level` con 467 memorie in 81 core quasi pieni: al più 0,2 s.
- **Regressioni:** nessuna trovata. Fra il giro 9 e il 10 cambiano 4 impronte di `golden.txt` (3 "placed again" e `rich 109`), come dicono i RISULTATI, e se ne aggiungono 3.
- **Prove rifatte:** `golden.py` 563 su 563; `coverage_check.py rules` 72 pezzi, 62 con guasti, 10 no.
- **Guasti:** "program too long: no second arrangement", "memories moved without what reads them" e "memories moved also in a split given by hand" sono presi.
