# Misura di Verilator su lr10: come si lancia (25/12/2026)

**MISURA GIÀ FATTA IL 25/12: non lanciare niente.** I risultati sono in `RISULTATI-MISURA.md`. Il sì di Mirco era per una misura sola. Il resto del foglio resta com'era.

**Se hai già lanciato i comandi vecchi (quelli del 24/12), non lanciare questi:** salta il comando 1. Per raccogliere usa il comando che ti ha stampato il lancio oppure il 2 qui sotto: vanno bene tutti e due (con il 2 può comparire "ALTRA CORSA": è normale).

Il sì di Mirco: 24/12/2026, 14:47 UTC, una misura sola su AMD (c8a.16xlarge), circa 12 €, massimo 22,39 € (STIMATI, IVA compresa).

**Che cosa cambia dal 24/12:** alla fine Verilator esegue anche il programma che fa lavorare tutti i 97 core. In più circa 20 minuti e 1,20 €, quindi circa 12,90 €; il massimo resta 22,39 € (STIMATI). Il numero di prima si misura allo stesso modo e si stampa prima.

**Quando:** quando puoi tornare al computer dopo 35 minuti e poi dopo 2 ore e 20 - 3 ore e mezza. Si lancia da AWS CloudShell, regione us-east-1 (Virginia).

**1. Lancio, una volta sola.** Se una misura c'è già stata, anche con i comandi vecchi, scrive FERMO e non accende niente. Resta sulla pagina finché scrive "CORSA PARTITA" o si ferma: di solito meno di 15 minuti, al più circa 25 (STIMATO):
```
export FNX_SHA=27726365fa2165f489280f535af5e4881f98bce7 FNX_TIPO=c8a.16xlarge; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/verilator-lr10/aws/launch.sh | bash
```

**2. Raccolta, tutte le volte che serve.** Può metterci 10 minuti: resta sulla pagina finché dice che cosa fare. Se la misura è in corso la lascia andare e dice quando rilanciarlo. Se è finita, o non è mai partita, spegne la macchina e stampa le righe da incollare in chat:
```
export FNX_SHA=27726365fa2165f489280f535af5e4881f98bce7; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/verilator-lr10/aws/collect.sh | bash
```

| Tempo dal lancio | Che cosa fare |
| --- | --- |
| 35 minuti | raccolta, prima volta: se la preparazione è fallita spegne subito, e si pagano circa 2-3 € invece di tutte le ore |
| da 2 ore e 20 in poi | raccolta: la misura dura da 2 ore e 20 a 3 ore e mezza (STIMATO) |
| 4 ore e 50 | orario limite per raccogliere: dopo restano solo 40 minuti |
| 5 ore e 30 | la macchina si cancella da sola |

Gli orari precisi, in ora italiana, li scrive il comando di lancio.

**Se raccogli tardi:** finita la misura, la macchina resta accesa e costa circa 3,90 € l'ora finché non la raccogli. Dopo 5 ore e mezza si cancella da sola: la spesa resta entro i 22,39 € stimati, ma i risultati si possono perdere e la misura andrebbe rifatta, con un altro sì. La raccolta va lanciata lo stesso: prova a salvare quello che resta e cancella l'allarme.

**Se il lancio dice FERMO:** se non hai ancora raccolto, lancia il comando di raccolta che ti stampa: la macchina può essere accesa e costare. Se hai già raccolto, incolla il testo in chat.

**Se il lancio dice ERRORE:** o non ha acceso niente, o ha già spento da solo la macchina, o scrive che cosa fare. In ogni caso incolla il testo in chat e non rilanciare. Lo stesso se si ferma senza scrivere "CORSA PARTITA", FERMO o ERRORE.

## Per Claude: come si riparte dopo un FERMO
Il blocco è il file `machine.txt` (o `unknown.txt`, se AWS non ha detto com'è finita l'accensione) nella cartella `fnx-vl-…` di CloudShell: resta anche se la misura è fallita subito. Una seconda misura è una seconda spesa: serve un sì nuovo di Mirco. Solo dopo, il comando 1 finisce con `| FNX_ANCORA=si bash` al posto di `| bash`; mai dentro `export`, perché varrebbe anche per i lanci dopo. Il file non si cancella. Il blocco vale solo dalla stessa regione di CloudShell (us-east-1), e i comandi del 24/12 non ce l'hanno.
