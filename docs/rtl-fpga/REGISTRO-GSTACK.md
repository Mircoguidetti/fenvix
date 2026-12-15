# Registro delle decisioni passate da gstack (fasi 0, 1, 2 del simulatore FPGA)

Regola di Mirko (15/12/2026): ogni decisione ingegneristica passa da una skill di gstack prima di essere applicata.
Qui c'è ogni passaggio: skill, ora (UTC, da `gstack-skill-start`), bersaglio, esito, durata.
gstack: versione 1.111.7.0, commit `c2a5f2a` di github.com/garrytan/gstack, installato in `~/.claude/skills/gstack`,
non modificato. Revisore esterno: un'altra istanza di Claude con solo i file e la domanda (Codex non è installato).
Durate: MISURATE dagli orari di avvio delle skill e dalla durata riportata dal revisore. Nota (revisore del
15/12, 13:00): gli orari delle righe 16 e 17 sono stati scritti a mano e non coincidono con i commit (Q2c 12:26,
Q2d 12:30, MISURATO da git); dalle righe 18 in poi l'orario è quello di `gstack-skill-start` o di `date -u`.

| # | Ora | Skill | Bersaglio | Decisioni | Esito | Durata |
|---|---|---|---|---|---|---|
| 1 | 10:21 | plan-eng-review | `fase1/PROGETTO-fase1.md` (S1-S9) | D1 struttura; F1-F10 | 2 CRITICAL, 7 INFORMATIONAL, tutti accettati | 8 min + revisore 4,0 min |
| 2 | 10:29 | plan-eng-review | correzioni G1-G5 (giro 1) | G1-G5 | revisore giro 1: NON PULITO (1 ALTO, 3 MEDIO, 1 BASSO) | 6 min + revisore 4,4 min |
| 3 | 10:35 | plan-eng-review | correzioni H1-H6 (giro 2) | H1-H6 | revisore giro 2: NON PULITO (1 ALTO, 3 MEDIO) | 4 min + revisore 3,4 min |
| 4 | 10:38 | plan-eng-review | correzioni I1-I2 (giro 3) | I1-I2 | revisore giro 3: NON PULITO (1 ALTO, 1 MEDIO) | 5 min + revisore 4,0 min |
| 5 | 10:43 | plan-eng-review | correzioni J1-J3 (giro 4) | J1-J3 | revisore giro 4: NON PULITO (1 ALTO, 2 MEDIO) | 5 min + revisore 4,0 min |
| 6 | 10:50 | plan-eng-review | correzioni K1-K4 (giro 5) | K1-K4 | revisore giro 5: **PULITO** (4 MEDIO, corretti) | 4 min + revisore 6,2 min |
| 7 | 10:55 | plan-eng-review | correzione L1 + allineamento a PIANO-v4 (installa.sh, contratti/) | L1 | revisore giro 6: NON PULITO (1 ALTO su K1) | 3 min + revisore 3,6 min |
| 8 | 10:57 | plan-eng-review | correzione M1 (giro 7) | M1 | revisore giro 7: NON PULITO (1 ALTO) | 3 min + revisore 2,2 min |
| 9 | 11:00 | plan-eng-review | correzioni N1-N2 (giro 8) | N1, N2 | revisore giro 8: NON PULITO (1 ALTO) | 3 min + revisore 2,2 min |
| 10 | 11:06 | (nessuna decisione nuova) | rilettura giro 9 | - | revisore giro 9: **PULITO** (3 BASSO: testo, corretti; la correzione si rilegge con la revisione del convertitore) | revisore 5,4 min |

| 11 | 11:10 | plan-eng-review | S6: come si guida il confronto | O1 (un solo banco Python per i due simulatori) | accettato; verifica esterna con la revisione del codice del banco | 3 min |
| 12 | 11:15 | plan-eng-review | valori X nel confronto (dopo la prima prova su PicoRV32) | P1 (due Verilator con x-assign 0 e 1; confronto stretto solo sui bit che non dipendono da X) | accettato; revisore con il codice del banco | 4 min |
| 13 | 11:31 | plan-eng-review | decisioni nate dai test: R1 parità, R2 divisione con segno, Q1 reti llhd, Q2 porte con valore, Q3 preset firtool (`gstack/12-...`) | R1, R2 (**scritte nel codice prima della revisione, subito dopo il test fallito: ordine sbagliato, dichiarato nel rapporto 12**), Q1, Q2, Q3; poi Q1b, Q2b | revisore giro 1: NON PULITO (1 ALTO Q2 non-ANSI, 1 MEDIO Q1 catene) → Q1b, Q2b; riletto nel giro del codice (riga 14) | 4 min + revisore 1,6 min |
| 14 | 11:37 | review (completa, --all-specialists) | codice fase 1, contratto FNX-IR (`gstack/13-review-codice.md`) | 10 specialisti + audit casi limite: 29 rilievi (5 CRITICAL), tutti corretti | revisore esterno giri 1, 2, 3: PULITO ogni volta (medi e bassi: 2+1, 2+1, 2+2), tutti corretti; giro 4 in corso | 75 min (specialisti 0,1-11 min ciascuno) + revisore 10 min |
| 15 | 12:00 | plan-ceo-review (HOLD SCOPE) | fase 0: 4 correzioni del piano v4 e guida per l'account (`gstack/14-...`) | quota Standard 64 vCPU; crediti sicuri solo 100 $; account creato da Mirco; F2 192 vCPU il giorno 1 | revisore esterno giro 1: PULITO (0 rilievi provati) | 5 min + revisore 1,2 min |
| 16 | 12:40 | plan-eng-review | Q2 rifatto: controllo delle porte sul testo dopo il preprocessore di Verilator (Q2c), dopo 3 giri in cui il controllo sul testo si aggirava | Q2c (**provata nel codice prima del rapporto: ordine sbagliato, dichiarato**) | revisore giro 4: NON PULITO (2 ALTO: interface e array unpacked perdono il valore iniziale; 2 MEDIO) | 5 min + revisore 2,3 min |
| 17 | 12:44 | plan-eng-review | Q2d: valori iniziali letti dall'albero di Verilator (`--json-only`), lista di forme permesse; sostituisce Q2c | Q2d (**provata nel codice prima del rapporto, dichiarato**) | revisore giro 5: NON PULITO (1 ALTO: variabili statiche locali in `always` e funzioni perdono lo stato) | 6 min + revisore 2 min |
| 18 | 12:35 | plan-eng-review | Q2e: variabili statiche locali di blocchi e funzioni (valore iniziale vietato; accettate solo se scritte tutte all'inizio del blocco) | Q2e (rapporto scritto **prima** del codice) | revisore giro 6: NON PULITO (1 CRITICO: cicli `for` nei processi con clock tradotti male da CIRCT; 1 ALTO: falso errore sulle funzioni Verilog-2001 con `begin`) | 4 min + revisore 5,1 min |
| 19 | 12:44 | plan-eng-review | Q4: cicli nei processi fermati leggendo il testo che entra in `llhd-deseq`; Q2e-bis: `begin ... end` delle funzioni; locali statiche con nome gerarchico | Q4, Q2e-bis (rapporto scritto **prima** del codice; il caso del nome gerarchico trovato da me con i casi del revisore, aggiunto subito) | revisore giro 7: **PULITO** (0 CRITICO, 0 ALTO; 2 BASSO: `}` nelle stringhe nasconde un ciclo a Q4; frase sugli `initial` nel contratto) | 9 min + revisore 5,5 min |
| 20 | 12:52 | review (correzioni) | 2 BASSO del giro 7: stringhe tolte prima di contare le parentesi in `processi_con_ciclo`; frase del contratto sugli `initial` corretta; caso di test con `}` nel nome | nessuna decisione nuova (correzione di un rilievo) | revisore giro 8: **PULITO** (0 rilievi) | 6 min + revisore 1,3 min |
| 21 | 12:55 | plan-ceo-review (HOLD SCOPE) | `STIMA-fasi-0-1.md`: stima contro tempo vero, regola "molto prima" scattata | nessuna parte da buttare: revisione da capo già fatta (rapporto 13 + 8 giri); resto della fase 1 stimato ancora in giorni | revisore: NON PULITO (1 ALTO: "3 h di lavoro" contraddetto dagli orari; 2 MEDIO: 10:16 non MISURATO, regola non applicata come scritto e correzioni Q2c-Q4 senza `review`; 1 BASSO: orari del registro) | 5 min + revisore 0,8 min |
| 22 | 13:00 | review (full, --all-specialists) | correzioni Q2c-Q4 (`967cd71..72360d8`), rapporto `gstack/15-...` | 10 specialisti + audit: 3 CRITICAL (macro di Verilator, include in due cartelle, ricorsione), 10 INFO | corretti con Q2f | 6 min specialisti |
| 23 | 13:04 | plan-eng-review | Q2f: un solo testo (`circt-verilog -E`) per il controllo; visita senza ricorsione; Q4 anche su circt-opt | Q2f (rapporto **prima** del codice) | revisore giro 9: **PULITO** (1 MEDIO: `begin_keywords`, corretto con Q2f-bis) | 10 min + revisore 4,8 min |
| 24 | 13:17 | review (correzioni) | Q2f-bis (`--default-language`), ricerca dei cicli senza ricorsione; nota sulla stima corretta | nessuna decisione nuova | revisore giro 10: **PULITO** (2 MEDIO, 1 BASSO su `begin_keywords`; corretti in Q2f-bis: solo file interi); revisore giro 11 sulla correzione: **PULITO** (2 MEDIO, 2 BASSO: frase sugli include, stringhe con `/*`, conteggi della stima, rapporto 16 citato prima di esistere) | 8 min + revisori 1,0 e 2,4 min |
| 25 | 13:20 | review (full, --all-specialists) | tratto `ff5aca0..967cd71` rimasto senza `review` (rapporto `gstack/16-...`) | 10 specialisti + audit: 3 CRITICAL (nomi con lettere accentate scambiati in silenzio, lettore non stretto, O(R²) sui nomi), 9 INFO | tutti corretti tranne 1 INFO, con il motivo | specialisti 12 min |
| 26 | 13:35 | review (correzioni) | correzioni del rapporto 16 e dei rilievi del giro 11 | nessuna decisione nuova | revisore giro 12: **PULITO** (2 BASSO: cifre non ASCII nel lettore, regole nuove non nel contratto); cross-cutting: 1 INFO (memorie in blocchi generate con errore fuorviante) | 15 min + revisore 4,8 min |
| 27 | 13:50 | review (correzioni) | 2 BASSO del giro 12 e 1 INFO del cross-cutting: cifre solo ASCII, regole del lettore nel contratto, memorie in blocchi generate fermate con un messaggio chiaro | nessuna decisione nuova | revisore giro 13: **PULITO** (2 BASSO: memoria in un'istanza dentro un generate fermata solo al banco; messaggio impreciso per i nomi con escape) | 10 min + revisore 6,3 min |
| 28 | 13:58 | review (correzioni) | 2 BASSO del giro 13: ogni punto nel nome della memoria ferma la conversione, messaggio preciso, contratto | nessuna decisione nuova | revisore giro 14: **PULITO** (0 rilievi) | 6 min + revisore 6,6 min |
| 29 | 14:03 | plan-eng-review | S8: come generare Rocket (`gstack/17-...`) | rocket-chip da solo (mill 0.11.1, Chisel 6.7.0), TinyConfig piccolo, DefaultConfig grande; piani B per FIRRTL, reset asincrono, più clock, moduli esterni | revisore giro 1: NON PULITO (2 ALTO: moduli esterni dentro il chip, più clock senza il banco; 1 BASSO) | 8 min + revisore 1,1 min |
| 30 | 14:15 | plan-eng-review | S8b: configurazione e modulo principale nostri (`rocket/FnxRocket.scala`) compilati contro rocket-chip | S8b | revisore giro 2: NON PULITO (1 ALTO: `AsyncResetReg` resta sempre nelle interruzioni) | 10 min + revisore 1,9 min |
| 31 | 14:10 | plan-eng-review | S8c: reset asincrono tradotto con `mux` sulla lettura e sul `next`, solo se il reset dipende solo da ingressi | S8c (rapporto **prima** del codice) | revisore giro 3: NON PULITO (1 ALTO: `v` non costante; 1 MEDIO: reset attivo basso al ciclo 0) | 8 min |
| 32 | 14:25 | plan-eng-review | S8c-bis (reset asincrono solo da porta, attivo alto, valore costante) e S8d (opzione esplicita per le annotazioni sconosciute di Chisel) | S8c-bis, S8d | revisore giro 4: PULITO (0 rilievi; ha provato lo schema contro le due Verilator con il banco, 200 sequenze casuali, reset alto al ciclo 0: 0 errori; S8d uguale byte per byte al file senza le 3 classi) | 12 min |
| 33 | 14:35 | plan-eng-review | S8e: tabelle costanti (`hw.aggregate_constant`) trovate in Rocket piccolo, tradotte come `hw.array_create` | S8e | revisore giro 5: PULITO (1 BASSO: campi true/false e senza `: iW`, aggiunti al piano e ai test) | 6 min + revisore 1 min |
| 34 | 14:45 | plan-eng-review | S8f: porte di lettura che non servono a niente (2 in Rocket piccolo) scartate e contate | S8f | revisore giro 6: PULITO (1 MEDIO: test da rifare con due istanze, fatto) | 5 min + revisore 2 min |
| 35 | 14:55 | plan-eng-review | S8g: nomi cambiati da firtool (parole riservate) letti da `hw.verilogName` per il confronto | S8g | revisore giro 7: PULITO (1 MEDIO: nomi doppi nello stesso modulo; 1 BASSO: istanza `c_ext` dell'utente; corretti con test) | 8 min + revisore 2,5 min |
| 36 | 15:40 | review (full, --all-specialists) | codice S8c-bis..S8g e `prova_rocket.py` (`83a5672..`) | correzioni dei rilievi (rapporto 18) | 11 specialisti: 0 critici, 8 INFO corretti; revisore giro 8: PULITO (0 rilievi); Rocket piccolo uguale a Verilator | 50 min + revisore 9 min |
| 37 | 15:50 | plan-eng-review | S8h: ROM di avvio nostra con un programma di prova in Rocket piccolo (`WithBootROMFile`, `hang = 0x10000`) | S8h | revisore giro 9: PULITO (2 BASSO: MMIO di 4 KB, piano B inutile; corretti) | 10 min + revisore 1,5 min |
| 38 | 16:20 | plan-eng-review | divisore v0 (S7): vertici, pesi, iperarchi, esecuzione a pezzi, prove, numeri | D1-D7 (rapporto 19) | revisore giro 10: PULITO (2 BASSO: pin ripetuti, stato intero; corretti nel piano) | 15 min + revisore 1,5 min |
| 39 | 16:45 | plan-eng-review | S8i: memorie con più porte che scrivono (FPU di Rocket grande), base delle corsie dopo le porte precedenti | S8i, S8i-bis | revisore giro 11: NON PULITO (1 ALTO: firtool usa `port_order`, vince la prima porta del testo; 1 MEDIO: test sugli stessi bit) → S8i-bis; revisore giro 12: PULITO (1 MEDIO: clock diversi nel sottomodulo, corretto con controllo e test) | 20 min + revisore 2 min |
| 40 | 17:15 | plan-eng-review | S8j: Rocket grande con memoria da 64 KB e il programma di prova a 64 bit | S8j | revisore giro 13: PULITO (1 MEDIO: la ROM passa dalla cache istruzioni, frase corretta) | 10 min + revisore 3 min |
| 41 | 17:20 | review (full, --all-specialists, 11 specialisti) | codice S8h, S8i-bis, S8j, divisore v0, prove Rocket (rapporto 20) | read_write_port con altre porte che scrivono → la conversione si ferma; MMIO azzerata da `start.S` | 1 CRITICAL (audit casi limite: rw+rw sbagliato in silenzio) e 5 INFO, tutti corretti; revisore giro 14: PULITO (1 MEDIO: strada mlir senza controllo dei clock, corretto); revisore giro 15: PULITO (0 rilievi) | 35 min + revisori 9 min e 2,5 min |
| 42 | 17:45 | plan-eng-review | S8k: misura del Rocket più grande che sta nella memoria della sessione (N core grandi, tetto imposto) | S8k, `misura_albero.py` | revisori giri 16-19 NON PULITI (ALTI: tetto non imposto; tetto vero della sessione 14,34 GB; heap Java che segue `-Xmx`; N ≥ 2 non si converte), tutti corretti; giro 20 PULITO | 30 min + revisori 1-5 min |
| 43 | 18:00 | plan-eng-review | S8l: moduli istanziati più volte (simboli interni e `hw.hierpath` tolti prima dell'appiattimento, con controllo) | S8l | revisore giro 20: PULITO (0 rilievi) | 15 min + revisore 4 min |
| 44 | 18:20 | review (full, --all-specialists, 11 specialisti) | codice S8k e S8l (rapporto 21) | log vecchi tolti, gruppo misurato chiuso anche se misura_albero si ferma, test_misura | 0 CRITICAL, 8 INFO corretti; revisore giro 21: PULITO (1 BASSO, corretto) | 25 min + revisore 2,5 min |

Rapporti completi: `docs/rtl-fpga/fase1/gstack/`.

Scelte fatte prima del registro e senza decisione ingegneristica nuova: lettura dei file, installazione di gstack,
download degli strumenti già scelti dal piano v3 (CIRCT, Verilator, KaHyPar) e prove per raccogliere i fatti (comandi
`--help`, conteggi). Le versioni e il modo di installarli sono la scelta S1, passata dal passaggio 1.

## Confronto dei provider di FPGA (thread "Scegliere il provider di FPGA", 15/12/2026)

| # | Ora | Skill | Bersaglio | Decisioni | Esito | Durata |
|---|---|---|---|---|---|---|
| P1 | 14:37 | plan-ceo-review (HOLD SCOPE) | `provider/CONFRONTO-PROVIDER-FPGA.md` (`provider/gstack/01-...`) | restare su F2; alternativa testbed solo per misura pubblicabile; criterio unico per i testbed | 0 CRITICO, 3 ALTO, 3 MEDIO, 4 BASSO: corretti tutti | 6 min |
| P2 | 14:37 | plan-eng-review | stesso documento e `lab/rtl-fpga/provider/` (`provider/gstack/02-...`) | ordine della catena B-D prima dei testbed; costo del passaggio di piattaforma (42 g); FPGA minime per lr10 | 0 CRITICO, 2 ALTO, 4 MEDIO, 6 BASSO: corretti tutti | 7 min |
| P3 | 14:47 | revisore esterno giro 1 | documento corretto (`af5d29a`) | - | **PULITO** (1 MEDIO ordine E1-E4, 4 BASSO): corretti | 3 min |
| P4 | 14:51 | revisore esterno giro 2 | correzioni `0bb6c84` | - | **PULITO** (1 MEDIO memoria U55C, 2 BASSO): corretti | 2 min |
| P5 | 14:53 | revisore esterno giro 3 | correzioni `d73f516` | - | **PULITO** (2 BASSO di testo): corretti | 1 min |
| P6 | 14:55 | revisore esterno giro 4 | correzioni `2f8640b`, sezione 6, registro | - | **PULITO** (1 MEDIO: regola del ±30% raccontata male): corretto | 1 min |
| P7 | 14:56 | revisore esterno giro 5 | correzione `645ea16` | regola del ±30% non applicata a un documento (deciso da Claude, da rivedere) | **PULITO** (1 MEDIO contraddizione sulla regola, 1 BASSO ora di fine): corretti | 1 min |
| P8 | 14:57 | revisore esterno giro 6 | correzione `393e67a` | - | **PULITO** (0 rilievi) | 1 min |

Decisioni "deciso da Claude, da rivedere": restare su AWS F2; alternativa per la fase 4 nell'ordine HACC ETH,
Paderborn, EPCC, OCT, solo per una misura pubblicabile (pubblicare chiede il sì di Mirco); proposta (non applicata)
di spostare OCT dopo gli altri testbed nella catena della 3a. Il piano v4 non è stato modificato.

