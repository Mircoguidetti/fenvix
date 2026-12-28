# plan-eng-review sul piano del circuito della corsia (26/12/2026)

gstack, skill `plan-eng-review`, seguita a mano (gli script non sono installati). Oggetto: `../PIANO.md`. Modo: HOLD SCOPE.

## Step 0
- **Che cosa c'è già:** quasi tutto quello che giudica il circuito (interprete, 13 controlli, compilatore, banco). Manca il circuito che unisce.
- **Minimo che serve:** corsia con i suoi programmi, due incroci, quattro ritocchi ai file di oggi. Un core nuovo separato sarebbe un doppione di 1.500 righe.
- **Alternativa scartata:** incroci su misura del programma da subito. Una sintesi per ogni chip del cliente: contro il prodotto. Resta riserva.

## Architecture
```
programma (8 URAM) -> 8 teste -> banchi (LUTRAM) -> 8 ALU -> scrittura nei banchi
                                    ^                   |-> XSEND -> coda -> raccolta (core numero NX*NY)
   core: SEND -> incrocio 1 (Sc) ---+                   |-> SEND  -> incrocio 2 (Sc) -> arrivo del core, con la rete
```
- **[P1] Risposta dell'host.** Il ponte non aspetta un segnale: conta 7 cicli (`fnx4_cl.sv`, `RIT`). Una corsia che risponde dopo darebbe la lettura di prima, in silenzio. Nel piano: la corsia sta negli stessi 7 cicli, e `HR` = 1 obbligatorio.
- **[P1] Coda degli `XSEND` con L = 5 e Lf = 4.** Il valore deve essere in coda alla fine di s + L − 1 = s + 4, cioè nello stesso ciclo in cui la corsia finisce: non c'è posto per un registro in più. Va scritto dall'ultimo stadio, prima del registro d'uscita. Se il percorso è lungo, la scelta del posto si prepara un ciclo prima.
- **[P2] Pausa minima** in due posti: `fnx4_passo.sv` e banco. Il banco la prende dal contratto, non dall'RTL.
- **[P2] `LANE` = 0 deve restare identico:** la prova è la rete di Yosys, non solo le simulazioni.

## Tests
- T1 e T3 usano generatori diversi: il primo è fatto per rompere il contratto, il secondo scrive programmi veri. T2 serve perché i programmi a caso non riempiono 8 porte insieme.
- Ogni regola del §3 ha un guasto in T6.

## Performance
- Compilare la macchina con la corsia per ogni forma costa minuti: poche forme (al più 10), scelte agli estremi.

## Decisione
Si parte con il circuito e Yosys (deciso da Claude, da rivedere); il revisore esterno legge il piano intanto. 0 critici, 2 alti già nel piano, 2 medi.
