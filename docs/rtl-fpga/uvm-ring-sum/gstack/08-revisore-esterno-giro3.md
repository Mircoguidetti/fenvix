# Revisione esterna: somma sugli anelli dei pacchetti UVM (commit d07750a6)

**Esito: NON PULITO.** CRITICI 0, ALTI 1, MEDI 3, BASSI 0.

Percorsi: `lab/` = `/tmp/ua/rev4/lab/rtl-fpga/uvm-ring-sum/`, prove in `/tmp/ua/rv_h/`. Repository non toccato.

## 1. ALTO: un chip che sbaglia fa ancora partire un falso allarme del collegamento
**Dove:** `pk_attach.cpp:296` (`request <= event`), con `mixture` a riga 193; `rtl/pk_ring_sum.sv:70,75`. Frase falsa: `PIANO.md:27`, "corretto dopo il giro 2: era un falso allarme".

**Che cosa succede.** Il chip ha già sbagliato (errore 8 del bus) e le risposte vengono registrate in ritardo. Se la richiesta nuova che copre un posto finisce **nello stesso ciclo** in cui viene registrata la risposta vecchia di quel posto:
- la logica somma la richiesta vecchia (`stored` è ancora il valore di prima);
- il lettore trova la richiesta nuova, con ciclo uguale a quello della risposta;
- `request <= event` è vero, il posto risulta occupato, quindi non è considerato un "misto" e parte l'allarme.

**Controesempio** (logica e lettore veri; cambiata solo la storia della modalità 4 in `/tmp/ua/rv_h/a/sum_test.cpp`):
1. richiesta 0: numero 0, 1 battuta; richiesta 1: numero 1, 8 battute; richieste 2-8: numeri 2-8, 1 battuta; richiesta 9: ancora numero 0, 8 battute. La risposta del posto 1 viene registrata 7 risposte dopo.
2. il chip smette di prendere risposte e fa altre 55 richieste, fino ad avere usato 65 posti;
3. la richiesta che copre il posto 1 finisce nel ciclo in cui il chip prende l'ultima battuta contata per il posto 1.

Nessun errore `CAPACITY`, nessun guasto del collegamento messo.
```
$ OFF=0 a/out/sum_test 4 1 3000 0
FALSE ALARM at cycle 122: u_logic/u_mem/event: the records read up to cycle 122 do not have the sum of the ring
```
Con la richiesta un po' prima (`OFF=-1`) o un po' dopo (`OFF=1`) l'allarme non parte: conta solo il ciclo uguale. (Quelle due corse finiscono `BAD` solo perché la modalità 4 pretende un bus abbandonato.)

**Quanto è raro:** con traffico a caso non è uscito in 6 corse della modalità 3 da 1,5 milioni di cicli (semi 101-106). Serve la stessa famiglia di casi della modalità 4, con un ciclo preciso.

**Effetto:** `UVM_FATAL [LINK]` dà al collegamento la colpa di un errore del chip. È la garanzia che il piano dichiara corretta.

**Rimedio provato:** `request < event` al posto di `request <= event` a riga 296. Dentro `mixture` conta solo dopo un errore del chip, quindi con un chip buono non cambia niente. Con la stessa storia:
```
$ OFF=0 fx/out/sum_test 4 1 3000 0
RINGS u_logic/u_mem/ not checked any more from cycle 122: a place used again before its answer, after answers that the chip got wrong
GOOD mode 4 seed 1 ...
```
Ho provato la correzione solo su questa storia, non sul resto delle prove. Va aggiunta la storia "stesso ciclo" a `sum_test`, e a `sum_mutants.sh` l'errore `<` -> `<=`.

## 2. MEDIO: `sum_test` resta verde anche se la difesa dei bus non ferma più niente
**Dove:** `sum_test.cpp:416` (`else if (said) x.said++`); `sum_all.sh` e `sum_mutants.sh` non guardano quel numero.

Un guasto che finisce solo come riga nel log è contato come "detto, dopo risposte sbagliate del chip" e non fa mai fallire la prova, **nemmeno se il chip non ha sbagliato niente**.

**Prova, due errori messi apposta:**
- `m1`: riga 202, `if (g.mixed)` -> `if (a < 2)`. Sui bus una somma sbagliata non ferma mai la corsa.
- `m2`: riga 193, tolto `g.out_of_step &&`. Il dubbio vale anche con un chip buono.
```
$ m1/out/sum_test 0 1 60000 3000        (modalità 0: solo messaggi buoni)
GOOD mode 0 seed 1: ... 0 stops with an error ...
  FAULT one wrong bit | tried 191 | seen 89 | said, after wrong answers of the chip 18 | ... MISSED 0
  FAULT the sum itself, one bit | tried 209 | seen 165 | said ... 44 | ... MISSED 0
exit 0
```
`m2`, stessa corsa: `GOOD`, exit 0, "said" 5 su "one wrong bit". Tutte e due escono con 0 anche nelle modalità 1, 2 e 3 (seme 1). Con `sum_all.sh` (200000 cicli, 3000 guasti, 2 semi), dopo avere corretto il rilievo 3:

| Programma | corse buone | exit | guasti finiti solo nel log |
| --- | --- | --- | --- |
| consegnato | 9 di 9 | 0 | 24 |
| `m1` | 9 di 9 | 0 | 1.161 |
| `m2` | 9 di 9 | 0 | 332 |

**Effetto:** `sum_test` non prova la frase "In ogni altro caso resta `UVM_FATAL [LINK]`" (`PIANO.md:27`). Il codice di oggi quella parte la fa bene: il difetto è della prova. `link_faults.sh` ha guasti anche su `u_mem`, quindi potrebbe accorgersi di `m1`; non l'ho lanciato.

**Rimedio:** `said` è ammesso solo se `out_of_step` era già vero **senza il guasto** (`agents_after`); altrimenti è `missed`. Mettere `m1` e `m2` in `sum_mutants.sh`.

## 3. MEDIO: il controllo "almeno 20 guasti per tipo" confronta testi, non numeri
**Dove:** `sum_all.sh:12`, `if (x[2] < 20)`. Dopo `sub()`, `x[2]` è un testo: "1289" risulta minore di "20", e "5" no.
```
$ printf '  FAULT x | tried 5 | ...\n  FAULT y | tried 1289 | ...\n  FAULT z | tried 0 | ...\n' | awk '<la stessa riga>'
few faults:  FAULT y
few faults:  FAULT z
```
Il tipo provato 5 volte passa, quello provato 1.289 volte viene bocciato.

**Effetto, nei due versi:**
- passa quando deve fallire: un tipo provato da 3 a 9 volte è accettato;
- fallisce quando deve passare: il programma consegnato, con `sum_all.sh /tmp/ua/sums2/sum_test OUT 200000 3000 2`, dà "good runs: 9 of 9" ma **exit 1**, con 12 righe "few faults" su tipi provati più di 1.200 volte.

**Rimedio provato:** `if (x[2] + 0 < 20)`. Stesso comando: exit 0.

## 4. MEDIO: il limite scritto in `PIANO.md:51` è più stretto di quello vero
**Frase:** "un guasto del collegamento che cade proprio su un posto riusato si vede solo come riga nel log".

**Perché non è così.** `mixture` guarda il posto e i cicli **già letti dal collegamento**. Dopo un errore 7 o 8, anche in una fermata molto più tardi e senza posti riusati, basta che il guasto tocchi quei bit perché il lettore creda a un posto riusato. Da lì quel bus non si controlla più, e i guasti dopo non danno nemmeno una riga.

**Prova** (`/tmp/ua/rv_h/l/`, un bit sbagliato nel posto dell'evento o nel ciclo della richiesta, solo in fermate **senza** posti riusati, `mixed` falso):

| Modalità | guasti messi | FATAL | solo riga nel log, pacchetti diversi a UVM | dopo: un bit di dati sbagliato sullo stesso bus | arrivato a UVM senza FATAL |
| --- | --- | --- | --- | --- | --- |
| 1 | 41.538 | 6.986 | 28.618 | 28.618 | 28.618 |
| 2 | 132.412 | 21.802 | 91.775 | 91.775 | 91.775 |

Negli altri casi UVM riceve gli stessi pacchetti. Nella modalità 3 il caso non è capitato.

**Effetto:** dopo un solo errore 7 o 8, un guasto su un posto qualunque può spegnere il controllo di quel bus fino alla fine. Non è un risultato sbagliato in silenzio, perché UVM ha già dato l'errore del chip: per questo è medio.

**Rimedio:** scrivere il limite vero in §5 ("dopo un errore 7 o 8 un guasto su quel bus può vedersi solo come riga nel log, e da lì quel bus non è più protetto"). In alternativa far dire alla logica, con un bit di stato, se un posto è stato coperto prima della sua risposta.

## Che cosa ho provato a rompere senza riuscirci
- **Garanzie della sezione 1:** `check_sum.py` tutto OK. Rilette a mano: parole scambiate, 64 bit di fila, due bit lontani, somma rovinata, anello scambiato dall'inizio. Nessun controesempio.
- **Anelli dei core:** messaggi più lunghi di 8 parole, messaggi che non lasciano pacchetto, campi che cambiano a metà, anello pieno. Letti nel codice, nessun falso allarme trovato.
- **`CAPACITY`:** nelle storie provate la riga nel log arriva prima del confronto, senza falso allarme.
- **Numeri del piano:** rifatti con il convertitore contro la logica di base: +314, +1.178 e +3.194 operazioni, +4, +28 e +84 registri, +2 memorie. Tornano.

**Non provato:** le corse UVM con il motore (128 guasti, 3x3, costo) e `sum_mutants.sh`, per non occupare i processori. I file esclusi dall'incarico non li ho letti.

## Verdetto
**NON PULITO.** CRITICI 0, ALTI 1, MEDI 3, BASSI 0.
