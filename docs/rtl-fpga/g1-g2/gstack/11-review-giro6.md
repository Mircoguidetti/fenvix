# G1-G2 e U5, revisione gstack `review` (full review, `--all-specialists`), giro 6 (22/12/2026)

**Bersagli:** `git diff 3e411760 5921b194 -- lab/rtl-fpga/g1-g2`: correzioni del giro 5 (`genera.py`, `prova_vecchio.sh`,
`chip/bl.v`, `banco/tb_bl.sv`, `banco/tb_scrivi.sv`, `chip/pos.v`, `banco/tb_pico_porte.sv`, `rifai_g12.sh`,
`RISULTATI.md`, `risultati/risultato-rifai.txt`). Poi `git diff 3e411760 5921b194 -- lab/rtl-fpga/g0-u0/u5`: U5,
`prove-d6/rifai.sh` e i testi. Ho letto anche i rapporti del giro 5 (`09-review-giro5.md`,
`10-revisore-esterno-giro5.md`), le prove dell'esterno (`/home/claude/agw/rev-g12-est5`) e la corsa da zero
`/home/claude/agw/g12r7`. Nel checkout (HEAD 94749cf6) `g1-g2`, `u5`, `fase1`, `fase2` e `n5-clock` sono uguali a
5921b194 (`git diff --stat 5921b194 HEAD` vuoto). Non ho cambiato nessun file del repository tranne questo rapporto.

Le mie prove sono in `/home/claude/agw/rev-g12-gstack6/`:
- `src/`: il codice preso con `git archive 5921b194`;
- `vecchio5/`: `g1-g2` preso da 3e411760, il codice di prima, per vedere cosa è cambiato;
- `a472/` e `a3e/`: il convertitore preso da 47210950 e da 3e411760;
- `c/`: i miei chip e banchi; `p/`: le corse; `mut/m4`: un mutante;
- `s/conf.sh`: genera un guscio per ogni chip, costruisce chip e gusci con lo stesso banco in Verilator 5.054 e
  confronta le stampe; `s/conf_v5.sh` fa lo stesso con il codice di prima.

Ho cancellato tutte le cartelle `obj-*`.

**Domande:**
1. I rilievi del giro 5 sono corretti davvero?
2. Le correzioni hanno rotto qualcosa?
3. I numeri dei due RISULTATI tornano?
4. Ci sono errori nuovi?

## Esito: NON PULITO (0 CRITICO, 1 ALTO)

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 1 (A1) |
| MEDIO | 1 (M1) |
| BASSO | 2 (B1, B2) |

In breve:
- I quattro rilievi del giro 5 sono corretti: li ho rifatti con i chip e i banchi dell'esterno.
- La correzione A2 del giro 5 (uscita che nel chip cambia con `=`) copre solo la forma `always @(posedge clk) q = ...`.
  Con `always begin @(posedge clk) q = ...; end`, che il convertitore accetta, il guscio dà ancora valori diversi dal
  chip, in silenzio (A1). Basta anche il banco più comune (`always @(posedge clk) s <= q;`).
- Al contrario, `uscite_bloccanti` riconosce le variabili dal nome. Una variabile locale con lo stesso nome della porta
  fa scrivere la porta con `=` anche dove il chip usa `<=`. Questo è un passo indietro: prima il guscio dava la stessa
  traccia del chip (M1).
- I numeri tornano tutti. Restano due testi (B1, B2).

## Rilievi del giro 5: sono corretti?

| Rilievo | Correzione | Verificato da me |
| --- | --- | --- |
| esterno A1 (ALTO): una scrittura al tempo 0 veniva cancellata | l'`initial` del guscio non riscrive le uscite, controlla che valgano il valore iniziale (`genera.py` r. 291-296, 307) | **Sì.** `c/tb_scrivi0.sv` dell'esterno con `chip/vecchio.v` (`p/s0`): il chip dà 41, 42, 43, 44; il guscio `[0] %Fatal: ... al tempo 0 l'uscita q non vale il valore iniziale del suo registro`. La variante del repository (`+define+TEMPO0`) dà lo stesso in `prova_vecchio.sh` |
| esterno A2 (ALTO): uscita scritta con `=` nel chip, usata come clock | `uscite_bloccanti` (r. 131-187); il guscio la scrive con `=` (r. 299) | **Sì, per la forma `always @(posedge clk) q = ...`.** `c/tb_bl.sv` con `c/bl.v` (`p/bl`): `UGUALI (10 righe)`. La prova 2 dell'esterno, guscio contro guscio (`c/tb_due.sv`, `bl` e `cb` tutti e due come guscio, `p/due`): `UGUALI`. Le altre forme di processo con il fronte non le vede: A1 sotto |
| esterno B1 (BASSO): `assign q2 = q1` e una scrittura da fuori | scritto fra i limiti (RISULTATI r. 112-114) | **Sì**, come scritto (`p/dq`): al tempo 13 il chip dà `q1 40 q2 40`, il guscio `q1 40 q2 01`; poi al fronte del tempo 15 il guscio si ferma |
| esterno B2 (BASSO): messaggio sbagliato con solo costanti | messaggio nuovo (r. 195-196) | **Sì** (`p/solok`): "il FNX-IR non ha un clock: nessun registro (chip combinatorio, o con solo uscite costanti ...)" |
| gstack B1 e B2 (BASSO) | testi (RISULTATI r. 114-116 e 125-135, `tb_pico_porte.sv` r. 2-5, tabella r. 214) | **Sì** |
| consiglio: `chip/pos.v` con le dichiarazioni in un altro ordine | `input [7:0] d;` spostato in cima | **Sì** (`pos-gus: traccia uguale` in `prova_vecchio.sh`) |

## Le correzioni hanno rotto qualcosa?

Le uscite scritte con `=` nel guscio: le ho provate contro il chip, con il codice nuovo e con quello di prima:

| Chip (`c/`) | Banco | Codice nuovo | Codice di prima (3e411760) |
| --- | --- | --- | --- |
| `bl.v` | `tb_corsa.sv` (il banco legge `q` al fronte con `<=` e con `=`) | uguale | uguale |
| `bl.v` | `tb_corsa2.sv` (un filo `w = q ^ ff` letto al fronte, `initial forever @(posedge clk)`, clocking block, `always @(q)`) | uguale | **diverso** (`a` = `ff` invece di `fe`) |
| `bl.v` + `cb.v` | `tb_catena.sv` (l'ingresso del secondo chip è l'uscita del primo, stesso clock) | uguale | **diverso** (`r` = 00 invece di 01) |
| `bl.v` e `k_tmp.v` | `tb_t0.sv` (fronte del clock al tempo 0) | uguale | uguale |

Quindi il passaggio a `=` toglie differenze anche fuori dal caso del clock da un'uscita, e non ne aggiunge, almeno per
le uscite che vede bene.

Le altre forme, una per riga:

| Chip | Che cosa ha | Esito |
| --- | --- | --- |
| `k_ff2.sv` | `always_ff @(posedge clk) q = ...` | vista, uguale |
| `k_sel.v` | `q[3:0] = ...; q[7:4] = ...` | vista, uguale |
| `k_selp.v` | `q[i] = ...` con `i` variabile | vista, uguale |
| `k_gen.v` | dentro un `generate if` | vista, uguale |
| `k_tmp.v` | variabile temporanea `t = ...; q <= t;` | giusto: `[]`, uguale |
| `k_task.v` | un task che scrive la porta | il convertitore si ferma con un messaggio (Q5) |
| `k_pos.v`, `k_nome.v` | l'uscita di un'istanza, collegata per posizione o per nome | il convertitore si ferma con un messaggio (Q5) |
| `k_netdecl.v` | `wire q = r` | il convertitore si ferma con un messaggio (Q5) |
| `k_misto.v` | un bit con `=` e gli altri con `<=` | il convertitore si ferma con un messaggio (Q5) |
| `k_ev.v`, `k_ev2.v` | `always begin @(posedge clk) q = ...; end` | non vista: valori sbagliati in silenzio (**A1**) |
| `k_forever.v` | `initial forever @(posedge clk) q = ...` | non vista: valori sbagliati in silenzio (**A1**) |
| `k_ombra.v` | una variabile locale `q` in un blocco con nome, con la porta scritta con `<=` | vista per sbaglio: valori sbagliati in silenzio (**M1**) |

**Fermate per sbaglio dell'`initial` nuovo.** Non ne ho trovate. Sono andati come il chip: tutti i banchi sopra,
`tb_t0.sv` (fronte al tempo 0), `prova_vecchio.sh` intero (3.000 cicli, uscita 0, `p/pv`), uscite `[0:7]` e `signed`
(`vecchio`, `tipi`), due uscite dallo stesso registro (`dq`, fino alla scrittura).

**Le prove prendono un passo indietro?**
- Mutante `mut/m4`: tutte le uscite scritte con `=`. `prova_vecchio.sh` esce con 1, perché `bl-intervalli` diventa
  uguale.
- Il guscio che riscrive le uscite al tempo 0 (A1 del giro 5) lo prende `scrivi0-gus`.
- `uscite_bloccanti` vuota la prende `bl-gus`.

**Gate:** `gstack-gate-diff 3e411760` dà `listed=4 eligible=2 inspected=2 unread=0`, tutte righe di `fase3`, nessuna in
`g1-g2` o `u5`. A mano, due controlli cambiati:
- In `prova_vecchio.sh`, `senza-inizio` "deve dare una traccia diversa" diventa "si deve fermare al tempo 0 con il
  messaggio". Non è più largo: un guscio senza valore iniziale ora si ferma davvero, e `vecchio-gus` controlla ancora
  la riga del tempo 0.
- In U5, `fpga_ram_varianti3` passa da "si ferma" a "passa con 3 memorie", perché il convertitore è cambiato. L'ho
  verificato: con il convertitore di 47210950 e con quello di 3e411760 passa con `3 memorie` (`p/u5-472`, `p/u5-3e`).
  Quindi a 3e411760 la vecchia attesa era già sbagliata.

`Gate edits: none detected in g1-g2 e u5 (4 listed, 2 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16;
unlisted idioms: cpp)`.

## I numeri tornano?

**G1-G2:**
- `risultati/risultato-rifai.txt` è uguale a `g12r7/risultato.txt` (`diff` vuoto).
- Ho rifatto `prova_vecchio.sh` dal codice di 5921b194 (3.000 cicli, uscita 0): il testo è uguale alla sezione del
  file, tolti i percorsi.
- Tempi: 379 + 379 + 50 + 82 + 42 + 39 + 137 + 768 = 1.876 s. `g12r7/risultato.txt` è delle 17:00:37, quindi la corsa è
  partita alle 16:29:21, come scritto ("16:29-17:00 UTC"). `rifai_g12.sh` r. 5 ha lo stesso numero.
- Le righe nuove di RISULTATI sono uguali al file: `bl` riga 4 `4 04 06 06`, `bl-intervalli` diverso dalla riga 1,
  `scrivi0` 41/42 e fermata, `senza-inizio` fermato, PicoRV32 "uscite che cambiano con =: []". L'ultima l'ho
  controllata anche a mano: in `picorv32.v` le uscite scritte con `=` sono solo `mem_la_wdata`, `mem_la_wstrb` (in
  `always @*`, sono G3) e le `rvfi_*` (solo con `RISCV_FORMAL`).
- Tempo totale: B1.

**U5:** ho rifatto `prove-d6/rifai.sh` dal codice di 5921b194: uscita 0, uguale a `risultati/prove-d6.txt`. Il messaggio
di commit di 47210950 dice proprio quello che riporta il testo. Testi: B2.

## Rilievi nuovi (con la prova)

### A1 (ALTO). Uscita scritta con `=` in un processo che aspetta il fronte con `@(posedge clk)` dentro il corpo: `uscite_bloccanti` non la vede, e il guscio dà valori diversi dal chip, in silenzio

**Dove:** `genera.py` r. 148-152. Il fronte si cerca solo in `sentreep` dell'`ALWAYS`:
```
        if t == 'ALWAYS':
            fronte = any(si.get('edgeType') in ('POS', 'NEG', 'BOTH')
                         for st in ([n['sentreep']] if isinstance(n.get('sentreep'), dict) else n.get('sentreep') or [])
```
In `always begin @(posedge clk); q = ...; end` l'`ALWAYS` non ha `sentreep`. Nell'albero di Verilator il fronte sta in
un `EVENTCONTROL` dentro `stmtsp` (`ALWAYS` → `EVENTCONTROL` → `SENTREE` → `SENITEM POS`; l'ho stampato da
`--json-only` di `c/k_ev.v`). Quindi `a_fronte` resta falso, l'`ASSIGN` non conta e la r. 299 scrive `q <= fnx_t_q`.
Con `initial forever @(posedge clk)` succede lo stesso: lì c'è `INITIAL` e non `ALWAYS`.

**Prova:** chip `c/k_ev.v`:
```
module bl(clk, q); input clk; output [7:0] q; reg [7:0] q = 8'h00;
  always begin @(posedge clk); q = q + 8'd1; end
endmodule
```
Il convertitore lo accetta, e `genera.py` dice "uscite che cambiano con = nel chip (e nel guscio): []". Corse, guscio
sempre con uscita 0 e nessun messaggio:

| Banco | Chip | Guscio | Corsa |
| --- | --- | --- | --- |
| `c/tb_blv.sv` (`banco/tb_bl.sv` del repository con `$display`) | `1 01 00 00`, `3 03 06 06`, `5 05 0c 0c` | `1 01 03 03`, `3 03 09 09`, `5 05 0f 0f` | `p/k_ev` |
| `c/tb_corsa.sv` (`always @(posedge clk) s <= q;`) | `1 01 01 01`, `2 02 02 02` | `1 01 00 00`, `2 02 01 01` | `p/k_ev-corsa` |

Danno lo stesso: `c/k_ev2.v` (`always begin : passo @(posedge clk) q = ...; end`) e `c/k_forever.v`
(`initial forever @(posedge clk) q = ...`), in `p/k_ev2`, `p/k_forever` e `p/k_forever-corsa`. Il valore di `q` è
giusto (il motore va bene). Cambia il punto del passo in cui `q` cambia, come nell'A2 del giro 5.

**Perché ALTO:**
- Dà valori sbagliati in silenzio, con un chip in Verilog legale che il convertitore accetta.
- Con `tb_blv.sv` il chip è deterministico per lo standard: `q` cambia nella regione attiva, e chi si sveglia su
  `posedge q[0]` legge `d` prima della NBA. È lo stesso ragionamento dell'A2 del giro 5, che era ALTO.
- RISULTATI r. 118-123 dice che le uscite che nel chip cambiano "con `=` in un always con il fronte" sono scritte con
  `=`. Fra i casi non coperti nomina solo `--fnx` e le espressioni. Ma anche `always begin @(posedge clk) ... end` è un
  always con il fronte.
- Non è un passo indietro: con 3e411760 era già diverso (`p/k_ev-v5`). È la correzione A2 che resta a metà.

**Correzione:** in `dentro`, contare come "a fronte" anche le istruzioni che vengono dopo un `EVENTCONTROL` con un
`SENITEM` `POS`/`NEG`/`BOTH`, dentro `ALWAYS` e `INITIAL`. Oppure fermarsi con un messaggio quando un'uscita è scritta
con `=` in un processo senza lista di sensibilità. Poi aggiungere una prova con `k_ev.v` e `tb_bl.sv` in
`prova_vecchio.sh`.

### M1 (MEDIO). `uscite_bloccanti` riconosce le variabili dal nome: una variabile locale con lo stesso nome della porta fa scrivere la porta con `=`, anche se nel chip cambia con `<=` (passo indietro)

**Dove:** `genera.py` r. 126 e 179. `_lato_sinistro` restituisce `{n.get('name')}`, e `cambia_con_uguale` confronta il
nome. Lo scope non conta. Eppure il `VARREF` ha `varp`, l'indirizzo della `VAR` vera. In `--json-only` di
`c/k_ombra.v`, la porta è `VAR (I)` e la variabile locale `VAR (Z)`. Le scritture della locale hanno `varp: (Z)`,
quella della porta `varp: (I)`.

**Prova:** chip `c/k_ombra.v`:
```
always @(posedge clk) begin : b  reg [7:0] q;  q = s + 8'd2;  s <= q;  end
always @(posedge clk) q <= q + 8'd1;     // la porta q, con <=
```
`genera.py` dà "uscite che cambiano con =: ['q']". Corse:
- Banco `c/tb_corsa.sv` (`always @(posedge clk) s <= q;`, il banco più comune), `p/k_ombra-corsa`:
  - chip `1 01 00 00`, `2 02 01 01`;
  - guscio `1 01 01 00`, `2 02 02 01`; uscita 0, nessun messaggio.

  Qui il chip è deterministico per lo standard: la porta cambia nella NBA, e chi la legge nella regione attiva vede
  sempre il valore vecchio.
- Banco `c/tb_blv.sv`, `p/k_ombra`: anche qui diverso.
- Con il codice di 3e411760 (`s/conf_v5.sh`, `p/k_ombra-corsa-v5`): `UGUALI (8 righe)`. Quindi è un passo indietro
  delle correzioni del giro 5.

**Perché MEDIO e non ALTO:** i valori sono sbagliati in silenzio, ma serve una variabile locale che nasconde una porta
con lo stesso nome. È legale, ma molto raro nel codice vero, e Verilator la segnala con `-Wall`:
`%Warning-VARHIDDEN: c/k_ombra.v:4:15: Declaration of signal hides declaration in upper scope: 'q'`.

**Correzione:** confrontare `varp` con l'`addr` della `VAR` della porta, invece del nome (`_lato_sinistro` restituisce
`varp`; in `cambia_con_uguale` `var` diventa l'indirizzo). Poi una prova con `k_ombra.v`.

### B1 (BASSO). G1-G2 RISULTATI, "Tempo": il totale è sbagliato e la frase si contraddice

**Dove:** `RISULTATI.md` r. 299-301: "circa 8 h 45 min, l'80% della stima bassa (8,75 h su 11 h): dentro la stima, poco
sotto".

**Prova:** le voci scritte nello stesso paragrafo sommano a 8 h 33 min:

| Voce | Minuti |
| --- | --- |
| prima versione, mio | 105 |
| prima versione, macchina | 60 |
| giro 1, mio | 90 |
| giro 1, corsa da zero | 30 |
| giro 2 | 75 |
| giro 3 (13:00-13:45) | 45 |
| giro 4 (14:30-15:35) | 65 |
| giro 5 (16:22-17:05) | 43 |
| **Totale** | **513 = 8 h 33 min** |

Questo fa il 78% di 11 h. Il giro 5 sopra (`09-review-giro5.md`) aveva verificato 7 h 50 fino al giro 4, e 7 h 50 +
43 min = 8 h 33. In più 8,55 h è sotto la forchetta 11-17 h, quindi non è "dentro la stima". Prima il testo diceva
"meno della stima".

**Perché BASSO:** nessun numero di prova cambia. La conclusione (G1-G2 è costato meno della stima) resta.

**Correzione:** "circa 8 h 30 min, il 78% della stima bassa: meno della stima".

### B2 (BASSO). U5 RISULTATI: dopo la correzione del conteggio, gli ostacoli che restano per la MMU sono contati in due modi diversi

**Dove:** `u5/banchi/RISULTATI.md`.
- r. 133-134, il testo nuovo: "restano gli altri due ostacoli scritti sotto (clock da `gated_clk_cell` e uscite alla
  Verilog-1995, D6)".
- r. 52-54 e r. 151-154 elencano dopo il conteggio tre ostacoli: i due D6 e il reset non costante S8c-bis.
- r. 151-152 dice ancora "per la MMU servono almeno quattro cose nel convertitore di N5 ... il conteggio delle memorie
  (sopra)", ma il conteggio è già corretto.

**Prova:** le righe citate (lette in `src/lab/rtl-fpga/g0-u0/u5/banchi/RISULTATI.md` da 5921b194). Inoltre:
- `p/u5-472/riassunto.txt`: con il convertitore di 47210950 `fpga_ram_varianti3` dà `3 memorie`, quindi il conteggio è
  davvero corretto.
- `git log -1 --format=%ci 47210950` dà `2026-12-22 13:28:59 +0000`: il primo pomeriggio, non "il 22/12 sera" come
  scrivono RICOGNIZIONE r. 34, RISULTATI r. 53 e r. 130.

**Perché BASSO:** è solo testo. Nessun numero di prova cambia, e la lista "Cosa serve dopo" ha ancora S8c-bis.

**Correzione:** "restano tre ostacoli (due D6 e S8c-bis)"; r. 151-152 "almeno tre cose", senza il conteggio;
"22/12 pomeriggio".

## Consigli (non sono rilievi)

- RISULTATI r. 119-121 presenta come coperte "una variabile collegata con `assign`" e "l'uscita di un'istanza
  collegata alla porta". Il convertitore di oggi le ferma prima, con un messaggio (Q5: `k_netdecl.v`, `k_pos.v`,
  `k_nome.v`). Quel codice di `uscite_bloccanti` (`alias`, `celle`) oggi non si raggiunge e nessuna prova lo esercita.
  Basta scriverlo.
- RISULTATI r. 282-283 dice "cambiano solo le righe nuove di `prova_vecchio` ... e la riga 'uscite che cambiano con ='".
  Cambia anche la riga `vecchio-senza-inizio` (diff fra `g12r6/riassunto.txt` e `g12r7/risultato.txt`), che è spiegata
  più sopra (r. 194-196).
- RISULTATI r. 273 cita una "regola del progetto del 22/12: con un rilievo alto si corregge e si rifà il giro". Non la
  trovo scritta né in `CLAUDE.md` né in `docs/memos` (grep). Se è una decisione di Mirko, va scritta dove si legge.
- `prova_vecchio.sh` accetta per `scrivi0-gus` tutti e due i messaggi, quello del tempo 0 e quello del primo fronte.
  Va bene, perché l'ordine fra gli `initial` non è fisso; RISULTATI però dice "si ferma al tempo 0", che è quello
  misurato con Verilator.
- Il consiglio del giro 5 su m3 (un `force`/`release` fra due fronti in `tb_pos.sv`) non è stato fatto. Resta un
  consiglio.

## Come ho seguito la skill

`gstack` (router), poi `review`. Ho letto `review/SKILL.md`, `sections/full-workflow.md` e l'elenco attivo stampato da
`gstack-review-precision select`.

- **Passo 0-1:**
  - `gstack-skill-start --skill review`: la domanda sulla telemetria non l'ho fatta (sono un agente senza utente,
    resta `off`).
  - `gstack-review-log --start review` e `--start edge-case-audit`.
  - `gstack-review-precision select --diff-base 3e411760 --all-specialists` ha dato: `REVIEW_MODE: multi-agent`,
    `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
    testing, maintainability, simplification, cross-cutting.`
  - Questo agente non ha uno strumento per lanciare altri agenti, quindi gli specialisti li ho applicati io sui file dei
    bersagli:
    - data-migration, design, state-machines: non applicabili;
    - api-contract: il contratto "uscite con `=` come nel chip" (A1, M1) e il valore di ritorno nuovo di
      `porte_da_verilog` (una tupla): nessun altro chiamante nel repository (grep);
    - testing: il mutante m4 e le prove nuove;
    - security: nessun `shell=True`; i testi nuovi di `$fatal` usano solo nomi di porta già controllati;
    - performance: `uscite_bloccanti` visita l'albero una volta, non costa niente;
    - maintainability: il codice `alias` e `celle` che oggi non si raggiunge (consiglio);
    - simplification: niente;
    - cross-cutting ed edge-case (inline, con la lente "defensive-security and chaos engineer"): la ricerca qui sopra.
- **Passo 3.5:** gate scan sopra; parole vietate `none`; `gstack-approval-classes` non disponibile (nessuna
  `origin/3e411760`); slop scan non disponibile.
- **Passo 3.6:** un apprendimento precedente, quello sul segno delle porte: le prove `signed` e `[0:7]` sono state
  rifatte con `prova_vecchio.sh`.
- **Passo 4.7 (QA funzionale):** le corse in `p/`.
- **Passo 4.8:** `CODEX_MODE: not_installed`, quindi nessun revisore esterno dentro la skill. Il revisore esterno lo
  lancia il chiamante, a parte.
- **Calibrazione:** A1 è `CRITICAL` nella scala di gstack (un difetto provato che dà valori sbagliati).
  `gstack-review-precision gate --read-only --diff-base 3e411760` lo conferma: `[CRITICAL] (confidence: 9/10,
  blocking: yes) lab/rtl-fpga/g1-g2/genera.py:148`. Nella scala del progetto è ALTO: valori sbagliati in silenzio,
  nello stesso caso dell'A2 del giro 5. M1, B1 e B2 sono INFORMATIONAL nella scala di gstack.
- **Passo 5.8:** `gstack-review-log` chiuso con `issues_found`, `completed: true`.
- **Passo 5:** nessuna correzione, perché la revisione è di sola lettura, come chiesto.

`Pre-Landing Review: 4 issues (1 critical, 3 informational)`.
