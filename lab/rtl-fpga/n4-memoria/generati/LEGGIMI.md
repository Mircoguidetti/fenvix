# FIRRTL e Verilog dei due chip della fase 2, già generati (18/12/2026)

Richiesta: Mirco, 18/12 12:48 UTC: salvare i Verilog di Rocket e Gemmini rigenerati, con le versioni degli strumenti,
così le altre sessioni li riusano senza Maven/mill (installazione di JDK, mill, rocket-chip e Gemmini più
l'elaborazione Scala: dalle 09:30 alle 09:43 UTC del 18/12 (ultimo FIRRTL scritto alle 09:43:29) su questa macchina, `../risultati/rigenera.txt` e orari dei
file).

## Cosa c'è (compresso con `xz -9`; impronte dei file NON compressi in `SHA256SUMS`)

| File | Chip | Cosa è | Dimensione non compresso |
| --- | --- | --- | --- |
| `rocket64.fir.xz`, `rocket64.anno.json.xz` | Rocket a 64 core (`FnxMultiProvaConfig`, `FNX_CORE=64`, ROM `rom-prova64`) | FIRRTL e annotazioni uscite dall'elaborazione di rocket-chip | 743 MB e 6,4 MB |
| `rocket64.sv.xz` | idem | Verilog di firtool (208 moduli) | 16,6 MB |
| `gemmini16.fir.xz`, `gemmini16.anno.json.xz` | Gemmini 16×16 + Rocket (`FnxGemminiProvaConfig`, ROM `rom-g16`, cartella `gen-serie`) | `p.fir` e `p.anno.json`: FIRRTL **dopo** `gemmini/prepara_fir.py`, quello che legge `converti_gemmini.py` | 41,5 MB e 0,15 MB |
| `gemmini16.sv.xz` | idem | Verilog di firtool (351 moduli) | 16,1 MB |

## Versioni degli strumenti (quelle fissate dagli script del repo)

- rocket-chip 052ab7b5bfc43d21022399bdb3561874286a3eaa (`installa-rocket.sh`), jar `rocketchip[6.7.0].assembly`
- Gemmini 25809f78323a729ef76fb68f3cedd8a24da2942b (`gemmini/installa-gemmini.sh`)
- JDK Temurin 17.0.13+11, mill 0.11.1, dtc 1.7.2 (`installa-rocket.sh`)
- CIRCT firtool-1.165.0 (`installa.sh`; `versione-firtool.txt`)
- Verilator 5.054 (solo per il controllo qui sotto)

Il Verilog è fatto con le stesse opzioni del convertitore e dei banchi Verilator del repo
(`fase1/fnxir/converti.py`, `comando_firtool`):
`firtool X.fir --annotation-file X.anno.json --disable-annotation-unknown --lowering-options=disallowPackedArrays -o X.sv`.
Tutto si rifà con `../esegui.sh` (passi 0-3) e poi `../salva_generati.sh`.

## Controlli fatti (MISURATO, 18/12)

- firtool lanciato due volte sugli stessi FIRRTL: stesso `.sv` byte per byte (stesso sha256).
- `verilator --lint-only -Wno-fatal -Wno-lint -Wno-style --top-module FnxRocketTop`: uscita 0, nessun `%Error`,
  su tutti e due i `.sv` (14 s e 90 s).
- Dai file salvati, decompressi, `sha256sum -c` torna, e il convertitore del repo dà gli stessi FNX-IR usati finora:
  - `fase1/fnxir/converti.py firrtl rocket64.fir --annotazioni rocket64.anno.json --ignora-annotazioni-sconosciute`
    → sha256 `cc58e7341675cf68…`, lo stesso FNX-IR di tutti i risultati della fase 2 (per esempio
    `fase2/risultati/fpga-lenta.txt` r. 1). Con `--mappa-istanze` esce `8c776d27000c6f7c…` (vedi `../risultati/rigenera.txt`).
  - `gemmini/converti_gemmini.py firrtl gemmini16.fir --annotazioni gemmini16.anno.json --ignora-annotazioni-sconosciute
    --mappa-istanze …` → sha256 `028ab908a756c89e…` e la stessa mappa delle istanze di N4.

## Come si usano

```
xz -dk lab/rtl-fpga/n4-memoria/generati/rocket64.sv.xz      # oppure: xz -dc FILE.xz > /tmp/FILE
cd lab/rtl-fpga/n4-memoria/generati && sha256sum -c SHA256SUMS   # dopo aver decompresso tutti i file
```

Non decomprimere dentro il repo senza toglierli poi: i file non compressi sono grandi (743 MB il FIRRTL del 64 core).
