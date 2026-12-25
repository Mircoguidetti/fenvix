# Revisione nuova, giro 5: risposte ai rapporti 09 e 10, e RISULTATI.md finale (59e451f4 → 68e5ae4d)

**Esito: PULITO.** CRITICI 0, ALTI 0, MEDI 0, BASSI 3.

## Rilievi
**1. BASSO. §5, "La correzione": "qui 0,46" è il numero vecchio.** La mediana delle 20 ripetizioni di `clock.csv` è 0,4684, cioè **0,47** (con le prime 10 era 0,458). Chi rifà il conto scritto trova 0,83/0,46 = 1,80, non 1,77. Il rapporto usato, 1,768, è giusto.
- Testo: "lì costava 0,83 µs per ciclo e qui 0,47 (mediane)".

**2. BASSO. §5: non è scritto che l'orologio qui è stato rifatto, e che questo sposta il rapporto a nostro favore.** Le prime 10 ripetizioni, quelle viste dai due rapporti, danno 1,807; le 10 aggiunte dopo 1,745; tutte insieme 1,768.
- La conclusione non cambia. Con 22 agenti, 1,807 dà 4,05 (mezzo) e 4,03 (peggiore), invece di 4,06 e 4,04.
- Testo, dopo il punto 1: "Sono 20 ripetizioni: le prime 10 davano 1,81, le 10 aggiunte dopo 1,74. Con 1,81 il caso a 22 agenti sarebbe 4,03-4,05 invece di 4,04-4,06."

**3. BASSO. Tabella in alto: "3,99 se si prende il peggio di ogni misura" sembra il numero più basso possibile, e non lo è.** Il §6 stesso scrive 3,98 con un'altra ipotesi (Verilator paga i pacchetti come qui, noi come ieri). Le due cose insieme danno 3,89: (50,10 + 1,29) / (10,62 + 1,3435 × 1,92). È un'ipotesi, non una misura.
- Testo in alto: "4,06-5,87; scende a 3,9-4,0 nei casi più sfavorevoli (sezione 6)". In §6, dopo 3,98: "Le due cose insieme darebbero 3,89."

## 1) Rilievi dei due rapporti: tutti risolti
- **09:** 1 (intervallo 1,50-1,92, 3,99, "in bilico", macchine diverse); 2 (guasti e prova con il modello rifatti: il registro nuovo conta i registri che nessuno scrive, quello vecchio no); 3 (4-13%); 4 (4,8×); 5 (`build.txt`).
- **10:** 1 (tabella rifatta, 3 casi muti dichiarati); 2 (due clock, due stime); 3 (3× e 2,45×); 4 (in "NON verificato" e in §8); 5; 6; 7 (UVM ucciso e congelato in 3 momenti); 8; 9.

## 2) Numeri rifatti da me
- **§5:** mediane, minimi e massimi delle 25 corse, byte e viaggi: tutti giusti, tranne lo 0,46. (d)/(a) da 1,037 a 1,128.
- **§6:** 10 righe, 40 caselle uguali a `table4.txt`.
- `clock.sh`: 1,768, da 1,498 a 1,920. Con una formula mia: 4,06; 3,99; 3,98; 4,31; limite 2,54. 4,89 e 5,40 tornano nei due programmi.
- **§4:** 128 righe: 104 viste, 24 scoperte, 3 mute. Ogni riga della tabella torna.
- **§3:** 12 + 28 + 3 corse uguali. **Stime del motore** e 19,96 kHz: uguali alle fonti.

## 3) Frasi
Nessuna falsa, oltre ai tre punti sopra. "Non prova il 4×" e "il motore è un modello" sono in alto e chiari.

## 4) Programmi: giusti
`compare4.sh`: SAME, 60 casi e 20 limiti. I due file della tabella si rifanno identici. Un motore cambiato apposta (4,8 → 4,7) in una copia fa fallire il confronto, uscita 1. `clock.sh` fa il conto in due modi e sono uguali. `link_faults.sh`: letto, sintassi giusta, 128 righe attese e 128 trovate; non rilanciato.

## 5) Dati riservati
Nelle righe aggiunte: nessuna chiave, nessun nome di persona, niente Verilog né dati del chip. Solo conteggi e impronte.

## Limiti
- Niente costruzioni né corse del motore.
- Skill: diff letto da un solo lettore, per incarico; avvio, registro della skill e secondo lettore non lanciati. Il controllo delle prove allentate segnala solo "skip ci" nel messaggio del commit.
