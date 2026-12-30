# Motore nuovo: che cosa non deve avere
30/12/2026. Non è un parere legale. Mirco ha scelto di fermare le forme coperte alla lettera e cambiare forma.

## Si fermano
- Motore v4 e corsia.
- Ripartenza a programma (idea I, `ripartenza/velocita/ibm/codice/`).
- Direttore veloce a programma (idea K).
Non si cancella niente: restano come archivio e per i confronti.

## I tre brevetti che li coprono alla lettera
| Brevetto | Fino a | Passi che ci coprono | Che cosa deve mancare nella forma nuova |
| --- | --- | --- | --- |
| US 8516454, 1 | 15/6/2030 | operazioni con dipendenze, messe in più file, eseguite insieme da più processori con "software code" | niente processori che eseguono un programma diviso in più file. Una fila sola su un processore solo è fuori |
| US 9954530, 1, 9, 15 | 16/6/2033 | circuiti che cambiano operazione, con un generatore e un contatore | nessun contatore che sceglie la configurazione, nessun gruppo che cambia operazione a turno |
| US 9276572, 1, 16 | circa 8/9/2028 | circuito configurabile, più configurazioni in memoria, "a set of latches" in mezzo | nessuna configurazione letta da una memoria e tenuta in un registro durante la corsa |

## Che cosa ne segue
- **Nella mia lettura, cambiare i dettagli del motore a programma non basta.** Ogni motore con più processori che eseguono insieme un programma con dipendenze ricade nella 1 di US 8516454, fino al 15/6/2030.
- **La strada che toglie tutti e tre i passi insieme** è il chip del cliente come circuito vero nella FPGA: nessun programma, nessun uso a turno. Il prezzo è noto: la preparazione è lenta, quindi la ripartenza veloce va risolta in un altro modo.
- Quella strada ha comunque i suoi brevetti vivi: nessun compilatore che cerca pezzi uguali (R1, US 11221864, fino all'1/7/2040), niente numeri o puntatori per ritrovare i dati (R41) e niente segnali ricavati al contrario (R19, US 12730949, fino al 6/7/2045), regole del taglio (R12, R13, R39). Il pezzo cambiato messo in software accanto al circuito pronto è già buttato (idea B, US 12321675).
- **Non verificato:** se esiste una forma che tiene insieme velocità, ripartenza veloce e distanza dai brevetti.

Regole complete: `../verdetti/VERDETTI.md`, elenco R1-R44. Ogni forma nuova va confrontata con gli originali prima di scrivere codice.
