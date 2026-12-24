# Misura di Verilator su lr10: come si lancia (24/12/2026)

Il sì di Mirco: 24/12/2026, 14:47 UTC, una misura sola su AMD (c8a.16xlarge), circa 12 €, massimo 22,39 € (STIMATI, IVA compresa).

**Quando:** quando puoi tornare al computer dopo 35 minuti e poi dopo 2-3 ore. Si lancia da AWS CloudShell, regione us-east-1 (Virginia).

**1. Lancio, una volta sola.** Se lo incolli di nuovo dopo la raccolta, parte e si paga una seconda misura. Resta sulla pagina finché scrive "CORSA PARTITA" (al più 15 minuti di attesa):
```
export FNX_SHA=6adb4a37369f023122abb330884ad3a803e834e7 FNX_TIPO=c8a.16xlarge; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/verilator-lr10/aws/launch.sh | bash
```

**2. Raccolta, tutte le volte che serve.** Può metterci 10 minuti: resta sulla pagina finché dice che cosa fare. Se la misura è in corso la lascia andare e dice quando rilanciarlo. Se è finita, o non è mai partita, spegne la macchina e stampa le righe da incollare in chat:
```
export FNX_SHA=6adb4a37369f023122abb330884ad3a803e834e7; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/verilator-lr10/aws/collect.sh | bash
```

| Tempo dal lancio | Che cosa fare |
| --- | --- |
| 35 minuti | raccolta, prima volta: se la preparazione è fallita spegne subito, e si pagano circa 2-3 € invece di tutte le ore |
| da 2 ore in poi | raccolta: la misura dura 2-3 ore (STIMATO) |
| 4 ore e 50 | ultima ora utile per raccogliere con calma |
| 5 ore e 30 | la macchina si cancella da sola |

Gli orari precisi, in ora italiana, li scrive il comando di lancio.

**Se raccogli tardi:** finita la misura, la macchina resta accesa e costa circa 3,90 € l'ora finché non la raccogli. Dopo 5 ore e mezza si cancella da sola: la spesa resta entro i 22,39 € stimati, ma i risultati si possono perdere e la misura andrebbe rifatta, con un altro sì. La raccolta va lanciata lo stesso: prova a salvare quello che resta e cancella l'allarme.

**Se il lancio dice ERRORE:** o non ha acceso niente, o ha già spento da solo la macchina, o scrive che cosa fare. In ogni caso incolla il testo in chat e non rilanciare.
