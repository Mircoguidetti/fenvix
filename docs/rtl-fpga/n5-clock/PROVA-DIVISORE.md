# N5, passo 1: prova del divisore di clock contro Verilator (18/12/2026)

Richiesta: Mirco, 18/12 09:26 UTC ("si" sul compito N5 di `controllo-piano/CONTROLLO.md`, primo passo "la prova di
10 minuti sul caso del divisore di clock"). Costo 0 €. Nessun file del motore, del compilatore, dell'interprete,
del convertitore o della fase 3 toccato. Programmi in `lab/rtl-fpga/n5-clock/prova-divisore/`.

Etichette: MISURATO (misurato da noi), STIMATO (calcolo o giudizio nostro), RIPORTATO (fonte terza o altro file del
repo).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (programma):** Verilator 5.054 (installato con `lab/rtl-fpga/installa.sh`, commit `bbb60a4`) su due
  chip piccoli scritti apposta, 10.000 cicli ciascuno, ingressi casuali con seme fisso; il convertitore di oggi
  (`fase1/fnxir/converti.py`, non modificato) sugli stessi chip.
- **NON verificato:** un divisore dentro un design pubblico grande; divisori per 3 o più; clock generati da logica
  combinatoria (non da un registro). Il secondo modo del conto è la regola dello standard (sotto), non un secondo
  simulatore: Icarus non è installato.

## Caso 1: registro su un clock diviso (`div.v`)

`dv` cambia a ogni fronte di `clk` (divisore per 2); `a <= a + d` sta su `clk`; `b <= a` e `c <= d` stanno su
`posedge dv`. Due modelli a un clock solo, con `sale = dv passa da 0 a 1`:

- **V** (FNX-IR con un'abilitazione, come lo farebbe oggi il convertitore): `b_next = sale ? a_k : b`, cioè il valore
  di `a` a inizio ciclo;
- **N** (stato nuovo): `b_next = sale ? a_{k+1} : b`, cioè il valore di `a` dopo il fronte veloce.

| Seme | Cicli | Differenze su b, modello V | Differenze su b, modello N | Differenze su c (ingresso), V e N |
|---|---|---|---|---|
| 5 | 10.000 | 9.954 | 0 | 0 e 0 |
| 11 | 10.000 | 9.966 | 0 | 0 e 0 |
| 23 | 10.000 | 9.946 | 0 | 0 e 0 |

(MISURATO, `prova.py`, uscita in `risultato.txt`.)

Risultato: **il rilievo 3 della revisione (`controllo-piano/gstack/02-plan-eng-review.md`) è confermato con una
misura.** Un registro su un clock fatto da un registro del chip legge il valore **nuovo** del dominio veloce, non
quello di inizio ciclo: FNX-IR con una semplice abilitazione sbaglia quasi ogni ciclo in cui `b` cambia. Il modello N
è uguale a Verilator in tutti i 30.000 cicli. Gli ingressi del chip (`c <= d`) invece si leggono uguali nei due
modelli (0 differenze).

Secondo modo (RIPORTATO, IEEE 1800-2017 §4.4 e §4.5): le assegnazioni `<=` di `posedge clk` si fanno nella regione
NBA; il cambio di `dv` sveglia `posedge dv` nello stesso istante, dopo la regione NBA, quindi `b <= a` legge `a` già
aggiornato. È la stessa cosa che misura la prova.

Il convertitore di oggi si ferma, come previsto e senza risultato sbagliato (MISURATO):
`ERRORE: registro alla riga 16: il clock non è un ingresso del modulo (clock generato: non supportato in v0)`.

### Cosa vuol dire per N5

- Decisione già scritta nel piano (CONTROLLO.md N5): **nella v1 il convertitore ferma i clock generati dentro il
  chip con un messaggio.** La misura dice che è la scelta giusta: con un'abilitazione semplice il risultato sarebbe
  sbagliato.
- **Strada per una v2 (STIMATO, non fatta):** il modello N è esatto in questa prova. In FNX-IR si scrive copiando la
  logica che porta ai registri del dominio lento e facendola leggere i valori `next` dei registri veloci invece dei
  registri stessi (gli ingressi restano quelli del ciclo). Costo: la logica copiata si paga in istruzioni. Stima
  2-3 g più prove; da decidere solo se un chip che conta ha un divisore (resta fuori dalla v1, come da piano).

## Caso 2: reset asincrono fatto da un sincronizzatore (`rs.v`)

Il rilievo 3 diceva lo stesso anche per un reset asincrono fatto da registri del chip (sincronizzatore). Prova
aggiunta perché costa 5 minuti: `r1 <= arst; r2 <= r1` su `clk`; `x` ha `posedge clk or posedge r2` con valore di
reset 5; `y <= x`. Modello FNX-IR come lo fa oggi S8c-bis per una porta (lettura `mux(r2, 5, x)`, `next = mux(r2, 5,
dato)`), con `r2` letto a inizio ciclo.

Risultato (MISURATO, `prova_rs.py`, seme 7, 10.000 cicli, 492 cambi di `arst`, 5.267 cicli con `r2` alto):
**1 sola differenza, al ciclo 0**, poi uguale in tutti i cicli. Al ciclo 0 `r2` parte già alto dal valore
iniziale, quindi in Verilator non c'è un fronte di salita e `x` resta 0 fino al primo fronte di `clk`; il modello lo
vede subito a 5.

Quindi, diversamente dal clock diviso, **un reset asincrono preso direttamente da un registro del chip si traduce in
modo esatto** con lo schema di S8c-bis, tranne un limite: il registro del reset non deve partire già attivo dal suo
valore iniziale (al ciclo 0 manca il fronte). Il convertitore di oggi lo ferma (MISURATO: `reset asincrono non preso
direttamente da un ingresso di 1 bit ... (S8c-bis)`). Allargare il supporto a questo caso entra nel lavoro "reset
asincrono" di N5 (0,5 g), da passare da plan-eng-review prima del codice.

## Durata

Prova: circa 2 minuti di esecuzione (09:31-09:33 UTC, MISURATO dagli orari dei comandi), più la scrittura dei
programmi mentre Verilator si compilava; dentro i "circa 10 minuti" della stima. L'installazione degli strumenti (Verilator da sorgente) è a parte: circa 4 minuti (MISURATO).
