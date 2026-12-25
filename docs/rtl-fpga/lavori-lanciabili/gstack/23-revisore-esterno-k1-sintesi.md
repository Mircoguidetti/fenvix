# Revisori esterni: K1 chiuso e prossima sintesi (25/12/2026)

Ogni volta un'altra istanza di Claude, nuova, con solo i file e la domanda. Oggetto: `../CONTROLLO-25-12-k1-sintesi.md`.

## Giro 1 (0 / 1 / 5 / 3)
Verificati dal revisore: aspettare, la scelta di 324 core, costi, clock, spazio, 210 MHz esatti, nessun ramo che cambia il core.

| Grado | Problema | Correzione |
| --- | --- | --- |
| **Alto** | taglia con 16.384 parole: con la memoria in 1 core su 4 il compilatore ne usa 32.768 (`dividi4.py`), e lr10 non ci starebbe. La sintesi non sarebbe valsa per lr10 | 32.768 parole, cartella per Vivado rifatta con quella taglia |
| Medio | "Mirco può lanciare Verilator quando vuole": i comandi stanno cambiando | meglio aspettare i nuovi, una versione sola |
| Medio | nella tabella mancavano passaggio lento, generatore rifiutato, tempo o memoria finiti; clock dei core ambiguo | aggiunti e definito |
| Medio | coda da 128 con poco margine: Rocket ha già usato 100 posti | si parte da 256, misurata: 85,6 % di LUT |
| Medio | cambio d'ordine rispetto al piano non detto | scritto, con il conto delle sintesi |
| Medio | la prova 1 passava anche se il caricatore rifiuta troppo | conteggi, picchi calcolati a parte, guasto apposta |
| Bassi | 210 MHz senza margine; 11 % che era 10,5 %; guida di AWS sulla memoria del server | corretti |

## Giro 2 (0 / 0 / 2 / 3, pulito)
| Grado | Problema | Correzione |
| --- | --- | --- |
| Medio | la prova 2 chiede i programmi che mandano i dati presto, ma il compilatore è su un altro ramo, non nominato | ramo, commit e opzione scritti; se lr10 non si conta, la coda resta da 512 |
| Medio | l'innesto si coordinava solo con l'orologio, non con quello delle memorie da file | mai insieme, scritto in tutti e due i documenti |
| Bassi | solo la stima più bassa delle LUT; il circuito da correggere va riprovato con un'altra sintesi; file veri non elencati | corretti |
