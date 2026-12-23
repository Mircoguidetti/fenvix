# Piano: cocotb-k0 in inglese, con quello che ne usa cocotb-k1 (23/12/2026)

Terzo pezzo della traduzione del codice, dopo `runtime-host` e `riscv-tests-pico` (stesso metodo: `docs/rtl-fpga/runtime-host/PIANO-traduzione.md`). Costo 0 €.
Etichette: MISURATO, STIMATO.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** fuori da `cocotb-k0/` questi file li usa solo `cocotb-k1/` (`k1.py` e `test_k1.py`, già in inglese): importa `banco.py`, lancia due test di
  `test_pico.py`, legge le loro chiavi e il messaggio di `NessunTrap` (`git grep cocotb-k0` e `git grep K0_`).
- **NON verificato:** i tempi. Non si rimisurano: la misura c'è già, il codice cronometrato fa le stesse operazioni (stesso albero, e ogni testo che fa da nome tradotto sempre
  allo stesso modo). Il ramo che misura si fa girare una volta, con una corsa per variante, solo per vedere che funziona: i suoi tempi si buttano.

## Cosa cambia e cosa no
| Prima | Dopo |
| --- | --- |
| `banco.py`, `analisi.py`, `analisi.awk`, `rifai.sh`, `risultati/` | `bench.py`, `analysis.py`, `analysis.awk`, `rerun.sh`, `results/` |
| `k0.py costruisci`, `prove`, `misura`; `rifai.sh CARTELLA senza-misura` | `k0.py build`, `test`, `measure`; `rerun.sh FOLDER no-measure` |
| test `banco`, `banco_discesa`, `traccia`, `sonda`, `sonda_tardi`, `registra`, `solo_clock`, `conta_clock`, `vuoto` | `bench`, `bench_falling`, `trace`, `probe`, `probe_late`, `record`, `clock_only`, `count_clock`, `empty` |
| valori `cicli`, `accessi`, `scritture`, `testo`, `fine`, `impronta`, `tutto`, `vecchi`, `nuovi`, `fronti`, `interno` | `cycles`, `accesses`, `writes`, `text`, `end`, `fingerprint`, `all_bits`, `old`, `new`, `edges`, `inside` |
| varianti `rtl-senza`, `rtl-banco`, `rtl-discesa`, `rtl-solo_clock`, `rtl-vuoto`, `puro`, `gus-*` | `rtl-plain`, `rtl-bench`, `rtl-falling`, `rtl-clock_only`, `rtl-empty`, `pure`, `shell-*` |
| gusci `gus`, `rotto`, `sottile`, `istr` | `shell`, `broken`, `subtle`, `instr` |
| `Banco`, `ATTESO`, `leggi_firmware`, `rispondi`, `esito()`, `errori()`, `finito`, `NessunTrap` | `Bench`, `EXPECTED`, `read_firmware`, `respond`, `outcome()`, `errors()`, `finished`, `NoTrap` |
| `K0_ESITO`, `K0_REGISTRATE` | `K0_OUTCOME`, `K0_RECORDED` |
| funzioni `giudica`, `scrivi_esito`, `avvia`, `leggi`, `corri`, `chiudi`, `dormi`, `passo`, `accesso`; costanti `MISURE`, `CORSE` | `judge`, `write_outcome`, `start`, `read`, `run`, `close`, `sleep`, `step`, `access`; `MEASURES`, `RUNS` |
| file `misure.csv`, `prove.txt`, `macchina.txt`, `analisi.txt`, `analisi_awk.txt`; funzioni `corsa`, `corsa_base`, `corsa_pura`, `ridai` | `measures.csv`, `tests.txt`, `machine.txt`, `analysis.txt`, `analysis_awk.txt`; `run`, `run_base`, `run_pure`, `replay` |

**Non cambia:** i valori attesi, i commit fissati, le formule, le ripetizioni; quello che viene da `g0-u0`, `g1-g2` e `fase1` (messaggi del guscio, macro `GUSCIO_ROTTO`, cartelle, `prepara_pico.py`).
I risultati di K1 già salvati restano com'erano, con le chiavi vecchie: sono la prova dei commit di allora. I rapporti in `gstack/` e `PIANO.md` restano com'erano: la tabella
qui sopra li tiene leggibili.

**Le due serie di misure** (`misure-serie1.csv`, `-serie2.csv`): cambiano solo l'intestazione e i nomi delle varianti, se no `analysis.py` non le leggerebbe più. I numeri restano gli stessi, riga per riga, e
le analisi si rigenerano da lì.

## Come si controlla
1. K0 rifatto da zero con `rerun.sh ... no-measure`: P1-P10 tutte passate, con le stesse righe di `risultati/prove.txt` tradotte, tranne i secondi di P10.
   Il risultato si salva in `results/tests.txt`. `results/machine.txt` resta quello della macchina delle due serie di misure.
2. K1 rifatto da zero con `cocotb-k1/rerun.sh` al suo commit: tutte le corse e tutte le controprove come attese, con le stesse righe di `results-6db27969.txt`; salvato in
   `gstack/11-traduzione/k1-6db27969.txt`.
3. Dopo, `gstack/11-traduzione/compare.py`: stesso albero del Python per K0 e K1, nomi uno a uno, un testo che fa da nome tradotto sempre allo stesso modo; stesse righe di `analysis.awk` e
   `rerun.sh`; stessi dati nelle due serie; le analisi danno gli stessi numeri di prima; i risultati dei punti 1 e 2 uguali ai vecchi tradotti. Un risultato uguale al file vecchio è un errore.
4. I commenti, i messaggi e i nomi rimasti in italiano dappertutto li cerca chi rivede, leggendo fianco a fianco.

**Com'è andata (MISURATO il 23/12):** K0 da zero: tutte le prove come attese, 23 righe uguali alle vecchie tradotte. K1 da zero al commit 6db27969: 23 corse e 1.201 controprove su 1.201 come attese, righe
uguali alle vecchie tradotte. Il ramo che misura: 11 varianti su 11 passate, una corsa ognuna. `compare.py`: 0 differenze.

## Dove gira
Contenitore di Claude: strumenti già installati per il pezzo prima, 5 minuti per K0 e 14 per K1 su 4 processori (MISURATO nei lavori di prima), una corsa sola. Su GitHub
si pagherebbe l'installazione per guadagnare pochi minuti. Sono risultati "passa o non passa" e impronte, che non dipendono dalla macchina.

## File
Scrive solo `lab/rtl-fpga/cocotb-k0/`, `docs/rtl-fpga/cocotb-k0/` e, in `cocotb-k1/`, le righe che usano K0 (e la riga di `RISULTATI.md` che ne dice i nomi). **Piano B:** se un
valore non torna, si rifà la stessa corsa con il codice vecchio sulla stessa macchina e si cerca la differenza; non si cambia il valore atteso.

## Revisione
Un giro = skill gstack completa (1.114.0.0) e un revisore esterno nuovo (altra istanza di Claude, solo file e domanda). Voti: critici / alti / medi / bassi. Il piano è stato rivisto insieme a quello
dell'altro pezzo (`riscv-tests-pico`).

| Giro | gstack | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| Piano, 1 | `plan-eng-review`: 0 / 0 / 2 / 2 PULITO | 0 / 0 / 3 / 1 PULITO | nessun errore di traduzione trovato; i rilievi, quasi gli stessi per tutti e due, erano su `compare.py`: accettava un esito cambiato, un nome lasciato in italiano, un risultato non rifatto. Corretti tutti; le correzioni le rilegge la revisione del codice, che ha davanti gli stessi file |
| Codice, 1 | `review` con tutti gli specialisti: 0 / 0 / 0 / 3 PULITO | 0 / 0 / 0 / 2 PULITO | solo bassi, su frasi dei documenti, di `compare.py` e un'etichetta di `analysis.py`: corretti, controllo rifatto, revisione chiusa. Per conto loro hanno anche confrontato il banco vecchio e il nuovo passo per passo sui 621.533 cicli registrati: uguali |

Dei rapporti si conserva solo questo riassunto.
