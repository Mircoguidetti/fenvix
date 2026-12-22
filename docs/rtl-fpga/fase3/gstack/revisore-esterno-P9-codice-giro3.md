# Revisore esterno, P9 codice (CL per la shell F2), giro 3 (22/12/2026)

Revisore: un'altra istanza di Claude, con solo i file e la domanda (seconda opinione indipendente). Ramo
`claude/agenti`, HEAD `906dcd6d` (merge che sul bersaglio cambia solo `contratti/FNX-IR-v2.md`, fuori dal bersaglio);
le correzioni del giro 2 sono in `4f53a38d` (`git diff fab4a470 4f53a38d`). Nel repo ho scritto solo questo file.
Ho lavorato in una copia (`git archive HEAD` in `/tmp/esterno-p9-giro3/repo/`), con `FNXR_CARTELLA` e `TMPDIR` sotto
`/tmp/esterno-p9-giro3/`. Log in `/tmp/esterno-p9-giro3/*.log`.

## Cosa ha verificato / cosa NON ha verificato

Verificato (comandi eseguiti qui, Verilator 5.054):

- `python test_cl.py --caso 0`: **18 prove dirette su 18 passate** (40 s, `caso0.log`).
- Guasti nuovi del giro 2, con le 18 prove dirette e 1 programma a caso: "avvio dall'OCL non bloccato con l'AW preso
  nello stesso ciclo" e "avvio indiretto non bloccato con l'AW preso nello stesso ciclo" **presi**
  (`(7, 1, 1, 0, 4, 1)`: caso 7, d 1, AW al ciclo 1, OCL al ciclo 0, bit 2 acceso ma il Vcycle è partito;
  `g_stesso.log`); i 3 guasti di BAR4, fra cui il nuovo "BAR4 guarda lo stato al posto degli errori della macchina",
  **presi** (`g_bar4.log`).
- 6 guasti miei (`miei/miei.py`, stesso metodo di `test_guasti_cl.py`): 3 presi, **3 non presi** (B1 e B2 sotto).
- `misura_4k.py`: 527 / 648 / 1.049 / 1.301 cicli (8,23 / 10,12 / 8,20 / 10,16 per battuta): uguali a `CL.md` §3.
- Lint del top: `lint_f2.sh` copiato con `AWS=/home/claude/ext/aws-fpga-f3` (per non fare il `git fetch` di
  `prendi_aws_cl.sh`), sha256 dei 4 file di AWS controllati a mano (uguali a `prendi_aws_cl.sh`): "lint F2: passato
  (0 avvisi ...)", rc 0, `cmp` col top del repo passato.
- Conteggi dei guasti per sezione di `GUASTI` (awk): 9 + 4 + 7 + 1 + 4 + 5 + 7 + 14 = 51, più 2 di `GUASTI_TOP` = 53;
  le 4 sezioni del ponte e dell'arbitro sono 9 + 4 + 1 + 4 = 18, come dice ora `CL.md` r. 26.
- Log dell'autore `/tmp/p9/log5/` (solo letti): 19 + 17 + 17 = 53 presi, 894 + 858 + 864 s; `cl.log` 28 programmi,
  1.314 cicli, 662 s di prove a caso, 771 s in tutto. Partiti alle 10:00:02, dopo l'ultimo cambio dei sorgenti
  (09:59:31, `test_cl.py`); il commit è delle 10:17 e il working tree è uguale a HEAD (`git status` vuoto).
- `/tmp/p9/log4/` (solo letti): PicoRV32 621.533 Vcycle, 875.729.628 cicli, 290 Vcycle/s; Rocket 24.000 Vcycle,
  191.886.448 cicli, 11 Vcycle/s, ultima lettura 262,9 s: sono i numeri del file dei risultati.
  `git diff fab4a470 HEAD -- rtl host f2`: cambia solo `fnx_host.h` (un commento), come dice il file.
- Due corse corte di PicoRV32 con la CL (`prova_v2.py ... --rtl --cl --cicli 1` e `--cicli 21`, `--ogni-n1 1000000
  --ogni-dma 1000000`): 8.224.371 e 8.250.224 cicli RTL, (8.250.224 − 8.224.371) / 20 = **1.292,65** cicli per
  Vcycle (`pico_1.log`, `pico_21.log`). `/tmp/prova_pico/` non è cambiata (nessun file più nuovo).
- Letti: `fnx_cl.sv` intero, `fnx_host.c`, `fnx_host.h`, `fnx_cl_mappa.h`, `piattaforma_vera.c`, `piattaforma.h`,
  `f2/` (tutti), `piattaforma_cl.cpp` (maestri OCL, PCIS e `motore`/`finta_canali`), `test_cl.py` e
  `test_guasti_cl.py` interi, `CL.md` intero, `P9-shell-F2-risultati.md` intero; `fnx_macchina.sv` per `avvio`
  (r. 58: guarda solo `h_addr[31]`, `h_we` e `[3:0] == 1`, come `e_avvio`); spec AWS
  (`AWS_Shell_Interface_Specification.md` r. 200-243 e 318-350, `AWS_Shell_ERRATA.md` r. 5-16: `AxSIZE` solo 6,
  solo INCR, indirizzo non allineato al DW con `wstrb` giusti, tutti trattati dalla CL).

NON verificato:

- I guasti che non ho rifatto (48 su 53): li prendo dai log dell'autore (`log5/`). Le prove a caso con 28 programmi
  non le ho rifatte.
- I numeri esatti delle due corse corte dell'autore (8.039.734 e 8.014.161): non c'è un log e il file non dà il
  comando; con il mio comando vengono altri (sopra). Vedi le note.
- Tutto quello che `CL.md` e il file dei risultati già dicono non verificato (shell vera, tempi veri, sintesi,
  `piattaforma_vera.c` sulla F2).

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSI provati (C/A/M/B = **0/0/0/2**).

I rilievi del giro 2 sono chiusi tutti (tabella sotto). Le correzioni non hanno rotto niente che ho visto: 18 prove
dirette passate, lint pulito, i guasti nuovi presi, numeri di `CL.md` §3 uguali. I due bassi sono buchi delle prove
su codice che oggi è giusto, della stessa specie del B1 della `review` al giro 2.

| # | Voto | Rilievo in una riga |
| --- | --- | --- |
| B1 | BASSO | Regola 9 "e guarda 0x08": il controllo degli errori della CL **dopo** l'attesa del contatore (`fnx_host.c` r. 108-109) non ha prova; toglierlo non fa fallire niente |
| B2 | BASSO | Che il rifiuto valga **solo** per `avvio` (bit 31 in `e_avvio`, `w_d[0]` per il comando indiretto) non ha prova: allargare il rifiuto a comandi che non sono `avvio` non fa fallire niente |

## Rilievi, con la prova

### B1 — BASSO — `lab/rtl-fpga/fase3/host/fnx_host.c` r. 108-109; `CL.md` regola 9 (r. 128-131) e la sua riga in tabella (r. 31)

**Cosa.** `fnxh_scrivi_bar4` guarda 0x08 in due posti: dentro l'attesa (r. 103-104, solo se il contatore non è
ancora arrivato) e dopo (r. 108-109). Il secondo è quello che vede un errore della CL quando il contatore arriva
subito (nella finta le scritture BAR4 finiscono dentro `pf_bar4_scrivi`, quindi l'attesa esce al primo giro), per
esempio un bit acceso da prima. Nessuna prova ci arriva: il guasto del file "attesa del contatore senza tempo massimo
né errori" toglie solo quello dentro l'attesa.

**Prova.** Guasto mio MIO:6, r. 108-109 tolte (`miei.py`, 18 prove dirette + 1 programma a caso):

```
NON PRESO MIO:6 BAR4: errori della CL dopo l'attesa non guardati
```

E con il codice giusto la riga conta (`miei/prova_bar4_ecl.py`): con il bit 0 della CL acceso prima, 8 parole buone
con `fnxh_scrivi_bar4`:

```
errori CL prima: 1
fnxh_scrivi_bar4 con 8 parole buone e il bit 0 già acceso: 4 (ECL = 4 ) contatore salito di 8
```

Senza le r. 108-109 la stessa chiamata torna OK (il contatore è salito di 8, l'attesa esce subito, non resta altro
controllo della CL).

**Perché BASSO.** Il codice oggi è giusto; l'errore si vedrebbe comunque al Vcycle dopo (`fnxh_aspetta` guarda
0x08, provato da "errori della CL non guardati dopo il Vcycle").

**Come si sistema.** In `prova_corsie`, come per gli errori della macchina al giro 2: un bit della CL acceso da prima
e una `fnxh_scrivi_bar4` buona che vuole ECL (poi spento: OK); più un guasto che toglie le r. 108-109.

### B2 — BASSO — `lab/rtl-fpga/fase3/rtl/fnx_cl.sv` r. 117-119 e 324; `CL.md` regola 10 (r. 133-134)

**Cosa.** La regola 10 rifiuta solo `avvio` dall'OCL durante una scrittura PCIS; gli altri comandi OCL passano
(`prova_arbitro` ne fa durante il PCIS). Il "solo" sta in due condizioni: `e_avvio` guarda il bit 31 (un indirizzo
di un core con `[3:0] = 1` non è `avvio`), e la strada indiretta rifiuta solo una scrittura (`w_d[0]`). Tutte e due
si possono togliere senza che una prova fallisca: le prove dirette usano solo indirizzi con `[3:0] ≠ 1` durante il
PCIS (`prova_arbitro`: 1790 = 0x6FE e il programma 3333 = 0xD05) e nessuna lettura indiretta di `avvio`.

**Prova.** Guasti miei (`miei.py`, 18 prove dirette + 1 programma a caso, `miei.log`):

```
NON PRESO MIO:2 e_avvio senza il bit 31                 (return a[31] && a[3:0] == 4'd1;  ->  return a[3:0] == 4'd1;)
NON PRESO MIO:4 lettura indiretta di avvio bloccata     (r. 324 senza "w_d[0] &&")
```

Con MIO:2 una scrittura indiretta in un registro di un core con `[3:0] = 1` (per esempio `ind(0, 0, 1777)`) durante
una scrittura PCIS non arriva alla porta (r. 324 non va in `O_PORTA`) e accende il bit 2 (r. 295): un comando
buono buttato. Con MIO:4 una lettura indiretta di 0x8000_0001 durante il PCIS non va alla porta e lascia in
0x20/0x24 il dato vecchio invece di 0.

**Perché BASSO.** Il codice oggi è giusto (r. 118 e 324 come dice il contratto), e l'host di `fnx_host.c` non manda
comandi OCL mentre va un DMA (le chiamate XDMA tornano a fine trasferimento e BAR4 aspetta il contatore): il caso
serve solo se un host non segue la regola 8. Gli altri 3 guasti miei vicini sono presi (sotto).

**Come si sistema.** In `prova_avvio_ocl_durante_pcis` o `prova_arbitro` una scrittura indiretta durante il PCIS in
un registro con `[3:0] = 1` (deve arrivare, bit 2 spento) e una lettura indiretta di `A_MACCH(1)` (0, bit 2 spento);
più i due guasti.

## Rilievi del giro 2: chiusi? Sì, tutti

| Rilievo del giro 2 | Correzione | Chiuso? Prova (mia) |
| --- | --- | --- |
| gstack B1: la prova di BAR4 non distingueva errori e stato della macchina | `prova_corsie`: a motore fermo con gli errori accesi EMACCHINA, spenti OK; guasto nuovo | **Sì**: `test_cl.py:285-292`; guasto "BAR4 guarda lo stato al posto degli errori della macchina" **preso** (`g_bar4.log`) |
| gstack B2: "AW nello stesso ciclo" provato solo con 0x44 | `finta_canali` casi 7 e 8 (0x1C, con `IND_ADDR` = 0x8000_0001), `prova_canali` li gira come 5 e 6; guasto nuovo | **Sì**: guasto "avvio indiretto non bloccato con l'AW preso nello stesso ciclo" **preso** al confine giusto (d 1); i miei MIO:1 (0x44 non bloccato, bit 2 acceso lo stesso), MIO:3 (bit 2 non acceso per l'indiretto) e MIO:5 (0x44 non bloccato in `P_BRESP`) **presi** |
| gstack B3 = esterno B2: "20 guasti" in `CL.md` | "18 (9 + 4 + 1 + 4)" | **Sì**: conteggio awk sopra |
| esterno B1: "1.280 cicli per Vcycle" senza fonte | scritto da dove viene (due corse corte) e perché la corsa intera dà 1.409 | **Sì** nel senso del rilievo: la mia corsa dà 1.292,65, la `review` del giro 2 1.279,8, l'autore 1.278,65: "circa 1.280" regge (1 % di differenza). Le cifre esatte dell'autore non le ho rifatte (note) |
| gstack, consigli: commenti di `piattaforma_cl.h` e `fnx_host.h` | aggiornati | **Sì**: `piattaforma_cl.h` r. 31-35 elenca i casi 1-8; `fnx_host.h` r. 37-38 dice ECL/ETEMPO/EMACCHINA |

## Numeri dei documenti

| Dove | Scritto | Fonte o misura mia | Esito |
| --- | --- | --- | --- |
| `CL.md` §3 | 8,2 e 10,1 cicli per battuta; 527 e 648 cicli per 4 KB | `misura_4k.py`: 527 (8,23), 648 (10,12), 1.049, 1.301 | giusto |
| `CL.md` r. 26 | 18 guasti (9 + 4 + 1 + 4) | awk su `GUASTI` | giusto |
| `CL.md` tabella | prove e guasti nominati | ogni guasto nominato nelle righe 9 e 10 è in `GUASTI` (letto); prove in `PROVE` | giusto |
| risultati, guasti | 53 su 53, 51 + 2, 894 + 858 + 864 s, 4 programmi | `log5/0-2.log` (19 + 17 + 17, "4 programmi x 2 Vcycle"); conteggio awk | giusto |
| risultati, prove a caso | 28 su 28, 1.314 cicli, 771 s | `log5/cl.log` | giusto |
| risultati, PicoRV32 e Rocket rifatti | 621.533 / 875.729.628 / 290 Vcycle/s; 24.000 / 191.886.448 / 11 Vcycle/s / 262,9 s | `log4/` | giusto |
| risultati, "circa 1.280 cicli" | (8.039.734 − 8.014.161) / 20 = 1.279 | conto giusto (1.278,65); mia corsa 1.292,65 | giusto come "circa"; cifre non rifatte (note) |
| risultati, dopo `fab4a470` | cambia solo un commento in `fnx_host.h` | `git diff fab4a470 HEAD --stat -- rtl host f2` | giusto |

## Note (non rilievi: senza prova di un errore)

- `P9-shell-F2-risultati.md` r. 21-24: le due corse corte non hanno log né comando. Con `--cicli 1/21 --ogni-n1
  1000000 --ogni-dma 1000000` io ho 8.224.371 e 8.250.224 cicli (non 8.014.161 e 8.039.734), per Vcycle 1.292,65.
  Il "circa 1.280" regge; scrivere il comando (o salvare il log) renderebbe le cifre rifacibili, come chiede la
  regola dei calcoli di CLAUDE.md.
- `P9-shell-F2-risultati.md`, riga "Prove dirette": per `prova_canali` non dice che ora c'è anche l'`avvio`
  indiretto (casi 7 e 8). Non è sbagliato, è solo meno di quello che c'è (lo dice `CL.md` r. 32).
- `fnx_host.c` r. 110-111, consiglio del giro 2 ancora aperto: "l'host li spegne dopo averli guardati" vale per chi
  chiama; `fnx_host.c` non ha una funzione che spegne gli errori.

## Guasti miei (tutti)

| Guasto | Dove | Esito |
| --- | --- | --- |
| MIO:1 `avvio` a 0x44 non bloccato (bit 2 acceso lo stesso) | `fnx_cl.sv` r. 316 | preso |
| MIO:2 `e_avvio` senza il bit 31 | r. 118 | **non preso** (B2) |
| MIO:3 bit 2 non acceso per l'`avvio` indiretto | r. 295 | preso |
| MIO:4 lettura indiretta di `avvio` bloccata | r. 324 | **non preso** (B2) |
| MIO:5 `avvio` a 0x44 non bloccato in `P_BRESP` | r. 316 | preso (`(6, 60, 4)`) |
| MIO:6 BAR4 senza il controllo di 0x08 dopo l'attesa | `fnx_host.c` r. 108-109 | **non preso** (B1) |

Processi: tutti i miei sono finiti. File solo in `/tmp/esterno-p9-giro3/` e questo rapporto.
