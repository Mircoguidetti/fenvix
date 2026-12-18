# N5: più clock e reset asincrono (U6) — progetto (18/12/2026)

Richiesta: Mirco, 18/12 09:26 UTC ("si" al compito N5 di `controllo-piano/CONTROLLO.md` r. 265-301). Costo 0 €.
Questo file è il piano tecnico da passare da `plan-eng-review` e dal revisore esterno **prima del codice**.
Base: `PROVA-DIVISORE.md` (passo 1, giro 5 pulito) in questa cartella.

**Cosa vendiamo e a chi (riga di riferimento, `PIANO-v4.md` r. 36-38):** ore di simulazione RTL più veloci di
Verilator, dentro la CI, a startup di chip che usano Verilator. N5 serve perché il motore oggi accetta solo chip con un
clock (contratto FNX-IR §1), e 4 aziende IA su 13 hanno più clock (`aziende-ai/ANALISI.md` r. 469, RIPORTATO).

Etichette: MISURATO, STIMATO, RIPORTATO, DICHIARATO come nel resto del progetto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (programma, oggi):** il convertitore di oggi ferma i clock generati, i due domini di clock e il reset
  asincrono attivo basso (`PROVA-DIVISORE.md`; MLIR di prova in `/tmp`: `comb.xor(rst_n, true)` per il reset attivo
  basso, `seq.clock_inv` per `negedge`); il FIFO a due clock pubblico `dpretet/async_fifo` (licenza MIT, commit
  `606b27e`) si scarica e il convertitore di oggi lo ferma al reset attivo basso (`sync_r2w/wq2_rptr`, MISURATO);
  il banco della fase 1 (`banco/confronto.py`, `banco/verilator.py`) si può usare da fuori: `confronta()` vuole solo
  oggetti con `imposta/valuta/fronte/stato` (letto nel codice).
- **Verificato (lettura):** il compilatore della fase 2 legge solo FNX-IR v0 e copia `f.clock` (es.
  `fase2/compilatore/compila_fpga.py` r. 52); 24 file Python fuori dalla fase 1 (fase 2, gemmini e altri) importano
  `converti` o `interprete` (grep -l, MISURATO): per questo il codice nuovo sta in una cartella sua e la v0 non cambia, tranne il controllo Q5 (D7).
- **NON verificato:** che `dpretet/async_fifo` passi tutti i controlli del convertitore dopo il reset; quanto costano
  in istruzioni le abilitazioni (si misura in T7); il comportamento al ciclo 0 del reset attivo basso (si misura in T5).

## Decisioni (da rivedere con plan-eng-review)

**D1. Dove sta il codice.** Cartella nuova `lab/rtl-fpga/n5-clock/fnxir2/`. I moduli usano la v0 da fuori: `Fnx2`
(sottoclasse di `fnx.Fnx`), `Convertitore2` (sottoclasse di `converti.Convertitore`), `Interprete2` (nuovo),
`abbassa.py` (v2 → v0), banco a più clock (usa `banco/verilator.py` e `banco/confronto.py` senza cambiarli).
Nessun file della v0 cambia, tranne D7. Motivo: la fase 2 e gemmini importano la v0; un chip a un clock deve dare un
`.fnx` v0 **identico byte per byte** a oggi (prova in T8).

**D2. FNX-IR v2 (solo dentro convertitore e interprete).** Testo `fnxir 2`, uguale alla v0 più:
- `clock NOME PERIODO FASE` una riga per clock (periodo e fase in tick base, periodo pari ≥ 2: il fronte di salita
  è al tick `t` con `(t - FASE) mod PERIODO == 0`, quello di discesa a `PERIODO/2` dopo);
- `reg ... dominio D` e `memw ... dominio D`, con `D = NOME` (salita) o `NOME~` (discesa, da `seq.clock_inv`);
- `reg ... areset %R %V`: reset asincrono (R 1 bit attivo alto, V costante), che oggi S8c-bis scrive solo come mux.
Lettore stretto come la v0 (ogni cosa fuori regola è un errore). Il compilatore non vede mai la v2.

**D3. Da v2 a v0 (`abbassa.py`).** Tick attivi = tick in cui c'è almeno un fronte usato da un registro o da una
memoria, nel periodo comune H = mcm dei periodi; L = numero di tick attivi in H. Un registro `interno` `fnx_tick` di
⌈log2 L⌉ bit conta 0..L-1 (parte da 0). Abilitazione del dominio D: `const 1` se D ha un fronte in ogni tick attivo,
altrimenti OR di `eq(fnx_tick, s)` per i tick `s` di D. Registro di D: `next = mux(en_D, d, q)`; con reset
asincrono `next = mux(R, V, mux(en_D, d, q))` (il reset vale anche fuori dai fronti); letture con `mux(R, V, q)` come
oggi. Memorie: abilitazione di ogni `memw` `and` en_D; i registri di ritardo delle porte di lettura stanno nel
dominio della porta. Clock della v0 in uscita: `fnx_clock_base`. Con un solo dominio e periodo 2 non si aggiunge
niente (uscita uguale alla v0). L > 65.536 → errore.

**D4. Dichiarazione dei clock.** Opzione `--clock NOME=PERIODO[@FASE]` (tick base). Senza opzioni e con un solo
clock: comportamento v0. Più clock senza `--clock` per ognuno → errore con il messaggio di cosa scrivere. Un clock
non dichiarato o non intero non si può scrivere: è la regola "solo rapporti interi" del piano.

**D5. Cosa si ferma nella v1 (messaggio, mai risultato sbagliato).** Clock generati da registri o logica (misura del
passo 1: il risultato dipende da `<=`/`=` e dal simulatore); reset asincrono che non viene da una porta (quattro
controesempi del passo 1); clock usati come dati; `seq.clock_gate` e `seq.clock_mux` (non provati: fuori v1,
piano B sotto); porte di clock con abilitazione scritte come logica (sono clock generati).

**D6. Reset asincrono da porta, anche attivo basso.** Si accetta `comb.xor(porta, 1)` come reset attivo basso
(oggi fermato da S8c-bis). Valore V costante come oggi. Limite scritto: il reset cambia solo all'inizio di un tick;
un impulso più corto di un tick non esiste nel modello (uguale a Verilator ai fronti, diverso fra due fronti).
Rischio da misurare in T5: al ciclo 0, `rst_n` già basso non dà un fronte in Verilator (stessa cosa vista con `r2`
nel passo 1). Piano B: il banco mette `rst_n = 1` prima del ciclo 0 e lo abbassa al ciclo 0 (fronte vero), e il
limite si scrive nel contratto.

**D7. Correzione del controllo Q5 nella v0** (buco trovato al passo 1: 5 design accettati e sbagliati in silenzio).
Controllo rovesciato: una variabile scritta con `=` in un blocco con fronte, direttamente o in una funzione o task
chiamati da lì, si accetta solo se nessun'altra parte del design la nomina. Si cambia `converti.py`
(`bloccanti_letti_da_altri_blocchi`), con test sui 5 file × 2 varianti di `controesempi/` più un generatore di casi
a caso; prova che i test della fase 1 passano e che il `.fnx` di PicoRV32 è uguale prima e dopo. Piano B: fermare
ogni `=` su una variabile che sopravvive al blocco (più severo).

**D8. Interprete2 (giudice indipendente).** Simula la v2 direttamente, senza passare da `abbassa.py`: a ogni tick
attivo calcola tutto dai valori di inizio tick, poi aggiorna solo registri e memorie dei domini con un fronte; reset
asincrono con priorità. Tre modi che devono dare lo stesso risultato: Verilator; Interprete2 sulla v2; interprete
v0 (non cambiato) sul `.fnx` abbassato.

**D9. Banco a più clock con Verilator.** Sottoclasse di `ModelloVerilator`: i clock oltre al primo passano come
ingressi di 1 bit (così `compila()` non cambia). A ogni tick base **reale** (anche quelli non attivi, perché una
discesa non usata non deve sparire) si mettono i livelli dei clock e si chiama `eval`; gli ingressi cambiano solo
all'inizio di un tick attivo, prima dei fronti; le uscite si leggono prima dei fronti, come oggi.

**D10. Guscio della fase 5 con più clock.** Il guscio non esiste ancora (grep in `lab/`: solo le stime di `ordine-uvm/margine.py`, nessun codice). Lavoro di N5: scrivere
la regola nel contratto e una funzione `tick_da_fronti()` provata nel banco D9: il guscio passa gli ingressi al
motore a ogni tick attivo (cioè a ogni fronte usato di qualsiasi clock), con i valori di prima del fronte.

## Lavori, stime e motivi (stime da senior, STIMATO)

| # | Lavoro | Stima | Motivo |
|---|---|---|---|
| T1 | `Fnx2`, testo v2, lettore stretto, contratto `contratti/FNX-IR-v2.md` | 1 g | come la v0, più 3 righe nuove |
| T2 | `Convertitore2`: domini per registro, porta di memoria e ritardi; `--clock`; negedge; fermate D5 | 1,5-2 g | il convertitore v0 chiama `_usa_clock` in 4 punti; domini anche nei registri di ritardo |
| T3 | `abbassa.py` (D3) | 0,5-1 g | logica semplice, ma tick attivi e memorie vanno provati |
| T4 | `Interprete2` e banco Verilator a più clock (D8, D9) | 1-1,5 g | il banco della fase 1 si usa da fuori |
| T5 | Reset attivo basso (D6), con la prova del ciclo 0 | 0,5 g | come da piano |
| T6 | Prove contro Verilator: chip nostro (2-3 clock, negedge, memoria fra domini, reset attivo basso) e `dpretet/async_fifo` (2 clock, reset attivi bassi), 3 modi (D8), rapporti diversi (1:1, 1:2, 2:3) | 1,5-2 g | come da piano (3-4 g per T4+T6) |
| T7 | Misura del costo: istruzioni in più per le abilitazioni sul chip nostro e sul FIFO (compilatore della fase 2 usato da fuori) | 0,25 g | "costo nascosto da misurare" in CONTROLLO.md |
| T8 | Uguaglianza v0: chip a un clock danno lo stesso `.fnx` (test della fase 1, PicoRV32) | 0,25 g | D1 |
| T9 | Correzione Q5 (D7) | 0,5-1 g | nuovo, nato al passo 1 |
| T10 | Guscio con più clock (D10) | 0,5 g | il guscio non esiste: solo regola e funzione |
| T11 | gstack e revisore (questo piano, codice, risultati) | 1,5 g | come da piano |
| | **Totale** | **9-12 g, 0 €** | piano: 8,5-11,5 g; +0,5 per T9 (nuovo) |

Ordine: T1 → T2 → T3 → T4 → T5 → T6 → T7, T8; T9 in mezzo (non dipende dagli altri); T10 dopo T6.

## Piani B

- **T2/T3 non tornano esatti su un rapporto:** si restringe la v1 ai rapporti provati (es. solo 1:N) e il resto si
  ferma con un messaggio.
- **`dpretet/async_fifo` si ferma per un'altra forma non supportata:** secondo design pubblico a due clock
  (FIFO asincrono di `alexforencich/verilog-axis` o di ZipCPU, da scegliere guardando licenza e forme), poi un
  terzo; se nessuno passa, lo si scrive come fallimento di T6 con le forme che mancano.
- **Il costo delle abilitazioni (T7) è alto:** si misura quanto e si propone a Mirco un'abilitazione nel motore
  (cambia ISA e compilatore, quindi fuori da N5).
- **D7 ferma design veri:** piano B di D7.
- **Ultima opzione:** spedire la v1 con un clock base più reset attivo basso e i limiti scritti.

## Rischi da guardare nella revisione

1. Ordine dei fronti nello stesso tick (salita di A e discesa di B insieme): nel modello tutti leggono i valori di
   inizio tick; in Verilator i due clock cambiano nella stessa `eval` (stessa cosa se nessun clock è generato).
2. Memorie lette in un dominio e scritte in un altro: la lettura `memr` vede lo stato di inizio tick; le porte con
   latenza ≥ 1 hanno ritardi nel dominio della porta.
3. La duplicazione di `_scrivi_porte`/`_porta_lettura` va evitata: domini assegnati con una pila dentro i metodi
   sovrascritti, perché `val()` è ricorsivo e una porta può convertirne un'altra a metà.
