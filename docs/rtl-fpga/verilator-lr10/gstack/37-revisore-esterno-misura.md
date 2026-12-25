# 37 - Revisore esterno: `RISULTATI-MISURA.md` (25/12/2026)

**Voti: 0 critici, 1 alto, 1 medio, 4 bassi. Il numero 19,96 kHz e il 5,5× = 109,8 kHz sono giusti; è sbagliata la spiegazione del raddoppio.**

Metodo: conto mio dalle 114 righe (`/tmp/rev37/calc.py`), scritto prima di aprire `read_c8a.*`. Poi confronto con i file e con l'articolo, letto con uno strumento che riassume la pagina: le citazioni passano da lì. Nessuna compilazione e nessuna corsa a tempo.

## Rilievi

**1. ALTO - §2: "Più thread: è la parte più grande, ed è misurata".** Vale solo se si parte dalla corsa a 28 thread, che il §3 dello stesso documento chiama "sospetta" (va più piano di quella a 24). Con le altre due corse vicine l'ordine si rovescia:

| Punto di partenza (giro largo, corsa migliore) | Prima, contro 9,27 | Da lì a 64 thread (18,93) |
| --- | --- | --- |
| 24 thread, 14,4701 | × 1,56 | × 1,31 |
| 28 thread, 12,9336 (scelto dal documento) | × 1,40 | × 1,46 |
| 32 thread, 15,6976 | × **1,69** | × **1,21** |

L'articolo prende il migliore fra 2 e 32 thread. Con lo stesso metodo il nostro è quello a 32, e la parte più grande è tutto il resto (processore, versione, opzioni). Anche l'ipotesi "versione e opzioni bastano per il × 1,40" va rifatta: la versione dà 1,28-1,60, le opzioni con clang 18,8833 / 16,2489 = 1,16, insieme 1,49-1,86, contro 1,69 da spiegare. Non cambia nessun numero dei §1, 3, 4 e 5.
Testo da mettere, al posto della riga "Più thread":
> - **Più thread:** da 28 a 64 fanno × 1,46, ma la corsa a 28 è sospetta (§3). L'articolo prende il migliore fra 2 e 32 thread: da noi è quello a 32 (15,70), e allora i thread in più fanno × 1,21 e tutto il resto (processore, versione, opzioni) × 1,69. **Quale parte sia la più grande non è stabilito**: sono corse singole.

E al posto dell'IPOTESI sulla versione:
> **IPOTESI:** se su lr10 valesse lo stesso, versione (1,28-1,60) e opzioni (1,16 con clang) insieme farebbero 1,49-1,86: abbastanza per il × 1,40 a 28 thread, forse non per il × 1,69 a 32.

**2. MEDIO - §4: "229,9 MHz (la sintesi fatta)" in una tabella da 324 core.** La sintesi fatta è di 64 core: prima riga di `synthesis_speed.txt`, "clock 229.9 MHz, 64 cores"; `synthesis_numbers.csv`, "cores,64,cores in this trial". L'intestazione chiama ipotesi solo 210 e 250, quindi 229,9 sembra già ottenuto con 324 core.
Testo, nella tabella: `229,9 MHz (sintesi di prova con 64 core)`. Testo, nell'intestazione:
> 210 e 250 MHz sono ipotesi di clock; 229,9 MHz viene da una sintesi di prova con 64 core, non con 324.

**3. BASSO - §1: "Il migliore senza profili ... 19,73".** È lo stesso eseguibile del numero, che è già senza profili: `NO_PROFILES|guide-gcc 64 auto 19.7293` e `NUMBER|19.9225 kHz|guide-gcc|64|auto`. La riga fa pensare a 0,2 kHz dovuti ai profili. In più la guida consiglia clang (`PIANO.md` §2), che fa 18,88.
Testo: `Lo stesso programma, senza profili, nelle 3 corse di scelta (la riga NO_PROFILES del kit) | 19,73`

**4. BASSO - §1: clang "è il 4,5% più lento di g++".** 18,8833 / 19,7293 = 0,957: clang è il 4,3% più lento; è g++ a essere il 4,5% più veloce.
Testo: `che senza profili è il 4,3% più lento di g++`

**5. BASSO - intestazione: "tab. 2 e 3, §4".** Nell'articolo il §4 è "Analysis of BSP RTL Simulation". Versione ("We use Verilator v5.006"), thread ("from 2 to 32 threads") e g++ 10.5.0 stanno nel §6 "Evaluation". Lo stesso errore è in `PIANO.md`.
Testo: `tab. 2 e 3, §6`

**6. BASSO - `results/verilator-5006-5054.txt` dice di venire da `version_test.sh`.** Quello script stampa le impronte in fondo a ogni riga (`print k, "kHz", c, "cycles", p`); nel file non ci sono. Le otto velocità sono quelle di `/tmp/v5006/r3-2.log`, scritto da `/tmp/v5006/run.sh`, che taglia le righe a 200 caratteri: l'impronta delle scritture c'è quasi tutta (13 cifre su 16) ed è giusta, quella dei 64 KiB non si vede. Velocità e rapporti sono giusti.
Testo, prima riga: `# Runs of 25/12/2026 with a first version of version_test.sh (same options, same commands). The saved log shows the last cycle and the first 13 digits of the fingerprint of the writes, all as expected.` Nella seconda riga si toglie "with the expected fingerprints".

## Controllato e giusto
- **Validità:** 58 corse, tutte "ok"; velocità × secondi dà il ciclo atteso a meno di 5 cicli. Numero 19,9225, riferimento 19,9605; 13 corse uguali entro il 3,7%; `UNSTEADY` spiegato bene; 97 core: -2,2%, "non deciso" secondo la regola.
- **Articolo:** 9,27 con 28 thread, 6,27 con 32; Xeon 6348 28 core e 42 MB; EPYC 9554 256 MB. Il programma non è nominato nel testo letto. La memoria di serie è 128 KiB (`.SIZE(16384)`).
- **28-32 core:** 16,25 / 15,70 / 12,93 e i loro 5,5×; limiti dichiarati bene.
- **Motore:** tutte le celle a 210, 229,9 e 250 MHz, gli invii alla fine, 2.277 cicli, 408 e 322 MHz, 59,9 kHz per l'obiettivo 1.
- **Spesa:** 3,89 € l'ora, 3,63 e 5,67 €. L'ora della raccolta e la macchina "già spenta" non sono nelle righe salvate: non le ho potute controllare.
- **Programmi:** `read_c8a.py` e `.awk` ridanno le 71 righe salvate. Il documento non propone di cambiare il 5,5×.

**NON PULITO** (1 alto).
