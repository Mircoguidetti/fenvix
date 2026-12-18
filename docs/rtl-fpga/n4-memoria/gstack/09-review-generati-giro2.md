# Revisione giro 2: `lab/rtl-fpga/n4-memoria/generati/` (18/12/2026)

Revisore: istanza di Claude separata, con solo i file e la domanda (non ho letto gli altri file di
`docs/rtl-fpga/n4-memoria/gstack/`). Non ho fatto commit, push o modifiche al repo, tranne questo file.

Cosa ho rivisto: `git diff 5f1a398 fc34e48 -- lab/rtl-fpga/n4-memoria/generati/` (LEGGIMI.md corretto, `.gitignore` nuovo).

## Esito: PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 0 |

Nessun errore provato. Ogni frase cambiata è vera; i comandi funzionano; il `.gitignore` fa quello che dice.

## Cosa ho verificato, frase per frase (con la prova)

1. **"circa 8 minuti ... dalle 09:35:37, fine di `installa.sh`, alle 09:43:29, ultimo FIRRTL scritto"** (r. 4-6). VERO.
   - `n4-memoria/risultati/rigenera.txt` r. 3: `installa.sh 09:30:41-09:35:37 UTC, installa-rocket.sh fino alle 09:41:43, installa-gemmini.sh fino alle 09:42:28`.
   - Orari dei file (`ls --time-style=full-iso`): `/tmp/n4/c64/el/FnxRocketTop.fir` 09:43:29.18, `FnxRocketTop.anno.json` 09:43:29.46;
     Gemmini `gen-serie/p.fir` 09:42:15. Il jar di rocket-chip `out.jar` 09:41:16.
   - Conto: 09:43:29 − 09:35:37 = 7 min 52 s ≈ 8 minuti.
2. **"`installa.sh` (CIRCT, KaHyPar, Verilator) serve ancora per usarli"** (r. 6-7). VERO: `lab/rtl-fpga/installa.sh` installa CIRCT
   firtool-1.165.0 (r. 15-18), KaHyPar nel venv (r. 20-22), Verilator v5.054 (r. 44-49); `fase1/fnxir/converti.py` r. 38 cerca
   `inst/lib` dentro `FNX_STRUMENTI` (la `libz3.so.4` messa lì da `installa.sh` r. 24).
3. **"Si rifà tutto con i comandi dei passi 0-3 di `../esegui.sh` (lo script intero lancia anche i passi 4-7 e riscrive `../risultati/`)"**
   (r. 29-30). VERO: `esegui.sh` r. 32-33 (passo 4) scrive in `$QUI/risultati/c64-f8-k256` e `gemmini16-k80`; `salva_generati.sh`
   r. 11-13 legge solo `$T/c64/el/FnxRocketTop.fir` (passo 2) e `gen-serie/p.fir` (passo 0, `installa-gemmini.sh`).
4. **"`cc58e7341675cf68…`, lo stesso FNX-IR dei risultati della fase 2 sul 64 core dopo C0 (per esempio `fpga-lenta.txt` r. 1)"** (r. 39-40). VERO.
   - `fase2/risultati/fpga-lenta.txt` r. 1: `# /tmp/c0/64/rocket.fnx (sha cc58e7341675cf68), F 8, k 256 per FPGA`.
   - `fase2/risultati/fra-fpga.txt` r. 121: `/tmp/c0/64/rocket.fnx rifatto con fase1/fnxir/converti.py (ultimo commit 0aeaa85) ... sha cc58`.
   - Tutti gli altri risultati della fase 2 sul 64 core con `/tmp/c0/64` hanno lo stesso sha (grep: `t8-64core-*`, `sposta-64core-cpp.txt`,
     `registri-k80.txt`, `attese.txt`, `catene-mux.txt`, `limite-calendario.txt` r. 49, `a2-contatori-*`, `voce-c-prototipi.txt`).
   - **Rifatto da me** (MISURATO): decompresso `rocket64.fir.xz` e `rocket64.anno.json.xz` in una cartella mia in `/tmp`, poi
     `cd lab/rtl-fpga/fase1/fnxir && python3 -I converti.py firrtl rocket64.fir --annotazioni rocket64.anno.json --ignora-annotazioni-sconosciute -o rocket.fnx`:
     uscita 0, 2 min 20 s, `sha256 cc58e7341675cf68bb8eda42c31f875b14f018fceda70bd49d909c1e8d2b54de`, `FnxRocketTop: 1470854 operazioni,
     78173 registri, 945 memorie` (1470854 = numero dopo C0, come `rigenera.txt` r. 7). Cartella cancellata dopo.
5. **"Non è quello di prima di C0 (sha `0875822c8ec822c9…`, 1.517.711 operazioni), usato per esempio in `copia-fpga.txt` r. 9"** (r. 40-41). VERO.
   - `fase2/risultati/copia-fpga.txt` r. 9: `# Rocket a 64 core /tmp/misura_core/64/rocket.fnx (sha 0875822c8ec822c9), forma compatta`; r. 13-14: `ops originali 1517711`.
   - `fase2/risultati/fra-fpga.txt` r. 113-114: stesso file e sha, `operazioni 1517711`.
   - "prima di C0": `rigenera.txt` r. 7-8 (il file di fase 1 "di prima di C0 ne aveva 1517711"); `fra-fpga.txt` r. 121 (cc58 è il rifatto dopo).
6. **"Con `--mappa-istanze` esce `8c776d27000c6f7c…`"** (r. 41). VERO: `rigenera.txt` r. 8.
7. **Comandi di "Come si usano"** (r. 50-51). FUNZIONANO, eseguiti dalla radice del repo.
   - `/tmp/gen` esisteva già ed era **in uso da un altro processo** (`fuser`: `python3` su `/tmp/gen/conv.log`, `firtool` su
     `/tmp/gen/rocket64.anno.json`, file creati alle 13:25, non da me). Per non sovrascrivere file letti da un altro, ho eseguito le
     due righe del LEGGIMI cambiando solo il percorso (`sed 's#/tmp/gen#/tmp/gen-rev09#g'`) in una cartella che non esisteva.
     Non ho toccato né cancellato `/tmp/gen`.
   - Risultato: uscita 0, 1,6 s, `sha256sum -c` dà `OK` su tutti e 6 i file (rocket64.fir, .anno.json, .sv; gemmini16.fir, .anno.json, .sv).
     `rocket64.fir` = 743.300.152 byte (= 743 MB, come scritto a r. 47). Cartella `/tmp/gen-rev09` cancellata dopo.
8. **`.gitignore`: "tiene fuori da git i file non compressi"** (r. 54-55). VERO. Prova con `git check-ignore -v --no-index` su nomi
   di prova (senza creare file):
   - ignorati: `rocket64.fir`, `rocket64.sv`, `rocket64.anno.json`, `gemmini16.fir`, `gemmini16.sv`, `gemmini16.anno.json`
     (e anche `FnxRocketTop.fir`, `p.fir`, `p.anno.json`, `sub/x.fir`);
   - NON ignorati: i 6 `.xz`, `SHA256SUMS`, `LEGGIMI.md`, `versione-firtool.txt`, `.gitignore`;
   - `git ls-files -ci --exclude-standard -- lab/rtl-fpga/n4-memoria/`: vuoto (nessun file già nel repo viene nascosto);
   - `compila_e_misura.py` e `risultati/rigenera.txt` (fuori da `generati/`): non ignorati.
9. Segreti nel diff: ricerca di chiavi e token (`key|token|secret|passw|ghp_|sk-|AKIA|PRIVATE`): nessuno.

## Nota (non è un rilievo)

`/tmp/gen` è un percorso fisso: due sessioni sulla stessa macchina che seguono il LEGGIMI insieme scrivono negli stessi file
(l'ho visto durante questa revisione: un altro processo usava `/tmp/gen`). Il LEGGIMI dice "per esempio", quindi non è un errore;
se si vuole evitarlo, basta scrivere di usare una cartella propria (per esempio `mktemp -d`). Nessun danno provato.

## Skill gstack `review` (full review, `--all-specialists`): cosa è stato fatto

- Avvio: `gstack-skill-start` (SKILL_START_PROTO 1, ramo `claude/agenti`). La richiesta di telemetria non è stata posta:
  cambia la configurazione (deciso dal revisore: saltata, come chiesto). `cross_project_learnings` non impostato: la domanda
  non è stata posta (cambio di configurazione; deciso dal revisore). `gstack-learnings-search`: nessun risultato.
- Base: `5f1a398` (indicata dal chiamante), non `origin/<base>`; niente PR (passi PR, coda versioni, commenti dei bot: saltati, non esiste una PR).
- `gstack-review-precision select --all-specialists`: `REVIEW_MODE: multi-agent`, 10 specialisti selezionati
  (security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting). DIFF_LINES 238 contando anche i due file `docs/.../gstack/` del commit, che non ho rivisto per istruzione;
  sulla sola cartella `generati/` sono 28 righe.
- **Specialisti fatti in linea** (in questo ambiente non posso lanciare sotto-agenti): ho letto ogni lista e l'ho applicata al diff.
  - security: NO FINDINGS (nessun segreto, nessun comando con input esterno; il `.gitignore` non nasconde file già nel repo).
  - data-migration: NO FINDINGS (nessuno schema o dato migrato).
  - api-contract / documentazione: NO FINDINGS (l'esempio del LEGGIMI funziona, punto 7; le frasi tornano con gli script, punto 3).
  - design: NO FINDINGS (`SCOPE_FRONTEND=false`, nessun file di interfaccia).
  - performance: NO FINDINGS (solo documenti).
  - state-machines: NO FINDINGS (`SCOPE_STATE_MACHINE=false`).
  - testing: NO FINDINGS (nessun codice nuovo; i controlli dichiarati li ho rifatti, punti 4, 7, 8).
  - maintainability: NO FINDINGS (`salva_generati.sh` r. 6 "dopo esegui.sh passi 0-3" è coerente con il LEGGIMI r. 29-30).
  - simplification: NO FINDINGS.
  - cross-cutting: NO FINDINGS; solo la nota su `/tmp/gen` condiviso qui sopra.
- Gate scan (`gstack-gate-diff 5f1a398`): `listed=0 eligible=0`: nessuna modifica a test, CI o soglie. Gate edits: none (nessun file di test o CI nel diff).
- Banned terms: nessuna lista nel repo. Approval classes: nessun file `.gstack/approval-classes.json` sulla base.
- Edge-case audit (rubrica "defensive-security and chaos engineer"), fatto in linea: comando lanciato da un'altra cartella (il glob non
  trova file, `xz` dà errore e `cp` ferma la seconda riga: errore visibile, non silenzioso); `/tmp/gen` già esistente con file vecchi
  (vengono riscritti; `sha256sum -c` controlla i 6 file); un `.xz` rotto (lo prende `sha256sum -c`); file decompressi dentro `generati/`
  (ignorati, punto 8); due sessioni insieme (nota sopra). Nessun rilievo nuovo.
- Revisore esterno della skill (Codex): non installato (`command -v codex` vuoto); `gstack-outside-voice runners`: nessun runner
  disponibile (niente Codex, niente chiave API). Questo rapporto è già la revisione di un'istanza di Claude separata.
- `gstack-review-precision gate`: non serve (0 CRITICI).
- Pre-Landing Review: No issues found. Gate edits: none (il diff non tocca test, CI o soglie).

## Giri

Questo è il giro 2 della cartella `generati/`. Rilievi di questo giro: CRITICO 0, ALTO 0, MEDIO 0, BASSO 0. Esito: PULITO.
