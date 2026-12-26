# Revisione gstack `plan-eng-review` del piano RA (versione 1)

Oggetto: `docs/rtl-fpga/multi-clock-wrapper/PIANO.md`. Data: 25/12/2026.
**Esito: NON pulito. 1 CRITICO, 2 ALTI, 4 MEDI, 2 BASSI.** L'idea del piano regge: i difetti si correggono nel piano, senza cambiare strada.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con prove eseguite** (Verilator 5.054, circt 1.165, file di prova in `/tmp/rev`, fuori dal repository):
- letti il piano, il foglio §1, il contratto, `CLAUDE.md`, `genera.py` (guscio, sonde al tempo 0, `genera`, `main`), `cone.py`, `deposit_check.py`, `confronto_casuale.py`, `guscio_comune.cpp`, `programma.py`, `genera_fast.py`, `abbassa.py`, `converti2.py` (da riga 150), `banco2.py`, `guscio.py`, `misura_t10.py`;
- un guscio vero fatto da `genera.py`, con aggiunta a mano la riga del reset che il piano descrive, contro il chip;
- la forma a un orologio di `due.v`, passata alle funzioni di oggi di `genera.py`;
- il banco di N5 su due PicoRV32 e su un chip con un blocco `generate`;
- **due scelte del piano reggono.** (1) `initial rst = 1` dà un fronte e il chip va a V (`b=7`, 1 fronte); `reg rst = 1` nella dichiarazione no (`b=0`, 0 fronti). (2) "Valore iniziale uguale a V: ogni forma passa": 20.000 sequenze a caso prima del primo passo, in un piccolo modello in Python, 0 sbagliate. Con il valore diverso da V ne escono 3.309 sbagliate: lì le fermate servono.

**NON verificato:**
- il codice di RA: non esiste ancora. Il guscio "del piano" qui è quello di oggi con una riga in più;
- il Rocket piccolo originale, `async_fifo`, il banco UVM del sommatore, P0/P1, `rifai_g12.sh`: non lanciati;
- le definizioni `-D` e la rilettura veloce: solo lette;
- un sospetto **senza prova, quindi non un rilievo**: dopo una scrittura per nome, `fnxg_..._refresh` ricopia dal motore tutte le copie. Un registro con reset asincrono **senza nome** tornerebbe al valore vecchio fino al passo dopo. In 5 forme provate tutti i registri avevano un nome. Costa poco evitarlo: scrivere V nel motore per tutti i registri con reset asincrono, non solo per quelli con un nome.

Della skill sono stati saltati, come chiesto, preambolo, telemetria, rete e domande. Il revisore esterno è un passo a parte. Le scelte sono segnate "deciso da Claude, da rivedere".

## Rilievi

### 1. CRITICO: con un orologio solo, un ingresso cambiato con `=` sul fronte dà valori sbagliati in silenzio
**Piano, riga 18:** "Con un orologio solo resta come oggi: chip e guscio leggono nello stesso punto e danno lo stesso valore." **È falso per i chip con reset asincrono.**

Prova: contatore `always @(posedge clk or posedge rst) if (rst) q <= 7; else q <= q + x;`. Il banco fa `always @(posedge clk) x = x + 3;`. Guscio di `genera.py` più `always @(posedge rst) q <= 7`.

| Chip | x cambiato con | Cicli | Diversi |
| --- | --- | --- | --- |
| reset asincrono | `=` | 999 | **996** (al tempo 10: chip 1, guscio 4) |
| reset asincrono | `<=` | 999 | 0 |
| reset sincrono (oggi) | `=` | 999 | 0 |
| reset sincrono (oggi) | `<=` | 999 | 0 |

Perché: in Verilator il blocco `posedge clk or posedge rst` legge `x` prima della scrittura del banco, il blocco `posedge clk` dopo. In un chip con tutti e due i tipi di registro, nello stesso fronte uno ha letto il valore vecchio e l'altro il nuovo (`q=00`, `s=50` con `x` da 0 a 50 esadecimale). Un guscio che campiona una volta sola non può imitarlo.

**Correzione:** se il chip ha un reset asincrono, fermarsi anche con un orologio solo, come dice il contratto §5. I chip della versione 0 restano come oggi. Non si perde il banco pubblico: il guscio di prova di N5, che ha già questa fermata, è passato sul sommatore con 44 tick e 0 differenze (`g0-u0/u5/banchi/RISULTATI.md`, riga 60). Aggiungere questa tabella alle prove 3 e 8. Il controllo deve vedere tutti e due i casi: il guscio legge già il valore nuovo, oppure legge il vecchio e il cambio arriva prima delle `<=`.

### 2. ALTO: il guscio non si costruisce con le opzioni normali di Verilator
Il piano (righe 16-17) fa scrivere la stessa copia da più blocchi: uno per ogni fronte e uno per il reset.

Prova: `verilator --binary --timing` sul guscio con la riga del reset, senza altre opzioni:
`%Warning-MULTIDRIVEN: Signal has multiple driving blocks with different clocking: 'tb.d.q'`, poi `%Error: Exiting due to 1 warning(s)`, uscita 1. Con `-Wno-fatal` si costruisce.

`genera.py` spegne 9 avvisi nel guscio, e `BLKANDNBLK` con `--backdoor`, ma non questo. Le prove possono non accorgersene: `run_case.sh` riga 24 e `misura_t10.py` riga 157 usano `-Wno-fatal`.

**Correzione:** aggiungere `MULTIDRIVEN` agli avvisi spenti, solo per i gusci di RA (la prova 6 vuole gli altri uguali byte per byte). Costruire almeno un caso a uno e uno a due orologi senza `-Wno-fatal` e con `-Wall`.

### 3. ALTO: il confronto a caso con `banco2.py` così com'è ferma chip buoni
Piano, riga 22: "con la v2 usa `banco2.py` di N5, stato e uscite a ogni tick attivo". Tre fatti:
- **Due PicoRV32 (chip della prova 1):** `confronta2` senza maschera dà una differenza falsa: seme 1, tick attivo 131, `A/alu_out_0_q`, interprete 1, Verilator 0. Con `maschera_p1=True`: 0 differenze sui semi 1 e 2. Il piano non nomina la maschera.
- **Registro in un blocco `generate`:** `DIFFERENZA: copertura dei nomi sotto il 100% (H5): mancano in Verilator ['g.r']`. Oggi `_una_corsa` in quel caso ripiega sulle sole uscite; `confronta2` no, quindi il guscio non si scrive.
- **La rilettura veloce non arriva qui.** `ModelloVerilator2` deriva da `verilator.ModelloVerilator`, non da `confronto_casuale.ModelloVerilator` (`issubclass` = `False`). Il foglio invece conta su di lei per accorciare le prove di RA. Per lo stesso motivo manca la lettura dei nomi con `\`.

**Correzione:** in `multi_clock.py` una classe `(CC.ModelloVerilator, B2.ModelloVerilator2)`, che prende la lettura dello stato dalla prima e il resto dalla seconda; maschera P1 accesa, con i bit mai confrontati scritti nel resoconto come oggi; ripiego sulle sole uscite quando mancano i nomi; i 6 cicli di reset prima del confronto, come `_prefisso`.

### 4. MEDIO: al primo fronte dopo un reset il guscio si ferma per errore
A ogni fronte il guscio confronta le uscite a registro con l'ultimo valore del motore (`if (q !== fnx_t_q) $fatal`, in `testo_sv`). Dopo il fronte del reset l'uscita vale V, ma `fnx_t_q` ha ancora il valore vecchio. Il piano non ne parla.

Prova: reset al tempo 12, al tempo 13 `q=7` (giusto), al tempo 15 `%Fatal: ... l'uscita q e' stata scritta da fuori`. Il chip vero prosegue, `q=9` al tempo 53. È MEDIO perché si ferma con un messaggio e la prova 1 lo trova subito.

**Correzione:** sul fronte del reset aggiornare anche `fnx_t_NOME` con V. Provato: con questa riga le corse con `<=` del rilievo 1 danno 0 differenze. In quelle corse però il reset non si muove: va provato anche con il reset che cambia.

### 5. MEDIO: `abbassa.py` non si carica dentro `genera.py`
Ci sono due moduli diversi di nome `calendario`: `fase2/compilatore/calendario.py` e `n5-clock/fnxir2/calendario.py`.

Prova, nei due ordini:
- prima `genera`, poi `abbassa`: `ImportError: cannot import name 'controlla_clock' from 'calendario'`;
- prima N5, poi `genera`: `ImportError: cannot import name 'ErroreRegistri' from 'calendario'`.

Nessuna delle due cartelle si può cambiare (foglio §1).

**Correzione:** lanciare la parte di N5 come programma a parte, oppure caricarla in `multi_clock.py` tenendo da parte e poi rimettendo `sys.modules['calendario']`. Scriverlo nel piano.

### 6. MEDIO: le sonde al tempo 0 conoscono un orologio solo
`time_zero` e `comb_at_zero` ricevono un solo `clock`, e `genera` passa `f.clock`, che dopo `abbassa.py` è `fnx_clock_base`. Il piano non le nomina.

Prova su `due.v`: `the probe of the outputs at time 0 does not build: %Error-PINNOTFOUND: ... 'fnx_clock_base'`. Se si passa `clka` e si mette `clkb` fra gli ingressi, `time_zero` funziona. Non basta per `comb_at_zero`: agli ingressi dà anche valori diversi da 0 (`pattern`), quindi un orologio può valere 1 al tempo 0, e la funzione finta del ciclo ritorna 1, cioè errore (letto nel codice, non eseguito).

**Correzione:** passare alle due sonde l'elenco degli orologi veri, tutti fermi a 0. Elencare nel piano ogni punto che usa `f.clock`: porte, `classifica`, le due sonde, `moment`, `deposit_check`.

### 7. MEDIO: il confronto a caso riconosce i reset dal nome, e qui il nome non serve
Il piano (riga 22) tiene le "stesse corse per i versi dei reset". Oggi un reset è tale solo se il nome contiene `rst` o `reset`. Con `clr_n`, `arn` o `por_n` la funzione risponde "nessun reset" e l'ingresso è a caso al 50%.

Prova, 8.000 cicli, 5 semi: con `clr_n` il chip resta fuori dal reset **al massimo 13 cicli di fila**; con `rst_n` oltre 6.000. Un errore che compare dopo 14 cicli di lavoro non si vedrebbe.

**Correzione:** nella v2 prendere i reset e il loro verso dalle righe `areset` (c'è già `porte_reset_tipo` in `guscio.py`), più quelli riconosciuti dal nome. Usare lo stesso elenco in `deposit_check`. Aggiungere alla prova 4 un reset con un altro nome.

### 8. BASSO: lettura per nome nell'istante del reset
Piano, riga 21: sul fronte del reset V va subito nel motore, "quindi la lettura è giusta subito". Il chip però prende V con `<=`: nello stesso istante mostra ancora il valore vecchio.

Prova sul chip: letto con `#0` dopo `posedge rst`, `q = 0`; un'unità dopo, `q = 7`. Il guscio darebbe 7: `moment()` guarda solo l'orologio e risponde 0, e `fnxg_hdl` legge il valore appena scritto (dal codice, non eseguito). Per i fronti di orologio questo caso è già trattato (`moment` = 2).

**Correzione:** trattare il fronte del reset come un fronte di orologio in `moment`, con lo stato di prima tenuto da parte. `moment` va comunque esteso a tutti gli orologi: oggi ne guarda uno.

### 9. BASSO: differenze dal contratto non dichiarate
Il piano dice "Una differenza dal contratto" (riga 20), ma sono quattro:
1. il reset attivo alto che sale prima del primo passo (dichiarata, giusta);
2. `=` sul fronte con un orologio (rilievo 1, sbagliata);
3. "valore iniziale uguale a V, ogni forma passa" (giusta, ma senza una prova in elenco);
4. la fase: il guscio guarda l'ordine dei fronti, non il tempo. Con `clka=8`, dichiarare `clkb=8@1` o `clkb=8@3` dà lo stesso ordine (calcolato con `calendario.py`), quindi l'errore non si vede. Il risultato è giusto lo stesso, ma la frase "così si vedono fase, periodo" è troppo larga.

**Correzione:** elencarle tutte; aggiungere una prova per la 3; per i guasti della prova 8 scegliere periodi e fasi che cambiano l'ordine.

## Sezioni della skill

### Passo 0: ambito
- **Che cosa c'è già:** riduzione a un orologio (`abbassa.py`), regole e fermate (`guscio.py`), confronto a più orologi (`banco2.py`), logica nel guscio (`cone.py`), accesso per nome (`deposit_check.py`). Il piano li riusa tutti: giusto.
- **Dimensione:** più di 8 file, quasi tutti prove chieste dal foglio. Il codice nuovo sta in un file con pochi agganci. Struttura tenuta com'è (deciso da Claude, da rivedere). Ambito accettato senza tagli.

### 1. Architettura: rilievi 1, 4, 5, 6, 8
```
banco --clk/rst/ingressi--> [blocchi dei fronti] --primo fronte--> motore (un passo = un tick attivo)
                |                                                      |
                +--fronte del reset--> copia <= V                      +--> copia <= valore del motore
                                         \________ stessa copia ________/
                                                       |
                                                 cono --> uscite
```
**Due forme a confronto.** Scelta del piano: una copia di `q` nel guscio. Alternativa: calcolare nel guscio `mux(E, V, q)`, con `fnx_rp_` tenuto lì. La copia è migliore: si comporta come il registro del chip e non serve sapere il reset di prima. Il suo prezzo è che due blocchi scrivono lo stesso stato: da qui i rilievi 2 e 4. Scelta confermata (deciso da Claude, da rivedere).

### 2. Qualità del codice: rilievi 2, 3, 9
Nessun doppione da unire oltre alla classe del rilievo 3.

### 3. Prove: rilievo 7 e i buchi qui sotto
```
[+] fronti e calendario
  ├── [previsto] periodo, orologio scambiato, `<=`, parte da 1 (prove 3, 8)
  └── [BUCO]     fase sbagliata che non cambia l'ordine (rilievo 9)
[+] reset
  ├── [previsto] fra due fronti, impulso, attivo alto che sale prima del primo passo (prove 1, 3, 8)
  ├── [BUCO]     valore iniziale uguale a V (rilievo 9)
  └── [BUCO]     nome diverso da rst/reset (rilievo 7)
[+] ingressi
  ├── [previsto] `<=` sul fronte; `=` con due orologi (prova 3)
  └── [BUCO]     `=` sul fronte con un orologio (rilievo 1, CRITICO)
[+] costruzione del banco
  └── [BUCO]     senza `-Wno-fatal` e con `-Wall` (rilievo 2)
[+] accesso per nome
  ├── [previsto] lettura fra reset e fronte, scrittura con reset attivo (prova 5)
  └── [BUCO]     lettura nello stesso istante del reset (rilievo 8)
[+] chip a un orologio di oggi
  └── [previsto] uguale byte per byte (prova 6): è la prova di non peggiorare
```
Prove da togliere: nessuna.

### 4. Velocità
Nessun rilievo a parte: la rilettura veloce che non arriva al confronto di RA è nel rilievo 3. Tempi non misurati.

### Modi di guasto
| Dove | Guasto | Prova prevista | Messaggio | Esito |
| --- | --- | --- | --- | --- |
| ingressi, un orologio | `=` sul fronte | no | no | **buco critico**, silenzioso |
| lettura per nome | stesso istante del reset | no | no | **buco critico** per la skill (silenzioso), ma raro |
| copia | controllo dell'uscita dopo il reset | sì (1) | sì | fermata falsa |
| costruzione | avviso `MULTIDRIVEN` | no | sì | il banco non si costruisce |
| confronto a caso | X di PicoRV32, nomi in `generate` | sì (1, 4) | sì | fermata falsa |

### Fuori ambito
Correggere `converti2.py` (lo sostituisce il traduttore); fronti dello stesso tick in `eval` diversi da un banco C++ (limite del contratto); altri simulatori (P2).

### Lavoro in parallelo
In fila: un solo modulo principale, nessuna parte da dividere.

### Cose da fare
- [ ] **T1 (blocca)** fermata per `=` sul fronte anche con un orologio, se c'è un reset asincrono (rilievo 1)
- [ ] **T2 (blocca)** `MULTIDRIVEN` spento e prova senza `-Wno-fatal` (rilievo 2)
- [ ] **T3 (blocca)** classe del modello, maschera P1, ripiego sulle uscite, 6 cicli di reset (rilievo 3)
- [ ] **T4** `fnx_t_NOME` aggiornato sul fronte del reset (rilievo 4)
- [ ] **T5** caricamento di N5 senza lo scontro dei nomi (rilievo 5)
- [ ] **T6** elenco dei punti che usano `f.clock`, e sonde con più orologi (rilievo 6)
- [ ] **T7** reset presi da `areset` (rilievo 7)
- [ ] **T8** `moment` per il reset e per tutti gli orologi (rilievo 8)
- [ ] **T9** differenze dal contratto elencate e provate (rilievo 9)

### Riepilogo
| Voce | Esito |
| --- | --- |
| Ambito | accettato com'è |
| Rilievi | CRITICO 1, ALTO 2, MEDIO 4, BASSO 2 |
| Buchi nelle prove | 6 |
| Buchi critici (silenziosi e senza prova) | 2 |
| Scelte prese al posto di Mirco | 2 (struttura, copia nel guscio), da rivedere |
| Revisore esterno | non lanciato da qui, passo a parte |

Il piano va corretto e riletto prima di scrivere il codice.
