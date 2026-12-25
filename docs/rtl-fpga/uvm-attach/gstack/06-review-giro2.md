# Revisione gstack `review` (full, --all-specialists), giro 2: `lab/rtl-fpga/uvm-attach/`, 1048d007 → 73f5424d

**Esito: NON PULITO.** CRITICI 0, ALTI 1, MEDI 2, BASSI 3.
Le correzioni al motore, al collegamento e al conto funzionano. L'alto è nella prova nuova "frozen", che non finisce mai.

## Rilievi

**1. ALTO. `link_faults.sh:11`: la prova `frozen` resta appesa per sempre, e con lei tutto lo script.**
`timeout -s STOP -k 60 12` manda STOP anche al proprio gruppo, quindi ferma sé stesso: il KILL dopo 60 s non parte mai. `run.sh` aspetta senza limite.
- Prova 1, la corsa in corso: `timeout -s STOP -k 60 12 .../Vtb` e `Vtb` in stato `T` da 11 min 21 s, invece di 72 s. Il suo motore ha finito da tempo (`no message for 20000 ms`).
- Prova 2, copia mia con tempi corti (STOP a 2 s, KILL dopo 5 s): dopo 40 s 0 byte scritti, tutti e due in `T`. È tornata solo quando ho ucciso io i miei processi.
- Effetto: nessun verdetto e file dei risultati vuoto, perché `sort` scrive solo alla fine. **La coda `/tmp/ua/queue.sh` è bloccata adesso**, e `queue2.sh` la aspetta.
- Correzione provata: `END="--foreground -s STOP -k 60 $2"`. Con tempi corti: `SEEN`, `exit 137, engine 4`, 13 s.

**2. MEDIO. `other_checks.sh:17-19`: `quit` dice OK anche se le operazioni sono diverse.**
Registra i due file `.ops` ma non li passa a `compare.py`. Il piano (§5, prova 2) vuole le operazioni riga per riga.
- Prova: programmi finti che ridanno i log veri, con 4.901 operazioni tolte da un lato (6.281 contro 1.380). Risposta: `OK: quit | 50 errors, same messages`. `compare.py` con i file: `OPERATIONS DIFFER at line 100`.
- Oggi i due file veri sono uguali (`cmp`).
- Correzione: passare i due `.ops` (il filtro cerca già `DIFFER`) e pretendere che non siano vuoti.

**3. MEDIO. `other_checks.sh:13`: `flip` dice OK per una differenza qualunque.**
Guarda solo `exit 5, engine 3`, non che il bit sia stato cambiato né il ciclo.
- Prova: motore rovinato da me (un registro d'arrivo sbagliato a ogni ciclo). Il confronto si ferma al ciclo **96**, prima del bit del ciclo 4000. La condizione dello script dà `OK flip | , cycle 96`: un errore vero del motore passa per prova riuscita.
- Correzione: pretendere la riga `flipped bit 0 of X at cycle 4000` e la differenza su X allo stesso ciclo.

**4. BASSO. `link_faults.sh:18`: `killed` e `frozen` danno SEEN anche se UVM non si è mai collegato.**
Prova: `killed` a 0,02 s: `SEEN | ENGINE LINK: nobody came`. Con 12 s capita solo a macchina molto carica, e il motivo si legge nella riga. Correzione: rifiutare `nobody came`.

**5. BASSO. `early_reads.py`: con il file sbagliato dice "0" ed esce 0.**
Prova: con `3x3/chip.fnx` (prima del compilatore, stesso nome di quello giusto) stampa `reads done one cycle early: 0`, uscita 0. `chip.sh` passa quello giusto. Correzione: errore se le letture anticipate sono 0.

**6. BASSO. `taps_test.cpp:116`: esce 0 anche senza aver provato niente.**
Prova: `taps_test 0` → `SAME: 0 trials, 0 packets, 0 kinds`, uscita 0; `taps_test 1` → 8 tipi su 52, uscita 0. Correzione: uscita 0 solo con 52 tipi su 52.

## Rilievi del giro prima
**gstack (04)**
- 1 ALTO, `early_reads`: **sì**. `bad1.fnx` dà 1 e uscita 1; programmi veri 0 su 153, 141, 395. Letto `anticipa.py`: la forma seguita (mux e lettura) è quella che scrive. Resta il basso 5.
- 2 MEDIO, `--twin`: **sì**. Ricompilato con una casella, un arrivo o una copia rovinati: uscita 3 tutte e tre le volte. 401 cicli su 2.000: uscita 3.
- 3 MEDIO, verdetti di `link_faults`: **sì per il conto**. Programmi finti: niente fatto → uscita 1; una parte con 124 → uscita 1; tutto visto → uscita 0. Ma la correzione ha portato l'ALTO 1.
- 4 BASSO, arrotondamento: **sì**, decide sui valori interi di `span`.
- 5 BASSO, "mai 4×": **sì**, caso impossibile → `never 4x`.
- 6 BASSO, nomi doppi: **sì**, `STOPEVERY50` e `STOPEVERY-50`.
- 7 BASSO, posti liberi: **sì**. Tolta `pk_push_slots`, un posto in meno, bus sbagliato: 3 su 3 visti alla prova 0.

**Esterno (05)**
- MEDIO 1, ultima fermata: **sì**. 5.000 cicli, domanda 9: 8 su 8 visti; i 4 `fewer` con `records not read at the last stop`, uscita 5.
- MEDIO 2, uscita di `link_faults`: **sì**, come sopra.
- MEDIO 3, file in comune in `check.sh`: **sì**. Nomi diversi, corsa di oggi fatta una volta, righe doppie rifiutate.
- BASSO 1, motivi: **sì**. `STOP_EVERY=1`, 500 cicli: `stalls_over 0 cycle_limit 1 asked_with_STOP_EVERY 480`.
- BASSO 2, senza motore: **sì**. `UVM_FATAL [LINK] no engine`, uscita 5.
- BASSO 3, prove senza script: **in parte**. Aggiunti UVM ucciso, `--twin`, 50 errori. Mancano ancora i guasti senza contatore prima di convertire (piano §4.2) e il viaggio in più per `ack` (prova 6); non è scritto che si fanno a mano.

## Il conto
`table4.py` e `table4.sh` su 12 tabelle a caso (1-22 agenti, 1-10 ripetizioni, tre rapporti): 840 valori confrontati, 0 diversi. Mediana, peggiore, rapporto sotto 1 e limite di UVM tornano. `measure.sh`: solo letto, colonne giuste e una corsa non PASS lo ferma.

## Nota per la coda
In `/tmp/ua/uvm6/ops` non c'è nessun `.line`. Il nuovo `check.sh` li vuole per le righe con `STOP_EVERY`: le 4 di `queue2.sh` daranno `NOT VALID` (3 con 8 agenti, 1 con 1). Prima vanno rifatte `8 1 -` e `1 1 -` senza `STOP_EVERY`.

## Limiti
- Corse corte su 3×3 con 1 thread. Niente corsa UVM intera, niente 5×5 eseguito, niente `measure.sh` dal vivo. `check.sh` letto, non lanciato.
- `link_faults.sh` intero solo con programmi finti; con quelli veri 11 righe più le prove `killed` e `frozen`.
- Skill: diff letto tutto, `cross-cutting.md` fatto a mano, `gstack-gate-diff` lanciato. Avvio, registro e secondo modello non lanciati. Gate edits: nessuna prova allentata senza motivo; `noqa: E402` in `early_reads.py` serve per l'import dopo il percorso.
