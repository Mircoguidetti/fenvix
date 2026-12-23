# Giro 6, revisore esterno indipendente: compilatore v4, prima parte (23/12/2026)

**Esito: 0 critici, 1 alto, 0 medi, 2 bassi. NON PULITO.**

Nessun programma sbagliato esce e nessun chip valido è stato rifiutato. Il codice rispetta le regole del §3 che ho controllato. L'alto riguarda una regola scritta
che si può togliere dal codice senza che `prove.py` se ne accorga: "al più 8 giri in tutto fra i rimedi".

## Cosa ha verificato / cosa NON ha verificato
**Verificato** (copia del compilatore in `/tmp/rv-c6es`, al più 2 processi):
- **Letti:** tutto il codice di `compilatore-v4/`, il piano, `RISULTATI`, `LEGGIMI` e i log. Non ho letto gli altri file di `gstack/`.
- **Prove di serie rifatte senza guasti:** `mano`, `comando`, `divisione`, `uguale`, `riparto`, `caso`, `disco` (con `--quanti 2400`) e `morti` (PicoRV32 e 3x3): tutte verdi. In più `caso --da 50000 --quanti 5000`: 4.327 eseguiti, 0 sbagliati.
- **Chip strani scritti da me** (senza registri, uscite costanti, larghezze da 1 a 130 bit, memorie da 1 voce, F 1-8, N 1-5, tori come 1 × 3 e 7 × 2, R almeno 256): 7.500 semi, 7.235 eseguiti uguali
  all'interprete anche sul modello Python, 265 rifiutati perché non resta stato vivo, nessuna eccezione e nessun altro rifiuto.
- **Controllo a parte (P5):** 11.177 modifiche a caso a programmi finiti (registri, codici, caselle, valori iniziali, memorie, tabelle, tempi). 9.205 prese; le altre 1.972 o non cambiano niente in 20 cicli
  contro l'interprete, o tolgono una parola a un'uscita e le rifiuta il modello. Nessuna modifica sfuggita dà un risultato diverso.
- **Regole tolte dal codice:** 16 modifiche scelte a mano sulle regole del §3, più un giro automatico sulle condizioni (`if`, confronti, `and`/`or`) di `registri4.py` da riga 205, `dividi4.py`, `compila4.py` da riga 97 e parte di `fronte.py`.
- **Chip veri ricompilati, stessi VCPL dei documenti:** PicoRV32 597 / 616 / 586 / 666; Rocket piccolo 1.517 / 1.220 / 1.731; 3x3 1.996 (stesse FPGA e stessi semi), eseguito 100 cicli dal reset (0 uscite su 20 cambiano, come dice P4)
  e 60 a caso, uguale. Rocket con F 4 eseguito 3.000 cicli, uguale.
- **Numeri dei documenti contro i log:** P1, P2 (anche i 399 circuiti con le FPGA da sole, ricontati), P4, P6 (117, e la somma per capitolo), P7, P8, i due passi (+1,2 %), 3.601, 2.510-2.568, 275 cicli, 56 → 98 → 117 guasti nei commit. Tornano.

**NON verificato:**
- lr10 e Rocket a 64 core: non ricompilati né eseguiti (fuori dai limiti dati); letti solo log e rapporti.
- PicoRV32 non rieseguito con il firmware; Rocket non rieseguito per 12.000 cicli.
- `prove.py guasti` sul codice intatto: letti i due log. L'ho eseguito tutto (117 guasti, semi 0-299) sul codice modificato dell'alto.
- Il giro automatico non è completo: `documento.py`, `morti.py`, la prima metà di `registri4.py` e parte di `fronte.py` sono rimasti fuori per tempo.
- La frase su che cosa è successo nei giri passati ("in nessun giro è stato trovato un programma sbagliato"): sta in rapporti che non dovevo leggere.

## Rilievi

### 1. ALTO: il limite di 8 giri dei rimedi si può togliere e tutte le prove restano verdi
**Dove:** `registri4.py:294` (`if passo == giri:`); `prove.py:131` (`RIFIUTI`) e `prove.py:1353` (guasto "al più 3 giri di rimedi invece di 8").
**Regola:** piano §3.6, "Al più 8 giri in tutto fra i rimedi, poi quel seme si scarta con il motivo".

**Prova.** In una copia ho cambiato `if passo == giri:` in `if passo == 20:`. Il messaggio dice ancora "dopo 8 giri", ma i giri sono 20.

| Parte | Esito con il limite a 20 |
| --- | --- |
| `mano`, `divisione`, `uguale`, `comando` | verdi |
| `riparto`, `caso`, `disco` con `--quanti 2400` | verdi |
| `morti --chip pico.fnx dt.fnx` (3x3) | verde |
| `guasti`, tutti e 117, semi 0-299 | tutti presi, quindi verde |

Restano verdi anche il limite a 7, a 100, e contare solo i giri del rimedio (b) (si perde "in tutto fra i rimedi"); su questi tre non ho rifatto `guasti`.

La modifica cambia davvero quello che succede. Giri fatti da `sistema` nei 2.400 circuiti di `caso`:

| Codice | Volte oltre 8 giri | Il più lungo |
| --- | --- | --- |
| intatto | 0 | 8 (59 volte) |
| limite a 20 | 59 | 20 |
| solo i giri di (b) contati | 4 | 10 |

Con il seme 478 il codice intatto rifiuta il chip ("dopo 8 giri"); con il limite a 20 esce un programma dopo 9 giri.

**Perché sfugge.** L'unico controllo è il testo del messaggio: `RIFIUTI` contiene "dopo 8 giri". Il guasto di oggi cambia `GIRI`, quindi cambia anche il messaggio, ed è solo per quello che `caso` lo prende:
con il limite a 3 e il messaggio lasciato a "dopo 8 giri", `caso --quanti 2400` è verde, anche se i rifiuti per i giri passano da 19 a 282 (quel limite a 3 lo prende poi `mano`, con i semi di `rimedi`). Nessuna prova conta i giri.
Quindi il lavoro scritto in `RISULTATI` §4, giro 5 ("ogni frase del §3 del piano riletta cercando un guasto che le prove prendano"), per questa frase non basta.

**Correzione proposta (solo in `prove.py`; il codice è giusto):** in `caso_uno`, dentro `fuori` e `guarda`, contare le chiamate a `registri4.scegli` per ogni `sistema`: mai più di 9 (la prima più 8 giri), ed esattamente 9 quando il
motivo è "dopo 8 giri". Aggiungere due guasti: `if passo == giri:` → `if passo == 20:`, e `passo` che cresce solo con il rimedio (b).

### 2. BASSO: "meno vertici che core: KaHyPar lì si ferma" non è vero, e nel primo passo nessuna prova lo guarda
**Dove:** piano §3.4; `dividi4.py:60` (`if len(vs) <= k or not archi_u:`).
**Prova.** Togliendo `len(vs) <= k or` restano verdi tutte le parti tranne `guasti`, che qui non ho rifatto. KaHyPar non si ferma: 8 istruzioni urgenti su 96 core e 4 su 324 vanno una per core, come nel codice intatto, e i programmi sono uguali
all'interprete (8 casi su 8). Si ferma solo senza iperarchi (codice -11), e quella metà della condizione la prende `caso` con 2.400 circuiti.
Il risultato è lo stesso tipo di divisione in parti uguali, quindi non conta come regola persa.
**Correzione:** nel piano scrivere che KaHyPar si ferma solo senza iperarchi; con pochi vertici si fa a mano per semplicità.

### 3. BASSO: la legalizzazione in processi separati non è guardata da nessuna prova
**Dove:** `fronte.py:115` (`if cartella and processi > 1:`); piano §3.2, "una FPGA per processo (memoria)".
**Prova.** Con la condizione sempre falsa restano verdi `caso` e `disco` (400), `mano`, `uguale` e `comando`. I programmi sono gli stessi; cambia solo la memoria usata. La frase del piano parla del lavoro dopo il fronte, che è davvero in processi
separati, quindi non è una regola persa.
**Correzione:** facoltativa: una prova che conti i processi della legalizzazione con F 2, oppure una riga nel piano che dica che lì è solo una scelta di velocità e memoria.

## Le quattro domande
1. **Può uscire senza errore un programma sbagliato?** Non ne ho trovato nessuno.
2. **Il codice rispetta ogni regola del §3?** Sì, per quello che ho controllato.
3. **Le prove prendono un errore in ognuna di quelle regole?** No: manca il limite di 8 giri (rilievo 1).
4. **I numeri e le frasi tornano?** Sì, quelli che ho controllato. Il guasto "al più 3 giri di rimedi invece di 8" però prova solo il testo del messaggio (rilievo 1).
