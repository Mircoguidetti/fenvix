# Consegna: traduzione in inglese dello scambio fra FPGA

Aggiornato il 24/12/2026. Thread "Tradurre lo scambio in inglese".

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** il codice inglese è lo stesso programma di quello italiano (sotto, le prove).
- **NON verificato:** niente di nuovo sulla shell vera di AWS né sul clock. La traduzione non cambia i limiti già scritti in `RISULTATI-scambio.md`.
- **Pagine grandi vere:** passate su GitHub sul codice in inglese (corsa 51573415564, commit 4859d6b3): tutti i controlli a posto, 9 guasti su 9 visti.

## Fatto
`lab/rtl-fpga/scambio-pcim/` è in inglese: file, moduli, segnali, funzioni, commenti, messaggi, risultati. `lab/rtl-fpga/exchange-shell/` usa i nomi nuovi. La cartella, i formati in memoria, i registri e le porte verso il core non cambiano.
Nomi vecchi e nuovi: [../NOMI-inglese.md](../NOMI-inglese.md).

| Prova | Esito |
| --- | --- |
| Stesso codice, pezzo per pezzo (`compare.py`) | 26 file, 59.616 pezzi, 8 programmi Python, 228 guasti: 0 differenze |
| Vecchio contro nuovo a valori di partenza fissi, tutte le prove | numeri identici in ogni riga, tranne i secondi: [italiano](../gstack/09-traduzione/prove/valori-fissi-italiano.txt), [inglese](../gstack/09-traduzione/prove/valori-fissi-inglese.txt) |
| Banchi svegli | un'uscita rovinata e un guasto nel modulo per la shell fanno fallire le prove che devono: [righe](../gstack/09-traduzione/prove/banchi-svegli.txt) |
| Tutte le prove dello scambio | 0 sbagliate, 712 s; stesse righe, corse, programmi e saltati di prima (`results/tests.txt`) |
| 137 guasti dello scambio | 137 presi su 137, 1.590 s; uno per uno la stessa prova e lo stesso ciclo di prima. Cambia solo un indirizzo rovinato nel guasto 26 (`results/faults.txt`) |
| Prove di `exchange-shell` | tutte passate, 917 s; ogni conto uguale a prima, cicli compresi (`results/tests.txt`) |
| 91 guasti di `exchange-shell` | 91 visti su 91, 708 s; uno per uno la stessa prova di prima (`results/faults.txt`) |
| Area con Yosys | LUT di logica 21.910 invece di 21.815 (+0,4 %), FF, BRAM e LUT di memoria uguali. Non è il circuito: il conto di Yosys dipende dai nomi, soprattutto dall'ordine dei due blocchi ([prova](../gstack/09-traduzione/prove/yosys-nomi.txt)) |

Nei core veri dello scambio cicli, lotti e riletture sono diversi da quelli salvati il 23/12 (in tutto meno dell'1 %, le riletture di un gruppo fino al 17 %): dopo quella corsa è cambiato il core v4. Il codice inglese con il core di allora dà gli stessi numeri di prima, tutti ([righe](../gstack/09-traduzione/prove/core-di-prima.txt)). La trappola 3, i numeri che cambiano con i nomi, qui non si è vista.

## Revisione
Quattro giri, tutti PULITI (critici / alti / medi / bassi): piano 0/0/0/3 e 0/0/0/4; codice giro 1 gstack 0/0/1/1 ed esterno 0/0/2/3; giro 2 0/0/2/3. Rapporti: `gstack/10`, `11`, `12`. Giro 3, un revisore nuovo rilegge le correzioni: 0/0/1/3, corretti. Giro 4, un altro revisore rilegge i documenti finali e rifà il confronto: 0/0/0/1, corretto.

## Per chi continua
- Il core v4, `compilatore-v4/` e gli altri pezzi restano in italiano: non erano in questo lavoro.
- Chi usa la parte host cambia i nomi delle funzioni con la tabella "Interfaccia per l'host" di `NOMI-inglese.md`.
- Rifare il confronto: `git archive 53f8414d lab/rtl-fpga | tar -x -C <cartella nuova>`, poi `python3 -B docs/rtl-fpga/scambio-pcim/gstack/09-traduzione/compare.py <cartella nuova>/lab/rtl-fpga lab/rtl-fpga`.
  Vale finché il codice è quello di questo commit: chi lo cambia dopo non deve tenerlo uguale all'italiano.
- Prove: `README.md` delle due cartelle. `FNXS_BUILD` e `XS_BUILD` fuori dal repository.
