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
  margine. Attenzione: la stima suppone che il rapporto parole strette / lotti di oggi resti uguale da una macchina
  all'altra, e non è così: per la strada generica era 3,04 / 2,1 = 1,45 sulla macchina di ieri e 2,67 / 1,23 = 2,17
  oggi (+50%). Non è quindi un limite garantito. Qui però la correzione è piccola (1,13 / 1,23 = 0,92): per scendere
  sotto 2× il rapporto dovrebbe calare di circa la metà (49,5%: 2 / 3,96 = 0,505).
- **Correzione di un numero di ieri.** Con la stessa formula e i numeri di oggi, anche la strada generica viene 2,45×,
  non 1,6×. Ieri il 2,1 dei lotti di oggi era misurato su una macchina con 504 MiB di L3, dove i lotti di oggi
  andavano meglio; su questa (260 MiB) fanno 1,23×, vicino all'1,13 della macchina del tile condiviso. Il 1,6× di
  ieri era quindi troppo prudente (calcolo: 3,04 × 1,13 / 2,1 = 1,64 contro 2,67 × 1,13 / 1,23 = 2,45 oggi).
- Risultati identici all'interprete (§3). Codice più piccolo della strada generica: a 16 tile 4,61 MB contro 7,49 MB
  (con AVX-512: 5,05 MB; Verilator 30,2 MB).
- Con AVX-512 acceso le parole strette fanno qui 6,77× a 16 tile (ieri 6,62× su un'altra macchina): senza AVX-512 si
  perde circa un terzo (36% a 16 tile: 4,31 / 6,77 = 0,64; 33% a 4 e 8 tile).

**Tempi contro la stima:** stima 1 giorno (4 h mie, 5 h di macchina). Fino al giro 1 di revisione compreso: circa 5,7 ore di
orologio (10:59-16:42 UTC), di cui la maggior parte di macchina (compilazioni, misure, interprete a 16 tile dalle
15:23 alle 16:42, con accanto la prova delle conversioni delle 15:26 e le prove dei revisori). I giri 2-4 di revisione
sono venuti dopo (ultimo commit dopo le 17:15). Il lavoro mio è stato più
corto della stima perché il metodo e le prove di ieri si sono usati da fuori così come sono. Rilettura da capo: §5.

## 2. Come è fatto

`genera_avx2.py` chiama `genera_strette.py` e aggiunge a `lotti.h` un ramo `#elif defined(__AVX2__) && (BL == 4 ||
BL == 8) && !defined(STRETTE_GENERICO)` dopo quello AVX-512 e prima di quello generico. Con AVX-512 acceso e B = 8 il
codice resta quello di ieri.

| Conversione | AVX2 a mano, B = 4 | generica, B = 4 (ieri) |
| --- | --- | --- |
| lettura 1 byte → 64 bit (`L1`) | `vpmovzxbq` (1 istruzione) | 4 `movzbl` + 2 `vmovq` + 2 `vpinsrq` + `vinserti128` |
| lettura 2 e 4 byte (`L2`, `L4`) | `vpmovzxwq`, `vpmovzxdq` | 9 e 4 istruzioni |
| scrittura 4 byte (`S4`) | `vpermd` | 6 istruzioni |
| scrittura 1 e 2 byte (`S1`, `S2`) | `vpermd` + `vpshufb` | 10 istruzioni scalari ciascuna |

Conteggi MISURATI con `objdump`, senza la scrittura del risultato, senza le letture dell'argomento non fuse in
un'altra istruzione e, nella colonna AVX2, senza il caricamento della costante di `vpermd`/`vpshufb`, `codice_conversioni.py` → `strette-avx2/risultati/codice.txt`. Le letture prendono
solo i byte del dato (`memcpy` di 4, 8 o 16 byte: nessuna lettura oltre la fine, provato con AddressSanitizer).

**B = 8 senza AVX-512** (un vettore da 512 bit fatto di due da 256): le conversioni sono corrette (prove qui sotto), ma
g++ -O3 non le compila in tempi utili: a 4 tile, dopo 4.388 s, 21 file su 47 erano pronti e due file da soli avevano
già 28-29 minuti di CPU; B = 4 sullo stesso chip compila in 188 s (MISURATO, `strette-avx2/risultati/prepara-4g16.txt`).
In CI non si può usare: **lasciato, deciso da Claude; confermato da Mirco il 21/12 alle 20:02 UTC** ("lavora autonomo"). Si usa B = 4.

## 3. Correttezza (MISURATO)

| Prova | Esito | File (in `strette-avx2/risultati/`) |
| --- | --- | --- |
| Le 6 conversioni contro `__builtin_convertvector`: 2 milioni di vettori (i primi 4.096 con valori limite), B = 4 e 8, -O1 e -O3, più 200.000 con AddressSanitizer | 8 casi su 8 uguali | `conversioni.txt` |
| Chip finti di `prova_strette.py` contro l'interprete, AVX-512 spento, ramo AVX2 obbligato (`-DSTRETTE_RICHIEDI_AVX2`): B = 4 e B = 8, semi 0-9 a 1, 3, 16 tile, semi 0-2 a 23 e 64 tile, pezzi da 7 e 1.000 nodi, più pezzi da 1 nodo (semi 0-4, 3 e 23 tile) | **164 casi su 164 uguali** | `prove-chip-finti.txt` |
| Chip finti con tutte le forme larghe visibili (`--larghe`), semi 700-705, 1, 3, 16 tile, B = 4 e B = 8 | **72 casi su 72 uguali** | `prove-larghe.txt` |
| 12 errori messi apposta nelle conversioni (segno invece di zeri, corsie o byte scambiati, metà spostate) | prova delle conversioni: **12 su 12 scoperti**; chip finti: 11 su 12 | `mutanti.txt` |
| 4 tile: impronte di 16 corsie e dump della corsia 1 dopo 2.000 cicli contro i lotti AVX-512; interprete, 14.011 cicli | uguali; **50.244 parole su 50.244** | `correttezza-4g16.txt` |
| 8 tile: impronte e dump dopo 16.000 cicli; interprete, 16.011 cicli | uguali; **99.644 su 99.644** | `correttezza-8g16.txt` |
| 16 tile: impronte di 16 corsie e dump della corsia 1 dopo 40.000 cicli contro i lotti AVX-512 (già uguali all'interprete, RIPORTATO da `RISULTATO-parole-strette.md` §3) | uguali, 198.444 parole | `correttezza-16g16.txt` |
| 16 tile: interprete, 40.011 cicli, sul dump della corsia 1 di AVX2 B = 4 | **198.444 parole su 198.444 uguali** (4.720 s) | `correttezza-16g16-interprete.txt` |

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

**Dove il lavoro si è scostato dal piano.**
- Chip finti: 164 casi + 72 con forme larghe invece degli stessi insiemi dei 195 + 48 di ieri; mancano i chip a 2 e
  30 tile e a 23 e 64 tile ci sono solo i semi 0-2 (tempo di macchina: un chip a 64 tile richiede minuti).
- Il `cmp` degli oggetti B = 8 con AVX-512 prima e dopo non è stato fatto. Al suo posto il revisore gstack del giro 1
  ha preprocessato lo stesso file dalle due cartelle: identico con `-march=native` B = 8 e con `-DSTRETTE_GENERICO`,
  diverso (ramo AVX2) solo con B = 4 senza AVX-512; tolto il blocco AVX2, `lotti.h` è uguale a quello di ieri.
- Il controllo di glibc con gdb è fatto solo sugli eseguibili del chip a 4 tile (`glibc.txt`): la scelta di glibc
  dipende dalla variabile d'ambiente e dalla CPU, non dall'eseguibile, e la variabile è la stessa in tutte le misure.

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

Regole: skill gstack `review` completa (`--all-specialists`, sola lettura; gstack c2a5f2a in `/tmp/gstack`, programmi
`gstack-*` non installati: modo ridotto, specialisti fatti dal revisore uno per uno; Codex non c'è) + revisore esterno
nuovo (un'altra istanza di Claude, solo i file e la domanda). Solo rilievi provati, con voto.

**Giro 1** (commit `024e4416`).
- gstack `review`: **pulito**, 0 CRITICO, 0 ALTO, 2 MEDI, 2 BASSI. Specialisti: testing, sicurezza/shell, prestazioni,
  manutenibilità, affidabilità, casi limite.
- Revisore esterno: **pulito**, 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSI.
- Confermati da tutti e due: conversioni (rifatte, 8 casi su 8 uguali; un errore messo apposta nella lettura scoperto
  da AddressSanitizer); blocco AVX2 identico nei tre `lotti.h`, resto uguale a ieri; impronte e dump a 4 tile su un
  numero di cicli diverso (3.001) uguali; tutte le mediane rifatte in un secondo modo (awk), uguali; stima prudente
  3,96; conteggi dei chip finti e degli errori messi apposta; dimensioni del codice; misure fatte con la macchina
  ferma (nessun file scritto fra 14:09 e 15:15 oltre a quelli delle misure, l'interprete è partito alle 15:23).
  Osservazione del revisore gstack: nell'eseguibile AVX2 ci sono solo istruzioni BMI2 in più (`shlx`, `sarx`,
  `andn`), niente VNNI, GFNI o VAES: gira anche su una CPU AVX2 vera come Zen 2.
- Corretti (con la prova):
  - MEDIO (tutti e due): "chip veri a 16 tile contro l'interprete" era scritto MISURATO mentre l'interprete era in
    corsa. Ora è finito: 198.444 parole su 198.444 uguali dopo 40.011 cicli (§3).
  - MEDIO (gstack) e BASSO (esterno): l'uscita della prova delle conversioni non era salvata; ora
    `risultati/conversioni.txt` (rifatta, 8 su 8 uguali).
  - BASSO (gstack): la S4 generica contava anche la lettura (7); ora 6, e scritto cosa si conta (§2).
  - BASSO (gstack): gli scostamenti dal piano non erano scritti; ora in §4.
  - BASSO (esterno): la stima prudente suppone un rapporto fisso fra macchine, che è variato del 50%; ora scritto (§1).

**Giro 2** (diff `024e4416..9cd32aa0` nel contesto di tutto il lavoro, due revisori nuovi).
- gstack `review`: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSI.
- Revisore esterno: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.
- Confermati: conversioni rifatte (8 righe identiche a `conversioni.txt`); 16 tile contro l'interprete (198.444 su
  198.444); preprocessato identico a ieri con AVX-512 e con `-DSTRETTE_GENERICO`; gdb a 16 tile uguale a `glibc.txt`;
  tutti i numeri rifatti con un programma scritto da zero; impronte e dump a 3.333 cicli (un numero nuovo) uguali a 4,
  8 e 16 tile; 24 chip finti nuovi (semi 20-23, 2, 5, 16 tile) uguali; misure rifatte dal revisore esterno (3 corse
  per chip): 16 tile AVX2 4,81×, generica 2,98×, rapporto 1,67, dentro o sopra gli intervalli del documento; un file
  B = 8 compilato da solo: più di 540 s a -O3 contro 4 s a B = 4.
- Corretti (con la prova):
  - BASSO (gstack): la regola di conteggio delle istruzioni non era applicata uguale: L4 generica ora 4, regola
    riscritta (§2).
  - BASSO (gstack): "calare di più della metà" era 49,5%; ora scritto così (§1).
  - BASSO (gstack): tempi del §1 superati dall'interprete a 16 tile (finito 16:42); ora 10:59-16:42 (§1). L'ora di
    partenza dell'interprete è 15:23 (prima scritto 15:17).
  - BASSO (esterno): "si perde circa un terzo" era 36% a 16 tile; ora scritto (§1).

**Giro 3** (diff `9cd32aa0..1252b8b6`, solo testo, due revisori nuovi).
- gstack `review`: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO. Revisore esterno: **pulito**, 0 CRITICO, 0 ALTO,
  0 MEDIO, 2 BASSI.
- Confermati: conteggi delle istruzioni con la regola nuova (`codice_conversioni.py` rifatto, uscita identica), 49,5%,
  36% e 33%, 15:23 e 16:42, 5,7 ore.
- Corretti: BASSO (tutti e due) "dalle 15:23 alle 16:42 solo l'interprete" era falso (alle 15:26 è girata anche la
  prova delle conversioni, e le prove dei revisori); BASSO (esterno) il tempo totale non contava i giri dopo il primo.
  Ora la frase del §1 dice tutti e due.

**Giro 4** (diff `1252b8b6..696e1c8e`, la frase sui tempi, due revisori nuovi).
- gstack `review`: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO. Revisore esterno: **pulito**, 0 rilievi.
- Confermati: 10:59, 16:42, 5,7 ore, interprete dalle 15:23 (15:23 + 4.766 s ≈ 16:42), conversioni delle 15:26, prove
  dei revisori fra 15:20 e 15:25, commit dei giri 2 e 3 dopo le 17:15.
- Corretto: BASSO (gstack) la frase citava il giro 4 prima che fosse scritto: questa nota lo scrive.

**In tutto: 4 giri.** Rilievi per giro (gstack + esterno): giro 1, 3 MEDI (uno dai due), 4 BASSI; giro 2, 4 BASSI;
giro 3, 3 BASSI (uno dai due); giro 4, 1 BASSO. Nessun CRITICO né ALTO in nessun giro. Esito dell'ultimo giro: pulito.
