# Revisione dell'innesto A (25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
**Verificato:** le modifiche 1, 2 e 3 sul ramo comune al commit 73e28dc2, con esperimenti dei revisori: circuiti a caso con e senza contenuto, programmi su disco, file rovinati, chi usa i file cambiati.
**NON verificato dai revisori:** le prove lunghe, che hanno il loro risultato in `INNESTO-A.md`; una FPGA vera.

Skill gstack: `review` completa (1.114.1.0, con `--all-specialists`: un solo lettore trasversale). Il revisore esterno è un'istanza nuova di Claude che riceve solo i file e la domanda.

| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | lettore trasversale + esterno | 0 | 1 | 1 | 4 | sotto |
| 2 | esterno, sulle correzioni e sul passaggio | 0 | 0 | 1 | 4 | **pulito**; i rilievi erano sul passaggio e su un programma di prova, corretti |
| 3 | esterno nuovo, sul commit pronto (con le impronte) e su queste note | 0 | 0 | 1 | 4 | **pulito**; rilievi tutti sulle note, corretti |
| 4 | esterno nuovo, sulle note corrette | 0 | 0 | 0 | 2 | **pulito**; due frasi rese più precise: quali prove sono state rifatte sul ramo comune di dopo, e su quale commit è girata una parte dello scambio |

**Giro 1**
- ALTO: senza le impronte nuove le prove di `cl-v4-exchange` e `cl-v4-clock` si fermano per tutti. Previsto dal piano: le impronte entrano nello stesso commit, dopo le prove.
- MEDIO: il codice scrive `isa` 101 e 102, ma il testo del contratto (`ISA.md` §8.1) era nella modifica 6, cioè nell'innesto B. **Corretto:** entra adesso, e dice che cosa c'è già e che cosa no.
- BASSO: `FNX-IR.md` diceva che il traduttore legge già questi file. Corretto.
- BASSO: `lane-compiler/sources.txt` era indietro, prima e dopo. Prove rifatte ed elenco riscritto.
- BASSO: la spiegazione di `compila_fpga` consigliava una divisione che con le immagini non va. Corretta la spiegazione.
- BASSO, **non corretto e scritto qui**: un programma 101 o 102 rovinato a mano, con chiavi della v4, dà un errore di Python invece di un messaggio quando si cambia l'immagine. Nessun compilatore scrive quel file, e non escono valori sbagliati.

**Giro 3**
- MEDIO: della corsia mancavano P1 e P5 su un chip intero, e P4, e la nota non lo diceva. **P1 e P5 fatte adesso su PicoRV32: passano.** P4 è scritta tra le cose non verificate, con il motivo, e nel passaggio per l'innesto B.
- BASSO, quattro: "righe" al posto di "errori" nella prova del compilatore; un comando del README che voleva una cartella; un rimando del passaggio alla nota sbagliata; la corsa di GitHub non citata. Corretti.
