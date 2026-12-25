# K1, giro 3: revisore esterno (commit 1a405848, contro 187ee8ad e 653ecef1)

**Esito: PULITO.** Critici 0, alti 0, medi 1, bassi 3.

L'alto del giro 2 è chiuso: con un numero di core diverso da 64, `regola.py` non usa più la tabella, comunque finisca la corsa. Resta un buco solo se la riga della taglia arriva con spazi cambiati.

## Rilievi

### 1. MEDIO: uno spazio in più nella riga `FNX|taglia|` riporta alla tabella dei 64 core
**Dove:** `lab/rtl-fpga/core-v4-shell/regola.py:248`.
Il controllo dell'impronta (`fingerprint`) lascia passare apposta spazi doppi, tabulazioni e caratteri non ASCII, "because a console or a copy can change them". La ricerca nuova invece vuole `(\d+) x (\d+) core` con spazi singoli. Se non trova la riga non si ferma: tratta la corsa come una da 64 core.

**Prova** (`/tmp/rev09b/t.py`): corsa da 18 × 18, `build|tempo_scaduto`, DCP fino a `post_opt`, `--corsa` con 1.
| Riga nel file | Risposta |
| --- | --- |
| `18 x 18 core` | NON SI DECIDE NIENTE CON LA TABELLA ... ne ha 324 |
| `18  x 18 core` (spazio doppio) | **NON RIESCE: strada B** |
| tabulazione dopo il primo 18 | **NON RIESCE: strada B** |
| un carattere invisibile (U+200B) dopo lo spazio | **NON RIESCE: strada B** |
| `18 core` con due spazi prima di `core` | **NON RIESCE: strada B** |

L'impronta torna in tutti i casi, quindi nessun avviso. La regola scritta in `check_runs` ("whatever is lost or broken in the file, the answer is the same or none at all") qui non vale, e la prova non lo vede perché rovina solo corse senza la riga della taglia.
**Perché non è alto:** serve un file rovinato proprio in quella riga; il file normale di `raccogli.sh` va bene. Se il circuito è stato piazzato c'è anche `taglia_costruita`.
**Correzione, provata in una copia:** in `from_run`, prima delle ricerche, pulire il testo come fa `fingerprint`: `text = re.sub('[^ -~\n]', '', re.sub('[ \t]+', ' ', text))`. Tutti e quattro i casi danno "ne ha 324", `--prova` passa e le 520.800 risposte qui sotto non cambiano. Aggiungere a `check_runs` una corsa da 324 core con spazio doppio e tabulazione.

### 2. BASSO: `test_macchina.sh` non prova il caso per cui è stata cambiata l'attesa
**Dove:** `lab/rtl-fpga/core-v4-shell/aws/test_macchina.sh:205-206` (da `aws/fai_aws.py:332-333`).
Il commento dice "even when Vivado stops before there is a circuit to count", ma nessun caso si ferma lì: `tempi` e `fino_phys_opt` scrivono tutti e due `post_place`, quindi `taglia_costruita` c'è sempre.
**Prova:** in una copia ho rimesso il `regola.py` di 187ee8ad, quello con l'errore. `test_macchina.sh`, tutti i casi a 4 × 2: **TEST MACCHINA: OK**. L'errore lo vede solo `regola.py --prova`, con righe scritte a mano.
**Correzione:** un caso in cui il Vivado finto scrive `ERROR: [Place 30-487]` e si ferma dopo `post_opt`.

### 3. BASSO: `LEGGIMI.md` dice ancora che i core si leggono solo da `FNX|taglia_costruita`
**Dove:** `lab/rtl-fpga/core-v4-shell/LEGGIMI.md:63`: "(lo dice la riga `FNX|taglia_costruita`)".
**Prova:** corsa con la sola riga `FNX|taglia|18 x 18 core|`: `regola.py` risponde "ne ha 324". La skill del giro 2 (rilievo 1) chiedeva di correggere questa riga; il file non è nel diff, mentre `RISULTATI.md` §3 scrive "corretti tutti".
**Correzione:** "(lo dicono le righe `FNX|taglia` e `FNX|taglia_costruita`)".

### 4. BASSO: con 64 core e la maschera sbagliata nel circuito, la regola decide lo stesso
**Dove:** `docs/rtl-fpga/cl-v4-merge/RISULTATI.md:61` ("se sono diversi da quelli chiesti è un errore, e la regola non decide"); la stessa frase è in `PIANO-sintesi-v4.md:171`. Codice: `regola.py:247-252`.
**Prova** (`/tmp/rev09b/t2.py`): chiesti 8 × 8 con memoria in 16 core, contati 64 core con memoria in 64, `errori=1`, tempo massimo a `post_place`. Risposta con 1: "NON RIESCE: strada B". La frase è vera quando il circuito è instradato, non quando la build si ferma prima.
**Perché è basso:** `prova_design.py --taglia`, il passo 0 prima di pagare, vede proprio questo errore.
**Correzione:** in `from_run`, se in `taglia_costruita` i numeri chiesti e contati sono diversi, non decidere; oppure restringere la frase.

## Che cosa ho provato, senza problemi
- **`regola.py --corsa`, 520.800 risposte:** 4 modi di finire la build, 6 insiemi di DCP, 5 stati dei fili, 7 errori, 5 righe finali, 3 valori di `rifatte`, 11 taglie (8×8, 4×16, 16×4, 1×64, 18×18, 14×25, 4×2, 6×4, 1×1, 63, 65) e core contati uguali, diversi, zero o non scritti.
  - Con un numero diverso da 64, chiesto o contato: mai V4, SOTTO, INCERTO, "strada B" o "si rifà la sintesi".
  - Con 64 e con le righe nel formato del 24/12: risposta identica a quella del `regola.py` di 653ecef1, parola per parola.
  - I file che non si possono leggere restano "NON SI DECIDE NIENTE", e SENZA NUMERI non cambia.
- **`regola.py --prova`, `fai_aws.py --controlla`, `make_rtl.py --check`, `prova_rapporti.py`** (16 errori su 16): passano.
- **`test_macchina.sh`:** tutti i casi a 4 × 2; a 8 × 8 `passa tempi fino_phys_opt rotta violata file`; a 18 × 18 `passa tempi fino_phys_opt rotta`. Tutti OK.
- **`prova_design.py`:** con la maschera dimenticata si ferma e la sua cartella in `/tmp` non resta.
- **Limite della coda in `space.py`:** rifatto il core da solo con Yosys: 1,81 / 2,41 / 3,01, rapporto 1,00, quindi gli arrotondamenti non pesano. La moltiplicazione dopo la coda dà 2,08 / 1,85 / 1,71 volte: vista. Un sommatore da 4 bit dopo la coda dà 1,18 / 1,17 / 1,17: visto.
- **Numeri di `RISULTATI.md` §2 contro `space.txt`:** tabella dei percorsi, 1,06 / 1,07 / 1,02, tre gemelli su quattro, 6-8 %, 248 LUT in più: giusti.
- **Righe nuove della tabella, contro i registri di GitHub** (corsa 51701565621): `model` 1.021 + 1.021 programmi, 0 sbagliati; `pair-e2` 6.584.398 + 7.219.882 = 13,8 milioni di cicli, 0 differenze; `guasti4.py` 179 su 179. Giuste.

## Da sapere, non è un rilievo
In quella corsa GitHub `space.py` è finito in errore: Yosys si è fermato su una CL 2 × 2. È la versione del commit di K1, prima di questi cambi, e non un limite superato. La causa non si legge nel registro.

## Che cosa non ho provato
- `space.py`, `space_large.py`, `stima_yosys.py`, `run_faults.py` interi, come chiesto; quindi il nuovo limite della coda sulle CL 2 × 2 l'ho controllato solo con i numeri di `space.txt`.
- Il file vero delle righe del 24/12: nel repository non c'è. Ho usato righe nello stesso formato.
- Vivado vero: non si può gratis.

Copie e prove in `/tmp/rev09b`. In `/tmp/rk3` non ho cambiato niente. Nessuna spesa, nessuna macchina accesa.
