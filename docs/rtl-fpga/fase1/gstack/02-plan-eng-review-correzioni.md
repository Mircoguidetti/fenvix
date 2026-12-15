# gstack plan-eng-review: correzioni dopo il revisore esterno, giro 1

- Skill: gstack `plan-eng-review` (stessa installazione), bersaglio: le parti modificate di `PROGETTO-fase1.md`
  (correzioni G1-G5). Decisioni: "deciso da Claude, da rivedere".
- Revisore esterno, giro 1 (altra istanza di Claude, solo file e domanda): **NON PULITO**, 0 CRITICO, 1 ALTO,
  3 MEDIO, 1 BASSO.

## Difesa prima di accettare (CLAUDE.md, sezione Revisori)

| Rilievo | Voto | Difesa cercata | Esito |
|---|---|---|---|
| R1 memorie con maschera (Rocket DCache) | ALTO | la forma unica `firreg(mux(c, inject(r,i,v), r))` copre PicoRV32 ma non le scritture a byte di firtool; il revisore lo ha provato con firtool (catena di `inject` annidati e `array_get` su un array intermedio) | accettato |
| R2 `memr` come sorgente | MEDIO | in PicoRV32 l'indirizzo è `comb.sub(31, decoded_rs1)`: la lettura dipende da logica | accettato |
| R3 verso dell'indice | MEDIO | rifatto da me: `reg [7:0] m [0:3]` → `comb.sub(3, a)`, `reg [7:0] n [3:0]` → indice diretto | accettato |
| R4 reset asincrono | MEDIO | circt-verilog trasforma il reset sincrono in `mux` (verificato), ma `isAsync` resta | accettato |
| R5 clock del debug di Rocket | BASSO | dipende dalla cima scelta: si decide in S8 | accettato come nota |

## Sezione 1. Architettura (sulle correzioni)

- G1: lista ordinata di scritture ricavata dall'albero mux/inject. Forma alternativa: campo maschera in `memw` + più
  forme riconosciute. Scelta: la lista di scritture, perché una sola regola ricorsiva copre maschere, scritture
  multiple e scritture senza condizione (`seq.firreg(inject(n, a, d))`, verificato) senza aggiungere campi al formato.
  Per l'hardware della fase 3 una scrittura a byte resta una lettura + scrittura: costo da misurare in fase 2.
- G2: memoria = sorgente, `memr` = operazione con dipendenza dall'indirizzo.
- G3: verso dell'indice nella mappa dei nomi, letto da VPI sul lato Verilator.
- G4: reset sincrono → `mux`; asincrono → errore in v0.
- G5: clock del debug: S8.

## Sezione 2. Qualità

La traduzione dell'albero (G1) è ricorsiva: limite di profondità e cache per nodo (un `array_get` su un intermedio
può ripetere lo stesso sotto-albero). Rimedio: memorizzazione per (nodo, indirizzo).

## Sezione 3. Test

Test aggiunti al piano: memoria con maschera scritta da firtool (il file di prova del revisore); memoria crescente e
decrescente; scrittura senza condizione; reset sincrono; reset asincrono → errore.

## Sezione 4. Prestazioni

Le letture su array intermedi diventano catene di `mux` lunghe quanto le scritture nello stesso ciclo (2 per una parola
a 2 byte nel test del revisore): costo lineare, accettabile.

## Completion summary

Scope accepted as-is. Rilievi: 5 dal revisore + 1 di qualità (memorizzazione), tutti accettati. Unresolved: 0.
Le correzioni ripassano da un revisore nuovo (giro 2).
