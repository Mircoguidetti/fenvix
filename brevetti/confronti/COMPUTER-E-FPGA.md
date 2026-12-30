# Partire sui computer normali e correre sulle FPGA, confrontato con gli originali
30/12/2026. Privato, non va nel repository. Non è un parere legale. Riletti sull'originale: US 10885247 (VMware, attivo fino al 5/4/2039 secondo Google) e US 11853668 (Synopsys, attivo fino al 18/10/2041). Un revisore esterno ha confrontato tutto con gli originali: risposta confermata, regole 1 e 2 allargate.

## Risposta
**Due corse separate non bastano. Il passaggio dello stato fra computer e FPGA le rivendicazioni non lo chiedono, quindi toglierlo non toglie nessun passo.** Quello che chiedono è che il computer simuli il pezzo **mentre** si compila il circuito dello stesso pezzo, e che il circuito, appena pronto, vada sulla FPGA.

**Una forma vicina ne resta fuori:** una cosa dopo l'altra, mai insieme. Prima la corsa breve sui computer, poi la si ferma, e solo allora si comincia a preparare la FPGA.

## US 10885247, rivendicazioni 1, 8 e 15 (chiedono le stesse cose)
| Passo chiesto | Due corse separate, insieme nel tempo | Una dopo l'altra |
| --- | --- | --- |
| "the hardware design includes a plurality of components" | c'è | c'è |
| "sending the component to a hardware compiler and to one of a plurality of software engines" | c'è | c'è, in due momenti |
| "the one software engine simulates the component while the hardware compiler compiles the component for the one hardware engine" | **c'è: è il motivo per farlo** | **manca** |
| "upon completion of the compilation", "sending the compiled component to one of the hardware engines to be executed" | c'è. Non dice da quale ciclo riparte | c'è |
| "monitoring communication so that the one hardware engine can interact with other components in other hardware engines or software engines" | c'è se il chip è diviso su più FPGA, o se il banco di prova sta sul computer, e un nostro programma segue quello scambio. **Dubbio** solo con il chip intero in una FPGA, senza dialogo con altri pezzi | uguale |

- Nel testo non c'è scritto che lo stato del software passa al circuito. Lo descrivono altri tre brevetti della stessa famiglia (US 11003471, US 10990730, US 10997338), scaduti per tasse secondo Google.
- **Attenzione: vale anche se sulla FPGA va un programma e non un circuito.** Le parole "places and routes" e "bitstream for an FPGA" stanno solo in rivendicazioni dipendenti (la 2, la 4 e le gemelle). La 1 è più larga: "hardware compiler" potrebbe comprendere anche il nostro compilatore per i processori nella FPGA. Quindi mai far simulare un pezzo dai computer mentre si prepara il programma FPGA dello stesso pezzo.
- Nei brevetti che abbiamo letto non ho trovato un testo più vecchio che faccia già le due cose insieme: per ora non c'è una difesa.

## US 11853668, rivendicazioni 1, 7 e 16
**Tutte e due le forme sono fuori.** Mancano tre passi: far girare prima il chip su "FPGA overlays", compilare per prima la parte con il "critical timing path", e sostituirla mentre il resto gira ("concurrently executing a second place-and-route operation"). Regola: la FPGA riceve tutto il chip in una volta, mai a pezzi mentre gira.

## Regole per la forma "una dopo l'altra"
1. La corsa sui computer finisce, o viene fermata, prima che parta qualunque preparazione per la FPGA dello stesso chip, **o di un'altra sua versione che ha pezzi in comune**: il brevetto ragiona pezzo per pezzo.
2. Durante la preparazione, nessuna corsa sui computer di quel chip o di una sua versione, **nemmeno per rifare un tratto e cercare un errore**. Vale finché la FPGA non è pronta.
3. La FPGA parte da zero, con tutto il chip.

**Quanto costa:** la FPGA parte più tardi, della durata della corsa breve. Se preparare la FPGA prende ore, pochi minuti pesano poco. Se prende 3,6-4,5 minuti, come nel conto di `ripartenza/RISULTATI.md` (CALCOLATO), pesano molto.
**Punto debole:** un avversario può dire che fare le due cose in fila equivale a farle insieme. La rivendicazione dice "while", quindi la giudico una lettura forzata, non impossibile.
