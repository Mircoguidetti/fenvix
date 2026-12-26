# plan-eng-review: che cosa si è sbloccato qui il 26/12/2026

gstack 1.114.1.0, commit ab58606, skill `plan-eng-review` intera, seguita a mano: script e Codex non installati. Oggetto: `../CONTROLLO-26-12-sera-uvm.md`, ramo comune al commit 507759ff.

## Scope
- **Domanda:** che cosa può partire dopo i quattro lavori chiusi oggi. Non si lancia niente da qui. `../CONTROLLO-26-12.md` non si rifà.
- **Che cosa c'è già:** `uvm-attach`, `uvm-ring-sum`, `multi-fpga`, il guscio con più orologi, `run_v4.cpp` sul ramo jg0mhu. Nessun lavoro riparte da zero.
- **Il minimo:** due lavori in cartelle nuove; uno solo tocca file veri, quelli del guscio e una funzione del modello.

| Controllo | Esito |
| --- | --- |
| premise-table | "lr10 con i pacchetti vuole macchine GitHub": **non più**, lr10 si compila nel container. "U5 si è sbloccato con il guscio": **falso**, manca il traduttore. "Scrivere una memoria aspetta il guscio e le memorie grandi": vero, ci sono tutti e due |
| already-done | nessuna cartella `uvm-lr10`, `uvm-light-stops`, `uvm-memory-write` in nessun ramo |
| surface-check | provato: il compilatore nuovo accetta chip e pacchetti insieme, senza e con la corsia (`probes/pl_packets_new_compiler.txt`) |
| binding-decisions | lavori 1, 2, 3 e corsia all'altro account; nessuna spesa; niente in `core-v4/` e `lane-circuit/`: rispettate |
| numbers | soglie 10,72 e 10,65 µs, 2.681 / 2.661 / 2.465 / 2.447 cicli, tabella del paragrafo 2: rifatti con la formula di `cost4.py` |
| deferred-asks | reset corto (nel lavoro dell'altro account), memoria che perde il reset asincrono (provata sul traduttore nuovo), proposta di `reactive-bench`: ognuna ha una risposta |
| pr-count | nessuna |

## Architecture
```
uvm-attach + uvm-ring-sum + multi-fpga --> 1. pacchetti su lr10 --> quanto pesa la logica --> guscio su FPGA, risposte nella FPGA
uvm-ring-sum --> 2. UVM più leggero --> margine sul 4x
guscio con più orologi + memorie grandi --> 3. memorie per nome
traduttore chiuso --> R2 --> U5
```
- **[P1] (9/10) Il lavoro 1 in due pezzi, prima i soli cicli.** Dà la risposta sulla velocità in un giorno, e la corsa intera viene dopo. Alternativa scartata, tutto insieme: tre giorni prima di sapere se il 4× regge.
- **[P1] (9/10) Il lavoro 1 può farlo due volte qualcuno:** è scritto nel foglio e nella tabella dell'altro account. Si chiede a Mirco prima di partire. È gratis, ma sono 3-6 giorni doppi.
- **[P1] (8/10) Letture anticipate:** 127 sul chip a 6 core con il compilatore nuovo. UVM scrive memorie a motore fermo: è il punto dove un valore sbagliato passerebbe. Messo fra le trappole dei lavori 1 e 3, con una prova.
- **[P2] (8/10) Lavoro 2 adesso o dopo il numero del lavoro 1:** adesso. Non dipende dalla forma del motore, e con il 15% stimato il margine è 0,05-0,13 µs.
- **[P2] (8/10) Memorie per nome e reset iniziale in un lavoro solo:** stessi file, stesse 4 ore di prove. Due lavori vorrebbero dire due innesti in fila.
- **[P2] (7/10) Risposte dentro la FPGA:** la direzione è confermata, il lavoro no. Senza guscio su FPGA non si può provare dove conta, e nessun cliente ha ancora detto quali risposte gli servono.

## Code quality
Lavoro 3: `fnxm_scrivi_m` si aggiunge e non cambia le funzioni di oggi. Lavoro 2: `pk_attach.cpp` si copia, quello di `uvm-ring-sum` resta la base delle misure.

## Tests
| Lavoro | Rischio di passare senza provare niente | Prova |
| --- | --- | --- |
| 1 | il compilatore toglie registri che UVM legge, e i cicli sembrano pochi | confronto con 0 agenti compilato nello stesso modo; ogni nome mancante ferma tutto |
| 1 | programma provato solo da stati a caso | corsa intera contro Verilator |
| 2 | tempo guadagnato togliendo controlli | i 223 guasti rifatti |
| 2 | guadagno preso dal rumore | vecchio e nuovo alternati, soglia del 15% scritta prima |
| 3 | memoria scritta ma già letta in anticipo | prova apposta sulle memorie anticipate |
| 3 | forme fermate prima, accettate adesso | le altre fermate rifatte |

## Performance
lr10 si compila uno alla volta: 8 GB. Il lavoro 1 ha 4 numeri di agenti, 2 forme, 3 semi: 24 compilazioni da circa 37 minuti, 15 ore di macchina. Se servono meno, si tengono 0 e 22 agenti e si dice.

## Failure modes
| Guasto | Prova | Messaggio | Silenzioso? |
| --- | --- | --- | --- |
| UVM scrive una memoria già letta in anticipo | trappola dei lavori 1 e 3 | da mettere | no, se la prova c'è |
| Due account sullo stesso lavoro | domanda a Mirco | – | no |
| `motore.cpp` cambiato da due | si guardano i rami prima | conflitto di git | no |

## Lavori in parallelo
Tre corsie, nessun file in comune.

## NOT in scope
U5, R2, innesto C, istruzioni ricche intere, risposte nella FPGA, orologi con rapporto qualsiasi, D1, D2, P2, sintesi: nella tabella delle attese, con il motivo.

## Decisioni aperte
Una: quale account fa il lavoro 1.

## Esito
Scope tenuto. Architecture: 6 punti decisi. Tests: 6 rischi con la loro prova. Outside voice: `36-revisore-esterno-26-12-uvm.md`.
