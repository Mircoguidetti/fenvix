# Revisore esterno, giro 2: correzioni della misura con N agenti e della ricognizione U5 (21/12/2026)

Revisore indipendente (un'altra istanza di Claude). Ha ricevuto solo i file e la domanda. Ha guardato:
`git diff dd3df4ed 55169eab -- lab/rtl-fpga/g0-u0/agenti lab/rtl-fpga/g0-u0/u5`, i rilievi del giro 1
(`17-review-agenti-giro1.md`, `18-revisore-esterno-agenti-giro1.md`) e gli eseguibili già costruiti in
`/home/claude/agw/cg/n8` (con `+FERMA`) e `/home/claude/agw/lav/n8` (quelli delle 156 corse), che ha solo letto e lanciato.

## Esito: NON PULITO

**0 CRITICO, 1 ALTO, 0 MEDIO, 3 BASSO.**

Tutti i numeri nuovi tornano con i file. I rilievi MEDI e BASSI del giro 1 sono corretti. Il problema è uno solo, ma è
quello centrale: la prova con cachegrind è stata fatta su una finestra e su una costruzione in cui il costo in più di
UVM 2020 non c'è. Quindi la prova non può dire da dove viene quel costo, e non sostiene la frase della risposta in breve.

## ALTO 1. La prova con cachegrind non contiene il fenomeno che deve spiegare

**Dove:** `agenti/RISULTATI.md`, risposta in breve, punto "Condizione" ("La prova con cachegrind … dice che dietro il
guscio il banco fa le stesse istruzioni e il tempo in più viene dalla cache divisa con il modello C++ del motore"), e la
sezione "Il modo 2 più caro" ("**il numero che conta per lr10 è il modo 1** e la tabella in cima resta quella").
Anche `Revisioni`, dove l'ALTO del giro 1 è dato come corretto.

**Cosa conta.** Il caso meno favorevole 0,94-1,01× viene da UVM 2020 con 8 agenti dietro il guscio: B2 = 117,26 µs
contro B1 = 46,26 µs (mediane del CSV). Con UVM 2017 B2 è 49,57 µs e il caso meno favorevole è 1,58-1,76×. Quindi la
prova deve dire da dove vengono i circa 68 µs per ciclo che UVM 2020 ha in più di UVM 2017 dietro il guscio.

**Prova 1: nella finestra profilata quel costo in più non c'è.** Ho lanciato senza valgrind gli stessi eseguibili
profilati (`/home/claude/agw/cg/n8/obj-*/Vtb`, stessi `+FIRMWARE`, `+FNXM`, `+FERMA` di `profilo.sh`), una corsa alla
volta, macchina ferma (`uptime`: carico 0,13). Tempo di orologio in secondi:

| | gus-base | gus-uvm17 | gus-uvm20 |
| --- | --- | --- | --- |
| `+FERMA=20000`, 5 corse | 9,235 9,367 9,245 9,381 9,473 (media 9,340) | 10,706 10,704 10,223 10,556 10,895 (10,617) | 10,255 10,644 10,560 10,404 11,480 (10,669) |
| `+FERMA=100000`, 3 corse | 46,928 48,457 46,721 (47,369) | 52,212 55,736 54,406 (54,118) | 54,837 57,006 52,705 (54,849) |

Costo del banco dietro il guscio per ciclo (variante UVM meno base, medie): nei primi 20.000 cicli **63,8 µs con
UVM 2017 e 66,5 µs con UVM 2020**; nei primi 100.000 cicli 67,5 e 74,8 µs. La differenza fra le due versioni è
2,7 µs (finestra 0-20.000) e 7,3 µs (0-100.000), contro 67,7 µs del CSV (117,26 − 49,57). Con le 5 corse lo scarto
tipo della differenza è circa 12 µs: 68 µs sono fuori di più di 4 volte. Quindi nei cicli 10.000-20.000, dove
cachegrind ha contato istruzioni e miss, UVM 2020 costa come UVM 2017. Il dato "UVM 2020 ha meno miss in più ma costa
più tempo in più" confronta i miss di una finestra in cui il tempo in più di UVM 2020 non c'è con il tempo di tutta la
corsa.

**Prova 2: nemmeno sulla corsa intera la costruzione profilata mostra il costo in più.** Corse intere oggi, N = 8,
621.533 cicli, una dopo l'altra:

| Costruzione | gus-base | gus-uvm17 | gus-uvm20 |
| --- | --- | --- | --- |
| `cg` (quella profilata, con `+FERMA`) | 286,856 | 344,918 | 323,857 e 321,152 |
| `lav` (quella delle 156 corse) | 339,900 | 369,292 | 368,922 |
| CSV del 21/12 (`lav`, 3 corse) | 309,854-312,485 | 341,004-389,093 | 376,765-421,674 |

Oggi UVM 2020 non costa più di UVM 2017, con tutte e due le costruzioni (`cg`: 322,5 contro 344,9 s; `lav`: 368,9
contro 369,3 s). Con la costruzione profilata B2 di UVM 2020 è (322,5 − 286,9) / 621.533 = 57 µs, non 117. Con questo B2
la formula della relazione (`T_VER` = 10⁶/9270 = 107,87 µs, `T_NOI` = 10⁶/27800 = 35,97 µs, `analisi_agenti.awk` r. 42) darebbe
(107,87 + 46,26) / (36,0 + 57) = 1,66× con RT 0, non 1,01×. Sono corse singole e la macchina oggi cambia molto
(gus-base 287 s con una costruzione, 340 s con l'altra, 310-312 s nel CSV): non dicono che il valore giusto è 1,66×.
Dicono che il costo in più di UVM 2020 dietro il guscio **non si è ripetuto** oggi, né nella costruzione profilata né in
quella originale.

**Cosa ne segue.**
- Su quello che è nella finestra la prova è fatta bene, e quella parte regge. Dietro il guscio il banco fa le stesse
  istruzioni (−1,94%) e ha circa 4.200-4.800 miss L2 in più per ciclo, e nella finestra il modo 2 costa circa 25 µs più
  del modo 1 con tutte e due le versioni. Per confronto il modo 1 nella finestra 0-20.000 l'ho misurato così:
  rtl-uvm17 0,862 s, rtl-uvm20 0,893 s, rtl-base 0,091 s, quindi B1 = 38,6 e 40,1 µs.
- Non regge la frase che collega la prova al caso 0,94-1,01×. La prova non ha guardato quel costo, perché lì non
  c'era. Il "tempo in più dalla cache" poi è una deduzione: cachegrind conta i miss, non misura il tempo.
- Non regge nemmeno "Non è rumore: le 3 corse di gus-uvm20 con 8 copie sono tutte sopra", riportata nella sezione nuova.
  Oggi, con gli stessi eseguibili, il costo in più non si ripete.

**Come si sistema.** Nella risposta in breve si scrive che il costo in più di UVM 2020 dietro il guscio (B2 117 µs) non
si è ripetuto nella costruzione profilata, e che la prova con cachegrind spiega solo la parte comune alle due versioni
(circa 25 µs nella finestra). Il caso 0,94-1,01× resta aperto: né provato né escluso. Per chiuderlo servono più corse
intere di gus-base, gus-uvm17 e gus-uvm20 con 8 copie, alternate, con le due costruzioni (circa 6 min l'una). Se il
costo in più torna, si profila una finestra in cui c'è.

## BASSO 1. `rifai_agenti.sh`: "3-4 min per ogni ripetizione in più delle varianti senza guscio"

La somma dei secondi delle righe `rtl-*` di `risultati/misure_agenti.csv` per ripetizione fa da 132,5 a 162,5 s (per
le ripetizioni da 1 a 10: 135, 157, 152, 157, 141, 139, 132, 139, 144, 162). Sono **2,2-2,7 min**, non 3-4. Il totale
di "2,5 ore" va bene lo stesso.

## BASSO 2. `RISULTATI.md`, "Il fatto": con UVM 2020 e 1 agente il banco dietro il guscio costa meno

La frase "Dietro il guscio il banco costa di più che con il chip in Verilator" elenca poi "con UVM 2020 12,73 contro
14,41 con 1", cioè meno (`analisi_agenti_awk.txt`: uvm20 N=1 "modo 2 meno modo 1 −1,68 us"). Va scritto "da 2 agenti in
su" per UVM 2020.

## BASSO 3. `u5/RICOGNIZIONE.md`: per la MMU una "libreria finta al posto di `libdvmmu.a`" non basta

In `tenstorrent/tt-riscv-mmu-tb` al commit `b0847b7`, `sv/checkers/whisper_dv_mmu_dpi.cpp` r. 33 fa
`#include "DvMmu.hpp"`. Il file si compila con `-I$(DVMMU_DIR) -I$(DVMMU_DIR)/whisper` (`Makefile` r. 356-357), e
quegli header stanno nel repository privato. Il file usa una classe C++ (`new DvMmu(...)`, `mmu->translate`,
`mmu->getPageTableWalks`, `.ithPte`, `.ithPteAddr`, `.maxLevels`) e i tipi `WdRiscv::ExceptionCause` e
`WdRiscv::PrivilegeMode`. Inoltre `Makefile` r. 354 lancia `$(MAKE) -C $(DVMMU_DIR) … libdvmmu.a`. Quindi il
sostituto deve dare anche gli header (`DvMmu.hpp`, i tipi di Whisper) e un Makefile in `external/tt-whisper-mmu`, non
solo "le stesse funzioni" di una libreria. La frase ha già "NON VERIFICATO quante funzioni servono", quindi non cambia
la conclusione. Basta scriverlo.

## Confermati (con la prova)

| Cosa | Prova | Esito |
| --- | --- | --- |
| `profilo.py` e `profilo.awk` rifanno i file | `python3 -I profilo.py risultati/profilo-10000 10000 risultati/profilo-20000 20000` e `awk -v C1=10000 -v C2=20000 -f profilo.awk …`: `diff` vuoto con `profilo.txt` e `profilo_awk.txt` | vero |
| I log in `risultati/profilo-*` sono quelli dei profili | righe `refs/misses/rate` uguali (`cmp`) a `/home/claude/agw/cg/n8/profilo-*/` per le 12 varianti; ogni log ha "FERMA: chiuso a C cicli" | vero |
| Cache simulata come un core della macchina | `lscpu`: L1d 192 KiB su 4 core (48 KiB), L2 8 MiB su 4 core (2 MiB); `desc:` dei `.out`: I1 32768/8, D1 49152/12, LL 2097152/16. La L3 (260 MiB) non è simulata, e la relazione lo scrive | vero |
| `+FERMA` ferma a C cicli | `tb_uvm_8.sv`: `always #5 clk` (periodo 10), `#(10 * f)`; `genera.py` di oggi rifà `tb_uvm_8.sv` di `cg` identico (`diff` vuoto); senza il parametro il blocco finisce subito | vero |
| Tabella dei profili in `RISULTATI.md` | 330.268 / 323.857 / 4.780 e 346.584 / 339.866 / 4.231, −1,94% per tutte e due: uguali a `profilo.txt` | vero |
| Caso meno favorevole nelle analisi | `analisi_agenti.py` e `.awk` rifatti sul CSV: `diff` vuoto; 1,01 / 0,99 / 0,94 (mediane) e 0,91 / 0,90 / 0,86 (medie) come nella relazione | vero |
| `rifai_agenti.sh` rifà lo schema 3 + 10 | r. 40-41: seconda chiamata con `PRIMA=$((R + 1))` e `RR` (default 10) solo per le varianti `rtl`; `misura_agenti.sh` usa `seq "${PRIMA:-1}" "$R"` | vero |
| 31-34 min per ripetizione (1854, 2042, 1976 s) | come nel giro 1 | vero |
| Rumore fino al 52% | 21,783 / 14,292 = 1,524 (rtl-uvm20, N = 1) | vero |
| Covergroup, sequencer, Ibex_dv, fonte 2023 di `mem-tb` | frasi nuove uguali a quanto provato nel giro 1 (Changes 5.050, `DRVCONNECT`, README "Status") | vero |
| Antmicro senza chip, 3 su 4 | `u0/reg_dut.v` r. 1: "che di suo non ha un chip"; conti 0 banchi usabili e 3 su 4 coerenti | vero |
| MMU: il Makefile collega sempre Whisper | clone di `tt-riscv-mmu-tb` (`b0847b7`): `Makefile` r. 642-655 (`compile`, "EXPERIMENTAL…", `$(abspath $(WHISPER_OBJ)) $(abspath $(DVMMU_LIB))`); `.gitmodules`: "switch it back … when it is made public"; `sv/checkers/whisper_dv_mmu_dpi.cpp` esiste | vero |
| Le 156 corse usavano eseguibili senza `+FERMA` | `diff` di `lav/n8/tb_uvm_8.sv` e `cg/n8/tb_uvm_8.sv`: solo il blocco `FERMA`; firmware, `multi.fnxm` e `guscio_8.sv` uguali (`cmp`/`diff`) | vero, ed è scritto |

Nota, non rilievo: i log di `profilo-10000` hanno la riga `Command: ./n8/obj-…/Vtb +FIRMWARE=firmware.hex …`, con
percorsi relativi, mentre `profilo.sh` usa percorsi assoluti. Quindi quella lunghezza non è uscita da questo
`profilo.sh` così com'è. Le impostazioni della cache sono le stesse (righe `desc:`), quindi i numeri non cambiano.

## Riepilogo

| Giro | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- |
| 2 (questo) | 0 | 1 | 0 | 3 | NON PULITO |

## Cosa non ho verificato

- Perché oggi il costo in più di UVM 2020 dietro il guscio non si ripete. Può essere il rumore della macchina del 21/12
  o qualcosa della disposizione in memoria di una costruzione. Ho fatto corse intere singole (5-6 min l'una), non le 3
  o più che servono per dirlo.
- Istruzioni e miss in una finestra più avanti nella corsa (cachegrind su 300.000 cicli e più durerebbe ore).

Prove in `/tmp/rev20`, cancellata alla fine. Ho lanciato senza scriverci niente gli eseguibili di
`/home/claude/agw/cg` e `/home/claude/agw/lav`: i loro file di uscita li ho messi in `/tmp/rev20/run`. Ho clonato
`tt-riscv-mmu-tb` in `/tmp/rev20/gh`. Importando `genera.py` per il confronto ho rigenerato
`agenti/__pycache__/genera.cpython-313.pyc`. È un file ignorato da git (`.gitignore` r. 2) e l'ho tolto. Nel repo ho
scritto solo questo file, senza commit.
