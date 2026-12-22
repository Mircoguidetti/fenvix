# Revisione gstack `plan-eng-review` del piano P9 (shell F2), giro 3 (22/12/2026)

Bersaglio fisso: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md` al commit `f36bb2ea` (ramo `claude/agenti`), nominato da
chi ha chiesto la revisione; il file nel ramo è identico al commit (`git diff f36bb2ea` vuoto; sha256 `92a4d84bc811480b…`,
18.085 byte). Domande: i rilievi del giro 2 sono chiusi? Le correzioni sono vere (numeri, citazioni) e non rompono
altro? Il piano regge? Revisore: Claude (istanza separata, ha ricevuto file e domande). Nessun file del repo cambiato
tranne questo; niente commit né push; lavoro in `/tmp/gstack-p9-piano3/`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato leggendo le fonti** (aws-fpga `c0671419010779e0ebcc136987ba2c8fd167b063`, `git log -1`): spec r. 124,
  128, 167, 177, 199, 205, 210, 212-243, 318, 339-356; `How_To_Detect_Shell_Timeout.md` r. 1-8;
  `AWS_Shell_ERRATA.md` r. 10-17. Nel repo: il piano intero e il diff `cb49956b..f36bb2ea`; i due rapporti del giro 2
  (`18-plan-eng-review-P9-giro2.md`, `revisore-esterno-P9-piano-giro2.md`); `CL-bozza.md` (tutto);
  `fnx_macchina.sv` r. 1-30; `fase3a/misura/piattaforma.h` (tutto), `piattaforma_vera.c` r. 15-84;
  `fase3a/RISULTATI.md` r. 55-56; `PIANO-v4.md` r. 139, 372, 737; `fase3a/banco/prendi_aws.sh` r. 6;
  `fase3/banco/banco.cpp` (`corri_rtl` r. 176, `confronta_traccia` r. 226, `confronta_stato` r. 300);
  `genera.py` r. 64-71 e 166-243; `test_caso.py` r. 20-60; `test_n1.py` r. 179-191.
- **Verificato con comandi eseguiti:**
  1. lint del template con i 5 file presi con `git show HEAD:` dal commit fissato (`cl_ports.vh` d400554f98e1…,
     `CL_TEMPLATE.sv` 5c92c178b659…, `CL_TEMPLATE_defines.vh` c9cafbadc44f…, `cl_id_defines.vh` b7f88a8af4e4…,
     `sh_ddr.stub.sv` 2d3e9db860a0…), Verilator 5.054:
     `verilator --lint-only -I. --top-module CL_TEMPLATE CL_TEMPLATE.sv sh_ddr.stub.sv` → **rc 0**;
  2. `python3 -I /tmp/gstack-p9-piano3/conti.py`: ogni tempo in due modi (simulazione a eventi e formula chiusa, con
     `assert` che siano uguali): chiamate da 8/16/32/128 KB come le conta la shell vera, la finta di §3.1 e la finta
     di §3.4; il guasto "ponte a una parola ogni 2 cicli"; il margine della prova da 8 KB contro i ritardi a caso;
     caricamento (1.473 chiamate, 44,7 ms; chiamate grandi 12,56 ms); costo degli XSEND per Vcycle;
  3. `python3 -I /tmp/gstack-p9-piano3/conta_xsend.py`: 135 programmi di `genera.py` (seme 1, L 6/8/14, le tre
     configurazioni di `test_caso.py`: 2×2 e 1×1 con W 32.768, 8×8 con W 64, compresa quella con VCPL 4.000): **al più 121 XSEND in un core in
     un Vcycle**;
  4. `gstack-plan-reality rows`, `gstack-decision-search`, `gstack-learnings-search`, `git log` dei file citati,
     `git fetch` + `git log HEAD..origin/claude/agenti` (niente di nuovo).
- **NON verificato (non si può qui):** come si comporta la shell vera (quale tempo massimo vale per XDMA, 5 s o 8 µs;
  l'ordine fra scrittura e lettura sull'OCL; se `pwrite` del driver XDMA torna dopo l'ultima risposta B; come il
  driver spezza una chiamata in burst; quanto la shell ritarda i dati W e tiene basso `rready`). Nessun codice di P9
  esiste (`fnx_cl.sv`, `host/`, `CL.md` non ci sono): le prove proposte non sono state eseguite. I tempi per
  transazione usano 1 ciclo di indirizzo e 2 di risposta (STIMATO, come i giri 1 e 2). Non ho contato gli XSEND dei
  chip veri (PicoRV32, Rocket piccolo).

## Skill ed esito

- Skill: gstack `plan-eng-review` **versione 1.0.0** (preambolo condiviso `45dd687aefbf`), eseguita per intero: scope
  gate (bersaglio nominato), preambolo (`SKILL_START_PROTO: 1`), contesto del brain (vuoto), ricerca (Aside non
  installato; nessuna ricerca web servita: le domande nuove sono sul piano e sulle fonti AWS locali), design doc
  (nessuno), offerta di `/office-hours` (saltata: deciso da Claude, da rivedere), learnings (4, uno applicato), storia
  git, Scope Challenge con le righe di realtà, sezioni 1-4 con il diagramma delle prove e il Test Plan, voce esterna,
  decisioni, uscite richieste, registro della revisione.
- Voce esterna: Codex non installato (`CODEX_MODE: not_installed`); la riserva nativa della skill (agente `Plan` in
  background con timer) **non è disponibile**: in questa istanza non c'è lo strumento Agent. Esito registrato:
  `unavailable`. Per la regola del progetto il revisore esterno indipendente lo lancia il chiamante.
- **Esito: PULITO** — **CRITICO 0, ALTO 0, MEDIO 2, BASSO 2** (tutti provati sotto). I medi e i bassi vanno corretti o
  scritti con il motivo, e la correzione ripassa da un revisore nuovo.

| # | Voto | Rilievo in una riga |
| --- | --- | --- |
| H1 | MEDIO | La correzione di G1/M1 è a metà: §3.1 (r. 91-94) dice che la finta conta gli 8 µs **dall'invio**, ma §3.4 (r. 133-134), la sezione del file della finta, dice ancora "da quando la finta alza AxVALID", la frase che il giro 2 aveva provato sbagliata. Contata così, ogni chiamata misura 515 cicli e né la prova da 16 KB né il guasto del ponte lento scattano. §8 dice "rilievi corretti sopra" |
| H2 | MEDIO | `fnxh_xsend` ora legge le voci a pezzi da 1.024 (correzione di G2), ma nessuna prova arriva al secondo pezzo: le prove a caso fanno al più 121 XSEND per core (misurato), e le prove dirette del §4 non hanno il buffer pieno. Un errore nell'indirizzo del secondo pezzo passa tutte le prove e sulla F2 dà scambi sbagliati senza errore |
| H3 | BASSO | La finta mette ritardi a caso "per alcuni cicli" senza tetto, e ora contano nel tempo dall'invio: con 8 cicli di ritardo per battuta in media una chiamata da 8 KB arriva a 2.054 cicli > 2.000, e la prova "8 KB sta negli 8 µs" (e ogni chiamata del caricamento) cade per colpa della finta. Soglia: 7,58 cicli per battuta |
| H4 | BASSO | Costo degli XSEND per Vcycle: il piano conta solo i 26,4 µs fissi (che sono di h2c; c2h è 26,1) e non i circa 4,1 µs di CL per 8 KB che mette nel caricamento. Con lo stesso modello del caricamento: circa 2,0 ms con 1.024 voci (non 1,8) e 7,8 ms con 4.096 (non 6,8) |

## Rilievi del giro 2: chiusi o no

### Chiusi (confermati, con la prova)

| Rilievo del giro 2 | Dove nel piano | Prova |
| --- | --- | --- |
| gstack G2 = esterno B2 (`fnxh_xsend` e costo) | r. 105-107, 124-125 | il numero con l'OCL indiretto, poi le voci a pezzi da 8 KB = 1.024 voci (voce = una parola da 8 B, `CL-bozza.md` r. 54; finestra r. 74-75). `conti.py`: 64 × (0,97 + 26,4) = 1,75 ms ("circa 1,8"); 64 × (0,97 + 4 × 26,4) = 6,82 ms ("circa 6,8"): giusti **con il modello che il piano scrive**; con quello del caricamento vedi H4. La prova del pezzo dopo il primo manca: H2 |
| gstack G3 = esterno B3 (prove di R3 e R8) | r. 151-152 | §4: "una corsia BAR4 scartata durante l'attesa del contatore: l'host torna errore per tempo massimo (R8); un `avvio` rifiutato: `fnxh_vcycle` torna errore (R3)"; guasti in `fnx_host.c` ("`fnxh_vcycle` che guarda solo lo stato, attesa del contatore senza tempo massimo") |
| gstack G4 (S2 e mappa dei registri) | r. 72-73, 141-143 | mappa: `localparam` + `fnx_cl_mappa.h` con una prova che li confronta fra loro e con `CL.md` (bandierina "lista sincronizzata a mano" risolta con "la prova cade se non sono uguali", che la skill accetta). S2: fatta **diversamente** dalla scelta del giro 1 (copia identica + prova che il testo sia uguale, invece di un file comune), scritto con il motivo ("per non cambiare il banco provato"): `confronta_traccia` e `confronta_stato` esistono in `banco.cpp` r. 226 e 300. Accettabile: la differenza è dichiarata |
| gstack G5 (fonti e intestazione) | r. 14-19, 88, 97-98, 192 | in cima ora `How_To` ed ERRATA; fra i NON verificati il tempo XDMA vero, `pwrite` dopo l'ultima B, i burst del driver; 7,45 GB/s "STIMATO, calcolato da 1 MiB in 140,7 µs" (`RISULTATI.md` r. 56: "1 MiB 140,7 / 150,6 µs"; 1.048.576 / 140,7 µs = 7,45 GB/s); §8 giro 1: "`How_To` r. 3; ERRATA r. 15 dice che anche il DMA ha un tempo massimo, senza dire quale" (ERRATA r. 15 letto: nessun numero) |
| gstack G6 (bit 2 e la coda) | r. 184 | spec r. 237: "there is a 16 deep clock crossing FIFO between the Timeout Detection block and the CL logic"; il testo nuovo lo dice e mette come rimedio l'attesa della fine di ogni DMA, il contatore 0x0C e "Vcycle fatti" + 1 |
| esterno B1 (chiamate del caricamento) | r. 100-102 | `conti.py`: 64 × (4 + 2 + 16) = 1.408, + 64 + 1 = 1.473; modo 1 44,70 ms, modo 2 44,66 ms; 11,53 MB. "Con chiamate grandi circa 12,5 ms": 257 chiamate, 12,56 ms: giusto |
| esterno aperto 3 (BAR4 in lettura nella finta) | r. 128, 151 | §3.4 "Le funzioni di `piattaforma.h` sopra `fnx_cl`": comprende `pf_bar4_leggi32` (`piattaforma.h` r. 26); §4 ha "letture BAR4" |
| esterno aperto 5 (riga doppia nel §4) | r. 151 | tolta |

### Corretti a metà (con la prova)

| Rilievo del giro 2 | Cosa è corretto | Cosa no |
| --- | --- | --- |
| gstack G1 (ALTO) = esterno M1 (MEDIO): la finta contava gli 8 µs dall'AxVALID della CL | §2 r. 46-47 (il tempo parte all'invio, coda da 16); §3.1 r. 88-95 (chi spezza a 8 KB: `fnxh_scrivi_blocco`/`fnxh_leggi_blocco`; finta che segna l'invio a ogni `pf_dma`, fino a 32 in volo); §4 r. 151-152 (8 KB dentro, 16 KB fuori; guasti "ponte a una parola ogni 2 cicli" e "chiamate XDMA non spezzate"). I numeri sono giusti: `conti.py` 16 KB → 2.060 cicli = 8,24 µs; ponte lento a 8 KB → 2.054 cicli | §3.4 r. 133-134 non è cambiata: H1 |

### Aperti (non provati, da tenere)

1. **Ordine scrittura → lettura sull'OCL** (aperto dai giri 1 e 2). Ora pesa di più: con la correzione di G2,
   `fnxh_xsend` prende il numero n con la lettura indiretta (scrivere 0x10, 0x1C = 0, poi leggere 0x20, r. 124-125).
   Se la shell mandasse l'AR di 0x20 prima che la CL abbia finito il comando di 0x1C, l'host leggerebbe il numero
   del comando prima e leggerebbe un numero sbagliato di voci, senza errore. In PCIe una lettura non passa una
   scrittura postata; la spec non dice cosa fa il ponte AXI-Lite della shell. Non provato che succeda. Rimedio gratis
   se serve: nella CL, una lettura di 0x20/0x24 aspetta la fine del comando indiretto in corso e, a parità, la
   scrittura passa prima (come `cl_ocl_slv.sv` dell'esempio AWS, citato al giro 1); oppure un numero di sequenza
   riletto con il dato. Da scrivere almeno fra i NON verificati in cima (oggi c'è solo "ordine fra OCL e PCIS").
2. **`ocl_cl_wstrb` parziale** (`cl_ports.vh` r. 234): il piano non dice ancora cosa fa la CL; l'host usa solo
   accessi da 32 bit allineati. Una riga in `CL.md`.
3. **Le due scritture OCL della lettura indiretta** non sono contate nel costo per Vcycle (r. 105: "una lettura OCL
   del numero (0,97 µs)"): la 3a ha misurato solo la lettura (M6, `RISULTATI.md` r. 55). Scritture postate, costo non
   misurato: non cambia l'ordine di grandezza.
4. **Stima** (§6, 3,5 g): non è cambiata dopo le aggiunte del giro 2 (finta con l'invio, `fnx_cl_mappa.h`, prova del
   testo uguale, 3 guasti nell'host, 3 prove dirette). Non provabile: è una stima.

## Rilievi (con la prova e come si sistema)

Formato della skill: `[CRITICAL|INFORMATIONAL] (confidence: N/10) file:riga — descrizione`, più il voto del progetto.

### H1 — MEDIO — `[INFORMATIONAL] (confidence: 10/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:133-134`

Testo del piano, due posti che dicono cose diverse sullo stesso controllo:
- r. 91-94 (§3.1, nuovo): "La shell finta fa come la shell nel caso peggiore: a ogni chiamata `pf_dma` segna come
  **inviate subito** tutte le sue transazioni (fino a 32 in volo, le altre appena se ne chiude una), le passa alla CL
  una dopo l'altra, e controlla che ognuna finisca entro 8 µs (2.000 cicli) dal suo invio."
- r. 131-134 (§3.4, la sezione di `banco/piattaforma_cl.cpp`, **non cambiata**: è identica a r. 120-121 di
  `cb49956b`): "Tempi a caso (valid tardi, `bready`/`rready` bassi per alcuni cicli), con un seme. Controlli di
  protocollo nel banco: [...] ogni transazione finita entro 8 µs (2.000 cicli) **da quando la finta alza AxVALID**, per
  BAR4 e per XDMA."
- r. 193 (§8): "G1 = M1 (la finta contava gli 8 µs dall'AxVALID della CL, non dall'invio), confermato; rilievi
  corretti sopra".

Prova (`conti.py`): con la regola di §3.4 la CL fa una transazione alla volta (r. 77), quindi l'AxVALID della
transazione k sale dopo la fine della k−1 e ogni transazione misura 515 cicli:

```
chiamata   8 KB: vera/finta nuova 1030 cicli (4.12 us) >8us=False; finta testo 3.4 515 cicli >8us=False
chiamata  16 KB: vera/finta nuova 2060 cicli (8.24 us) >8us=True;  finta testo 3.4 515 cicli >8us=False
chiamata 128 KB: vera/finta nuova 16480 cicli (65.92 us) >8us=True; finta testo 3.4 515 cicli >8us=False
guasto ponte 1 parola ogni 2 cicli, 8 KB: finta nuova 2054 cicli >8us=True; finta testo 3.4 1027 >8us=False
```

Chi scrive `piattaforma_cl.cpp` legge §3.4, che è la sezione del suo file, e rifà lo sbaglio di G1 (è anche il
learning `shell-finta-tempo-dall-invio`, confidenza 9/10, del giro 2). Il "valid tardi" a caso di r. 131 è proprio il
caso che il revisore esterno del giro 2 chiedeva di mettere "solo sull'emissione, non dopo".

Perché MEDIO e non ALTO: il §4 ha ora la prova "16 KB no (la finta la segnala)" e i guasti "ponte a una parola ogni 2
cicli" e "chiamate XDMA non spezzate": con la regola di §3.4 nessuno dei tre scatta, quindi le prove cadono e lo
sbaglio si vede al primo giro del codice, non sulla F2 a pagamento. Il disegno (§3.1) è giusto; il testo è
contraddittorio.

Come si sistema (gratis, nel piano): r. 133-134 → "ogni transazione finita entro 8 µs (2.000 cicli) dal suo invio
(XDMA: inizio della chiamata `pf_dma`, fino a 32 in volo; BAR4: inizio della chiamata `pf_bar4_scrivi`), anche se
l'AxVALID verso la CL sale dopo"; e in r. 131 dire che i ritardi a caso contano nel tempo (vedi H3). §8: "corretti
sopra" solo dopo.

### H2 — MEDIO — `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:124-125, 149-152`

Testo: r. 124-125 "`fnxh_xsend` (il numero n con una lettura OCL indiretta, poi solo le n voci con chiamate XDMA da
al più 8 KB, cioè 1.024 voci per chiamata)". Il buffer arriva a 4.096 voci (`CL-bozza.md` r. 54: posti 4.096 + i;
`test_n1.py` r. 179-191: `prova_buffer_xsend_pieno`, 4.096 XSEND in un Vcycle). Quindi con n > 1.024 `fnxh_xsend` fa
2-4 chiamate, e dalla seconda in poi l'indirizzo è 4.096 + 1.024·j e la lunghezza è il resto: codice nuovo di questo
giro.

Prova che nessuna prova del piano ci arriva:
- §4 r. 151, prove dirette: nessuna riga sugli XSEND (ci sono registri OCL, corsie, finestra, `AxSIZE`, burst,
  `avvio`, 8/16 KB, BAR4, R8, R3, reset, arbitro, regola 1, letture BAR4);
- §4 r. 149, prove a caso con `genera.py`: `conta_xsend.py` su 135 programmi (seme 1, L 6/8/14, le tre configurazioni
  di `test_caso.py` r. 22-27: 2×2 e 1×1 con W 32.768, 8×8 con W 64, compresa quella con VCPL 4.000) → **al più 121 XSEND in un core in un
  Vcycle**. Il motivo: VCPL a caso fra 4L e 6L + 120 (`genera.py` r. 67) e l'XSEND è una delle circa 29 scelte
  (r. 71);
- chip veri (r. 150): non contati (NON verificato), ma un taglio fra 2 FPGA con più di 1.024 caselle per core in un
  Vcycle non è fra quelli descritti.

Conseguenza: un `fnxh_xsend` che alla seconda chiamata rilegge le voci 0-1.023 (o si ferma alla prima) passa tutte le
prove del piano; sulla F2, dove non c'è il modello a confrontare, consegna caselle sbagliate senza errore. È lo stesso
tipo di buco di G3 del giro 2 (codice dell'host senza la prova che lo protegge).

Come si sistema (gratis): una riga nelle prove dirette, "XSEND con il buffer pieno (4.096 voci) e con 1.025 voci
attraverso la CL: voci e caselle consegnate uguali al modello" (si può riusare il programma di
`prova_buffer_xsend_pieno`); e un guasto in `fnx_host.c`: "seconda chiamata di `fnxh_xsend` dall'indirizzo della
prima", preso.

### H3 — BASSO — `[INFORMATIONAL] (confidence: 7/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:131, 151`

Testo: r. 131 "Tempi a caso (valid tardi, `bready`/`rready` bassi per alcuni cicli), con un seme"; r. 151 "una
chiamata XDMA da 8 KB sta negli 8 µs"; r. 91-94 il tempo parte all'invio. Dopo la correzione di G1, ogni ritardo che la
finta mette dopo l'invio conta nei 2.000 cicli (giusto: anche la shell vera conta così). Ma il piano non dice quanto
possono essere grandi i ritardi.

Prova (`conti.py`, due modi): una chiamata da 8 KB sono 128 battute e 1.030 cicli senza ritardi; il margine è 970
cicli, cioè **7,58 cicli di ritardo per battuta** in media.

```
8 KB con  0 cicli di ritardo per battuta: 1030 cicli >8us=False
8 KB con  7 cicli di ritardo per battuta: 1926 cicli >8us=False
8 KB con  8 cicli di ritardo per battuta: 2054 cicli >8us=True
```

Con "alcuni cicli" = 8 per battuta la prova "8 KB sta negli 8 µs" cade, e con lei ogni chiamata da 8 KB del
caricamento nelle prove a caso, per colpa della finta e non della CL. La tentazione per chi scrive il codice è
fermare il tempo durante i ritardi della finta, cioè tornare a un controllo che non vede la coda (H1). Non è
silenzioso (le prove cadono), per questo BASSO.

Come si sistema: scrivere in §3.4 il tetto dei ritardi a caso (per esempio in tutto al più 200 cicli per
transazione, o al più 2 cicli per battuta) e che contano nel tempo dall'invio; la prova da 8 KB si fa con i ritardi
al tetto.

### H4 — BASSO — `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:105-107`

Testo: r. 105-107 "una lettura OCL del numero (0,97 µs, 3a M6) e una chiamata XDMA ogni 1.024 voci (almeno 26,4 µs):
con 64 core e al più 1.024 voci per core circa 1,8 ms per Vcycle (STIMATO), con 4.096 voci circa 6,8 ms". Per il
caricamento lo stesso piano conta "26,4 µs fissi ciascuna, 3a M7, più circa 4,1 µs di CL" (r. 99).

Prova: le voci si leggono con c2h (scheda → host), che nella 3a costa 26,1 µs fissi, non 26,4 (h2c)
(`RISULTATI.md` r. 56: "64 B 26,4 µs (h2c), 26,1 µs (c2h)"). Con il modello del caricamento (fisso + tempo della CL a
2 GB/s), `conti.py`, due modi (prodotto e somma per core):

```
xsend n=1024: 1 chiamate per core; piano 1.75 ms; con c2h 26,1 + CL 2.00 ms
xsend n=4096: 4 chiamate per core; piano 6.82 ms; con c2h 26,1 + CL 7.80 ms
```

Il piano dice "almeno 26,4 µs" per chiamata, quindi 1,8 e 6,8 ms sono un minimo, ma li scrive come "circa": sono
il 12-13 % sotto il conto fatto come quello del caricamento. La conclusione (piano B, finestra di raccolta, fuori da
P9) non cambia; il numero va in `CL.md` come limite.

Come si sistema: "circa 2,0 ms con al più 1.024 voci, circa 7,8 ms con 4.096 (STIMATO: c2h 26,1 µs fissi, 3a M7, più
circa 4,1 µs di CL per 8 KB, più le due scritture OCL della lettura indiretta, non misurate)".

## Confermati (veri, controllati sulla fonte o con un comando)

- §2: 250 MHz e interfacce sincrone (spec r. 199); `rst_main_n` attivo basso sincrono (r. 210); OCL su BAR0 64 MiB
  (r. 124), accessi oltre 32 bit spezzati (r. 355); BAR4 128 GiB (r. 128); XDMA sullo stesso bus e spazio (r. 167);
  solo INCR (r. 177); ID 0x20 e 0x00-0x03 (r. 222-227); 5 s / 8 µs (r. 232-235); `How_To` r. 3 "terminates any
  outstanding AXI transactions after 8 uS" sotto il titolo "(DMA_PCIS)"; ERRATA r. 15 senza numero; "issued" al blocco
  dei timeout, coda da 16, 32 in volo per tipo (r. 237); ricaricare dopo un timeout (r. 243); `AxSIZE` solo 6
  (ERRATA r. 16); `wstrb` 0x1fe (r. 339-350); errori AXI non portati all'host (r. 318).
- §3.1: 8 MiB fra due core (`h_addr[30:20]`, 2^20 parole × 8 B; `CL-bozza.md` r. 48); 1.024 voci = 8 KB (voce in una
  parola da 8 B); "il `pf_dma` della 3a fa un solo `pwrite` di tutti i byte" (`piattaforma_vera.c` r. 72-84: un
  `pwrite(fd, …, n - fatto, …)` ripetuto solo se il driver ne fa meno: giusto); tempi 2,06 µs, 66 µs, 4,1 µs, 8,24 µs
  (`conti.py`); 1.473 chiamate e 44,7 ms; 12,5 ms con chiamate grandi; 7,45 GB/s calcolato da M7.
- §3.2: il template passa il lint con i 5 file (rc 0, rifatto).
- §3.3: "Vcycle fatti" a 0x54 (registro 5, `fnx_macchina.sv` r. 14-16); la copia della piattaforma per più FPGA è
  dichiarata NON verificata (`piattaforma_vera.c` r. 19-22: `SLOT` e maniglie globali).
- §3.5: `corri_rtl` (r. 176), `confronta_traccia` (r. 226), `confronta_stato` (r. 300) in `banco.cpp`; R10 del giro 1
  copre sia la stima sia `banco_cl.cpp` "non una copia con un solo cambio" (`17-plan-eng-review-P9.md` r. 47).
- §8: voti dei giri 1 e 2 (0/0/5/5, 0/1/1/5, 0/1/2/3, 0/0/1/3) uguali a quelli dei rapporti.
- Righe di `PIANO-v4.md` (139: `CL.md` della fase 3; 372: il lavoro da 3 g; 737: N3) e commit di `prendi_aws.sh`
  (r. 6, `c0671419…`): giusti.

Prior learning applied: [shell-finta-tempo-dall-invio] (confidence 9/10, from 2026-12-22) — la sezione §3.4 conta
ancora dall'AxVALID sulla porta della CL: H1.

## Scope Challenge

A. Cosa esiste già: tabella §1 del piano, ricontrollata (sopra). Minimo che porta il risultato: i 5 pezzi del piano
(CL, top, host, finta, banco) più `CL.md`; nessuno è di troppo. Conto: circa 14 file proposti (STIMATO: `fnx_cl.sv`,
`fnx_cl_f2.sv`, `prendi_aws_cl.sh`, `host/piattaforma.h`, `piattaforma_vera.c`, `fnx_host.c`, `fnx_host.h`,
`fnx_cl_mappa.h`, `banco/piattaforma_cl.cpp`, `banco_cl.cpp`, `rtl.py` cambiato, `test_cl.py`, `test_guasti_cl.py`,
`CL.md`), 2 moduli nuovi (`fnx_cl`, `fnx_cl_f2`). Search check: precedente nel repo e nel kit AWS [Layer 1]; nessuna
ricerca web nuova (le domande di questo giro si chiudono con le fonti locali; quelle sul driver XDMA i giri 1 e 2 le
hanno già cercate senza risposta). TODOS.md: non esiste. Distribuzione: niente da pubblicare.

B. 8+ file e 2 moduli nuovi: domanda `plan-eng-review-structure`. Disposizione più piccola che tiene tutto: nessuna
(come ai giri 1 e 2). Scelta: **Original arrangement** — deciso da Claude, da rivedere. Record: `feature answers:
nessun taglio; structure: A (Original arrangement, deciso da Claude); accepted scope: piano P9 a f36bb2ea; pending
remedies: H1-H4`.

C. Rilievi dello Scope Challenge: nessuno nuovo (H1 è un rilievo di architettura della finta). Risultato: **scope
accepted as-is** (MODE FULL_REVIEW).

Righe di realtà:

```
REALITY: premise-table pass 34 affermazioni con riga (tabelle "chiusi", "corretti a metà", "confermati" + H1-H4); unverified=5 (tempo XDMA vero, pwrite dopo B, ordine OCL scrittura-lettura, burst del driver, XSEND dei chip veri) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:17
REALITY: already-done pass nessun fnx_cl.sv, host/ né CL.md; origin/claude/agenti = f36bb2ea lab/rtl-fpga/fase3/rtl/fnx_macchina.sv:1
REALITY: surface-check pass verilator --lint-only provato (rc 0, 5.054); pwrite/pread su /dev/xdma usati dalla 3a lab/rtl-fpga/fase3a/misura/piattaforma_vera.c:77
REALITY: binding-decisions pass gstack-decision-search: decisioni dei giri 1-2 (finestra identica, 8 µs dall'invio) rispettate nel disegno; §3.4 la contraddice nel testo (H1) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:91
REALITY: numbers finding 2,06/66/4,1/8,24 us, 1.473 chiamate, 44,7 e 12,5 ms giusti [measured: /tmp/gstack-p9-piano3/conti.py] docs/rtl-fpga/fase3/P9-shell-F2-piano.md:100; 1,8 e 6,8 ms sotto il modello del caricamento (H4) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:106
REALITY: deferred-asks pass nessuna issue collegata; fuori in modo scritto: simulazione AWS, sintesi, PCIM N3 docs/rtl-fpga/fase3/P9-shell-F2-piano.md:5
REALITY: pr-count pass nessuna PR (manca .gstack/ship-policy.json: una sola onda, commit sul ramo) docs/rtl-fpga/fase3/P9-shell-F2-piano.md:7
```

## 1. Architettura

```
 host: fnx_host.c ── fnxh_*_blocco spezza a 8 KB ──► piattaforma (OCL poke/peek, XDMA pwrite/pread, BAR4 burst)
       fnxh_xsend: n via OCL indiretto (aperto 1), voci a pezzi da 1.024 (H2: pezzi dopo il primo senza prova)
                                                                      │
 shell F2: blocco dei timeout (il tempo parte qui) ─ coda da 16 ─┐    │
   OCL AXI-Lite 32b (BAR0) ─────────────► [ponte OCL] ───────────┤    │
   PCIS AXI4 512b (BAR4 + XDMA) ─────────► [ponte PCIS, 1 trans.] ────┤
                                                                      ▼
                                            [arbitro: OCL prima, 1 rich./ciclo]
                                                                      ▼
                                            fnx_macchina (h_req/h_ack, risposta a q+1)
 shell finta: §3.1 conta dall'invio (giusto)   §3.4 conta dall'AxVALID della CL (H1)
              ritardi a caso senza tetto, ora dentro il tempo (H3)
```

- Confini: giusti; il core non cambia; la regola degli 8 KB ha un solo padrone nel codice (`fnxh_*_blocco`), come
  chiedeva il giro 2.
- Guasto realistico per strada nuova: finta scritta da §3.4 → controllo cieco (H1, preso dalle prove del §4);
  `fnxh_xsend` oltre 1.024 voci → scambi sbagliati senza errore sulla F2 (H2); ritardi della finta → prove che cadono
  per colpa della finta (H3); lettura indiretta passata avanti dalla shell → numero di voci sbagliato (aperto 1, non
  provato).
- Due forme (design-twice): come ai giri 1-2 (A: finestra identica; B: più una finestra di raccolta). Scelta A per
  P9, B scritta come piano — invariata, deciso da Claude, da rivedere. H4 rende B un po' più interessante (2,0 ms per
  Vcycle invece di 1,8), non necessaria in P9.
- Bandierine rosse: "lista sincronizzata a mano" risolta (G4: una prova che confronta). "Due modi di fare una cosa":
  il controllo degli 8 µs è descritto in due modi diversi (§3.1 e §3.4): H1. Nessun'altra.
- Sicurezza: nessun dato esce; niente segreti. Nessun rilievo.

Dispositions: H1 accettato (auto, deciso da Claude, da rivedere).

## 2. Qualità

- Errori non gestiti: nessuno nuovo nel disegno della CL; nell'host, il ciclo a pezzi di `fnxh_xsend` non ha prova
  (H2, nella sezione 3).
- Condivisione del codice: S2 fatta con copia + prova del testo uguale (dichiarato); due chiamanti veri
  (`banco.cpp` r. 226/300 esistente, `banco_cl.cpp` proposto). Accettabile per la regola "fallisci quando non sono
  uguali". Nessun rilievo.
- Diagrammi: il piano non ne ha; nessun diagramma sbagliato.
- Coerenza dei numeri: H4.

Dispositions: H4 accettato (auto).

## 3. Prove

Framework: nessuna sezione Testing in `CLAUDE.md`; il progetto usa script Python con Verilator (`test_*.py`).

```
PERCORSI DEL CODICE (proposti)                        FLUSSI DELL'HOST
[+] fnx_cl.sv                                         [+] carica → Vcycle → scambi → lettura completa
  ├── ponte OCL, ogni registro     [★★ prova dir.]      ├── [★★★ PROPOSTA] prove a caso + chip, 2 FPGA
  ├── ponte PCIS corsie/finestra   [★★★ dir. + guasto]  ├── [★★★ PROPOSTA] avvio rifiutato → errore (R3)
  ├── AxSIZE ≠ 6, non INCR         [★★ prova dir.]      ├── [★★★ PROPOSTA] corsia scartata → errore (R8)
  ├── avvio via PCIS ultima/metà   [★★ prova dir.]      └── [GAP] XSEND > 1.024 voci (H2)
  ├── avvio OCL/indiretto + PCIS   [★★★ dir. + guasto] [+] tempi della shell
  └── arbitro, reset               [★★ dir. + guasto]   ├── [★★★ PROPOSTA] 8 KB dentro, 16 KB fuori
[+] fnx_host.c                                          │     (solo se §3.4 conta dall'invio: H1)
  ├── fnxh_*_blocco: spezza a 8 KB [★★★ guasto]         ├── [★★★ PROPOSTA] guasto ponte lento (idem H1)
  ├── fnxh_vcycle: +1 di 0x54      [★★★ dir. + guasto]  └── [GAP] tetto dei ritardi della finta (H3)
  ├── fnxh_xsend: primo pezzo      [★★ prove a caso]
  └── fnxh_xsend: pezzi dopo       [GAP] (H2)
[+] fnx_cl_f2.sv                   [★ lint, rc 0 rifatto]

COPERTURA proposta: 15/18 percorsi (83%) | GAP: 3 (H2 ×2, H3); 2 percorsi validi solo dopo H1
```

Prove da aggiungere (schede di valore nel Test Plan): XSEND con 4.096 e 1.025 voci attraverso la CL + guasto
"seconda chiamata dall'indirizzo della prima" (H2); prova da 8 KB con i ritardi al tetto (H3). Regressione: il core
non cambia, il banco vecchio resta: nessun contratto da rifare.

Test Plan salvato: `/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261222-074012.md`.

Dispositions: H2, H3 accettati (auto).

## 4. Prestazioni

H4 (sopra, con i numeri). Caricamento con chiamate da 8 KB: 44,7 ms, una volta per prova: nessun rilievo. In
Verilator le chiamate da 8 KB non costano di più (nessun costo fisso nella finta).

## Voce esterna

Running the outside voice automatically (standard step). Disable: `gstack-config set codex_reviews disabled`.
Outside voice unavailable: Codex non installato (`CODEX_MODE: not_installed`); agente `Plan` non offerto (lo strumento
Agent manca in questa istanza). Fix: installare Codex o lanciare il revisore esterno dal chiamante. Continuing to
planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)

## Fuori dallo scopo (NOT in scope)

- Simulazione con il kit AWS e sintesi: si pagano (piano r. 5).
- PCIM (N3): thread A2.
- Finestra di raccolta per gli XSEND (piano B): solo scritta.
- Guardia della CL sull'ordine scrittura → lettura dell'OCL: aperto, non provato che serva.

## Cosa esiste già

Tabella §1 del piano, confermata; in più: `prova_buffer_xsend_pieno` (`test_n1.py` r. 179) è il programma da
riusare per H2; i 5 file AWS del lint passano (rc 0).

## Modi di guasto

| Strada | Guasto realistico | Prova / errore | Silenzioso? |
| --- | --- | --- | --- |
| finta scritta da §3.4 | controllo degli 8 µs cieco | le prove 16 KB e ponte lento del §4 cadono | no |
| `fnxh_xsend`, n > 1.024 | voci del secondo pezzo sbagliate | nessuna prova (H2), nessun errore | **sì** sulla F2 → **gap critico** finché H2 non entra nel piano |
| ritardi della finta | 8 KB oltre 2.000 cicli | prove che cadono | no |
| lettura indiretta OCL riordinata | numero di voci vecchio | nessuno (aperto 1, non provato) | sì, se succede |
| XDMA > 8 KB | timeout della shell vera | guasto "chiamate non spezzate" (con H1 sistemato) | no |

Gap critici: 1 (H2).

## Parallelizzazione

| Passo | Moduli | Dipende da |
| --- | --- | --- |
| correzioni del piano (H1-H4) | `docs/rtl-fpga/fase3/` | — |
| CL e top | `lab/rtl-fpga/fase3/rtl/` | piano |
| host e finta | `lab/rtl-fpga/fase3/host/`, `banco/` | mappa dei registri |

Sequential implementation, no parallelization opportunity (un solo lavoratore; le correzioni sono tutte nel piano).

## Decision ledger

Tutte le scelte: domanda D-numerata, raccomandazione A, **deciso da Claude, da rivedere** (istanza lanciata senza
domande). Nessuna rientra nei casi 1-5 di "Autorizzazione" di `CLAUDE.md` (niente spese, niente fuori dal repo,
nessun lavoro nuovo: sono correzioni del piano già concordato).

| ID | Rilievo | Domanda | Opzioni | Stato | Risposta | Scopo accettato |
| --- | --- | --- | --- | --- | --- | --- |
| S1 | struttura | D1 `plan-eng-review-structure` | A) Original arrangement (recommended); B) Smaller | approved | A, deciso da Claude | — |
| H1 | MEDIO, conf. 10, :133 | D2 §3.4 come §3.1? | A) r. 133-134 "dal suo invio", ritardi dentro il tempo (recommended); B) lasciare (le prove del §4 cadrebbero) | approved | A, deciso da Claude | §3.4, §8 |
| H2 | MEDIO, conf. 8, :124 | D3 prova degli XSEND oltre 1.024? | A) prova diretta con 4.096 e 1.025 voci + guasto nell'host (recommended); B) lasciare | approved | A, deciso da Claude | §4 |
| H3 | BASSO, conf. 7, :131 | D4 tetto dei ritardi della finta? | A) tetto scritto in §3.4, prova 8 KB al tetto (recommended); B) lasciare al codice | approved | A, deciso da Claude | §3.4, §4 |
| H4 | BASSO, conf. 9, :106 | correzione di fatto | — | approved | 2,0 / 7,8 ms con c2h 26,1 + CL | §3.1 r. 105-107 |

Approval readiness: PASS (S1, H1-H4: risposte "deciso da Claude, da rivedere" sopra).

## Implementation Tasks

Dai rilievi di questo giro. Riconciliazione con la lista del giro 2 (run `20261222T073229Z-8757`): T1 (G1) **non
finito** (§3.4) → qui T1; T2-T5 (G2, G3, G4, G5/G6) **fatti** nel commit `950b5fef`; T6-T10 (codice dei rilievi del
giro 1) restano e si portano avanti.

- [ ] **T1 (P1, human: ~15min / CC: ~2min)** — piano §3.4, §8 — gli 8 µs dall'invio anche in §3.4 (H1)
  - Surfaced by: Architettura — H1, piano r. 133-134
  - Files: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md`
  - Verify: nuovo giro di revisione; `conti.py` come riferimento
- [ ] **T2 (P1, human: ~30min / CC: ~5min)** — piano §4 — prova XSEND oltre 1.024 voci e guasto (H2)
  - Surfaced by: Prove — H2, piano r. 124-125, 151
  - Files: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md`
  - Verify: nuovo giro di revisione
- [ ] **T3 (P3, human: ~15min / CC: ~2min)** — piano §3.4 — tetto dei ritardi a caso (H3)
  - Surfaced by: Prove — H3, piano r. 131
  - Files: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md`
  - Verify: `conti.py` (soglia 7,58 cicli per battuta)
- [ ] **T4 (P3, human: ~10min / CC: ~2min)** — piano §3.1 — costo degli XSEND con c2h e CL (H4)
  - Surfaced by: Prestazioni — H4, piano r. 105-107
  - Files: `docs/rtl-fpga/fase3/P9-shell-F2-piano.md`
  - Verify: `conti.py`
- [ ] **T5-T9** — portati dal giro 2 (T6-T10 di quella lista: `avvio` per strada, `fnxh_vcycle`, maniglie per FPGA,
  script AWS e costanti, contatore 0x0C): codice, quando il piano è pulito.

_No new tasks from Code Quality oltre a T4._

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=5 verdict=complete`), 5 unverified premises
- Architecture Review: 1 issue found (H1)
- Code Quality Review: 1 issue found (H4)
- Test Review: diagram produced, 3 gaps identified (H2 ×2, H3)
- Performance Review: 0 issues found oltre a H4 (contato in Qualità)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: None (il file non esiste)
- Failure modes: 1 critical gap flagged (H2)
- Unresolved decisions: 0 in this review (tutte decise da Claude, da rivedere)
- Outside voice: codex, unavailable (non installato; agente Plan non offerto)
- Parallelization: 1 lane, 0 parallel / 3 sequential
- Lake Score: 3/3

Numero di giri del piano P9: questo è il giro 3. Giro 1: gstack 0/0/5/5, esterno 0/1/1/5. Giro 2: gstack 0/1/2/3,
esterno 0/0/1/3. Giro 3 (questo, gstack): **0/0/2/2, PULITO** (zero CRITICO, zero ALTO). Il revisore esterno del giro
3 lo lancia il chiamante; i medi e i bassi vanno corretti e ripassati da un revisore nuovo.

## Appendice A — copia del piano rivisto

Nota sull'ordine (deciso da Claude, da rivedere, come al giro 2): la skill vuole la copia del piano subito dopo
l'intestazione; qui è un rimando, perché in cima restano le sezioni chieste da chi ha chiesto la revisione. Il piano
non è cambiato da questa revisione: è `git show f36bb2ea:docs/rtl-fpga/fase3/P9-shell-F2-piano.md` (18.085 byte,
sha256 `92a4d84bc811480b…`; numeri di riga usati sopra: quelli di quel file).

## Suppressed findings

- (confidence 4/10) Le due scritture OCL della lettura indiretta del numero degli XSEND non sono nel costo per
  Vcycle (r. 105): costo non misurato nella 3a, scritture postate; tenuto fra gli aperti (3).
- (confidence 3/10) La stima di 3,5 g (§6) non è cambiata dopo le aggiunte del giro 2: non provabile, aperto 4.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`codex-plan-review`), riserva nativa | Independent 2nd opinion | 4 | unavailable | nessuna voce esterna completata |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 6 | issues_open | 5 issues (4 sezioni: architettura 1 H1, qualità 1 H4, prestazioni 0, gap delle prove 3 H2 ×2 H3), 1 critical gap (H2) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; agente Plan non offerto); il revisore esterno
  indipendente lo lancia il chiamante (regola del progetto).
- **VERDICT:** nessuna revisione CLEAR per la skill (restano medi e bassi da correggere); per la regola del progetto
  l'esito è PULITO (0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO). eng review required

NO UNRESOLVED DECISIONS
