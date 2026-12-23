# gstack `plan-eng-review` 1.113.3.0 sul piano, giro 1 (23/12/2026)

**0 critici / 2 alti / 5 medi / 6 bassi. NON PULITO.** Eseguita da un'altra istanza di Claude. Rapporto accorciato da Claude: i rilievi ci sono tutti.

| | Rilievo | Prova | Esito |
| --- | --- | --- | --- |
| A1 | il caricamento non aspetta il trasporto vuoto (ISA §5.6) | RTL, 2 FPGA, 14 programmi: svuotato 14 su 14; reset con lotti in viaggio 1 su 14 | corretto, §6 |
| A2 | gruppi in coda dopo un ripristino: gli ingressi di un ciclo vanno in un altro, senza errore | modello: 110 programmi su 195 con stato diverso | corretto, §3 |
| M1 | l'errore di tempo scatta su una macchina sana (corsa ferma lunga, banco lento) | §5 del piano; 2^32 cicli sono 42,9 ore a 27,8 kHz | corretto, §5 punto 5 |
| M2 | i derivati di `genera_v4` non sono nel formato di ISA §8; ["k", costante] non ha larghezza | `concat` di 1 (4 bit) e k = 5 dà 13 o 261 | corretto, §6 e §8 |
| M3 | "senza convertirle" contro "un bit sopra la larghezza è un errore" | `svdpi.h` r. 106 | corretto, §3 |
| M4 | misure del core costruito non nominate | `carica4.controlla_misure` | corretto, §6 |
| M5 | un'uscita senza lotto non arriva al banco e il piano non lo dice | programma valido con un'uscita `muta` | corretto, §3 |
| B1 | uscite a j = 0: non hanno valore | 177 programmi su 199 | corretto, §3 |
| B2 | con V = 1 un programma che non regge un host reattivo non esiste | 1.496 su 1.496 | ramo tolto |
| B3 | condizioni e maschera senza funzione né controllo | ISA §2.6 | corretto, §3 |
| B4 | errore del banco al primo gruppo | §3 del piano | corretto, §3 |
| B5 | avvisi senza una via | ISA §8 | corretto, §3 |
| B6 | registro e memoria con lo stesso nome | il modello li accetta | corretto, §3 |

**Trovato giusto:** crediti a ciclo completo (1.496 programmi, 27.364 Vcycle, 1-3 FPGA, Q 1-3, tre tipi di coda: 0 blocchi, mai più di Q lotti tenuti); ripristino senza ricaricare; divisione delle corse; fine
corsa; stime. **Non controllato:** crediti sull'RTL, quanto rallentano, caricare un altro programma con lotti in viaggio, `CL.md`, PCIM, chip veri.
