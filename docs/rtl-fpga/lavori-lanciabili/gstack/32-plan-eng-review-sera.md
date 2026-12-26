# plan-eng-review: che cosa può partire la sera del 25/12/2026

gstack 1.114.1.0, commit ab58606, skill `plan-eng-review` intera, seguita a mano: script e Codex non installati. Oggetto: `../CONTROLLO-25-12-sera.md`, ramo comune al commit df25dcc4.

## Scope
- **Domanda:** reset asincrono e più orologi (RA), banchi pubblici (U5), scomodità di `genera.py`, o altro. Non si lancia niente da qui.
- **Che cosa c'è già:** contratto FNX-IR v2, `abbassa.py`, guscio di prova di N5 con 25 forme misurate, `genera_fast.py`, i tre banchi pubblici che girano in Verilator, i 128 guasti di `uvm-attach`. Nessun lavoro riparte da zero.
- **Il minimo:** un lavoro solo tocca file veri, quelli del guscio. L'altro sta in cartelle nuove.

| Controllo | Esito |
| --- | --- |
| premise-table | "U5 aspetta RA": vero, ma non basta: due chip su tre li rifiuta il convertitore di oggi. "Servono copie riscritte": falso, provato con il traduttore nuovo (`regfile` dentro l'involucro che c'è già) |
| already-done | nessuna cartella `multi-clock-wrapper` o `uvm-ring-sum` in nessun ramo |
| surface-check | percorsi e testi: `check_paths.py` |
| binding-decisions | niente forma del motore, A3 e spese fermi, cartelle dell'altro account, idee per il motore non assegnate: rispettate |
| numbers | 6.878 operazioni e i due rifiuti: rifatti qui. 24 guasti su 128, 25 forme: dai fogli dei lavori |
| deferred-asks | il reset corto: ricontrollate le tre condizioni, una manca |
| pr-count | nessuna |

## Architecture
```
registri UVM (fatto) --> RA (lavoro 1) --+
traduttore, 18ª lettura --> chiuso ------+--> U5 --> campagna UVM
                                         +--> R2 --> GC
memorie grandi (altro account) --> programma.py, nomi.cpp liberi; reset corto
uvm-attach (fatto) --> somma per anello (lavoro 2) --> UVM su FPGA
```
- **[P1] (9/10) RA parte dal testo FNX-IR v2**, non dal Verilog: lo scrivono sia `converti2.py` sia il traduttore nuovo. Alternativa scartata, aspettare il traduttore: RA non ne ha bisogno, e senza RA dopo il traduttore non si va avanti.
- **[P1] (9/10) Due file del guscio contesi** con l'innesto delle memorie grandi, `programma.py` e `nomi.cpp`. RA li lascia stare fino all'innesto. Alternativa scartata, aspettare: il grosso di RA è in `genera.py`, che nessuno cambia.
- **[P1] (8/10) Le due scomodità dentro RA**, per prime. Alternativa scartata, un thread a parte: stesso file, stesse 4 ore di prove, due innesti in fila.
- **[P2] (8/10) U5 adesso con il traduttore di oggi:** scartato. A ogni correzione le prove valgono solo per il commit provato.
- **[P2] (7/10) Somma per anello adesso:** serve solo con UVM su FPGA, a febbraio o dopo. Parte lo stesso, per la regola 3: non costa, non tocca nessuno e non dipende dalla forma del motore.

## Code quality
Una sola strada per un orologio e per più orologi in `genera.py`: la prova 6 (guscio uguale byte per byte) impedisce di cambiare di nascosto quella di oggi.

## Tests
| Lavoro | Rischio di passare senza provare niente | Prova |
| --- | --- | --- |
| RA | confronto solo ai fronti: un reset letto tardi passa | confronto a ogni istante, reset fra due fronti |
| RA | Rocket con la copia a reset sincrono | si usa l'originale |
| RA | forme fermate prima, accettate adesso | le 12 fermate di N5 rifatte |
| somma | somma che non vede due parole scambiate | guasto apposta, e l'elenco di quello che non può vedere |
| somma | falsi allarmi spenti allargando il controllo | 40 corse uguali a prima, più i guasti |

## Performance
RA: prove finali oltre 4 ore, una volta sola se le scomodità sono dentro. Somma: il margine del 4× con 22 agenti è già in bilico, la prova 5 lo misura.

## Failure modes
| Guasto | Prova | Messaggio | Silenzioso? |
| --- | --- | --- | --- |
| Convertitore che sbaglia una forma rara | confronto a caso, prova 4 | sì | no, se il confronto resta acceso |
| Impulso di reset fra due fronti | forme di N5 | fermata | no |
| Innesto delle memorie grandi mentre RA lavora | due file lasciati stare | conflitto di git | no |
| Somma con falsi allarmi a una fermata | prova 4 | errore del collegamento | no |

## Lavori in parallelo
Due corsie separate: `g1-g2` e `multi-clock-wrapper`; `uvm-ring-sum`. Nessun file in comune.

## NOT in scope
U5, R2, GC, reset corto, D1, P2, A3, sintesi, idee per il motore: nella tabella delle attese, con il motivo.

## Decisioni aperte
Nessuna blocca i due lavori. A Mirco restano P2 e la decisione sulle idee per il motore.

## Esito
Scope tenuto. Architecture: 5 punti decisi. Tests: 5 rischi con la loro prova. Failure modes: 0 silenziosi scoperti. Outside voice: `33-revisore-esterno-sera.md`.
