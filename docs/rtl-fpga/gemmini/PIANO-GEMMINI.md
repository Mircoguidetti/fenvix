# Piano: Gemmini (acceleratore AI) nel banco di prova (17/12/2026)

Decisione di Mirko (17/12, 12:39 UTC, "si fai partire prima questo"): prima delle altre idee si aggiunge al banco
un acceleratore AI open source, Gemmini di Berkeley, perché il mercato principale sono i chip AI e finora abbiamo
misurato solo su Rocket. Il knock-out resta in riserva. Costo 0 €. File solo nuovi, in `lab/rtl-fpga/gemmini/` e
`docs/rtl-fpga/gemmini/`; motore, compilatore, interprete, fase 1 e fase 2 non si toccano (si usano da fuori).
Strumenti esterni (Gemmini, rocket-chip, firtool, Verilator) usati così come sono, fuori dal repo in
`/home/claude/strumenti/src-gemmini/`.

## Cosa ha verificato / cosa NON ha verificato (per il piano)

Verificato con prove rapide prima di scrivere il piano (MISURATO, 17/12, circa 1,5 ore):
- Gemmini al commit `25809f7` (quello che fissa Chipyard `e020744`) si compila con scalac 2.13.12 e Chisel 6.7.0
  contro il nostro rocket-chip `052ab7b`, senza errori, in 34 s. Serve solo un sostituto nostro di
  `midas.targetutils` (contatori e stampe di FireSim, nessun hardware): `lab/rtl-fpga/gemmini/scala/MidasFinto.scala`.
- Le due configurazioni nostre (`scala/FnxGemmini.scala`, stesso modulo principale e stessa ROM di Rocket grande) si
  elaborano in 8-9 s: Gemmini di serie (16 × 16, scratchpad 256 KB, accumulatore 64 KB; FIRRTL 37,6 MB) e Gemmini
  piccolo (8 × 8, solo WS, 64 KB e 32 KB; FIRRTL 28,4 MB). Il FIRRTL contiene i moduli Gemmini, Mesh e PE.
- Tre ostacoli, superati con passi nostri davanti agli strumenti (`prepara_fir.py`, `array_concat.py`,
  `prova_gemmini.py`): un modulo esterno `plusarg_reader` (diventa un modulo FIRRTL con il valore di serie, 10.000);
  440 annotazioni di enum che firtool non applica alle porte di memoria (solo nomi per le forme d'onda, tolte); un
  `hw.array_concat` (1 in tutto il circuito) che il convertitore non conosce (riscritto in un `hw.array_create`
  equivalente). Verilator e il convertitore leggono gli stessi file preparati.
- Gemmini piccolo + Rocket grande: 83.694 operazioni, 8.896 registri, 161 memorie in FNX-IR (Rocket grande da solo:
  35.293). Con il programma di prova di Rocket (Gemmini fermo) l'interprete è uguale a Verilator per 3.000 cicli
  su tutti i bit stretti, hash finale `d48b83cf4839d782`. Tempi: conversione 36 s, Verilator 133 s, confronto
  905 s (3,3 cicli/s con i tre simulatori insieme).
- NON verificato: Gemmini mentre lavora (il programma di prova non lo usa: 5.375 dei 6.201 nomi mai confrontati in
  modo stretto sono di Gemmini, perché Verilator li lascia X); Gemmini di serie nel convertitore; il compilatore
  `compila_fpga` su Gemmini; se `gemmini.h` si compila senza libc (include `stdio.h` e `math.h`).

## Obiettivo e criterio di riuscita

Un programma nella ROM che fa lavorare Gemmini (moltiplicazione di matrici int8) e scrive un valore di controllo
uguale a quello rifatto in Python; l'interprete uguale a Verilator a ogni ciclo, dal reset alla fine del programma,
sui bit stretti, e con i nomi di Gemmini confrontati davvero (la maggior parte non più X). Poi i numeri del
compilatore (operazioni, core, VCPL) e la lista delle idee da rimisurare su Gemmini.

Come si controlla (dalla revisione `plan-eng-review`, decisioni di Claude da rivedere):
- **Valore di controllo:** `prova_gemmini.py` usa il banco di `prova_rocket.py` con `--controllo`; il valore atteso
  e il segno di fine li legge dalla stessa memoria MMIO, ma il valore atteso viene dal calcolo Python di Gemmini
  (la funzione `controllo_atteso` di `prova_rocket` si sostituisce da fuori, come `mlir_da_firrtl`). Il banco rialza
  il reset a metà prova: il programma deve finire in meno di metà dei cicli, quindi `--cicli` ≥ 2 × (N + 20) + margine.
- **Nomi mai confrontati:** `--controllo` vuole `--mai-stretti-permessi`: un file nostro con ogni nome che resta X in
  Verilator e il motivo. Un nome non dichiarato ferma la prova. Soglia misurabile (revisore esterno, MEDIO):
  (a) i nomi di Gemmini nelle unità che il programma usa (Mesh e PE, controller di load, execute e store, DMA,
  scratchpad e accumulatore nelle righe scritte, ROB) devono diventare stretti, salvo eccezioni scritte una per una;
  (b) per gruppi interi il motivo basta una volta: unità mai usate (LoopConv 297 nomi, LoopMatmul 114: nel file si
  chiamano `gemmini/mod` e `gemmini/mod_1`; im2col 2), voci del TLB di Gemmini (32 nomi in `gemmini/tlb`, mai
  riempite perché la traduzione è spenta) e
  voci della reservation station oltre l'occupazione massima misurata (si riempie sempre la prima voce libera,
  `ReservationStation.scala:355`). Per occupare più voci il programma emette tutti i mvin e i compute prima del fence;
  l'occupazione massima si misura con Verilator e si scrive. Il numero di nomi di Gemmini ancora X si riporta prima
  e dopo (oggi 5.375 su 6.201).
- **Test dei passi nostri** (`test_gemmini.py`): plusarg sostituito con il suo DEFAULT e larghezza; fermata se resta
  un modulo esterno o manca DEFAULT; filtro delle annotazioni (solo EnumComponent e il BlackBoxInline del plusarg);
  `array_concat` confrontato con il risultato di `circt-opt --canonicalize` su un circuito piccolo con bit `true` e
  `false` in posizioni diverse (VERIFICATO 17/12: CIRCT stesso trasforma `array_concat(create(a, b), create(c))` in
  `create(a, b, c)`, e `aggregate_constant [true, false, false]` ha i campi nell'ordine degli operandi); fermata su un
  operando di forma non attesa.
- **PMP all'avvio (revisore esterno, MEDIO):** Gemmini non imposta il privilegio delle richieste al suo TLB
  (`DMA.scala:234`, `io.tlb.req.bits := DontCare`; nel Verilog il TLB di Gemmini ha `io_prv` = {0, risposta del PTW}, cioè U salvo nel ciclo di risposta del PTW, che
  con la traduzione spenta non risponde mai), e al reset le
  regioni PMP sono spente: in modo U il controllo nega, il TLB di Gemmini alza il bit d'errore e l'interruzione di
  RoCC, che con `mie` senza reset rende il `wfi` finale dipendente da X. Quindi il programma, prima di usare Gemmini,
  apre la PMP su tutta la memoria (`pmpaddr0` = tutti 1, `pmpcfg0` = NAPOT con R, W, X), come l'ambiente `p` di
  riscv-tests, e azzera `mie`. Si controlla in L3 con Verilator da solo che il bit d'errore del TLB di Gemmini resti
  a 0. La traduzione degli indirizzi è già spenta (`satp.mode` = 0 al reset).
- **Base giusta per L6 (revisore esterno, MEDIO):** le configurazioni Gemmini hanno il bus di sistema a 128 bit,
  Rocket grande a 64 (24 moduli TileLink a 128 bit in più). Per il confronto si genera anche Rocket grande con
  `WithSbus128` e senza Gemmini, e si contano a parte le operazioni sotto `.../gemmini/`.
- **Tetto ai cicli:** con 3,3 cicli/s il programma per il confronto lungo resta sotto circa 15.000 cicli (2 giri per il
  reset a metà: circa 2,5 ore di macchina); il programma più grande si prova solo con Verilator.

## Lavori, con la stima (ore mie, STIMATE) e il motivo

| # | Lavoro | Stima | Motivo |
|---|---|---|---|
| L1 | Prove rapide (fatte, sopra) e script di installazione a versione fissa (`installa-gemmini.sh`, come `installa-rocket.sh`; compila tutti i sorgenti di Gemmini (`CustomCPUConfigs.scala` e `CustomSoCConfigs.scala` a questo commit sono interamente commentati), e genera anche Rocket grande con bus a 128 bit) | 1,5 fatte + 1 | lo script ripete quello che ho già fatto a mano |
| L2 | Programma di prova: C senza libc, istruzioni RoCC di Gemmini scritte da noi con `.insn` dall'ISA (`GemminiISA.scala`): `gemmini.h` non si compila senza libc e chiede `rocc-software/src/xcustom.h`, che non c'è (VERIFICATO dal revisore esterno); il fattore di scala dei config è float (1,0 = 0x3F800000); PMP aperta all'avvio; mvin di A e B, preload, compute, mvout di C, per matrici 8 × 8 e 16 × 16 (4 blocchi); valore di controllo in MMIO; calcolo atteso in Python | 3-4 | il codice è corto, ma le codifiche delle istruzioni e gli indirizzi dello scratchpad vanno provati |
| L3 | Elaborazione con la ROM nuova e prova con Verilator da solo (finisce, controllo giusto, numero di cicli N) | 1 | Verilator da solo è veloce; serve per sapere N prima del confronto lungo |
| L4 | Confronto ciclo per ciclo interprete contro Verilator fino alla fine del programma, Gemmini piccolo | 1 mio + macchina | con 3,3 cicli/s, 20.000 cicli sono circa 1,7 ore di macchina (STIMATO) |
| L5 | Gemmini di serie (16 × 16): conversione, prova da fermo 3.000 cicli, stesso programma se il tempo di macchina lo permette | 2 | il circuito è circa 4 volte più grande nella parte del Mesh: memoria e tempo da misurare |
| L6 | Numeri del compilatore (`compila_fpga` da fuori, come `due_rocket.misura`): operazioni, k minimo, VCPL, confronto con Rocket | 1-2 | stessa funzione già usata per Rocket |
| L7 | Quali idee rimisurare su Gemmini (sovrapposizione, idea 7, knock-out) con un primo numero dove costa poco (per esempio: quante istanze di Gemmini restano ferme in un carico di sola CPU e in uno di sola matrice) | 2 | analisi su dati che L4-L6 danno già |
| L8 | Revisioni: piano (`plan-eng-review` + revisore esterno), codice (`review` completa + revisore), risultati (revisore fino a PULITO) | 4-5 | dai giri dei passi precedenti: 3-5 giri per documento |

Totale STIMATO: circa 16-19 ore mie (1,5 già fatte) più circa 2-4 ore di macchina per i confronti lunghi.

## Piano B (catena, dalla meno cara)

- **Le istruzioni scritte a mano danno risultati sbagliati:** B = confronto dei funct e della disposizione dei campi di rs1 e rs2
  con `gemmini.h` letto come testo (opcode e formato vengono da `GemminiISA.scala` e dalla configurazione RoCC, perché
  `xcustom.h` manca) e con la simulazione Verilator passo per passo; C = l'istruzione `LOOP_WS`
  (una moltiplicazione intera con poche istruzioni, usa anche LoopMatmul).
- **Gemmini di serie non passa dal convertitore o non sta in memoria**: B = un altro passo nostro davanti al
  convertitore come per `array_concat`; C = si resta su Gemmini piccolo (8 × 8), che passa già, e si scrive il limite.
- **Il confronto lungo è troppo lento**: B = programma più corto (un solo blocco 8 × 8, pochi migliaia di cicli); C =
  confronto in due tempi (Verilator salva lo stato a un ciclo, l'interprete riparte da lì) solo se il banco lo
  permette già, senza toccarlo.
- **L'interprete diverge da Verilator su Gemmini**: si trova il primo ciclo e il primo segnale diverso; se la causa è
  nel convertitore o nell'interprete (file che non posso toccare) mi fermo su quel punto e lo scrivo al coordinatore
  con la prova; B = un passo nostro davanti, se la causa è una forma dell'MLIR che si può riscrivere in modo
  equivalente.
- **La strada Gemmini su rocket-chip `052ab7b` si rompe** (non successo finora): B = rocket-chip `c7aabd2`, quello di
  Chipyard `e020744`, compilato a parte; C = un altro acceleratore AI open source in Verilog (per esempio NVDLA
  piccolo), dalla strada Verilog del convertitore.

## Cosa non si fa

Niente knock-out fine né altre idee in questo passo; niente Java; niente spese; nessun file fuori dalle due cartelle.
