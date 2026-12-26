> **Ventottesima lettura del giro 12 (26/12/2026): per questo lettore pulita; nell'insieme NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `5c68040d`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 183-190).

PULITO — CRITICO 0, ALTO 0, MEDIO 1, BASSO 6, AVVISO 0

Lettore B, ventottesima lettura del giro 12. Nessun valore sbagliato in silenzio, nessuno sbaglio scusato dal giudice nelle prove fatte. Resta una fermata falsa e alcuni avvisi falsi.

## Tabella

### Difetti del traduttore, del giudice o dei documenti

| n | voto | cosa | dove |
|---|---|---|---|
| 1 | MEDIO | fermata falsa, non scritta nella sezione 3: un vettore fatto da due processi, con un indice largo (`int`, indirizzo di 16 o 32 bit) protetto bene da `if (idx < 8)`, dà "driven by 2 processes" | `graph.py`, `within` e `compared` |
| 2 | BASSO | la stessa fermata con un indice piccolo, se la protezione contiene anche un'altra variabile (`if (m ? i == 1 : i == 3) v[i] = d;`) | `graph.py`, `within` |
| 3 | BASSO | avviso falso "a latch in the same vector as the signal that closes it" su un vettore che raccoglie un latch e il suo abilitatore, e non torna nel latch | `netlist.py`, `close()` |
| 4 | BASSO | avviso falso "bits that may be read past the end of a vector" su una lettura protetta (`if (p <= 92) y = q[p +: 8];`); in scrittura è già corretto | `execute.py`, `select`, circa riga 449 |
| 5 | BASSO | avviso falso "bits read past the end of a vector, at a position that never changes" su un arbitro a giro (`k = (j + p) % 4; q <= d[k];` con parole di 64 bit): la posizione cambia e non esce mai | `netlist.py`, `unfolded()`, riga 322 |
| 6 | BASSO | avviso falso "a function that is worked out before the circuit is there … may read past the end" su `for (int j = 0; j < m; j++) tot += L[j];` | `standard.py`, circa riga 342 |
| 7 | BASSO | `LEGGIMI.md` dice che `scale.py` ha 49 famiglie, nel codice sono 51 | `traduttore-radice/LEGGIMI.md`, riga 26 |

### Avvisi che mancano dove Verilator non segue lo standard (AVVISO)

Nessuno trovato.

## 1. MEDIO: fermata falsa su un vettore fatto a pezzi da due processi

`findings/lane_real.sv`, un decodificatore di indirizzi:

```
wire [31:0] idx = addr >> 2;
always_comb begin sel[7:0] = '0; if (wr && idx < 8) sel[idx] = 1'b1; end
always_comb sel[15:8] = wr ? ext : '0;
```

Comando: `python3 -I $FR/check.py findings/lane_real.sv lane_real - clk=2`

Uscita: `FERMATO: lane_real.sel: bits 8 to 15 are driven by 2 processes`

- Non è vero: con `idx < 8` il primo processo non arriva mai ai bit da 8 a 15. Verilator lo accetta.
- La sezione 3 del piano parla solo di indici che possono andare oltre la fine. Qui l'indice è protetto.
- Si fermano così 17 forme su 18 provate: `sa1`…`sa9`, `sb1`…`sb3`, `sb5`…`sb8` e `lane_real` (con e senza segno, `>= 0 && < 8`, `u - 1`). Passano `for (j) if (j == x)` (`sb4`) e un indirizzo di 8 bit (`lane_real8.sv`).
- Con il clock (`lane_ff.sv`) passa, ma con un avviso falso: "1 values that depend on the order that Verilator gives to the processes".

Causa: Verilator taglia l'indice ai 4 bit che servono. `within` cerca la posizione tagliata (`ref idx`, 4 bit), ma la protezione confronta `idx` intero (32 bit). `few` rinuncia perché i bit sono più di 10 (`TRIED`, riga 16), e `compared` vuole proprio lo stesso nodo.

Correzione provata, in una copia a parte (`front` → `frontx`, script `tools/fixtry.py`):
- se il nodo è fatto dei bit bassi di una variabile che la protezione confronta intera, si prende l'intervallo di quella, quando sta tutto in quei bit;
- per `x + k` e `x - k` con `k` fisso, si sposta l'intervallo.

Con questa, 16 forme su 17 della lista danno `0 differenze` (resta `sa6`) e l'avviso falso di `lane_ff` sparisce. Non ho rifatto le prove del progetto con questa modifica: è un'indicazione, non una correzione pronta.

## 2. BASSO: la stessa fermata con un'altra variabile nella protezione

`findings/bundle_stop.sv` (`if (m ? i == 1 : i == 3) v[i] = d;`) e `bundle_stop2.sv` (con `||`). Uscita: "driven by 2 processes".
`within` tiene solo le condizioni con le stesse variabili della posizione (`about(i) <= mine`) e butta quella con `m`.
Correzione: tenere anche quelle con altre variabili, finché i bit in tutto non passano `TRIED`.

## 3. BASSO: avviso falso sul latch nello stesso vettore

`findings/latch_bundle.sv`: `always_latch if (!clk && en) l = d; wire [4:0] s = {l, en}; assign o = s;`
Uscita: 0 differenze, con "NOTE a latch in the same vector as the signal that closes it". Il vettore `s` è solo un'uscita e nel latch non torna niente. Lo stesso in `latch_note.sv` e, senza alcun latch vero, in `lanes_iff.sv`.
Correzione: in `close()` guardare se il segnale che chiude il latch passa davvero da quel vettore.

## 4. BASSO: avviso falso su una lettura protetta

`findings/read_guarded.sv`: `if (p <= 92) y = q[p +: 8];` con `q` di 100 bit. Uscita: "NOTE line 2: bits that may be read past the end of a vector".
In scrittura la stessa forma non ha più l'avviso (`furthest` guarda la strada), in lettura si usa ancora `g.highest` senza la strada.
Correzione: usare `furthest(at, …, st.path)` anche in lettura.

## 5. BASSO: avviso falso "at a position that never changes"

`findings/xn1.sv`, il giro di un arbitro:

```
logic [1:0] p;
always_ff @(posedge clk) begin automatic logic f = 0;
  for (int j = 0; j < 4; j++) begin automatic int k = (j + p) % 4;
    if (!f && v[k]) begin f = 1; q <= d[k]; p <= k + 1; end end end
```

Uscita: 0 differenze, con "NOTE bits read past the end of a vector, at a position that never changes: … line 3". `p` cambia a ogni colpo e `k` va da 0 a 3. Con parole di 16 bit (`xn2.sv`) l'avviso non c'è; c'è con 64 bit, anche con due porte (`xn4.sv`) e nel crossbar 4 x 4 (`xbar64.sv`).
La causa precisa in `unfolded()` non l'ho isolata: ho provato solo quali circuiti la fanno uscire.

## 6. BASSO: avviso falso su una somma di una tabella

`findings/sum_table.sv`: `function automatic int tot(int m); tot = 0; for (int j = 0; j < m; j++) tot += L[j]; endfunction`, chiamata con `m` da 0 a 4 su una tabella di 4 numeri. Non legge mai oltre la fine, ma l'avviso esce. Con il ciclo fino a 4 e un `if (j < m)` dentro (`sum_table4.sv`) non esce.
Correzione: usare i valori veri con cui la funzione è chiamata (qui sono tutti noti).

## 7. BASSO: un numero nel LEGGIMI

`lab/rtl-fpga/traduttore-radice/LEGGIMI.md` (riga 26) dice 49 famiglie per `scale.py`; la lista nel codice ne ha 51.

## Gli avvisi falsi nascondono un errore?

No, nei 5 circuiti provati. Con `tools/excuse.py` ho messo un errore apposta (un bit di un registro o di un'uscita) sotto gli avvisi falsi di `xn1`, `read_guarded`, `lane_ff`, `latch_bundle` e `sum_table`: il giudice dice sempre `different`. Per questo il voto è BASSO e non MEDIO.

## Cosa ho verificato / cosa NON ho verificato

### Circuiti

Tutti i generatori sono nuovi, in `tools/`, giudicati con `check.apart` e `FRONT_PLAIN=all`.

| prova | circuiti | esito |
|---|---|---|
| circuiti a caso contati nei file di `log/` (percorsi dati, banchi di registri, cicli e funzioni, pezzi di vettori, intervalli negativi, memorie, alberi di clock, maschere) | 1.817 | 1.592 uguali, 58 "two answers", 87 fermate, 80 senza riferimento |
| primi giri degli stessi generatori (`ka1`, `kb1`, `kd1`, `ke1`, `mix1`): il totale non è rimasto nei file | circa 555 | nessun `different`, `unwarned`, `no witness` |
| `km.py`: la stessa funzione calcolata prima del circuito e durante | 190 | tutti uguali |
| `kn.py`: scritture protette da condizioni a caso, con la verità calcolata a parte per tutti i valori | 260 (6.240 scritture) | tutti uguali; nessun avviso mancante; in `log/kn.txt` 8 avvisi falsi su 5.280, quasi tutti del tipo del difetto 2 |
| circuiti scritti a mano (`hand/`, `findings/`) | circa 80 | i difetti sopra |

In tutto circa 2.800 circuiti a caso. L'obiettivo di "alcune migliaia" è raggiunto solo in parte.

- Nessun `different`, `unwarned`, `no witness`, `broken` o `slow` su un circuito non toccato.
- I 58 "two answers": li ho guardati con gli avvisi accanto. Le cause sono processi che partono prima del primo fronte (`~clk`, clock con porta), valori di partenza delle porte, ordine dei processi, letture e scritture oltre la fine. Per due (`ke_20010`, `ke_8122`) ho riscritto `posedge ~clk` come `negedge clk`: 0 differenze, quindi l'avviso spiegava proprio quel punto. Gli altri li ho giudicati leggendo, non rifacendoli uno per uno.
- Le 87 fermate: 53 vengono da `ki.py`, tutte "driven by N processes" (sono i difetti 1 e 2, oppure due processi che scrivono davvero gli stessi bit: non le ho divise una per una); le altre sono circuiti sbagliati da me o forme già nella sezione 3.
- Gli 80 senza riferimento: Verilator che si ferma da solo ("V3Ast.cpp:713 Node has no back"), oppure errori dei miei generatori e file che due miei processi si cancellavano a vicenda.
- Confronto con Icarus: 542 uguali, 50 diversi con avviso, 36 diversi senza. 1.017 circuiti Icarus non li legge. Le 36 differenze le ho guardate: corse fra segnali che cambiano insieme, o errori noti di Icarus con le union e i segni. In un caso (`kd_3008`) ho fatto il conto a mano: ha ragione il traduttore.
- Con `-O3` al posto di `-O0` (copia `front3`): 305 circuiti, 297 uguali, 6 "two answers", 1 fermata, 1 senza riferimento.
- Tempi: dieci blocchi grandi, tutti sotto 5 s tranne la matrice di età 64 x 64 (11,6 s più 10,9 s di avvisi), caso già scritto.

### Il giudice

Circa 200 errori messi apposta nella rete, di 9 tipi miei. Otto non danno `different`:
- 5 nel primo giro (`kc102`, `kb111`, `kd109`, `kb118`, `kd119`) e `kc9022`, `kf9011` nel secondo: valori che nessuno legge, un'uscita di servizio, o errori che si vedono in pochi stati su 400;
- `kf9019`: esito `unwarned`, che è comunque un fallimento. L'errore dipende da una variabile di ciclo che nel circuito vero ha sempre lo stesso valore, quindi non si vede mai.

Nessun errore è stato scusato con "two answers". Un limite che ho letto nel codice, senza riuscire a farne un caso vero: `shows` usa le dipendenze del sorgente (`net.affected`), non quelle della rete tradotta. Se un errore del traduttore aggiunge una dipendenza da un registro che il modello del cliente nasconde, quel modello può sembrare d'accordo con noi. Non lo conto come difetto.

### Non verificato

- La causa precisa del difetto 5.
- L'effetto della correzione del difetto 1 sulle prove del progetto.
- `scale.py`, la lista nota intera e le prove lunghe non le ho lanciate, come chiesto. I file di ChiBench dal posto 4.000 non li ho aperti.
- Forme che Icarus non legge (streaming, `break`, `inside`): il secondo parere lì manca, e un errore comune a tutti i modelli di Verilator potrebbe non vedersi.

### Una regola non rispettata

Dalle 14:09 circa alle 14:23 ho avuto fino a 8 processi insieme, contro il limite di 2: un mio comando di arresto non prendeva i processi vecchi. Li ho fermati tutti per numero, solo i miei. Le misure di tempo di altri lettori in quei minuti possono essere state più lente. Fuori da `/tmp/rev_g28_b` non ho cambiato niente; nella copia del repo ho aggiunto `front3` e `frontx`, `front` è quello di partenza.
