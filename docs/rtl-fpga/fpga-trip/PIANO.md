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
- **Una lettura alla volta, senza traffico: la media è esatta** (entro 20 miliardesimi di secondo, in simulazione). I casi rari sono approssimati, di solito per eccesso: dentro c'è anche quanto varia una lettura da una volta all'altra.
- **Più letture insieme: il numero è "al massimo".** Può essere più lungo del vero, fino a una lettura (circa 1,15). Le decisioni si prendono sul numero con una lettura alla volta.
- Se il computer si ferma un attimo proprio mentre dà il via, la prova si rifà. Ogni riga dice quanto può essere lunga una pausa che non si vede (`hidden_pause`). Con il traffico, o se il computer è troppo disturbato, la media è segnata approssimata.
- La riga che ferma l'FPGA si controlla: tutta nuova, o la prova si ferma con un errore.
- L'immagine è quella pubblica di Amazon, la stessa del 21/12. Nessun circuito nostro, nessuna sintesi, nessun deposito.

## 4. Le tre corse (STIMATO, con IVA)
| Corsa | Che cosa dice | Tipico, 25 min | Massimo, 75 min | Si può fare oggi? |
| --- | --- | --- | --- | --- |
| A: 1 FPGA | attesa vera, casi rari su 200.000 prove, il metodo funziona sulla macchina vera | **0,94 €** | 2,83 € | sì |
| B: 2 FPGA | il viaggio fra due FPGA, anche con traffico nel verso opposto | **1,87 €** | 5,62 € | no: servono 48 vCPU, ne abbiamo 32 |
| C: 8 FPGA | tutte le 28 coppie e l'altro processore, anche con traffico nel verso opposto | **7,44 €** | 22,31 € | no: servono 192 vCPU |

Calcolato in due modi, uguali. L'ordine è A, B, C: ognuna si ferma se quella prima dice che qualcosa non va.
**Due limiti.** Il traffico va nel verso opposto a quello del segnale: il generatore di Amazon non sa fare le due cose nello stesso verso. E la C lavora una coppia per volta, non con tutte le 8 FPGA insieme.

## 5. Freni
Spegnimento dopo 60 minuti dentro la macchina, in due modi; un allarme di Amazon da fuori; il comando termina la macchina e controlla i dischi. Se la pagina si chiude, lo stesso comando riprende la corsa. Meglio entro 30 minuti: CloudShell chiude le pagine ferme, e Amazon tiene i risultati di una macchina spenta solo per un po' (quanto, non l'ho verificato). Rilanciato dopo la fine, ristampa i risultati e non accende niente; per rifare la corsa bisogna scriverci dentro il nome della macchina di prima, e vale una volta sola.

## 6. Verificato e non verificato
**Verificato in simulazione, con il generatore di Amazon vero in Verilator e una memoria finta con tempi scelti da noi:**
- con una lettura alla volta, 55 coppie: errore da +8 a +17 miliardesimi di secondo;
- con più letture, 98 coppie: mai sotto il vero, fino a 659 miliardesimi sopra. In 11 casi le risposte arrivano davvero in disordine;
- 3 guasti della memoria su 3 finiscono in errore, e 11 errori su 11 messi apposta nel programma vengono visti;
- i comandi di lancio contro un Amazon finto con davanti la vera AWS CLI, chiudendo la pagina dopo ognuna delle 35 chiamate: mai una seconda macchina, nei casi provati;
- con una pausa finta di 1,5 microsecondi del computer in un via su 100, il caso più lungo resta quello vero.

**Revisore esterno:** sei giri, ognuno con un revisore nuovo. Nell'ultimo nessun rilievo critico o alto; l'unico medio (pagina chiusa nei primi secondi, poi comando di un'altra versione) è corretto e provato, ma non riletto da un altro revisore.

**NON verificato:** tutto quello che riguarda Amazon vero e l'FPGA vera. In particolare: il programma nuovo sul computer vero, che cosa succede quando il collegamento è pieno (la memoria finta non ha un limite di traffico), il caricamento dell'immagine su più FPGA, se Amazon ha posto per la macchina da 2 o da 8, i prezzi il giorno della corsa. Il tempo che aggiungerebbe un circuito nostro al posto di quello di Amazon non è dentro queste misure.
