**0 CRITICI, 0 ALTI, 1 MEDIO, 3 BASSI: PULITO**

# Revisore, giro 9: ultimi cambi di `host-v4` e di `RISULTATI.md` (25/12/2026)

**Risposta breve**
- **`map.py --groups queue`:** sì, adesso riempie tutti i 256 posti. Con un circuito che trabocca un valore prima, la prova nuova lo vede e quella vecchia no.
- **`tests/credits.py`:** i 18 numeri della tabella del §3 escono identici. La frase finale "si perde l'1 %" però è sbagliata: quell'1 % è l'avvio e la fine della corsa, non i crediti (M1).
- **Frasi cambiate di `RISULTATI.md`:** tornano con codice, log e rapporti, tranne M1, B1 e B2.

Nessun difetto nel programma: `changes.diff` cambia solo prove e documenti.

## Cosa ha verificato / cosa NON ha verificato

**Verificato con comandi miei (in simulazione)**

| Prova | Esito |
| --- | --- |
| `map.py --groups queue`, circuito di oggi e circuito di E2 (b1b6b9a1) | RIGHT tutti e due |
| lo stesso, coda da 256 che dà errore al 256° valore (`fnx4_core.sv` r. 322, `XF == 256 ? 255 : XF`) | **prova nuova: vista** ("a queue of XSENDs is full"); **prova di prima, stesso circuito: RIGHT**, non la vedeva |
| lo stesso, coda da 8 che dà errore all'8° valore | vista |
| `map.py --change --only V4_QUEUE_MARGIN` | 2 visti su 2 |
| `credits.py` | 18 numeri su 18 uguali alla tabella |
| `credits.py` con altre lunghezze, altri ritmi dell'host, altri semi | vedi M1 e B1 |
| `loader.py` intero, dividendo i casi tolti per risposta | 201 = 12 + 7 + 3 + 179. In 12 Python dice sì e noi no; mai il contrario nei 198 provati con tutti e due |
| controlli di Python | 90, di cui 2 tolti con il motivo; 88 scattati su 88 |

**Verificato su log, codice e rapporti:** 8.659, 5.974 e 1.680 programmi; 2.990 fotografie, che contano gli ingressi in coda (`runtime-host/src/run.c:209`); 2.008 punti × 2 = 4.016 = 2.555 + 1.461; 48 `reset` in 24 casi, sui due circuiti; 9 voci in fondo a `faults.py`; riga "giro 8" uguale alle prime righe di 12 e 12b; rimandi a §4 e §5 giusti.

**NON verificato:** la F2, la shell e il driver veri. Le prove lunghe (CL, guasti, mappa intera) non le ho rifatte: ho letto i log. Il numero della corsa di GitHub non è nei log.

## Rilievi

### M1. MEDIO. "Con periodi di circa 1.000 cicli e Q = 4 si perde l'1 %": non sono i crediti
**Dove:** `RISULTATI.md` §3, "In breve" e la frase "1,00 vuol dire che non si aspetta mai".

**Che cosa succede:** `credits.py` divide per 200 cicli anche il tempo fisso per avviare e finire la corsa. Se la perdita venisse dai crediti, i cicli in più crescerebbero con la lunghezza. Restano invece fermi.

**Prova:** stesso programma, periodo 1.000, Q = 4, cambiando solo la lunghezza:

| Memoria dell'host | 50 cicli del chip | 200 | 1.000 |
| --- | --- | --- | --- |
| legge 200-800, scrive 0-100 | 1,0255 (1.275 cicli in più) | 1,0065 (1.309) | **1,0013** (1.344) |
| legge 200-800, scrive 0-1.500 | 1,0317 (1.586) | 1,0087 (1.733) | **1,0014** (1.376) |

Vale anche per "risponde subito, periodo 80, Q = 4": 1,03 con 200 cicli, 1,008 con 1.000. Dove si aspetta davvero, il rapporto resta: con periodo 80 e memoria lenta 2,95 e 2,91.

**Conseguenza:** il numero principale del paragrafo è circa 7 volte troppo alto già con 1.000 cicli, e il motivo scritto è sbagliato. L'errore è a nostro sfavore: non promette più del vero.

**Correzione:** in `credits.py` togliere il tempo fisso, per esempio con la differenza fra una corsa da 1.000 e una da 200 cicli, e rifare la tabella. Oppure scrivere: "con periodi di circa 1.000 cicli e Q = 4 i crediti non rallentano; restano circa 1.300-1.700 cicli in tutto per avviare e finire ogni corsa".

### B1. BASSO. L'host di `credits.py` non guarda "di continuo": il suo ritmo è tirato a sorte
**Dove:** `RISULTATI.md` §3, "Il programma host qui guarda gli anelli di continuo"; commento in testa a `credits.py`.

**Che cosa succede:** `credits.py` non fissa il ritmo. Lo sceglie a caso `Machine.new_pace` (`cl.py` r. 167: 4, 40, 40, 800 o 5.000). Con il seme di oggi esce 40, cioè una pausa da 1 a 40 cicli a ogni giro vuoto.

**Prova:** periodo 80, memoria "risponde subito", Q = 1 / 2 / 4:
```
seme 1 (quello usato), ritmo 40      2.29  1.23  1.03
seme 1, ritmo fissato a 1            2.14  1.18  1.03
seme 3, ritmo uscito a sorte 5000   31.21 14.96  8.26
```
**Conseguenza:** piccola sui numeri di oggi (fino al 7 %). Però basta un numero a caso in più nel banco perché la tabella cambi di molto senza che nessuno capisca perché.

**Correzione:** in `credits.py` chiamare `x.m.cl.bench_pace(x.m.b, 1)` prima della corsa e rifare la tabella, oppure fissare 40 e scriverlo.

### B2. BASSO. I 9 guasti non visti: uno potrebbe fare danno sulla macchina vera, il testo dice di no
**Dove:** `RISULTATI.md` §1, prova 7: "non cambiano i risultati, al più un errore arriva più tardi, con un testo più povero, o è un errore falso".

**Prova:** la quarta voce in fondo a `tests/faults.py` dice altro:
```
# - run.c, the state read before j: it could be harmful if a "stopped" of before the start could still be read. […]
#   if the shell of AWS keeps that order is not written anywhere (PIANO.md §9), so j is read first;
```
Il rapporto 12 (M2) chiedeva una riga proprio su questo, e manca.

**Conseguenza:** nessuna sul programma: `run.c` legge già j per primo.

**Correzione:** aggiungere "uno, leggere lo stato prima del ciclo, farebbe danno solo se la shell di AWS non tenesse l'ordine: per questo leggiamo prima il ciclo".

### B3. BASSO. Il commento nuovo di `group_queue` non è vero per il primo programma
**Dove:** `tests/map.py` r. 204-206: "The margin is […] a place more than these programs use".

**Prova:** il primo programma usa tutti gli 8 posti, non 7. Con la coda da 8 che dà errore all'8° valore:
```
DIFFERENT: queue: … errors 20 of the machine: a queue of XSENDs is full
```
Anche il conto lo dice: con il margine più corto di uno (3) il primo programma chiede ancora 8 posti. È il secondo, contato 9, che ne usa 8.

**Conseguenza:** nessuna sulla prova, che è giusta e più severa di quello che dice il commento.

**Correzione:** "the first program uses all 8 places; the second one uses 8 too, and the margin of the Python loader, one cycle longer than needed, counts 9".

## Parti della skill
- **Skill gstack `review`:** passo 1 (diff già pronto), passo 3, passo 5 in sola lettura.
- **Passo 4:** nessun danno che non si possa annullare, quindi i due lettori in più non servono.
- **Non eseguiti:** avvio, telemetria e programmi `gstack-review-*`, perché scrivono fuori dalle cartelle permesse.
- **Voto di M1:** per la skill un numero pubblicato sbagliato è bloccante. Qui ho usato i voti dell'incarico: medio, perché l'errore è piccolo, a nostro sfavore, e nessuna scelta dipende da quel numero. Va comunque corretto.

Pre-Landing Review: 4 issues (0 critical, 4 informational).
Gate edits: none: nessuna prova allentata; quella della coda è diventata più severa.

Le mie copie e i miei programmi sono in `/tmp/rev13/rev-t`. Dal repo ho solo letto il circuito di E2, con `git archive`.
