> **Rilievi chiusi (24/12/2026).** Rapporto salvato così come l'ha scritto il revisore, sul codice `312ce890`. Ogni rilievo è stato rifatto da chi scrive il codice: tutti confermati. Corretti nel commit `1502b58d`, ma la seconda lettura (`gstack/25`) ha trovato che C2 e M1 erano corretti solo in parte e B2 non lo era: chiusi con il commit `60e0f115` e con l'aggiornamento del piano. La correzione deve ancora passare da revisori nuovi. I file citati in `/tmp/rev_g12_a/` sono in `lab/rtl-fpga/traduttore-radice/casi/round12/` (`reviewer_a/`, `tools_a/`).

# Giro 12, revisore A: traduttore da Verilog a FNX-IR (commit `312ce890`)

## Esito: NON PULITO

Due modi di dare un valore sbagliato senza avviso, tutti e due diversi da **tutte e quattro** le versioni di Verilator provate, e tre difetti alti. Per ognuno c'è un circuito di poche righe.

| Voto | Quanti | Quali |
| --- | --- | --- |
| CRITICO | 2 | C1 array di latch letto e riscritto nello stesso processo; C2 variabile letta quando solo una strada l'ha scritta, poi riscritta |
| ALTO | 3 | A1 `return` dentro un `if` annidato: Verilator dà due risposte e noi non avvisiamo; A2 il traduttore non finisce con un clock dietro a un comparatore; A3 il banco salta il confronto con il cliente e dice "uguale" |
| MEDIO | 1 | M1 un avviso che parla d'altro basta per far passare una differenza |
| BASSO | 2 | B1 fase di un clock non ammessa: errore di Python; B2 numeri vecchi nella tabella dei file del piano |

I critici e gli alti A1 e A2 hanno una correzione provata nella mia copia: `findings/correzioni_provate.diff`. A3 e M1 no.

Per rifare tutto: `. /tmp/rev_g12_a/tools/env.sh` (mette `$C` = `check.py` della mia copia), poi `cd /tmp/rev_g12_a`.

## Cosa ho verificato / cosa NON ho verificato

Due giudici. **Banco** = `check.py`. **Mio** = `tools/jd.py`, partito da quello del revisore B del giro 11 e cambiato: confronta solo le uscite, sempre con quattro Verilator (senza opzioni, `-O0`, `-O3`, `--public-flat-rw`), e segna `MUTO` se due non sono d'accordo e il traduttore non avvisa.

| Prova | Giudice | Circuiti | Uguali | Fermati | Diversi | Due risposte con avviso | Due risposte **senza** avviso | Altro |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Scritti a mano (`h/`, senza `n`, `z`, `b`) | mio | 135 | 104 | 7 | **8** (C1, C2) | 1 | **12** (11 A1, 1 C1) | 2 rifiutati da Verilator, 1 guasto (B1) |
| `gjump` (mio): funzioni con `return`, `break`, `continue`, `disable` | banco | 500 | 460 | 27 | 0 | 0 | **13** (A1) | |
| `gjump`, altri semi | mio | 60 | 58 | 2 | 0 | 0 | 0 | |
| `glat` (mio): array e variabili statiche in processi combinatori e latch | banco | 250 | 154 | 58 | **38** (C1 o C2) | 0 | 0 | |
| `gmix` (mio): struct, interfacce, `generate`, asserzioni, latch, clock derivati | mio | 101 | 94 | 1 | 0 | 1 | 0 | 5 rifiutati |
| `gmix`, altri semi | banco | 207 | 194 | 0 | 0 | 6 | 0 | 7 rifiutati |
| `gcase` (mio): `case` fino a 60 voci e 70 bit | banco | 235 | 200 | 0 | 0 | 0 | 0 | 35 rifiutati |
| `gev` (mio): 2-6 processi con liste di eventi qualsiasi | banco | 341 | 272 | 65 | 0 | 4 | 0 | |
| `rare` del progetto, semi da 30000000 | banco | 300 | 195 | 67 | 0 | 38 | 0 | |
| `order`, `corners`, `rare`, `zero`, `clocks` del progetto, semi da 30100000 | mio | 274 | 218 | 21 | 0 | 35 | 0 | |
| Circuiti dei rilievi del giro 11 | mio | 69 | 37 | 18 | 2 (regola R4, con avviso) | 11 | 0 | 1 rifiutato dal mio giudice |

- Altre due prove senza conto: `gev` semi da 1 (nessun diverso stampato, ma ho filtrato via la riga dei totali) e i nove generatori a turno da 30200000 (180 chiesti, fermati dal tempo; nessun diverso nelle righe stampate). Non le conto.
- 12 circuiti pesanti (CRC a 512 bit, banco a 8 porte, ordinamento, radice quadrata...): tutti uguali, in fretta. Sono dentro i 135.
- Casi noti con le mie correzioni di C1, C2 e A1: 377 (parte 3 su 10), **tutti con l'esito atteso**.
- Cercato chiavi nel diff: niente.

**NON verificato:** tutti i 3.400 casi noti; `mutants.py`, `regress.py`, `cost.py`, `covered.py`; chip interi; i numeri delle corse GitHub; ChiBench (vietato). Del diff ho letto `front/`, workflow, `corri.sh`, `corsa.txt`, piano e LEGGIMI; dei circuiti in `casi/round11` solo quelli che ho fatto girare, e il resto in elenco.

## CRITICI

### C1. Un array di latch letto e poi riscritto nello stesso processo
`findings/C1_latch_array_riletto.sv` (e `C1b_funzione_statica_array.sv`, una funzione non `automatic` con un array locale):
```
logic [3:0] m [0:1];
always_latch begin if (x) m[0] = a; y = m[0]; if (z) m[0] = b; w = m[0]; end
```
- Comando: `python3 -I $C findings/C1_latch_array_riletto.sv t2 - clk=2`
- Risultato: `DIFFERENZA tick 3: output y: ours 0xc, Verilator 0x2 (114 in all)`. Mio giudice: diverso da tutti e quattro; Verilator senza opzioni, `-O0` e `-O3` sono d'accordo fra loro. Nessun avviso.
- **Causa:** `front/netlist.py:395-402`, `check_again`, guarda solo `p.end.now` (variabili semplici) e mai `p.end.array_now`. Lo stesso circuito con `m` semplice si ferma con il messaggio giusto.
- **È un errore nuovo.** Al commit `70f3ff82` questo circuito si fermava ("a loop of logic without a register"). La correzione degli array di latch del giro 11 lo ha fatto passare, e quella di M5 non lo copre: **M5 del giro 11 non è chiuso**.

### C2. Una variabile letta quando solo una strada l'ha scritta, e poi riscritta da tutte
`findings/C2_variabile_a_meta.sv` (e `C2b_funzione_statica.sv`):
```
always @* begin if (c) acc = a; y = acc + 1; acc = b; end
```
- Comando: `python3 -I $C findings/C2_variabile_a_meta.sv w4 - clk=2`
- Risultato: `DIFFERENZA tick 3: output y: ours 0xc, Verilator 0xb (170 in all)`. Mio giudice: diverso da tutti e quattro, i tre senza variabili pubbliche d'accordo fra loro. Nessun avviso.
- **Causa:** alla fine `acc` vale `b` su ogni strada, quindi `find_latches` non lo chiama latch e `check_again` (riga 397, `held = {v ... if v in self.latches}`) lo salta. Ma con `c` a 0 `y` legge il valore **vecchio** di `acc`; noi ci mettiamo quello nuovo. C'era già al commit `70f3ff82`.

**Quanto pesano:** `glat`, pieno apposta di queste forme, dà 38 diversi su 250. `check.py` li vede quando il circuito esiste; nessun generatore del progetto li scrive.

**Correzione provata per tutti e due:** segnare le variabili lette "a metà" e guardare anche gli array in `check_again`; ci si ferma. I 4 file si fermano. Dei 38 diversi ne ho rifatti 15 con la versione finale (gli altri con una precedente): tutti fermati. 200 circuiti `glat` con semi nuovi chiesti, 190 fatti: 0 diversi. Difetto: in `glat` ne ferma anche di giusti.

## ALTI

### A1. Un `return` dentro un `if` annidato: due risposte, nessun avviso
`findings/A1_return_annidato_alu.sv` (e `A1b_disable.sv`, `A1c_continue_return.sv`):
```
function automatic [7:0] alu(input [3:0] op, input [7:0] x, z);
  alu = x + z; if (op[3]) begin if (op[0]) return x - z; end if (op[2]) alu = x & z;
endfunction
```
- Comando: `python3 -I $C findings/A1_return_annidato_alu.sv m4 - clk=2`
- Risultato: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output y: ours 0x8a, Verilator 0x4a (51 in all)`.
- Noi e `-O0` diamo il valore dello standard. Verilator **senza opzioni**, `-O3` e con le variabili pubbliche danno un valore sbagliato: con `op[3]=1` e `op[0]=0` tornano `x - z` lo stesso.
- **Causa:** errore di Verilator 5.054, passo `dfg` (`V3DfgSynthesize.cpp`, `howToJoin`: usa la condizione dell'`if` esterno al posto di quella del salto). Spegnendo il passo (`-fno-dfg`) il valore torna giusto. Da noi manca l'avviso: la regola R5 lo pretende e il criterio 5.1 vuole 0 "senza avviso".
- **Perché ALTO e non MEDIO:** la consegna dà MEDIO alle "forme rare". Questa è una funzione normale, e il cliente che lancia Verilator senza opzioni vede numeri diversi dai nostri. Non è CRITICO perché il nostro valore è giusto e una versione di Verilator lo conferma.
- **Correzione provata:** un avviso quando un salto esce da un `if` che per le altre strade continua. Prende tutti i 13 circuiti di `gjump` e i 13 a mano che ho rifatto. Esce anche su circuiti dove Verilator non sbaglia.

### A2. Il traduttore non finisce se un clock o un reset dipende da un comparatore a catena
`findings/A2_tempo_comparatore.sv`: due registri da 32 bit confrontati bit per bit (`gt`, `lt`), e il risultato apre una porta di clock.
- Comando: `timeout 60 python3 -I $C findings/A2_tempo_comparatore.sv z32 - clk=2`

| Bit | Tempo di `check.py` | Stesso circuito, con `gt` usato solo come dato |
| --- | --- | --- |
| 8 | 1,4 s | 1,0 s |
| 12 | 2,4 s | 1,4 s |
| 16 | 29 s | 1,5 s |
| 18 e 20 | fermato a 60 s | 1,9 s e 1,4 s |

- Succede anche con `posedge gt`, con un reset asincrono fatto così e con il confronto fatto direttamente sugli ingressi.
- **Causa:** `front/netlist.py:811`, `beginnings`, funzione nuova di questo giro: `value` richiama sé stessa per ogni filo senza ricordare quelli già fatti, e ogni bit raddoppia il lavoro. Guardando dove passa il tempo, 397 campioni su 397 sono lì. È lo stesso tipo di A1 del revisore B del giro 11, in un'altra funzione: `deep_clock_*.sv` non lo vede perché lì ogni filo è letto una volta sola.
- **Correzione provata:** ricordare i fili già calcolati (4 righe). Con 64 bit la traduzione dura 0,1 s, e con 32 bit il banco dice 0 differenze.

### A3. Il banco dice "uguale" senza aver fatto il confronto con il Verilator di un cliente
`findings/A3_confronto_saltato.sv`: `A1b` più una riga che non c'entra, `mask = (32'd0 - (p == q)) >> 8`.
- Comando: `python3 -I $C findings/A3_confronto_saltato.sv n2 - clk=2`
- Risultato: `0 differenze (... NOTE line 3: a negated condition shifted right; 8 values that the C++ of Verilator does not define ...)`. L'uscita `y` è però diversa da quella di Verilator senza opzioni (mio giudice: `y tick 3: nostro 0x0 Verilator 0x3`). Senza la riga `mask`, `check.py` risponde `DUE RISPOSTE SENZA AVVISO`.
- **Causa:** `front/check.py:114`, `... and not undefined`: basta **un** valore non definito e il confronto con il cliente non si fa più, per nessuna uscita. Per quei circuiti la prova non può fallire.
- **Frasi false:** LEGGIMI, "Ogni circuito uguale si confronta anche con Verilator lanciato come farebbe un cliente"; PIANO 5.1, "**Tutti** i circuiti si confrontano anche con il Verilator di un cliente".
- **Proposta, non provata:** fare sempre il confronto e scusare solo i bit che cambiano con gli ingressi `junk`.

## MEDIO

### M1. Un avviso che parla d'altro fa passare la differenza
`findings/M1_nota_di_un_altro.sv`: il circuito di A1 più un contatore con reset attivo alto.
- Comando: `python3 -I $C findings/M1_nota_di_un_altro.sv n1 - clk=2`
- Risultato: `VERILATOR HA DUE RISPOSTE: ... output y ... NOTE resets that are active when high: they have to start from 0 (rst)`. L'avviso riguarda `rst`, la differenza è in `y`. L'esito "two answers" non conta come errore.
- **Causa:** `front/check.py:122`, `"two answers" if warned`: guarda solo se c'è almeno un avviso. Quindi "0 senza avviso" è più debole di come lo scrive il piano. Quante delle "due risposte" delle corse abbiano l'avviso giusto non l'ho misurato.
- **Proposta, non provata:** ogni avviso dice quali variabili tocca, e l'uscita diversa deve dipendere da una di quelle.

## BASSI

- **B1.** `findings/B1_fase.sv` con `clk=2,clk2=2@1`: `check.py` muore con `ErroreFnx2: clock clk2: fase 1 fuori da 0..0`. Il limite è dichiarato (D11), ma dovrebbe uscire come fermata, non come eccezione.
- **B2.** PIANO sezione 2, tabella dei file: `netlist.py` 1.075 righe (sono 1.230), `execute.py` 549 (535), `schedule.py` 139 (130).

## Il giro 11 è chiuso?
Rifatti i 69 circuiti dei due revisori con il mio giudice.
- **Chiusi**, sui loro circuiti: A-C1, A-C2, B-C1, B-C2, B-C3, A-M1, A-M3, B-M1, B-M2, B-M3, B-M4, B-M6, B-M8. A-M2 (nome del clock) solo con `check.py` (0 differenze), perché il mio giudice non regge quei nomi.
- **Non chiusi:** B-M5 (vedi C1 e C2) e, come tipo di difetto, B-A1 (vedi A2).

## Skill gstack `review`
- **Lettore cross-cutting (passo 4): fatto da me, a parte.** Non ho lo strumento Agent, quindi non è un secondo paio d'occhi: la skill lo considera un passo incompleto. Con quella lista: danni che non si annullano, nessuno (il workflow ha solo `contents: read`, nessuna chiave); errori silenziosi, A3 e M1; ingressi al limite, A2 e B1. Nessun rilievo scartato.
- **Codex:** non installato; `outside coverage unavailable`. La lettura esterna la fa un altro revisore.
- **Comandi:** `gstack-review-precision gate --read-only` eseguito su C1 e A2, 2 su 2 confermati; C2, A1 e A3 non li ho passati. `gstack-gate-diff` eseguito su tutto il diff, ma ne ho guardato solo la fine. Non eseguiti: `gstack-skill-start`, `gstack-skill-end`, `gstack-skill-load`, `gstack-skill-contract`, `gstack-review-log`, `gstack-codex-probe`, `gstack-outside-voice` (gstack non è installato). `Base coverage`: commit locale `70f3ff82`, niente rete.

**Pre-Landing Review: 8 issues (5 critical, 3 informational)**
- [CRITICAL] (10/10) `front/netlist.py:397` - C1
- [CRITICAL] (10/10) `front/netlist.py:397` - C2
- [CRITICAL] (10/10) `front/execute.py:352` - A1, manca l'avviso
- [CRITICAL] (10/10) `front/netlist.py:811` - A2
- [CRITICAL] (10/10) `front/check.py:114` - A3
- [INFORMATIONAL] (9/10) `front/check.py:122` - M1
- [INFORMATIONAL] (10/10) `front/check.py`, fase del clock - B1
- [INFORMATIONAL] (10/10) `PIANO.md`, sezione 2 - B2

**Gate edits:** none: revisione in sola lettura. Controlli allentati nel diff: ho letto a mano `check.py`, `bench.py`, `exam.py`, `fuzz.py` e `corri.sh`; `FRONT_PLAIN` ora è acceso di suo, quindi più severo. Nessun controllo tolto che io abbia visto; A3 è un buco che resta.

## Prossimo passo consigliato
1. Correggere C1, C2, A1, A2 partendo da `findings/correzioni_provate.diff`, poi A3 e M1 nel banco.
2. Mettere i file di `findings/` nei casi noti, e `glat` e `gjump` (`tools/`) fra i generatori: le loro forme mancavano.
3. Rifare tutti i casi noti: io ne ho rifatti 377.

File: circuiti e correzioni in `/tmp/rev_g12_a/findings/`, generatori e giudice in `/tmp/rev_g12_a/tools/`, registri in `/tmp/rev_g12_a/log/`, circuiti a caso non uguali in `/tmp/rev_g12_a/r_*`. Il prodotto non è stato toccato.
