# Quanto ci mette un segnale da una FPGA all'altra su Amazon F2 (30/12/2026)

**È tutto pronto e provato in simulazione. Non è stato acceso niente e non è stato speso niente: parte solo con il sì di Mirco a una cifra.**
Codice in `lab/rtl-fpga/fpga-trip/`. Le scelte sono "decise da Claude, da rivedere".

## 1. Che cosa sappiamo già (MISURATO il 21/12 su una F2 vera)
Due FPGA della stessa macchina non si parlano direttamente: una scrive nella memoria del computer, l'altra legge da lì.
- **Andata e ritorno dalla memoria, stessa FPGA: 1,37 microsecondi** (metà delle volte meno), 1,62 in 99 casi su 100, 1,72 il massimo su 10.000. L'FPGA scrive 64 byte, aspetta la conferma e li rilegge, con dati nuovi ogni volta.
- Il **2,8** usato finora sommava due misure separate (1,61 + 1,15). La prima fa partire il cronometro prima che il comando del computer arrivi all'FPGA, quindi conta anche quel tratto. È una stima per eccesso.
- Se chi legge guarda una volta per volta, all'1,37 si aggiunge l'attesa della lettura seguente: da 0 a 1,15 (CALCOLATO).

Conti: `already_measured.py` e, in un secondo modo, `already_measured.awk`. Danno gli stessi numeri.

## 2. Che cosa manca
Tutto quello che cambia con **due FPGA diverse**: l'altra porta del computer, il traffico di tutte insieme, l'altro processore nella macchina da 8.

## 3. Come si misura
L'FPGA che riceve legge di continuo la stessa riga e si ferma da sola quando la vede cambiare. L'altra scrive una volta. Il cronometro è quello dell'FPGA che riceve.
- Il tempo che il computer impiega a dare il via alle due FPGA si toglie misurando nei due versi e facendo la media. Il valore di un solo verso quindi **non** si conosce: si conosce la media.
- **Una lettura alla volta: il numero è esatto.** Con più letture insieme è "al massimo": può essere più lungo del vero, fino a una lettura (circa 1,15).
- Ogni riga ricevuta si controlla: tutta nuova, o la prova si ferma con un errore.
- L'immagine è quella pubblica di Amazon, la stessa del 21/12. Nessun circuito nostro, nessuna sintesi, nessun deposito.

## 4. Le tre corse (STIMATO, con IVA)
| Corsa | Che cosa dice | Tipico, 25 min | Massimo, 75 min | Si può fare oggi? |
| --- | --- | --- | --- | --- |
| A: 1 FPGA | attesa vera, casi rari su 200.000 prove, il metodo funziona sulla macchina vera | **0,94 €** | 2,83 € | sì |
| B: 2 FPGA | il viaggio fra due FPGA, anche con traffico | **1,87 €** | 5,62 € | no: servono 48 vCPU, ne abbiamo 32 |
| C: 8 FPGA | tutte le 28 coppie e l'altro processore, anche con traffico, una coppia per volta | **7,44 €** | 22,31 € | no: servono 192 vCPU |

Calcolato in due modi, uguali. L'ordine è A, B, C: ognuna si ferma se quella prima dice che qualcosa non va.
La C non mette tutte le 8 FPGA a trasmettere insieme: lavora una coppia per volta.

## 5. Freni
Spegnimento dopo 60 minuti dentro la macchina, in due modi; un allarme di Amazon da fuori; il comando termina la macchina e controlla i dischi. Se la pagina si chiude, lo stesso comando riprende la corsa. Rilanciato dopo la fine, ristampa i risultati e non accende niente.

## 6. Verificato e non verificato
**Verificato in simulazione, con il generatore di Amazon vero in Verilator e una memoria finta con tempi scelti da noi:**
- con una lettura alla volta, 55 coppie: errore da -5 a +19 miliardesimi di secondo;
- con più letture, 98 coppie: mai sotto il vero, fino a 541 miliardesimi sopra. Metà dei casi ha le risposte in disordine;
- 3 guasti della memoria su 3 finiscono in errore, e 9 errori su 9 messi apposta nel programma vengono visti;
- i comandi di lancio contro un Amazon finto con davanti la vera AWS CLI, chiudendo la pagina dopo ognuna delle 34 chiamate: mai una seconda macchina.

**NON verificato:** tutto quello che riguarda Amazon vero e l'FPGA vera. In particolare: il programma nuovo sul computer vero, il caricamento dell'immagine su più FPGA, se Amazon ha posto per la macchina da 2 o da 8, i prezzi il giorno della corsa. Il tempo che aggiungerebbe un circuito nostro al posto di quello di Amazon non è dentro queste misure.
