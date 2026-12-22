# A2, giro 9c: revisione delle correzioni del giro 8 (gstack `review`, full review, `--all-specialists`)

Revisore indipendente (un'altra istanza di Claude). Diff: `git diff 9572a363 7b3212b5 -- lab/rtl-fpga/fase3a/a2/
lab/rtl-fpga/fase3a/conto/ docs/rtl-fpga/fase3a/a2/PIANO-A2.md` (11 file, +222 −21). Rilievi di partenza: `gstack/08a`,
`08b`, `08c`. Non ho letto `gstack/09*.md`. Nel repo ho cambiato solo questo file; temporanei in `/tmp/a2-rev9c/`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti):**
  - `bash a2/prova_verdetto.sh` → `PROVA VERDETTO: OK`, uscita 0, 1 min 25 s;
  - `python3 -I a2/prova_impacchetta.py` (caso a mano) → `PROVA IMPACCHETTA: OK`, con i casi nuovi `nome`, `zeri`,
    `esiste` (`si ferma`) e i mutanti nuovi `nome del clock cambiato`, `nome del modulo cambiato` (`preso`);
  - `python3 -I a2/prova_misura.py` (con KaHyPar) → `PROVA MISURA: OK`, uscita 0, 5,6 s;
  - `bash a2/prova_righe.sh` → `PROVA RIGHE: OK`; `bash conto/prova_otto.sh` → `PROVA OTTO: OK` (9 s);
  - il mutante M17i da solo contro `prova_verdetto.sh` (`/tmp/a2-rev9c/m17i.py`): **preso** (`manca 'non cambiasse
    niente: 16.61 %'`, uscita 1);
  - un mutante mio di `misura.py` (ordine degli `anticipa/<n>` come testo invece che come numero) contro
    `prova_misura.py` (copia in `/tmp/a2-rev9c/mx/`): **sfugge** (rilievo B1);
  - `misura.py` (b) con una divisione salvata di un altro FNX-IR (`/tmp/a2-rev9c/b/`): uscita 1 con traccia (B3);
  - `otto.py --matrice oggi-k96-a-a0.txt --vcpl-da A2-k96-a-a0.txt` sulle uscite vere (solo lette): righe stampate (B2);
  - `otto.awk -v vcpl_da=` senza `-v matrice=`: uscita 0 (B4); `otto.py` nello stesso caso: uscita 2;
  - che la serie in corso non si rompa per l'impronta: `/tmp/a2/div/div-oggi.pkl` (solo letto) ha `fnx_sha`
    `cc58e734...2b54de`, lo stesso prefisso del FNX-IR del 64 core nel piano (r. 6); in `/tmp/a2/div/` non ci sono
    divisioni (b) vecchie senza impronta.
- **NON verificato:**
  - `mutanti_verdetto.py` intero (30 min, vietato): ho lanciato solo M17i;
  - `uguali.py` sul 64 core con il controllo nuovo di modulo e clock (memoria occupata dalla serie): l'ho visto solo
    leggendo il codice, `impacchetta.py` copia nome e clock;
  - `misura.py` e `corse.sh` sul 64 core (vietato); i numeri della serie in corso.

## Esito: PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 4 (B1-B4) |

Nota sul voto di B3 e B4: con le parole della skill gstack sono "CRITICAL" (contratto della riga di comando), e
`gstack-review-precision gate` li ha tenuti (confidenza 9/10). Con la scala del progetto sono BASSO: nessun numero
sbagliato arriva al verdetto, e in tutti e due i casi il programma si ferma o non è usato così da nessuno. È lo stesso
criterio del 08c (B2).

## 1. I rilievi del giro 8 sono chiusi?

| Rilievo | Chiuso? | Prova |
| --- | --- | --- |
| 08a BASSO 1 ("Il tempo per ciclo si stampa soltanto") | **sì** | la frase è tolta (diff del piano, r. 99-100); `grep "si stampa soltanto" PIANO-A2.md`: niente |
| 08a BASSO 2 / 08c B1 (A2 (b) col rumore d'ordine di oggi passa) | **sì** | caso 20 con il valore esatto: `attesod $T/asim.txt "non cambiasse niente: 16.61 %"` (`prova_verdetto.sh` r. 157); M17i in `mutanti_verdetto.py` r. 46; M17i da solo → preso. Il file `risultati/a2-mutanti-verdetto.txt` dice ancora `62 su 62` (non rilanciato con 63; aperto 2) |
| 08b BASSO 1 (`uguali.py` non guarda clock e modulo) | **sì** | `uguali.py` r. 67-68; `prova_impacchetta.py` → `preso (nome del clock cambiato)`, `preso (nome del modulo cambiato)`. Gli altri campi di `fnx.Fnx` (r. 29-36: ingressi, regs, mems, nodi, uscite) erano già confrontati |
| 08c B2 (`otto.py --matrice` esce con 1 e traccia) | **sì** | `otto.py` r. 122-135: numeri non interi e VCPL mancanti o ≤ 0 → `MANCA` e uscita 2; awk r. 39 e 48 uguale; `prova_otto.sh` (4b) li prova nei due modi |
| 08c B3 / 08a aperto 4 (`corse.sh` va avanti) | **sì** | `corse.sh` r. 13: `exit 1` dopo `FALLITA`. Il piano (r. 185) vuole anche "si scrive l'errore nel file dei risultati": quello resta un passo a mano |
| 08c B4 (capo "A2 non toglie niente" di lr10 non stampato) | **sì** | `otto.py --vcpl-da` (r. 149-155) e awk `-v vcpl_da=` (r. 45-47); piano r. 147-148; `prova_otto.sh` controlla `1.47-1.65` con VCPL 5000 nei due modi. Vedi B2 e B4 per due difetti nuovi piccoli |
| 08c aperto 1 (divisioni salvate senza impronta) | **sì** | `misura.py` r. 107-121, 130, 138, 204, 206; `prova_misura.py` parte 4 e la corsa con `altro.fnx` (uscita 2, `altro FNX-IR`). Solo per (a); per (b) vedi B3 |
| 08c aperto 2 (parti di `misura.py` senza prova) | **sì, in parte** | `prova_misura.py` prova `rimescola`, `fissa_per`, `vcpl_senza`, `carica` e il riuso fra i k. L'ordine numerico degli `anticipa/<n>` non è provato (B1) |
| 08c aperto 3 (controlli di `impacchetta.py` senza caso) | **sì** | casi `nome`, `zeri`, `esiste` → `si ferma` con il messaggio giusto |

## 2. Rilievi nuovi (nelle correzioni)

### B1 — BASSO. `prova_misura.py` non prova che gli `anticipa/<n>` si ordinano per numero

- Dove: `prova_misura.py` r. 55 e 65-66: i due registri sono `anticipa/9` e `anticipa/5`. Ordinati come numeri o come
  testo vengono uguali (5 prima di 9). Il docstring (r. 4-5) dice "gli anticipa/<n> per l'ordine dei loro n".
- Prova: mutante in `misura.py` r. 80, `int(d['nome'].split('/')[1])` → `d['nome'].split('/')[1]` (ordine come testo),
  copia in `/tmp/a2-rev9c/mx/`: `python3 -I a2/prova_misura.py` → `PROVA MISURA: OK`, uscita 0. Il mutante passa.
- Effetto: il codice vero è giusto (usa `int`, e il 08c l'ha provato sul 64 core: 1.457 letture nello stesso ordine).
  Sul 64 core gli id hanno un numero diverso di cifre, quindi l'ordine come testo sbaglierebbe le FPGA. La prova nuova
  non lo prenderebbe.
- Correzione: nel caso piccolo usare id con un numero di cifre diverso (per esempio `anticipa/10` e `anticipa/9`).

### B2 — BASSO. Con `--vcpl-da` le righe dei margini dicono "questa compilazione" ma mescolano due compilazioni

- Dove: `otto.py` r. 233-234, `'nome': f'questa compilazione, {n}'`, anche quando `vcpl_m` viene da `--vcpl-da`
  (r. 154); lo stesso in `otto.awk`.
- Prova: `otto.py corsa-21-12.txt taratura.txt --matrice oggi-k96-a-a0.txt --vcpl-da A2-k96-a-a0.txt` stampa
  `Byte per ciclo (MISURATO, matrice vera)` e `questa compilazione, con lo spostamento (VCPL 4605), PCIM diretto:
  250 MHz 1.36-1.64`. I byte sono di oggi e il VCPL 4605 è di A2: nessuna compilazione ha quel margine, e nell'uscita
  niente dice che il VCPL viene da un altro file. `prova_otto.sh` (r. 126) controlla proprio questa scritta.
- Effetto: nessuno sul verdetto (`righe.py` non usa `--vcpl-da`). Chi legge l'uscita salvata può prendere quella riga
  del 64 core per un risultato vero. Serve solo la riga di lr10.
- Correzione: con `--vcpl-da` scrivere nel nome "byte di questa compilazione, VCPL di <file>", o stampare solo le
  righe di lr10.

### B3 — BASSO (gstack: CRITICAL, contratto della riga di comando). In (b) l'impronta sbagliata ferma con traccia e uscita 1

- Dove: `misura.py` r. 204, `return tieni(g, F, fissa=carica(salvata, sha)['blocco_pozzo'])`. Gira dentro
  `compila_fpga` (r. 208), che non ha un `try`. In (a) lo stesso errore dà `MISURA SI FERMA` e uscita 2 (r. 162-166).
- Prova (`/tmp/a2-rev9c/b/`): `misura.py mano.fnx A2 96 b s2` (uscita 0, salva `div-A2-s2.pkl`), poi
  `misura.py altro.fnx A2 80 b s2` con la stessa `--divisione-oggi` → uscita **1**, traccia Python che finisce con
  `ErroreMisura: .../div-A2-s2.pkl: fatta su un altro FNX-IR`.
- Effetto: si ferma comunque, e `corse.sh` si ferma con ogni uscita diversa da 0. Nessun numero sbagliato.
  `prova_misura.py` prova solo il caso (a).
- Correzione: un `try/except ErroreMisura` intorno a `compila_fpga` (prende anche `fissa_per`, che oggi fa lo stesso),
  e un caso (b) in `prova_misura.py`.

### B4 — BASSO (gstack: CRITICAL, controllo saltato). `otto.awk` ignora `vcpl_da` senza `matrice`

- Dove: `otto.awk` r. 45: il blocco `if (vcpl_da != "")` sta dentro `if (matrice != "")` (r. 35).
- Prova: `awk -v dati=... -v vcpl_da=A2-k96-a-a0.txt -f conto/otto.awk taratura.txt corsa-21-12.txt` → uscita 0,
  margini con i VCPL della fase 2, nessuna riga con `VCPL 4605`. `otto.py ... --vcpl-da A2-k96-a-a0.txt` senza
  `--matrice` → `MANCA: --vcpl-da vuole --matrice e un file`, uscita 2. I due modi non fanno la stessa cosa.
- Effetto: awk è il secondo modo del conto, e nessuno script lo chiama così. Nessun numero sbagliato nel verdetto.
- Correzione: in awk, `vcpl_da != "" && matrice == ""` → `MANCA` e uscita 2, e un caso in `prova_otto.sh`.

## 3. Confermati (provati giusti)

1. Le 5 prove passano (sez. in cima). `vcpl_senza` spostato in una funzione: il conto è lo stesso di prima (r. 100-104
   contro le due righe tolte); `prova_misura.py` parte 3 lo prova anche con una FPGA provata e non tenuta.
2. `carica`/`salva`: l'impronta è il sha256 del file FNX-IR. La divisione salvata viene rifiutata se è di un altro
   file (parte 4 e corsa vera con `altro.fnx`, uscita 2). `salva` scrive in `.nuovo` e poi `os.replace`: un arresto a
   metà non lascia un `.pkl` rotto.
3. La serie in corso è compatibile con il formato nuovo: `div-oggi.pkl` ha `fnx_sha`, e non ci sono `.pkl` (b) vecchi.
4. `otto.py --vcpl-da` e `otto.awk -v vcpl_da=` danno gli stessi numeri (`prova_otto.sh`); il conto del commento
   torna: 250 × (35,958 − 6,4757) / 5000 = 1,474 e 250 × (35,958 − 3,0342) / 5000 = 1,646.
5. I due capi di lr10 nel piano (r. 147-148) sono quelli che i programmi calcolano (byte di A2 e VCPL di A2; byte di
   oggi e VCPL di A2).
6. Sicurezza: nessun `shell=True`; i `pickle` letti sono file della misura stessa; nessun segreto nel diff.

## 4. Aperti (cosa li deciderebbe)

1. **`uguali.py` sul 64 core con il controllo nuovo.** Non l'ho rilanciato (memoria occupata). Lo decide
   `uguali.py --solo-struttura` sul 64 core quando la serie è finita. Leggendo il codice passa: `impacchetta.py` copia
   nome e clock.
2. **`risultati/a2-mutanti-verdetto.txt` è del giro 8** (`62 su 62`, commit 9572a363), e oggi i mutanti sono 63.
   Lo decide `python3 -I a2/mutanti_verdetto.py` intero (30 min). M17i da solo è preso.
3. **"si scrive l'errore nel file dei risultati"** (piano r. 185): `corse.sh` ora si ferma, ma scrive l'errore solo a
   schermo e nel `.log`. Se il piano vuole che lo scriva lo script, non lo fa. Se è un passo a mano, va bene così.
4. Piccolo, non un rilievo: `prova_misura.py` crea una cartella con `tempfile.mkdtemp()` e non la cancella.

## Come ha girato la skill gstack

- Strumento Skill `gstack`: il router porta a `/review`. Ho letto `review/SKILL.md`, `sections/review-army.md`,
  `references/specialist-dispatch.md`, `sections/edge-case-audit.md` (rubrica e registro) e le parti di
  `sections/full-workflow.md` sugli step 3-5.8.
- `gstack-skill-start`: proponeva l'aggiornamento (1.111.7.0 → 1.113.1.0) e la domanda sulla telemetria. Non ho
  aggiornato e ho lasciato la telemetria `off`: sono cambi alla macchina (CLAUDE.md, Autorizzazione punto 4). Deciso
  da Claude, da rivedere.
- `gstack-review-precision select --all-specialists`: `REVIEW_MODE: multi-agent`, 10 specialisti (security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting). Il selettore guarda tutto il diff fino a HEAD (2.996 righe); il diff da rivedere è di 243 righe.
- **In questa istanza non c'è lo strumento Agent**, quindi: 0 specialisti lanciati come agenti, e la revisione dei
  casi limite (4.8) fatta in linea (doveva essere un agente). Ho applicato io le liste, nello stesso contesto:
  - testing → B1 e aperto 2;
  - api-contract → B3 e B4;
  - maintainability → B2;
  - data-migration (formato nuovo dei `.pkl`) → confermato 3;
  - security, performance, design, state-machines, simplification, cross-cutting → niente.
- Codex: `CODEX_MODE: not_installed`, voce esterna non disponibile. Per la regola di CLAUDE.md il revisore esterno lo
  lancia chi mi ha dato il compito.
- Gate scan: `GATE_SUMMARY: listed=8 eligible=4 inspected=4 unread=0 tagged={RH-13:3,RH-16:1}`. Nel perimetro c'è
  solo `prova_misura.py` (RH-13: `# noqa: E402` dopo `sys.path.insert`, lo stesso schema di `misura.py` e del
  compilatore; RH-16: file di prova nuovo). Il resto (`fase3/banco/test_n1.py`) è fuori dal perimetro. Gate edits: 1
  letto, tenuto. Deciso da Claude, da rivedere.
- `gstack-review-precision gate` su B3 e B4: tenuti come CRITICAL (9/10) con le parole di gstack; voto del progetto
  BASSO (sopra).
- Registro: `review` con `completed:false` (specialisti come agenti e voce esterna mancanti), `edge-case-audit`
  in-host. Fix-First: nessuna correzione, come chiesto. Ai punti di approvazione ho scelto la raccomandazione:
  deciso da Claude, da rivedere.

`Pre-Landing Review: 4 issues (2 critical, 2 informational)` con le etichette gstack. È INCOMPLETE per le regole della
skill (specialisti come agenti e voce esterna mancanti). Con la scala del progetto: 0 CRITICO, 0 ALTO, 0 MEDIO,
4 BASSO. Gate edits: 1 letto (prova_misura.py), tenuto.
