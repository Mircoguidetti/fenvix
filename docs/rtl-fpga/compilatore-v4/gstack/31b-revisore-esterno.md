# Compilatore v4, prima parte: revisore esterno, giro 16 (commit 8928ffd1)

**Esito: NON PULITO. Critici 0, alti 2, medi 0, bassi 0.**

Nessun programma sbagliato trovato. I due alti: un chip valido rifiutato con le memorie al 14 % del posto, dentro la zona che il LEGGIMI chiama "certa"; e la regola "le memorie ci stanno?" che si può rompere con tutte le prove verdi.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (provato, non rotto):**
- **Programmi sbagliati:** 5.796 chip miei (`fuzz.py`, semi da 1000 in su). Hanno registri fino a 130 bit, `mul`, spostamenti con quantità larghe, `repl`, confronti con segno, registri che si copiano fra loro, memorie da 1 a 257 voci con più scritture e indirizzi fuori misura, F 1-8, N 1-8, L 1-30, tori 1 × 3, 5 × 1, 7 × 2, registri scarsi in un caso su tre. 4.868 compilati, tutti uguali all'interprete per 25 cicli. 819 rifiutati per i registri, 109 senza stato vivo, 0 diversi, 0 errori strani.
- **PicoRV32** con F 3 (toro 5 × 3, N 5) e F 7 (toro 2 × 2, N 2), L 9, ingressi a caso: 60 cicli uguali. Non il firmware intero.
- **Formula del posto certo**, con gruppi come li conta il codice: 4.000 casi vicino al limite, con `m` e `g` veri e zero scelte cambiate, tutti trovati; 1.263 chip costruiti così, compilati e uguali, 0 rifiuti. La formula regge; è `g` che il LEGGIMI descrive male (A1).
- **Quanto spesso la ricerca manca:** rifatte le righe `same_mix` (tutte) e `sure_split` 94 % e 97 %: stessi numeri. Su altri 300 semi: `same_mix` 300/300/298/291/262, `sure_split` 299 e 289. Quattro forme mie (`shapes.py`): niente di mancato fino al 90 %.
- **Tempo della ricerca:** 3.840 memorie al 100 %: 82 s, come dice il LEGGIMI ("un minuto o più").
- **Regole rotte da me:** 16 cambiamenti provati (`breaks.py`). 13 visti. Dei 3 non visti dalle prove brevi, uno è A2, uno (memoria delle risposte con la sola somma come chiave) lo vede `prove.py room --quanti 1600`, uno (somma e numero di memorie) non è una regola del §3 e non lo conto.
- **Numeri:** 245 guasti, 563 casi `golden`, 79 / 69 / 10 pezzi del §3, conti di P2, VCPL di P3, P7 e P8, tabella dei limiti (2, 3 e 12 rifiuti su 32): tornano con codice e log.

**NON verificato:** Rocket, 3x3, 64 core e lr10 non rifatti (letti solo i log); `guasti`, `mutants` e `reasons` non rifatti (girano su GitHub Actions); il confronto su "80.000 casi" di RISULTATI §4 non rifatto.

## A1 — ALTO: chip valido rifiutato al 14 % del posto, dentro la zona "certa"
**Dove:** `fronte.py`, `memory_groups` e `prepara` (`g, letture = ANT.anticipa(f)`, poi `dividi_fpga` e `spread_memories` su quel `g`); LEGGIMI, "Dove il posto è certo".

**Che cosa succede.** Una tabella piccola si legge a un indirizzo che viene da un ingresso. Il dato va in registri d'indirizzo, e nel ciclo dopo ogni registro legge la sua memoria grande. È una forma comune (banco dei registri letto con l'istruzione in ingresso, poi memoria dati).
La divisione fra le FPGA si fa sul chip con **tutte** le letture anticipate. La lettura anticipata di ogni memoria grande contiene il `next` del suo registro d'indirizzo, cioè la lettura della tabella. Così tutte le memorie risultano legate alla tabella e finiscono in un solo gruppo, che deve stare in una FPGA.
Nel chip non sono lette insieme: ognuna ha il suo indirizzo e la sua uscita, e la tabella si legge un ciclo prima.

**Prova** (`python /tmp/x16-w/tied8.py`):

| F | Core con memoria per FPGA | N | Memorie | Posto usato | Parole / limite certo | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 8 | 4 | 4 | 32 da 4.000 | 12 % | 128.016 / 888.448 | compila, uguale |
| 8 | 4 | 4 | 37 da 4.000 | **14 %** | 148.016 / 888.448 | **RIFIUTATO** |
| 8 | 16 | 1 | 33 da 8.000 | **13 %** | 264.016 / 1.009.024 | **RIFIUTATO** |
| 4 | 4 | 4 | 34 da 4.000 | **26 %** | 136.016 / 444.224 | **RIFIUTATO** |

Il limite è calcolato mettendo in `g` una memoria grande più la tabella. Dalla riga di comando, `cli/t.fnx` (37 memorie) con `--F 8 --toro 4x4` si ferma con "le memorie (148016 parole) non stanno in 4 core". Lo stesso chip con `--F 1 --toro 5x4` compila ed è uguale: 20 core bastano, 128 no.

**Il posto c'è** (`python /tmp/x16-w/tied.py`, F 2, 54 memorie, 216.016 parole contro 222.112 "certe"):
- con le memorie metà e metà, i registri d'indirizzo accanto alla tabella e nessuna lettura anticipata, lo stesso compilatore dà un programma con 0 errori del controllo, uguale all'interprete per 40 cicli;
- senza la tabella, lo stesso chip compila com'è;
- il rimedio scritto non funziona: la stessa divisione data al compilatore si ferma con `ErroreDividiFpga: pozzi dello stesso vertice in due FPGA`.

**Correzione proposta.** Se con tutte le letture anticipate il posto non si trova, rifare la divisione senza anticipare le letture il cui indirizzo del ciclo dopo dipende da una lettura non anticipabile: restano accanto alla loro memoria, e i gruppi si sciolgono. Aggiungere questo chip a `room` e un guasto. Se non si corregge: scrivere nel LEGGIMI che `g` conta anche le memorie il cui registro d'indirizzo viene da una lettura con indirizzo da un ingresso, e che lì `--divisione` non aiuta.

## A2 — ALTO: "le memorie ci stanno?" si può rompere con le prove verdi (§3.2)
**Dove:** `dividi4.py:51`, `memories_fit`: `if sum(words) <= places * (room - max(words)):`

**Guasto:** spostare una parentesi: `places * room - max(words)`. Il compilatore crede che ci stiano memorie che non ci stanno (4 da 17.000 in 3 core), quindi non sposta niente fra le FPGA e rifiuta. È la regola "se in una FPGA le memorie non ci stanno, prima di rifiutare si rifà la divisione".

**Prova che il guasto conta** (`python /tmp/x16-w/fits2.py`): 60 chip con memorie da 16.500-18.500 parole. Com'è adesso compilano tutti; col guasto **23 su 60 sono rifiutati**. Esempio: F 2, 5 core con memoria, 10 memorie da 16.767 parole.

**Prova che nessuna prova lo vede** (copia guasta in `/tmp/x16-w/g12`):
- `prove.py room --quanti 1600`: TUTTO BENE (160 chip, 1.600 e 400 divisioni trovate);
- `prove.py mano`: TUTTO BENE;
- `caso`, `uguale`, `disco`, `divisione`, `riparto`, `comando` con `--quanti 100`: TUTTO BENE;
- tutta la serie di prove che usa `coverage_check.py mutants`, con i 563 casi di `golden`: niente.

**Perché sfugge:** fino a 2 core i due confronti sono equivalenti, e `rooms` ne prova al più 3, con misure a caso; `split_found` giudica la divisione con la stessa `o.fits` guasta. `mutants` toglie un termine o cambia un segno, ma non sposta parentesi.

**Correzione proposta.** In `rooms` casi da 3-5 core con memorie poco sopra metà core (per esempio 4 da 17.000 in 3 core: no; 3: sì); in `split_found` un giudizio che non usi `o.fits`; questo guasto in `GUASTI` e in `rules.txt`; in `Mutant` il cambio `a * (b - c)` → `a * b - c`.

## File
In `/tmp/x16-w/`: `fuzz.py`, `tied.py`, `tied8.py`, `certain.py`, `shapes.py`, `slow.py`, `breaks.py`, `cachekey.py`, `fits2.py`, `cli/`, `g12/`, e i log `fuzz1.log`, `breaks*.log`, `g12-*.log`.
