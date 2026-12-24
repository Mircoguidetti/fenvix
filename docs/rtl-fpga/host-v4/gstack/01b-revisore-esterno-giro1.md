# Revisore esterno, giro 1: il piano di H1 (24/12/2026)

**Rilievi: 0 critici, 0 alti, 3 medi, 4 bassi. Verdetto: PULITO.**

Chi costruisce esattamente questo piano ha le nove prove di chiusura del §3 di `CONTROLLO-24-12-e2.md`, tranne un pezzo della prova 8 (B4). I tre medi si correggono con una riga ciascuno: conviene farlo prima del codice.
File letto: `docs/rtl-fpga/host-v4/PIANO.md` (sha256 `e11d15b7…`). Revisore: un'altra istanza di Claude, solo file e domanda.

## Cosa ha verificato / cosa NON ha verificato
- **Provato sul circuito, il punto più rischioso (§4.3 e §4.5): regge.** In una copia di `scambio-pcim/bench/real_cores.cpp` il credito torna solo a ciclo completo. Sono errori: un lotto di un'altra corsa, un ciclo fuori dai Q aperti, un doppione. Core v4 e scambio veri in Verilator, 1-4 FPGA, host che guarda gli anelli a intervalli a caso, fino a 5-4.000 cicli: **588 casi, 0 sbagliati, 0 blocchi**, di cui 252 con Q messo a 1 apposta. Controllo: se un ciclo su 8 non rende il credito, i casi finiscono in "machine stuck" o "the transport does not empty", quindi la prova vede i blocchi.
- **Letto nel codice, il piano dice il vero su:** registri 0-15 con un accesso solo, 18-20 e memoria di ogni core; 0x08, 0x0C, 0x30; zona 5; "gli errori non si spengono da soli"; la fine della corsa (stato 0 **e** j giusto); la regola dell'host reattivo sempre vera con V = 1 (`modello_v4.py`: ogni `XSEND` ha t + L ≤ VCPL); `xs_open` per primo; la sequenza di `reset`, uguale ai 5 passi di E2; i codici d'errore ammessi dal nucleo; il numero di corsa e j a 32 bit.
- **NON verificato:** il credito a ciclo completo dalla CL intera con le porte della shell (l'ho provato sui core con lo scambio, senza il ponte); PicoRV32; le durate; la shell vera. Non ho lanciato le prove di E2.
- **Non provato, quindi non è un rilievo:** il §3 non dice con quali conti si svuota il trasporto quando si apre un altro programma sulla stessa CL (quelli del programma di prima). Le prove 2 e 3 lo coprono.

## Medi
**M1. L'orologio della prova con la CL intera torna indietro quando si cambia FPGA.** §2 dice `now` = `pf_ns`, e §6 dice che `cl.c` gira com'è con la shell finta della fase 3. Lì però ogni FPGA ha il suo orologio:
`fase3/banco/piattaforma_cl.cpp:53` `long ora() { return F.cicli[F.cur]; }`, `:54` `passo()` fa salire solo quello della FPGA scelta, `:531` `pf_ns` = `ora() * 4`.
Prova (il file vero, con una CL vuota e 2 FPGA; 1.000 cicli sulla 0, poi `pf_scegli(1)`):
```
now with FPGA 0 selected: 4000 ns; right after, FPGA 1 selected: 0 ns; t1 - t0 as uint64: 18446744073709547616; > 1 s: 1
```
Con 2-3 FPGA il tempo massimo del §4.6 può scattare subito, o non scattare. Sulla macchina vera non succede (`CLOCK_MONOTONIC`).
**Correzione:** scrivere nel §6 che nel banco `now` viene da un orologio solo, quello della simulazione, come fa già `exchange-shell/tests/cores_sdk.h:36` (`mem.cycle`).

**M2. Senza lotti di ingresso, "si mandano i gruppi finché ogni lotto ha meno di Q copie in viaggio" (§4.2c) non si ferma mai.** Un programma così è valido: un ingresso che il circuito non usa non è un errore (ISA §8). Il nucleo vuole comunque il gruppo di ogni ciclo prima delle sue uscite (`runtime-host/src/run.c`, "outputs of a cycle without its inputs").
Prova: un programma con un ingresso non usato e un'uscita, accettato da `modello_v4` e da `carica4`; il nucleo vero compilato in una copia; una strada finta che segue la regola del piano.
```
N 100000 chunk 0: ... groups asked before the first output 65536; peak 2 MB
N 200000000 chunk 4000000000: ... groups asked before the first output 200000000; peak 764 MB
N 1000000000 chunk 4000000000: code 10 (bench, inputs of cycle 268435440: host memory exhausted)   [tetto di 2 GB]
```
Mentre chiede, l'host non svuota gli anelli (`SCAMBIO.md` §4 regola 5). Con i pezzi di serie il risultato resta giusto, ma il banco viene interrogato 65.536 cicli avanti.
**Correzione:** un gruppo di k parte solo se k è meno di Q cicli oltre l'ultimo ciclo completo, oppure al più Q gruppi per giro e per ciclo consegnato quando non ci sono lotti di ingresso. Più un programma senza lotti di ingresso nella prova 2.

**M3. Il piano non dice quale FPGA è la numero i per OCL e DMA, e i due pezzi che riusa non sono d'accordo.** `xs_open` salta gli slot vuoti o senza scambio (`exchange_platform.c:112` e `:122`) e scrive lo slot vero in `slot[i]` (`:124`). Le funzioni `pf_*` usano invece `SLOT0 + cur` (`piattaforma_vera.c:28`).
Prova: con lo slot 0 vuoto e il 2 senza scambio, la prova `skipped_slots` di `host_test.c:99-105`, rifatta in una copia, dà `slot[0] == 1 && slot[1] == 3` e passa. Per `pf_*` la FPGA 0 è lo slot 0 e la 1 è lo slot 1. Chi unisce i due carica la FPGA 0 in uno slot e ne accende lo scambio in un altro.
Nessuna prova del piano lo vede: nel banco lo slot è sempre uguale al numero (`cores_sdk.h:15`).
**Correzione:** nel §5, "registri, DMA e scambio della FPGA i usano tutti `slot[i]` di `xs_open`", e un caso con uno slot saltato fra le prove. Dire anche in quale file sta la porta vera: la tabella del §1 non nomina né `piattaforma_vera.c` né un suo sostituto.

## Bassi
**B1. "Nessuna misura scritta a mano, tranne quelle fisse nell'ISA (R, Rn)" (§2) non è vero.** `carica4.py:71` rifiuta Q sopra `QMAX` = 4, e nessun registro lo dà: 18-20 hanno L, NX, NY, W, CP, CN, NLOT, NAG, XF, NRIGHE, NRAC, NCON, P, DT, DP (`fnx4_macchina.sv:297-299`). Anche `MARGINE_CODA` = 4 viene dal circuito. E Rn non è fisso nell'ISA: "Rn è un parametro" (`ISA-v4.md:432`), è fisso nel core.
**Correzione:** elencare le costanti del core che non si leggono (R, Rn, Q massimo, margine della coda), in un posto solo.

**B2. Gli avvisi del caricatore non ci sono.** ISA §8 (`ISA-v4.md:379`): un ingresso senza voci "non è un errore, ma il caricatore la dice all'host". `carica4.py:83` lo fa, e il nucleo ha la funzione apposta (`warnings`, `fnx_backend.h:51`). Prova: `grep -n "warnings\|avvis" PIANO.md` non trova niente.
**Correzione:** `warnings` dà le righe di `avvisi`, e la prova 1 le confronta.

**B3. Una prova del disegno è caduta senza dirlo.** `DOPO-parte-v4.md:51-52` chiede le sequenze a caso anche contro l'interprete RTL di `genera_v4`, "riferimento che non conosce l'ISA". Nel piano la macchina della prova 2 è `motore4.cpp` (§6) e il riferimento è `motore4.Macchina`, cioè lo stesso `motore4.cpp`: un errore lì dentro sta da tutte e due le parti. L'incarico chiede solo il modello, quindi non manca una prova di chiusura.
**Correzione:** aggiungere l'interprete per i programmi di `genera_v4.py`, o scrivere perché si toglie.

**B4. La prova 8 è più corta dell'incarico.** Il §3 punto 8 dice: "Se E3 è già sul ramo si usa il suo banco a due orologi, e se il circuito chiede all'host di togliere il reset, quel passo entra in H1". Il piano tiene il reset (in cima, fra le cose che non si fanno), ma la riga 8 non nomina il banco a due orologi.
**Correzione:** aggiungerlo alla riga 8.

## Come rifare le prove
Tutto in `/tmp/rev-h1-plan-ext`, fuori dal repository: `ns/` (M1), `grp/` (M2), `slot/` (M3), `cp/lab/rtl-fpga/scambio-pcim/bench/go.py` (credito a ciclo completo; `Q1=1` per Q = 1). La cartella è provvisoria.
