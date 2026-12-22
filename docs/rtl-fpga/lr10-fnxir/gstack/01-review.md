# Revisione gstack `review` (completa) di lr10-fnxir, giro 1 (22/12/2026, commit 131340d4)

**Esito: PULITO.** 0 CRITICO, 0 ALTO, 3 MEDIO, 5 BASSO. I punti `@@...@@` e la compilazione a 266 core non sono stati
giudicati: vanno riletti quando ci sono (soprattutto "lr10 senza lo stato morto: sì", §4, che oggi non ha ancora la tabella).

Sola lettura: nessun file del repo cambiato, a parte questo rapporto. Prove in `/tmp/rev1-gstack`.

## Da correggere

**1. MEDIO: ai due contatori di debug viene dato troppo traffico** (`RISULTATI-LR10.md` §3, "da lì vengono l'85% del
traffico"). L'85% è tutto quello che arriva alla FPGA 0. Dal suo pezzo (`/tmp/lr/10x10/pezzi/p0.fnx`), seguendo chi legge cosa:

    parole x: in tutto 18806 ... lette senza i 2 contatori 4156

Quindi, con la stessa divisione, i due contatori spiegano 14.650 parole su 22.233 (66%). Le altre 4.156 le legge altro.
Il risultato 22.233 → 3.239 resta giusto: viene da togliere tutti i 12.629 registri, non solo quei due.
*Correzione:* "alla FPGA 0 arriva l'85% del traffico; i due contatori da soli ne spiegano il 66% (stessa divisione)".

**2. MEDIO: manca un limite, i controlli e le stampe del Verilog sono spenti** (§"Limiti della conversione" e §3).
`prepara.sh` r. 17 passa `PRINTF_COND=0 STOP_COND=0 ASSERT_VERBOSE_COND=0`. Nel Verilog di lr10 ci sono 3.713 righe con
`$error(` e 933 con `$fwrite(` (`grep -c`). Il documento non lo dice. Conta per due motivi:
- le operazioni contate non comprendono quei controlli, che chi fa verifica in genere tiene accesi;
- "lo stato che nessuno può vedere" è vero solo con le stampe spente. `togli_morti` toglie `coreMonitorBundle_rd0val_REG_1`
  e `rd1val_REG_1`, che `Rocket.sv` r. 953 stampa (`$fwrite`) nella traccia delle istruzioni (il primo: 97 registri in lr10, 0 dopo).

*Correzione:* aggiungere il limite, e in §3 "nessuno può vedere, con stampe e controlli spenti".

**3. MEDIO: i programmi compilati per lr10 non sono mai stati eseguiti, e non è scritto** (§"NON verificato").
`pezzi_lr10.py` r. 105-114 tiene solo il VCPL e il numero di istruzioni e butta il programma; non fa nemmeno `unisci`
(lo dice la sua descrizione). Il VCPL è quindi la lunghezza di un programma che nessuno ha provato su lr10.
*Correzione:* una riga in "NON verificato"; se si può, eseguire nel motore il 3x3 diviso su 8 FPGA.

**4. BASSO: "tutte insieme in 6-7 minuti"** (§5). La FPGA 4 a k 320 da sola ha già preso 493 s, cioè 8,2 minuti
(`/tmp/lr/10x10m/pezzi/k320-p4-base.log`). Insieme non si può fare prima della più lenta. *Correzione:* "8-9 minuti", o
rifare il conto a serie finita.

**5. BASSO: nella tabella dei tempi una stima sta al posto della misura** (§5, "9,1 GB"). Il file dice
`picco della macchina 10.22 GB` (`divisione-10x10-senza-morti-s1.txt` r. 73), a 0,5 GB dal tetto di 10,7. *Correzione:*
scrivere 10,22 GB MISURATO, con la nota che comprende altri processi.

**6. BASSO: "due compilazioni insieme lo superano (tre prove)"** (§5). In `risultati/` c'è una sola corsa fermata dal tetto
(`compila-10x10-intero-k320.txt` r. 4), e viene da `/tmp/lr/10x10/coda-3insieme.log`: dal nome, tre insieme, non due.
*Correzione:* salvare le altre due uscite, oppure scrivere che per due è un conto (2 × 5,4 GB più il resto > 10,7).

**7. BASSO: `pezzi_lr10.py riassumi` non controlla che pezzi e matrice siano della stessa divisione** (r. 123-157). Con gli
stessi 8 JSON finti accetta sia la matrice di lr10 com'è sia quella senza stato morto, uscita 0 tutte e due le volte. Le
divisioni in giro sono già più di una, quindi uno scambio darebbe margini sbagliati senza avviso. *Correzione:* scrivere
`fnx_sha` e seme nei JSON e confrontarli con quelli di ATT.txt.

**8. BASSO: "il convertitore di oggi rifiuta lr10"** (§6 punto 4). La prova trovata è sul 3x3 (`/tmp/lr/3x3-oggi/corsa.log`,
uscita 2) e non è in `risultati/`. *Correzione:* salvarla e scrivere "provato sul 3x3".

## Confermati (rifatti da me)

- `conti_lr10.py` e `.awk`, `conta.py` sul 3x3, `conta.awk` sul 10x10, `pacchi.awk` sulle due divisioni, `confronto_n4.sh`,
  `prova_memorie.sh`: uscite identiche ai file salvati. Gli sha256 dei tre FNX-IR tornano.
- Numeri del testo: 4.316.202 confronti e 4.398 saltati (somma dei 5 semi), 5,2 e 36 volte, 63% e 52%, 76.188 e 4.399 copie, 45%
  dei contatori, 698 bit.
- t_x, con `matrice_otto.sh`: caso pesante 6,38 e 6,14 µs; lr10 com'è con VCPL 31.918: 0,19-0,25 a 250 MHz.
- **833 somme in fila:** esatto (`debug_sa_stall_ctr` 833, `debug_va_stall_ctr` 437; senza i due contatori il massimo è 2).
  `debug_any_stall_ctr` compare una volta sola nel Verilog: nessuno lo usa.
- **`togli_morti.py`:** 3x3 intero contro 3x3 senza stato morto, 6 stati a caso × 15 cicli: 81.282 confronti, 0 diversi. Questa prova
  nel lavoro non c'è: conviene salvarla.
- `uguali_strade.py`, 5 giri: 71.948 confronti, 0 diversi; con il guasto 777 ne trova 1. Le 60 memorie sciolte sono banchi dei
  registri, code dei router e code della cache L2.
- Parola "axi": 0 in tutti i 1.568 file. Canale B, `valid` fisso a 0: `TLBToNoC.sv` r. 92
  (`nif_slave`) e `TLSlaveToNoC_2.sv` r. 144 (`nif_slave_2`).
- La prova con i guasti è più sensibile di quanto dice il 3 su 8: con guasti davvero a caso e uno stato nuovo a ogni passo ne ho visti
  8 su 13 in 20 passi e 9 su 12 in 100 (solo interprete; campione piccolo).

## Aperti

- Tabella del §4, 266 core, 64 core, altri semi: da rivedere a corse finite.
- "I VCPL di `luce-giro4` sono probabilmente troppo alti" (§2): non c'è una misura. Si può provare qui compilando il 3x3
  nuovo a k 256 su 1 FPGA; non l'ho fatto per il limite di memoria e di tempo.
- Non rifatti, letti solo nei file salvati: conversione, divisioni, compilazioni, corse contro Verilator, `prova_pezzi.sh`.

## Passi della skill

| Passo | Fatto o saltato |
| --- | --- |
| Avvio, telemetria, registri `gstack-review-log`, impostazioni | Saltati (impostazioni e telemetria) |
| 0-1 Base e diff | Fatto: `057b2e53~1..HEAD`, 45 file, 1.673 righe |
| 1.5 Piano e scope | Fatto a mano sul punto A3 di `N4-MEMORIA.md`: nessun lavoro fuori tema |
| 2 Lista di controllo, 2.5 commenti di bot | Lista letta e applicata; 2.5 saltato (niente PR) |
| 3.4 Coda delle versioni, slop scan, apprendimenti | Saltati (niente PR, niente impostazioni) |
| 3.5 Controllo dei gate, termini vietati | Fatto: 11 elencati, 11 letti, tutti in file nuovi, nessun gate allentato; termini: nessuna lista. Lo strumento ha scritto il suo elenco in `~/.gstack` |
| 4 Revisione critica | Fatta |
| 4.5 Specialisti (`--all-specialists`) | Liste applicate da me una per una, senza sottoagenti: testing (2, 3 e prova di `togli_morti`), reliability e cross-cutting (4-8), maintainability, simplification, performance, security: niente altro. State-machines, api-contract, data-migration, design: non c'è materia |
| 4.7 Prove | Fatte da riga di comando, elencate sopra; browser: non serve |
| 4.8 Casi limite | Fatto da me: rilievo 7. Revisore esterno saltato: lo lancia un'altra sessione |
| 5 Correzioni, 5.8 registro | Saltati (sola lettura) |

Gate edits: none detected (11 listed, 11 read)
