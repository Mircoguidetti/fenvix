# Review del codice e dei risultati del compilatore v4, prima parte (giro 6, 23/12/2026)

Skill gstack `review`, "full review" con `--all-specialists` (specialisti fatti uno dopo l'altro da chi scrive), su tutti i file di `lab/rtl-fpga/compilatore-v4/`
e su `RISULTATI-compilatore-v4.md` contro `risultati/`. Piano: `PIANO-compilatore-v4.md`. PR type: application. I file `*b-revisore-esterno.md` non li ho letti.

**Esito: 0 critici, 1 alto, 1 medio, 1 basso. NON PULITO.**

In breve: **nessun programma sbagliato trovato, e nessuna regola del piano violata dal codice di oggi.** I rilievi del giro 5 sono chiusi. L'alto è dello stesso tipo dei giri 4 e 5: tre regole
del §3 si possono rompere, tutte insieme, e `prove.py` resta verde, guasti compresi (117 su 117). La più importante è la divisione fra le FPGA di serie. Il compilatore non va toccato:
bastano tre prove, già provate.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo (al più 2 processi miei, `ulimit -v 4000000`), sul codice di oggi:** `prove.py` mano, comando, divisione, disco, morti (con PicoRV32 e 3x3), caso: gli stessi numeri dei log.
  `uguale` e `riparto` (con `--quanti 1600`): anche loro gli stessi numeri. Rocket piccolo con 1 e 8 FPGA e PicoRV32 con 1, ricompilati: 1.517, 1.731, 597. I 399 circuiti con ogni FPGA da sola: ricontati.
- **Prove mie** (`/tmp/rv-c6gs/`): guasti nel codice (`mut.py`); 3.054 circuiti che `caso` non fa, con catene di mux, memorie anche senza istruzioni, F fino a 8, N fino a 5 (`strani.py`):
  0 sbagliati; circa 33.000 guasti a caso nel programma finito: nessuno cambia i risultati del modello senza che il controllo a parte lo veda.
- **Riletto contro i file:** VCPL, registri, programmi, semi e tempi di P7 e P8 dai rapporti JSON; i due passi; P3 e P4; i conti dei 117 guasti per capitolo; il 3.601 di `divisione-urgenti`.
  Tornano, tranne B1. I moduli del compilatore hanno gli stessi `sha256` di quelli che hanno fatto lr10 (`/tmp/v4/p8/codice.sha`); diversi solo `esegui.py` e `prove.py`.
- **NON verificato:**
  - il 64 core, lr10 e il 3x3 non ricompilati né rieseguiti (letti log e rapporti); i numeri RIPORTATI da `o8-memorie`; i voti dell'altro revisore nella tabella del §4;
  - i 117 guasti li ho corsi sulla copia con i tre guasti di A1, semi 0-299, non sul codice pulito; quelli da 5.000 li ho solo letti nel log;
  - **il limite dei processi insieme** (`processi.py:35`): volevo provare un guasto che lo toglie, ma il comando è stato bloccato dai permessi della sessione, e avrebbe superato i 2 processi concessi. Non l'ho rifatto in altro modo.
- Il codice non è cambiato durante la revisione (`diff -r` con la copia dell'inizio), e nel repo ho scritto solo questo file.

## ALTO

### A1. Tre regole del piano si possono rompere e tutte le prove restano verdi (`fronte.py:100`, `registri4.py:294-297`, `dividi4.py:119`)
I tre guasti **insieme** in una copia: mano, comando, divisione, uguale, riparto, caso, disco, morti "TUTTO BENE"; guasti 117 presi su 117.

| Regola del §3 | Guasto | Che cosa succede | Perché non si vede |
| --- | --- | --- | --- |
| **3.2** "divisione fra FPGA …: funzioni della fase 2 nello stesso ordine di `compila_fpga.py`" | senza `--divisione` le FPGA si dividono a caso (`a_caso=Random(4)`) e non con KaHyPar | Rocket piccolo, 4 FPGA: km1 da 2.987 a 17.534, VCPL da **1.220 a 1.766**. PicoRV32, 4 FPGA: da 586 a 618. lr10 e il 3x3 usano questa strada | P1 con F > 1 dà sempre la stessa divisione a caso a tutti e due i compilatori (`prove.py`, `uguale_uno` e `catene`): quella di serie non è mai confrontata con la fase 2 |
| **3.6** "al più 8 giri **in tutto** fra i rimedi, poi quel seme si scarta" | i giri del solo rimedio (a) non si contano | su 2.000 circuiti stretti 5 candidati fanno 9 o 10 giri, e 2 di questi sono accettati (semi 1851 e 6519, 10 giri) | il guasto che c'è prova solo "3 invece di 8"; nessuna prova conta i giri |
| **3.4** con N = 1 "`dividi._posti` fino a 8 core" | `<` al posto di `<=`: con 8 core si passa alla ricerca locale | toro 4 × 2, 60 circuiti: 59 divisioni diverse, 32 VCPL diversi, da −2 a +4 cicli | P1 prova 1, 2, 4, 6, 9 e 12 core, mai 8 |

- Il primo pesa più degli altri due, che cambiano poco. Con altri sei modi di dividere a caso (cinque semi e un giro fisso) `mano` diventa rossa, ma per fortuna: qualcuno dei 10 semi fissi di `rimedi`
  non sta più nei registri. Non è una prova di quella regola: col seme 4 non succede. Anche `alfa=0` passa `mano`.
- Quindi "ogni frase del §3 del piano riletta cercando un guasto che le prove prendano" (`RISULTATI`, §4, giro 5) promette troppo, e la riga P1 non dice che con F > 1 la divisione è data dalla prova.
- **Correzione, provata** (`correggi.py`): (a) P1 anche con la divisione di serie, F 2-4; (b) contare le chiamate a `registri4.scegli` in ogni `sistema`: al più 9; (c) con N 1 su 4 × 2 `o8.posti` non si deve chiamare.
  Col codice di oggi 0 sbagliati (300 circuiti, 383 calendari con rimedi, 6 divisioni); coi guasti 299 su 300, 3 e 6 su 6. Più i tre guasti in P6.

## MEDIO

### M1. "Ogni opzione della riga di comando" è provata, ma `--processi` no (`compila4.py:364`, `prove.py`, `opzioni`)
Lo dicono `RISULTATI` (riga P2, prove mirate), `LEGGIMI.md` ("controlla ogni opzione") e il commento di `opzioni`. Guasto mio: `main` passa 1 al posto di `x.processi`. `prove.py comando`: 12 e 13 giuste, "TUTTO BENE".
- Le altre parti non passano da `main`, quindi non lo possono vedere. Il programma resta giusto; cambiano tempo e memoria, che su lr10 contano (circa 5 GB per processo).
- **Correzione:** in `opzioni()` guardare il numero che arriva a `compila_su_disco`, più il guasto in P6; oppure scrivere "ogni opzione tranne `--processi`".

## BASSO
- **B1. "P7 sta sotto i 10 minuti"** (`PIANO`, §4, "Dove girano le prove"): 594 s è la sola compilazione con N 4; P7 chiede anche l'esecuzione, altri 214 s (`p7-c64-n4-esegui.txt`), in tutto 13 minuti e mezzo.
  **Correzione:** "circa un quarto d'ora per ogni N".

## Le correzioni del giro 5, rilette
| Rilievo | Esito |
| --- | --- |
| A1 catene di mux, memorie dove c'è posto, N senza un passo di O8 | fatto: `catene()` e i casi nuovi di `limiti()`; i guasti sono in P6 e presi |
| B1 tre guasti presi solo con i semi di serie | fatto: caso fisso o semi fissi; nel log da 5.000 sono presi |
| B2 due rami senza prova | fatto: `SOLO_VIA` e `RITARDI_E_ALBERI` in `rimedi()`, guasti presi |
| B3, B4 frasi e tabella | fatto: 399 circuiti (ricontati), 12,94 GB, tabella del §4 intera |

## Il piano §3 e gli specialisti
- **3.1-3.9:** tutti fatti, e giusti in tutte le prove. Regole senza una prova: A1. **Prove:** A1, M1. **Prestazioni, affidabilità, contratto ISA v2, sicurezza, manutenzione, semplificazione, trasversale:** niente di
  serio. **Migrazioni, macchine a stati, interfaccia:** non c'entrano. **Gate edits:** none, nessun controllo allentato in `prove.py`.
- La versione installata della skill dice di non fare checklist e specialisti; li ho fatti lo stesso, come chiede `CLAUDE.md`. Non ho lanciato altri agenti né la telemetria della skill. L'altra voce è il revisore esterno del giro.

`Pre-Landing Review: 3 issues (1 alto, 1 medio, 1 basso)`
