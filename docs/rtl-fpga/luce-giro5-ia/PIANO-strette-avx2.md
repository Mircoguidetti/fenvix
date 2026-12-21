# Piano: parole strette con AVX2 scritto a mano (21/12/2026)

Richiesta: Mirco, 21/12 10:59 UTC ("fai partire tutto ora"), compito del coordinatore: la strada AVX2 di
`RISULTATO-parole-strette.md` §6 punto 2, perché i lotti a parole strette restino sopra 2× Verilator anche sulle CPU
senza AVX-512 (oggi circa 1,6×, STIMATO in quel documento). 0 €, niente AWS.

**Cosa vendiamo e a chi** (`PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di
chip che usano Verilator. Qui non ci sono numeri di mercato.

## 0. Cosa c'è già (cercato nel repo il 21/12)

- `grep -rniE "avx2|vpshufb|_mm256"` su `lab/rtl-fpga` e `docs/rtl-fpga`: nessun codice AVX2 scritto a mano. Solo
  `genera_strette.py:433` (`_mm256_loadu_si256` dentro la strada AVX-512) e il testo di `RISULTATO-parole-strette.md`.
- Da usare così come sono: `strette/genera_strette.py` (generatore), `strette/prova_strette.py` (chip finti contro
  l'interprete), `strette/compila_variante.sh`, `strette/misura_varianti.sh` (modello per la misura),
  `strette/prepara.sh` (chip veri e Verilator), `luce-giro4/lotti_grandi/prova_interprete.py`, `fai.sh`, banco.
- Misura di partenza (RIPORTATO, `strette/risultati/varianti-16g16.txt`): a 16 tile, B = 4 con `-mno-avx512f` e
  conversioni generiche, mediana 3,04× Verilator su una macchina con 504 MiB di L3.

## 1. Come

- Nuova cartella `lab/rtl-fpga/luce-giro5-ia/strette-avx2/`. `genera_strette.py` non si cambia: `genera_avx2.py`
  lo chiama e poi aggiunge al `lotti.h` generato un ramo `#elif defined(__AVX2__) && (BL == 4 || BL == 8) &&
  !defined(STRETTE_GENERICO)` prima del ramo generico (così `-DSTRETTE_GENERICO` e `--generico` provano ancora la strada
  generica). Il testo sostituito deve comparire una volta sola, altrimenti il programma si ferma. Con AVX-512 il
  ramo AVX-512 viene prima: il codice B = 8 con AVX-512 resta identico (controllo: `cmp` degli oggetti). Con AVX-512
  acceso e B = 4 invece cambia: prima era generico, ora prende il ramo AVX2. La base generica B = 4 si compila sempre
  dal `lotti.h` di `genera_strette.py` (cartella `strette/` di `prepara.sh`, non toccata).
- Letture (`L1/L2/L4`): `vpmovzxbq/wq/dq` a 256 bit (AVX2). Scritture (`S4`): `vpermd` (parte bassa di ogni corsia);
  `S2`, `S1`: `vpermd` + `vpshufb`. Con B = 8 (vettore da 512 bit fatto di due da 256) due metà con
  `__builtin_shufflevector`.
- Si provano B = 4 e B = 8 senza AVX-512; si riportano tutti e due e si dice quale si sceglie e perché.

## 2. Prove (risultati identici all'interprete, stessi controlli di `RISULTATO-parole-strette.md` §3)

1. Conversioni da sole: `prova_conversioni.cpp`, ogni funzione contro `__builtin_convertvector`, milioni di valori
   casuali più i bordi (0, 1, massimo, bit alti), B = 4 e B = 8, compilata sia a `-O1` (come `prova_strette.py`) sia a
   `-O3` (come le misure).
2. Chip finti (`prova_avx2.py`, usa `prova_strette.prova` da fuori con il generatore AVX2 e `-mno-avx512f`): stessi
   insiemi dei 195 casi e dei 48 casi `--larghe`, per B = 4 e B = 8.
3. Errori messi apposta nelle conversioni AVX2 (corsia sbagliata, byte sbagliato, segno invece di zeri): tutti
   scoperti dalla prova.
4. `objdump`: nel codice AVX2 nessuna istruzione AVX-512 (registri `zmm`, `k`) e le conversioni sono quelle volute.
5. Chip veri 4, 8, 16 tile: impronte di 16 corsie e dump della corsia 1 contro i lotti B = 8 con AVX-512 (già uguali
   all'interprete) e, a 4 e 8 tile, contro l'interprete direttamente. A 16 tile l'interprete chiede 11,2 GB e 4.584 s
   (RIPORTATO): si fa da solo sulla macchina, se c'è tempo; altrimenti contro i lotti AVX-512.

## 3. Misura

- AVX-512 spento **con il compilatore** su questa CPU (Xeon con AVX-512 e 260 MiB di L3, DICHIARATO da `lscpu`): lotti
  e Verilator con `-march=native -mno-avx512f`; restano accesi `__AVXVNNI__` e la messa a punto per questa CPU. Non è
  una CPU AVX2 vera: il risultato si scrive così. Anche glibc sceglie da sola `memcpy` AVX-512 (verificato dal
  revisore con gdb): nelle corse senza AVX-512 si mette
  `GLIBC_TUNABLES=glibc.cpu.hwcaps=-AVX512F,-AVX512VL,-AVX512BW,-AVX512DQ,-AVX512CD`. Controllo: in ogni eseguibile senza
  AVX-512, Verilator compreso, nessuna istruzione EVEX (`objdump`: registri `zmm`, `k0-7`, `xmm/ymm16-31`); la
  garanzia vera viene dal compilatore (con `-mno-avx512f` gli intrinseci AVX-512 non compilano). La `memcpy` di glibc
  scelta a runtime si controlla una volta con `gdb` per eseguibile e si salva con le misure.
- Verilator senza AVX-512 in una cartella sua (`vl3_noavx512`), con uno script mio (`vl_noavx512.sh`) che fa gli
  stessi passi di `vl_grande.sh` con le opzioni cambiate: `vl_grande.sh` ha le opzioni scritte dentro e `make` non
  ricompila se cambiano. Le varianti dei lotti hanno nomi nuovi a ogni cambio di `lotti.h` (gli oggetti vecchi non si
  ricompilano).
- Cicli come ieri: 3.000 a 4 e 8 tile, 2.000 a 16 tile (intestazioni di `strette/risultati/misura-*.txt`).
- Per chip (4, 8, 16 tile): 3 serie da 5 corse, corse alternate sullo stesso core (`taskset`), 16 corsie, nella stessa
  corsa: Verilator senza AVX-512, Verilator `-march=native`, lotti di oggi `tile/lotti_b8` (con AVX-512), strette
  generiche B = 4 senza AVX-512, strette AVX2 B = 4, strette AVX2 B = 8. Mediane. Secondo modo: tempo del processo
  intero. Durante le misure nient'altro gira sulla macchina (le prove si fanno prima o dopo).
- Il numero contro 2× su una macchina come quella di `RISULTATO-tile-condiviso.md` (dove i lotti di oggi a 16 tile
  facevano 1,13×) si stima come in `RISULTATO-parole-strette.md` §1, ma con i numeri di oggi e **solo a 16 tile** (1,13
  vale per 16 tile; a 4 e 8 tile si riporta solo il rapporto misurato oggi):
  prudente = (AVX2 / Verilator senza AVX-512) × 1,13 / (tile_b8 / Verilator native, oggi). 1,13 è RIPORTATO
  (`RISULTATO-tile-condiviso.md`). Calcolo in un programma salvato (`calcola.py`) e rifatto in un secondo modo (dalle
  medie geometriche delle corse invece delle mediane). La misura su una CPU senza AVX-512 vera resta aperta.

## 4. Stima da senior (STIMATO)

| Parte | Stima | Motivo |
| --- | --- | --- |
| Strumenti (`installa.sh`, Verilator da sorgente) | 25 min di macchina | Verilator v5.054 da compilare su 4 core |
| Conversioni AVX2 + prova delle conversioni | 1,5 h | 6 funzioni × 2 larghezze di blocco, `vpshufb` da pensare a mano, objdump |
| `genera_avx2.py`, `prova_avx2.py`, mutanti | 1 h | copia del metodo di ieri, da fuori |
| Chip veri (prepara 4, 8, 16 tile, Verilator due volte) | 1,5 h di macchina | RIPORTATO in `strette/risultati/prepara-16g16.txt`: 16 tile circa 22 min, più Verilator senza AVX-512 |
| Chip finti, 243 casi × 2 | 1 h di macchina | ieri 195 + 48 casi |
| Correttezza chip veri contro interprete (4, 8 tile) | 0,5 h di macchina | RIPORTATO: 14.011 e 16.011 cicli |
| Misure (3 chip × 3 serie × 5 corse) | 1 h di macchina | 16 tile, 2.000 cicli: 2 Verilator ≈ 6 s, 4 lotti × 16 corsie ≈ 50 s (da `varianti-16g16.txt`), circa 1 min a corsa, 15 corse; 4 e 8 tile meno |
| Revisioni gstack + esterno (2-3 giri) | 2 h | ieri 5 giri |
| **Totale** | **circa 1 giorno** (4 h mie, 5 h di macchina, in parte sovrapposte) | il documento di ieri diceva 0,5 giorni senza misure e revisioni |

## 5. Piano B

- Se B = 4 AVX2 non arriva a 2× sulla stima prudente: B = 8 AVX2 (due istruzioni da 256 bit per operazione, meno
  lavoro fisso per corsia); poi conversioni fuse (leggere un `T1` direttamente come confronto a 8 bit dove l'operazione
  lo permette).
- Se un'istruzione AVX2 non c'è per una conversione: `vpshufb` + `vpunpck` (sempre presenti in AVX2).

## Revisione del piano

Skill gstack `plan-eng-review` (c2a5f2a in `/tmp/gstack`, modo ridotto: programmi `gstack-*` non installati) + revisore
esterno nuovo (un'altra istanza di Claude, solo file e domanda).

**Giro 1.**
- gstack: **non pulito**, 1 ALTO, 4 MEDI, 1 BASSO. Esterno: **pulito**, 0 ALTI, 3 MEDI, 1 BASSO.
- Confermati: architettura (ramo `#elif`, `vpmovzx`, `vpermd`/`vpshufb`, B = 8 in due metà); le prove di correttezza;
  i tempi di `prepara` e dell'interprete; la premessa (GCC 13 fa le conversioni generiche una corsia alla volta: L1
  B = 4 sono 14 istruzioni, una a mano è un solo `vpmovzxbq`, MISURATO dal revisore con `objdump`).
- Corretti (tutti con la prova del revisore):
  - ALTO (gstack): la regola "sopra 2× sulla stima prudente" non si poteva calcolare senza i lotti di oggi e Verilator
    `-march=native` misurati oggi. Ora sono nelle stesse corse, con la formula e `calcola.py` (§3).
  - MEDIO (tutti e due): il ramo AVX2 non rispettava `STRETTE_GENERICO`; ora sì, e la base generica viene dal
    `lotti.h` non toccato (§1).
  - MEDIO (gstack): glibc usa `memcpy` AVX-512 anche con `-mno-avx512f`; ora `GLIBC_TUNABLES` e `objdump` (§3).
  - MEDIO (gstack) e BASSO (esterno): Verilator senza AVX-512 rischiava di restare quello vecchio; ora cartella e
    script suoi, nomi nuovi per le varianti (§3).
  - MEDIO (gstack): misure con altre prove in corso; ora nient'altro gira durante le misure (§3).
  - MEDIO (esterno): la stima delle misure contava 40.000 cicli; ieri erano 2.000-3.000. Rifatta (§4).
  - MEDIO (esterno): "CPU senza AVX-512" in generale non si misura qui; ora scritto "AVX-512 spento con il
    compilatore, Xeon con 260 MiB di L3", misura su CPU vera aperta (§3).
  - BASSO (gstack): prova delle conversioni anche a `-O3` (§2).

**Giro 2** (due revisori nuovi).
- gstack: **pulito**, 0 ALTI, 1 MEDIO, 2 BASSI. Esterno: **pulito**, 0 ALTI, 2 MEDI, 2 BASSI.
- Confermati: `GLIBC_TUNABLES` funziona (gdb, glibc 2.39: `__memcpy_avx512_unaligned_erms` senza,
  `__memcpy_avx_unaligned_erms_rtm` con); nessuna macro `__AVX512*` con `-mno-avx512f`; il ramo `#elif` va prima di
  `#else`; `prova_strette.prova` si usa da fuori sostituendo `GS.genera`; tempi di macchina.
- Corretti:
  - MEDIO (tutti e due): 1,13 vale solo a 16 tile; ora la stima prudente si fa solo a 16 tile (§3).
  - MEDIO (esterno): "la macchina di ieri" era ambiguo (tre macchine diverse); ora si nomina il file (§3).
  - BASSO (esterno): `grep zmm` non vede le istruzioni EVEX a 256 bit; ora controllo EVEX completo (§3).
  - BASSO (gstack): glibc non si vede con `objdump`; ora controllo con `gdb` salvato con le misure (§3).
  - BASSO (esterno): "si tiene il migliore" alza il numero; ora si riportano B = 4 e B = 8 (§1).
- Non cambiato, con il motivo: BASSO (gstack) "Mirco" invece di "Mirko": è il nome con cui Mirco firma nel progetto
  e quello usato in `RISULTATO-parole-strette.md`.
- Nota del revisore per il codice (non un rilievo): a B = 4 `V1` è di 4 byte e `V2` di 8; le letture non devono
  andare oltre (si legge con `memcpy` o con un'istruzione della misura giusta; prova con `-fsanitize=address`).
- Le correzioni del giro 2 sono solo testo; si rileggono nel giro di revisione del codice.
