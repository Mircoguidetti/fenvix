# Revisore esterno, rimisura, giro 2 (23/12/2026)
Letti piano, `rimisura.py`, `rimisura.sh` e le fonti; prove in /tmp/rip-rim2-e. Non lanciate le corse sr1, br1, br6: i loro numeri non sono verificati qui.

**Cosa regge (provato)**
- PicoRV32 k 16 con `--verilator`: 200, 200, 160, uguale al pubblicato; 0 legami spezzati; 2.774 letture, 0 diverse. Secondo conto in awk: 16 legami, 0 spezzati, tre volte.
- Tolta solo la correzione (copia), PicoRV32 k 4: si ferma con `{'riporto': 1}`, uscita 1, calendario salvato. Con la correzione i calendari passano (poi quel nome si ferma perché non ha un file pubblicato: non è fra le tre corse).
- Registri riusati 2 cicli prima, in una copia: Verilator vede 1.451 letture diverse e il programma esce con 1.
- `rimisura.sh` con un `rimisura.py` finto: corsa buona uscita 0; corsa morta, processo ucciso, un legame in meno, un legame spezzato, riga finale mancante: sempre uscita 1.
- Opzioni di br1 e br6 lette da `rifai.sh`, le stesse dei `.json` pubblicati; impronte dei tre chip uguali; `--giri` funziona (k 16: 160). Soglie rifatte: 704/790/1.935, 732/821/2.013, 721/810/1.914, giuste.

**Rilievi**
1. BASSO. Il piano dice che se una corsa si ferma con un errore il calendario è salvato. Se l'errore è in Verilator non è vero: con il guasto sopra la cartella di uscita resta vuota (restano le prime 10 differenze nel log). Correzione: salvare il `.pkl` anche lì, o scriverlo nel piano.
2. BASSO. Due soglie diverse per il piano B. Rocket grande a 815: sopra 810, quindi piano B, ma è +3,3%, sotto il "oltre il 4%" (820,6) del paragrafo Piano B. Rocket piccolo a 710: +5,3%, piano B, ma la scelta resta (sotto 721). Correzione: una regola sola, "piano B se si supera 721, 810 o 1.914".
3. BASSO. Nel piano B Rocket piccolo e grande cercano il doppio solo per Lf 4 (60 e 10 giri contro 30 e 5 di Lf 2 e dei due gruppi), con la soglia che ha già il 4% per la ricerca. Sul 6 core la corsa lunga ha tolto il 3,7% (1.902 -> 1.831): l'incertezza si può contare due volte.
   Correzione: se un chip rientra solo con la corsa lunga, scrivere "alla pari, non deciso dal VCPL"; la scelta resta per la frequenza.

Nessun errore che cambia le tre corse o fa passare in silenzio un riporto spezzato.
PULITO: 0 critici, 0 alti, 0 medi, 3 bassi
