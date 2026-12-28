# Istruzioni più ricche nel circuito: lavoro fermo dal 28/12/2026, e come si riprende

Fermato con il sì di Mirco finché non è deciso il prodotto: questo circuito serve solo se resta il motore di oggi. **Si riparte solo quando lo chiede Mirco.** Costo fin qui: 0 €.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i numeri vengono da `RISULTATI-3.md` (misurati in simulazione o stimati, lì c'è scritto quale) e dai log delle prove su GitHub, riassunti in `lab/rtl-fpga/clock-250/results/github-runs.txt`.
- **NON verificato:** quello che c'è in "Che cosa manca". Finché manca, il circuito nuovo **non va unito** al ramo comune.

## Che cosa è finito
- Istruzioni più ricche nel core e nella corsia, uguali al modello su 383 programmi a caso.
- lr10 intero sul circuito in Verilator: **2.010 cicli contro 2.152 (−6,6%)**, senza pause dopo il primo ciclo, valori uguali al chip. Con uno scambio più corto, 1.892 (−12,1%).
- Il percorso `lv` accorciato, lo spazio e i nanosecondi stimati con Yosys.
- Prove brevi: **56 passate su 91**. Quattro sono passate dopo aver corretto testi e soglie delle prove, non il circuito; nessuna è rimasta fallita. Prove lunghe: **3 su 32**, tutte passate.
- Revisioni del codice: pulite. Revisioni dei fogli: `gstack/08-revisioni-piano-3.md`.

## Che cosa manca
1. **35 prove brevi**; `prova_rapporti.py`, mai provata con la sua parte Tcl dopo che `rapporti.tcl` è cambiato; e due conti (`stima_yosys.py`) passati solo prima degli ultimi piccoli ritocchi al core. In tutto 38 righe: `lab/rtl-fpga/clock-250/github/step_left.txt`.
2. **29 prove lunghe** (30 righe, perché una è divisa in due), da 2 a più di 5 ore di macchina l'una; se una arriva a 340 minuti va divisa in due: `github/step_long_left.txt`. Le parti di `stuck.py` finiscono in errore anche se va tutto bene: il circuito è cambiato, e la lista dei bit che le prove non vedono va riscritta.
3. Riscrivere quella lista, `f2-exchange-prep/tests/not_seen.txt`, con `stuck.py --merge … --write` e i log di tutte le parti.
4. L'ultima rilettura del foglio dei risultati con gli esiti di tutte le prove.
5. Fuori da questo lavoro: il programma dell'host in C non conosce le istruzioni nuove; la ricerca nuova del compilatore (`--more-aims`) è solo in `rich-instructions/`.

## Come si riprende
1. Ramo `claude/project-thread-9l3s7h`. Se nel frattempo `claude/agenti` è andato avanti, prima lo si unisce qui e si rilanciano, da `lab/rtl-fpga`, `cl-v4-exchange/make_rtl.py` e, da `clock-250`, `tests/fault_texts.py ../../..`. Se il circuito cambia, si rifanno anche le prove già passate.
2. Mettere le righe di `step_left.txt` **al posto** di quelle di `step.txt`, e quelle di `step_long_left.txt` al posto di quelle di `step_long.txt`, poi push: parte una macchina per riga, 4 insieme per lista. Le brevi sono circa 5 ore, le lunghe circa un giorno (stima dai tempi visti).
3. Mentre girano, `github/save_logs.sh CORSA CARTELLA` salva i log interi: servono a `stuck.py --merge`, e GitHub può perderli in pochi giorni. A prove finite `github/collect.py CORSA …` scrive il riassunto; poi i punti 3 e 4 qui sopra.
4. Unire a `claude/agenti` solo dopo, e solo quando i guasti dello scambio su cui lavora un altro thread sono chiusi.

## Dove sono i file grandi
Nella cartella del progetto, non nel repository: `clock-250/idea-4-programmi/`. Ci sono i tre programmi di lr10 compilati (nuove istruzioni per 2.600 e per 2.300, oggi per 2.300), i passi per rifarli e i log interi di GitHub. Quello per 2.600 si rifà anche da zero con `rich-instructions/github/lr10.sh`; quelli per 2.300 con i comandi nella cartella `passi`.
