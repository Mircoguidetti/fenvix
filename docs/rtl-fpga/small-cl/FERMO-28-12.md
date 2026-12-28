# Circuito piccolo: fermo dal 28/12/2026, ore 19:51

Fermato con il sì di Mirco finché non è deciso il prodotto. **Si riparte solo quando lo chiede Mirco.** Niente è stato cancellato e non si è speso niente.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i conti delle parti finite, dai log salvati; che le due corse su GitHub sono ferme; le prove brevi della tabella, dai loro log.
- **NON verificato:** 81 parti di guasti su 102 e 21 parti di bit su 24, mai finite. I tempi per riprendere sono STIMATI. Questo foglio non l'ha riletto un revisore: il lavoro è stato fermato prima.

## Che cosa è finito
| Cosa | Esito |
| --- | --- |
| Circuito nuovo del core unito, registrazioni rifatte | 28 programmi su 28 uguali al modello |
| Caricatore sul circuito intero | 74 su 74; 48 errori messi apposta, visti 48; spegnimento a metà: passa |
| Registrazioni con la FPGA a ogni posto | 148 su 148 |
| Nome nuovo del clock (`fnx_core_clk`), unito dal ramo dei 306 core | 36 gruppi di prove dei comandi su 36 |
| Costo della prova su una FPGA vera, cambio del 24/12 | 57,28 € previsti, 70,21 € al massimo (`RISULTATI-Q2.md`) |
| I tre bit in dubbio della corsa vecchia | bit 2 di `maschera` e di `cf[]`: li vedono le prove del core (`tests/core_sees.py`). Bit 86 di `passo[]`: lo vede il programma nuovo `lanes` |
| **Guasti, corsa 52306058229** | **21 parti su 102: 0-19 e 22.** Nessun `HOLE`, `UNDECLARED` o `STALE` |
| **Bit tenuti a 0, corsa 52317342905** | **3 parti su 24: 0, 2 e 3.** 2.691 bit provati, 833 non visti, tutti già nell'elenco dello scambio |

I log sono nella cartella comune del progetto, `small-cl/github-52306058229/` e `small-cl/github-52317342905/`. Ci sono anche pezzi di parti interrotte (guasti 20, 21 e 23; bit 1, 4, 5 e 6): non hanno la riga di fine e non contano.

## Che cosa manca
1. Le parti di guasti 20, 21 e 23-101; le parti di bit 1 e 4-23.
2. **Due difetti alti aperti in `tests/shaped.py`, funzione `same_as`,** trovati dall'ultimo revisore. È il controllo che rifiuta i log fatti su un altro circuito. Non vede: a) un programma di `NEW` (`lanes`) tolto o accorciato dopo i log; b) un cambio di `shaped.py` stesso. Con lui tre cose minori: non guarda `docs/rtl-fpga/isa-v4/isa-v4.csv`; `git diff` va fatto con `--no-renames`; `test_same_as.py` non prova questi casi. **I log di oggi non ne sono toccati** (controllato dal revisore), ma si correggono prima di usare `stuck --new`.
3. Con tutti i log: l'elenco dei bit non visti con i motivi, `not_shown.txt`, la revisione dei risultati.
4. L'ingresso in `claude/agenti`, dopo il core. Il lancio su AWS resta di Mirco.

## Come si riprende senza rifare le parti fatte
1. Correggere il punto 2 qui sopra e farlo rileggere.
2. Guardare se il circuito è cambiato: `git diff --stat 1d6b479b -- lab/rtl-fpga`. Se sono cambiati circuito, banco, modello o programmi, le parti fatte non valgono più e si rifà tutto.
3. In `lab/rtl-fpga/small-cl/tests/run_on_github.txt` lasciare i commenti e mettere una riga per volta, un commit per volta, poi push **senza** `[skip ci]`. Ogni commit è una corsa da 4 macchine:
   - `stuck 24: 1 4-23`: fra 7 e 14 ore (STIMATO). Usa le risposte lente già pronte (`given_a_one.json.xz`), che prima costavano 50-100 minuti a ogni parte;
   - `circuit_faults 102: 20 21 23-101`: circa 20 ore (STIMATO dalle 21 parti fatte in 5 ore e un quarto).
4. Salvare i log appena una parte finisce: `python3 tests/collect.py CORSA CARTELLA`.
5. Con le 24 parti di bit: `python3 tests/shaped.py stuck --new <log interi>`. Le parti `stuck` finiscono rosse anche se vanno bene: conta la riga `part i/24 done`.

Il resto (strumenti, comandi, limiti) è in `PASSAGGIO.md`; le revisioni in `gstack/06-review-prove-lunghe.md`.
