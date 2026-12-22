# Fase 3, P9: integrazione con la shell F2, risultati della parte gratis (22/12/2026)

Piano: `P9-shell-F2-piano.md` (3 giri di revisione, il terzo pulito). Contratto: `docs/rtl-fpga/contratti/CL.md` v1.
Etichette: MISURATO, STIMATO, RIPORTATO, DICHIARATO.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054 su questa macchina, 22/12): la CL (`fnx_cl.sv`) con dentro il core di P3-P7,
  guidata dall'host vero (`fnx_host.c`, compilato con `-Werror`) attraverso una shell finta che fa AXI come la shell
  nel caso peggiore (`piattaforma_cl.cpp`): ogni programma corre uguale al modello ciclo per ciclo, con il
  caricamento via XDMA, i Vcycle via OCL, gli scambi via XDMA, e lo stato intero riletto via XDMA e via OCL. Numeri
  e prove sotto.
- Verificato (MISURATO): il top per la shell (`f2/fnx_cl_f2.sv`, fatto dal `CL_TEMPLATE.sv` di AWS al commit
  `c0671419`) passa `verilator --lint-only` con `cl_ports.vh` e lo stub `sh_ddr` di AWS, zero avvisi nei nostri file.
- NON verificato (non si può gratis): che la shell vera mandi le transazioni come la finta (tempi, ordine fra OCL e
  PCIS, come la CPU spezza le scritture di BAR4, come il driver XDMA spezza una chiamata, se `pwrite`/`pread`
  tornano a trasferimento finito, quale tempo massimo vale per XDMA: il progetto vale per 8 µs, il caso peggiore).
  Lo prova la simulazione con il kit AWS, a pagamento: passo dopo, serve il sì di Mirco.
- NON verificato: sintesi, posto nella VU47P e frequenza (a pagamento); `host/piattaforma_vera.c` (copia della 3a
  cambiata per più FPGA in un processo) compila con gli header dell'SDK di AWS ma non è corsa sulla F2.
- NON verificato: la velocità vera dell'host. In Verilator un Vcycle di PicoRV32 costa circa 1.280 cicli della CL
  contro 587 di VCPL (MISURATO con due corse corte, `programmi/prova_v2.py /tmp/prova_pico/pico.fnx --rtl --cl
  --cicli-rif N --ogni-n1 1000000 --ogni-dma 0` con N = 1 e 21, cioè senza letture dello stato in mezzo: (8.039.734 −
  8.014.161) / 20 = 1.279 cicli; rifatto dalla `review` del giro 3 con gli stessi totali); nella corsa intera sono
  1.409 per Vcycle perché ci sono dentro le 14 letture complete via OCL (circa 4 milioni di cicli l'una) e le 125
  letture dello stato via XDMA (`--ogni-dma 5000`, circa 210.000 cicli l'una): con tutte e due il conto chiude. Il tempo dell'OCL e di XDMA sulla F2 vera è un altro (3a M6, M7).

## Cosa c'è

| File | Cosa |
| --- | --- |
| `lab/rtl-fpga/fase3/rtl/fnx_cl.sv` | la CL: ponte OCL (registri e accesso indiretto alla porta), ponte PCIS (finestra, corsie, errori, contatore), arbitro; `fnx_macchina` dentro così com'è |
| `lab/rtl-fpga/fase3/f2/` | `prendi_aws_cl.sh` (file di AWS con sha256), `fai_top.py` (top dal template, senza cambiarlo), `fnx_cl_f2.sv`, `lint_f2.sh` |
| `lab/rtl-fpga/fase3/host/` | `fnx_host.c/.h` (caricamento, Vcycle, XSEND, errori), `fnx_cl_mappa.h`, `piattaforma.h` e `piattaforma_vera.c` (copie della 3a, più FPGA) |
| `lab/rtl-fpga/fase3/banco/piattaforma_cl.cpp/.h` | la shell finta: maestri OCL e XDMA/BAR4, tempi a caso con un seme e un tetto, controlli di protocollo e degli 8 µs dall'invio |
| `lab/rtl-fpga/fase3/banco/banco_cl.cpp`, `rtl_cl.py` | il banco con la CL (copia di `banco.cpp`), e il Python che lo costruisce |
| `lab/rtl-fpga/fase3/banco/test_cl.py`, `test_guasti_cl.py`, `misura_4k.py` | prove, guasti, cicli di una chiamata da 4 e 8 KB |
| `lab/rtl-fpga/fase3/programmi/prova_v2.py --rtl --cl` | chip veri passando dalla CL |
| `docs/rtl-fpga/contratti/CL.md` | il contratto v1 |

## Prove (MISURATO, da `lab/rtl-fpga/fase3/banco`)

| Prova | Comando | Esito |
| --- | --- | --- |
| Prove dirette | `python test_cl.py --caso 0` | 18 su 18 passate: mappa (sv, header, `CL.md` riga per riga con il nome), copie uguali a `banco.cpp`, registri OCL, corsie e BAR4 (corsia scartata: ECL; scrittura persa nella shell: ETEMPO; a motore in corsa: EMACCHINA), finestra ed errori (spenti solo i bit scritti a 1; un DMA oltre il registro 2.047 riscrive il registro 0), burst forzati, lunghezze (`awlen` 0 e 63), caricamento su un core sporco, tempi (8 KB sì, 16 KB no), `avvio` via PCIS, `avvio` dall'OCL durante una scrittura PCIS, arbitro, reset nel mezzo, comandi in corsa, XSEND con 4.096 e 1.025 voci, tempi massimi dell'host (`fnxh_vcycle`: ETEMPO, ECL), canali AXI (dato prima dell'indirizzo, AW e AR insieme, seconda transazione in attesa con `bready`/`rready` bassi 300 cicli, `avvio` dall'OCL, a 0x44 e indiretto, nello stesso ciclo di un AW e in ogni stato di una scrittura); BAR4 a motore fermo con gli errori della macchina o della CL accesi da prima (EMACCHINA, ECL); durante una scrittura PCIS non sono rifiutate le scritture indirette nei core, le scritture dirette e indirette negli altri registri della macchina, le letture di `avvio` (dirette e indirette) |
| Prove a caso | `python test_cl.py` (28 programmi) | 28 su 28 uguali al modello per 3 Vcycle ciascuno (traccia a ogni ciclo, stato intero a ogni Vcycle, letto anche via XDMA), su 7 configurazioni (anche 2 FPGA, 4 × 4, memorie da 32.768 e VCPL 4.000); la transazione più lunga 1.314 cicli dal suo invio (limite 2.000), 0 oltre il limite, 0 errori di protocollo; 570 s in tutto con le prove dirette, col codice finale (`/tmp/p9/log7/cl.log`) |
| Guasti | `python test_guasti_cl.py --programmi 4 --parte K/3` (K 0, 1, 2) | **61 guasti, 61 presi** (59 in `fnx_cl.sv` e `fnx_host.c`, ognuno con tutte le 18 prove dirette e 4 programmi a caso; 2 nel top F2, presi dal lint), in 793 + 814 + 757 s, col codice finale dopo il giro 4 (log in `/tmp/p9/log7/`, non nel repo; dopo il giro 1: 51 su 51, `/tmp/p9/log3/`; dopo il giro 2: 53 su 53, `/tmp/p9/log5/`; dopo il giro 3: 56 su 56, `/tmp/p9/log6/`). Al giro 1 erano 41 con 39 presi: "bvalid prima della fine" (la finta lo vedeva solo in parte, corretta: preso dopo) e i due del rilievo M1 della `review` (sotto) |
| Lint del top | `bash ../f2/lint_f2.sh` | passato, 0 avvisi nei nostri file |
| PicoRV32, firmware intero (sha256 FNX-IR 42c73f1085104117; k 8, toro 3 × 3, VCPL 587) | `python programmi/prova_v2.py /tmp/prova_pico/pico.fnx --pico /tmp/prova_pico/fw/firmware.bin --rtl --cl --ogni-n1 50000 --ogni-dma 5000` (da `fase3`) | con il codice del giro 1 (log `/tmp/p9/log2/pico_cl.log`): 621.533 Vcycle tutti uguali al modello ciclo per ciclo e all'interprete per nome; firmware "ok", fine 3331305460, come la fase 1; 875.729.628 cicli RTL (circa 1.409 per Vcycle con VCPL 587: il resto è l'host, via OCL e XDMA, conto in cima); 14 letture complete via OCL, stato intero via XDMA ogni 5.000 Vcycle; 127.160.367 transazioni della finta, la più lunga 1.314 cicli, 0 oltre il limite, 0 errori di protocollo; 303 Vcycle/s. Rifatta con il codice corretto dopo il giro 1 (commit fab4a470, `/tmp/p9/log4/pico_cl.log`): stessi numeri (621.533 Vcycle uguali, firmware "ok", 875.729.628 cicli RTL, 127.160.367 transazioni, la più lunga 1.314 cicli, 0 oltre, 0 errori), 290 Vcycle/s. Dopo fab4a470 nel RTL e nell'host sono cambiati solo commenti (`fnx_host.h`, `fnx_host.c`) |
| Rocket piccolo, 24.000 cicli (4041872d83d8be5f; k 64, 8 × 8, VCPL 1.232) | `python programmi/prova_v2.py /tmp/prova_rocket_p/rocket.fnx --cicli-rif 24000 --rtl --cl --ogni-n1 12000 --ogni-dma 2000` | con il codice del giro 1 (`/tmp/p9/log2/rocket_cl.log`): 24.000 Vcycle uguali al modello e all'interprete; 191.886.448 cicli RTL; 3 letture complete via OCL (l'ultima 238,5 s), stato via XDMA ogni 2.000 Vcycle; 28.160.786 transazioni, la più lunga 1.314 cicli, 0 oltre, 0 errori; 12 Vcycle/s. Rifatta con il codice di fab4a470 (`/tmp/p9/log4/rocket_cl.log`): stessi numeri (24.000 Vcycle uguali, 191.886.448 cicli RTL, 28.160.786 transazioni, la più lunga 1.314, 0 oltre, 0 errori), 11 Vcycle/s, ultima lettura completa 262,9 s |

Errori veri trovati dalle prove e corretti:

- `fnxh_aspetta` leggeva "Vcycle fatti" e poi lo stato: un Vcycle finito fra le due letture sembrava un `avvio`
  rifiutato (lo ha trovato `prova_in_corsa`). Ora legge prima lo stato, poi "Vcycle fatti" (`CL.md` regola 11).
- La shell finta non vedeva un `bvalid` dato nello stesso ciclo in cui prendeva un dato (guasto "bvalid prima della
  fine" non preso al primo giro dei guasti). Ora controlla a ogni ciclo, prima dell'ultimo dato preso, che non ci
  sia `bvalid` (e `rvalid` prima dell'indirizzo preso), per PCIS e OCL, come chiede AXI (IHI0022, A3.3.1).
- La CL faceva partire un `avvio` dall'OCL deciso nello stesso ciclo in cui prendeva l'AW di una scrittura PCIS (B3
  della `review` e B1 del revisore esterno, giro 1): le parole della scrittura si perdevano (il motore non era più
  fermo) e il bit 2 restava spento. Ora conta come scrittura in corso anche `P_LIBERO` con `awvalid` alto
  (`fnx_cl.sv`, `p_scrittura_in_corso`); la prova è `prova_canali` caso 5, il guasto "… con l'AW preso nello stesso
  ciclo".
- `fnxh_scrivi_bar4` tornava OK per una parola arrivata a motore non fermo (0x0C la conta, la macchina la butta; B2
  del revisore esterno): ora guarda anche gli errori della macchina e torna EMACCHINA.

## Scarti dal piano (deciso da Claude, da rivedere)

- Il piano diceva "`rtl.py` sceglie il banco con un parametro": c'è invece un file nuovo, `rtl_cl.py`, con una
  sottoclasse di `rtl.Macchina`; `rtl.py` non cambia (le prove di P3-P7 restano sul loro file).
- `banco_cl` ha un parametro `ogni_dma`: ogni quanti Vcycle lo stato intero si rilegge via XDMA (1 nelle prove a
  caso; più raro nei chip, dove la lettura completa con l'OCL costa circa 4 milioni di cicli per PicoRV32).
- I chip veri passano da `prova_v2.py --rtl --cl`, non da `test_cl.py` (il piano li metteva lì): è lo stesso
  programma dei chip di P3-P7, con lo stesso confronto con l'interprete.
- Nella shell finta un limite di cicli per la prova (`finta_limite`): la prova di R8 (attesa del contatore senza fine)
  diventa un errore invece di un'attesa per sempre quando l'host è guasto; e una scrittura BAR4 persa nella shell
  (`finta_perdi_bar4`), per provare il tempo massimo da solo (M2 della `review`, giro 1).
- Nella shell finta un secondo maestro per i canali AXI (`finta_canali`, `prova_canali`): la finta normale manda una
  transazione alla volta e non poteva prendere 4 guasti veri dei `ready` (M1 dei due revisori, giro 1).
- Il guasto "arbitro: risposta al PCIS anche se non servito" (sul filo `r_pcis`) è tolto con il filo: `r_pcis` era
  uguale a `p_atteso` (alto solo dopo un `p_grant`), quindi il guasto non cambiava niente (M1 della `review`,
  giro 1); tolto anche `r_ocl`, mai letto.
- `lint_f2.sh` rifà il top in una cartella temporanea e lo confronta con quello del repo, senza riscriverlo (B7).

## Stima e tempo vero

Il piano dava 3,75 g da senior (STIMATO). Piano scritto e rivisto fra le 07:00 e le 07:49 UTC, codice al commit
c136d220 delle 08:01, prove e guasti al commit 9134ab45 delle 08:26 (MISURATO dagli orari di git). È molto meno della
stima: per la regola del progetto il codice si rivede da capo con la `review` completa e il revisore esterno
(sezione Revisione), e quello che manca si aggiunge e si riprova.

## Revisione

Skill: gstack `review` v1.0.0, modalità "full review" con `--all-specialists` (gli specialisti fatti uno per uno
dallo stesso revisore: nella sua sessione non c'era lo strumento per lanciarli a parte; Codex non è installato);
revisore esterno: un'altra istanza di Claude con solo i file e la domanda.

| Giro | gstack `review` (C/A/M/B) | Revisore esterno (C/A/M/B) | Esito |
| --- | --- | --- | --- |
| 1 | 0/0/3/7 (`gstack/20-review-P9-codice-giro1.md`) | 0/0/1/3 (`gstack/revisore-esterno-P9-codice-giro1.md`) | **PULITO tutti e due**; medi e bassi corretti (sotto), la correzione va al giro 2 |
| 2 | 0/0/0/3 (`gstack/21-review-P9-codice-giro2.md`) | 0/0/0/2 (`gstack/revisore-esterno-P9-codice-giro2.md`) | **PULITO tutti e due**: i rilievi del giro 1 chiusi tutti; 5 bassi corretti (sotto), la correzione va al giro 3 |
| 3 | 0/0/0/1 (`gstack/22-review-P9-codice-giro3.md`) | 0/0/0/2 (`gstack/revisore-esterno-P9-codice-giro3.md`) | **PULITO tutti e due**: i rilievi del giro 2 chiusi; 3 bassi corretti (sotto), la correzione va al giro 4 |
| 4 | 0/0/0/3 (`gstack/23-review-P9-codice-giro4.md`) | 0/0/0/2 (`gstack/revisore-esterno-P9-codice-giro4.md`) | **PULITO tutti e due**: i rilievi del giro 3 chiusi, uno in parte (sotto); bassi corretti, la correzione va al giro 5 |
| 5 | 0/0/0/0 (`gstack/24-review-P9-codice-giro5.md`) | 0/0/0/0 (`gstack/revisore-esterno-P9-codice-giro5.md`) | **PULITO tutti e due, zero rilievi**: i rilievi del giro 4 chiusi tutti; fine della revisione |

Rilievi del giro 1 e cosa è cambiato (tutti confermati con le loro prove; nessuno ribaltato):

| Rilievo | Correzione |
| --- | --- |
| gstack M1: due guasti non presi | uno era equivalente (tolto con il filo `r_pcis`); per l'altro (errori della CL dopo il Vcycle) la prova nuova `prova_tempi_host` |
| gstack M2: il tempo massimo di `fnxh_scrivi_bar4` non provato | scrittura BAR4 persa nella finta: la prova vuole ETEMPO in 200 µs (e ECL, non "ECL o ETEMPO", per la corsia scartata); guasto "BAR4 senza tempo massimo" |
| gstack M3: `CL.md` diceva "ogni riga e regola ha una prova e un guasto" | `CL.md` ha ora la tabella riga per riga (prova, guasto); le regole 7 e 8 dicono che non hanno un guasto, e perché |
| esterno M1 = gstack B2: la finta manda una transazione alla volta; 4 guasti dei `ready` non presi | `prova_canali` con un maestro nuovo; i 4 guasti nei guasti, presi |
| gstack B1: `avvio` rifiutato provato solo nelle corsie | `prova_canali` caso 6 (in attesa del dato, nelle corsie, in attesa di `bready`); guasto "bloccato solo durante le corsie" |
| gstack B3 = esterno B1: `avvio` e AW nello stesso ciclo | CL corretta (sopra); `prova_canali` caso 5 |
| gstack B4: tempo massimo di `fnxh_aspetta` non provato | `prova_tempi_host`; guasto "fnxh_aspetta senza tempo massimo" |
| gstack B5: `prova_mappa` non legava l'offset al nome | ora vuole una riga sola per offset, con il nome del registro |
| gstack B6 = esterno B3: in lettura 10 cicli per battuta, non 8 | misurato (`misura_4k.py`): 8,2 e 10,1 cicli per battuta; `CL.md` §3, §6 e regola 6 corretti; XSEND circa 2,1 ms per Vcycle |
| gstack B7: `lint_f2.sh` riscriveva il top del repo | rifà il top in una cartella temporanea |
| esterno B2: 0x0C conta le parole buttate a motore non fermo | `fnxh_scrivi_bar4` torna EMACCHINA; `CL.md` regola 9; guasto "BAR4 senza gli errori della macchina" |
| gstack, consiglio senza voto: togliere `r_ocl` e `r_pcis` | fatto |

Rilievi del giro 2 (tutti BASSO, confermati) e cosa è cambiato:

| Rilievo | Correzione |
| --- | --- |
| gstack B1: la prova di BAR4 a motore in corsa non distingueva gli errori della macchina dallo stato | `prova_corsie`: BAR4 a motore fermo con gli errori ancora accesi vuole EMACCHINA, con gli errori spenti OK; guasto "BAR4 guarda lo stato al posto degli errori della macchina" |
| gstack B2: "AW nello stesso ciclo" provato solo con l'`avvio` a 0x44 | `prova_canali` casi 7 e 8 (l'`avvio` indiretto, 0x1C); guasto "avvio indiretto non bloccato con l'AW preso nello stesso ciclo" |
| gstack B3 = esterno B2: "20 guasti" del ponte in `CL.md` | sono 18 (9 + 4 + 1 + 4): corretto |
| esterno B1: "circa 1.280 cicli per Vcycle" non nel log | scritto da dove viene (due corse corte, conto) e perché la corsa intera dà 1.409 |
| gstack, consigli senza voto: commenti di `piattaforma_cl.h` e `fnx_host.h` | aggiornati |

Rilievi del giro 3 (tutti BASSO, confermati) e cosa è cambiato:

| Rilievo | Correzione |
| --- | --- |
| esterno B1: "guarda 0x08" dopo l'attesa del contatore non provato | `prova_corsie`: errore della CL acceso da prima, 8 parole buone, ECL; guasto "BAR4 senza gli errori della CL dopo l'attesa" |
| esterno B2: nessuna prova che il rifiuto valga solo per `avvio` | `prova_avvio_ocl_durante_pcis`: durante una scrittura PCIS, scrittura indiretta nel registro 1.793 di un core (bit bassi a 1) e lettura indiretta di `avvio`, tutte e due vanno; guasti "bit 31 non guardato" e "rifiutata anche la lettura" |
| gstack B1: le corse corte senza le opzioni, spiegazione del 1.409 a metà | comando scritto (`--ogni-dma 0`) e le 125 letture via XDMA nel conto |
| note senza voto dei due revisori: commento di `fnx_host.c` sugli errori accesi da prima, riga "Prove dirette" | il commento dice che li spegne il chiamante; la riga nomina i casi nuovi |

Rilievi del giro 4 (tutti BASSO, confermati) e cosa è cambiato:

| Rilievo | Correzione |
| --- | --- |
| gstack B1 = esterno B1: "solo `avvio` è rifiutato" non provato per gli altri registri della macchina (bit bassi di `e_avvio`, scrittura diretta e indiretta, lettura diretta di 0x44) | `prova_avvio_ocl_durante_pcis`: durante una scrittura PCIS VCPL scritto diretto (77) e indiretto (66) e riletto, `avvio` letto diretto (0), errori scritti; guasti "bit bassi non guardati", "guardato solo il bit 0", "avvio diretto: rifiutati tutti i registri della macchina", "avvio indiretto: rifiutati tutti i registri della macchina", "lettura diretta di avvio rifiutata durante il PCIS", tutti presi |
| gstack B2: "con altre 5 prove sulla macchina" copiato dal giro 2 | tolto |
| gstack B3 = esterno B2: "solo un commento (`fnx_host.h`)"; "il resto è l'host via OCL" | "solo commenti (`fnx_host.h`, `fnx_host.c`)"; "via OCL e XDMA, conto in cima" |
| note senza voto: commento "8 battute", docstring della prova | corretti |

Giro 5: nessun rilievo. Due note senza voto, lasciate così con il motivo:

- gstack N1: un guasto di `e_avvio` che guarda solo i bit [2:0] rifiuterebbe anche il registro 9 della macchina e
  nessuna prova lo prende. Non cambia niente: in `fnx_macchina.sv` una scrittura fa qualcosa solo nei registri 0, 1 e
  3 (r. 58, 85-86), e l'host non scrive mai i registri 8-15.
- esterno N1: un guasto che azzera 0x20/0x24 a ogni comando di scrittura indiretta non è preso. Il codice è giusto e
  l'host legge 0x20/0x24 solo dopo un comando di lettura; `CL.md` dice solo "dato letto".
