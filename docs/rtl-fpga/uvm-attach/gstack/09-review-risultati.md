# Revisione gstack `review` (full, --all-specialists), giro 4: RISULTATI.md di uvm-attach e modifiche 042ba108 → 59e451f4

**Esito: PULITO.** CRITICI 0, ALTI 0, MEDI 2, BASSI 3.
I numeri vengono dai file, i due conti tornano uguali, le modifiche al codice sono giuste. I due medi vanno corretti prima di chiudere: il primo tocca la riga più importante (22 agenti).

## Rilievi

**1. MEDIO. §6 e tabella in alto: "nel caso peggiore 4,03" non è il caso peggiore.** Mette la ripetizione più alta di UVM, ma tiene fisso il rapporto fra le macchine (1,807, mediana su mediana) e non dice quanto balla.
- Prova A, il rapporto. Dai due file dell'orologio, 22 agenti: ieri 0,785-0,861 µs, qui 0,449-0,476. Il rapporto va da 1,65 a 1,92. Con la stessa formula, a 5,5×: 1,807 → 4,03; 1,92 con la mediana di UVM → 3,998; 1,92 con la ripetizione più alta → **3,99**. Il 4× cade da 1,914 (mediana) o 1,891 (più alta): basta il 5% in più.
- Prova B, le macchine. Nel numero basso Verilator paga i pacchetti 2,40 µs, il costo sulla macchina lenta di ieri, ma i 19,96 kHz sono di un altro server. Se lì UVM costasse 1,33 come qui, e da noi 2,40, il risultato è (50,1+1,33)/13,02 = **3,95**. Quanto costi su quel server non è misurato: è un'ipotesi, non un risultato.
- Resta medio: il documento dice "di poco", "margine stretto", e segue la regola scritta prima.
- Correzione: chiamarlo "peggiore fra le ripetizioni", scrivere l'intervallo 1,65-1,92 e il 3,99, e in alto "con 22 agenti è in bilico: 3,99-4,03 nel caso basso". In §8 aggiungere che banco e 19,96 kHz vengono da macchine diverse.

**2. MEDIO. §4: 3 dei 18 casi "parole di dati scoperti" non erano guasti, e `link-faults.txt` viene dal programma prima della correzione.**
- Prova: `results/link-faults.txt` è uguale, byte per byte, all'uscita finita alle 14:42 con un `attach_engine` costruito alle 12:36. La correzione che salta le parole uguali è nel codice delle 15:12.
- Le operazioni di `swapped` `t0/d_data` a 25 e 60 e `u_mem/b0/words` a 4 hanno la stessa impronta delle corse senza guasto (313f6d99c95f, 55c7855aad4a, b63c685589fd): non era cambiato niente.
- Anche `other.txt` (`twin`, 14:21) è della versione vecchia: 8.190 costanti controllate, senza gli zeri. §10 dice che il confronto "guarda anche i registri che nessuno scrive": il codice sì, la prova registrata no. Con il codice nuovo c'è solo una corsa di 300 cicli, passata, e una con un bit rovinato, vista.
- Correzione: a misura finita, rifare `link_faults.sh` e `other_checks.sh` con il codice di adesso. Fino ad allora scrivere "15 guasti veri su 18" e la versione usata.

**3. BASSO. §5: "tutto il programma UVM costa solo il 5-15% più del lavoro alle fermate" non torna con 8 agenti.**
- Prova, da `measure.csv`, (d)/(a): mediane 1,065; 1,092; **1,019**; 1,069; 1,054. Corsa per corsa da **0,932** a 1,154. (a) è un orologio e conta anche le interruzioni, quindi (d) può stare sotto.
- Correzione: "dal 2 al 9% in più sulle mediane", ricalcolato alla fine.

**4. BASSO. §6: "motore di oggi 2,7-3,4×" lascia fuori la stima più nuova.**
- Prova: `STRADA-5.5x-25-12.md`, che il documento cita, dà per oggi anche 3,7-4,4× a 229,9 MHz e **4,1-4,8×** a 250 MHz (stima nuova dello scambio, sei tentativi). La conclusione regge: con un agente servono 4,90×.
- Correzione: una riga con 4,1-4,8× e "non basta lo stesso".

**5. BASSO. Numeri senza file pubblico.** Il documento dice che le righe complete sono in `results/`. Cercati lì: la tabella di §1 (188.840; 336.212; 3.315; 607.846; 1.068.959; 8.560) e `taps_test` (321.331 pacchetti) non ci sono.
- Correzione: aggiungere un file con quelle righe (solo conteggi), o dire che non sono lì.

## Controllato e giusto
- **Corse:** 12 + 28 + 3 righe SAME, più quella chiusa a 50 errori. 12 corse con Verilator accanto (4 + 7 + 1). 32 righe su 32 uguali a quelle del 24/12, confrontate campo per campo.
- **Collegamento:** 124 righe, 100 viste, 24 scoperte; ogni riga della tabella ricontata. Tutti gli 8 motivi di fermata sono capitati.
- **Conto:** `clock.sh` dà 1,807; `compare4.sh`: 40 casi e 20 limiti uguali; `table4.py` rifà `table4.txt` identico. Byte, viaggi, mediane, minimi e massimi di §5 e tutte le caselle di §6 tornano.
- **La correzione con l'orologio va contro di noi** ed era scritta nel piano prima di misurare. 19,96 kHz è il riferimento del foglio di Verilator; 3,37 l'estremo alto della stima a 250 MHz.
- **Codice:** i tre rilievi del giro 3 sono corretti. L'elenco dei registri che nessuno scrive usa le istruzioni che il modello non fa scrivere (NOP, LST, XSEND) e tratta SEND a parte.
- **Segreti, nomi, dati del chip:** nessuno in documento, codice e risultati.

## Limiti
- `measure.csv` a 13 corse su 25. Niente costruzioni né corse del motore, per non disturbare la misura.
- Skill: diff letto tutto da un solo lettore, per incarico; avvio, registro e controllo delle prove allentate non lanciati.
