# Compilatore v4, prima parte: revisore esterno, giro 15 (commit 4a5e933b)

**Esito: NON PULITO. Critici 0, alti 1, medi 0, bassi 1.**

Nessun programma sbagliato trovato. L'alto è un chip valido rifiutato: è un caso di giudizio, vedi "Contro il mio voto" nel rilievo 1.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (eseguito):**
  - 2.527 chip miei a caso (`fuzz.py`): tutte le operazioni tranne la divisione, larghezze 1-300 bit, memorie con indirizzi fuori misura e più scritture, 1-8 FPGA, N da 1 a 8, tori anche 1 × 5, 7 × 1 e 9 × 1, L da 1 a 20. 2.427 compilati, tutti uguali all'interprete per 25 cicli. 46 rifiutati per i registri, tutti con R piccolo scelto apposta. 54 senza stato vivo.
  - PicoRV32 su 2 FPGA dalla riga di comando: VCPL 616 come nel documento, uguale all'interprete per 3.000 cicli con ingressi a caso.
  - `coverage_check.py rules` (78 pezzi, 68 con guasti) e `prove.py golden` (563 su 563). I guasti in `prove.py` sono 234, come scritto.
  - Ricerca delle memorie fra le FPGA: 600 casi di una forma mia (`split.py`, taglie ripetute), 638 con memorie grandi legate (`slots.py`), più quelli del rilievo 1.
  - I numeri di P3, P7 e P8 nel documento contro i log: uguali.
- **NON verificato:** P7, P8 e i Rocket non sono stati ricompilati (letti solo i log). La prova `room` con 1.600 casi non l'ho fatta tutta: 273 semi, tutti trovati. `guasti`, `mutants` e `reasons` non rifatti (girano altrove). La riga di comando è provata solo con PicoRV32.

## 1. ALTO: chip validi rifiutati quando un core pieno tiene una memoria grande e due piccole
`dividi4.py:51` (`memories_fit`) e `dividi4.py:153` (`_repack`); si vede da `fronte.py:130` (`spread_memories`).

**Che cosa succede.** `_pack` mette ogni memoria nel core più pieno che ha posto, partendo dalle grandi. Con due sole taglie, per esempio 14.000 e 9.300 parole in core da 32.768, mette insieme due grandi (28.000, il resto è perso). La sistemazione giusta è una grande e due piccole (32.600). Per tornare indietro dovrebbe cambiare troppe scelte, e finisce i passi.

**Prova** (`cd /tmp/x15-w; python real3.py asis`, compilatore intero, 3 semi). I chip sono fatti con `tied_memories` di `prove.py`. Ogni FPGA è riempita con core "una grande e due piccole", quindi una sistemazione esiste. "Legate" = memorie (quasi sempre della stessa taglia) che si leggono insieme.

| FPGA | Toro, N | Memorie | Legate a | Parole usate | Oggi | Con la correzione |
| --- | --- | --- | --- | --- | --- | --- |
| 4 | 8 × 4, 4 | 84 | 3 | 87 % | **rifiutato** | compila, uguale |
| 4 (altro ordine) | 8 × 4, 4 | 84 | 3 | 87 % | **rifiutato** | compila, uguale |
| 4 (altro ordine) | 8 × 4, 4 | 84 | 3 | 87 % | compila | compila, uguale |
| 2 | 12 × 4, 4 | 66 | 2 | 91 % | compila | compila, uguale |
| 3 | 12 × 4, 4 | 99 | 2 | 91 % | **rifiutato** | compila, uguale |
| 4 | 12 × 4, 4 | 132 | 2 | 91 % | **rifiutato** | compila, uguale |
| 4 | 4 × 2, 1 | 84 | 3 | 87 % | **rifiutato** | compila, uguale |
| 4 | 4 × 3, 1 | 120 | 3 | 83 % | compila | compila, uguale |
| 4 | 12 × 4, 4 | 120 | 4 | 83 % | compila | compila, uguale |

Messaggio del primo: `FPGA 1: nessun candidato sta nei limiti: [... le memorie (251700 parole) non stanno in 8 core da 32768 parole ...]`, dopo `no partition found, and at most 1000 choices were changed in each search`.

La sola ricerca fra le FPGA (`rate2.py`) perde 4 casi su 4 con 11 core pieni su 12 (92 %), anche con memorie non legate (semi 3 e 17). Sotto l'87 % non ho trovato rifiuti di questa forma.

**Perché conta.** Il LEGGIMI dice "fino al 94 % delle parole l'ha trovata 300 volte su 300". Qui si rifiutano 5 chip su 9 fra l'83 e il 91 %. È una forma che i documenti non nominano e che `sure_split` e `bank_beside` non fanno: poche taglie ripetute, dove conta quali vanno insieme.

**Contro il mio voto.** Il LEGGIMI scrive anche "sono casi a caso, non una garanzia", e il compilatore dice di non aver trovato una divisione. Chi legge quella frase come limite scritto può dare MEDIO. Ho dato ALTO perché è sotto il 94 %, capita spesso in questa forma e si toglie con poco.

**Correzione proposta, provata.** Quando `_pack` finisce i passi senza tetto, riprovare con `fullest=False` (il core più vuoto prima), che c'è già. Risultati:
- 9 chip su 9 compilano e sono uguali all'interprete;
- `rate2.py 0 100 fix`: 482 casi trovati su 484, compresi i 4 persi oggi. In 100 secondi ne fa 484 invece di 37;
- con la correzione nella sola `memories_fit`, `golden` resta 563 su 563. In `mano` fallisce solo `rooms`, per il caso "the limit arrives": con 0 passi vuole un rifiuto, e il secondo ordine trova il posto subito. Tolto quel caso, i 3.000 confronti di `rooms` con tutte le sistemazioni passano. Il caso va aggiornato.

Serve poi questa forma dentro `sure_split`, e il numero del LEGGIMI rimisurato.

## 2. BASSO: tre log in `risultati/` sono di prima del codice di oggi
Non sono fra quelli in corso su GitHub.
- `prove-room.txt` è del commit f562dccb: ha solo i 160 chip. I "1.600 casi di sole memorie ... posto trovato in tutti" (RISULTATI §1, P2) non hanno un log, mentre il LEGGIMI dice che quei numeri escono da `room --quanti 1600`.
- `prove-mano.txt`, stesso commit: `'found': 402`, `'moved, compiled and equal': 6`. Il codice di oggi fa altri casi (11 più quelli sull'ordine) e ne vuole almeno 7.
- `coverage-rules.txt` è del commit 06a689a6: dice 74 pezzi e 64 con guasti. Il documento dice 78 e 68, ed è giusto: rifatto adesso, esce 78 e 68.

Prova: `git log -1 -- lab/rtl-fpga/compilatore-v4/risultati/prove-room.txt` e `cat` dei tre file. **Correzione:** rifare i tre log.

## Provato e NON rotto
- **Programmi sbagliati:** nessuno nei 2.427 chip compilati, né in PicoRV32, né nei chip del rilievo 1 che compilano.
- **Memorie fra FPGA, altre forme:** taglie ripetute a caso, nessun posto mancato sotto il 93 %. Memorie poco più grandi di mezzo core, legate fino a riempire tutti i core: 2 mancati su 638, solo con ogni core occupato. Non li conto come rilievo.
- **Regole rotte a mano.** Queste 10 sono viste dalle prove:
  - seconda prova solo se tutti i semi falliscono per core pieno;
  - seconda prova solo per la prima FPGA;
  - primo tetto delle operazioni senza "quello che serve comunque" (due modi);
  - memorie spostate solo se le parole sono troppe, non se non si incastrano;
  - una ricerca sola con 5 o più FPGA;
  - posto doppio anche con N 1;
  - spostamento di alberi tenuto a parità con una FPGA;
  - controllo a parte che non guarda il valore iniziale delle copie dalla terza parola;
  - controllo a parte che guarda i core con memoria solo nelle prime 2 FPGA.
- **Una rottura non finita:** ordine dei gruppi cambiato solo con 8 FPGA. Passa `golden`, `mano`, `caso`, `errors`, `disco`, `comando`, `uguale` e `riparto`; `room` l'ho fermata prima della fine. È una rottura costruita apposta per un solo valore di F, quindi non la conto.
