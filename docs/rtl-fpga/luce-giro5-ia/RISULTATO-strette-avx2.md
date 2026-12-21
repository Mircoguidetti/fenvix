# Parole strette con AVX2 scritto a mano: sopra 2× anche senza AVX-512 (21/12/2026)

Richiesta: Mirco, 21/12 10:59 UTC ("fai partire tutto ora"), compito: la strada AVX2 di `RISULTATO-parole-strette.md`
§6 punto 2. Piano: `PIANO-strette-avx2.md` (revisione del piano: 2 giri, l'ultimo pulito). Codice:
`lab/rtl-fpga/luce-giro5-ia/strette-avx2/` (vedi il README lì). `genera_strette.py`, `prova_strette.py`, interprete,
`vl_grande.sh`, banco e `fai.sh` usati da fuori, non cambiati. Costo 0 €, niente AWS.

**Cosa vendiamo e a chi** (`PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di
chip che usano Verilator. Qui non ci sono numeri di mercato.

Etichette: MISURATO (oggi, da noi), STIMATO (calcolo nostro), RIPORTATO (altro file del repo), DICHIARATO (detto dalla
macchina, non controllato).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** conversioni AVX2 contro la strada generica (2 milioni di vettori, B = 4 e B = 8, -O1/-O3, anche con
  AddressSanitizer); 236 chip finti contro l'interprete (B = 4 e B = 8, forme larghe comprese); 12 errori messi apposta;
  chip veri a 4, 8 e 16 tile contro i lotti AVX-512 e contro l'interprete; velocità a 4, 8, 16 tile contro Verilator
  con AVX-512 spento, 15 corse per chip, due modi di misura; istruzioni AVX-512 negli eseguibili (0); `memcpy` di
  glibc scelta a runtime; dimensione del codice.
- **NON verificato:** una CPU senza AVX-512 vera. Qui AVX-512 è spento **con il compilatore** (`-march=native
  -mno-avx512f`) e in glibc (`GLIBC_TUNABLES`) su uno Xeon con AVX-512 e 260 MiB di L3 (DICHIARATO da `lscpu`); la
  messa a punto di g++ resta quella di questa CPU. B = 8 AVX2 sui chip veri (g++ troppo lento, §2).

## 1. Risposta breve

**Sì: con AVX-512 spento, a 16 tile i lotti a parole strette con AVX2 scritto a mano fanno 4,31× Verilator (mediana di
15 corse, da 3,61 a 5,54; secondo modo 4,29×, MISURATO).** Nelle stesse corse la strada generica di ieri fa 2,67×:
AVX2 vale **1,63 volte** la strada generica (da 1,57 a 1,83). A 8 tile 3,97×, a 4 tile 3,09×.

- **Stima prudente** su una macchina come quella di `RISULTATO-tile-condiviso.md` (dove i lotti di oggi a 16 tile
  facevano 1,13×): 4,31 × 1,13 / 1,23 = **3,96×** (secondo modo 3,97×; STIMATO, `calcola.py`; 1,23 = lotti di oggi
  contro Verilator misurati oggi nelle stesse corse). Il punto debole di ieri (circa 1,6×, STIMATO) è sopra 2× con
  margine.
- **Correzione di un numero di ieri.** Con la stessa formula e i numeri di oggi, anche la strada generica viene 2,45×,
  non 1,6×. Ieri il 2,1 dei lotti di oggi era misurato su una macchina con 504 MiB di L3, dove i lotti di oggi
  andavano meglio; su questa (260 MiB) fanno 1,23×, vicino all'1,13 della macchina del tile condiviso. Il 1,6× di
  ieri era quindi troppo prudente (calcolo: 3,04 × 1,13 / 2,1 = 1,64 contro 2,67 × 1,13 / 1,23 = 2,45 oggi).
- Risultati identici all'interprete (§3). Codice più piccolo della strada generica: a 16 tile 4,61 MB contro 7,49 MB
  (con AVX-512: 5,05 MB; Verilator 30,2 MB).
- Con AVX-512 acceso le parole strette fanno qui 6,77× a 16 tile (ieri 6,62× su un'altra macchina): senza AVX-512 si
  perde circa un terzo, non di più.

**Tempi contro la stima:** stima 1 giorno (4 h mie, 5 h di macchina). Fatto in circa 4,5 ore di orologio
(10:59-15:30 UTC), di cui la maggior parte di macchina (compilazioni, interprete, misure). Il lavoro mio è stato più
corto della stima perché il metodo e le prove di ieri si sono usati da fuori così come sono. Rilettura da capo: §5.

## 2. Come è fatto

`genera_avx2.py` chiama `genera_strette.py` e aggiunge a `lotti.h` un ramo `#elif defined(__AVX2__) && (BL == 4 ||
BL == 8) && !defined(STRETTE_GENERICO)` dopo quello AVX-512 e prima di quello generico. Con AVX-512 acceso e B = 8 il
codice resta quello di ieri.

| Conversione | AVX2 a mano, B = 4 | generica, B = 4 (ieri) |
| --- | --- | --- |
| lettura 1 byte → 64 bit (`L1`) | `vpmovzxbq` (1 istruzione) | 4 `movzbl` + 2 `vmovq` + 2 `vpinsrq` + `vinserti128` |
| lettura 2 e 4 byte (`L2`, `L4`) | `vpmovzxwq`, `vpmovzxdq` | 9 e 5 istruzioni |
| scrittura 4 byte (`S4`) | `vpermd` | 7 istruzioni |
| scrittura 1 e 2 byte (`S1`, `S2`) | `vpermd` + `vpshufb` | 10 istruzioni scalari ciascuna |

Conteggi MISURATI con `objdump`, `codice_conversioni.py` → `strette-avx2/risultati/codice.txt`. Le letture prendono
solo i byte del dato (`memcpy` di 4, 8 o 16 byte: nessuna lettura oltre la fine, provato con AddressSanitizer).

**B = 8 senza AVX-512** (un vettore da 512 bit fatto di due da 256): le conversioni sono corrette (prove qui sotto), ma
g++ -O3 non le compila in tempi utili: a 4 tile, dopo 4.388 s, 21 file su 47 erano pronti e due file da soli avevano
già 28-29 minuti di CPU; B = 4 sullo stesso chip compila in 188 s (MISURATO, `strette-avx2/risultati/prepara-4g16.txt`).
In CI non si può usare: **lasciato, deciso da Claude, da rivedere.** Si usa B = 4.

## 3. Correttezza (MISURATO)

| Prova | Esito | File (in `strette-avx2/risultati/`) |
| --- | --- | --- |
| Le 6 conversioni contro `__builtin_convertvector`: 2 milioni di vettori (i primi 4.096 con valori limite), B = 4 e 8, -O1 e -O3, più 200.000 con AddressSanitizer | 8 casi su 8 uguali | `prova_conversioni.py` |
| Chip finti di `prova_strette.py` contro l'interprete, AVX-512 spento, ramo AVX2 obbligato (`-DSTRETTE_RICHIEDI_AVX2`): B = 4 e B = 8, semi 0-9 a 1, 3, 16 tile, semi 0-2 a 23 e 64 tile, pezzi da 7 e 1.000 nodi, più pezzi da 1 nodo (semi 0-4, 3 e 23 tile) | **164 casi su 164 uguali** | `prove-chip-finti.txt` |
| Chip finti con tutte le forme larghe visibili (`--larghe`), semi 700-705, 1, 3, 16 tile, B = 4 e B = 8 | **72 casi su 72 uguali** | `prove-larghe.txt` |
| 12 errori messi apposta nelle conversioni (segno invece di zeri, corsie o byte scambiati, metà spostate) | prova delle conversioni: **12 su 12 scoperti**; chip finti: 11 su 12 | `mutanti.txt` |
| 4 tile: impronte di 16 corsie e dump della corsia 1 dopo 2.000 cicli contro i lotti AVX-512; interprete, 14.011 cicli | uguali; **50.244 parole su 50.244** | `correttezza-4g16.txt` |
| 8 tile: impronte e dump dopo 16.000 cicli; interprete, 16.011 cicli | uguali; **99.644 su 99.644** | `correttezza-8g16.txt` |
| 16 tile: impronte di 16 corsie e dump della corsia 1 dopo 40.000 cicli contro i lotti AVX-512 (già uguali all'interprete, RIPORTATO da `RISULTATO-parole-strette.md` §3) | uguali, 198.444 parole | `correttezza-16g16.txt` |
| 16 tile: interprete, 40.011 cicli | in corsa | `correttezza-16g16-interprete.txt` |

L'errore che i chip finti non vedono è "lettura a 4 byte con segno": nei chip finti piccoli le parole da 4 byte sono
poche (18 su 326 in un caso guardato) e quasi mai hanno il bit 31 acceso e vanno in un'operazione che non toglie i
bit alti. Lo vede la prova delle conversioni (8 casi su 8) e ogni lettura sbagliata dei chip veri si vedrebbe nel
confronto con l'interprete. `prova_strette.py` non si cambia (non è di questo lavoro).

## 4. Velocità (MISURATO)

Core 2, 3 serie da 5 corse per chip, nient'altro in corsa sulla macchina, nella stessa corsa uno dopo l'altro:
Verilator senza AVX-512 e `-march=native`, lotti di oggi e parole strette con AVX-512, strette generiche e AVX2 senza
AVX-512. 16 corsie, cicli come ieri (3.000 a 4 e 8 tile, 2.000 a 16). Senza AVX-512 = `-march=native -mno-avx512f` e
`GLIBC_TUNABLES` (glibc sceglie allora `__memcpy_avx_unaligned_erms_rtm`, altrimenti `__memcpy_avx512_unaligned_erms`,
MISURATO con gdb, `glibc.txt`). Nessuna istruzione con registri AVX-512 negli eseguibili senza AVX-512 (0 righe di
`objdump`, `prepara-*.txt`). Tabella da `calcola.py` → `tabelle.txt`; corse in `misura-*-[abc].txt`.

| Chip | Verilator senza AVX-512, cicli/s | strette generiche | **strette AVX2** | AVX2 / generiche | con AVX-512: lotti di oggi | con AVX-512: strette |
| --- | --- | --- | --- | --- | --- | --- |
| 4 tile | 1.574 | 1,87 | **3,09** (2,76-3,48) | 1,63 | 2,20 | 4,64 |
| 8 tile | 893 | 2,44 | **3,97** (3,52-4,64) | 1,62 | 1,66 | 5,95 |
| 16 tile | 443 | 2,67 | **4,31** (3,61-5,54) | 1,63 | 1,23 | 6,77 |

Rapporti con Verilator, mediane di 15 corse (senza AVX-512 contro Verilator senza AVX-512, con AVX-512 contro
Verilator `-march=native`). Secondo modo (tempo del processo intero preso da fuori, media geometrica): AVX2 3,05,
3,93, 4,29; generiche 1,89, 2,44, 2,63. Verilator senza AVX-512 e `-march=native` vanno uguali (rapporto 0,99-1,04).

## 5. Rilettura da capo

Trovato e corretto prima delle revisioni:
- B = 8: l'unione delle due metà con `__builtin_shufflevector` diventava 8 scritture da 64 bit (`objdump`); ora `memcpy`
  (due `vmovdqa`).
- Troppe compilazioni insieme (6 su 4 core) hanno riempito i 15 GB e il sistema ha ucciso dei processi: gli oggetti
  dei passi uccisi sono stati cancellati e rifatti, e la compilazione va un chip alla volta (scritto nel README).
- Un errore di misura evitato: senza `GLIBC_TUNABLES` glibc usa `memcpy` AVX-512 anche negli eseguibili senza AVX-512.

## 6. Prossimi passi (a 0 €)

1. Rimisurare su una CPU senza AVX-512 vera quando ce n'è una gratis (per esempio un portatile o una CI con AMD Zen 2).
2. I punti 1 e 3 di `RISULTATO-parole-strette.md` §6 restano.

## Revisione

(da fare)
