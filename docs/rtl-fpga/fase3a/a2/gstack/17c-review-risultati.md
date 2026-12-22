# 17c: gstack `review` (full review, `--all-specialists`) sulle correzioni del giro 3 di RISULTATI-A2.md (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Diff: `git diff f73762cc 17058264 --`
`docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md`, `lab/rtl-fpga/fase3a/a2/`, `lab/rtl-fpga/fase3a/risultati/a2-misura-extra/`.
Ho letto i rilievi del giro 3 (`16b`, `16c`) per dire se sono chiusi. Non ho letto i file `17*.md`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti su questa macchina, file temporanei solo in `/tmp/a2-ris4c/`):**
  - `prova_controllo.sh` del repo: `PROVA CONTROLLO: OK`, rc 0.
  - I 3 casi sintetici nuovi rifatti con lo stesso generatore (copiato in `/tmp/a2-ris4c/sint.py`). Ho fatto girare
    l'awk e `verdetto.py` su ognuno e ho rifatto i margini a mano (sotto, "Confermati" 2).
  - 30 mutanti miei di `controllo_verdetto.awk`, provati con `prova_controllo.sh` in copie
    (`/tmp/a2-ris4c/prog/mutanti.py`, cartelle `/tmp/a2-ris4c/m/<n>/`). L'awk del repo è rimasto intatto (`cmp`
    con `17058264`).
  - Due ingressi miei, validi, che la prova non contiene: `solo96` e `solob` (`/tmp/a2-ris4c/prog/solo96.py`).
  - La riga tolta dall'awk (`fermo { exit 2 }`): l'awk vecchio (`f73762cc`) e quello nuovo danno la stessa uscita e
    lo stesso codice su 13 ingressi: quello vero, 5 casi sintetici e 7 guasti, fra cui una riga con 8 campi.
  - `divisione_da_b.py` rifatto in `/tmp/a2-ris4c/`:
    - su `div-oggi-s2.pkl` e `div-oggi-s3.pkl` esce con 0 e scrive file **byte per byte uguali** a
      `/tmp/a2/divx/div-oggi-s{2,3}-come-a.pkl`;
    - su `div-A2-s1.pkl`, `div-A2-s2.pkl` e `div-A2-s3.pkl` esce con 2 (`FERMO: la divisione B non è una divisione
      di oggi`).
  - `conto/otto.py --matrice` rifatto sulle 5 uscite di `a2-misura-extra/`, con lo stesso comando di
    `corse_extra.sh`: tutti e 5 i `.otto` sono uguali (`cmp`). Anche `confronto_extra.py` rifatto dà un'uscita
    uguale a `confronto.txt`.
  - Le 5 uscite: ognuna ha il suo `.txt.log` uguale byte per byte. Nessuna ha `ATTENZIONE`. Le intestazioni
    (`circuito`, `k`, `divisione a`, `id a0`, `metodo fissa`) tornano con gli argomenti di `corse_extra.sh`.
  - Lo script `corse_extra.sh` letto riga per riga contro `corse.log`, le ore dei file, `misura.py` (argomenti
    r. 144-151, scrittura dell'uscita r. 245-246) e `corse.sh`. Controllo di sintassi con `bash -n`: ok.
  - Strumenti della skill: `gstack-gate-diff`, `gstack-review-precision select --all-specialists`,
    `gstack-banned-terms`, `gstack-codex-probe preflight`, `gstack-outside-voice runners`, `gstack-review-log`.
- **NON verificato:**
  - non ho lanciato `misura.py`, `corse.sh` né `corse_extra.sh` (vietato dal compito). Che `corse_extra.sh` rifaccia
    le 5 corse lo dico dalla lettura del codice e dalle uscite, non da una corsa;
  - i "14 mutanti dell'awk presi su 14" del documento: non so quali siano. Nel repo, fuori da `gstack/17*`, non c'è
    un programma di mutanti per l'awk (`mutanti_verdetto.py` è per `verdetto.py`). Ho fatto i miei;
  - se `corse_extra.sh` sia proprio il testo lanciato il 22/12: non si può provare (vedi "Aperti" 3);
  - gawk non c'è sulla macchina: ho usato mawk 1.3.4.

## Come è andata la skill

- **Skill:** gstack → `review`, versione completa: `SKILL.md`, `full-workflow.md`, `review-army.md`,
  `edge-case-audit.md`, le liste degli specialisti e `qa/sections/scope.md`.
  - `gstack-review-log --start review` e `--start edge-case-audit` sono aperti. I record sono chiusi con `--finish`.
  - Aggiornamento di gstack e domanda sulla telemetria: saltati. Sono impostazioni dell'account e io sono un
    sotto-agente (deciso da Claude, da rivedere).
- **Gate scan:** `gstack-gate-diff f73762cc` arriva fino a `HEAD` (`8ea2353b`), quindi vede anche altri lavori.
  - Elenca 7 hunk, tutti fuori dal mio campo (fase3, g1-g2, isa-v4, u5). Nel mio campo: 0.
  - Prior learning applied: `gate-diff-misses-italian-test-names` (confidence 8/10, 21/12). Quindi le due modifiche
    alle prove le ho lette a mano:
    - `prova_controllo.sh` aggiunge 1 ingresso guasto (`zero`) e 3 casi della regola. Non toglie e non allenta
      niente;
    - `controllo_verdetto.awk` toglie la r. `fermo { exit 2 }`. Non era mai eseguita: ogni `fermo = 1` (r. 9, 11, 15)
      è seguito da `exit 2` nella stessa azione. L'uscita è uguale su 13 ingressi (sopra). Non allenta niente.
  - **Gate edits:** 0 elencati nel mio campo, 2 letti a mano, 0 rilievi.
- **Banned terms:** `none` (il repo non ha una lista).
- **Specialisti:** `select --all-specialists` → `Dispatching 10 specialists: security, data-migration, api-contract,
  design, performance, state-machines, testing, maintainability, simplification, cross-cutting.`
  - In questa sessione non c'è lo strumento Agent, quindi ho applicato io le liste, una per una.
  - **Testing:** per i buchi della prova vedi "Aperti" 1-2. Il controllo nuovo di `divisione_da_b.py` non ha una
    prova salvata; l'ho provato io (rc 2 sulle 3 divisioni di A2). È una nota, non un errore.
  - **Cross-cutting / edge-case:** sotto.
  - **Maintainability / simplification:** solo note.
  - **Gli altri 6:** niente su cui lavorare. Non ci sono rete, database, API, interfaccia o stati. I pickle letti sono
    file del progetto.
- **Revisore esterno della skill:** `gstack-codex-probe preflight` → `CODEX_MODE: not_installed`;
  `gstack-outside-voice runners`: tutti `UNAVAILABLE`.
  - Non ho lanciato un'altra istanza di Claude: l'istanza indipendente di questa revisione sono io, e non ho lo
    strumento Agent.
  - Il revisore esterno nuovo lo lancia chi mi ha lanciato (regola di CLAUDE.md).
- **Punti di approvazione della skill:** Fix-First (passo 5): non correggo, scrivo solo il rapporto (deciso da
  Claude, da rivedere).

## I rilievi del giro 3: sono chiusi?

| Rilievo | Stato | Prova |
| --- | --- | --- |
| 16b MEDIO M1 (la prova non prende i mutanti delle regole 4-6) | **chiuso** | Ci sono i 4 casi chiesti in "cosa la chiuderebbe": `solo80` (un solo k), `leggugu` (leggero uguale), `minmax` (minimo e massimo scelgono in modo diverso) e `zero` (VCPL 0). I mutanti che M1 chiama "i più gravi" ora sono presi: "tiene con un solo k" lo prende `solo80`, "leggero meglio" lo prende `leggugu`. Sono presi anche "scelta col massimo" (`minmax`) e "VCPL 0 accettato" (`zero`). Resta il caso speculare (solo k 96): "Aperti" 1 |
| 16b BASSO B1 (nessun file dice "uscita 0" né il comando) | **chiuso, con un limite** | I comandi sono in `a2/corse_extra.sh`, e `corse.log` ha una nota. Il codice d'uscita delle corse del 22/12 non è stato scritto allora e non si può ricuperare: `corse.log` non ha righe `uscita N`. Che fosse 0 lo sostengono il codice e le uscite (sotto, "Confermati" 4) |
| 16c BASSO 1 (nessun caso con un solo k) | **chiuso** | `solo80` è proprio il caso chiesto: l'ingresso a k 80 passa, a k 96 A2 è uguale a oggi. Il mutante M17 (`if (!passa && k == 80)`) ora fa fallire la prova: `ERRATO: solo80 non dà 'piano B' (awk)` |
| 16c BASSO 2 (`divisione_da_b.py` accetta una divisione di A2) | **chiuso** | Sulle 3 divisioni di A2 ora esce con 2. Sulle divisioni s2 e s3 di oggi esce con 0, con file uguali byte per byte a quelli usati |
| 16c note (commento r. 2-3, "0,66-0,78", riga che non scatta mai) | **chiuse** | Il commento ora dice 12 + 5. "0,63-0,78" è giusto: 0,6339-0,7769 (16c). La riga è tolta e l'uscita è uguale |
| 16c nota "Riproducibilità" (i 5 comandi non sono scritti) | **chiusa** | `corse_extra.sh` |

## Confermati (rifatti dai dati)

1. **Le frasi nuove del documento (r. 18 e r. 34-38) sono vere.**
   - I 12 ingressi sbagliati sono quelli del `for` (r. 16). Ognuno cambia l'ingresso, esce con 2 e non stampa
     `CONTROLLO`.
   - I 5 casi danno l'esito scritto, sia con l'awk sia con `verdetto.py`: `uguale` → piano B, `leggero` → piano B,
     `solo80` → piano B, `leggugu` → A2 tiene, `minmax` → A2 tiene. La prova controlla tutti e due i programmi su
     tutti e 5 i casi.
2. **I casi sintetici provano quello che dicono i commenti. Margini rifatti a mano:** margine =
   250 × (35,95829 − t_x/1000) / VCPL, e con t_x = 10.000 ns il numeratore è 6.489,57.
   - **`solo80`:**
     - oggi (a) ha VCPL 5.643 / 5.900 / 5.408, cioè 1,1500 / 1,0999 / 1,2000: campo 1,0999-1,2000;
     - oggi (b) è a0 più s2 5.794 e s3 5.500 (1,1201 e 1,1799): campo 1,1201-1,1799;
     - il minimo di (b) è più alto, quindi si sceglie (b);
     - k 80: A2 ha VCPL 4.635 / 4.326 / 4.476, cioè 1,4001 / 1,5001 / 1,4499. Il minimo 1,4001 supera 1,1799:
       "meglio". Il leggero è uguale al pesante (t_x uguali), quindi anche lì "meglio": passa;
     - k 96: A2 (a) = 1,0999-1,2000 e A2 (b) = 1,1201-1,1799, tutti e due "uguale" contro 1,1201-1,1799: non passa;
     - esito piano B. Il mutante "tiene se passa un k" darebbe "tiene": la prova lo prende.
   - **`leggugu`:**
     - oggi ha t_x leggero 4.808 ns, quindi leggero / pesante = 31,1503 / 25,9583 = 1,2000. Oggi (b) leggero è
       1,3441-1,4159;
     - A2 (a) ha VCPL 4.992 / 4.807 / 4.635, cioè 1,3000 / 1,3500 / 1,4001, con leggero = pesante;
     - pesante: 1,3000 > 1,1799, quindi "meglio";
     - leggero: 1,3000 non supera 1,4159 e 1,4001 non sta sotto 1,3441, quindi "uguale" (non per un pelo: 0,12 e
       0,06 di distanza). Passa a tutti e due i k: A2 tiene;
     - A2 (b) dà "uguale" e "peggio", quindi passa solo per (a). Il mutante `cl == "meglio"` dà piano B: la prova
       lo prende.
   - **`minmax`:**
     - oggi (a) ha VCPL 5.643 / 6.490 / 4.326, cioè 1,1500 / 0,9999 / 1,5001: campo 0,9999-1,5001;
     - oggi (b) ha VCPL 5.643 / 5.900 / 5.408: campo 1,0999-1,2000;
     - con il minimo si sceglie (b), e A2 (a) 1,3000-1,4001 è "meglio": tiene;
     - con il massimo si sceglierebbe (a), e A2 (a) sarebbe "uguale" (1,3000 < 1,5001; 1,4001 > 0,9999). Anche A2
       (b) 1,0999-1,2000 sarebbe "uguale": piano B;
     - il mutante "scelta col massimo" è preso, due volte (verdetto e riga `oggi (b)`).
   - **`zero`:** VCPL "0" non passa la regex `^[1-9][0-9]*$`, e la prova lo prende solo così: il mutante
     `^[0-9]+$` fa fallire `zero`.
   - Nessun caso è vicino a un confine: il confronto più stretto ha 0,02 di distanza (`solo80` k 96: 1,0999 contro
     1,1201). Quindi l'approssimazione 35,958 del generatore non cambia nessun esito.
3. **`divisione_da_b.py`, controllo nuovo (r. 31-34).**
   - Prende le divisioni di A2 per i registri `count_pacco_`: `div-A2-s2.pkl` ne ha 140, `div-oggi*.pkl` 0.
   - La prima metà del controllo (`not any(CONTATORE in n)`) da sola non distingue: `div-A2-s2.pkl` ha 142 nomi con
     `tl2axi4/count`, perché anche `…/tl2axi4/count_pacco_<n>` lo contiene (`impacchetta.py` r. 41).
   - Il controllo intero funziona: rc 2 sulle 3 di A2 e rc 0 su s2 e s3, con le stesse uscite di prima.
4. **`corse_extra.sh` rifà le corse descritte** (lettura riga per riga; non lanciato).
   - **Divisioni:** costruisce `$DIV/../divx/div-oggi-s{2,3}-come-a.pkl` con `divisione_da_b.py`. Con `DIV=/tmp/a2/div`
     è proprio `/tmp/a2/divx/`, e i file che ne escono sono uguali byte per byte a quelli lì (rifatti da me). Ora di
     creazione dei file: 06:49, come la prima riga di `corse.log`.
   - **Le 5 corse:** sono `misura.py FNX <circuito> <k> a a0 --divisione-oggi divx/div-oggi-<s>-come-a.pkl`, nello
     stesso ordine di `corse.log` (oggi 96 s2, A2 96 s2, A2 96 s3, A2 80 s2, A2 80 s3).
   - **Nomi:** i file d'uscita (`<c>-k<k>-su-oggi-<s>.txt` e `.txt.log`) hanno gli stessi nomi di quelli nel repo.
     Le righe `== HH:MM c k s` hanno lo stesso formato.
   - **Intestazioni:** le 5 uscite dicono `circuito`, `k`, `divisione a`, `id a0`, cioè gli stessi argomenti.
   - **Ore:** ogni uscita finisce quando parte la corsa dopo (07:04, 07:21, 07:36, 07:50, 08:03). `secondi 819` di
     A2 k80 s3 torna con 07:50 → 08:03.
   - **Coda:** `.otto` e `confronto.txt` rifatti con gli stessi comandi sono uguali.
   - **"Uscita 0":** `misura.py` scrive l'uscita solo alle r. 245-246, alla fine di `main()`, e la stampa. Ogni
     `.txt.log` è uguale al suo `.txt`, quindi dopo non c'è stato nessun errore stampato. Non ci sono `.tmp` rimasti.
5. **La riga tolta dall'awk** non cambia niente (13 ingressi, sopra). Anche la riga con 8 campi si ferma ancora con
   2 (`FERMO: riga senza 7 campi`).

## Mutanti miei (30)

| Presi dalla prova (18) | Non presi (12) |
| --- | --- |
| k80 solo (M17), tiene se passa un k, leggero `== "meglio"`, leggero ignorato, scelta col massimo, (b) pesante senza a0, (b) leggero senza a0, VCPL 0 accettato, senza `vista`, senza `$7<$6`, senza `fermo` nell'`END`, solo A2 (b) conta, passa solo se tutte e due, ciclo sbagliato (27.800), pesante da `$6`, leggero di A2 contro il pesante di oggi, "meglio" col massimo di A2 | **k96 solo**, **scelta col leggero**, **solo A2 (a) conta**, a0 tolto solo dal minimo pesante di (b), `>=` in "meglio", `<=` in "peggio", spareggio `>` al posto di `>=`, spareggio sul minimo `>=`, soglia t_x 100, senza tetto 35.000, senza `NF != 7`, senza `nv != 22` |

Dei 12 non presi:

- 1 è equivalente: `nv != 22`. `attesa` e `vista` lo rendono superfluo.
- 3 cambiano solo come si trattano ingressi sbagliati che la prova non contiene: soglia 100 (anche `micro` ha t_x
  sotto 100), tetto, 8 campi. Gli ingressi validi non cambiano.
- 8 cambiano l'esito su ingressi validi. La prova però non dice di coprire nessuno di questi casi: lo dice solo
  per i suoi 12 + 5. Quindi per la regola del compito non sono rilievi; li metto negli "Aperti". I tre in grassetto
  cambiano il verdetto in casi non al confine (provato, sotto). Gli altri 5 contano solo a parità esatta o quando a0
  è il minimo di (b).

## Rilievi

Nessun rilievo serio e provato.

## Note (non sono errori)

- **[ADVISORY] `divisione_da_b.py` r. 30-32:** il commento dice "ha i contatori `tl2axi4/count`", ma questa parte
  del controllo è vera anche per A2 (142 nomi). Il lavoro lo fa solo `count_pacco_`. Va bene così, ma il commento fa
  credere che i controlli siano due.
- **[ADVISORY] `corse_extra.sh` r. 2-3:**
  - "Sono i comandi lanciati il 22/12" non è alla lettera. Lo script scrive `   uscita $r` in `corse.log`, e il
    `corse.log` del 22/12 non ha queste righe. La riga dopo lo dice ("ora scrive anche il codice d'uscita"), quindi
    la frase è onesta, ma il testo lanciato quel giorno era un altro;
  - la r. 3 dice "mv dopo &&", e lo script usa `[ $r = 0 ] && mv`: è la stessa cosa.
- **[ADVISORY] `corse_extra.sh` r. 19-20:**
  - la coda non guarda il codice d'uscita di `otto.py` (e lo chiama senza `-I`). Se `otto.py` fallisse, il `.otto`
    resterebbe troncato e `confronto.txt` verrebbe riscritto prima che `confronto_extra.py` cada;
  - lo script finirebbe comunque con un codice diverso da 0 (quello di `confronto_extra.py`, l'ultimo comando).
    Non l'ho provato lanciando lo script, perché è vietato;
  - nell'uso fatto il 22/12 non è successo: i `.otto` rifatti sono uguali.
- **[ADVISORY] `prova_controllo.sh` r. 27:** il generatore usa 35,958 al posto di 1e6/27810 = 35,95829. Non cambia
  nessun esito (il confronto più stretto ha 0,02 di distanza).

## Edge-case audit (inline)

EDGE-CASE AUDIT (inline):
- `divisione_da_b.py`: le divisioni di A2 ora si fermano con 2. Una divisione già in forma (a) data come B
  (`div-oggi.pkl`) passa e viene riscritta uguale: non dà un risultato sbagliato. Severity: Low. Blocks: no.
- `corse_extra.sh`: senza argomenti si ferma (`set -u`). Una corsa fallita lascia `FALLITA` in `corse.log` e
  `exit 1`, e il `.txt` non viene scritto, quindi rilanciando la corsa si rifà. Le uscite già fatte si saltano
  (`[ -s $f ]`). La coda senza controlli è nelle note. Severity: Low. Blocks: no.
- `prova_controllo.sh`: se il generatore Python fallisce, i file mancano e l'awk non trova l'ingresso, quindi la
  prova dice `ERRATO` (non resta "OK" per sbaglio). `set -- $c` dentro il ciclo non tocca niente dopo. Il codice
  d'uscita di `verdetto.py` non si guarda, ma un `INGRESSO SBAGLIATO` non contiene `VERDETTO:`, quindi la prova
  fallisce lo stesso. Severity: Low. Blocks: no.
- Recommendation: tenere com'è, e aggiungere `solo96` e `solob` (Aperti 1-2), because sono le due parti delle
  regole 5-6 dove un errore futuro dell'awk cambierebbe il verdetto senza che la prova se ne accorga.

## Aperti (cosa li deciderebbe)

1. **Il caso speculare di `solo80`: A2 passa solo a k 96.**
   - Ingresso `solo96` (`/tmp/a2-ris4c/sint/solo96`): k 80 come k 96 di `solo80` (A2 uguale a oggi), k 96 come k 80
     di `solo80` (A2 1,40-1,50).
   - L'awk dà `CONTROLLO: piano B`, `verdetto.py` dà `VERDETTO: piano B`.
   - Il mutante `if (!passa && k == 96) tiene = 0` dà `CONTROLLO: A2 tiene`, eppure `prova_controllo.sh` dà
     `PROVA CONTROLLO: OK`.
   - Non è un rilievo, perché la prova dice di coprire solo "passa solo a k 80". Lo deciderebbe aggiungere `solo96`
     alla prova.
2. **Regola 5, "basta una divisione di A2": nessun caso in cui passa solo A2 (b).**
   - Ingresso `solob`: A2 (a) uguale a oggi, A2 (b) 1,40-1,50, a tutti e due i k. L'awk e `verdetto.py` danno
     "A2 tiene".
   - Il mutante "conta solo A2 (a)" (`&& dd == "a"`) dà `CONTROLLO: piano B`, e la prova dà OK.
   - Stesso discorso per "scelta col leggero" (regola 4, lo segnalava già 16b). In `minmax` e `leggugu` il minimo
     leggero sceglie la stessa divisione del minimo pesante, quindi non lo distinguono.
   - Lo deciderebbero `solob` e un caso in cui il minimo pesante e il minimo leggero scelgono divisioni di oggi
     diverse.
3. **Il testo esatto lanciato il 22/12 e i "14 mutanti su 14".**
   - Che `corse_extra.sh` sia il testo lanciato non si può più provare, perché manca il codice d'uscita di allora.
     Lo direbbe solo rilanciare `corse_extra.sh` in una cartella nuova e confrontare le uscite: circa 75 min, e non
     era permesso.
   - Quali sono i 14 mutanti lo direbbe un programma salvato nel repo, come `mutanti_verdetto.py` per `verdetto.py`.
     Oggi, se ci sono, stanno solo in `gstack/17*`, che non ho letto.

## Pre-Landing Review: No issues found.

- [ADVISORY] lab/rtl-fpga/fase3a/a2/divisione_da_b.py:30-32: la metà "contatori" del controllo è vera anche per A2.
- [ADVISORY] lab/rtl-fpga/fase3a/a2/corse_extra.sh:2-3, 19-20: "comandi lanciati" non è alla lettera; la coda non
  controlla `otto.py`.

Gate edits: none: nel mio campo `gstack-gate-diff` non elenca hunk. A mano: 2 letti
(`prova_controllo.sh` aggiunge casi, `controllo_verdetto.awk` toglie una riga mai eseguita, uscita uguale), 0
rilievi.

## Esito

**PULITO.** Rilievi: CRITICO 0, ALTO 0, MEDIO 0, BASSO 0.

- Tutti i rilievi del giro 3 sono chiusi: 16b M1 e B1 (B1 con il limite del codice d'uscita non scritto allora),
  16c BASSO 1-2 e le note.
- I 3 casi sintetici nuovi provano quello che dicono i commenti: margini rifatti a mano, nessuno vicino a un
  confine, e ognuno prende il mutante per cui è fatto.
- `corse_extra.sh`, letto contro le uscite, gli orari, le divisioni rifatte e `misura.py`, rifà le 5 corse
  descritte.
- Restano aperti 2 buchi della prova (solo k 96; solo A2 (b) / scelta col leggero), che la prova non dice di
  coprire.
- Il revisore esterno della skill non c'è (Codex non installato, nessun runner): va lanciato da chi mi ha lanciato.
