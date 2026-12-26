# Revisione gstack `review`, giro 3 del codice: guscio per reset asincrono e più orologi

Commit 0f798f6d contro `origin/claude/agenti`; guardato soprattutto 142b9a85.

## Esito: **NON PULITO** (0 critici, 1 alto, 0 medi, 0 bassi)
L'ultima correzione (tempo 0) ha aperto un buco nuovo: un impulso di reset si perde in silenzio in un banco C++ che non fa avanzare il tempo.

## Come è stata fatta
- Skill `review` di gstack. Nella copia installata c'è un solo specialista (`cross-cutting`). Non avevo lo strumento per lanciare altre istanze: la sua lista e il passaggio "avversario" li ho fatti io. **Quindi qui non c'è una seconda opinione indipendente.**
- Saltati: telemetria, aggiornamenti, `git fetch`, registro e cancello di gstack.
- Tutto in `/tmp/rev-gstack-3`. Repository non toccato.

## ALTO: impulso di reset perso senza messaggio
**Dove:** `lab/rtl-fpga/g1-g2/guscio_comune.cpp`, `fnxg_moves_change`, riga 278:
`if ((same & 1) && m.ticks && x.moved && x.kind != 'i' && !first)`
La parte `&& !first` è di 142b9a85.

**Perché:** `first` vuol dire "tempo 0 e un solo tick fatto". Il tempo 0 si legge con `$realtime == 0`. In un banco C++ che non chiama `timeInc` il tempo resta sempre 0, quindi `first` resta vero da dopo il primo tick fino al secondo. In quell'intervallo un reset dato e tolto non ferma più il guscio.

**Quando succede (servono tutte e tre):**
1. banco C++ che non fa avanzare il tempo;
2. reset dato e tolto fra il primo e il secondo tick attivo, senza fronti in mezzo;
3. registri di quel reset con valore iniziale uguale al valore di reset (tipo `r`).

**Prova 1**, un orologio, `ev.py`. Banco: un colpo di clock, `rst_n=0; eval; rst_n=1; eval;`, poi altri colpi. Guscio generato con opzioni normali e confronto acceso.
```
args ('0','1')  (tempo fermo)  rc 0 0  msg: none
                 chip          guscio
 reset off   q=00 s=01      q=00 s=01
 rise        q=05 s=02      q=0a s=07   <<<
 ...
 fall        q=14 s=23      q=19 s=37   <<<
args ('1','1')  (tempo che avanza): si ferma, "the asynchronous reset rst_n changes twice ..."
args ('0','2')  (impulso dopo il secondo tick, tempo fermo): si ferma
```
**Prova 2**, due orologi, reset attivo alto, `ev3.py`: stesso errore (`cb rise`: chip q=00 s=01, guscio q=05 s=06), rc 0, nessun messaggio.

**È nuovo:** `ev2.py ef9a3523` (il codice prima della correzione) con lo stesso banco si ferma con il messaggio giusto.

**Non è dichiarato, anzi il contrario:** `PIANO.md` dice "dopo il primo passo, un reset che torna al valore dell'ultimo campione senza un passo in mezzo è un impulso: si ferma". Lo dice anche il contratto §5 (riga 177).

**Le prove non lo vedono:** `prova_eval.py` dà tutto "ok" sul codice sbagliato. Nel suo chip `both` tutti e due i fronti sono tick, e il reset cambia al massimo una volta fra due tick.

**Correzione, provata su una copia:** togliere `&& !first` solo da quella riga (la riga sopra, quella della corsa, resta com'è).
- I casi ('0','1') e ('1','1') della prova 1 si fermano tutti e due.
- `prova_forms.py one_initial,one_initial_0,unread_eq,read_eq`: "4 forms, 0 wrong".
- Da aggiungere a `prova_eval.py`: un chip con un solo fronte usato e un impulso dopo il primo tick, con il tempo fermo.

**Voto:** il valore è sbagliato e non c'è messaggio, ma la forma è stretta, quindi ALTO e non CRITICO. Per la regola di gstack un valore sbagliato blocca comunque.

## Risposte alle domande
| Domanda | Risposta |
| --- | --- |
| Valore diverso senza messaggio? | **Sì**, il rilievo sopra |
| Ferma un banco giusto e comune? | Non trovato |
| Cambia il guscio di un chip a un orologio? | No sul solo chip che si genera (8 file identici a base2, senza `--backdoor`). Altri 2 chip rifiutati da tutti e due |
| Prove buone con codice sbagliato? | **Sì**, `prova_eval.py` |
| Buco nuovo dalle ultime correzioni? | **Sì**, dalla correzione del tempo 0. Nelle altre tre non ne ho trovati |

## Provato senza trovare errori
- **Array con reset asincrono:** 15 forme valide. Scrittura diretta, `typedef`, `always_comb` con copia, clock rinominato con un filo: ferme con il messaggio nuovo. Dentro task o funzioni, `generate`, struct, vettori impacchettati: ferme dal convertitore. Una sedicesima (`clr`) aveva un mio errore di sintassi e non conta. `reg [31:0]` scritto a pezzi e memoria senza reset nel blocco: il guscio si genera (lì non ho confrontato i valori).
- **Maschere con un orologio:** ingresso che arriva a un registro, a una scrittura di memoria o a un indirizzo di lettura: si ferma. Ingresso usato solo nelle uscite: passa, uguale al chip. Con e senza `--backdoor`.
- **Tempo 0 in SystemVerilog:** 23 banchi (clock che parte da 1, ingressi cambiati sul fronte, `#0`, `<=`, ingressi che dipendono dalle uscite): 18 uguali al chip fino in fondo, 5 fermi con un messaggio (4 con `#0`, uno perché cambia l'ingresso con `=` sul fronte a 10 ns). Il buco con `#0` in SystemVerilog non si apre: si ferma.
- **Reset a caso fra i fronti:** 2 chip con memorie, con e senza `--backdoor`, `-O0` e `-O3`: 785 e 786 istanti uguali.
- **`-Wall`:** `prova_wall.py` tutto "ok".

## Non provato
Rocket, PicoRV32, `async_fifo`, UVM, `rifai_*.sh`, `fuzz_multi.py`, `prova_faults.py`: lunghe, escluse dall'incarico. `-D` e rilettura veloce: solo letti. Il confronto con base2 con `--backdoor` sul chip che si genera non è finito nel tempo dato.

## Pre-Landing Review: 1 issue (1 critical per gstack, 0 informational)
- [CRITICAL] (10/10) `lab/rtl-fpga/g1-g2/guscio_comune.cpp:278`: impulso di reset perso con il tempo fermo
- Lettori che non hanno risposto: nessuno lanciato.
- Gate edits: `guscio_comune.cpp:278`, fermata allentata senza motivo (è il rilievo). Lo strumento di gstack non l'ho lanciato.

**NON PULITO**
