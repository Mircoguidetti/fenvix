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

**Non basta neanche quello (rilievo ALTO del revisore esterno, giro 2, rifatto da me):** se il registro del reset è
scritto con `=` (bloccante) e il reset passa da un filo (`controesempi/rsC.v`: `always @(posedge clk) r2 = r1;
wire rr = r2;`), Verilator fa leggere il valore nuovo di `r2` e lo schema sbaglia: 4.973, 5.578 e 4.913 differenze
su 10.000 cicli (semi 7, 11, 23; MISURATO, `controesempi/risultato_rsC.txt`; la stessa cosa con `<=` dà 0). Il MLIR
è uguale a quello con `<=`, e il controllo Q5 del convertitore di oggi (`bloccanti_letti_da_altri_blocchi`) guarda
solo i corpi dei blocchi, non i fili.

**Decisione per la v1 (cambiata dopo il giro 3):** il reset asincrono preso da un registro **resta fuori dalla v1**,
come oggi (S8c-bis: solo da una porta). In tre giri i revisori hanno trovato quattro modi diversi in cui una regola
"accetto il reset da registro se..." dà un risultato diverso da Verilator senza fermarsi: reset a catena (`g.v`),
registro del reset scritto con `=` e filo (`rsC.v`), ingresso del registro del reset fatto con `always @*` (`rsD.v`,
5.199 / 5.795 / 5.162 differenze, RIPORTATO dalla review gstack giro 3), registro del reset con reset da porta al
valore che non resetta (`rp.v`, 1.409 / 1.214 / 1.797, RIPORTATO dal revisore esterno giro 3). Una regola che si
aggira così non è sicura. Il convertitore di oggi ferma tutti e quattro per S8c-bis, perché il reset non viene da
una porta (MISURATO su `g.v`, `rsC.v`, `rsD.v` e `rp.v`). Il reset asincrono da porta (anche attivo basso, oggi fermato)
resta il lavoro "reset asincrono" di N5.

## Buco trovato nel convertitore di oggi (fuori da N5, ma da sistemare)

Il revisore esterno del giro 2 ha trovato che il controllo Q5 della v0 (`bloccanti_letti_da_altri_blocchi`, che
ferma una variabile scritta con `=` in un blocco con fronte e letta da un altro blocco con fronte) ha dei buchi,
senza reset e senza clock nuovi; i giri 3 e 4 ne hanno trovati altri. **Il convertitore di oggi accetta questi
design senza errore e il risultato è sbagliato in silenzio** (contro il contratto FNX-IR §5, "mai un risultato
sbagliato in silenzio"). In tutti `r1 <= a` e `r2 = r1` stanno su `clk`, e `r2` arriva a un altro registro così:

| File | Strada di `r2` | Differenze FNX-IR contro Verilator, semi 7 / 11 / 23 |
|---|---|---|
| `controesempi/q.v` | filo (`wire rr = r2`) | 5.061 / 5.092 / 5.006 |
| `controesempi/q2.v` | `always @*` | 5.061 / 5.092 / 5.006 |
| `controesempi/qf.v` | funzione che legge `r2` | 5.061 / 5.092 / 5.006 |
| `controesempi/qc.v` | porta di un sotto-modulo | 5.061 / 5.092 / 5.006 |
| `controesempi/qvf.v` | `r2 = r1` scritto dentro una `function void` chiamata dal blocco | 5.061 / 5.092 / 5.006 |

(MISURATO, `controesempi/misura_q5.sh`, uscita in `risultato_q5.txt`; ogni file anche nella variante con
`assign r_o = r1`, cioè senza `r2` su un filo verso l'uscita: stessi numeri, sempre accettato.)

**Questi sono i casi trovati finora, non un elenco completo.** Nei giri 2, 3 e 4 ogni giro ha trovato almeno un
buco nuovo (4 revisori su 8 in tutto): un controllo che elenca le forme una per una resta aggirabile.

Soluzione proposta (non ancora provata): rovesciare il controllo. Una variabile scritta con `=` dentro un blocco
con fronte, **direttamente o in una funzione o un task chiamati da lì**, si accetta solo se nessun'altra parte del
design la nomina (filo, altro blocco, funzione, porta); altrimenti la conversione si ferma. Si progetta con
plan-eng-review dentro N5 e si prova con i cinque file sopra nelle due varianti, più un generatore di casi a caso
che mescola le strade. Sui sorgenti di PicoRV32 il controllo rovesciato trova 0 casi (RIPORTATO, review gstack giri
3 e 4, e revisore esterno giro 4); Rocket passa dalla strada FIRRTL, che non ha `=` (RIPORTATO, review gstack giro 4).
Il convertitore passa a questo lavoro (CONTROLLO.md N5: "contratto del padrone FNX-IR (fase 1 chiusa: passa a questo
lavoro)"). Un controllo in più ferma solo design nuovi e non cambia il FNX-IR dei design già accettati: da
verificare rifacendo i test della fase 1 e confrontando i `.fnx` di PicoRV32 prima e dopo. **Piano B** se non si
riesce a renderlo sicuro: fermare ogni `=` su una variabile che sopravvive al blocco, scritto dentro un blocco con
fronte direttamente o in una funzione o un task chiamati da lì (più severo, da misurare quanti design veri ferma).

## Durata

Prova: circa 2 minuti di esecuzione (09:31-09:33 UTC, MISURATO dagli orari dei comandi), più la scrittura dei
programmi mentre Verilator si compilava; dentro i "circa 10 minuti" della stima. L'installazione degli strumenti (Verilator da sorgente) è a parte: circa 4 minuti (MISURATO).

## Revisioni

- Giro 1: skill gstack `review` (full, `--all-specialists`, eseguita a mano da un'altra istanza di Claude; script
  gstack assenti, specialisti fatti in fila): **pulito**, 0 critici, 0 alti, 1 medio (divisore con `=`), 2 bassi
  (`CONTROLLO.md` N5 non aggiornato; etichetta in `risultato.txt`) — `gstack/01-review-prova.md`.
  Revisore esterno (istanza di Claude nuova, solo file e domanda): **non pulito**, 1 alto (reset a catena), 1 medio
  (lo standard non dice quello che avevo scritto), 1 basso (etichetta in `risultato.txt`) —
  `gstack/02-revisore-esterno-prova.md`. Corretti qui sopra, tranne `CONTROLLO.md`: è un file del thread del
  controllo del piano e non lo cambio io. Le sue frasi su N5 (r. 283-284: "legge il valore nuovo secondo
  SystemVerilog" e "STIMATO dalla regola dello standard, non provato con Verilator") sono superate da questo file:
  lo standard lascia libero l'ordine e Verilator dà il valore nuovo o quello vecchio secondo come è scritto il
  divisore.
- Giro 2: skill gstack `review` (full, `--all-specialists`, a mano): **pulito**, 1 basso (la frase "Tutti corretti"
  con `CONTROLLO.md` ancora vecchio, corretta qui sopra) — `gstack/03-review-prova-giro2.md`. Revisore esterno nuovo:
  **non pulito**, 1 alto (registro del reset scritto con `=` e filo, `rsC.v`), più il buco di Q5 nella v0 (`q.v`,
  senza voto perché fuori dal documento) — `gstack/04-revisore-esterno-prova-giro2.md`. Corretti qui sopra.
- Giro 3: skill gstack `review` (a mano): **non pulito**, 1 alto (`always @*`, `rsD.v` e `q2.v`), 1 medio (frase
  "il convertitore di oggi ferma tutti questi casi" finita sotto `q.v`), 1 basso (righe di `CONTROLLO.md`) —
  `gstack/05-review-prova-giro3.md`. Revisore esterno nuovo: **non pulito**, 2 alti (`rp.v`; funzione, `always @*` e
  porta che aggirano anche la soluzione per Q5), 1 basso (stessa frase del medio) —
  `gstack/06-revisore-esterno-prova-giro3.md`. Corretti: tolta la regola del reset da registro dalla v1, soluzione di
  Q5 rovesciata, frase e righe sistemate.
- Giro 4: skill gstack `review` (a mano): **pulito**, 2 medi (`qc.v` era una copia di `q2.v`; i file avevano tutti
  `r2` su un filo verso l'uscita, quindi non distinguevano un controllo sui soli fili), 2 bassi (`rs.v` citato al
  posto di `g.v`; "letta da un altro blocco con fronte") — `gstack/07-review-prova-giro4.md`. Revisore esterno nuovo:
  **non pulito**, 1 alto (`qvf.v`, scrittura dentro una funzione), 1 medio (`qc.v`), 1 basso (righe di
  `CONTROLLO.md`: dice 284-285; controllato con `grep -n`, sono 283-284, lasciato) —
  `gstack/08-revisore-esterno-prova-giro4.md`. Corretti: `qc.v` sostituito con un sotto-modulo vero, `qvf.v`
  aggiunto, varianti con `r_o = r1` misurate, tabella dichiarata non completa, frasi sistemate.
- Giro 5: skill gstack `review` (a mano): **pulito**, 3 bassi (frase "in quattro giri ogni revisore"; `misura_q5.sh`
  cancellava una cartella fissa e scriveva "ACCETTATO" anche con una misura fallita, successo davvero con due
  misure lanciate insieme; piano B senza "funzione o task") — `gstack/09-review-prova-giro5.md`. Revisore esterno
  nuovo: **pulito**, 1 basso (la stessa frase) — `gstack/10-revisore-esterno-prova-giro5.md`. Corretti: frase,
  cartella nuova a ogni avvio ed errore esplicito con uscita diversa da 0, piano B.
- Rilettura delle correzioni del giro 5 (skill gstack `review` a mano, `gstack/11-rilettura-giro5.md`): **pulito**,
  1 medio (`misura_q5.sh` scriveva "FERMATO" e usciva con 0 anche se il convertitore si rompeva). Corretto: lo script
  legge il codice di uscita del convertitore (0 = convertito, altro = ERRORE con uscita 1, tranne il rifiuto) e a misura riuscita
  cancella la sua cartella. La parte "revisore esterno" di quel rapporto l'ha fatta la stessa istanza: non conta,
  il revisore esterno nuovo è nel rapporto 12.
- Revisore esterno nuovo sulla rilettura (`gstack/12-revisore-esterno-rilettura.md`): **pulito**, 1 medio (convertitore
  mancante: python3 esce con 2 e lo script scriveva "FERMATO"), 1 basso (strumento esterno rotto scritto "FERMATO").
  Corretto: "FERMATO" solo con codice 2, riga `ERRORE:` del convertitore e senza "è fallito" (strumento esterno
  fallito); controllo che il convertitore esista. Questa correzione la rilegge il revisore del passo successivo.
