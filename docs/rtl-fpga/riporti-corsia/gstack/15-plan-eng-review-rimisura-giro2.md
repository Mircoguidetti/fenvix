# 15 - gstack `plan-eng-review`, rimisura, giro 2 (23/12/2026)
Oggetto: `PIANO-RIMISURA.md`, `rimisura.py`, `rimisura.sh` dopo i rapporti 13 e 14. Un solo revisore, in fila; saltati preambolo, telemetria, domande e voce esterna. **Non lanciati:** sr1, br1, br6. Prove in `/tmp/rip-rim2-g`.

## I rilievi del giro 1 sono corretti (provato)
- **Piano B (MEDIO, 13 e 14):** `--giri` funziona. PicoRV32 k 16 con le opzioni della corsa lunga e con `--migliora 60 --affina 150 --pazienza 15 --migliora-affina 10`: 200/200/160, 0 spezzati su 16, uscita `-lunga`; con `--verilator` 2.714 letture, 0 diverse. Le opzioni usate sono nel json; quelle del 6 core sono le stesse di `vincolo-br6_k256_Lf2_s2_lungo-gruppo-n4.json`.
- **Confronto con i due gruppi (MEDIO, 13):** c'è. Soglie rifatte: 704/790/1.935, 732/821/2.013, 721/810/1.914, tutte giuste; "regola che vale" e Rocket grande già alla pari sono scritti.
- **Calendario salvato:** PicoRV32 k 4 senza correzione si ferma (1 spezzato, `riporto`), uscita 1, e `m1_k4_Lf2_s2-errore.pkl` si rilegge (2.605 nodi, VCPL 246).
- **`rimisura.sh`** (Python finto): tutto buono = uscita 0 e 9 righe; sr1 o br6 rotta = aspetta le altre, dice quale registro guardare, uscita 1; TSV vuoti o un legame spezzato = "il secondo conto non torna", uscita 1; percorso relativo o cartella non vuota = si ferma.
- **Senza `--giri` non è cambiato niente:** k 16 dà 200/200/160, "uguale", Verilator 2.774 letture e 1.232 uscite, 0 diverse. La frase su `primo.txt` è corretta.

## Rilievi
1. **BASSO - due soglie diverse per far partire il piano B.** La tabella dice "sopra 721, 810, 1.914, prima il piano B"; il piano B dice "se peggiora oltre il 4%", cioè oltre 701, 821, 1.925. Un Rocket grande a 815 o un 6 core a 1.920 supera la prima e non la seconda.
   *Correzione:* "Se un VCPL supera la soglia che vale (721, 810, 1.914) o peggiora oltre il 4%, si cerca più a lungo".
2. **BASSO - se fallisce la prova in Verilator il calendario non è salvato**, ma il piano dice "se una corsa si ferma con un errore, il calendario è salvato". Provato con `--guasto 6` su k 16: uscita 1, cartella `--o` vuota, nessun `.pkl` (restano solo i TSV). Riguarda solo il Rocket piccolo (circa 6 minuti da rifare).
   *Correzione:* tenere `d` in `ora` e chiamare `corsia_lr10.salva` prima di `raise` anche nell'`except` di r. 96-97, oppure scrivere "se un controllo del calendario trova un errore".

Nota, non un rilievo: la corsa lunga del 6 core con Lf 2 è durata 2.767 s (46 minuti); i 25 minuti del piano non contano il piano B.

PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO
