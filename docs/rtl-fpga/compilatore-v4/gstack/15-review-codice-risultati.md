# Review del codice e dei risultati del compilatore v4, prima parte (giro 5, 23/12/2026)

Skill gstack `review`, "full review" con `--all-specialists` (specialisti fatti uno dopo l'altro da chi scrive), su tutti i file di `lab/rtl-fpga/compilatore-v4/`
e su `RISULTATI-compilatore-v4.md` contro `risultati/`. Piano: `PIANO-compilatore-v4.md`. PR type: application. `11b`, `12b`, `13b` e `14b` non li ho letti.

**Esito: 0 critici, 1 alto, 0 medi, 4 bassi. NON PULITO.**

In breve: **nessun programma sbagliato trovato, e nessuna regola del piano violata dal codice di oggi.** Le correzioni del giro 4 ci sono e funzionano. L'alto è dello stesso tipo
del giro 4: tre regole scritte nel §3 si possono rompere, anche tutte insieme, e `prove.py` intero dice ancora "TUTTO BENE". È alto perché la definizione dei voti nomina proprio questo caso;
l'effetto sarebbe un Vcycle più lungo o un chip rifiutato, non un programma sbagliato. Il compilatore non va toccato: bastano tre prove, che ho già provato.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo (al più 2 processi miei, `ulimit -v 4000000`):** `prove.py` mano, comando, uguale, divisione, riparto, disco e caso (2.000 semi): tutto bene. `prove.py guasti --da 5000`:
  95 guasti su 98 (B1). `esegui.py` sul 3x3 dal reset: uguale, 0 uscite su 20 cambiano, come scritto. Rocket piccolo con 1 e 8 FPGA e PicoRV32 con 1, ricompilati: 1.517, 1.731 e 597, gli stessi numeri.
- **Prove mie** (`/tmp/rv-c5gs/`): 48 guasti nel codice, uno per volta, ognuno contro tutte le prove tranne `morti` e `guasti`; 1.200 circuiti strani (`strani.py`); circa 28.500 guasti a caso nel programma finito (`rompi.py`).
- **Riletto contro i file:** tabelle di P1-P8, registri, programmi, semi e passi dai rapporti JSON, i due passi, i conti dei 98 guasti per capitolo, le citazioni di `o8-memorie` e `divisione-urgenti`.
  Tornano, tranne B3 e B4. Il compilatore è lo stesso che ha fatto lr10 (`sha256` uguali a `/tmp/v4/p8/codice.sha`; diversi solo `esegui.py` e `prove.py`).
- **NON verificato:** il 64 core e lr10 non ricompilati né rieseguiti (letti log e rapporti); `prove.py morti` con PicoRV32 e 3x3 non rifatto (senza chip sì); i voti dell'altro revisore nella tabella del §4.
- Il codice non è cambiato durante la revisione (`diff -r` con la copia dell'inizio), e nel repo ho scritto solo questo file.

## ALTO

### A1. Tre regole del piano si possono rompere e tutte le prove restano verdi (`fronte.py:89`, `dividi4.py:94`, `dividi4.py:22`)
Ho messo i tre guasti **insieme** in una copia e ho lanciato `prove.py` intero, guasti compresi: "TUTTO BENE", 98 presi su 98, stessi conteggi di oggi (`tre.txt`).

| Regola del §3 | Guasto | Che cosa succede | Perché non si vede |
| --- | --- | --- | --- |
| **3.2** "catene, letture anticipate, …: nello stesso ordine di `compila_fpga.py`" | il FNX-IR esce senza le catene di mux riscritte | catena di 60 mux, 4 core: VCPL **921** invece di 192 (1 FPGA) e di 185 (2 FPGA, un'altra divisione); la fase 2 dà 192 e 185. Rocket piccolo, 1 FPGA: 1.575 invece di 1.517; con 8 FPGA però scende da 1.731 a 1.456 | il passo cambia qualcosa in **0 circuiti su 500** di `uguale` e **0 su 2.000** di `caso`. Nei chip grandi conta: 33.545 mux nel 64 core, 50.155 in lr10 (rapporti JSON) |
| **3.4** una memoria senza `LLD` né `LST` va "in un core con memoria **dove c'è posto**" | va sempre nello stesso core con memoria | 4 memorie da 15.000 parole, 4 core, N 2: rifiutato, "le memorie non stanno in 2 core". Oggi compila (VCPL 49, uguale all'interprete) | l'unico caso con due core (45.000 parole) sta anche mettendole tutte nello stesso |
| **3.4** posti con memoria: "per gli altri [N] il passo 1 (`x + y` multiplo di N)" | passo 0 per N 3, 5, 6, 7, 9 (con passo 2, lo stesso) | toro 3 × 3, N 3, 6 memorie: rifiutato dal controllo, "memoria in un core senza memoria". Oggi compila (VCPL 79, uguale) | `limiti()` conta quanti posti ci sono per riga, non dove sono; l'unica compilazione con N 3 è su un toro di una riga |

- Quindi P6 non ha ancora "almeno uno per ogni regola del §3" (piano §4), P1 non ha mai provato le catene, e la frase di `RISULTATI:96` sulle righe cambiate a macchina "per non lasciare altri buchi" promette troppo.
- **Correzione, provata** (`correggi.py`, tutto in `limiti()`): una catena di 60 mux contro la fase 2 con F 1 e 2, ed eseguita; il caso `chip_memorie(4, 15000, 1)` su 4 core con N 2; ogni posto con
  `(x + y) % N == 0` per gli N non di O8, sui tori che ne sono multipli. Col codice di oggi `mano` passa; con ognuno dei guasti (il terzo in due modi) dice NON PASSA. Più i tre guasti in P6.

## MEDI
Nessuno.

## BASSI

- **B1. Tre dei 98 guasti si prendono solo con i semi di serie** (`prove.py:1226`, `:1237`, `:1240`). Con `prove.py guasti --da 5000` esce NON PASSA: "memorie senza istruzioni nel core 0", "si spostano anche le memorie"
  e "il riparto cambia la divisione sotto" sono presi 0 volte su 300 (di serie 1, 3 e 1). "98 su 98" (`RISULTATI:32`) è vero per i semi 0-299. **Correzione:** per questi tre fissare i semi che li prendono, come `SOLO_INSIEME`, o scrivere un caso apposta.
- **B2. Due rami che salvano chip validi non hanno una prova** (`compila4.py:123`, `registri4.py:222`). Non sono regole scritte nel piano. Senza il primo, i semi 5875 e 6115 di `caso` con `--sposta` si fermano con
  `ErroreParti` (oggi VCPL 192 e 56, uguali); capita 2 volte su 3.000. Senza il secondo (chi legge una copia se ne va), 14 chip stretti in più su 2.000 sono rifiutati (1.581 compilati invece di 1.595). Tutte le prove restano verdi. **Correzione:** il seme 5875 con `--sposta` in `rimedi()`, e un seme per il secondo.
- **B3. "In un quarto dei circuiti ogni FPGA gira anche da sola"** (`RISULTATI:27`): sono 399 su 2.059 eseguiti, il 19 % (`raro.py`), perché con una FPGA sola non si fa. **Correzione:** "in 399 circuiti".
- **B4. Testo di `RISULTATI`.** La riga vuota alla 95 spezza la tabella: il giro 4 non si vede come riga. E "l'interprete di serie su lr10 da solo passa il tetto di 13,5 GB": nel log 13,50 GB è tutta la macchina,
  l'interprete era a 12,94 GB quando è stato fermato. **Correzione:** togliere la riga vuota; scrivere "è stato fermato a 12,94 GB, con la macchina a 13,5".

## Le correzioni del giro 4, rilette
| Rilievo | Esito |
| --- | --- |
| A1 senza memorie N non conta; W con N > 1 | fatto: due casi in `limiti()` e due guasti, presi anche con `--da 5000`. Altre regole dello stesso tipo restano: A1 di questo giro |
| M1 conti di ingressi e costanti nel riparto | fatto: `in_piu` in `veri`; i due guasti presi; il documento dice che cosa guarda |
| M2 uscite del 3x3 che non cambiano | fatto: corsa a caso con e senza stato morto (17 e 12 uscite su 20), `esegui.py` e `esegui_grande.py` le contano; dal reset ricontrollato: 0 su 20 |
| B1, B2 frasi su Rocket e 3x3 | fatto: 1.220 e 1.731; 2.094 |
| B3 file scritto prima del controllo | fatto: `disco_ferma` guarda i file, guasto preso |
| B4 memoria dell'interprete | fatto: log salvato (resta la frase di B4 qui sopra) |
| B5 durata di `prove.py` | fatto: "circa 7 minuti" |

## Che cosa ho provato a rompere senza riuscirci
- **1.200 circuiti strani** con registri da 512 a 2.048: larghezze da 1 a 200 bit, moltiplicazioni, spostamenti variabili, confronti con segno, memorie da 1 a 1.000 voci e fino a 70 bit con 4 scritture, `next` uguale al
  registro o a una costante, nessun registro, F fino a 8, tori 5 × 1 e 2 × 7, N da 1 a 9, L da 1 a 30, semi 0, ripetuti o enormi. 1.175 eseguiti, 0 sbagliati, 0 rifiutati per i registri; 25 senza stato vivo.
- **Programma finito guastato a caso** (campi, `NOP`, ordine, caselle, padroni, copie, ingressi, uscite, memorie, tabelle, VCPL): 28.547 visti dal controllo a parte. Degli altri, 2 cambiano qualcosa nel modello severo: un VCPL di −1 in un
  programma vuoto, che `scrivi_file` rifiuta. Il resto è innocuo per tutti e due.
- **Guasti nel codice che non si vedono ma non sono regole del piano:** margini e durata dei ritardi, un core solo per giro, ordine fra candidati pari anche nell'`XSEND`, opzioni incompatibili, casi che non possono capitare (due memorie nello stesso gruppo). Non li conto.
- **Osservazione, non un rilievo:** i posti sul toro crescono in fretta: lo stesso chip piccolo prende 2 s su 18 × 18, 13 s su 24 × 24, 246 s su 32 × 32; su 45 × 45 non aveva finito dopo 500 s. È la ricerca di `o8.py`; i tori del piano arrivano a 18 × 18.

## Il piano §3 e gli specialisti
- **3.1-3.9:** tutti fatti e giusti in tutte le prove. Regole senza una prova: A1. **Prove:** A1, B1, B2. **Prestazioni:** l'osservazione qui sopra. **Affidabilità, contratto ISA v2, sicurezza, manutenzione, semplificazione,
  trasversale:** niente di serio. **Migrazioni, macchine a stati, interfaccia:** non c'entrano. **Gate edits:** none, lette le righe tolte da `prove.py` nell'ultimo commit: nessun controllo allentato.
- La versione installata della skill dice di non fare checklist e specialisti; li ho fatti lo stesso, come chiede `CLAUDE.md`. L'altra voce è il revisore esterno del giro, non lanciata da qui.

`Pre-Landing Review: 5 issues (1 alto, 4 informativi)`
