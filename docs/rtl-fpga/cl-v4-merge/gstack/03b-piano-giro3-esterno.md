# Piano, giro 3: revisore esterno (24/12/2026)

Ho ricevuto solo file e domanda. Prove in una copia del commit cbeade43.

**Risposta:** sì. Il piano copre l'incarico e le prove previste vedono gli errori che possono far pagare una sintesi sbagliata. Manca una prova sul conto della taglia nei rapporti.

## 1. MEDIO. Nessuna prova si accorge se il rapporto copia la taglia invece di contarla
L'incarico (prova 3) vuole il numero di core "contato nel circuito, non copiato dal comando". Il piano lo promette (paragrafo "Taglia", riga dei rapporti). Però i guasti apposta della taglia riguardano solo il top, e li guarda `prova_design.py`, che non usa `rapporti.tcl`. Quelli di `prova_rapporti.py` riguardano solo i pezzi: scambio, memoria del programma, shell.

**Prova.** In `rapporti.tcl` ho aggiunto una riga che scrive sempre `FNX|taglia|core=64|chiesti=64|uguali`. `prova_rapporti.py`, che lavora su un circuito di 2 × 2 core, finisce con `rc=0`. È la prova di oggi: a quella nuova il piano non chiede questo caso.

**Correzione:** in `prova_rapporti.py`, circuito finto di 2 × 2 e quattro casi: taglia giusta; un core in meno; la memoria in un core diverso; una URAM in meno. Negli ultimi tre il rapporto deve dare errore. Guasto apposta: il numero copiato dal comando. Anche il Vivado finto di `test_macchina.sh` va adattato: oggi `get_cells` dà un core solo (`g_core[0]`).

## 2. BASSO. Un cambio ai valori di serie può non essere provato
Il piano mette i valori di serie solo in `fnx4_sizes.vh`. La prova `large` controlla proprio quelli, ma `cl_cores.py` riusa la libreria già costruita se la sua chiave non cambia, e i file `.vh` non sono nella chiave.

**Prova.** Ho aggiunto una riga a `fnx_cl_f2_defines.vh`, incluso dal top nello stesso modo: prima e dopo la chiave è `cl-a4dcca89a9d6a7be-defaults`. La cartella predefinita, `/tmp/cl-v4-exchange`, resta fra un lancio e l'altro. Su GitHub Actions si parte da zero.

**Correzione:** mettere `fnx4_sizes.vh` nella chiave (elenco `others`) e fra i file di `fault_in_real_file.py`, con la prova `large`.

## 3. BASSO. `lancia.sh` accetterebbe una taglia che l'host non può leggere
Il piano ferma solo oltre 2.048 core. Ma il registro 18 tiene i core in x e in y in 8 bit ciascuno (`fnx4_macchina.sv:297`).

**Prova.** La stessa espressione in Verilator, con 256 × 8 = 2.048 core: si legge `NX 0 NY 8`. `carica4.py` (`controlla_misure`) vuole NX uguale, quindi rifiuterebbe ogni programma, dopo aver pagato.

**Correzione:** core in x e in y da 1 a 255 ciascuno; provare che 256 × 8 si ferma.

## Controllato, senza rilievi
- **"Altro" solo sotto `WRAPPER/CL/`:** lì c'è anche `SH_DDR` di AWS, cifrato. Nella sintesi del 24/12 i registri fuori dalla macchina sono 2.142 (55.905 meno 53.763, RIPORTATI). Yosys ne conta 2.162 nel ponte, più 2 nel top: per `SH_DDR` non avanza niente.
- Nessun programma fuori dalle due cartelle legge `cl-v4-exchange/rtl/` o importa le prove che si fermano.
- I due rilievi alti dei giri 1 e 2 sono chiusi nel testo del piano.

**Conteggi: critici 0 / alti 0 / medi 1 / bassi 2. Pulito.**
