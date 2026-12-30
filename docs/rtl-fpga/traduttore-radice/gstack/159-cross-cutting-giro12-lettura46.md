> **Quarantaseiesima lettura del giro 12 (30/12/2026): pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `b9720075`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 358-362).

PULITO — 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO, 0 AVVISO

Lettore C, il punto di vista del cliente che progetta chip per l'AI. Codice letto: `b9720075`. I circuiti sono in `findings/` (quelli piccoli in `findings/sn/`), gli attrezzi in `tools/`.

| N. | Voto | Cosa | Circuito | Codice |
| --- | --- | --- | --- | --- |
| C-1 | MEDIO | Un allocatore iSLIP 64x64 con 3 giri in un solo `always_comb`: 134 s di processore e 3,7 GB, sopra il tetto di 3 GB di `check.apart`. Il piano non lo dice. Verilator lo legge in 0,2 s | `z01c.sv` | `execute.py` (`select`, `assign`, `leave`), `graph.py` (`choose`, `extract_at`) |
| C-2 | BASSO | Avviso falso "a wire that a process reads between two = ..." su un arbitro normale, quando un solo blocco prepara le richieste e raccoglie le risposte | `sn/y1.sv` (senza: `sn/y2.sv`), `c13_xbar.sv` | `netlist.py:256` e `seen_through` (732) |
| C-3 | BASSO | Avviso falso "a function that is worked out before the circuit is there ... may write past the end" quando la funzione usa `$countones`, `$onehot`, `^x` o `inside`: le matrici dei codici ECC sono fatte così | `sn/y3.sv`, `sn/y5.sv` (senza: `sn/y4.sv`), `f03_ecc.sv`; in `turns.py` `sn/y7.sv` | `standard.py`, classe `Run` e `span` (2591) |
| C-4 | BASSO | `LEGGIMI.md` dice "92 famiglie" di `scale.py`: sono 97 | - | `LEGGIMI.md`, riga di `scale.py` |
| C-5 | BASSO | `logic [7:0] t = a;` con `a` un ingresso (sbaglio comune di chi voleva un `wire`) si ferma, ed è giusto, ma la sezione 3 nomina solo l'`initial` che legge una porta legata a una costante | `sn/r25.sv` | `PIANO.md`, riga 173 |

Nessun valore sbagliato, nessuna differenza senza avviso, nessuna rottura, una sola fermata non scritta per nome nella sezione 3 (C-5).

## C-1 (MEDIO) — 134 secondi e 3,7 GB su un allocatore 64x64 a 3 giri

Il circuito: 64 ingressi, 64 uscite, tre giri di scelte (uscita che concede, ingresso che accetta). Ogni arbitro è una funzione che cerca dal suo puntatore: `j = p + k; if (r[j]) begin rr[j] = 1; return rr; end`.

Comando: `tools/tr.sh z01c 480` (solo traduzione e avvisi, senza il giudice). Uscita, a macchina quasi libera:
```
verilator 0.2s load 4.2s 147MB
translate 80.0s 2343MB ops 245064
notes 49.7s 3718MB
```
Le stesse righe a misure diverse (secondi di processore, macchina più carica nelle prime due):

| Lato | Giri | Traduzione | Avvisi | Memoria | Operazioni |
| --- | --- | --- | --- | --- | --- |
| 16 | 3 | 3,0 | 1,7 | 161 MB | 15.192 |
| 32 | 3 | 11,9-17,5 | 12,4 | 686 MB | 61.096 |
| 64 | 3 | 80 | 50 | 3,7 GB | 245.064 |
| 64 | 2 (`z02a`) | 47 | 33 | 2,4 GB | 135.174 |
| 64 | 1 (`z01d`) | 28 | 12 | 1,2 GB | 89.928 |
| 64, arbitri con la maschera doppia (`z03a`) | 3 | 20 | 12 | 0,5 GB | 85.705 |
| 64, la famiglia "allocator" di `scale.py` (`z04_64`) | 1 | 33 | 24 | 1,1 GB | 414.044 |

Il codice di prima (`base/`) dà a 32 gli stessi tempi: non è nato con le ultime correzioni.

**Perché MEDIO e non ALTO.** Ho provato a smentirmi. Il lavoro vero cresce con il cubo del lato (ogni lettura a un posto che cambia è una scelta fra 64), e il tempo cresce circa come quello: da 32 a 64 è 5-7 volte per 8 volte le porte. A parità di celle costa meno delle griglie 64x64 che il piano accetta già (da 1 minuto e 40 a 2 minuti e mezzo, 3 GB): qui le letture a un posto che cambia sono 24.576, circa 5 ms l'una. E 64 porte con tre giri nello stesso ciclo di clock sono il limite di quello che si scrive davvero. Con un giro, o con gli arbitri a maschera, si resta sotto il minuto. Resta un fatto non scritto: il tetto di 3 GB si passa, quindi `known.py`, `fuzz.py` e `misread.py` direbbero solo "slow". `check.py` da solo non ha quel tetto: l'ho fermato io a 4,3 GB, senza un esito. **Chi applica alla lettera "minuti su codice normale" lo conterebbe ALTO**: la scelta sta in quanto si giudica normale un 64x64 a tre giri.

Correzione: quando un vettore si legge a `p + k` per tutti i k di un ciclo, fare una rotazione sola (`{r, r} >> p`) e leggerne i bit fissi, invece di una scelta fra 64 per ogni k. Oppure scriverlo nella sezione 3, con i numeri della tabella, accanto a "scrive a un posto fra molti possibili", che oggi parla solo dei vettori sopra i 512 bit.

## C-2 (BASSO) — avviso falso sul filo letto fra due `=`
```
module arb(input logic [3:0] r, output logic [3:0] g); always_comb for (int i = 0; i < 4; i++) begin g[i] = r[i]; for (int j = 0; j < i; j++) if (r[j]) g[i] = 0; end endmodule
... always_comb begin rq = v & en; pop = '0; for (int i = 0; i < 4; i++) if (gt[i]) pop[i] = 1'b1; end   arb a(.r(rq), .g(gt));
```
`tools/sn.sh "y?.sv"`:
```
y1  NOTE a wire that a process reads between two = to something that the wire is made of: ... y1.a.r at line 2
y2
```
`rq` è fatto solo di `v` e `en`: non dipende da `gt`. L'avviso esce perché `seen_through` lavora per processo ("whatever it writes, it reads the same things"): lo stesso blocco legge `gt` per fare `pop`. Con i due conti in due blocchi (`y2`) sparisce. Il valore è giusto. Ho messo 25 errori apposta in `y1`: 6 cambiano il circuito e il giudice li vede tutti, quindi qui l'avviso non copre niente.
Correzione: in `middle` guardare da che cosa dipende il valore scritto nel filo (`g.support` di quel valore) e non tutto quello che il processo legge.

## C-3 (BASSO) — avviso falso sulle matrici ECC
```
function automatic h_t build(); int n; n = 0; build = '0; for (int v = 1; v < 64 && n < 16; v++) if ($countones(6'(v)) == 3) begin for (int p = 0; p < 6; p++) build[p][n] = v[p]; n++; end endfunction
```
`n` non arriva mai a 16 dentro il ciclo, ma `y3` ha l'avviso "may write past the end of something". Ce l'ha anche con la guardia nell'`if` (`y5`). Con `v[0] ^ v[3]` al posto di `$countones` non esce (`y4`). Escono lo stesso con `$onehot`, `$onehot0`, `^4'(v)` e `v inside {1,2,3}`; non escono con `$clog2`, `%`, `**`.
La classe `Run` prende i valori da `span`, che per queste operazioni non dà un numero solo; allora la condizione dell'`if` non è nota e `n` si dimentica. Correzione: in `span`, quando gli operandi sono numeri noti, fare il conto di `COUNTONES`, `ONEHOT`, `ONEHOT0`, `REDXOR` e `INSIDERANGE`/`inside`. Le stesse operazioni mancano in `Turns.value` di `turns.py`: `sn/y7.sv` (una funzione del circuito, `if ($countones(3'(i)) == 2 || i == 7) begin f[n] = a[i]; n++; end`) ha l'avviso falso "an index with more bits than it needs", con le condizioni scritte per esteso (`y8`) o in un `always_comb` (`y9`) no.

## C-4 (BASSO)
`len(scale.FAMILIES)` dà 97; `LEGGIMI.md` dice 92.

## C-5 (BASSO)
`tools/sn.sh r25.sv` risponde `Stop r25.t: an 'initial' that reads r25.a, which is not a register`. Il valore di un ingresso all'istante zero non è definito, quindi fermarsi va bene. Correzione: nella riga 173 del piano scrivere "che legge un ingresso, o una porta legata a una costante".

## Cosa ho verificato
- **Circa 170 circuiti giudicati** contro il C++ di Verilator: tutti "0 differenze". 101 di questi, i più piccoli, con `FRONT_PLAIN=all`. Quasi tutti dimostrati per tutti gli stati; dove la dimostrazione non arriva (crossbar, compattatore, HBM, iSLIP) il testo lo dice.
- I blocchi, scritti come li scriverei io (package, interface, struct, enum, `generate`, funzioni, parametri): griglie di moltiplicatori WS e OS, in un blocco solo e a istanze; unità vettoriale con saturazione e arrotondamento; scratchpad a banchi con interfacce; router NoC con canali virtuali e crediti; crossbar con tre tipi di arbitri; FMA a 32 bit, prodotto e somma a 16 bit, bf16; moltiplicatore Booth con somme a tre; requantizzazione; softmax con tabella calcolata; compattatori ed espansori per dati sparsi; DMA con tre passi annidati; controllore HBM a 16 banchi; cache con MSHR; coda di riordino con liste; ECC; CSR AXI-lite; FIFO fra due clock; clock spenti con un latch, anche uno dietro l'altro; divisore e scelta di clock; dati sui due fronti; register file di latch; una piccola unità intera (`w03`) e 24 copie di essa.
- **Tempi alle misure vere** (solo traduzione e avvisi, in secondi di processore). Sotto i 10 s: griglia 64x64 in un blocco (7,4), trasposta 64x64 a due banchi (7,2), shuffle di 512 byte (8,2), compattatore da 128 corsie (0,5), istogramma 64 corsie in 256 posti (1,9), crossbar 64x64 da 512 bit (1,0), coda di 64 voci con matrice d'età (3,5), register file 32x4.096 bit (5,1), prodotto 16x16x16 (2,4), 64 celle FMA a 32 bit (5,3), ROM di 4.096 voci in un `case` (1,9), bitonico da 64 (7,5), CRC e scrambler da 512 bit (1,9). Fra 20 e 25 s: griglia OS 32x32 con un processo per cella, crossbar 64x64 con un arbitro per uscita (1,7 GB), compattatore ad albero da 256 corsie. Il lettore degli alberi di Verilator e Verilator stesso si aggiungono (fino a 30 s).
- **Fermate viste**, tutte già nella sezione 3 del piano tranne l'ultima (C-5): struct non impacchettata, `sum() with`, `inout`, variabile `const`, variabile statica che conta in un `always_comb`, anello di logica vero, `initial` che legge un ingresso.
- **Errori messi apposta**: `misread.py` su 17 circuiti (`tools/mm.py`, 7-25 errori ciascuno): 173 errori che cambiano il circuito, 173 visti (`different`), 0 scusati. Fra questi, letture oltre la fine di un vettore largo, dove `can_be` potrebbe scusare. `unseen.py` su 4 circuiti: 79 visti, 0 non visti.
- **Codice nuovo**: `turns.py` con 25 forme di ciclo, ognuna in una funzione, in un `always_comb` e su un array locale (73 circuiti): l'avviso esce in tutte e tre le scritture o in nessuna, e c'è ogni volta che l'indice esce dai bit che servono. `same_for_ever` con 39 espressioni che non cambiano mai: 27 hanno l'avviso; le altre 12 le ho giudicate con `-O0` e non ci sono differenze.
- **Icarus**, circa 60 circuiti: tre differenze senza avviso, guardate una per una. Due sono di Icarus: il segno degli elementi di un vettore di vettori (`n01`, e `x1`-`x8` con `g06`); lo standard, 7.4.1, dà ragione a Verilator e a noi. La terza (`p04`) è un reset attivo basso prima del primo fronte, già scritta nella sezione 3.

## Cosa NON ho verificato
- Il giudizio delle misure vere: le griglie 32x32 e 64x64, le 64 corsie e i crossbar 64x64 li ho solo tradotti; giudicate le copie piccole. `c01` (16x16) e `c02` (64 corsie) non finiscono in 85-95 s di giudizio.
- `z01c` con il giudice: fermato a 4,3 GB, senza esito.
- Un crossbar 128x128 con un arbitro per uscita: non provato, per non passare il limite di memoria e disco.
- Quanto pesa il carico della macchina sui tempi: erano in tre a usarla. Solo `z01c` e `z04_64` sono misurati a macchina quasi libera.
- `scale.py`, `known.py`, `fuzz.py` e i generatori del progetto: non rifatti. File di ChiBench: nessuno aperto.
- I conti in virgola mobile dei miei blocchi non li ho confrontati con lo standard IEEE 754: conta solo che traduzione e Verilator siano uguali.
- Verilator lanciato su più file con `include`, `$readmemh`, moduli vuoti dei fornitori.
