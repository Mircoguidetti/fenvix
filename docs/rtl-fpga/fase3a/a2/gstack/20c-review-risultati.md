# 20c: gstack `review` (full review, `--all-specialists`) sulle correzioni del giro 6 di RISULTATI-A2.md (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Diff: `git diff 4843e701 9f3de2b3 --`
`docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md` `lab/rtl-fpga/fase3a/a2/prova_controllo.sh`
`lab/rtl-fpga/fase3a/a2/mutanti_controllo.sh` `lab/rtl-fpga/fase3a/risultati/a2-mutanti-controllo.txt`
(HEAD = 9f3de2b3). Ho letto i rilievi del giro precedente (`19b`, `19c`). Non ho letto `gstack/20-*.md` né `20b`.

**Esito: PULITO.** Rilievi: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti su questa macchina, temporanei solo in `/tmp/rev20c.hmDiZz/`):**
  - `bash a2/mutanti_controllo.sh` del repo, una volta sola (`TMPDIR` nella mia cartella): `copia non cambiata:
    PROVA CONTROLLO: OK`, `mutanti presi: 18 su 18`, rc 0, 11 min 36 s; uscita uguale riga per riga a
    `risultati/a2-mutanti-controllo.txt` (`diff` vuoto, tolta la riga `#`);
  - il motivo di ogni mutante: per ognuno dei 18 l'awk mutato gira sull'ingresso vero senza errori (stderr vuoto) e
    ho salvato le righe `ERRATO` che lo prendono (copia di `prova_controllo.sh` senza le righe di `verdetto.py`, che
    non dipendono dall'awk; sull'awk vero dà `OK`). Tabella sotto;
  - lo script dei mutanti con una lista mia (copia completa in `/tmp/rev20c.hmDiZz/mirror/`): un mutante che non
    cambia niente (`function cmp` → `function cmp`) e uno con un testo che non c'è → `NON APPLICATO`, non contati
    come presi; uno equivalente (`passa = 1` → `passa  = 1`) → `SFUGGE`; `mutanti presi: 0 su 3`, rc 1. Senza
    `fase2/numeri/dati.txt` nella copia lo script si ferma con `FERMO`, rc 2;
  - i 3 casi nuovi (`pari_a0`, `tocca`, `toccaleggero`): generatore estratto dallo script e rilanciato
    (`gen.py`), margini e verdetto rifatti con un mio programma (`mio.py`, una volta in frazioni esatte e una in
    float, ciclo 10⁶/27.810 µs), più awk e `verdetto.py`;
  - le frasi nuove di `RISULTATI-A2.md` su s2 e s3 con il rumore d'ordine: rifatte in due modi (`s23.py` da
    `a2-ingresso-verdetto.txt` e dalle uscite `.otto`/`.txt` di `a2-misura-extra/`; e con awk sui margini di
    `confronto.txt`);
  - strumenti della skill: `gstack-skill-start`, `gstack-review-log --start` (review, edge-case-audit) e `--finish`,
    `gstack-review-precision select` (anche `--all-specialists`), `gstack-gate-diff`, `gstack-banned-terms`,
    `gstack-codex-probe preflight`, `gstack-outside-voice runners`, `gstack-learnings-search`,
    `gstack-specialist-stats`, `gstack-skill-end`;
  - albero di lavoro: `git status --short` pulito prima; dopo c'è solo questo file e `20b-...` (non mio, comparso
    durante il lavoro: è dell'altro revisore).
- **NON verificato:**
  - `prova_verdetto.sh` e `mutanti_verdetto.py` non rilanciati (non nel diff);
  - gawk non c'è sulla macchina: tutto con mawk 1.3.4;
  - specialisti come sotto-agenti: in questa sessione non c'è lo strumento Agent, li ho applicati io (sotto).

## Come è andata la skill

- **Skill:** gstack → `review`, completa: `review/SKILL.md`, `sections/preamble.md`, `full-workflow.md`,
  `review-army.md`, `edge-case-audit.md`, `plan-completion.md` (passo 1.5), `checklist.md`, liste degli specialisti.
  - Aggiornamento di gstack e domanda sulla telemetria (blocchi della partenza): saltati, sono impostazioni
    dell'account e io sono un sotto-agente senza utente (deciso da Claude, da rivedere).
  - Passo 1.5 (piano): nessun piano legato al ramo; l'intento è quello del commit 9f3de2b3 e dei rilievi 19b/19c.
    Nessun file fuori campo nel diff dei 4 file.
- **Gate scan:** `gstack-gate-diff 4843e701` (arriva a HEAD): `listed=10 eligible=5`, tutti fuori dal mio campo
  (`fase3/banco/test_cl.py`). Imparato prima (learning `gate-diff-misses-italian-test-names`, 8/10): i nomi
  `prova_*.sh` non sono visti come prove, quindi letti a mano. `prova_controllo.sh`: aggiunge 3 casi e li mette nel
  ciclo dei controlli, toglie solo un commento; nessun controllo tolto o allentato. `mutanti_controllo.sh`: il
  controllo sull'applicazione passa da `count < 1` a `count != 1 or nessun cambio` (più stretto) e aggiunge la prova
  di base (più stretto). Nessun gate allentato.
- **Banned terms:** `none`.
- **Specialisti:** `select --all-specialists` → `Dispatching 10 specialists: security, data-migration, api-contract,
  design, performance, state-machines, testing, maintainability, simplification, cross-cutting.` Senza strumento
  Agent li ho applicati io sul diff (55 righe in campo):
  - testing: il caso `toccaleggero` ha un numero sbagliato nel commento (BASSO 1, sotto); nessuna prova mancante per
    quello che il commento dice di provare (ogni spareggio dichiarato prende il suo mutante, tabella sotto);
  - maintainability: stesso BASSO 1 (commento non vero); `riga()` in `prova_controllo.sh` restituisce solo i suoi
    argomenti (nota, non errore);
  - security: nessun segreto, nessuna rete; `rm -r -- "$M"` solo sulla cartella di `mktemp`;
  - cross-cutting: la prova di base fallisce chiusa (rc 2, provato); un `NON APPLICATO` lascia nella copia il
    mutante di prima ma nessuna prova ci gira sopra e il conto finale fallisce;
  - data-migration, api-contract, design, performance, state-machines, simplification: niente su cui lavorare
    (script di prova e testo, nessun database, API, interfaccia o stato).
- **Revisore esterno della skill:** `CODEX_MODE: not_installed`; `gstack-outside-voice runners`: tutti
  `UNAVAILABLE`. Il revisore esterno nuovo lo lancia chi mi ha lanciato (regola di CLAUDE.md).
- **Precision gate:** non richiesto (0 CRITICAL nella scala di gstack).
- **Fix-First (passo 5):** non correggo, scrivo solo il rapporto (deciso da Claude, da rivedere).
- **Registro:** `gstack-review-log --finish` scritto con `completed: false`, perché gli specialisti non sono stati
  lanciati come sotto-agenti.

## Domanda 1: `mutanti_controllo.sh`

**Confermato: ora prova davvero i mutanti, e i 18 sono presi tutti per il motivo giusto.**

- La copia ha la forma del repo (`$M/fase3a/a2`, `$M/fase3a/risultati`, `$M/fase2/numeri/dati.txt`); la prova sulla
  copia non cambiata dà `PROVA CONTROLLO: OK` (prima riga dell'uscita, rifatta da me).
- Un mutante che non cambia niente non può risultare preso: `NON APPLICATO`, non contato; uno equivalente risulta
  `SFUGGE` (prova con lista mia: `0 su 3`, rc 1). Prima (19c) un mutante identico dava `PRESO`.
- Il motivo di ogni mutante (righe `ERRATO` dell'awk, solo quelle che dipendono dall'awk):

| Mutante | Preso da |
| --- | --- |
| senza righe doppie | `dop22` non si ferma con 2 |
| senza leggero | caso `leggero` non dà piano B |
| leggero meglio | `leggugu`, `sceltaleggero`, `a0leggero`, `toccaleggero` |
| maggiore o uguale | solo `tocca` (nuovo) |
| minore o uguale | solo `toccaleggero` (nuovo) |
| scelta rovesciata | uscita salvata, `minmax`, `sceltaleggero`, `a0leggero` |
| scelta col massimo | `minmax`, `sceltaleggero`, `a0leggero` |
| scelta col leggero | `sceltaleggero` |
| senza leggero <= pesante | `rovescio` non si ferma con 2 |
| tiene sempre | `uguale`, `leggero`, `solo80`, `solo96`, `pari_a0`, `tocca` |
| END senza fermo | `doppia` e `vuota` stampano un verdetto dopo il FERMO |
| senza forma dei numeri | `nan`, `testo` |
| VCPL 0 accettato | `zero` |
| a0 tolto dal minimo pesante | solo `pari_a0` (nuovo) |
| a0 tolto dal minimo leggero | `a0leggero` |
| solo k 80 | `solo80` |
| solo k 96 | `solo96` |
| solo divisione (a) | uscita salvata, caso `leggero`, `solob` |

  I 3 mutanti che nel giro 6 sfuggivano (19b/19c ALTO 1: "maggiore o uguale", "minore o uguale", "a0 tolto dal
  minimo pesante") ora sono presi ognuno dal caso nuovo fatto per lui, e solo da quello. Nessun mutante è preso per
  un errore di sintassi dell'awk.

## Domanda 2: i 3 casi nuovi di `prova_controllo.sh`

**Confermato: l'esito è quello della regola** (mio programma in frazioni esatte e in float, awk, `verdetto.py`
d'accordo): `pari_a0` piano B, `tocca` piano B, `toccaleggero` A2 tiene.

Margini rifatti (margine = 250 × (10⁶/27.810 − t_x/1000) / VCPL):

- `pari_a0`: oggi (a) 1,0000 / 1,4001 / 1,2000; oggi (b) = a0 + s2 + s3 = 1,0000 / 1,1000 / 1,1500. Minimi uguali al
  bit (stessa riga a0), massimo 1,4001 > 1,1500 → (a). A2 (a) e (b) 1,3000-1,3500 contro 1,0000-1,4001 → uguale →
  piano B. Senza a0 nel minimo di (b): (b) 1,10-1,15 → A2 meglio nel pesante e nel leggero → A2 tiene (il mutante
  lo fa). Il commento è vero.
- `tocca`: oggi (a) 1,0999-1,2000, oggi (b) 1,1201-1,2000 → (b). A2 (a) 1,2000-1,4499: il minimo è uguale al bit al
  massimo di oggi (stessa riga di a0) → uguale; A2 (b) = oggi (b) → uguale → piano B. Il commento è vero.
- `toccaleggero`: pesante oggi 1,2979 (tutte le righe), A2 1,3479; leggero oggi a0 1,3979, altre 1,5479; A2 1,3979.
  Divisione di oggi: parità piena → (a). Pesante 1,3479 > 1,2979 → meglio; leggero: massimo di A2 1,3979 = minimo di
  oggi 1,3979 → uguale, non peggio → A2 tiene. Il ragionamento del commento è vero, **ma un numero no** (BASSO 1).

## Domanda 3: le frasi cambiate di RISULTATI-A2.md

**Confermate tutte.**

- r. 35-38 "si ferma con 2 ... su 12 ingressi sbagliati, e su 12 casi fatti apposta (3 sono spareggi a parità
  esatta) dà l'esito atteso, lo stesso di `verdetto.py`": 12 ingressi sbagliati nel ciclo (`sconosciuto` …
  `zero`); 12 casi (`uguale`, `leggero` e i 10 del ciclo), tutti controllati anche su `verdetto.py`; i 3 spareggi
  sono `pari_a0`, `tocca`, `toccaleggero`. `prova_controllo.sh`: OK (passa anche nella copia di base). La frase
  "presi tutti" è stata tolta e sostituita dal rimando al file, che ora dice il vero (18 su 18, rifatto).
- r. 100-106, rumore d'ordine da (a): A2 5.763/4.980 = +15,7 % (k 80), 5.040/4.450 = +13,3 % (k 96) → "fino a
  +16 %"; oggi 6.294/6.084 = +3,4 %, 5.888/5.135 = +14,7 % → "fino a +15 %". A2 al suo ordine peggiore (margine ÷
  rumore di A2) contro oggi al suo migliore (margine × rumore di oggi), margini da `a2-ingresso-verdetto.txt` e da
  `TX_NS`/`vcpl` di `a2-misura-extra/`, uguali a `confronto.txt`:

| | k | pesante: A2 peggiore / oggi migliore | leggero: A2 peggiore / oggi migliore |
| --- | --- | --- | --- |
| s2 | 80 | 1,2506 / 1,0333 regge | 1,4226 / 1,2410 regge |
| s2 | 96 | 1,3822 / 1,2757 regge | 1,5723 / 1,5322 regge |
| s3 | 80 | **1,0291 / 0,9886 regge** | 1,1726 / 1,1949 no |
| s3 | 96 | 1,1895 / 1,2292 no | 1,3554 / 1,4857 no |

  Secondo modo (awk su `confronto.txt`: regge se margine A2 / margine oggi > rumore A2 × rumore oggi, soglia 1,1972
  a k 80 e 1,2987 a k 96): stessi esiti (s2: 1,4489 / 1,3724 / 1,4071 / 1,3327; s3: 1,2461 sì, 1,1749, 1,2567,
  1,1848 no). Quindi "su s2 ... tutti e 4", "su s3 solo in 1 su 4 (k 80 pesante: 1,03 contro 0,99)" e "probabile ma
  non provato" sono veri. Cali del VCPL su s3 −8,30 % e −9,07 %, come prima. La frase chiude 19c BASSO 1.

## Rilievi

**BASSO 1. Commento di `toccaleggero`: "A2 pesante 1,32" è sbagliato, vale 1,35.**
`lab/rtl-fpga/fase3a/a2/prova_controllo.sh` r. 89: `righe di A2, 5000 nelle altre di oggi. A2 pesante 1,32 contro
oggi 1,30: meglio`. Il caso scrive per A2 VCPL 5000 e t_x pesante 9000 ns: 250 × (35,9583 − 9,000) / 5000 =
**1,3479** (comando: `python3 -c "per=1e6/27810; print(250*(per-9000/1000)/5000)"` → `1.3479144192736427`; awk e
`verdetto.py` stampano `1.3479`). Oggi 1,2979 ≈ 1,30 è giusto. L'esito ("meglio", quindi A2 tiene) non cambia
perché 1,35 > 1,30, e il caso prende il suo mutante; è solo il numero del commento. Correzione: "A2 pesante 1,35".

## Aperti

- Nessuno legato alle domande. (Nota, non rilievo: `toccaleggero` ha parità piena fra oggi (a) e (b) anche nel
  pesante, ma i due campi leggeri sono uguali, quindi non prova lo spareggio "a parità (a)" del punto 4; il commento
  non dice che lo prova.)

## Edge-case audit (inline)

EDGE-CASE AUDIT (inline):
- `mutanti_controllo.sh`: copia senza `dati.txt` → `FERMO`, rc 2 (provato). Severity: Low. Blocks: no.
- `mutanti_controllo.sh`: `NON APPLICATO` lascia nella copia il mutante precedente, ma `continue` salta la prova e
  `presi != tot` fa fallire lo script (provato: rc 1). Severity: Low. Blocks: no.
- Spareggi a parità esatta in float: in tutti e 3 i casi i valori uguali vengono dalla stessa espressione sugli stessi
  numeri, quindi uguali al bit in awk e in Python (provato: ogni mutante di parità cambia l'esito). Severity: Low.
  Blocks: no.
- `toccaleggero` fa stampare a `verdetto.py` 4 righe `AVVISO` (3 margini uguali); `grep -q "VERDETTO: ..."` le ignora
  (provato). Severity: Low. Blocks: no.
Recommendation: Ship as-is because l'unico rilievo è un numero sbagliato in un commento (BASSO 1) che non cambia
nessun esito.

## Pre-Landing Review: 1 issue (0 critical, 1 informational)

- [INFORMATIONAL] (10/10) lab/rtl-fpga/fase3a/a2/prova_controllo.sh:89 - commento di `toccaleggero`: A2 pesante
  1,3479, non 1,32. Nella scala del compito: BASSO.

Gate edits: none: nel mio campo `gstack-gate-diff` non elenca hunk; letti a mano i 2 script di prova, nessun
controllo tolto o allentato (solo aggiunti).

## Esito

**PULITO** (zero CRITICO e zero ALTO provati). Rilievi: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1.

- Chiusi: 19b/19c ALTO 1 (lo script ora prova davvero: base OK, mutante nullo non contato, 18 su 18 ognuno con il
  suo caso); 19c BASSO 1 (s3 con il rumore d'ordine di tutti e due: frase nuova vera).
- BASSO 1 da correggere: `prova_controllo.sh` r. 89 "1,32" → "1,35".
- Il revisore esterno della skill non c'è (Codex non installato, nessun runner): va lanciato da chi mi ha lanciato.
