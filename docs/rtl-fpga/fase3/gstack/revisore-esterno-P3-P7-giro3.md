# Revisore esterno, P3-P7 (core RTL, banco, prove, documenti), giro 3 (21/12/2026)

**Esito: PULITO** (zero CRITICO, zero ALTO provati). Rilievi provati: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1.

Commit rivisto: 278adc52 (ramo `claude/agenti`; su `lab/rtl-fpga/fase3`, `docs/rtl-fpga/fase3`,
`docs/rtl-fpga/contratti` e il banco N4 `git diff 278adc52 HEAD` è vuoto). Ho ricevuto solo i file e la domanda. Non
ho cambiato nessun file del repo tranne questo; niente commit né push. Programmi e log miei in `/tmp/rev-est-p8-giro3/`
(fuori dal repo): `prog/guasti_rev.py` e `prog/guasti_rev2.py` (guasti nuovi, stesso meccanismo di
`test_guasti_rtl.py`: copie in una cartella temporanea, librerie costruite da capo), `n1.log`, `dirette.log`,
`caso6.log`, `caso8.log`, `caso14.log`, `guasti_rev_1.log`, `guasti_rev_2.log`, `guasti_nop.log`, `guasti_buf.log`,
`pico.log`. Librerie delle prove normali in `/tmp/rev-est-p8-giro3/costruito` (copia di `banco/costruito/`: le
etichette sono lo sha dei sorgenti, quindi sono quelle del codice rivisto; quelle che mancavano le ha costruite la prova).

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054 di questa macchina, 21/12):
  - letto tutto il RTL (`fnx_core.sv`, `fnx_nodo.sv`, `fnx_macchina.sv`, `fnx.vlt`, banco N4
    `rf_diviso_rete256_lutram.v` di `SORGENTI_RTL`) contro ISA.md §1-§7 e `isa.csv`, campo per campo e istruzione per
    istruzione; letti `banco.cpp`, `rtl.py`, `genera.py`, le quattro prove e il diff di 278adc52; letta la parte della
    traccia di `modello/motore.cpp` (modo veloce) che il banco confronta;
  - rifatte sul codice del commit: `test_n1.py` (8 prove passate), `test_dirette.py` (25 passate, 19 saltate: righe
    identiche al log dell'autore `/tmp/giro3/n1_dirette.log`), `test_caso.py --L 6`, `--L 8`, `--L 14` (righe dei
    risultati identiche ai log `/tmp/giro3/caso_L*.log` tolto il tempo);
  - rifatti sul codice del commit (banco con il messaggio finale) i 3 guasti nuovi che l'autore aveva provato con il
    banco di prima del cambio del messaggio: "NOP n su 9 bit", "NOP n su 15 bit", "buffer degli XSEND di 256 voci" (con `--solo "campo: NOP n su"` anche "NOP n su 8 bit"): tutti presi (`guasti_nop.log` 3/3 in 600 s, `guasti_buf.log` 1/1 in 445 s);
  - 6 guasti nuovi miei sulla porta dell'host (registri della macchina), contro le prove dei guasti del commit (`prove()`:
    40 programmi 3 × 3, i 4 programmi larghi, tutte le prove di `test_n1.py`);
  - PicoRV32 intero sul core RTL (`prova_v2.py /tmp/prova_pico/pico.fnx --rtl --pico .../firmware.bin`), rifatto;
  - numeri dei documenti contro i log `/tmp/giro3/` e i miei, conti rifatti (cicli RTL, letture N1, percentuali,
    orari dei commit, numero dei guasti nell'elenco: 69).
- NON verificato: `test_guasti_rtl.py` intero non l'ho rifatto (letti i log `/tmp/giro3/guasti_0/1/2.log` e
  `messaggio.log`; un altro revisore lo rifaceva in parallelo sulla stessa macchina, e i 4 guasti nuovi li ho rifatti
  io); la corsa di Rocket non l'ho rifatta (letto `/tmp/giro3/rocket.log`); sintesi e frequenza (fuori da questo
  lavoro, lo dice il documento).

## Risposte alle domande

**Il core esegue l'ISA v2 come dice il contratto?** Sì, su tutto quello che ho letto e provato; nessun programma valido
trovato su cui il core sbagli.
- Codifica: `rd` 58-48, `a` 47-37, `b` 36-26, `c` 25-15, `d` 14-4, `#v`/`#n` 47-32, `#k` 29-26 (36-26 con k ≤ 15),
  `#k` di FSHR 18-15, `#lo` 30-26, `#w` 19-15, `#f` = {59, 3-0}, `#base` 14-0, `#core` 36-26, `#slot` 36-21, LUT con
  63-60 = 1111: come `isa.csv` (i bit alti dei campi corti valgono 0 in un programma valido, li controlla il
  decodificatore del modello).
- Semantica delle 26 istruzioni come ISA §3 (riporto di ADD/ADDC a 17 bit, prestito di SUB/SUBB = a < b + C[c],
  GETC = C[a], SRA con segno, FSHR {b, a} >> k, SLICE con w fino a 16, MUX sul bit 0 di V[c], LUT con indice
  a + 2b + 4c + 8d, LLD con C = 0, LST con valore b e predicato bit 0 di V[c], arrivo dei SEND con C = 0, C = 0 per
  tutte le altre).
- Tempi: lettura del banco a t, scrittura alla fine di t + L − 1 (il banco N4 dà il valore vecchio nello stesso
  fronte), visibile da t + L; SEND nella rete a t + L, un salto per ciclo, prima x poi y, arrivo scritto alla fine di
  t + L + h; `NOP #n` dura n cicli (`resto`, 16 bit). L'ultima scrittura possibile (t + L = VCPL) cade alla fine del
  ciclo VCPL − 1, quando `corre` vale ancora 1; un SEND valido entra nella rete entro VCPL − 1 (t + L + h + 1 ≤ VCPL):
  niente si perde alla fine del Vcycle. `LLD` legge la memoria alla fine di t + 1: diverso da t solo con una LST
  emessa a t − L + 1, che il modello rifiuta (in volo fino a t). Con L = 3 (`U == 2`) la parola della LLD arriva allo
  stadio 2, che è l'ultimo: lo provano le prove dirette, quasi tutte a L = 3.

**Le prove dimostrano quello che dicono i documenti?**
- Confronto ciclo per ciclo: sì. `banco.cpp` prende a ogni ciclo di corsa i segnali veri di scrittura (porta della
  pipeline, porta della rete, memoria, buffer degli XSEND) con il ciclo da cui sono visibili e confronta la lista
  intera ordinata con la traccia del modello: un effetto in più, in meno, a un altro ciclo o in un core fuori dal
  programma si vede.
- Stato intero: sì. V e C dei 2.048 registri nelle 4 copie del banco (devono essere uguali), le W parole di memoria di
  ogni core, anche fuori dal programma, a ogni Vcycle, e con la porta dell'host a ogni Vcycle nelle prove a caso e
  dirette (`ogni_n1` = 1 per difetto in `rtl.Macchina`).
- Durata del Vcycle: sì, nuova. `corri_rtl` conta i cicli con `o_corre` (devono essere VCPL) e quelli in tutto dopo
  l'avvio (VCPL + 4). Vale per tutte le corse, chip compresi. Il guasto "Vcycle un ciclo più lungo" lo prende con il
  banco finale (`/tmp/giro3/messaggio.log`: "27 cicli di corsa e 31 in tutto").
- Copertura: le voci e le soglie rifatte (righe identiche); "LLD a t+L dopo LST" 1.004 / 1.002 / 1.005, come il
  documento.
- Campi larghi: veri i valori scritti in cima a `P3-P7-core-rtl.md`. `NOP #n` fino a 65.535: `prova_nop_lunghi`
  (n = 300, 511, 512, 4.095, 4.096, 32.768, 65.535 con un SET dopo ognuno, VCPL 107.836) li prova davvero: il ciclo
  di ogni SET è nella traccia. Guasti "NOP n su 9 bit" e "su 15 bit" **presi** anche nella mia corsa (sotto).
- Buffer degli XSEND: `prova_buffer_xsend_pieno` emette 4.096 XSEND (P intera), il banco controlla che il core ne
  conti 4.096 e rilegge le 4.096 voci (una casella mancante ferma la prova); guasto "buffer di 256 voci" **preso**
  anche nella mia corsa.
- Bit di errore: bit 0 acceso da un comando su un **core** in corsa, bit 1-3 dai tre programmi di scontro (e i tre
  programmi senza scontro ora girano anche nel modello, con errori 0), bit 4 dal guasto "coda del programma corta"
  (`/tmp/giro3/guasti_0.log`: 0b10000). Il resto della porta dei registri della macchina no: BASSO 1.
- Guasti presi: 69 voci in `GUASTI` (contate con `ast`); i log `/tmp/giro3/guasti_*.log` dicono 23 + 23 + 23 presi,
  0 non presi, in 813 + 916 + 1.018 s, come il documento. Nessuno è preso per un `RuntimeError` o un errore del modello.

**I numeri dei documenti sono veri?** Sì, quelli che ho rifatto o rifatto dai log:

| Voce | Documento | Mio |
|---|---|---|
| `test_caso --L 6` | 209 programmi, 627 Vcycle, 12 configurazioni, LLD dopo LST 1.004, "NOP n ≥ 256" 24, "programma > 2.048" 17 | uguale (riga identica tolto il tempo; 171 s) |
| `test_caso --L 8` | 180, 540, LLD dopo LST 1.002 | uguale (riga identica) |
| `test_caso --L 14` | 167, 501, LLD dopo LST 1.005 | uguale (riga identica; 201 s) |
| `test_dirette` | 25 passate, 19 saltate (15 con L 1-2, 4 con isa 1 o R ≠ 2.048) | uguale (L 1: 2, L 2: 13; isa 1: 3, R 8 isa 2: 1) |
| `test_n1` | 8 prove | 8 prove passate |
| guasti | 69, presi in 813 + 916 + 1.018 s | 69 voci; log uguali; i 4 nuovi presi (3 rifatti da me, 1 nel log `messaggio.log`) |
| PicoRV32 | 621.533 Vcycle, 406.420.983 cicli RTL, 126 letture N1, ultima in 0,1 s, firmware "ok", fine 3331305460 | **uguale** nella mia corsa (1.064 Vcycle/s, quasi da sola: il documento dà 814 con altre prove in parallelo e 1.037 da sola) |
| Rocket | 24.000 Vcycle, 36.972.627 cicli RTL, 3 letture N1, ultima in 7,0 s, 73 Vcycle/s | uguale al log `/tmp/giro3/rocket.log` (non rifatta) |
| durata delle corse | PicoRV32 circa 13 min, Rocket circa 5 min 30 s | 621.533 / 814 = 764 s (12,7 min); 24.000 / 73 = 329 s |
| costo di N1 (STIMATO) | circa 2% e circa 6,3% | 126 × 0,1 / 764 = 1,6%; 3 × 7,0 / 329 = 6,4% (vedi Note) |
| orari git | f61eb465 14:04, dd33b9a7 15:02 | 14:03:54 e 15:01:43 |

## Rilievi del giro 2: chiusi?

| Rilievo del giro 2 | Stato | Prova |
|---|---|---|
| BASSO 1 (esterno): `NOP #n` provato solo fino a 497, guasto a 9 bit non preso | **chiuso** | `prova_nop_lunghi` fino a 65.535; nella mia corsa (`guasti_nop.log`) "NOP n su 9 bit" e "su 15 bit" presi, con la traccia ("modello nessuno; RTL [p ... = 512]") |
| BASSO 2 (esterno): buffer degli XSEND usato al più per 133 voci | **chiuso** | `prova_buffer_xsend_pieno` (4.096 voci); nella mia corsa (`guasti_buf.log`) "buffer degli XSEND di 256 voci" preso ("ha 0 voci, il programma ne emette 4096") |
| BASSO 3 (esterno) e B1 (gstack): "tori più grandi e più di 2 FPGA provati con Rocket" | **chiuso** | il testo ora dice "NON provati: tori più grandi di 8 × 8 (nessuna prova, nemmeno Rocket, che è 8 × 8) e più di 2 FPGA" |
| Nota: durata del Vcycle non controllata | **chiusa** | controllo in `corri_rtl` (sopra); guasto "Vcycle un ciclo più lungo" preso |
| Nota: commento del predicato (C invece di V) | **chiusa** | `genera.py`: "predicato: bit 0 di V[c]" |
| Nota: "senza scontro" solo per il collegamento x | **chiusa** | `prova_errori_della_rete` lo fa per tutti e 3 i casi, con `m.vcycle()` (modello e RTL uguali, errori 0); `test_n1.py` passa |

## Rilievi (provati)

### BASSO 1. `CL-bozza.md` dice verificato "tutto" il comportamento della porta, ma sei comportamenti dei registri della macchina non li prova niente: 6 guasti non presi

- Dove: `docs/rtl-fpga/fase3/CL-bozza.md` r. 9: "Verificato (MISURATO ...): tutto quello che è scritto qui sotto come
  comportamento della porta, con le prove di `test_n1.py` (8 prove) e le letture complete a ogni Vcycle ...". Sotto,
  la tabella (r. 38-40: stato 0/1/2, errori che si spengono, "ciclo nel Vcycle") e la regola 1 (r. 43-45: una lettura
  di un core in corsa accende il bit 0; "Lo stesso per una scrittura nei registri della macchina").
- Prova: 6 guasti miei in `fnx_macchina.sv`, ognuno contro `prove()` di `test_guasti_rtl.py` del commit (40 programmi
  3 × 3, i 4 programmi larghi, tutte le 8 prove di `test_n1.py`), con lo stesso meccanismo (copie temporanee, librerie
  da capo; la prima riga "senza guasti: tutte le prove passano" in tutti e due i log). Tutti **NON PRESI**
  (`/tmp/rev-est-p8-giro3/guasti_rev_1.log`, `guasti_rev_2.log`):

  | Guasto (riga cambiata) | Comportamento scritto in `CL-bozza.md` | Esito |
  |---|---|---|
  | r. 57 `cmd_vietato = h_req && occupato && !macch` | scrittura nei registri della macchina in corsa accende il bit 0 | NON PRESO |
  | r. 85 senza `!occupato` (VCPL scritto anche in corsa) | quella scrittura "non fa niente" | NON PRESO |
  | r. 86 senza `!occupato` (errori spenti anche in corsa) | idem, per il registro degli errori | NON PRESO |
  | r. 57 `cmd_vietato = h_req && occupato && h_we` | una **lettura** di un core in corsa accende il bit 0 | NON PRESO |
  | r. 139 `ciclo + 32'd1` | registro 4 = ciclo nel Vcycle | NON PRESO |
  | r. 137 stato letto 1 anche in corsa | registro 2 = 0 fermo, 1 preparazione, 2 corsa | NON PRESO |

  Lo conferma il codice delle prove: `grep A_CICLO` trova solo la riga che lo definisce in `test_n1.py` r. 24 (mai
  letto); `prova_comando_in_corsa` usa solo un indirizzo di core (`ind(0, 0, 1730)`) e fa scrittura e lettura insieme
  (il bit 0 lo accende già la scrittura); nessuna prova scrive un registro della macchina a motore in corsa né
  controlla che lo stato valga 1 o 2.
- Il RTL in sé è giusto (letto: `cmd_vietato` copre le letture dei core e le scritture della macchina; le scritture
  di VCPL e degli errori hanno `!occupato`; i registri 2 e 4 danno `stato` e `ciclo`). Manca la prova, e il testo dice
  che c'è.
- Perché solo BASSO: è la bozza del contratto della porta, non l'esecuzione dell'ISA; nessun programma valido dà un
  risultato diverso; è lo stesso tipo di rilievo del giro 1 sui bit 1-4 degli errori (B1/B3, BASSO). Il banco non usa
  questi registri per i confronti (usa i pin `o_corre` e `o_ciclo`, che sono provati dalla traccia e dalla durata).
- Come si sistema: in `test_n1.py` una prova che, a motore in corsa, scriva VCPL e il registro degli errori (valori
  invariati dopo, bit 0 acceso), faccia una sola **lettura** di un core (bit 0 acceso), legga lo stato (1 nei primi 4
  cicli, poi 2) e il ciclo nel Vcycle (uguale al ciclo contato dall'host); i 6 guasti sopra nella lista. Oppure
  scrivere in `CL-bozza.md` quali righe della tabella e della regola 1 non sono provate.

## Note (non rilievi)

- **Costo di N1 su Rocket:** il documento scrive "circa il 6,3%"; dai numeri del log (3 letture × 7,0 s, 24.000 / 73
  = 329 s) viene 6,4% (6,5% nel giro 2, con 7,2 s). È una stima con "circa", differenza di 0,1 punti: non cambia
  niente (il piano chiede ≤ 10%).
- **Guasti dell'autore con il banco di prima del cambio del messaggio:** i log `/tmp/giro3/guasti_*.log` hanno il
  messaggio vecchio ("28 in tutto" per "Vcycle un ciclo più corto", con VCPL 26: il conteggio era `guardia`, ora
  `guardia + 1`). Il documento lo dice; con il banco finale l'autore ha rifatto "Vcycle un ciclo più lungo" e io ho
  rifatto i due NOP e il buffer: tutti presi. Che le altre 65 voci siano prese anche col banco finale non l'ho rifatto
  (vedi "NON verificato"): il cambio tocca solo il testo del messaggio e la condizione `guardia + 1 != vcpl + 4`, che
  con NPREP = 4 è la stessa di prima se prima era `guardia != vcpl + 3` (non lo posso vedere: la versione di prima non
  è in git).
- `prova_buffer_xsend_pieno` mette lo stesso valore (V[1] = 0x1234) in tutte le 4.096 caselle e ne consegna 3: un
  guasto che scambi i **valori** fra voci del buffer non lo vedrebbe questa prova (le caselle sì: una casella mancante
  ferma la prova). I valori del buffer li provano comunque le prove a caso (caselle consegnate e stato intero dopo lo
  scambio), al più per 133 voci.
- Il banco confronta la traccia a fine Vcycle, ordinata, non "mentre la produce" con una coda di L + h_max + 1 cicli
  come scriveva PROGETTO-fase3.md §2: il risultato del confronto è lo stesso (ogni effetto con il suo ciclo visibile)
  e la memoria resta di un Vcycle.
