# Revisore esterno: la tappa con tutti i 97 core (25/12/2026)

**Esito: zero critici, zero alti, zero medi, 2 bassi.** Visti solo i file e la domanda. Prove in una copia sotto `/tmp/rev24`; nessun AWS vero, nessun comando di spegnimento.

## Le risposte
- **Il numero di prima cambia o si perde?** No. `bench.sh` di prima (HEAD) e quello nuovo, sugli stessi strumenti finti, danno `results.txt` identico (`diff` vuoto, 50 righe). Il numero è sulla console prima che la tappa cominci; nessun limite delle tappe di prima è cambiato.
- **Arriva più tardi?** Solo la riga di fine corsa: circa 19 minuti, come dice il piano. Letto nel codice: al più al minuto 285 e 20 secondi, o circa 289 se anche i 3 file si scaricano lentissimi proprio alla fine; sempre prima del 290, ultima ora utile per raccogliere.
- **Sale il massimo?** No. `cost.py`: 345 minuti, 22,39 €, come prima. Tipica 199 minuti, 12,91 €.
- **Il codice fa quello che dice il piano?** Sì per coppie, ordine, regola, riferimento, limiti, corse sbagliate e fuori tempo. Impronte e cicli attesi sono quelli di `lr10-all-cores/results/`; le impronte dei due file `.hex` tornano.
- **La regola:** rifatta da me su 20.000 casi per riga, con rumore gaussiano. Programmi uguali: "cambia davvero" al più 0,64% (il piano dice meno di 1 su 100). Un 6% vero: 100% con rumore 0,5%, 39,7% con rumore 2%. Le frasi del piano sono giuste.

## Problemi provati
**1. BASSO: in un caso raro il blocco "una misura sola" non scatta.** `launch.sh` scrive `machine.txt` solo dopo aver letto il nome della macchina. Se AWS accende ma il nome non si legge (caso già previsto dal codice), il file non c'è. Prova con l'AWS finto, guasto `bad-name`, poi rilancio:
```
1: codice 1, "AWS ha acceso una macchina ma il suo nome non si legge"; machine.txt: []
2: macchina ancora accesa: codice 1, accensioni 1 (la ferma l'altro controllo)
3: macchina finita da sola, mai raccolta: codice 0, accensioni 2, nessun FERMO
4: se invece si è raccolto: codice 1, accensioni 1, FERMO
```
Quindi la frase "Se una misura c'è già stata [...] scrive FERMO" in quel caso è falsa. È basso perché il guasto è molto raro e le istruzioni dicono di non rilanciare dopo un ERRORE. Rimedio: scrivere `machine.txt` anche in quel ramo, prima di uscire.

**2. BASSO: due pezzi della regola del tempo (§4) non sono controllati da nessuna prova.** Tolti insieme il 10% in più (`need * 11 / 10` diventa `need`) e l'aggiornamento con la durata dell'ultima coppia, le prove passano lo stesso:
```
test_bench.sh allcores one: "bench: all the cases hold"
test_machine.sh late:       "machine: all the cases hold"
```
Il codice di oggi è giusto. Se un domani si rompesse, il danno sarebbe una corsa fermata a metà: il numero di prima e il massimo non si toccano. Rimedio: un caso con il tempo che basta senza il 10% e non basta con il 10%, e uno in cui la seconda coppia non ci sta perché la prima è durata di più.

## Che cosa ho eseguito
- `test_allcores.py`: giusto. `test_fake_aws.py`: giusto, 40 gruppi. `test_bench.sh`, tutti i casi: giusto.
- `test_machine.sh` con brakes, full, extra, program, late: giusto. **Non rieseguiti:** sums, user-data, packages, chip, stopped, final.
- Guasti messi da me in `bench.sh`, uno alla volta, con i casi `allcores` e `one`. Visti: ordine delle coppie sempre AB; durata stimata sul solo programma A. Non visti da questi due casi: i due del punto 2; il tempo rimasto ignorato da una corsa; la configurazione senza profili misurata per prima. Per gli ultimi due non ho provato `test_machine.sh late`, quindi non li conto come problemi.
- **Non verificato:** le righe REAL_LR10 e REAL_3X3 (segnaposto) e tutto quello che solo il server vero può dire.

PULITO
