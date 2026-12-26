# plan-eng-review: guasti nascosti dello scambio e programma host con la corsia (26/12/2026, sera)

gstack 1.114.1.0, commit ab58606, skill `plan-eng-review` intera, seguita a mano: script e Codex non installati. Oggetto: `../CONTROLLO-26-12-scambio-host.md`, ramo comune al commit 7a02d4fb7.

## Scope
- **Domanda di Mirco:** i due lavori possono partire adesso? Un verdetto per ciascuno. Da qui non si lancia niente.
- **Che cosa c'è già:** lo strumento che mette i 305 guasti nel circuito, le prove del core e dello scambio che li vedono tutti, il caricatore Python della corsia, la CL con la corsia accesa in simulazione, il programma host per il formato 4. Nessuno dei due riparte da zero.
- **Il minimo:** il primo solo cartelle nuove; il secondo due cartelle vere, `host-v4` e `runtime-host`.

| Controllo | Esito |
| --- | --- |
| premise-table | "I 106 non fanno danni": **falso per una parte**, provato su 4 (`probes/hidden_exchange.txt`). "Il rifiuto della corsia è in `check.c`": **solo a metà**, ferma prima `runtime-host/src/program.c` (`probes/lane_host.txt`). "Il circuito della corsia manca": non più, è su `claude/agenti` |
| already-done | nessuna cartella `exchange-hidden-faults` o `host-lane` in nessun ramo; la corsa di `small-cl` rifà i 305 con gli stessi programmi, non con altri |
| surface-check | nessun ramo aperto tocca `host-v4/` o `runtime-host/`; `2mzare` tocca `circuit_faults.py` e tre file del core |
| binding-decisions | file vietati da Mirco rispettati; 0 €; al massimo 8 macchine: i lavori partono con zero |
| numbers | 106 = 36 + 19 + 14 + 14 + 9 + 7 + 7, e 43 + 62 + 1, contati da `not_shown.txt` con un programma |
| deferred-asks | formato 6 e memorie già piene: hanno una risposta (dopo, `HM`) |
| pr-count | nessuna |

## Architecture
```
not_shown.txt (106) --> A classe, con una corsa --> B prova con una FPGA vera fra finte --> C elenco motivato --> innesto, dopo clock e small-cl
.fnxp.json + .fnxp.bin + .fnxc.bin --> runtime-host (nomi, impronte) --> host-v4 (K1-K13, parole, registro 21) --> porta --> CL con la corsia
```
- **[P1] (9/10) Lavoro 2: `runtime-host/` va nei permessi.** Senza, il thread si fermerebbe al primo giorno. Aggiunto, e detto a Mirco.
- **[P1] (9/10) Lavoro 1: la classe si decide sui valori, non sul primo segnale diverso.** Le prove del core si fermano anche per un ritardo innocuo. Messo fra le trappole.
- **[P1] (8/10) Lavoro 1: non promettere 106 su 106.** Un errore del bus su una FPGA vera non lo può provocare nessuno. La regola ha un'eccezione sola, con il motivo provato.
- **[P1] (8/10) Lavoro 1: cartella nuova, `not_shown.txt` e `circuit_faults.py` fermi.** Il primo lo usa la corsa di `small-cl`, il secondo lo cambia il ramo del clock.
- **[P2] (8/10) Lavoro 2: il file della corsia in un campo nuovo e facoltativo di `fnx_backend.h`.** Cambiare `program` romperebbe le prove di altre due cartelle.
- **[P2] (8/10) Lavoro 2: istruzioni ricche dopo.** Stesso file, ma senza circuito il caricatore si potrebbe provare solo contro sé stesso.
- **[P2] (7/10) Aspettare il clock per partire?** No. Per il lavoro 1 si fissa il commit; per il 2 si rifanno alla fine la mappa e un gruppo della CL.

## Code quality
Lavoro 1: i testi dei guasti si importano, non si copiano. Lavoro 2: numeri nuovi solo in `fnx_v4_map.h`, che è già l'unico posto; il caricatore Python resta il riferimento.

## Tests
| Lavoro | Rischio di passare senza provare niente | Prova |
| --- | --- | --- |
| 1 | guasto dichiarato innocuo perché i programmi sono pochi | prova fatta apposta per smentirlo, o "dubbio" |
| 1 | prova nuova che si ferma per un altro motivo | la stessa prova senza il suo ingrediente non lo vede più |
| 2 | corsia rimasta accesa dal programma di prima | con, senza, con, sulla stessa macchina |
| 2 | C e Python sbagliano insieme | la CL vera e lr10, che non passano dal Python |
| 2 | cambiato qualcosa per chi non ha la corsia | parole identiche a oggi |

## Performance
Lavoro 1: da 16 a 66 secondi per guasto sui programmi del core (misurato su 4). Lavoro 2: lr10 è una compilazione da 8 GB alla volta; 10.000 cicli sul modello.

## Failure modes
| Guasto | Prova | Messaggio | Silenzioso? |
| --- | --- | --- | --- |
| lunghezze della corsia non scritte per un programma senza | lavoro 2, prova 4 | nessuno, dal circuito | **sì, senza la prova** |
| programma con la corsia su macchina senza | lavoro 2, registro 21 | rifiuto | no |
| i guasti cambiano testo con il clock | lavoro 1, prova 6 | lo strumento si ferma | no |

## Lavori in parallelo
Due corsie, nessun file in comune.

## NOT in scope
Correggere il circuito; istruzioni più ricche; memorie già piene; rifare le registrazioni di `small-cl`; qualsiasi corsa su AWS.

## Decisioni aperte
Nessuna per partire. Più avanti, il circuito delle istruzioni più ricche: sì di Mirco, dopo il clock.

**Esito: pulito, 0 critici e 0 alti aperti. Lavoro 1 approvato, lavoro 2 approvato con `runtime-host/` fra i file permessi.** Segue il revisore esterno.
