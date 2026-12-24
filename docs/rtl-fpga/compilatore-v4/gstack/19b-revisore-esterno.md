# Giro 9, revisore esterno: compilatore v4, prima parte (24/12/2026)

**Esito: NON PULITO. Critici 0, alti 1, medi 2, bassi 4.**

Nessun programma sbagliato trovato. L'alto è un chip valido che il compilatore rifiuta con le opzioni di serie, per un motivo diverso da quello scritto nel LEGGIMI.

Commit guardato: `a5e90ee0`. Tutto provato in una copia (`/tmp/rv-c9es`); nel repo ho scritto solo questo file. Non ho letto gli altri rapporti in `gstack/`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:**
  - Letti per intero gli otto moduli del compilatore e `controlla4.py`, `rules.txt`, `golden.py`, `coverage_check.py`; `prove.py` quasi tutto (i guasti dell'elenco in parte troncati a video); `mutants.txt` quasi tutto.
  - 21.090 circuiti di un generatore mio (larghezze da 1 a 130 bit, memorie fino a 1.000 voci, F 1-8, 13 tori, N 1-16, L 1-40, registri stretti): 19.439 eseguiti contro l'interprete, **0 sbagliati**, 0 arresti del compilatore, 982 rifiuti per i registri, 669 senza stato vivo.
  - 34.853 programmi rovinati, anche in modi che `coverage_check.py` non ha (ingressi, uscite, registri e memorie scambiati, due danni insieme): il controllo ne accetta 3.096. Di questi, 708 sono rifiutati dal modello della ISA, che li ferma quando il file si scrive; **nessuno** dà risultati diversi senza un rifiuto.
  - Rifatti qui: `rules`, `errors` (stesso log), `golden` (553 uguali), `mutants --modules morti` (64 su 64 visti).
  - 5 cambiamenti miei nel codice (sotto). 67 righe di `mutants.txt` (di 137 nei moduli `registri4`, `dividi4`, `documento`, `tempi`, `fronte`) su 260 circuiti miei: nessuna differenza.
  - I numeri di RISULTATI, PIANO e LEGGIMI contro i log e i rapporti JSON (elenco in fondo).
- **NON verificato:**
  - `mutants` e `reasons` interi (3 ore e 1 ora e mezza): solo i campioni qui sopra.
  - `prove.py` intero di fila sul codice com'è. Le sue parti le ho fatte girare sulle copie cambiate. `guasti` non l'ho rifatto: ho confrontato i nomi dei 181 guasti con i due log.
  - P3, P7 e P8 non rifatti: solo i loro log. I chip grandi non li ho ricompilati.
  - La frase sulle 5 memorie (90 % e 85 %) del LEGGIMI: non c'è un log da confrontare.

## Rilievi

### A1. ALTO: un chip valido, con le memorie piene al 21 %, non si compila; il LEGGIMI descrive un altro metodo e un altro limite
**Dove:** `dividi4.py:88-96` (N > 1), `fase2/compilatore/dividi.py:124-146` (N = 1); testo in `LEGGIMI.md:36-38`.

Il LEGGIMI dice: "Le memorie si sistemano dalla più grande in giù, ognuna in un core con memoria dove c'è posto", e che il rifiuto si è visto a core pieni all'85-90 %. Il codice fa altro:
- **N > 1 (di serie):** prima vanno **tutte** le memorie con istruzioni, ognuna nel suo core se ci sta; solo dopo quelle senza istruzioni. Una memoria grande senza istruzioni arriva per ultima e trova un po' di posto occupato in ogni core.
- **N = 1:** le memorie stanno dove le mette KaHyPar (quelle senza istruzioni tutte nel core 0) e si sposta sempre la **più piccola** del core pieno.

**Prova 1, riga di comando, opzioni di serie.** Chip con 8 memorie da 3.000 parole usate e una da 30.000 senza istruzioni: 54.000 parole in 8 core da 32.768 (21 %).
```
python compila4.py mem21.fnx --F 1 --toro 8x4 --tieni-stato-morto --uscita o21
NON COMPILATO: FPGA 0: nessun candidato sta nei limiti: [(1, 2, 'ErroreDividi: le memorie non stanno in 8 core da 32768 parole'), (2, 2, ...), (3, 2, ...)]
```
Il chip è valido: senza `--tieni-stato-morto` compila (VCPL 169), e con lo stato tenuto compila con `--memorie-ogni 1` (VCPL 172) o con il toro 8 × 8 (VCPL 220). "Dalla più grande in giù" ci starebbe: 30.000 in un core, le altre 24.000 parole negli altri sette.

**Prova 2, altri casi** (tre semi, tutti rifiutati; in tutti "dalla più grande in giù" ci sta, controllato con un programma):

| Memorie | Core con memoria | N | Pieni |
| --- | --- | --- | --- |
| 4 da 4.000 usate, 1 da 30.000 ferma | 4 | 4 | 35 % |
| 4 da 10.000 usate, 1 da 30.000 ferma | 4 | 4 | 53 % |
| 2 da 4.000 usate, 1 da 30.000 ferma | 2 | 4 | 58 % |
| 8.300, 8.200 e 14 da 4.150, ferme | 8 | 1 | 57 % |
| 8.400, 8.200, 4.300, 4.100, **tutte usate** | 2 | 1 | 76 % |

L'ultimo caso non ha bisogno di `--tieni-stato-morto`: con N 2 lo stesso chip compila e gira uguale all'interprete.

**Perché alto.** È un chip valido che non si compila, e il limite scritto non lo copre: con il metodo descritto questi chip starebbero. Anche il messaggio è falso ("non stanno in 8 core" per 54.000 parole su 262.144). Non esce niente di sbagliato: il rifiuto è chiaro e "più core con memoria" lo risolve. Lo stato tenuto è però la strada consigliata per i Rocket.

**Correzione.** In `_memorie_n`, se una memoria senza istruzioni non sta, riprovare mettendole tutte insieme dalla più grande in giù. Per N = 1 lo stesso, solo quando `dividi._memorie` si ferma: così P1 non cambia. Aggiungere i casi qui sopra a `limiti`. Se invece si sceglie di tenerlo così: descrivere nel LEGGIMI i due metodi veri, con questi numeri.

### M1. MEDIO: la prova che il controllo ferma un programma sbagliato usa un processo solo; di serie sono due
**Dove:** `prove.py:1135` (`disco_ferma` chiama `compila_su_disco` senza `processi`, quindi 1); `compila4.py:310` e `:344`.

**Prova.** Cambiato `if e:` in `if e and processi == 1:` in `compila_su_disco`: con due processi gli errori di una FPGA si perdono.
```
golden rc 0   disco rc 0   comando rc 0   mano rc 0        (le prove che passano dalla strada su disco; le altre non la usano, guasti non rifatto)
chip con una costante cambiata, F 1:
  codice di oggi, 2 processi:  ErroreCompila4: controllo del programma finito ... | programma scritto: False
  codice cambiato, 1 processo: ErroreCompila4 ...                                 | programma scritto: False
  codice cambiato, 2 processi: nessun errore                                      | programma scritto: True
```
Non è alto: `coverage_check.py mutants` sul modulo cambiato se ne accorge (il cambiamento "without term 2" di quella riga non lo vede nessuna prova: `None`, provato), quindi non resta tutto verde.

**Correzione.** In `disco_ferma` passare `processi=1 + s % 2`, come fa già `disco_uno`.

### M2. MEDIO: "`scrivi_file` rifiuta un documento malformato" non ha un guasto che lo rompa, ma `rules.txt` dice di sì
**Dove:** `rules.txt:188-189`; `compila4.py:317`.

I due guasti di quella frase sono "the program is not written" e "un SEND verso un core che non esiste". Il secondo gira con `compila` in memoria, che `scrivi_file` non lo chiama: lo prende `controlla4.py`. Nessuno prova il rifiuto.

**Prova.** Sostituita la chiamata con le stesse righe di scrittura (JSON, binario, sha256) ma senza il controllo del documento:
```
golden, disco, comando, mano, divisione, morti, uguale, riparto, caso: tutti rc 0, TUTTO BENE   (guasti non rifatto)
documento con un registro iniziale scritto due volte (controlla4 non lo guarda: è compito del modello):
  codice di oggi:   ErroreModello: core (0, 0): valore iniziale di r0 ripetuto | programma scritto: False
  codice cambiato:  nessun errore                                              | programma scritto: True
                    il modello lo rifiuta: core (0, 0): valore iniziale di r0 ripetuto
```
Non è alto: in `mutants.txt` c'è una riga su quella chiamata, e `coverage_check.py mutants` direbbe "listed but not in the code".

**Correzione.** Una prova su disco con un documento malformato che `controlla4.py` accetta (il registro iniziale doppio) e il suo guasto in `rules.txt`.

### B1. BASSO: il piano dice ancora 542 casi
`PIANO-compilatore-v4.md:86` (P6): "quello che esce da 542 casi". Sono 553 (`golden.txt`, `prove.py golden`, RISULTATI, LEGGIMI). Correzione: 553, o senza numero.

### B2. BASSO: le costanti con la virgola non si cambiano mai
`coverage_check.py:699-703` cambia solo interi e booleani. LEGGIMI:81 dice "con un altro confine, segno o costante". Prova: `eps_u=0.03` → `0.032` in `dividi4.dividi` (la tolleranza del lavoro urgente) passa `golden`, `uguale`, `mano` e `divisione`, e non è in `mutants.txt`. Il piano non scrive il 3 %, quindi non è una regola rotta. `eps` e `alfa`, cambiati allo stesso modo, li vede `golden`. Correzione: scrivere "costante intera", o cambiare anche quelle.

### B3. BASSO: la divisione e il resto non si compilano, e i documenti del v4 non lo dicono
Un chip con `divu` si ferma con `NON COMPILATO: errore nel processo di divisione fra le FPGA:` e venti righe di traceback; il motivo vero è nell'ultima ("divisione e resto non supportati in v1"). Il limite è della fase 2 ed è scritto in `docs/rtl-fpga/fase2/LEGALIZZAZIONE.md:69`. Correzione: una riga nel LEGGIMI.

### B4. BASSO: 41 righe di `mutants.txt` non sono provate su circuiti "che passano da lì"
La tabella di RISULTATI §1 (P6) dice, per ognuna delle 216, che non cambia niente "su tutti i circuiti provati che passano da lì (da 39 a 2.068)". Per 41 il log dice "380 tried, none seen to reach it". Il §4 lo spiega giusto; la tabella no. Correzione: aggiungere l'eccezione nella tabella.

## I miei cambiamenti, uno per uno

| Cambiamento | Esito |
| --- | --- |
| Errori del controllo persi con più di un processo | sfugge a `prove.py`, lo vede `mutants` (M1) |
| File scritto senza il controllo del documento | sfugge a `prove.py`, lo vede `mutants` (M2) |
| `eps` 0,03 → 0,032 | preso da `golden` (10 casi) |
| `alfa` 1,0 → 1,05 | preso da `golden` (344 casi) |
| `eps_u` 0,03 → 0,032 | sfugge nelle quattro prove fatte (B2) |

Non ho trovato una regola del §3 che si possa togliere con **tutto** verde, compreso `coverage_check.py mutants`. Le ho rilette una per una contro `rules.txt` e i guasti; ho provato a romperle solo dove l'abbinamento mi sembrava debole.

## Punti confermati
- **P1-P2:** 400 su 400 (128 / 272; 141 / 131; 8 con alberi); 2.400 = 2.059 + 292 + 49; 19.504; 138 / 70 / 113 / 509 / 38 / 64; 642 riparti; 240 = 211 + 29. I 399 circuiti con ogni FPGA da sola li ho ricontati: 399, per 1.129 FPGA.
- **P3:** VCPL, cicli, registri e memorie uguali ai log per tutti gli 8 programmi (9 corse).
- **P4:** stesso sha256 e 12.631 nomi su lr10; 3.399 contro 2.094; uscite 17 e 12 su 20.
- **P6:** 181 guasti, gli stessi nomi nei due log e in `prove.py`; 65 pezzi (56 + 9); 20.130 programmi rovinati, 1.278 accettati, 48 errori; 3.162 cambiamenti (ricontati) = 2.946 + 216; 201.433 confronti, da 39 a 2.068. Il `FAILED` in fondo al log è spiegato lì.
- **P7:** 3.603 e 3.594, per FPGA, 935 / 193 e 937 / 194, programmi 3.190 e 3.195, 0 rimedi, 594 e 556 s; soglia 3.781 = 3.601 + 5 %; 3.601 c'è in `divisione-urgenti`.
- **P8:** 2.556, 2.582, 2.614, +1,2 %; 48 divisioni, 0 rimedi, 488 / 174, 1.939, 198 nella peggiore; 172.138 registri, 9.768 memorie; 4.081 s, 1.093 s, 11,57 GB, 4,87 GB, 12,94 GB; 2.510-2.568 di `o8-memorie`.
- **Codice:** nessuna riga di `mutants.txt` è vecchia. Il compilatore non è cambiato fra `d8ea0e3e` e `a5e90ee0`.
