# Revisore esterno, P9 codice (CL per la shell F2), giro 5 (22/12/2026)

Revisore: un'altra istanza di Claude, con solo i file e la domanda (seconda opinione indipendente). Ramo
`claude/agenti`, HEAD `333b4b6a` (merge; sul bersaglio uguale a `70452f6c`: `git diff --stat 70452f6c HEAD --
lab/rtl-fpga/fase3 docs/rtl-fpga/contratti/CL.md docs/rtl-fpga/fase3/` vuoto; `git status` vuoto). Le correzioni del
giro 4 sono in `70452f6c` (`git diff 76ce0e46 70452f6c`, sul bersaglio: `test_cl.py` +18 −2, `test_guasti_cl.py` +12,
`CL.md` 1 riga, `P9-shell-F2-risultati.md`; nessun cambio in `rtl/`, `host/`, `f2/`). Nel repo ho scritto solo questo
file. Ho lavorato in una copia (`git archive HEAD` in `/tmp/esterno-p9-giro5/repo/`), con `FNXR_CARTELLA` e `TMPDIR`
sotto `/tmp/esterno-p9-giro5/`. Log in `/tmp/esterno-p9-giro5/*.log`, script miei in `/tmp/esterno-p9-giro5/miei/`.

## Cosa ha verificato / cosa NON ha verificato

Verificato (comandi eseguiti qui, Verilator 5.054):

- `python test_cl.py --caso 0`: **18 prove dirette su 18 passate** (36 s, `caso0.log`).
- `python test_cl.py` intero: **18 dirette + 28 programmi a caso × 3 Vcycle uguali al modello**, la transazione più
  lunga **1.314 cicli** (`cl_intero.log`, 424 s; con le librerie delle dirette già costruite). Uguale a quello che
  dice il file dei risultati r. 46 (28 su 28, 1.314).
- I guasti del file che toccano il rifiuto di `avvio` (`--solo 'rifiutat' --programmi 1`, `g_rifiutat.log`): **7 presi
  su 7**, cioè i 5 nuovi del giro 4 ("bit bassi non guardati", "guardato solo il bit 0", "avvio diretto: rifiutati tutti
  i registri della macchina", "avvio indiretto: rifiutati tutti i registri della macchina", "lettura diretta di avvio
  rifiutata durante il PCIS") più i 2 del giro 3. Ogni guasto nuovo cambia il risultato che la prova nuova guarda:
  `[0, 50, 0, 0, 0, 0, 50, 0, 0]` (VCPL diretto e indiretto buttati), `[0, 50, 0, 0, 0, 0, 66, 0, 0]` (solo il diretto),
  `[0, 77, 0, 0, 0, 0, 77, 0, 0]` (solo l'indiretto), `[0, 77, 0, 0, 0, 0, 66, 66, 0]` (0x44 letto col dato vecchio 66
  al posto di 0); "guardato solo il bit 0" preso dal bit 2 acceso (scrittura a k = 3).
- 3 guasti miei (`miei/miei.py`, stesso metodo di `test_guasti_cl.py`, 18 prove dirette + 1 programma a caso,
  `miei.log`): 2 presi (bit 2 acceso anche fuori da `O_LIBERO`; `p_scrittura_in_corso` senza `P_BRESP`), 1 non preso
  (nota N1 sotto, non è un rilievo).
- `misura_4k.py`: 527 / 648 / 1.049 / 1.301 cicli (8,23 / 10,12 / 8,20 / 10,16 per battuta): uguali a `CL.md` §3.
- Lint del top: `lint_f2.sh` copiato con `AWS=/home/claude/ext/aws-fpga-f3` (senza il `git fetch` di
  `prendi_aws_cl.sh`); la cartella è al commit `c0671419...`, i 4 sha256 uguali a quelli di `prendi_aws_cl.sh` (primi 16
  caratteri confrontati): "lint F2: passato (0 avvisi ...)", rc 0, `cmp` col top del repo passato.
- Conteggi: `GUASTI` ha 59 voci (44 in `fnx_cl.sv`, 15 in `fnx_host.c`), `GUASTI_TOP` 2, `PROVE` 18 (import di
  `test_guasti_cl` e `test_cl`): "61 guasti (59 + 2)" e "18 prove dirette" del file dei risultati sono giusti.
- Log dell'autore `/tmp/p9/log7/` (solo letti): 22 + 20 + 19 = **61 presi, 0 non presi**, in 793 + 814 + 757 s, ognuno
  con "senza guasti: tutte le prove passano"; `cl.log`: 18 dirette, 28 programmi, 1.314 cicli, 570 s. Tutti partiti alle
  11:27:41 o dopo, mentre `test_cl.py` e `test_guasti_cl.py` sono stati scritti l'ultima volta alle 11:18:54 e
  `fnx_cl.sv` e `fnx_host.c` prima (09:04, 10:37): i log sono del codice di oggi. Commit alle 11:43:28.
- `git diff fab4a470 HEAD -- lab/rtl-fpga/fase3/rtl lab/rtl-fpga/fase3/host`: cambiano solo due commenti, in
  `fnx_host.h` e `fnx_host.c`: la frase nuova "sono cambiati solo commenti (`fnx_host.h`, `fnx_host.c`)" è vera.
  Log `log4/` (PicoRV32 e Rocket, codice di `fab4a470`) letti: 621.533 Vcycle, 875.729.628 cicli RTL, 14 letture
  complete, 127.160.367 transazioni, 1.314, 0 oltre, 0 errori, 290 Vcycle/s; Rocket 24.000 Vcycle, 191.886.448 cicli,
  3 letture (l'ultima 262,9 s), 28.160.786 transazioni, 11 Vcycle/s: uguali alle righe 49-50.
- Letti: `fnx_cl.sv` intero, `fnx_host.c`, `fnx_host.h`, `fnx_cl_mappa.h`, `piattaforma.h`, `piattaforma_vera.c`,
  `f2/lint_f2.sh`, `prendi_aws_cl.sh`, `fai_top.py`, `test_cl.py` (classe `Porta`, prove dirette fino a
  `prova_reset`, `prova_canali`, `TORI`, `caso`), `test_guasti_cl.py` intero, `piattaforma_cl.cpp` r. 1-340 (maestri OCL e
  PCIS, `fai_durante`), il diff di `piattaforma_cl.cpp/.h` dopo `fab4a470` (solo i casi 7-8 di `finta_canali`),
  `rtl_cl.py` r. 1-80, `CL.md` intero, `P9-shell-F2-risultati.md` intero, i due rapporti del giro 4; spec AWS
  `AWS_Shell_Interface_Specification.md` r. 195-400 (reset sincrono, PCIS e tempi massimi, AxSIZE, accessi non allineati,
  OCL a 32 bit), `CL_TEMPLATE.sv` r. 95-152 (le uscite PCIS e OCL che il top sostituisce: tutte collegate a `fnx_cl` o
  a 0, `ruser` compreso; `cl_sh_dma_wr_full`/`rd_full` restano a 0 come nel template, `fnx_cl_f2.sv` r. 55-56).

NON verificato:

- I guasti che non ho rifatto (54 su 61): li prendo dai log dell'autore (`log7/`). PicoRV32 intero e Rocket: solo letti
  in `log4/`.
- Tutto quello che `CL.md` e il file dei risultati già dicono non verificato (shell vera, tempi veri, sintesi,
  `piattaforma_vera.c` sulla F2, ordine fra lettura e scrittura sull'OCL, come la CPU spezza BAR4 e con che AxSIZE).
- Il numero 210.210 di una lettura XDMA e le due corse corte di PicoRV32: rifatti dai revisori del giro 3 e 4, il codice
  non è cambiato da allora; non li ho rifatti.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO provati (C/A/M/B = **0/0/0/0**).

I rilievi del giro 4 sono chiusi tutti, con la prova (tabella sotto). Le correzioni non hanno introdotto errori che ho
visto: 18 prove dirette e 28 a caso passate, i 5 guasti nuovi presi ognuno dalla prova nuova, i numeri e le frasi
cambiate nei due documenti sono veri. Resta una nota senza voto (N1).

## Rilievi del giro 4: chiusi?

| Rilievo del giro 4 | Correzione | Chiuso? Prova (mia) |
| --- | --- | --- |
| gstack B1 = esterno B1: "solo `avvio` è rifiutato" senza prova per gli altri registri della macchina (bit bassi di `e_avvio`, scrittura diretta e indiretta, lettura diretta di 0x44) | `prova_avvio_ocl_durante_pcis` (`test_cl.py` r. 473-486): durante una scrittura PCIS di 80 parole da `ind(0, 0, 1700)`, VCPL = 77 a 0x40 e riletto, VCPL = 66 indiretto e riletto, 0x44 letto (0), 0 scritto in 0x4C (k = 3); vuole `ris[1] == 77`, `ris[6] == 66`, `ris[7] == 0`, errori a 0, nessun Vcycle, VCPL 66, dati PCIS giusti; 5 guasti | **Sì**: i 5 guasti nuovi presi (`g_rifiutat.log`, risultati sopra). Sono gli stessi 4 guasti MIO:1-4 del revisore esterno del giro 4 (stesse stringhe: r. 316 → `!p_scrittura_in_corso`; `e_avvio` → `a[31]`; r. 324 → `ind_addr[31]`; r. 334 col rifiuto) più `a[31] && a[0]` (MIO:2 della `review`). Le 9 operazioni stanno dentro la scrittura: 13.600 mod 64 = 32, quindi 4 + 9 × 8 + 4 = 80 parole in 11 battute, e `fai_durante` fa un'operazione dopo ognuna delle prime 9 (`piattaforma_cl.cpp` r. 268); lo conferma il guasto sulla lettura di 0x44 (dato vecchio 66) |
| gstack B2: "con altre 5 prove sulla macchina" | tolto | **Sì**: r. 46 dice ora "570 s ... (`/tmp/p9/log7/cl.log`)", e `log7/cl.log` dice 570 s |
| gstack B3 = esterno B2: "solo un commento (`fnx_host.h`)"; "il resto è l'host via OCL" | "solo commenti (`fnx_host.h`, `fnx_host.c`)"; "via OCL e XDMA, conto in cima" | **Sì**: `git diff fab4a470 HEAD` sopra (due commenti); r. 49 e r. 24-26 ora dicono la stessa cosa |
| note senza voto: commento "8 battute", docstring | "9 battute (il byte 13.600 non è allineato a 64): 7 operazioni" (r. 467) e docstring con "il rifiuto vale solo per `avvio`" | **Sì**: 64 parole da 13.600: 4 + 7 × 8 + 4 = 64, 9 battute; il commento nuovo "11 battute: 9 operazioni" (r. 479) è giusto per lo stesso conto |

## Errori nuovi delle correzioni?

Nessuno provato. Guardati:

- Il blocco nuovo di `prova_avvio_ocl_durante_pcis` parte da VCPL = 50 (`P.w(M, 50)`) e lo rimette a 50 alla fine, quindi
  il blocco dopo ("a PCIS fermo lo stesso avvio va") trova lo stesso stato di prima; `n0` è riletto prima del DMA; l'`IND_ADDR`
  lasciato a `A_MACCH(0)` non serve dopo (il blocco dopo usa 0x44).
- La scrittura di 0 in k = 3 (errori) non spegne niente (gli errori sono già 0) ma serve: con il guasto "guardato solo il
  bit 0" è rifiutata e accende il bit 2, che `P.err_cl() == 0` vede (preso).
- Le stringhe dei 5 guasti nuovi compaiono una volta sola in `fnx_cl.sv` (se no `prepara` si ferma: tutti e 7 sono
  partiti); il guasto "lettura diretta..." usa la riga 333-334 con i suoi 14 spazi, unica.
- `CL.md` r. 32: i nomi nuovi ("bit bassi non guardati", "guardato solo il bit 0", "rifiutati tutti i registri della
  macchina" diretto e indiretto, "lettura diretta di avvio rifiutata") sono pezzi di chiavi di `GUASTI`, tutte prese in
  `log7/` e qui. Il conto "18 guasti del ponte PCIS e dell'arbitro (9 + 4 + 1 + 4)" di r. 26 resta giusto: i nuovi
  sono nella sezione `# avvio` (`test_guasti_cl.py` r. 70-100).
- File dei risultati r. 45 (la frase nuova sulle scritture e letture non rifiutate) e la tabella "Rilievi del giro 4"
  (r. 141-148) dicono quello che fa la prova; la riga 4 della tabella dei giri riporta 0/0/0/3 e 0/0/0/2, come i due
  rapporti del giro 4.

## Numeri dei documenti

| Dove | Scritto | Fonte o misura mia | Esito |
| --- | --- | --- | --- |
| `CL.md` §3 | 8,2 e 10,1 cicli per battuta; 527 e 648 cicli per 4 KB; 1.314 la più lunga | `misura_4k.py` (527, 648, 8,23, 10,12); `cl_intero.log` 1.314 | giusto |
| `CL.md` r. 26 | 18 guasti (9 + 4 + 1 + 4) | sezioni di `GUASTI` | giusto |
| `CL.md` r. 32 | prove e guasti della regola 10 | chiavi di `GUASTI`, prese | giusto |
| risultati r. 45 | 18 su 18 dirette | `caso0.log` | giusto |
| risultati r. 46 | 28 su 28, 7 configurazioni, 1.314, 570 s, `log7/cl.log` | `cl_intero.log` (28, 1.314); `TORI` 7 righe; `log7/cl.log` 570 s | giusto |
| risultati r. 47 | 61 su 61 (59 + 2), 793 + 814 + 757 s | `log7/0-2.log`; conteggio con import | giusto |
| risultati r. 48 | lint passato, 0 avvisi nei nostri file | `lint_mio.sh` rc 0 | giusto |
| risultati r. 49-50 | numeri di `log4/`; "solo commenti (`fnx_host.h`, `fnx_host.c`)" | `log4/*.log`; `git diff fab4a470 HEAD` | giusto |

## Note (non rilievi: nessun errore provato che conti)

- **N1.** Un guasto mio non è preso: `fnx_cl.sv` r. 323 `o_cmd_lettura <= !w_d[0];` → `o_cmd_lettura <= 1'b1;` (anche un
  comando di scrittura, 0x1C = 1, riscrive 0x20/0x24 con la risposta della porta). Sonda (`miei/sonda_rlo.py`,
  `sonda_rlo.log`): dopo una lettura indiretta di 0x5555_6666_7777_8888 e poi una scrittura indiretta altrove, il codice
  giusto lascia RLO/RHI = 0x77778888 / 0x55556666, il guasto li porta a 0 / 0. Nessuna prova lo vede. Non lo conto come
  rilievo: il codice è giusto, `fnx_host.c` legge 0x20/0x24 solo subito dopo un comando di lettura (`fnxh_leggi`,
  r. 44-47), e `CL.md` §2 dice solo "dato letto", senza dire che una scrittura lo lascia com'è. Se si vuole tenere anche
  questo: in `prova_registri_ocl`, dopo `P.hw(a, ...)`/`P.hr(a)`, una `P.hw` altrove e poi RLO/RHI uguali a prima.
- `pcis_wid`, `ocl_cl_wstrb` e gli `AxUSER/AxCACHE/AxPROT` della shell non entrano nella CL (`fnx_cl_f2.sv`): va bene per
  le scritture OCL da 32 bit allineate che il contratto chiede (`CL.md` §2); una scrittura OCL con `wstrb` parziale
  sarebbe presa intera. È già fra le cose che si vedono solo con la shell vera.

## Guasti miei (tutti)

| Guasto | Dove | Esito |
| --- | --- | --- |
| MIO:1 bit 2 acceso anche fuori da `O_LIBERO` (`if (aw_ok && w_ok && p_scrittura_in_corso && ...`) | `fnx_cl.sv` r. 293 | preso (`prova_canali`, caso 5) |
| MIO:2 il comando di scrittura riscrive anche 0x20/0x24 | r. 323 | **non preso** (N1, non un rilievo) |
| MIO:3 `p_scrittura_in_corso` senza `P_BRESP` | r. 245 | preso (`prova_canali`, caso 6, d = 60) |

Processi: tutti i miei sono finiti. File solo in `/tmp/esterno-p9-giro5/` e questo rapporto.
