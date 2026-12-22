# 19c: gstack `review` (full review, `--all-specialists`) sulle correzioni del giro 5 di RISULTATI-A2.md (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Diff: `git diff e57e88ce 4843e701 --`
`docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md` `lab/rtl-fpga/fase3a/a2/prova_controllo.sh`
`lab/rtl-fpga/fase3a/a2/mutanti_controllo.sh` `lab/rtl-fpga/fase3a/risultati/a2-mutanti-controllo.txt`.
Ho letto i rilievi del giro 5 (`18b`, `18c`). Non ho letto `gstack/19*.md`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti su questa macchina, temporanei solo in `/tmp/a2-ris6c/`):**
  - albero di lavoro pulito (`git status --short` vuoto) prima e dopo, tranne questo file;
  - `bash a2/prova_controllo.sh` del repo: `PROVA CONTROLLO: OK`, rc 0;
  - `bash a2/mutanti_controllo.sh` del repo: `mutanti presi: 18 su 18`, rc 0, uscita uguale a
    `risultati/a2-mutanti-controllo.txt` (`diff` vuoto);
  - per ogni mutante della lista (`/tmp/a2-ris6c/chk/chk.sh`): il testo da cambiare c'è **una volta sola** nell'awk
    (occ=1 per tutti e 18), il file mutato è **diverso** dall'originale (18 su 18), l'awk mutato gira sull'ingresso vero
    senza errori (rc 0, stderr vuoto);
  - **la copia di base senza mutante**, fatta come la fa `mutanti_controllo.sh`: `PROVA CONTROLLO: FALLITA` (rilievo ALTO 1);
  - lo stesso script con due mutanti che non cambiano niente (`/tmp/a2-ris6c/id_mut.sh`): tutti e due `PRESO`;
  - i 18 mutanti rifatti con una copia completa (`/tmp/a2-ris6c/chk/chk2.sh`, con `fase2/numeri/dati.txt` al suo posto;
    base `OK`): 15 presi, 3 no (uscita in `/tmp/a2-ris6c/chk2.out`);
  - i 3 non presi contro l'awk vero su 1.500 ingressi a caso (`/tmp/a2-ris6c/fz/`): `>=` e `<=` 0 differenze; "a0
    tolto dal minimo pesante" 17 differenze, tutte con a0 minimo pesante sia di oggi (a) sia di oggi (b) a uno dei k;
  - il caso nuovo `a0leggero`: generatore estratto dallo script e rilanciato (`/tmp/a2-ris6c/gen.py`), margini rifatti con
    un mio programma (`/tmp/a2-ris6c/mio.py`, ciclo 1e6/27810), più awk e `verdetto.py` (sotto);
  - le frasi nuove del documento (375 MHz, s3, sez. 4) contro `risultati/a2-ingresso-verdetto.txt`,
    `risultati/a2-misura-extra/confronto.txt` e la tabella VCPL (conti in `/tmp/a2-ris6c/s3.py` e con awk);
  - `a2/prova_verdetto.sh` caso 14 (`a0b`) e `a2/mutanti_verdetto.py` (copia con `dati.txt`, r. 10) letti;
  - strumenti della skill: `gstack-review-log --start` (review, edge-case-audit), `gstack-gate-diff`,
    `gstack-banned-terms`, `gstack-review-precision select --all-specialists` e `gate`, `gstack-codex-probe preflight`,
    `gstack-outside-voice runners`, `gstack-learnings-search`.
- **NON verificato:**
  - non ho lanciato `misura.py`, `corse.sh` né `corse_extra.sh` (vietato dal compito) e non ho scritto in `/tmp/a2/`;
  - `prova_verdetto.sh` e `mutanti_verdetto.py` non rilanciati: letti, e letta l'uscita salvata
    `risultati/a2-mutanti-verdetto.txt` (63 su 63, ogni riga con il suo `ERRATO`);
  - gawk non c'è sulla macchina: tutto con mawk 1.3.4.

## Come è andata la skill

- **Skill:** gstack → `review`, versione completa: ho seguito `review/SKILL.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md` sul diff giusto.
  - Aggiornamento di gstack e domanda sulla telemetria: saltati, sono impostazioni dell'account e io sono un
    sotto-agente (deciso da Claude, da rivedere).
- **Gate scan:** `gstack-gate-diff e57e88ce` arriva fino a HEAD e vede altri lavori: 2 hunk `RH-13`, tutti in
  `fase3/banco/test_cl.py` (fuori campo). Nel mio campo 0 hunk elencati; `prova_controllo.sh` e
  `mutanti_controllo.sh` sono prove, lette a mano: `prova_controllo.sh` aggiunge un caso (`a0leggero`) e cambia un
  commento, non toglie né allenta nessun controllo; `mutanti_controllo.sh` è nuovo (rilievo ALTO 1).
- **Banned terms:** `none`.
- **Specialisti:** `select --all-specialists` → `Dispatching 10 specialists: security, data-migration, api-contract,
  design, performance, state-machines, testing, maintainability, simplification, cross-cutting.` In questa sessione
  non c'è lo strumento Agent: ho applicato io le liste. Il diff nel mio campo è di 95 righe. Testing: rilievo ALTO 1.
  Maintainability (advisory): sotto, "Note". Security: nessun segreto, nessuna rete; `rm -r -- "$M"` solo sulla
  cartella di `mktemp`. Gli altri 7: niente su cui lavorare (nessun database, API, interfaccia, stato).
- **Revisore esterno della skill:** `CODEX_MODE: not_installed`; `gstack-outside-voice runners`: tutti
  `UNAVAILABLE`. Senza strumento Agent non lancio un'altra istanza: quella indipendente di questa revisione sono io;
  il revisore esterno nuovo lo lancia chi mi ha lanciato (regola di CLAUDE.md).
- **Precision gate** (richiesto con un CRITICAL della skill): `gstack-review-precision gate --read-only
  --diff-base e57e88ce` tiene il rilievo (`[CRITICAL] (confidence: 10/10, blocking: yes)`). Nella scala di gstack una
  prova che non può fallire è CRITICAL; nella scala del compito lo metto ALTO, perché il verdetto e l'awk non cambiano.
- **Punti di approvazione:** Fix-First (passo 5): non correggo, scrivo solo il rapporto (deciso da Claude, da rivedere).

## I rilievi del giro 5: sono chiusi?

| Rilievo | Stato | Prova |
| --- | --- | --- |
| 18b MEDIO 1 (`blmin` senza a0 non preso) e 18c aperto 1 | **chiuso** | Con la copia completa il mutante "a0 tolto dal minimo leggero" → `ERRATO: a0leggero non dà 'A2 tiene' (awk)`. Nella prova del repo il caso `a0leggero` c'è e dà "A2 tiene" con awk e `verdetto.py` (margini sotto) |
| 18b BASSO 2 (parità dei minimi con a0) | **chiuso** (con la scelta "scriverlo nel commento") | `prova_controllo.sh` r. 4-6 nomina proprio il caso "a0 ... è il minimo di tutti e due" e rimanda a `prova_verdetto.sh`, che lo prova al caso 14 `a0b` (r. 107-110: "con a0 il minimo di (b) è 1,0 come (a) e vince (a) per il massimo"); `mutanti_verdetto.py` M7 "oggi b senza a0" PRESO |
| 18b BASSO 3 e 18c BASSO 1 ("5 casi", "14 mutanti" non nel repo) | **"9 casi" chiuso; mutanti NON chiuso** | I casi sono 9 (uguale, leggero, solo80, solo96, solob, leggugu, minmax, sceltaleggero, a0leggero) e per tutti la prova guarda awk e `verdetto.py` (r. 28, 33-35, 88-92). I mutanti ora sono in un programma del repo, ma il programma non misura niente (ALTO 1) |
| 18c aperto 2 (programma dei mutanti dell'awk) | **non chiuso** | ALTO 1 |
| 18b BASSO 4 (375 MHz) | **chiuso** | Rifatti con 375 × (1e6/27810 − t_x/1000) / VCPL dall'ingresso vero: A2 (a) k 80 pesante 1,8512-2,1422, leggero 2,1082-2,4397; k 96 pesante 2,1167-2,3974, leggero 2,4106-2,7302; oggi (a) k 80 pesante 1,4976-1,5493, leggero 1,8012-1,8633; k 96 pesante 1,6009-1,8356, leggero 1,9254-2,2077. Tutti uguali a r. 178-180 con gli arrotondamenti |
| 18b BASSO 5 (s3 dentro il rumore) | **chiuso per il VCPL**; frase nuova sul margine: BASSO 1 sotto | Cali −8,30 % e −9,07 % (`confronto.txt`) ✓; "13-16 %": 5.763 / 4.980 = +15,7 %, 5.040 / 4.450 = +13,3 % ✓; "+0,20 a +0,28": +0,2352, +0,2752, +0,2020, +0,2395 ✓; sez. 4 r. 214 coerente |
| 18c BASSO 2 ("sui dati veri non ci sono [parità]") | **chiuso** | Ora "nei dati veri nessuno spareggio decide l'esito": minimi pesanti di oggi (a) e (b) diversi a tutti e due i k (0,99840 / 0,95566 e 1,06725 / 1,07203, da 18c) |

## Confermati

1. **`a0leggero` prova quello che dice il commento** (r. 71-78). Ingresso generato: oggi a0 / a1 / a2 VCPL 5.643 /
   6.490 / 4.326, s2 / s3 5.794 / 5.500, t_x pesante 10.000 ns ovunque, t_x leggero 10.000 ns in a0-a2 e 1.000 ns in
   s2 e s3. Margine = 250 × (35,95829 − t_x/1000) / VCPL; con t_x 1.000 il leggero vale il pesante × 34,958 / 25,958 =
   × 1,3467.
   - oggi (a) pesante 0,9999 / 1,1500 / 1,5001 (leggero uguale); oggi (b) = a0 + s2 + s3: pesante 1,1500 / 1,1201 /
     1,1799, leggero 1,1500 / 1,5084 / 1,5890. La regola sceglie (b) (1,1201 > 0,9999).
   - Leggero di (b) 1,1500-1,5890, senza a0 1,5084-1,5890: come il commento ("1,15-1,59; senza a0 1,51-1,59").
   - A2 (a) 1,3000-1,4001 (leggero = pesante): pesante "meglio" (1,3000 > 1,1799, distanza 0,12); leggero "uguale"
     (1,4001 ≥ 1,1500 e 1,3000 ≤ 1,5890) → passa a tutti e due i k → **A2 tiene** (mio programma, awk, `verdetto.py`:
     "passa, con la divisione (a)").
   - Senza a0 nel minimo leggero: 1,4001 < 1,5084 → "peggio" → **piano B** (distanza 0,108). Le distanze dai confini
     sono molto più grandi dello scarto fra 35,958 del generatore e 35,95829 dell'awk.
2. **Le frasi nuove del documento** (r. 35-38, 100-102, 178-180, 214): numeri giusti (tabella sopra).
3. **Il commento nuovo di `prova_controllo.sh`** (r. 3-6): "9 casi" giusto; il caso degli spareggi con a0 è davvero
   provato su `verdetto.py` (caso 14 `a0b`).
4. **I 3 mutanti che con la copia completa sfuggono cambiano l'esito solo a parità esatta**, che la prova dice di non
   coprire: `amin >= omax` e `amax <= omin` differiscono dal vero solo quando due margini sono uguali al bit (0
   differenze su 1.500 ingressi a caso); "a0 tolto dal minimo pesante" differisce solo quando a0 è il minimo pesante di
   oggi (a) e di oggi (b) insieme (17 differenze su 1.500, tutte così). Quindi da soli non sono rilievi; contano per
   la frase "presi tutti" (ALTO 1).

## Rilievi

**ALTO 1. `mutanti_controllo.sh` non può far sfuggire nessun mutante: "18 su 18" non misura niente.**
`lab/rtl-fpga/fase3a/a2/mutanti_controllo.sh` r. 4-5:

```
QUI=$(cd "$(dirname "$0")" && pwd); M=$(mktemp -d); mkdir -p $M/a2 $M/risultati
cp $QUI/prova_controllo.sh $QUI/verdetto.py $M/a2/; cp $QUI/../risultati/a2-ingresso-verdetto.txt ...
```

`verdetto.py` r. 44 legge `DATI = os.path.join(QUI, '..', '..', 'fase2', 'numeri', 'dati.txt')`. Nella copia
`QUI/../..` è la cartella sopra `mktemp` (`/tmp`), dove `fase2/numeri/dati.txt` non c'è. Quindi `verdetto.py` esce
sempre con `INGRESSO SBAGLIATO: non si legge .../fase2/numeri/dati.txt`, `prova_controllo.sh` nella copia dà sempre
`ERRATO: ... (verdetto.py)` e `PROVA CONTROLLO: FALLITA`, e ogni riga della lista risulta `PRESO`, qualunque cosa cambi.
Prove eseguite:
- copia di base, senza mutante, fatta come lo script: `PROVA CONTROLLO: FALLITA` (9 righe `ERRATO: ... (verdetto.py)`);
- lo script con due righe in più che non cambiano l'awk (`function cmp` → `function cmp`; `passa = 1` → `passa  = 1`):
  `PRESO  identita (nessun cambio)`, `PRESO  spazio in piu`, `mutanti presi: 20 su 20`;
- con la copia completa (`dati.txt` al suo posto; base `PROVA CONTROLLO: OK`): **15 presi su 18**; sfuggono
  `maggiore o uguale`, `minore o uguale`, `a0 tolto dal minimo pesante`.

Quindi la frase nuova di `RISULTATI-A2.md` r. 36-37 ("I 18 mutanti dell'awk in `a2/mutanti_controllo.sh` sono presi
tutti") e il file `risultati/a2-mutanti-controllo.txt` ("MISURATO", 18 `PRESO`) sono sbagliati: i presi veri sono 15,
e lo script direbbe "presi tutti" anche se la prova dell'awk non controllasse niente. Questo è il programma che doveva
chiudere 18b BASSO 3 e 18c aperto 2. Il verdetto non cambia (l'awk vero è giusto: `prova_controllo.sh` del repo dà OK, e
i 3 che sfuggono contano solo a parità esatta, "Confermati" 4). `mutanti_verdetto.py` non ha questo errore: copia
`dati.txt` (r. 10) e salva il motivo di ogni `PRESO`.
Correzione suggerita: copiare `fase2/numeri/dati.txt` al suo posto relativo (per esempio `$M/fase3a/a2` e
`$M/fase2/numeri/`), far girare prima la prova sulla copia senza mutante e fermarsi se non dà OK, salvare la riga
`ERRATO` che prende ogni mutante; poi scrivere i numeri veri (15 su 18, i 3 che sfuggono sono spareggi a parità esatta,
provati su `verdetto.py`) o togliere quei 3 dalla lista con il motivo.

**BASSO 1. "Il guadagno di margine sì" su s3 regge solo se si conta il rumore d'ordine di A2 e non quello di oggi.**
`RISULTATI-A2.md` r. 100-102: il calo del VCPL su s3 è "dentro il rumore d'ordine di A2" (13-16 %), "quindi lì il calo
del VCPL da solo non è sicuro; il guadagno di margine sì". Ma anche la compilazione di oggi su s3 ha un ordine solo, e il
rumore d'ordine di oggi è misurato nella stessa tabella (oggi (a) VCPL 6.084-6.294 a k 80, +3,4 %; 5.135-5.888 a k 96,
+14,7 %). Conto (`/tmp/a2-ris6c/s3.py`, margini da `confronto.txt`), A2 al suo ordine peggiore contro oggi al suo ordine
migliore:
- k 80 pesante: 1,1909 / 1,1572 = 1,029 contro 0,9557 × 1,0345 = 0,989 → regge;
- k 80 leggero: 1,3570 / 1,1572 = 1,173 contro 1,1550 × 1,0345 = 1,195 → **dentro**;
- k 96 pesante: 1,3472 / 1,1326 = 1,190 contro 1,0720 × 1,1466 = 1,229 → **dentro**;
- k 96 leggero: 1,5351 / 1,1326 = 1,355 contro 1,2957 × 1,1466 = 1,486 → **dentro**.
Con il solo rumore di A2 (il modo del documento) reggono tutti e 4 (rapporti A2/oggi 1,246, 1,175, 1,257, 1,185 contro
1,157 e 1,133). Il documento non dice quale rumore conta, e per il VCPL usa quello di A2 da solo. Non entra nel verdetto
(lo dice la frase stessa). Correzione suggerita: scrivere "con il solo rumore d'ordine di A2" oppure "su s3 né il calo
del VCPL né il guadagno di margine sono sicuri se si conta anche il rumore d'ordine di oggi (a k 96 +14,7 %)".

## Aperti (cosa li deciderebbe)

1. **Quanto vale davvero "funziona su tutte e 3 le divisioni" per s3:** lo deciderebbero 2 ordini in più per A2 e per
   oggi su s3 (a k 80 e k 96), gratis su questa macchina; il documento lo propone già in forma simile per il VCPL.

## Edge-case audit (inline)

EDGE-CASE AUDIT (inline):
- `mutanti_controllo.sh`: nessuna prova di base sulla copia senza mutante → ALTO 1. Severity: High. Blocks: yes.
- `mutanti_controllo.sh` r. 7: `IFS=$'\t' read -r nome da a`: il tab è uno spazio per `read`, quindi tab di fila si
  uniscono; con `da` sempre non vuoto (vero per tutte e 18 le righe) va bene, e il tab finale dei mutanti "togli" dà
  `a` vuoto come voluto (file mutati tutti diversi, controllato). Severity: Low. Blocks: no.
- `s.replace(da, a, 1)` cambia solo la prima occorrenza: ogni `da` c'è una volta sola (occ=1 per tutti). Severity: Low.
  Blocks: no.
- Se `mktemp -d` fallisse, `M` vuota darebbe `mkdir -p /a2 /risultati` e copie in `/a2/`: non succede su questa
  macchina, solo ipotesi. Severity: Low. Blocks: no.
- `prova_controllo.sh` caso `a0leggero`: le tuple `lo_o` hanno 5 valori, nessuna riga persa; distanze dai confini ≥ 0,10.
  Severity: Low. Blocks: no.

## Note (non sono errori)

- **[ADVISORY] `mutanti_controllo.sh`:** a differenza di `mutanti_verdetto.py` non salva quale controllo prende ogni
  mutante; con quella riga ALTO 1 si sarebbe visto subito (tutti presi da `(verdetto.py)`).
- **[ADVISORY] `prova_controllo.sh` r. 36-40:** il commento numera ancora solo "(3)-(5)" e cita `sintetici()`, che non
  esiste (già in 18c, non toccato da questo diff).
- `/tmp/fase2/` esiste vuota dal 21/12 (non l'ho creata io): se qualcuno ci mettesse `numeri/dati.txt`,
  `mutanti_controllo.sh` comincerebbe a misurare per caso; altra ragione per la prova di base.

## Pre-Landing Review: 2 issues (1 critical, 1 informational)

- [CRITICAL] (10/10) lab/rtl-fpga/fase3a/a2/mutanti_controllo.sh:5 - la copia non ha `fase2/numeri/dati.txt`:
  `verdetto.py` fallisce sempre, ogni mutante (anche uno che non cambia niente) risulta PRESO; con la copia giusta 15 su
  18. Nella scala del compito: ALTO.
- [INFORMATIONAL] (7/10) docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md:102 - "il guadagno di margine sì" su s3 conta solo il
  rumore d'ordine di A2; con anche quello di oggi 3 casi su 4 sono dentro il rumore. Nella scala del compito: BASSO.

Gate edits: none: nel mio campo `gstack-gate-diff` non elenca hunk; a mano letti 2 file di prova
(`prova_controllo.sh`: aggiunge `a0leggero`, nessun controllo tolto; `mutanti_controllo.sh`: nuovo, ALTO 1).

## Esito

**NON PULITO.** Rilievi: CRITICO 0, ALTO 1, MEDIO 0, BASSO 1.

- ALTO 1: `mutanti_controllo.sh` non copia `fase2/numeri/dati.txt`, quindi la prova sulla copia fallisce sempre e
  "18 su 18" non misura niente (anche un mutante identico è PRESO); con la copia giusta sono 15 su 18. Sbagliati
  `RISULTATI-A2.md` r. 36-37 e `risultati/a2-mutanti-controllo.txt`.
- BASSO 1: `RISULTATI-A2.md` r. 102 "il guadagno di margine sì" su s3 regge solo con il rumore d'ordine di A2; con anche
  quello di oggi (+14,7 % a k 96) è dentro il rumore in 3 casi su 4.
- Chiusi: 18b MEDIO 1, 18b BASSO 2, 18b BASSO 4, 18b BASSO 5 (parte VCPL), 18c BASSO 1, 18c BASSO 2, 18c aperto 1;
  non chiusi 18b BASSO 3 (parte mutanti) e 18c aperto 2, per ALTO 1.
- Il verdetto "A2 tiene" non cambia. Il revisore esterno della skill non c'è (Codex non installato, nessun runner): va
  lanciato da chi mi ha lanciato.
