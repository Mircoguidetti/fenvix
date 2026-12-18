# Revisore esterno, giro 5: `PROVA-DIVISORE.md` (18/12/2026)

Revisore: istanza di Claude nuova. Ha avuto solo i file e la domanda. Non ha letto gli altri file in `gstack/`
(ha visto solo i loro nomi con `ls`, per controllare che quelli citati esistano).
File controllati: `docs/rtl-fpga/n5-clock/PROVA-DIVISORE.md` e `lab/rtl-fpga/n5-clock/prova-divisore/` (ramo
`claude/agenti`, commit `e793ea1`). Strumenti: Verilator 5.054, CIRCT 1.165 (`source /home/claude/strumenti/ambiente.sh`).
Ho compilato tutto in `/tmp/rev5`. Nel repo non ho cambiato niente tranne questo file.

## Esito: **pulito** (0 critici, 0 alti, 0 medi, 1 basso)

## (1) I programmi misurano quello che dice il documento?

Sì. Ho letto `prova.py`, `banco.cpp`, `prova_rs.py`, `banco_rs.cpp`, `prova_g.py`, `prova_rs0.py`, `prova_q.py`,
`banco_q.cpp` e `misura_q5.sh`. I modelli V e N in `prova.py` sono quelli descritti nel documento (`b` prende `a_k`
oppure `a_{k+1}` quando `dv` sale). `prova_rs.py` e `prova_g.py` usano lo schema S8c-bis descritto: lettura
`mux(r, v, q)`, `next = mux(r, v, dato)` e `r` letto a inizio ciclo. `prova_q.py` usa l'interprete FNX-IR vero
sul `.fnx` scritto dal convertitore. `misura_q5.sh` crea davvero la variante `r_o = r1` (con `grep` controlla che
la riga sia stata sostituita). Scrive "ACCETTATO" solo se il convertitore ha scritto un `.fnx` non vuoto. Ho
controllato anche a mano: il convertitore su `q.v`, `qc.v` e `qvf.v` esce con codice 0 e non dà avvisi.

## (2) I numeri escono rifacendo le prove?

Sì, tutti, compresi quelli segnati RIPORTATO.

| Cosa | Comando (in breve) | Mio risultato | Documento |
|---|---|---|---|
| `div.v`, V / N, semi 5, 11, 23 | verilator + `prova.py` | V 9954 / 9966 / 9946; N 0 / 0 / 0; c 0; dv/a 0 | uguale |
| `div_bloccante.v` | verilator `--prefix Vdiv` + `prova.py` | V 0; N 9954 / 9966 / 9946 | uguale |
| `div.v` con arcilator (RIPORTATO) | `circt-verilog --ir-hw`, `arcilator --state-file`, `llc` di CIRCT, banco C mio (`/tmp/rev5/arc/banco_arc.c`) | V 0; N 9954 / 9966 / 9946 | uguale |
| `rs.v` seme 7 | `prova_rs.py` | 1 differenza (ciclo 0), 492 cambi, 5267 cicli con r2 alto | uguale (anche semi 11 e 23: 1 differenza, ciclo 0) |
| `g.v` | `prova_g.py` | 1904 / 1146 / 1505 | uguale |
| `rsC.v` | `prova_rs0.py` | 4973 / 5578 / 4913; con `r2 <= r1`: 0 / 0 / 0 | uguale |
| `rsD.v` (RIPORTATO) | `prova_rs0.py` | 5199 / 5795 / 5162 | uguale |
| `rp.v` (RIPORTATO) | modello mio, S8c-bis composto: `s` con reset da porta, `x` con reset da `s` (`/tmp/rev5s/prova_rp.py`) | 1409 / 1214 / 1797 | uguale |
| Sincronizzatore classico (RIPORTATO, "0 differenze") | `cls.v` mio (`r1`, `r2` con reset asincrono a 1 dalla porta) + modello composto | 0 / 0 / 0 | uguale |
| Tabella Q5 | `bash .../misura_q5.sh` (59 s) | 10 righe, tutte ACCETTATO, 5061 / 5092 / 5006 | uguale a `risultato_q5.txt` |
| MLIR uguale con `=` e `<=` (RIPORTATO) | `converti.mlir_da_verilog`, tolte le `loc`, `diff` | uguale per `div.v` / `div_bloccante.v`, `q.v` / `q.v` con `<=`, `rsC.v` / `rsC.v` con `<=` | uguale |
| PicoRV32, controllo rovesciato: 0 casi (RIPORTATO) | `verilator --json-only --top-module picorv32`, script mio (`/tmp/rev5s/rov.py`): scritture con `=` nei 9 blocchi con fronte, anche dentro funzioni e task chiamati, poi chi nomina quelle variabili fuori dal blocco | 5 variabili (`next_irq_pending`, `set_mem_do_*`, `current_pc`), nessuna nominata fuori dal blocco: 0 casi | uguale |
| Il convertitore ferma `div.v`, `g.v`, `rsC.v`, `rsD.v`, `rp.v` | `converti.py verilog ... --top` | `div.v`: "clock non è un ingresso del modulo"; gli altri: errore S8c-bis | uguale |
| Fonte arXiv 2502.19348 §5.1.4 | lettura del PDF | "its events are allowed to execute in any order" | uguale |
| Righe 283-284 di `CONTROLLO.md` | `sed -n 280,286p` | contengono le due frasi citate | uguale |
| "Nessun file del convertitore ... toccato" | `git show --name-only` sui 6 commit N5 di oggi | toccano solo cartelle `n5-clock`; l'ultimo cambio a `fase1/fnxir/` è del 16/12 | vero |

Ho provato anche altre forme di clock generato (divisore in un sotto-modulo, `clk & dv`, `always @* g = dv`, `~clk`):
il convertitore di oggi le ferma tutte con "clock generato: non supportato in v0". Non è un errore del documento:
è una conferma in più per la decisione della v1.

## (3) Le decisioni per la v1 seguono dai dati?

Sì.
- **Clock generati fermati nella v1.** Con lo stesso MLIR (verificato) Verilator dà N oppure V a seconda di `<=`
  o `=`, e arcilator dà V (verificato). Il convertitore quindi non può scegliere il modello giusto: la decisione
  segue dai dati.
- **Reset asincrono da registro fuori dalla v1.** Ho rifatto i quattro controesempi: tutti danno molte differenze
  con lo schema, e tutti sono fermati dal convertitore di oggi. La decisione segue dai dati.
- **Q5.** La soluzione è dichiarata "non ancora provata" e la tabella "non completa". Non ho trovato frasi che
  presentino la soluzione come provata.

## (4) Frasi con "esatto", "accettato", "fermato", "0 casi"

- "fermato" / "si ferma": vero per `div.v`, `div_bloccante.v`, `g.v`, `rsC.v`, `rsD.v` e `rp.v` (misurato).
- "accettato" / "ACCETTATO": vero per i 5 file Q5 nelle 2 varianti (misurato).
- "0 differenze" e "0 casi": veri per `div.v` modello N, `div_bloccante.v` modello V, arcilator modello V,
  `rsC.v` con `<=`, il sincronizzatore classico e PicoRV32 (misurato).
- "esatto": la parola non compare nel documento.

## Rilievi

### BASSO 1: "In quattro giri ogni revisore ne ha trovato uno nuovo" (sezione Q5)

La frase dice più di quello che dice lo stesso documento. La sezione "Revisioni" e la frase di inizio della
sezione Q5 ("Il revisore esterno del giro 2 ha trovato... i giri 3 e 4 ne hanno trovati altri") dicono un'altra
cosa: buchi nuovi di Q5 sono arrivati solo nei giri 2, 3 e 4. Nel giro 1 nessun revisore ne ha trovati. Nei
giri 2 e 4 la review gstack non ha trovato buchi nuovi (nel giro 4 ha visto che `qc.v` era una copia di `q2.v`).
Prova: il testo della sezione "Revisioni" del documento stesso. Effetto: nessuno sui numeri né sulle decisioni.
La conclusione ("un controllo che elenca le forme una per una resta aggirabile") resta sostenuta dai 5 file.
Correzione proposta: "Nei giri 2, 3 e 4 sono arrivati buchi nuovi".

## Note senza voto

- "Commit `bbb60a4`" è il commit di Verilator v5.054 (`installa.sh` r. 48), non un commit del repo: è giusto, ma
  si può leggere male.
