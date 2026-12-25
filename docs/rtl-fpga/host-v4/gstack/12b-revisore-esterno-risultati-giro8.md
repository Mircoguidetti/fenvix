**0 critici, 0 alti, 0 medi, 3 bassi: PULITO**

# Revisore esterno, giro 8: risultati e ultimi cambi (25/12/2026)

**Risposta breve**
1. **`RISULTATI.md`:** i numeri tornano con i log e con i rapporti. Due frasi dicono più di quello che è stato controllato (B1, B2). Le prove di chiusura del §3 sono soddisfatte, con una precisazione sulla prova 1 (B2). La 9 si chiude solo con gli esiti di questo giro: qui c'è il mio.
2. **`changes.diff`:** i cambi sono giusti. Le prove cambiate vedono sul circuito costruito i guasti che dicono di vedere, e senza guasto restano giuste su tutti e due i circuiti. Un commento dice «256 posti, tutti usati», ma il programma ne usa 255 (B3).

Nessun difetto trovato in `src/`.

## Cosa ha verificato / cosa NON ha verificato

**Verificato con comandi miei**

| Prova | Esito |
| --- | --- |
| `map.py --groups start queue`, circuito di oggi | RIGHT |
| lo stesso sul circuito di E2 (b1b6b9a1) | RIGHT |
| lo stesso con ASan e UBSan, circuito di oggi | RIGHT |
| `faults.py --only start`, circuito di oggi | 5 visti su 5, senza guasto giusto. Ci sono il guasto che su GitHub sfuggiva e quello nuovo sulla maschera |
| lo stesso su E2 | 4 visti su 4 (il quinto riguarda l'orologio, che lì non c'è) |
| 6 guasti miei per `start` | 5 visti. Il sesto (una lettura persa creduta subito) `start` non lo vede, perché chi scrive rilegge comunque; lo vedono `map` e `cl` |
| 7 guasti miei per `queue` | 7 visti: coda sempre da 512, mai oltre 256, un posto in più, uno in meno, uno in meno solo a 256, margine senza DT, conto che riparte a 256 |
| `map.py --change --only V4_QUEUE_MARGIN` | 2 visti su 2 con la prova nuova |
| la coda sul circuito, con una libreria che non la controlla | un programma da 257 posti va davvero in errore («a queue of XSENDs is full»): il limite provato è quello vero |
| margine della coda (§3 punto 2), con L = 3, 4, 5, 7 e un caso con 512 posti | confermato: ne basta uno in meno, e non solo con L = 3 |
| `loader.py` intero (42 s) | RIGHT, stessi conti del log |
| `pico.py --cl` | RIGHT, 3.000 cicli |
| `cl.py`, 20 sequenze da 1200000; altre 4 da 1300000 con ASan e UBSan | RIGHT |

**Verificato sui log e sui file**
- 25 lavori, 24 giusti e uno no (un guasto non visto).
- 5.220 programmi, 2.990 fotografie, 200 + 100 + 60 sequenze, 200 su E2, 48 + 48 reset.
- 131 numeri cambiati (44 + 44 + 43); 131 guasti (129 visti nei log, più i due di `start` visti da me).
- 4.016 casi = 2.555 + 1.461.
- La tabella del §4 è uguale alle prime righe dei rapporti.
- Dopo 121dcd01, in `lab/`, è cambiato solo `small-cl` oltre a questo lavoro. I commit `host-v4` toccano solo le cartelle permesse e il loro workflow.
- «Due volte su cinque con 256 posti» (`run.txt`) è giusto: `[*CONFS, *CONFS, SMALL][seed % 5]`.

**NON verificato**
- La F2, la shell e il driver veri.
- Le prove lunghe non le ho rifatte: ho letto i log.
- PicoRV32 con il firmware intero sul modello, e la riga di ASan e UBSan per intero: non sono fra i log che ho avuto. Ho rifatto solo i pezzi in tabella.
- La prova «8 FPGA» di `gstack/11b`: ho letto solo il rapporto.

## Rilievi

### B1. BASSO. «Un altro non cambia niente»: non è uno solo
**Dove:** `RISULTATI.md` §1, prova 7: «131 su 131 visti. Un altro non cambia niente (vedi sotto)».

**Che cosa succede:** i guasti che nessuna prova vede sono di più. `tests/faults.py`, in fondo all'elenco («Not in the list, because nobody could see them»), ne scrive **9 voci**, ognuna con il motivo.

**Prova:** ne ho messi due di quelle voci, diversi dall'unico citato:
```
unused FPGAs stay in reset    | reset | missed | RIGHT
unused FPGAs stay in reset cl | cl    | missed | RIGHT
goes on after the stop        | runs  | missed | RIGHT
```
Il primo è `if (f < (uint32_t)h->n)` davanti alla scrittura dello 0 in 0x30. Il secondo toglie il controllo `r->arrived > r->end`.

**Conseguenza:** nessuna sul codice. Chi legge crede che i guasti non visti siano uno.

**Correzione:** «Altri, in 9 voci, non si vedono: stanno in fondo a `tests/faults.py`, ognuno con il motivo».

### B2. BASSO. «Stessi sì e stessi no, 0 differenze» lascia fuori 201 programmi senza dirlo
**Dove:** `RISULTATI.md` §1, prova 1.

**Che cosa succede:** la prova lancia 8.860 programmi. Gli 8.659 scritti sono quelli rimasti dopo averne tolti 201, dove le risposte sono diverse apposta o Python non è stato lanciato. Il `README.md` ha l'elenco delle differenze volute; `RISULTATI.md` non dice che ci sono.

**Prova:** `loader.py` intero, segnando le due risposte nei casi tolti:
```
 12 malformed: python=good ours=wrong
  7 malformed: python=unsuitable ours=wrong
  3 too big for Python: python=- ours=wrong
 39 two in flight: python=unsuitable ours=unsuitable
140 two in flight: python=wrong ours=unsuitable
```
12 + 7 + 3 + 39 + 140 = 201, e 8.860 − 201 = 8.659. Anche i «5.974 rotti apposta» sono 6.000 − 26. Per 12 programmi Python dice sì e noi no.

**Conseguenza:** nessuna sul codice: noi siamo più severi, mai meno. Però la prova 1 dell'incarico chiede «stessi programmi accettati e rifiutati», quindi l'eccezione va detta.

**Correzione:** aggiungere «Altri 201 hanno una risposta diversa apposta, o Python non li prova: 12 li accetta Python e noi no. L'elenco è nel `README.md`».

### B3. BASSO. La prova della coda da 256 posti ne riempie 255
**Dove:** `tests/map.py`, `group_queue`: commento «256 places, all used» e scelta di `at`.

**Che cosa succede:** il conto della libreria a volte è di un posto più alto del vero (lo dice `RISULTATI.md` §3 punto 2). `max(…)` prende il primo programma che la libreria conta 256, cioè quello con n = 305, che nel circuito arriva a 255. Quello che li usa tutti è n = 306.

**Prova:** in una copia del circuito la coda da 256 posti dà errore già al 256° valore (`fnx4_core.sv` r. 322: `XF == 256 ? 255 : XF`):
```
map.py --groups queue           right  queue   RIGHT
programma 305 (quello usato)    runs well
programma 306                   FAILS … a queue of XSENDs is full
```
Sul circuito giusto vanno bene tutti e due.

**Conseguenza:** piccola. I guasti nostri sul limite sono visti (7 su 7), e il caso da 257 è un errore vero. Sfugge solo un circuito a cui manca l'ultimo posto.

**Correzione:** fra i programmi contati 256 prendere l'ultimo e non il primo, per esempio `key=lambda p: (peak(*p), peak(*p, later=-1))`. Provata a parte: la chiave di oggi sceglie 305, questa sceglie 306, e il programma 306 sul circuito giusto va bene.

## Osservazioni (non sono rilievi)
- I «4.016 casi» sono 2.008 punti provati due volte: una con un solo accesso perso (675 scritture e 1.333 letture), una con un silenzio di 4 ms. Il testo parla solo dell'accesso perso.
- `changes.diff` cambia `github/run.txt`: un push normale fa ripartire i 25 lavori su GitHub. Rifarebbe anche le prove cambiate, che per ora hanno girato solo nel container.
