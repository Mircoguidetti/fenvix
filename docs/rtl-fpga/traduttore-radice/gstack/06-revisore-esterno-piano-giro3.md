# Revisore esterno indipendente, piano "traduttore-radice", giro 3 (23/12/2026)

Ho ricevuto solo i file e la domanda. Non ho letto gli altri rapporti in `gstack/` né `/tmp/rev_*`. Non ho convertito
nessun chip o modulo di `/tmp/pub` (letti solo i testi, per contare porte e moduli).

## Verdetto: NON PULITO — 0 critici, 1 alto, 0 medi, 2 bassi

- **La strada tecnica (sezione 3) regge.** Ho scritto alla lettera i passi 4b-4d (giri di `llhd-deseq` + Modifica 2)
  sopra le funzioni della sonda e non ho trovato nessun valore sbagliato in silenzio che il piano non prescriva già di
  fermare. **Non** ho scritto i passi 4a, 6 e 9 né la fermata del passo 5 dal secondo giro: su quelli ho solo letto.
- **Il criterio 5.3 va corretto prima di scrivere il codice:** con gli ingressi scelti, la prova sul codice degli
  altri non vede gli errori M1 e M2 nei registri con reset, cioè proprio la causa che deve misurare.
- **La scelta "tutto in questo contenitore" è giusta.**

## Rilievi provati

### 1. ALTO — In 5.3 il reset attivo dal tick 0 nasconde gli errori che la prova cerca
Il piano tiene il reset attivo "per i primi 12 tick". Il banco (`banco2.py` righe 186-197) confronta registri e memorie
solo **dopo** il primo fronte: a quel punto il reset ha già riscritto il registro e un valore iniziale sbagliato (M1) o
un verso del reset sbagliato (M2) non si vede più. Resta visibile solo ciò che arriva a un'uscita prima del fronte.

Prova: "radice" con un guasto messo apposta, 3 semi × 2000 tick (`/tmp/rev_g3_est/stimolo.py`, file in `s/`):

| File | Guasto | Reset come in 5.3 | Reset tolto per i primi 8 tick |
| --- | --- | --- | --- |
| `r4.sv` (`s = 2'd2`, reset sincrono) | tolti i valori iniziali | **0 differenze**, 2 registri su 2 confrontati | DIVERSO al tick 0 |
| `r5.sv` (`posedge` di `~rst_n`) | verso del reset invertito | **0 differenze**, 2 registri su 2 | DIVERSO al tick 0 |
| `r2.sv`, `r3.sv` (registro con il solo valore di reset) | tolti i valori iniziali | **0 differenze**, il registro sparisce (1 su 2) | DIVERSO al tick 0 |

Senza guasto i quattro file danno 0 differenze in tutti e due i modi. Non è un caso raro: dei 721 moduli con un fronte
contati in `/tmp/pub`, 604 hanno un `if (reset)`. "0 diversi e almeno 30 moduli" può quindi essere vero con M1 o M2
ancora presenti.

**Correzione:**
1. Confrontare lo stato anche **dopo la prima valutazione e prima del primo fronte**. Provato
   (`prima_del_fronte.py`): 10 progetti giusti su 10 uguali; `r4` guasto dà 0 contro 2, `r5` guasto dà 0 contro 5.
2. In almeno un seme tenere il reset spento per i primi 8 tick, poi attivo per 12.
3. Rifare i guasti 2 (Modifica 2 tolta) e 3 (verso invertito) anche su alcuni moduli della parte B: devono dare
   *diverso* con gli ingressi di 5.3.
4. Un registro letto che c'è in Verilator e manca nel `.fnx` non entra nel 10% ammesso: è il sintomo di M1 (`r2`,
   `r3`) e va contato come *diverso*, o spiegato per nome.

### 2. BASSO — La regola dei nomi di reset (5.3 B) sbaglia in 39 moduli su 721, e "passa" non chiede che il modulo si muova
- "Porte con `rst` o `reset`" prende anche `S_AXI_AWBURST`, `rstrb`, `flush_but_first_i`, `reset_vector_i`.
- "Bassi se finisce in `n`, `ni`, `_n`" legge come attivi alti `nrst` (`spi_master`), `nReset` (`i2c_master_*_ctrl`),
  `rstn_i` (`edge_propagator_tx`): il modulo resta fermo nel reset.
- Prova (`nrst.py`, un registro a scorrimento con `nrst`, 1000 tick): con la regola 0 differenze e **14** stati
  diversi; con il verso giusto 0 differenze e **734**. Tutti e due contano come *passa*.
- Conto fatto leggendo i testi (`porte.py` e uno script simile): è indicativo, non esatto.

**Correzione:** reset solo se largo 1 bit e non `burst|first|strb`; basso anche per `nrst`, `nreset`, `rstn_*`; un
caso conta fra i 30 solo sopra un minimo di stati diversi (il banco li conta già, `stati_diversi`), per esempio 50.

### 3. BASSO — 5.3 B è più grande e più lenta di quanto scritto; manca un tetto di tempo per caso
- Moduli unici con un fronte, fuori dalle cartelle di prova: 721 (limite alto: non so quanti Verilator ne compila da
  soli). Il piano ne stima 200-300.
- Una memoria da 16.384 parole costa 0,065 s a tick per modo (MISURATO, `h/tcm.sv`: 5 tick 2,0 s, 55 tick 8,5 s, due
  modi): 1000 tick × 2 semi × 2 modi = circa 260 s per convertitore. `tcm_mem_ram.v` di `riscv` ha quella misura.
- Un caso piccolo con il runtime già compilato: 2,0 s (MISURATO). La stima di 3-4 s del piano è prudente.

**Correzione:** aggiornare durata e numero, mettere un tetto per caso (per esempio meno tick sopra 4.096 parole) e
scriverlo nei risultati. La scelta di dove gira non cambia.

## Provato e trovato giusto
- Circa 120 file miei in `/tmp/rev_g3_est/{c,d,e,f,g,h,j}` (temporanee, funzioni, scritture a pezzi, `unique`/`priority`,
  `casex`, memorie, array con valore iniziale, reset da filo, da porta di istanza, da espressione), oggi contro
  "radice" contro Verilator: nessun *diverso* nuovo. Gli unici rimasti sono la `z` con bit a 1 (`j/z1.sv`, il piano la
  ferma) e i nomi nei generate (`g/k23.sv`, li corregge il banco nuovo). Molti si fermano; nei registri a pezzi ho confrontato solo le uscite.
- 68 casi a caso accettati oggi, **oltre** i 600 del piano (seme 1): 68 su 68 con 0 differenze.
- Passo 4c: il testo smette di cambiare entro il secondo giro, anche su PicoRV32 (7 giri provati).
- Passo 4b: tenere il valore già messo da `llhd-deseq` è necessario e giusto (`g/k17.sv`: 3). La sonda lì si ferma, il
  piano no.
- Passo 4d: il valore iniziale 0 sugli array passa i passi di circt (7 file, 0 differenze). Con un valore diverso da 0
  (`initial` su memorie) tutti i casi provati si fermano, nessuno passa in silenzio.
- Passo 1: il file `` `default_nettype wire `` fra due file serve davvero (senza, errore di Verilator); il comando `-E`
  del piano non definisce `VERILATOR_TIMING`, come il riferimento.
- 5.1, 7 file contro Verilator senza `--public-flat-rw`: uscite diverse solo al tick 0, poi uguali per 2000 tick. Il
  criterio è raggiungibile.
- 5.1, nomi: Verilator mostra al banco anche i nomi `__V…`, `k__x`, `k___05Fx`. Guasto 4 (testo di circt): dà *diverso*
  su `pm_cr_commento` e `r66_file`, come il piano chiede.
- "685 su 2.200" casi che arrivano al confronto: rifatto dagli esiti salvati, 685.

## Domande aperte (non sono rilievi)
- Memorie oltre 16.777.215 bit: uno 0 scritto come intero unico fa fermare `circt-opt` ("integer bitwidth is limited to
  16777215 bits", `d/big.sv`). Si ferma, non sbaglia. Test: convertire `d/big.sv` con il convertitore di oggi; se passa,
  sarebbe un "passa → fermato".
- 5.2 vieta "diverso → fermato", ma il passo 7 ferma apposta la `z` con bit a 1, che oggi è *diverso*. Test: cercare
  quella forma nei casi di 5.2 e 5.3; se c'è, serve un'eccezione scritta prima.
- PicoRV32 "0 differenze senza maschera": non l'ho rifatto. Con `full_case` tenuto vedo la differenza al tick 65, come
  scrive il piano.
