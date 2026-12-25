# G3, giro 4, revisore esterno

**Verdetto: PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO).

## Cosa ha verificato / cosa NON ha verificato

**Verificato** (cartella `/tmp/rev51/ext/w`; `genera.py` lanciato quasi sempre con `--senza-confronto`):
- **Chip comuni che prima si fermavano: ora passano** (`genera.py` esce 0):
  - slave AXI-lite scritto da me (`axl.v`), trasmettitore UART con macchina a stati (`uart.v`): nessuna uscita col numero di cambi diverso;
  - arbitro round robin (`rr.v`): il resoconto segna `gnt`;
  - semaforo a stati (`tl.v`) e scelta a priorità con `?:` (`seq.v`): il resoconto segna `red` e `g`.
  - Banco fatto girare solo per `tl` e `seq`. Per `axl`, `uart` e `rr` ho controllato solo la generazione, compresa la sua prova al tempo 0.
- **`comb_at_zero`, `free` e `near`:** ho stampato i conti di ogni prova con una copia mia di `genera.py`. In tutti i chip provati così, tranne `rr` (vedi in fondo), ogni numero del guscio scelto è uno che il chip dà con una delle opzioni. Il valore era uguale in tutte le prove.
- **Chip senza ingressi oltre al clock:** `genera.py` li prova solo nella forma `constant` (`ways[:1]`), quindi per loro la riga `b.startswith('constant')` accetta qualsiasi numero anche se nessun ingresso è legato. Ho cercato un controesempio con 8 chip con i conti stampati (`tl na ni ng nh n1 n2 n3`), più `seq` e `vga` senza stampa: nessuno. Quindi non è un rilievo.
- **`force` al tempo 0 su una costante** (`fc.v`, `tb_fc.sv`): il chip dà `3 yc mc`, il guscio si ferma a 0 con "output mask written by the bench (force)". Giusto.
- **`FNX_OTHER_SIMULATOR`:** senza la macro il guscio non si costruisce, con il nome atteso, in `package_macro_changed` (`FNX_GUSCIO_FERMO_macro_WID_not_the_one_of_the_chip`) e `backslash_macro_changed` (`..._LOG_...`). Con `-DFNX_OTHER_SIMULATOR` il secondo si costruisce e gira, come dice il commento nel codice.

**NON verificato:**
- `string_macro_changed`: `prova_casi.sh` sui 5 casi scelti non ha finito in 7 minuti (macchina carica) ed è stato fermato dal limite di tempo che avevo messo; il guscio di `str` non era ancora pronto. Gli altri due casi di macro li ho costruiti a mano con i gusci già fatti. Quel lancio ha usato 4 processi insieme invece di 1.
- Nessun caso `g3_changes_*` rifatto con il suo banco. Le "53 su 53" di `RISULTATI-g3.md` non le ho rifatte.
- `fuzz_comb.py` con le forme nuove: letto, non lanciato.
- `force` al tempo 0 su una costante data da `always_comb` o dietro un registro: lì la condizione `$realtime > 0` è rimasta; non l'ho provata.
- Simulatori diversi da Verilator, cocotb, UVM, PicoRV32, 2 FPGA.

## 1. BASSO: con più uscite, il guscio può dare una riga che il chip non dà con nessuna opzione
Chip `seq.v` (solo clock; `g` e `ph` sono catene di `?:`, `busy = |c`), banco `tb_seq.sv` che conta i cambi dal tempo 0.
Comando: `R=$PWD/r bash run_case.sh seq seq seq.v tb_seq.sv`
```
chip, di serie          g 13 ph 12 busy 0
chip, -fno-gate         g 13 ph 12 busy 0
chip, -fno-dfg          g 14 ph 13 busy 1
chip, --public-flat-rw  g 14 ph 13 busy 1
chip, 2 lettori in più  g 13 ph 13 busy 0
guscio                  g 14 ph 13 busy 0
```
Ogni numero, da solo, è uno che il chip dà; la combinazione no. Il resoconto segna solo `g`, ma in questo banco cambia anche `ph` (il primo capoverso del limite 3: un lettore in più).
**Perché BASSO:** il chip da solo non ha un numero fisso, la differenza è un solo cambio al tempo 0, e il limite 3 la descrive uscita per uscita. I valori dopo il tempo 0 non sono in discussione.
**Causa:** `lab/rtl-fpga/g1-g2/genera.py`, `comb_at_zero`: `b in {y[i] for y in free}` confronta ogni uscita per conto suo, non la costruzione intera.
**Correzione più piccola:** una frase nel limite 3: il numero è scelto uscita per uscita, quindi l'insieme può non essere quello di nessuna costruzione del chip, e il resoconto elenca solo le uscite viste dalla prova di `genera.py`.

## 2. BASSO: il limite 7 non descrive più quello che succede
`k3.v`: `assign a = ~|c; assign b = c == 0;`. Il limite 7 dice che `genera.py` può fermarsi con "form not proven". Ora esce 0 e segna `b` fra le uscite col numero di cambi diverso.
Comando: `genera.py --senza-confronto --top k3 --verilog k3.v -o d_k3`. Lanciato con la mia copia di `genera.py`, uguale tranne la stampa dei conti.
**Causa:** la regola nuova `near` in `comb_at_zero` copre anche questa forma.
**Correzione più piccola:** nel limite 7 scrivere che può passare come nel limite 3 (provato solo su `k3`), e aggiungere `~|q` / `q == 0` alle forme elencate lì (oggi solo `case`, `if`, `?:`).

## Osservazione, non è un rilievo
In `rr.v`, con tutti gli ingressi legati a 0 e `--no-timing`, `gnt` cambia 1 volta nel guscio e 0 volte nel chip in tutte e 5 le costruzioni. Il limite 3 lo dice già ("con gli ingressi legati a una costante, qualsiasi numero").
