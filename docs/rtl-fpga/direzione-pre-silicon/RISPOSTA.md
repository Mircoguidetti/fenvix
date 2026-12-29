# "Prova il software del tuo chip AI prima che il chip esista": sì, no o in parte?

27/12/2026. Fonti, conti e limiti: [DETTAGLI.md](DETTAGLI.md). Proposta di Claude, accettata da Mirco il 27/12/2026.

**Che cosa è deciso**
- Il piano resta, il bersaglio principale è chi paga VCS, e si parte dai test in cui sul chip gira un programma e il banco lavora poco.
- Secondo bersaglio, con lo stesso motore: chi non ha un emulatore, o ce l'ha sempre occupato, e ha un pezzo di chip fino a 18-28 milioni di porte (il massimo stimato). Gli si vende il costo per iniziare: 23 $ l'ora, prezzo provvisorio, contro circa un milione di dollari.
- **Aggiunto dopo, su richiesta di Mirco:** benchmark e valore dei mesi guadagnati non cambiano il bersaglio principale ([PUNTI-APERTI.md](PUNTI-APERTI.md)). Proposta di Claude, da confermare: nel secondo bersaglio tenere solo chi non può usare nemmeno FireSim.
- Manca un dato: il prezzo di un emulatore in affitto non è pubblico, quindi non sappiamo se costiamo meno. Per ogni test, un emulatore sempre pieno costa meno di noi (stima).

*Parole. **VCS**: il simulatore a pagamento con cui oggi si prova un chip. **Verilator**: quello gratis. **Emulatore**: macchina da milioni che imita il chip ad alta velocità. **Banco**: il programma che dà gli ingressi al chip e controlla le uscite. **FPGA**: il chip programmabile che affittiamo da AWS. **Porte**: la grandezza di un chip.*

## Risposta: solo in parte, e la parte è piccola
**Non cambiamo prodotto né cliente: restiamo su chi paga VCS per test da 4 a 8 ore. Di quella direzione prendiamo solo un criterio: partire dai test in cui sul chip gira un programma e il banco lavora poco.** Il motore e il piano non cambiano. Non promettiamo "fai girare il tuo modello AI": con un modello linguistico intero non ci riusciamo.

## 1. Velocità
A 110 mila cicli al secondo, il nostro obiettivo con 8 FPGA, non ancora misurato:

| Che cosa prova il cliente | Cicli | Con noi | Regge? |
| --- | --- | --- | --- |
| Firmware (i programmi di base del chip) | 2-21 milioni | da 16 secondi a 3 minuti | **sì** |
| Pezzo di modello | da 12 mila a decine di milioni | fino a qualche minuto | **sì**, se i dati stanno in circa 40 MB, e ogni memoria in 5 |
| Rete piccola intera, una immagine | 44 milioni | circa 7 minuti | **forse**: i suoi dati, circa 25 MB, ci stanno a fatica |
| Driver (comanda il chip da un computer) | pochi milioni (stima) | circa un minuto | **forse**: manca il collegamento |
| Driver con Linux acceso sul chip | 3,8 miliardi | quasi 10 ore | **no** |
| Modello da 8 miliardi di pesi | 1-4 milioni per parola | 9-36 secondi a parola | **no**: servono 8 GB |

Più 42 minuti di preparazione ogni volta che il chip cambia: conviene con tanti programmi sullo stesso chip.

## 2. Un altro motore, con il chip messo direttamente sulla FPGA?
**Adesso no.** Se il chip sta in **una** FPGA, con quel metodo fino a circa 11 milioni di porte, andrebbe circa 100 volte più veloce di noi, o di più. Ma lì c'è già **FireSim, gratuito, che gira su AWS**. È scomodo: potremmo vendere solo la comodità. Su più FPGA terrebbe chip più grandi dei nostri, forse a una velocità da pari a 3 volte la nostra (stima, mai provato), ma con ore di attesa a ogni modifica del chip.
- **Si riusa** il programma sul computer, il collegamento con i test e il confronto con Verilator. **Si butta** il grosso: il motore e il programma che prepara il chip.
- **Costa** 25-45 giorni, 270-1.200 € e 200-400 $ (stime).

I chip da un miliardo di porte non ci stanno in nessuno dei due modi: il nostro massimo stimato è 18-28 milioni, con 8 FPGA.

## 3. Che cosa manca
Per i test con firmware: 3-5 giorni, a prodotto finito. Per la direzione intera: 18-33 giorni e qualche prova a pagamento da 9-20 €, compresi il collegamento al driver (5-8 giorni) e la memoria esterna del chip (10-20), senza andare più veloci. Per vedere gli errori dentro il chip basta quello che è già nel piano (stime).

## 4. Chi paga oggi
- **Per provare il software** si pagano gli emulatori di Synopsys, Cadence e Siemens: da circa un milione di dollari a decine di milioni per i chip più grandi. Fanno circa un milione di cicli al secondo e per ogni test costano meno di noi (stime).
- **Per i test con VCS**, cento licenze sempre accese costano 0,3-2,2 milioni di dollari l'anno (stima).
- Di 80 aziende AI sappiamo che strumenti nominano: **58 un emulatore o un prototipo su FPGA**, 61 il lavoro che si fa con VCS o simili, 43 tutti e due.

Contro gli emulatori perdiamo. Contro VCS possiamo vincere, ma non è misurato.

## 5. C'è di meglio?
**Un'altra direzione che valga di più non l'ho trovata.** Quello che conta di più è scegliere il test giusto. Un test da 8 ore lanciato la mattina, **se** il motore va 5,5 volte VCS, al prezzo provvisorio di 23 $ l'ora (stime):

| Quanto lavora il banco oggi | Con il banco com'è | Se lo alleggeriamo di 4 volte (ipotesi) |
| --- | --- | --- |
| quasi niente: sul chip gira un programma | **47-49% in meno** | uguale |
| un quinto del tempo | 7-11% in meno | 43-46% in meno |
| metà del tempo, come nei pochi casi pubblici | spende la metà in più | 38-41% in meno |

- **Con il banco leggero il risparmio non dipende da nessuna ipotesi sul banco.** Per questo si parte da lì.
- 5,5 volte è il nostro obiettivo contro Verilator. Contro VCS non è misurato, e sui chip piccoli potremmo anche essere più lenti.
- Vale se un ingegnere aspetta il risultato. Lanciando a tutte le ore, nella prima riga si risparmia il 10-18%.

## Il motivo più forte contro questa scelta
**I test in cui il banco lavora poco sono anche i più facili da spostare su Verilator, che è gratis.** Ne abbiamo provati due di OpenTitan, un chip vero e pubblico: 3 e 14 minuti, contro circa 2 ore di VCS (che però controlla anche altre cose). Lì è difficile che qualcuno compri da noi. Ci servono test da almeno 4 ore di clienti che non possono passare a Verilator, e **di test così ne ho trovato uno solo che ci si avvicina**: 4,2 ore, sempre di OpenTitan. Quanto pesa il suo banco non lo so.

## Il fatto che la farebbe cambiare
**Con il prodotto in mano, almeno 3 dei primi 10 clienti dicono: "il mio pezzo sta in una FPGA, non ho un emulatore e FireSim non mi basta".** Allora si costruisce l'altro motore. Se invece il pezzo è più grande, o chiedono solo i cicli esatti, si costruisce la memoria esterna. La soglia di 3 l'ho scelta io.

Il criterio sui test invece cade se nessuno di loro ha test da almeno 4 ore con un programma sul chip che Verilator non può fare.
