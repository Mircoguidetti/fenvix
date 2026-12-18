# Risultati della fase 2: compilatore, modello C++ e primo numero (chiusa il 18/12/2026, notte)

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO (revisione di fine fase, 17-18/12, codice al commit di questo file):** tutte le prove della fase 2
  rifatte da capo e passate (19 file di prove; 7 file di guasti: 357 guasti, tutti presi), `risultati/fine-fase2-prove.txt`.
- **MISURATO:** i 3 chip compilati dal compilatore di oggi (catene, spostamento, riparto dei registri), con i VCPL
  da cui partono i numeri, danno a ogni ciclo lo stesso stato di Verilator sui bit stretti fino alla fine del
  programma di prova: PicoRV32 VCPL 635, 621.533 cicli; Rocket piccolo VCPL 1.232, 24.000 cicli; Rocket grande VCPL
  1.465, 26.000 cicli (`risultati/confronto-verilator-oggi.txt`). Prima di questa revisione il confronto fino in fondo
  c'era solo per i programmi del 16/12 (VCPL 731, 1.531, 1.847).
- **MISURATO:** il Rocket a 64 core su 8 FPGA al carico per core di lr10 si compila (k 80, VCPL 6.084; k 96, VCPL
  5.135) e il programma nel modello C++ dà 300 cicli uguali all'interprete in tutti e due i casi
  (`risultati/t8-64core-k80-cpp.txt`, `t8-64core-k96-cpp.txt`, stesso hash finale c43068a106cc65de).
- **STIMATO:** VCPL di lr10 (non c'è il suo FNX-IR), quindi il margine sul traguardo; velocità sulle FPGA vere; t_x
  (lo misura la fase 3a).
- **RIPORTATO:** obiettivo 27,8 kHz su lr10, 5,12 M istruzioni x86 per ciclo di lr10 (Parendi).
- **NON verificato:** la FST scritta dal debug A non è riletta né confrontata con quella di Verilator (il confronto
  si fa sulle VCD, `DEBUG-A.md`); i limiti sotto.

## Obiettivo del piano (PIANO-v4, fase 2, "Alla fine esiste") e cosa esiste
| Promessa (`PROGETTO-fase2.md`) | Esito | Prova |
| --- | --- | --- |
| Compilatore nostro (T1-T3) | fatto | `contratti/ISA.md`, `lab/rtl-fpga/fase2/compilatore/`, `risultati/compilatore.txt`, `m-gen.txt` |
| Modello C++ ciclo per ciclo (T4) | fatto | `modello/`, prove `test_doppio`, `test_fuzz`, 84 guasti |
| Stesso risultato di Verilator sui 3 chip (T5) | fatto, con i programmi di oggi | `risultati/confronto-verilator-oggi.txt` |
| Chip delle prove e scambi fra FPGA (T6, T7) | fatto | `risultati/catene-mux.txt`, `letture-anticipate.txt`, `t8-64core-*.txt` |
| Primo numero: efficienza e velocità su 1 e 8 FPGA (T8, T9) | fatto, t_x da 0 a 10 µs finché la 3a non lo misura | `NUMERI.md`, `risultati/soglia.txt`, `istruzioni-verilator.txt` |
| Test gratuito del debug, alternativa A (T10), e anche B | fatto (FST non riletta) | `risultati/debug-a.txt`, `debug-b.txt` |

## Il numero
- **lr10 sta dentro il traguardo di 27,8 kHz con margine** (STIMATO, R MISURATO al suo carico per core): a 250 MHz e
  t_x 2 µs il margine è 1,40 a 266 core per FPGA e 1,65 a 320; con t_x 10 µs 1,07 e 1,26 (`NUMERI.md` §2,
  `risultati/soglia.txt`). R = 2,65 e 2,68 (MISURATO sul 64 core a k 80 e k 96).
- Efficienza (core × VCPL / istruzioni x86 di Verilator per ciclo, più bassa è meglio): PicoRV32 1,48, Rocket piccolo
  5,09, Rocket grande 4,63, Rocket a 64 core su 8 FPGA 3,89 (MISURATO).

## Limiti dichiarati
- F_LARGO (caso della fase 1 con registri pieni di temporanei) non si compila con nessun k: serve il salvataggio dei
  registri in memoria (voce E di `REGISTRI.md`), non fatto.
- La FPGA 0 riceve tutti gli ingressi del chip (`FRA-FPGA.md`); su un chip con migliaia di ingressi di primo livello
  il riparto dei registri non basta (`REGISTRI.md` §6 punto 4).
- L'albero dei contatori del 64 core è copiato in tutte e 8 le FPGA: i contatori sono il 45% delle parole scambiate.
  Non pesa sul VCPL nei core misurati; diventa un lavoro (A2) se t_x misurato in 3a cresce con le parole
  (`REGISTRI.md` §6 punto 10).
- Il riparto stima male gli ingressi che sono anche uscite del chip (solo giri in più, mai un programma sbagliato;
  `REGISTRI.md` §6 punto 11).
- Alcuni rapporti di `NUMERI.md` sono conti a mano (dichiarati, rifatti dai revisori).

## Tempo e stima
Stima del progetto: circa 66 ore (regola ±30%: 46-86). Tempo vero (MISURATO dai commit e dal registro): dalle 01:50
UTC del 16/12 (commit f6a56e7, progetto della fase 2) a questa chiusura nella notte del 18/12, circa 47 ore di
calendario, con corse lunghe in mezzo. Dentro la fascia. Un passo era finito molto prima della sua stima (riparto dei
registri, 4 ore contro 16,5): è stato riletto da capo e i pezzi mancanti fatti (`REGISTRI.md` §6 punto 9).

## gstack
Registro `docs/rtl-fpga/REGISTRO-GSTACK.md`, righe numero 47-88: 42 righe per la fase 2, ognuna con una skill gstack
(15 plan-eng-review complete, 23 review, 4 con tutte e due). Delle 27 righe con una review, 5 non dichiarano tutti
gli specialisti: 52 e 76 ("full" senza elenco), 69 (specialisti A e B), 82 (3 specialisti e casi limite, sui file
prodotti) e 86 (3 specialisti e casi limite, *deciso da Claude, da rivedere*); il registro lo scrive in quelle righe.
Il revisore esterno (un'altra istanza di Claude con solo file e domanda; Codex non è installato) c'è in 41 righe su 42:
la riga 66 (plan-eng-review sulla decisione della voce C, voce esterna saltata) non ne ha uno suo; lo stesso
argomento, `NUMERI.md` §2-3, è passato dai revisori esterni nelle righe 70-71.
Rapporti in `docs/rtl-fpga/fase2/gstack/`.
Revisione di fine fase: riga 88.
