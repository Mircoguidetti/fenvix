> **Ottava lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `012eea47`. Ogni rilievo critico e alto è stato rifatto da chi scrive il codice, ed era vero. 1 corretto (256 registri con 4 byte da 53,5 a circa 2 s); 2 corretto: l'esito guarda se l'avviso parla proprio delle uscite; da 3 a 9 scritti nella sezione 3 del piano. I circuiti sono in `casi/round12/pass8/reviewer_c/`.

NON PULITO: 0 CRITICI, 1 ALTO, 1 MEDIO, 7 BASSI

| n. | voto | che cosa | dove |
|---|---|---|---|
| 1 | ALTO | Il tempo cresce circa con il cubo del numero di processi che scrivono la stessa tabella: un banco di 256 registri con i byte enable costa 53,5 s di calcolo per una sola traduzione (178 s nel giudice), uno di 512 registri 687 s | `netlist.py:899`, `check_order` |
| 2 | MEDIO | Il giudice perde una differenza "senza avviso" già vista, se poi il modello del cliente non finisce mai: scrive "due risposte" grazie a un NOTE che parla d'altro. Si vede solo se il traduttore ha già un altro difetto | `check.py`, `compared()`, `without()` |
| 3 | BASSO | `.next()` e `.prev()` su un enum con valori grandi: fermata non scritta nel piano | `ASSOCSEL is not supported` |
| 4 | BASSO | `for (e = e.first; ; e = e.next)` con uscita `break`: fermata non scritta nel piano | `too many steps` |
| 5 | BASSO | `wand` / `wor`: fermata non scritta, con un messaggio che non dice la causa | `driven by 2 processes` |
| 6 | BASSO | primitive (UDP) con memoria: come il 5 | `driven by 2 processes` |
| 7 | BASSO | `$strobe`: fermata non scritta (il piano nomina solo `$monitor`) | `ALWAYSPOSTPONED is not supported` |
| 8 | BASSO | streaming verso una tabella: fermata non scritta | `CVTPACKEDTOARRAY` |
| 9 | BASSO | il piano (riga 144) dice "Un `specparam` si traduce", ma `specparam S = 3` letto in un'espressione si ferma | `constant 3.0 is not a number of two values` |

Nessun valore sbagliato in silenzio trovato.

## 1. ALTO: tempo che cresce circa con il cubo dei processi su una tabella

**Circuito** `findings/big/y_regb.sv`: banco di 256 registri da 32 bit, un `always_ff` per ogni byte (1.024 processi). È la forma normale di un banco di registri con byte enable scritto con `generate`.

```
logic [31:0] r[256];
for(genvar i=0;i<256;i++) for(genvar b=0;b<4;b++)
  always_ff @(posedge clk or negedge rst_n) if(!rst_n) r[i][8*b+:8]<=0; else if(we&&a==i&&be[b]) r[i][8*b+:8]<=d[8*b+:8];
```

**Comando** `python3 tools/tr.py findings/big/y_regb.sv` (con `tools/env.sh` caricato). Sono secondi di processore di `netlist.translate`, non di orologio, quindi gli altri lavori sulla macchina pesano poco.

| registri | processi | codice di oggi | con la correzione provata |
|---|---|---|---|
| 64 | 256 | 1,3 s | 0,5 s |
| 128 | 512 | 7,3 s | 1,7 s |
| 256 | 1.024 | 53,5 s | 7,6 s |
| 512 | 2.048 | 687 s | non misurato (non finito in 95 s di orologio) |

- **Giudice intero** su `y_regb.sv` (`tools/judge_slow.py`, secondi di orologio, macchina condivisa): con il limite di 60 s la prima prova scade. La seconda, con 240 s, finisce dopo circa altri 178 s (237,7 in tutto) e dà 0 differenze. Con la correzione: 31,7 s in tutto, stesse 0 differenze.
- **Secondo circuito** `findings/big/y_life32.sv` (gioco della vita 32 x 32, un processo per cella, tabella `logic [31:0] g[32]`): 46,6 s di orologio oggi, 4,9 s di processore con la correzione. Lo stesso circuito su un vettore solo (`y_lifep32.sv`) costa già oggi 5,1 s di processore.

**Causa.** Per ogni coppia di processi `(p, q)` la riga 899 rifà `any(v in o.runner.unordered for o in self.owners[v])`, cioè un giro su tutti i processi. La risposta non dipende dalla coppia. Il profilo con 256 processi conta 16,8 milioni di passi in quella riga.

**Perché non è già scritto.** Il piano (riga 49) dichiara 4.000 istanze in 32 s, 8.000 in 62 s e una tabella 128 x 128 con un processo per riga in 17 s. Lì i processi per tabella sono 128; il caso con più processi per riga non c'è. La riga viene dal commit `b4113c57`, non dall'ultimo diff.

**Correzione provata** (copia in `fix/`, il resto è uguale): calcolare la risposta una volta sola, prima dei due cicli.

```
in_source_order = self.shape(v).dims and not any(v in o.runner.unordered for o in self.owners[v])
for a, p in enumerate(ps):
    for q in ps[a + 1:]:
        if in_source_order and not {id(p), id(q)} & (self.early | self.unsure): continue
```

Con la correzione il giudice dà 0 differenze sui banchi da 64, 128 e 256 registri; quello da 256 ha gli stessi 258 registri e 11.282 operazioni di oggi. Non ho provato la correzione sui casi noti. Resta una crescita con il quadrato.

## 2. MEDIO: il giudice perde una differenza già vista

**Come l'ho provato.** Il traduttore di oggi non sbaglia su questi circuiti. Per provare il giudice gli ho tolto apposta un NOTE (`tools/forget.py`), come se il traduttore avesse un difetto. `both.sv` è `alone.sv` più un ciclo `while` che non c'entra e che non fa mai finire il modello del cliente.

```
python3 tools/forget.py findings/j/alone.sv findings/j/both.sv
alone.sv  unwarned     DIFFERENZA tick 1: output y: ours 0x0, Verilator 0x7d ... (199 in all)
both.sv   two answers  the model of Verilator that a customer has never ends ...; NOTE ... life-post ...: t.r
```

**Perché è sbagliato.** La differenza su `y` e `z` c'è ancora e nessun NOTE la spiega (il NOTE rimasto parla di `t.r`). `unwarned` fa fallire una corsa, `two answers` no.

**Causa.** In `without()` il primo `so_far` sceglie `two answers` se c'è un NOTE qualunque, senza chiedere a `net.explained`. Le differenze trovate prima del blocco non vengono mandate, perché `outputs_only` le dà solo alla fine.

**Perché MEDIO e non ALTO.** La tabella dei voti mette ad ALTO un giudice che scusa un valore sbagliato. Qui però servono insieme un difetto del traduttore che non ho trovato, un modello che non finisce e un NOTE su altro. Chi legge può alzare il voto; il primo rilievo basta comunque per "NON PULITO".

**Correzione.** Mandare con `so_far` ogni differenza appena la si vede, con l'esito deciso da `net.explained`, e non lasciare che un esito provvisorio migliore ne copra uno peggiore. Lo stesso vale fra una scelta di clock e la successiva: lì l'ho solo letto nel codice, non provato.

## 3-9. BASSI: fermate non scritte nella sezione 3 del piano

Tutte si fermano con un messaggio: nessuna dà un valore sbagliato. **Comando** per tutte: `tools/r` con il percorso assoluto del file.

| n. | circuito | risposta |
|---|---|---|
| 3 | `findings/a/e2.sv` | `line 4: ASSOCSEL is not supported` |
| 4 | `findings/a/e1.sv` | `line 6: too many steps, or a loop whose number of rounds is not constant` |
| 5 | `findings/a/w1.sv` | `t.x1: bits 0 to 2 are driven by 2 processes` |
| 6 | `findings/a/u1.sv` | `t.g.q: bits 0 to 0 are driven by 2 processes` |
| 7 | `findings/a/strobe.sv` | `line 1: process ALWAYSPOSTPONED is not supported` |
| 8 | `findings/a/st1.sv` | `line 3: array made by a CVTPACKEDTOARRAY` |
| 9 | `findings/g/a5.sv` | `line 3: constant 3.0 is not a number of two values` |

- **Voto.** Sono forme legali ma poco comuni nel codice da sintesi, per questo BASSO.
- **Correzione.** Scriverle nella sezione 3. Per 5 e 6 dire nel messaggio "wand/wor" e "primitiva con memoria". Per 9 correggere la frase del piano oppure accettare un numero reale che è intero. `$strobe` si può ignorare come `$display`.

## Cose viste che non conto come rilievi

- Un vettore con un processo per bit cresce con il quadrato: 1.024 bit 4,0 s, 2.048 bit 15,8 s, 4.096 bit oltre 60 s di orologio (`findings/big/x_gates*.sv`).
- `findings/c/a8.sv` (asserzioni con `disable iff` e un'azione che scrive un registro) si ferma se i clock sono scelti da soli e passa con `clk=2`. Le asserzioni comuni con `disable iff` passano (`findings/w/`, 3 circuiti).

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- Circa 155 circuiti scritti a mano (cartelle di `findings/` tranne `gt*`), quasi tutti giudicati anche contro `-O0`; di alcuni di quelli in `big/` ho misurato solo il tempo. Combinano pacchetti, interfacce, unioni, enum, funzioni statiche, latch, clock fermati, scambiati e divisi, due clock, memorie, asserzioni, tabelle a colonne e unità di calcolo. Nessun valore diverso senza NOTE.
- Circa 700 circuiti a caso da tre generatori miei (`tools/gt.py` circa 310, `gt2.py` circa 350-400, `gt3.py` circa 23): 0 diversi, 0 senza avviso. Le corse di `gt` e `gt2` le ho fermate io prima della fine.
- Su tre circuiti con `=` seguito dalla lettura di un filo (`findings/x/a1`, `a3`, `a6`) ho confrontato 7 modi di compilare Verilator: il nostro valore è quello dei modelli pubblici e di `-O0`, gli altri differiscono e il NOTE nomina il filo giusto.
- Documenti: i conti delle righe, i 4.757 casi noti e i 73 generatori sono veri. Letti lo script e il flusso di GitHub e `tot.py`: nessun difetto trovato.

**NON verificato**
- La lista intera dei casi noti e le corse lunghe (vietate in questa lettura), l'esame chiuso di ChiBench (mai aperto).
- La correzione del rilievo 1 sui casi noti e sul banco da 512 registri; quella del rilievo 2 non l'ho scritta.
- La perdita di un esito fra due scelte di clock (rilievo 2): solo letta nel codice.
- I tempi su una macchina libera: qui lavoravano anche altri due lettori.
