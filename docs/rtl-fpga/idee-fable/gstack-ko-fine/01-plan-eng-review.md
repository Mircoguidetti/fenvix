# Revisione gstack `plan-eng-review` del piano del knock-out fine (21/12/2026)

Bersaglio: `docs/rtl-fpga/idee-fable/PIANO-KO-FINE.md` (scelto dalla sessione che mi ha lanciato).
Skill: gstack `plan-eng-review`, repo garrytan/gstack commit a7273c0, copia in `/home/claude/gstack/src/plan-eng-review/`
(`SKILL.md`, `sections/review-sections.md`, `sections/preamble.md`, `sections/checklist.md`), seguita a mano.
Revisore: Claude (processo lanciato da un'altra sessione). Nessun file del repo modificato tranne questo rapporto.
Nessuna misura eseguita (gli strumenti Rocket non sono pronti): solo lettura del codice e due piccole prove Python
su un FNX-IR finto (`/tmp/kofine/prova.py`, fuori dal repo).

## Come è stata eseguita la skill (e cosa è stato saltato)

- Scope gate: eccezione 2 (bersaglio nominato con il percorso). Nessuna domanda.
- Gli script `bin` di gstack non sono installati: saltati `gstack-skill-start`, `gstack-slug`, `gstack-design-doc-find`,
  `gstack-plan-reality rows/check`, `gstack-review-read`, Review Log, telemetria, learnings. Modo "degradato" come dice
  `SKILL.md`. Le righe REALITY sono scritte a mano qui sotto, senza il controllo `PLAN_REALITY`.
- Voce esterna (Outside Voice): non disponibile (niente codex né Aside in questo processo). Saltata.
- Ricerca web: non usata (il piano non introduce schemi esterni; tutto è codice del repo).
- Domande: questo processo non può chiedere. Ogni scelta è "deciso da Claude, da rivedere".

## Step 0: Scope Challenge

### A. Valutazione

- Cosa esiste già: `knockout.knockout` (costanti + pulizia a punto fisso, `knockout.py` r. 198-261),
  `knockout.confronta` (r. 264-294), `knockout.ingressi_di` (r. 173-195), `risveglio.metti_rom/trova_rom`
  (`risveglio.py` r. 48-83), `due_rocket.misura` e `due_copie` (`due_rocket.py` r. 26-72),
  `base_stesso_compilatore.velocita` (r. 176-184). Il piano li riusa così come sono: giusto.
- Lavoro nuovo: un file `ko_fine.py` + un test + `ko_fine_conto.sh`. 3 file, 0 classi nuove: sotto la soglia
  di complessità (8 file / 2 classi), parte B saltata.
- Esito: **scope accettato così com'è**.

### Righe REALITY (a mano, senza lo script)

- REALITY: premise-table finding 1 premessa contraddittoria (definizione degli ingressi per l'host, vedi R1) PIANO-KO-FINE.md:43-44 vs knockout.py:173-195; unverified=1 (la conversione del Rocket grande torna uguale al 17/12: non verificabile ora).
- REALITY: already-done pass nessun file del repo fa il knock-out fine (cercato `fine` e `ko_fine` in `idee-fable/` e `lab/rtl-fpga/idee-fable/`) PIANO-KO-FINE.md:15-16
- REALITY: surface-check pass le funzioni citate esistono con le firme usate dal piano knockout.py:198, due_rocket.py:49, base_stesso_compilatore.py:176
- REALITY: binding-decisions pass D2 "sì al knock-out più fine" citato con data e ora PIANO-KO-FINE.md:3-4
- REALITY: numbers pass 41.323, 39.360 (≈39.400), 3.245, 1,0954 ritrovati in `risultati/risveglio-base.json` (`soglia_1_15`, `C_266`); 41.323 − 39.360 = 1.963 ≈ 1.960 PIANO-KO-FINE.md:10-12
- REALITY: deferred-asks pass (nessuna issue collegata)
- REALITY: pr-count pass nessun PR; 3 file nuovi in una sola cartella PIANO-KO-FINE.md:5-6

### C. Rilievi dello Step 0

Nessun rilievo di scope. Il piano è piccolo, riusa il codice esistente e non tocca motore né compilatore.

## Sezione 1: Architettura

Flusso (diagramma):

```
 .fnx di A ──metti_rom──► .fnx di B, C0..C8 (stessi id, solo la ROM cambia)
      │
      ▼  per ogni carico, interprete da 0, traccia da K_S=89 a N
 valori nati in W (op + registri) ──► "costante" se fermo in A,B,C0-C7 e stesso valore
      │
      ▼
 costanti(S') ∪ costanti(W) ──knockout()──► F1 (radici: uscite, reg/mem fuori da S')
                              └─ko_fine──► F2 (radici: uscite + mem, mmio_mem)  ◄── stessa pulizia su intero e S'
      │                                   │
      ▼                                   ▼
 ingressi per l'host (R1!)          confronta() su A,B,C0-C8 (C8 tenuto fuori)
      │
      ▼
 due_rocket.misura M1 k=9-32, M2 k=16-40 ──► velocita(C=266, C libero) ──► guadagno vs intero
                                                            └─► secondo conto in awk
```

Design-twice: il piano non introduce un modulo con interfaccia pubblica (uno script di laboratorio): saltato.

### R1 — ALTO — La regola degli ingressi per l'host non è quella di S' (1,095): il confronto non è equo

Prova.
- Il piano (r. 43-44) dice "Ingressi per l'host (come la colonna "decide" di S'): **i valori vivi** letti dalla
  logica tolta".
- La colonna "decide" di S' (quella che dà 1,095, `risveglio-base.json`) usa `ingressi_di` (`knockout.py` r. 173-195):
  prende **tutti** i valori nati fuori da S e letti da S, vivi o no, e `knockout` li mette fra le radici
  (r. 208) e come uscite `__ingresso_host` (r. 258-259). Un valore che serve solo a S resta quindi calcolato nel chip.
- Prova su un FNX-IR finto (`/tmp/kofine/prova.py`, P1): `y = a + a` nato fuori da S e letto solo da un registro di S.
  Con la regola "decide" `ingressi_di` dà `{y}` (8 bit) e il knock-out ha 3 operazioni; senza, 2. Con la regola del
  piano ("valori vivi") `y` non è vivo e non si conta: il chip non lo calcola più e lo deve calcolare l'host.
- Le due regole sono diverse e il piano le dichiara uguali. Con F2 la differenza cresce: F2 toglie anche registri
  fuori da S' letti solo dalla logica tolta, che la regola "decide" terrebbe vivi.
- Anche il passo 5 non dice se il knock-out fine si compila con gli ingressi per l'host come uscite
  (`radici_in_piu`), come S' a 1,095.

Effetto: una parte del guadagno del knock-out fine potrebbe venire dal cambio di regola (più lavoro spostato
sull'host, che il piano non misura: r. 90-91) e non dalle costanti nuove. Grandezza **non misurata** (servono i
`.fnx`).

Correzione proposta (deciso da Claude, da rivedere): una sola funzione per tutte le varianti (S', S'-F2, F1, F2):
1. logica tolta R = nodi, registri e memorie vivi nell'**intero con la stessa pulizia** e non vivi nella variante
   (così la logica già morta nell'originale non si conta e non si manda all'host);
2. ingressi per l'host = valori fuori da R letti da R (operazioni, `next`, scritture), `const` esclusi, come
   `ingressi_di`, e passati come `radici_in_piu`;
3. S' si ricalcola con questa funzione (S'-F1 e S'-F2) e il guadagno del fine si legge contro quello, oltre che
   contro 1,095; si scrive anche il valore con la regola vecchia, così si vede quanto pesa la regola.

## Sezione 2: Qualità del codice e casi limite

### R2 — MEDIO — Memoria viva letta da logica tolta: l'ingresso per l'host è una memoria, i bit non si contano

Prova.
- Con F1 tutte le memorie fuori da S' sono radici (`knockout.py` r. 207), quindi le memorie di W restano vive.
  Il piano mette a costante le operazioni di W, compresi i `memr` (r. 30-32: "operazione o registro"; solo le memorie
  non si mettono a costante). Un `memr` di W fermo diventa costante e la sua lettura passa nella logica tolta: il
  valore vivo che legge è **la memoria**.
- Prova P2 (`/tmp/kofine/prova.py`): memoria `W/M` letta da un `memr` vivo e da un `memr` messo a costante; i
  "valori vivi letti dalla logica tolta" sono `{M}`, e `f.larghezza(M)` dà `KeyError` (`fnx.py` r. 77-83:
  `memoria()` non scrive `larghezze`). Il codice esistente si ferma apposta in questo caso (`knockout.py` r. 193-194:
  "S legge una memoria nata fuori"), ma per S' non succedeva mai; con il knock-out fine succede per costruzione.
- Il piano non dice cosa fare.

Correzione proposta (deciso da Claude, da rivedere): un `memr` tolto che legge una memoria viva è un confine: il suo
valore (larghezza della memoria) è un ingresso per l'host, tenuto calcolato nel chip (radice), come un valore
"decide". In alternativa, l'host tiene una copia della memoria e riceve le sue scritture (en, indirizzo, dato): si
contano quei bit. Scegliere una delle due e scriverla nel piano; aggiungere il caso al test piccolo.

### R3 — MEDIO — La pulizia F2 sull'intero e su S' non viene provata con `confronta`

Prova. Il passo 4 (r. 47-50) prova solo "il knock-out" su A, B, C0-C8. La pulizia F2 è codice nuovo (r. 39-42) e
cambia anche l'intero e S', che sono il denominatore e il riferimento del guadagno (r. 41-42, 59). Un errore in F2 che
toglie logica viva rimpicciolisce l'intero o S' senza che nessuna prova lo veda; la prova del fine non basta, perché
il cono tolto dipende dalle costanti.

Correzione proposta: `confronta` da K_S su A, B, C0-C8 anche per intero-F2 e S'-F2 (e per ogni variante con gli
ingressi per l'host, cioè esattamente i FNX-IR che si compilano). Se uno diverge: errore e stop. Costo: circa gli
stessi minuti delle tracce.

### R4 — MEDIO — Costanti a grana di valore e un solo carico tenuto fuori della stessa famiglia

Prova. `RISULTATI-RISVEGLIO.md` r. 15-16: "C8 è della stessa famiglia di C7 (molti dati), quindi prova poco su
funzioni nuove". A grana di istanza bastava che un'istanza fosse ferma; a grana di valore si scelgono migliaia di
valori da 10 carichi (passo 2), e fra questi ci sono bit di dato e di indirizzo delle code di W
(`mbus/.../Queue8_BundleMap_*`, code della porta MMIO, `ptw`) che restano fermi solo perché i carichi usano indirizzi e
dati simili. La regola del passo 4 (C8 diverge → "tetto") è giusta, ma un C8 che non diverge prova poco su questi bit.

Correzione proposta (deciso da Claude, da rivedere): (a) nel risultato separare le costanti in "bit di dato/indirizzo"
(valori di larghezza ≥ 8 o che vanno nei campi dato delle code) e "controllo", e dare il guadagno anche con le sole
costanti di controllo; (b) se si vuole il numero pieno, aggiungere un secondo carico tenuto fuori di famiglia diversa
(per esempio indirizzi in un'altra zona della RAM), senza toccare C0-C7. Senza (a) o (b) il verdetto "VIVA" va scritto
con questo limite.

## Sezione 3: Test

Diagramma di copertura (cosa prova cosa):

```
codice nuovo                 prova nel piano                manca
traccia dei valori di W      confronta su A,B,C0-C7 (passo 4) -
costanti(W)                  C8: nessuna costante cambia     secondo carico fuori (R4)
pulizia F2                   solo sul knock-out              intero-F2, S'-F2 (R3)
ingressi per l'host          nessuna                         caso memr su memoria viva (R2), regola unica (R1)
guadagno                     secondo conto in awk            vedi R6
```

Test piccolo da aggiungere (`test_ko_fine.py`, sul modello di `test_knockout.py`): FNX-IR finto con (1) un registro
di W fermo e uno che cambia; (2) un `memr` fermo su memoria viva (R2); (3) un valore fuori letto solo dalla logica
tolta (R1); (4) un registro letto solo da se stesso (deve sparire con F2 e `confronta` deve restare uguale).

## Sezione 4: Prestazioni

### R5 — BASSO — Stima delle tracce ottimista

`knockout.traccia` controlla già tutti i 1.917 registri a ogni ciclo (r. 104, 111-113) e ha impiegato 23,8 s per
11.869 cicli di A (`test3-knockout.json`, `secondi_traccia`). Il piano aggiunge come uscite tutte le operazioni di W
(alcune migliaia, STIMATO: S toglieva circa 5.900 operazioni, `test3-knockout.json` 32.565 → 26.652). I cicli in
tutto sono circa 530.000 (A, B, C0-C8). Con il ciclo Python per valore la traccia può durare più dei 15 min stimati
(ordine di 30-60 min in un processo, STIMATO). Non cambia il risultato. Correzione: confrontare le liste di valori come
tupla intera prima del ciclo per valore (si entra nel ciclo solo se la tupla cambia) e tenere i 4 processi.

## Altri rilievi BASSI

### R6 — BASSO — Il "secondo modo" rifà solo l'aritmetica

`ko_fine_conto.sh` legge le stesse tabelle JSON scritte dal primo programma (r. 54-55): prova `velocita`, non le
misure. Va bene per la regola di CLAUDE.md sul calcolo, ma scriverlo così. Correzione: far leggere ad awk le righe
stampate durante la corsa (file `.txt`) invece del JSON, così si controlla anche la scrittura del JSON.

### R7 — BASSO — La soglia di 39.400 istruzioni vale solo per F1

La soglia (r. 10-12, 57) viene dall'intero con la pulizia di oggi. Con F2 l'intero cambia e la soglia va ricalcolata
come in `base_stesso_compilatore.py` r. 219-228 con l'intero-F2. La regola di decisione usa il guadagno, quindi il
verdetto non cambia; cambia solo la frase "quante istruzioni mancano".

### R8 — BASSO — K fisso a 89 per i valori di W (strada per arrivare a 1,15)

K_S = 89 è stato scelto sulle porte di S (`risveglio.py` r. 263). Un valore interno di W che si assesta dopo il ciclo
89 (ma prima del salto in RAM, 1.578-2.569 cicli) viene scartato. Proposta, da misurare: calcolare K_W come K_S
(ultimo cambio in A e B + 1, limitato a meno del primo risveglio) e usare max(K_S, K_W) come inizio del knock-out;
costo trascurabile su carichi da 13.000-205.000 cicli. Può aggiungere costanti.

## Domande chiave della richiesta

- Soundness del knock-out fine: **regge**, con la prova che prevede. `knockout.knockout` sostituisce una costante
  ovunque è letta (r. 240-245), non segue i coni delle costanti (r. 211-212), toglie i registri costanti dalle radici
  (r. 206 + r. 211); `confronta` confronta uscite, registri e memorie rimasti (r. 284-291). Un valore che cambia in
  A, B, C0-C7 non può essere costante per la regola del passo 2, e su C8 il piano controlla tutti i valori a costante.
  Nessun valore che cambia lasciato costante sui carichi provati. Limite: R4 (generalizzazione), R3 (F2 senza prova).
- Equità del guadagno: stesso compilatore (prova 1b, r. 21-23) e stessa pulizia (r. 41-42): sì. **Non** la stessa
  regola per gli ingressi per l'host (R1, ALTO).
- Ingressi per l'host: contati male in due casi (R1 regola; R2 memorie).
- Casi limite mancanti: memoria viva letta da logica tolta (R2), registri letti solo da se stessi con F2 (test),
  carico tenuto fuori di altra famiglia (R4).

## NOT in scope

- Costo dei controlli sull'host (solo bit per ciclo): il piano lo esclude (r. 90-91); R1 lo rende più importante,
  ma misurarlo è un altro lavoro.
- Proposta 2 di `RISULTATI-RISVEGLIO.md` (divisione attenta alla memoria): tocca il compilatore, serve il via di Mirco.
- FPGA vera, suite ISA RISC-V.

## What already exists

Riuso giusto di `knockout.py`, `risveglio.py`, `due_rocket.py`, `base_stesso_compilatore.py` (vedi Step 0). Il nuovo
codice deve **riusare** `ingressi_di` (o una sua generalizzazione unica, R1), non scriverne una seconda versione
diversa: oggi ci sarebbero "due modi per fare la stessa cosa" (red flag 6 della skill).

## Failure modes

| percorso nuovo | guasto realistico | coperto? | si vede? |
|---|---|---|---|
| traccia di W | troppo lenta (R5) | no | sì (tempo) |
| costanti(W) | bit di dato fermi per caso (R4) | parziale (C8) | no, silenzioso |
| pulizia F2 | toglie logica viva dall'intero (R3) | **no** | no, silenzioso |
| ingressi host | memoria come ingresso (R2) | **no** | sì (KeyError) o no (bit sbagliati) |
| ingressi host | regola diversa da S' (R1) | **no** | no, silenzioso |

Buchi critici silenziosi: 2 (R1, R3).

## Parallelizzazione

Un solo filone (un file nuovo); dentro, tracce e compilazioni già in 4 processi come dice il piano.

## Decisioni non risolte

Tutte le correzioni sono proposte, "deciso da Claude, da rivedere": R1 (regola unica), R2 (confine dei `memr`),
R3, R4 (a o b). Nessuna è applicata al piano.

## Riassunto

- Step 0: scope accettato così com'è
- Righe REALITY: 7/7 scritte a mano (script non installato, nessun `PLAN_REALITY`), 1 premessa non verificata
- Architettura: 1 (R1 ALTO)
- Qualità del codice: 3 (R2, R3, R4 MEDI)
- Test: diagramma fatto, 4 casi mancanti
- Prestazioni: 1 (R5 BASSO)
- Altri: R6, R7, R8 BASSI
- Voce esterna: non disponibile
- Esito: **NON PULITO** (0 CRITICI, 1 ALTO, 3 MEDI, 4 BASSI)

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | non disponibile | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (not persisted: niente Review Log) | ISSUES OPEN | 8 issues, 2 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** nessun fornitore esterno in questo processo; fase saltata.
- **VERDICT:** nessuna revisione CLEAR; eng review required.

**UNRESOLVED DECISIONS:**
- R1: regola unica per gli ingressi per l'host (proposta: generalizzare `ingressi_di` su R relativa all'intero con la stessa pulizia)
- R2: confine dei `memr` tolti su memoria viva (valore come ingresso, oppure copia della memoria sull'host)
- R3: `confronta` anche su intero-F2 e S'-F2
- R4: guadagno con sole costanti di controllo, oppure secondo carico tenuto fuori
