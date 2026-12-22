# Revisore esterno, P9 codice (CL per la shell F2), giro 2 — 22/12/2026

Revisore: un'altra istanza di Claude, con solo i file e la domanda (seconda opinione indipendente). Ramo
`claude/agenti`, HEAD `4d1a4c41` (le correzioni del giro 1 sono in `fab4a470`). Nessun file del repo cambiato tranne
questo; lavoro e prove in `/tmp/esterno-p9-giro2/` (`FNXR_CARTELLA` e `TMPDIR` lì).

## Cosa ha verificato / cosa NON ha verificato

Verificato (comandi eseguiti, risultati sotto):

- `python test_cl.py --caso 0`: **18 prove dirette su 18 passate** in 36 s (`/tmp/esterno-p9-giro2/caso0.log`).
- `misura_4k.py`: scrittura 4 KB 527 cicli (8,23 per battuta, 2,11 µs), lettura 4 KB 648 (10,12, 2,59 µs),
  scrittura 8 KB 1.049, lettura 8 KB 1.301. Sono i numeri di `CL.md` §3.
- Lint del top rifatto a mano con gli stessi comandi di `lint_f2.sh`: gli sha256 dei 4 file di AWS sono quelli di
  `prendi_aws_cl.sh`, `fai_top.py` rifà un file uguale a `f2/fnx_cl_f2.sv` (`cmp`), `verilator --lint-only` rc 0 con
  **0 avvisi**. In più `verilator --lint-only -Wall` su `fnx_cl.sv` (top `fnx_cl`): 0 avvisi fuori dal banco N4.
- 13 dei 51 guasti rifatti da me (`test_guasti_cl.py --solo … --programmi 1`): i 4 di `avvio`, i 4 dei `ready` più
  "top: rready dell'OCL scollegato", i 2 di BAR4, i 2 di `fnxh_aspetta`, "errori della CL non guardati dopo il
  Vcycle". **13 presi su 13** (log `g_avvio.log`, `g_ready.log`, `g_bar4.log`, `g_asp.log` in
  `/tmp/esterno-p9-giro2/`). Gli altri 38 li ho letti nei log dell'autore (`/tmp/p9/log3/`: 19 + 16 + 16 = 51 presi;
  orari dei log dopo l'ultimo cambio dei sorgenti, 09:10, e prima del commit, 09:29).
- `fnx_cl.sv` letto riga per riga contro AXI e la spec AWS (`AWS_Shell_Interface_Specification.md` r. 177, 210,
  214-243, 318; `AWS_Shell_ERRATA.md` r. 16; `How_To_Detect_Shell_Timeout.md` r. 3); `fnx_host.c`, `piattaforma_cl.cpp`,
  `banco_cl.cpp` (diff con `banco.cpp`), `test_cl.py`, `test_guasti_cl.py`, `fai_top.py` letti.
- `host/piattaforma_vera.c` compila con `gcc -std=c11 -Wall -Wextra` e gli header dell'SDK di AWS
  (`sdk/userspace/include`), senza avvisi.
- I numeri di `CL.md` e di `P9-shell-F2-risultati.md` rifatti a mano (sotto) e confrontati con i log dell'autore
  (`/tmp/p9/log2/`, `/tmp/p9/log3/`).

NON verificato:

- Le prove a caso intere (28 programmi) e i 38 guasti che non ho rifatto: solo letti nei log.
- PicoRV32 e Rocket con il codice corretto: girano ora (`/tmp/p9/log4/`), non finiti; il documento dice "IN CORSA".
- Tutto quello che `CL.md` già dichiara non verificato (shell vera, tempi veri, sintesi).
- Il comportamento delle uscite della CL nei 2-3 cicli in cui `rst_main_n` è basso ma il reset della CL (2 flop) non
  è ancora arrivato: non ho cercato una regola AWS che lo vieti, quindi non è un rilievo.
- Nota sul metodo: il guasto "top: rready dell'OCL scollegato" (dentro `--solo ready`) lancia `lint_f2.sh`, che chiama
  `prendi_aws_cl.sh` (un `git fetch`/`checkout` dello stesso commit in `/home/claude/ext/aws-fpga-f3`); non ha
  cambiato file (gli sha256 sono uguali).

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSI provati (C/A/M/B = 0/0/0/2). Tutti e due i bassi sono numeri dei
documenti; nel codice e nelle prove non ho trovato errori provati.

## Rilievi (con la prova)

### B1 (BASSO) — `P9-shell-F2-risultati.md` r. 21: "circa 1.280 cicli … (MISURATO, prova sotto)", ma la prova sotto dice 1.409

**Cosa.** La sezione in cima dice: "In Verilator un Vcycle di PicoRV32 costa circa 1.280 cicli della CL contro 587
di VCPL (MISURATO, prova sotto)". La riga di PicoRV32 della tabella (r. 45) e il log dicono 875.729.628 cicli RTL per
621.533 Vcycle.

**Prova.** `python3 -c "print(875729628/621533)"` → `1408.98`. Il log `/tmp/p9/log2/pico_cl.log` dice
"621533 Vcycle, 875729628 cicli RTL". `grep -rn "1280\|1\.280" /tmp/p9/log*` non trova niente; l'unico altro 1.280 nel
repo è in `revisore-esterno-P9-codice-giro1.md` r. 135, dove è il tempo di una chiamata da 8 KB in lettura
(128 × 10), non il costo di un Vcycle.

**Perché BASSO.** È un numero detto "NON verificato" per la velocità vera; non cambia nessuna regola.

**Come si sistema.** Scrivere 1.409 (o dire come si arriva a 1.280, per esempio togliendo le letture complete).

### B2 (BASSO) — `CL.md`, tabella in cima, riga "§3 finestra, corsie, …": "20 guasti del ponte PCIS e dell'arbitro"; sono 18 (o 21)

**Cosa.** La riga elenca fra parentesi "corsie, righe, `bvalid`, `bid`, `rid`, `rlast`, `awready`/`arready`/`wready`
fuori tempo, ponte lento" e dice 20.

**Prova.** Guasti per sezione di `GUASTI` in `test_guasti_cl.py` (awk sui commenti `# …`): ponte PCIS scritture 9,
letture 4, arbitro 1, canali AXI 4 = **18**; con i 3 di finestra e burst ("finestra di 512 GiB", "AxSIZE non
guardato", "burst non guardato in lettura", che sono già nella riga 0x08) = **21**. Nessuna divisione dà 20. Il
totale (49 + 2 = 51) è giusto.

**Perché BASSO.** È un conteggio in un documento; i guasti ci sono e sono presi.

**Come si sistema.** Scrivere 18 (o elencare i nomi).

## I rilievi del giro 1: chiusi? Sì, tutti

| Rilievo del giro 1 | Stato | Prova |
| --- | --- | --- |
| esterno M1 = gstack B2: 4 guasti dei `ready` non presi | chiuso | `prova_canali` (maestro con i canali indipendenti in `piattaforma_cl.cpp` r. 356-461); i 4 guasti rifatti: presi ("transazione id 2 … mai finita" e simili, `g_ready.log`) |
| esterno B1 = gstack B3: `avvio` e AW nello stesso ciclo | chiuso | `fnx_cl.sv` r. 245 conta `ps == P_LIBERO && pcis_awvalid`; usato allo stesso modo in `err_set[2]` (r. 293) e nel prossimo stato (r. 316, 324). `prova_canali` caso 5 vede tutti e due gli esiti ("rifiutato" per AW ≤ decisione, "partito" dopo); guasto "… con l'AW preso nello stesso ciclo" preso (`AssertionError: (1, 1, 0, 0, 1)`) |
| esterno B2: 0x0C conta le parole buttate | chiuso | `fnx_host.c` r. 112-113 legge gli errori della macchina e torna EMACCHINA; `prova_corsie` lo vuole; guasto "BAR4 senza gli errori della macchina" preso |
| esterno B3 = gstack B6: 10 cicli per battuta in lettura | chiuso | misurato da me: 10,12 (sopra); `CL.md` §3, §6, regola 6 e il conto XSEND (0,97 + 26,1 + 5,2 µs × 64 = 2,07 ms ≈ 2,1) tornano |
| gstack M1: due guasti non presi | chiuso | `r_pcis` era davvero uguale a `p_atteso` dove serviva (p_atteso si accende solo con `p_grant` e si spegne al reset, quindi `p_atteso ⇒ r_pcis`): toglierlo non cambia niente; "errori della CL non guardati dopo il Vcycle" ora preso (`prova_tempi_host`, rifatto) |
| gstack M2: tempo massimo di `fnxh_scrivi_bar4` | chiuso | `prova_corsie` con `finta_perdi_bar4`: ETEMPO in 50.000-60.000 cicli; guasto preso (rifatto: torna 1 invece di 2) |
| gstack M3: "ogni riga ha prova e guasto" | chiuso | tabella riga per riga in `CL.md`; le righe senza guasto lo dicono (regole 7, 8). Resta solo il conteggio di B2 sopra |
| gstack B1: `avvio` rifiutato solo nelle corsie | chiuso | `prova_canali` caso 6 (d = 0, 5, 60: P_WDATO, P_WCORSIE, P_BRESP); guasto "bloccato solo durante le corsie" preso |
| gstack B4: tempo massimo di `fnxh_aspetta` | chiuso | `prova_tempi_host`; guasto preso (rifatto) |
| gstack B5: `prova_mappa` non legava offset e nome | chiuso | una riga sola per offset con il nome (`test_cl.py` r. 174-184); le righe indentate della tabella in cima non contano perché `re.match` parte dall'inizio riga |
| gstack B7: `lint_f2.sh` riscriveva il top | chiuso | rifà il top in `mktemp -d` e fa `cmp` (r. 10-13) |

Le correzioni non hanno portato errori che ho trovato: `p_scrittura_in_corso` dipende da `pcis_awvalid` (ingresso)
senza giri combinatori (lint `-Wall` pulito); le 18 prove dirette e i 13 guasti rifatti passano / sono presi.

## Punti controllati e giusti (con la prova)

- **AXI, handshake.** Nessun `valid` della CL scende prima del suo `ready`: `pcis_bvalid` = `P_BRESP` fino a
  `bready` (r. 166, 217), `pcis_rvalid` = `P_RVALID` fino a `rready` (r. 169, 232), lo stesso per l'OCL (r. 266-268,
  354-357). Dati e ID fermi mentre aspettano: `p_rbuf` cambia solo se `p_atteso`, che in `P_RVALID` è sempre 0
  (si accende solo in `P_RCORSIE` e si consuma nel ciclo con `p_fatte`); `p_id`, `p_battuta`, `o_rdata` cambiano solo
  in `P_LIBERO`/`O_LIBERO`/`O_RISPOSTA`. `bvalid` solo dopo l'ultima battuta; `rvalid` solo dopo AR preso. Nessun
  `ready` aspetta un `valid` dello stesso canale; `arready` dipende da `awvalid` (permesso, e se arrivano insieme si
  prende solo l'AW: il guasto contrario si blocca, preso).
- **Spec AWS.** Solo INCR e `AxSIZE` = 6 (spec r. 177; ERRATA r. 16) servono, il resto dà bit 3; ID rimandato
  (r. 167, 170); risposte sempre OKAY (r. 318: la shell non porta gli errori). Tempi: la CL fa una transazione alla
  volta; con al più 32 in volo (r. 237) e chiamate da 8 KB il caso peggiore misurato è 1.314 cicli dall'invio < 2.000.
  Il conto regge anche con transazioni più piccole di 4 KB: i byte di una chiamata sono al più 8 KB, quindi il
  tempo dall'invio è al più quello di tutta la chiamata (≈ 1.301 cicli in lettura) più il sovrappiù per transazione.
- **Top F2.** Le righe 99-149 del template (PCIS e OCL spenti) sono le sole sostituite; `cl_sh_dma_wr_full`/`rd_full`
  restano a 0 come nel template; reset con 2 flop (spec r. 210: `rst_main_n` sincrono).
- **Numeri di `CL.md`.** 527/64 = 8,23; 648/64 = 10,12; 527 × 4 ns = 2,11 µs; 648 × 4 = 2,59; 1.314 × 4 = 5,26 µs;
  4.096 B / 2,108 µs = 1,94 GB/s; 4.096 / 2,592 = 1,58 GB/s; 1.048.576 B / 140,7 µs = 7,45 GB/s. Citazioni della spec
  (r. 210, 237, 318) controllate sul file.
- **Numeri di `P9-shell-F2-risultati.md`.** 18 prove dirette (rifatte); 51 guasti = 49 + 2 (contati nel file) =
  19 + 16 + 16 nei log, 685 + 721 + 700 s; giro 1: 15 + 13 + 13 = 41 con 39 presi (`/tmp/p9/log2/guasti_*.log`);
  PicoRV32 621.533 Vcycle, 127.160.367 transazioni, 1.314 cicli, 0 errori; Rocket 24.000 Vcycle, 191.886.448 cicli,
  28.160.786 transazioni (tutti uguali nei log); orari git 08:01:12 e 08:26:10 giusti.

## Aperti (non provati né in un senso né nell'altro)

- I due `NON verificato` più pesanti restano quelli che `CL.md` dice già: ordine fra scrittura e lettura sull'OCL
  della shell vera (se una lettura passa la scrittura di `avvio`, `fnxh_aspetta` torna EAVVIO, cioè un errore visto,
  non un errore muto) e come la CPU spezza le scritture BAR4 con write combining (pezzi da 4 byte danno ECL, visto).
- `fnxh_scrivi_bar4` e `fnxh_aspetta` tornano EMACCHINA anche per errori della macchina accesi da prima: nessuna
  funzione dell'host li spegne, lo deve fare chi chiama. `CL.md` §1 dice che i bit restano finché si scrivono a 1, e il
  commento in `fnx_host.c` r. 110-111 lo dice; non è un errore, è una cosa da sapere per chi usa l'host.
