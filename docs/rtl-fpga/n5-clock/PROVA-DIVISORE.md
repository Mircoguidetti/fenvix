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
- **Verificato dai revisori (giro 1, rifatto da me):** la variante con il divisore scritto con `=` (bloccante) e il
  controesempio del reset a catena (`controesempi/`); il revisore esterno ha simulato `div.v` anche con arcilator
  (CIRCT 1.165), un secondo simulatore.
- **NON verificato:** un divisore dentro un design pubblico grande; divisori per 3 o più; clock generati da logica
  combinatoria (non da un registro); il testo pubblicato di IEEE 1800 (a pagamento): per lo standard i revisori hanno
  letto la bozza Accellera e un articolo (fonti sotto).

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
misura, e il problema è più grande di quanto diceva.** Con questo `div.v` Verilator fa leggere a `b` il valore
**nuovo** di `a`: FNX-IR con una semplice abilitazione sbaglia quasi ogni ciclo in cui `b` cambia; il modello N è
uguale a Verilator in tutti i 30.000 cicli. Gli ingressi del chip (`c <= d`) si leggono uguali nei due modelli.

Ma non esiste una sola risposta giusta (rilievi del giro 1, provati):

| Variante | Simulatore | Modello uguale | Fonte |
|---|---|---|---|
| `div.v`, divisore con `<=` | Verilator 5.054 | N (0 differenze su 3 semi) | MISURATO, `risultato.txt` |
| `div.v`, divisore con `<=` | arcilator (CIRCT 1.165) | V (0 differenze; N ne ha 9.954, 9.966, 9.946) | RIPORTATO, revisore esterno giro 1 |
| `controesempi/div_bloccante.v`, divisore con `=` | Verilator 5.054 | V (0 differenze; N ne ha 9.954, 9.966, 9.946) | MISURATO, `controesempi/risultato_bloccante.txt` |

Il MLIR che riceve il convertitore è lo stesso per `<=` e `=` (RIPORTATO, review gstack giro 1): dal MLIR non si
può sapere quale dei due modelli vale.

Standard (RIPORTATO dai revisori, bozza Accellera
https://accellera.org/images/eda/sv-ec/att-3961/Event_Scheduling_20070108.pdf e https://arxiv.org/pdf/2502.19348
§5.1.4): gli eventi della regione attiva si eseguono in un ordine qualsiasi, quindi `posedge dv` può leggere `a`
vecchio o nuovo. È una corsa: lo standard permette tutti e due i risultati. Correggo quello che avevo scritto prima
("dopo la regione NBA, quindi legge `a` già aggiornato"): era sbagliato.

Il convertitore di oggi si ferma, come previsto e senza risultato sbagliato (MISURATO):
`ERRORE: registro alla riga 16: il clock non è un ingresso del modulo (clock generato: non supportato in v0)`.

### Cosa vuol dire per N5

- Decisione già scritta nel piano (CONTROLLO.md N5): **nella v1 il convertitore ferma i clock generati dentro il
  chip con un messaggio.** La misura dice che è la scelta giusta: il risultato dipende da come è scritto il divisore
  e dal simulatore, e il convertitore non lo vede.
- **Strada per una v2 (STIMATO, non fatta, non sicura):** scegliere fra V e N guardando nell'albero di Verilator
  (`--json-only`, che il convertitore legge già) se il registro del clock è scritto con `<=` o con `=`, poi per N
  copiare la logica dei registri lenti facendola leggere i `next` dei registri veloci. Darebbe il risultato di
  Verilator, non uno "giusto" per lo standard. Non entra nella v1; da stimare solo se un chip che conta ha un
  divisore.

## Caso 2: reset asincrono fatto da un sincronizzatore (`rs.v`)

Il rilievo 3 diceva lo stesso anche per un reset asincrono fatto da registri del chip (sincronizzatore). Prova
aggiunta perché costa 5 minuti: `r1 <= arst; r2 <= r1` su `clk`; `x` ha `posedge clk or posedge r2` con valore di
reset 5; `y <= x`. Modello FNX-IR come lo fa oggi S8c-bis per una porta (lettura `mux(r2, 5, x)`, `next = mux(r2, 5,
dato)`), con `r2` letto a inizio ciclo.

Risultato (MISURATO, `prova_rs.py`, seme 7, 10.000 cicli, 492 cambi di `arst`, 5.267 cicli con `r2` alto):
**1 sola differenza, al ciclo 0**, poi uguale in tutti i cicli. Al ciclo 0 `r2` parte già alto dal valore
iniziale, quindi in Verilator non c'è un fronte di salita e `x` resta 0 fino al primo fronte di `clk`; il modello lo
vede subito a 5.

Quindi in questo caso (il registro del reset `r2` è un registro normale, senza reset asincrono suo) lo schema di
S8c-bis dà lo stesso risultato di Verilator, tranne il ciclo 0 quando il registro del reset parte già attivo.

**Non vale in generale (rilievo ALTO del revisore esterno, giro 1, rifatto da me):** se il registro che fa da reset
ha a sua volta un reset asincrono da un altro registro del chip, può fare un impulso 0→1→0 dentro lo stesso istante
(`controesempi/g.v`: `x` ha il reset da `r2`, `w` ha il reset da `x`). Verilator resetta `w`, lo schema no:
1.904, 1.146 e 1.505 differenze su 10.000 cicli (semi 7, 11, 23; MISURATO, `controesempi/risultato_g.txt`). Il
sincronizzatore di reset classico (asserzione asincrona dalla porta) dà invece 0 differenze (RIPORTATO, review gstack
e revisore esterno giro 1).

Regola da portare nel progetto di N5 (da passare da plan-eng-review prima del codice): reset asincrono preso da un
registro accettato solo se quel registro sta su un clock che arriva da fuori, non ha reset asincrono oppure ce l'ha
da una porta, e non parte già attivo; ogni altra forma ferma la conversione con un messaggio. Il convertitore di oggi
ferma tutti questi casi (MISURATO: `reset asincrono non preso direttamente da un ingresso di 1 bit ... (S8c-bis)`).

## Durata

Prova: circa 2 minuti di esecuzione (09:31-09:33 UTC, MISURATO dagli orari dei comandi), più la scrittura dei
programmi mentre Verilator si compilava; dentro i "circa 10 minuti" della stima. L'installazione degli strumenti (Verilator da sorgente) è a parte: circa 4 minuti (MISURATO).

## Revisioni

- Giro 1: skill gstack `review` (full, `--all-specialists`, eseguita a mano da un'altra istanza di Claude; script
  gstack assenti, specialisti fatti in fila): **pulito**, 0 critici, 0 alti, 1 medio (divisore con `=`), 2 bassi
  (`CONTROLLO.md` N5 non aggiornato; etichetta in `risultato.txt`) — `gstack/01-review-prova.md`.
  Revisore esterno (istanza di Claude nuova, solo file e domanda): **non pulito**, 1 alto (reset a catena), 1 medio
  (lo standard non dice quello che avevo scritto), 1 basso (etichetta in `risultato.txt`) —
  `gstack/02-revisore-esterno-prova.md`. Tutti corretti qui sopra. `CONTROLLO.md` è un file del thread del
  controllo del piano: non lo cambio io; la frase su N5 "(STIMATO dalla regola dello standard, non provato con
  Verilator)" è superata da questo file.
