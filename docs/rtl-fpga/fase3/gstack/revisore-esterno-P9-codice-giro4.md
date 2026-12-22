# Revisore esterno, P9 codice (CL per la shell F2), giro 4 (22/12/2026)

Revisore: un'altra istanza di Claude, con solo i file e la domanda (seconda opinione indipendente). Ramo
`claude/agenti`, HEAD `ec5c0e34` (merge; sul bersaglio uguale a `76ce0e46`: `git diff --stat 76ce0e46 HEAD --
lab/rtl-fpga/fase3 docs/rtl-fpga/contratti/CL.md docs/rtl-fpga/fase3/` vuoto; `git status` vuoto). Le correzioni del
giro 3 sono in `76ce0e46` (`git diff 4f53a38d 76ce0e46`, sul bersaglio: `test_cl.py` +21, `test_guasti_cl.py` +7,
`fnx_host.c` un commento, `CL.md` 2 righe, `P9-shell-F2-risultati.md`). Nel repo ho scritto solo questo file.
Ho lavorato in una copia (`git archive HEAD` in `/tmp/esterno-p9-giro4/repo/`), con `FNXR_CARTELLA` e `TMPDIR` sotto
`/tmp/esterno-p9-giro4/`. Log in `/tmp/esterno-p9-giro4/*.log`, script miei in `/tmp/esterno-p9-giro4/miei/`.

## Cosa ha verificato / cosa NON ha verificato

Verificato (comandi eseguiti qui, Verilator 5.054):

- `python test_cl.py --caso 0`: **18 prove dirette su 18 passate** (36 s, `caso0.log`).
- I 3 guasti nuovi del giro 3, ognuno con le 18 prove dirette e 1 programma a caso (`g_giro3.log`): **3 presi**
  ("bit 31 non guardato", "rifiutata anche la lettura" con `[0, 0, 0, 0, 0, 0, 1431660134]`, cioè il dato vecchio
  0x5555_6666 al posto di 0; "BAR4 senza gli errori della CL dopo l'attesa").
- 4 guasti miei (`miei/miei.py`, stesso metodo di `test_guasti_cl.py`, 18 prove dirette + 1 programma a caso):
  **0 presi su 4** (B1 sotto); una prova mia di 8 operazioni (`miei/prova_solo_avvio.py`) li distingue tutti e 4
  dal codice giusto, che la passa.
- Le due corse corte di PicoRV32 **con il comando scritto nel file dei risultati** (r. 22-23, `--cicli-rif N
  --ogni-n1 1000000 --ogni-dma 0`, senza `--pico`): **8.014.161** (N 1) e **8.039.734** (N 21) cicli RTL, uguali al
  file (`corta_1.log`, `corta_21.log`); (8.039.734 − 8.014.161) / 20 = 1.278,65.
- Il conto del 1.409 (r. 24-26): caricamento 172.390 (`log4/pico_cl.log`) + 621.533 × 1.278,65 + 14 × 3.920.246
  (lettura completa, dalle mie due corse: (8.014.161 − 172.390 − 1.278,65) / 2) + 125 × 210.210 (lettura XDMA, numero
  della `review` del giro 3) = 876.055.257 contro 875.729.628 del log: 0,04 %. `len(range(0, 621533, 5000))` = 125,
  `len(range(0, 621533, 50000)) + 1` = 14. Il conto chiude come dice il file.
- `misura_4k.py`: 527 / 648 / 1.049 / 1.301 cicli (8,23 / 10,12 / 8,20 / 10,16 per battuta): uguali a `CL.md` §3;
  §6: 64 B / 8,2 cicli × 250 MHz = 1,95 GB/s, 64 / 10,1 × 250 MHz = 1,58 GB/s, 1 MiB / 140,7 µs = 7,45 GB/s;
  XSEND per 64 core: 64 × (2 letture OCL × 0,97 + 26,1 + 2 × 2,6) µs = 2,13 ms ("circa 2,1 ms"): giusti.
- Lint del top: `lint_f2.sh` copiato con `AWS=/home/claude/ext/aws-fpga-f3` (senza il `git fetch` di
  `prendi_aws_cl.sh`); la cartella è al commit `c0671419...`, i 4 sha256 uguali a `prendi_aws_cl.sh`: "lint F2: passato
  (0 avvisi ...)", rc 0, `cmp` col top del repo passato.
- Log dell'autore `/tmp/p9/log6/` (solo letti): 20 + 18 + 18 = **56 presi**, 765 + 778 + 782 s; i nomi presi sono
  esattamente le 54 chiavi di `GUASTI` più le 2 di `GUASTI_TOP` (script `ast`, differenza vuota). `cl.log`: 18 prove
  dirette, 28 programmi, 1.314 cicli, 604 s. Partiti alle 10:38:37, dopo l'ultimo cambio dei sorgenti (10:38:11,
  `test_cl.py`); il commit è delle 10:53. La libreria `cl-620bd5d7e9fc57a9` che fa la mia `--caso 0` è anche in
  `/tmp/p9/costruito6` (quella di `cl.log`): stesso codice.
- `git diff fab4a470 HEAD -- lab/rtl-fpga/fase3/rtl lab/rtl-fpga/fase3/host`: cambiano solo due commenti, in
  `fnx_host.h` e in `fnx_host.c` (B2).
- Letti: `fnx_cl.sv` intero, `fnx_host.c`, `fnx_host.h`, `fnx_cl_mappa.h`, `piattaforma.h`, `piattaforma_vera.c`
  (attach, OCL, BAR4, DMA), `f2/lint_f2.sh`, `prendi_aws_cl.sh`, il pezzo di `fnx_cl_f2.sv` con `fnx_cl`,
  `test_cl.py` (prove dirette, `caso`, `TORI`: 7 configurazioni come dice il file), `test_guasti_cl.py` intero,
  `piattaforma_cl.cpp` (`fai_durante`, `scrivi_tr`), `banco_cl.cpp` (`vcycle`, `scambi`, `confronta_dma`),
  `prova_v2.py` (opzioni), `CL.md` intero, `P9-shell-F2-risultati.md` intero; i due rapporti del giro 3; spec AWS
  `AWS_Shell_Interface_Specification.md` r. 205-212 (reset sincrono) e 314-318 (errori AXI non portati all'host),
  `AWS_Fpga_Pcie_Memory_Map.md` r. 8-30 (BAR0 64 MiB sull'OCL, BAR4 128 GiB sul PCIS: "32 GiB dei 128" giusto).

NON verificato:

- I guasti che non ho rifatto (53 su 56): li prendo dai log dell'autore (`log6/`). Le 28 prove a caso non le ho
  rifatte. PicoRV32 intero e Rocket: solo letti in `log4/`.
- Il numero 210.210 di una lettura XDMA dello stato: è della `review` del giro 3 (corsa con `--ogni-dma 5000`), non
  rifatto da me; entra solo nel conto di controllo sopra.
- "con altre 5 prove sulla macchina" (riga "Prove a caso"): non si può rifare dopo.
- Tutto quello che `CL.md` e il file dei risultati già dicono non verificato (shell vera, tempi veri, sintesi,
  `piattaforma_vera.c` sulla F2, ordine fra lettura e scrittura sull'OCL).

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSI provati (C/A/M/B = **0/0/0/2**).

Le correzioni del giro 3 sono giuste e non hanno rotto niente che ho visto (18 prove dirette, 3 guasti nuovi presi,
lint, numeri di §3 e §6, corse corte rifatte con il comando scritto). Il B2 del revisore esterno del giro 3 è chiuso
solo in parte: la parte "comandi che non sono `avvio`" sui registri della macchina non ha ancora prova (B1 qui).

| # | Voto | Rilievo in una riga |
| --- | --- | --- |
| B1 | BASSO | "Solo `avvio` è rifiutato" (`CL.md` r. 32, regola 10) e "una lettura dei registri della macchina vale sempre" (regola 1) durante una scrittura PCIS: per gli altri registri della macchina (diretti 0x40 + 4k e indiretti) e per la lettura diretta di 0x44 nessuna prova; 4 guasti miei non presi |
| B2 | BASSO | `P9-shell-F2-risultati.md` r. 49 (riga PicoRV32): "il resto è l'host via OCL" contraddice r. 25-26 del file (125 letture via XDMA nel conto), e "dopo fab4a470 … solo un commento (`fnx_host.h`)" è vecchia: sono due commenti, anche in `fnx_host.c` |

## Rilievi, con la prova

### B1 — BASSO — `lab/rtl-fpga/fase3/rtl/fnx_cl.sv` r. 118, 316, 324, 331-334; `CL.md` r. 32 e regola 1 (r. 110-111)

**Cosa.** Con la correzione del giro 3, `prova_avvio_ocl_durante_pcis` fa durante una scrittura PCIS una scrittura
indiretta in un registro di un core con `[3:0] = 1` e una lettura indiretta di `avvio`. Restano senza prova, durante
una scrittura PCIS: una scrittura diretta in un registro della macchina che non è `avvio` (0x40 + 4k, k ≠ 1), una
scrittura indiretta in un registro della macchina che non è `avvio` (`A_MACCH(k)`, k ≠ 1) e la lettura diretta di
0x44. `CL.md` r. 32 dice "solo `avvio` è rifiutato" e la regola 1 dice che una lettura dei registri della macchina vale
sempre; il codice oggi è giusto, ma le prove non lo tengono.

**Prova 1, guasti miei** (`miei/miei.py --programmi 1`, `miei.log`; prima "senza guasti: tutte le prove passano"):

```
NON PRESO MIO:1 scritture dirette nei registri della macchina (0x40+4k) tutte rifiutate durante il PCIS
        r. 316:  if (!(p_scrittura_in_corso && e_avvio(32'h8000_0000 | 32'(aw_a[5:2])))) os <= O_PORTA;
             ->  if (!p_scrittura_in_corso) os <= O_PORTA;
NON PRESO MIO:2 e_avvio = bit 31 (ogni registro della macchina rifiutato durante il PCIS)
        r. 118:  return a[31] && a[3:0] == 4'd1;   ->  return a[31];
NON PRESO MIO:3 scrittura indiretta in un registro della macchina non avvio rifiutata
        r. 324:  ... && e_avvio(ind_addr))) ...    ->  ... && (e_avvio(ind_addr) || ind_addr[31]))) ...
NON PRESO MIO:4 lettura diretta di avvio (0x44) bloccata durante il PCIS
        r. 334:  os <= O_PORTA;  ->  if (!(p_scrittura_in_corso && e_avvio(32'h8000_0000 | 32'(ar_a[5:2])))) os <= O_PORTA;
test_guasti_cl: 4 guasti, 0 presi, 4 non presi [...] (312 s)
```

**Prova 2, il guasto cambia davvero il comportamento** (`miei/prova_solo_avvio.py`, `solo_avvio.log`): `vcpl=50`,
durante una scrittura PCIS di 64 parole da `ind(0, 0, 1700)` le operazioni OCL (una dopo ogni battuta): VCPL = 77 a
0x40, rilettura di 0x40; VCPL = 66 indiretto (`IND_ADDR` = `A_MACCH(0)`, `WLO`, `WHI`, `CMD` 1), rilettura di 0x40;
lettura di 0x44.

```
codice giusto -> ris [0, 77, 0, 0, 0, 0, 66, 0], vcpl 66, err_cl 0, err_m 0, dati giusti
MIO:1         -> ris [0, 50, 0, 0, 0, 0, 66, 0]                 (VCPL diretto buttato)
MIO:2         -> ris [0, 50, 0, 0, 0, 0, 50, 0], err_cl 4       (tutti e due buttati, bit 2 acceso)
MIO:3         -> ris [0, 77, 0, 0, 0, 0, 77, 0]                 (VCPL indiretto buttato)
MIO:4         -> ris [0, 77, 0, 0, 0, 0, 66, 66]                (0x44 letto col dato vecchio, non 0)
```

Quindi una prova di 8 operazioni prende tutti e 4; oggi un cambio che butta un comando buono (MIO:1-3) o dà una
lettura falsa (MIO:4) passa tutte le prove.

**Perché BASSO.** Il codice oggi è giusto (r. 118, 316, 324, 334 come dice il contratto), e `fnx_host.c` non manda
comandi OCL mentre va un DMA (regola 8); è la stessa specie del B2 del giro 3, di cui è il resto.

**Come si sistema.** In `prova_avvio_ocl_durante_pcis` le operazioni di `prova_solo_avvio.py` (o simili) con le loro
asserzioni; più i 4 guasti in `GUASTI`.

### B2 — BASSO — `docs/rtl-fpga/fase3/P9-shell-F2-risultati.md` r. 49 (riga "PicoRV32, firmware intero")

**Cosa e prova.**

1. La cella dice "875.729.628 cicli RTL (circa 1.409 per Vcycle con VCPL 587: il resto è l'host via OCL)". Lo stesso
   file a r. 24-26 dice che nel 1.409 ci sono anche "le 125 letture dello stato via XDMA (`--ogni-dma 5000`, circa
   210.000 cicli l'una)": 125 × 210.210 = 26.276.250 cicli via XDMA (`confronta_dma` usa `fnxh_leggi_blocco`,
   `banco_cl.cpp` r. 348-363), e anche gli XSEND di ogni Vcycle passano da XDMA (`fnxh_xsend` → `fnxh_leggi_blocco`,
   `fnx_host.c` r. 183). "Via OCL" è sbagliato per una parte: le due frasi del file si contraddicono. La `review` del
   giro 3 (B1, "Come si sistema") chiedeva di cambiare anche questa frase ("a r. 47 'il resto è l'host via OCL e le
   letture dello stato'"); la correzione ha cambiato solo r. 21-26.
2. Stessa cella: "Dopo fab4a470 nel RTL e nell'host è cambiato solo un commento (`fnx_host.h`)". Comando:

   ```
   $ git diff --stat fab4a470 HEAD -- lab/rtl-fpga/fase3/rtl lab/rtl-fpga/fase3/host
    lab/rtl-fpga/fase3/host/fnx_host.c | 3 ++-
    lab/rtl-fpga/fase3/host/fnx_host.h | 3 ++-
   ```

   Sono due commenti (il secondo è la correzione del giro 3 in `fnx_host.c` r. 110-112). Il senso regge (solo
   commenti: le corse dei chip valgono per il codice di oggi), la frase no.

**Perché BASSO.** Sono spiegazioni dentro una riga di risultati; nessun numero, regola o prova cambia.

**Come si sistema.** "il resto è l'host (OCL e XDMA: le letture dello stato e gli XSEND)" e "è cambiato solo il
testo di due commenti (`fnx_host.h`, `fnx_host.c`)".

## Rilievi del giro 3: chiusi?

| Rilievo del giro 3 | Correzione | Chiuso? Prova (mia) |
| --- | --- | --- |
| esterno B1: "guarda 0x08" dopo l'attesa non provato | `prova_corsie` (`test_cl.py` r. 293-299): bit 0 acceso da prima, 8 parole buone con `fnxh_scrivi_bar4`, vuole ECL e le parole scritte; guasto "BAR4 senza gli errori della CL dopo l'attesa" | **Sì**: guasto **preso** (`g_giro3.log`); la stringa del guasto (2 spazi) è solo r. 108-109, non quella dentro l'attesa (4 spazi) |
| esterno B2: nessuna prova che il rifiuto valga solo per `avvio` | `prova_avvio_ocl_durante_pcis` (r. 457-470): scrittura indiretta nel registro 1.793 (0x701, bit bassi 1) e lettura indiretta di `A_MACCH(1)` durante il PCIS; 2 guasti | **In parte**: i 2 guasti (i miei MIO:2 e MIO:4 del giro 3) **presi**; per gli altri registri della macchina e per 0x44 letto resta il buco → **B1** |
| gstack B1: corse corte senza le opzioni, 1.409 spiegato a metà | r. 21-26: comando con `--ogni-dma 0`, 125 letture XDMA nel conto | **Sì per r. 21-26**: comando rifatto, stessi totali (8.014.161, 8.039.734), conto chiuso allo 0,04 %; la frase di r. 49 non è cambiata → **B2** |
| note dei due revisori: commento di `fnx_host.c`, riga "Prove dirette" | commento r. 110-112; riga r. 45 con `avvio` a 0x44 e indiretto, BAR4 con gli errori accesi, rifiuto solo per `avvio` | **Sì** (letti) |

## Numeri dei documenti

| Dove | Scritto | Fonte o misura mia | Esito |
| --- | --- | --- | --- |
| `CL.md` §3 | 8,2 e 10,1 cicli per battuta; 527 e 648 cicli per 4 KB; 1.314 cicli la più lunga | `misura_4k.py`: 527 (8,23), 648 (10,12); `log6/cl.log` 1.314 | giusto |
| `CL.md` §6 | 1,9 e 1,6 GB/s; 7,45 GB/s; circa 2,1 ms | conti sopra | giusto |
| `CL.md` r. 26 | 18 guasti (9 + 4 + 1 + 4) | sezioni di `GUASTI` (lette) | giusto |
| `CL.md` r. 31-32 | prove e guasti nominati | ogni nome è una chiave (o un pezzo di chiave) di `GUASTI`, presa in `log6/` | giusto |
| risultati r. 21-26 | 1.279 dal comando scritto; 1.409 con 14 OCL e 125 XDMA | mie corse: 8.014.161 / 8.039.734; conto allo 0,04 % | giusto |
| risultati r. 46 | 28 su 28, 7 configurazioni, 1.314, 604 s, `log6/cl.log` | `cl.log`; `TORI` ha 7 righe | giusto |
| risultati r. 47 | 56 su 56 (54 + 2), 765 + 778 + 782 s, 18 prove + 4 programmi | `log6/0-2.log` (20 + 18 + 18, "4 programmi x 2 Vcycle"); conteggio `ast` | giusto |
| risultati r. 48 | lint passato, 0 avvisi nei nostri file | `lint_mio.sh`, rc 0 | giusto |
| risultati r. 49 | "il resto è l'host via OCL"; "solo un commento (`fnx_host.h`)" | r. 25-26 dello stesso file; `git diff --stat` | **B2** |
| risultati tabella dei giri | giro 3: 0/0/0/1 e 0/0/0/2 | i due rapporti del giro 3 | giusto |

## Note (non rilievi: senza prova di un errore che conti)

- `test_cl.py` r. 465: il commento "8 battute: un'operazione dopo ognuna" è per 64 parole da `ind(0, 0, 1700)`:
  byte 13.600, 13.600 mod 64 = 32, quindi sono 9 battute. Le 7 operazioni stanno comunque dentro la scrittura (i
  guasti nuovi sono presi); è solo il commento.
- BAR0 sulla F2 è "prefetchable" (`AWS_Fpga_Pcie_Memory_Map.md` r. 12-13); `piattaforma_vera.c` r. 57 lo apre senza
  `BURST_CAPABLE` (non write combining), come serve ai registri OCL. Va bene così; da tenere quando si prova sulla F2.

## Guasti miei (tutti)

| Guasto | Dove | Esito |
| --- | --- | --- |
| MIO:1 scritture dirette 0x40 + 4k tutte rifiutate durante il PCIS | `fnx_cl.sv` r. 316 | **non preso** (B1) |
| MIO:2 `e_avvio` = bit 31 | r. 118 | **non preso** (B1) |
| MIO:3 scrittura indiretta in un registro della macchina rifiutata | r. 324 | **non preso** (B1) |
| MIO:4 lettura diretta di 0x44 bloccata durante il PCIS | r. 334 | **non preso** (B1) |

Processi: tutti i miei sono finiti (quelli in `/tmp/gstack-p9-giro4/` non sono miei e non li ho toccati). File solo in
`/tmp/esterno-p9-giro4/` e questo rapporto.
