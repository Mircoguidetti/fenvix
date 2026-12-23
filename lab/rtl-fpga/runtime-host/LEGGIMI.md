# Nucleo del programma dell'host

Libreria C: legge un programma ISA v4 (V = 1), legge e scrive registri e memorie per nome, ricalcola i registri derivati, fa e rimette
fotografie, fa correre la macchina con un banco di prova. Non parla con nessuna macchina da sola: sotto vuole una "strada"
(`include/fnx_strada.h`). Disegno e scelte: `docs/rtl-fpga/runtime-host/PROGETTO-runtime.md`. Risultati e durate:
`docs/rtl-fpga/runtime-host/RISULTATI-runtime.md`.

| Cosa | Dove |
| --- | --- |
| L'interfaccia per chi la usa | `include/fnx_rt.h` |
| Quello che chiede a chi sta sotto | `include/fnx_strada.h` |
| I sorgenti | `src/` |
| Macchina finta, riferimento, prove, guasti | `prove/` |

```
make                                      # build/libfnxrt.a, e le due librerie delle prove
python3 prove/prove.py                    # tutte le prove
python3 prove/prove.py --asan             # le stesse con AddressSanitizer e UBSan
python3 prove/prove.py confini memoria    # solo queste
python3 prove/guasti.py                   # rompe una riga alla volta
```
Servono solo `gcc`, `make` e `python3`. Le prove usano da fuori `fase1/fnxir` (interprete) e `fase2/compilatore/anticipa.py`.

Un uso, in breve:
```c
fnxrt *rt;
if (fnxrt_apri(&rt, "chip", &strada) || fnxrt_carica(rt)) { puts(fnxrt_errore(rt)); fnxrt_chiudi(rt); return 1; }
fnxrt_banco b = {.x = &mio, .ingressi = dai_ingressi, .uscite = guarda_uscite};
fnxrt_esito e;
if (fnxrt_corri(rt, 1000000, 0, &b, &e)) puts(fnxrt_errore(rt));
uint32_t pc[2];
fnxrt_leggi(rt, fnxrt_cerca(rt, FNXRT_STATO, "cpu.pc"), 0, 1, pc);
fnxrt_chiudi(rt);
```
