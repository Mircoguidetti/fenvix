# Piano: i test RISC-V del PicoRV32 sul modello del motore, contro Verilator (fase 5, 23/12/2026)

Riga del piano: `PIANO-v4.md`, fase 5, "riscv-tests e benchmark sul modello". Qui solo PicoRV32, solo sul modello C++,
0 €. Rocket, `$display`, `$finish` e benchmark vengono dopo (deciso nel controllo del 23/12).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (cercato il 23/12 in tutto il repo: `riscv-tests`, `rv32ui`, `rv64ui`, `tohost`, `dhrystone`,
  `coremark`):** la misura non esiste. Ci sono solo righe di piano. Il PicoRV32 è già uguale a Verilator per 621.533 cicli
  su un programma nostro (`fase2/risultati/confronto-verilator-oggi.txt`): quella corsa non si rifà.
- **Verificato (letto nei sorgenti, commit `ef203c2` di YosysHQ/picorv32, lo stesso di `installa.sh`):** la cartella
  `tests/` ha 45 programmi `.S`, presi da riscv-tests (`tests/README`). Se passano scrivono `<nome>..OK\n` a 0x10000000 e
  saltano a `<nome>_ret`; se sbagliano scrivono `ERROR\n` ed eseguono `ebreak`. Il banco (`fase1/banco/banco_pico.py`)
  riceve già i caratteri a 0x10000000 e il valore di fine a 0x10000004. Quindi `$display` non serve.
- **Verificato (MISURATO, prova del 23/12):** i 45 programmi si compilano con il clang 18 di sistema, l'avvio nostro
  (`start.S`) e il `link.ld` della fase 1; da 236 a 1.748 byte. Istruzioni di moltiplicazione e divisione solo in 8:
  mul, mulh, mulhsu, mulhu, div, divu, rem, remu.
- **Verificato (MISURATO nel giro 1 della revisione e rifatto):** il PicoRV32 con `ENABLE_MUL=1` non si converte.
  `converti.py` si ferma con un messaggio (H6-bis) su `next_rd[j +: CARRY_CHAIN]` di `picorv32_pcpi_mul`, dentro un
  `for`; con `CARRY_CHAIN=0` si ferma Verilator. Con `ENABLE_FAST_MUL=1` ed `ENABLE_DIV=1` si converte, ma il banco si
  ferma: moltiplicatore e divisore stanno in un blocco `generate` e `fase1/banco/vlib.cpp` non legge lo stato lì dentro
  (limite già scritto in `FNX-IR.md` §5).

## 1. Le scelte
- **S1. Cartelle nostre:** `lab/rtl-fpga/fase5/riscv-tests-pico/` e `docs/rtl-fpga/fase5/riscv-tests-pico/`. Fase 1 e
  fase 2 si leggono al commit `83607f9c` e non si cambiano: `run_tests.py` si ferma se le cartelle `fase1/` e `fase2/`
  sono diverse da quel commit.
- **S2. I programmi non si modificano.** Al posto di `firmware/start.S` (che usa interruzioni) c'è `start.S`:
  registri a 0 (partono X), salto al programma, e al ritorno 0x600D a 0x10000004 e `ebreak`. Un programma per corsa,
  così un errore ha un nome.
- **S3. Due chip.** `base`: il PicoRV32 già convertito (37 programmi). `muldiv` (tutti i 45): `chip_muldiv.v`, un modulo
  nostro con tre moduli non modificati di `picorv32.v`: il core con `ENABLE_PCPI=1` e, sulla sua porta PCPI,
  `picorv32_pcpi_fast_mul` e `picorv32_pcpi_div`, gli stessi che il core si mette da solo con `ENABLE_FAST_MUL` ed
  `ENABLE_DIV`. Fuori dal `generate` il banco li legge, e il confronto resta quello della fase 1 senza una riga nostra.
  Il moltiplicatore lento (`ENABLE_MUL`) resta fuori: chiede un cambio del convertitore.
  In più un programma nostro, `ours/sltu.S` (giro 2 della revisione), su tutti e due i chip e contato a parte: nei 45
  l'istruzione `sltu` non c'è mai e `sltiu` una volta sola.
- **S4. Confronto:** `confronta` della fase 1 e `ModelloComeInterprete` della fase 2, usati così come sono: uscite e
  tutto lo stato uguali a Verilator a ogni ciclo sui bit stretti (regola P1, due Verilator). Compilatore con F = 1 e k = 4
  (lo stesso k della misura di `confronto-verilator-oggi.txt`). Una fermata per copertura dei nomi (H5) è un limite del
  banco: si riporta con un nome diverso da una differenza di valore.
- **S5. Seconda corsa, senza Verilator:** in `confronta` il banco è guidato dalle uscite di Verilator. Ogni
  programma si rifà con il banco guidato dal solo modello, come succederà nel prodotto: stesso testo, stesso valore di
  fine, stessi cicli e stessi accessi alla memoria. Controlla la strada che userà il prodotto; non è una prova
  indipendente dalla prima, perché se la prima passa il banco dà gli stessi ingressi.
- **S6. Un programma è passato solo se** nessuna `Differenza`, testo esattamente `<nome>..OK\n`, valore di fine 0x600D,
  chip fermo con `trap` prima del tetto di cicli, e S5 uguale. Alla fine: esattamente i 37 e i 45 nomi attesi (più `sltu`), scritti
  nel programma; e i nomi mai confrontati in modo stretto in **nessuna** delle corse devono essere esattamente quelli
  dichiarati, con il motivo in `run_tests.py`: le uscite `pcpi_insn` e `trace_data` per `base`, solo `trace_data` per `muldiv`.

## 2. Prove che il confronto vede gli errori (`faults.py`)
1. Un programma con un valore atteso sbagliato (copia di `add.S` in una cartella temporanea): scrive `ERROR`, risulta
   non passato, e modello e Verilator restano uguali.
2. Gli 8 programmi M sul chip `base`: `trap` senza `OK` in tutti e due i simulatori, non passati.
3. Tetto di cicli troppo basso: non passato. Un programma tolto dalla cartella: la prova si ferma.
4. 40 istruzioni del programma compilato cambiate a caso (seme fisso, stessa ricetta di
   `fase2/modello/test/test_confronto_verilator.py`): ognuna corre su 4 programmi (`add`, `lb`, `sh`, `bge`). Si contano:
   `Differenza` con Verilator; `ErroreModello` (il modello si ferma da solo); nessuna. A parte, quante se ne
   vedono senza Verilator, dal testo del programma o perché il modello si ferma. Fallita con meno di 16 `Differenza` (70%
   delle 23 misurate nel giro 1) o se senza Verilator se ne vede una che il confronto non vede.
5. Un bit cambiato al ciclo 500 in un registro del moltiplicatore (`mul`) e del divisore (`div`): `Differenza` con quel
   nome e quel ciclo.
6. Un registro con un nome inventato: fermata per copertura, non per valore. La seconda corsa diversa dalla prima; un
   programma non corso, uno non passato, un nome mai stretto in più nel verdetto: tutti visti.

## 3. Uscita
`results/run.txt` (una riga per programma: cicli, accessi, hash finale, esito), `results/faults.txt`,
`RISULTATI.md`. Una differenza con Verilator è il risultato più importante: si riporta con il programma e il ciclo, e
non si correggono i file degli altri.

## 4. Rischi e piani B
- Un nome nuovo mai stretto: si cerca il motivo nel Verilog prima di dichiararlo.
- Tempo: 872 cicli al secondo per il confronto del PicoRV32 (MISURATO in fase 2); programmi da qualche migliaio di cicli
  (STIMATO), quattro processi insieme: pochi minuti in tutto.

## 5. Comandi
`bash lab/rtl-fpga/installa.sh`, `source /home/claude/strumenti/ambiente.sh`, poi con `$FNX_STRUMENTI/venv/bin/python`:
`lab/rtl-fpga/fase5/riscv-tests-pico/run_tests.py` e `faults.py` (`--write FILE` per il risultato).

## 6. Stima (STIMATO)
3-6 ore con le revisioni: codice 1 h, corse 0,5 h, guasti 0,5 h, revisioni 1-4 h. Il piano v4 dà 7 giorni alla riga intera, che ha
anche Rocket e i benchmark.
