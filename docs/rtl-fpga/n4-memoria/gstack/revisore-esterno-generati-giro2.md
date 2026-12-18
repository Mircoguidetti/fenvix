# Revisore esterno, giro 2: `lab/rtl-fpga/n4-memoria/generati/` (commit fc34e48)

Data: 18/12/2026. Revisore: istanza di Claude indipendente (ha ricevuto solo i file e la domanda).
Cosa ho guardato: `git diff 5f1a398 fc34e48 -- lab/rtl-fpga/n4-memoria/generati/` (LEGGIMI.md cambiato, .gitignore nuovo),
`lab/rtl-fpga/n4-memoria/risultati/rigenera.txt`, `esegui.sh`, `salva_generati.sh`, `installa.sh`,
`lab/rtl-fpga/fase2/risultati/`, gli orari dei file su questa macchina. Non ho letto `docs/rtl-fpga/n4-memoria/gstack/`.

## Esito: PULITO

| Voto | Rilievi provati |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 0 |

## Controlli (tutti eseguiti, con il risultato)

### 1. Orari e "circa 8 minuti"
- `rigenera.txt` r. 3: `installa.sh 09:30:41-09:35:37 UTC, installa-rocket.sh fino alle 09:41:43, installa-gemmini.sh fino alle 09:42:28`.
  Il LEGGIMI dice "dalle 09:35:37, fine di `installa.sh`": torna.
- Orario del FIRRTL del 64 core (`ls --time-style=full-iso /tmp/n4/c64/el/`): `FnxRocketTop.fir` 09:43:29.18,
  `FnxRocketTop.anno.json` 09:43:29.46. Il FIRRTL di Gemmini (`/home/claude/strumenti/src-gemmini/gen-serie/p.fir`) è delle
  09:42:15. Quindi "09:43:29, ultimo FIRRTL scritto" è vero.
- 09:43:29 − 09:35:37 = 7 min 52 s: "circa 8 minuti" è giusto.
- La finestra copre proprio `installa-rocket.sh`, `gemmini/installa-gemmini.sh` e l'elaborazione Scala del 64 core
  (passo 2 di `esegui.sh`), cioè quello che il LEGGIMI dice che si risparmia.
- "`installa.sh` (CIRCT, KaHyPar, Verilator) serve ancora": vero, `installa.sh` r. 15-18 (CIRCT firtool-1.165.0),
  r. 22 (kahypar==1.3.7), r. 44-47 (Verilator v5.054); `ambiente.sh` lo scrive `installa.sh` (r. 56).
- Nota (non è un rilievo): l'ora 09:35:37 viene da `rigenera.txt`; la cartella `jdk17` (di `installa-rocket.sh`) ha
  lo stesso orario, quindi la fine di `installa.sh` potrebbe essere qualche secondo prima. Non cambia "circa 8 minuti".

### 2. Sha del FNX-IR del 64 core
- `grep` di tutti gli sha dei FNX-IR del 64 core in `lab/rtl-fpga/fase2/`: 18 righe con `cc58e7341675cf68`, 2 con
  `0875822c8ec822c9`, nessun altro sha.
- `fase2/risultati/fpga-lenta.txt` r. 1: `# /tmp/c0/64/rocket.fnx (sha cc58e7341675cf68)`: torna con il LEGGIMI.
- `fase2/risultati/fra-fpga.txt` r. 117-121: la corsa con `0875822c8ec822c9` (1517711 operazioni, r. 114) è segnata
  "SUPERATA: questo FNX-IR era di prima del convertitore C0"; la corsa nuova "sul FNX-IR di oggi (convertitore con C0)"
  usa `cc58e7341675cf68` (1470854 operazioni, r. 123). Quindi "dopo C0" = `cc58…` e "prima di C0" = `0875…` è vero.
- `fase2/risultati/copia-fpga.txt` r. 9: `/tmp/misura_core/64/rocket.fnx (sha 0875822c8ec822c9)`; r. 13-14:
  `ops originali 1517711`. Il "1.517.711 operazioni" e la "r. 9" del LEGGIMI tornano.
- Prova diretta: ho decompresso `rocket64.fir.xz` e `rocket64.anno.json.xz` in `/tmp/gen` e lanciato
  `python3 -I converti.py firrtl /tmp/gen/rocket64.fir --annotazioni /tmp/gen/rocket64.anno.json --ignora-annotazioni-sconosciute -o /tmp/gen/rocket.fnx`
  (da `lab/rtl-fpga/fase1/fnxir`): uscita 0, 2 min 20 s, sha256
  `cc58e7341675cf68bb8eda42c31f875b14f018fceda70bd49d909c1e8d2b54de`. Il FNX-IR rifatto dai file salvati è proprio
  quello dei risultati della fase 2 dopo C0.

### 3. Comandi di "Come si usano", dalla radice del repo
Eseguiti alla lettera da `/home/user/fenvix` (`/tmp/gen` non esisteva prima):
```
rocket64.fir: OK
rocket64.anno.json: OK
rocket64.sv: OK
gemmini16.fir: OK
gemmini16.anno.json: OK
gemmini16.sv: OK
```
Uscita 0, 6 OK, 1,6 s. Dimensioni: `rocket64.fir` 743300152 byte (= 743 MB del LEGGIMI), `rocket64.sv` 16588719,
`gemmini16.fir` 41538895, `gemmini16.sv` 16073275, anno.json 6391204 e 151132: tornano con la tabella.
In più `cmp` con gli originali (`/tmp/n4/c64/el/FnxRocketTop.fir`, `.../gen-serie/p.fir`): uguali.
`/tmp/gen` cancellata subito dopo (`ls /tmp/gen` → "No such file or directory").

### 4. `.gitignore`
`git check-ignore -v --no-index` con nomi di prova in `generati/`:
- ignorati: `rocket64.fir`, `rocket64.sv`, `rocket64.anno.json`, `gemmini16.fir`, `gemmini16.sv`, `gemmini16.anno.json`,
  `prova.fir` (regole `*.fir`, `*.sv`, `*.anno.json`);
- NON ignorati: `rocket64.fir.xz`, `rocket64.sv.xz`, `rocket64.anno.json.xz`, `gemmini16.fir.xz`, `SHA256SUMS`,
  `LEGGIMI.md`, `versione-firtool.txt`, `.gitignore`.
- Prova vera: `xz -dk generati/gemmini16.anno.json.xz` dentro la cartella, poi `git status --short --untracked-files=all`
  sulla cartella: nessuna riga (file ignorato). File tolto subito dopo.
- `git ls-files` della cartella: i 6 `.xz`, `SHA256SUMS`, `LEGGIMI.md`, `versione-firtool.txt`, `.gitignore`.

### 5. Altre frasi cambiate
- "lo script intero lancia anche i passi 4-7 e riscrive `../risultati/`": vero, `esegui.sh` passo 4 scrive con
  `-o $QUI/risultati/c64-f8-k256` e `-o $QUI/risultati/gemmini16-k80`; i passi sono numerati 0-7.
- `salva_generati.sh` copia da `$T/c64/el` e `$S/src-gemmini/gen-serie`, cioè dai passi 0 e 2: "passi 0-3 e poi
  `salva_generati.sh`" basta (il passo 1, O7, non serve ai file generati ma non fa danni).

## Conclusione
Le frasi cambiate in fc34e48 sono vere e le istruzioni funzionano. Nessun errore provato: PULITO.
