# gstack `review`, P3-P7 (correzione dopo il giro 7), giro 8 (22/12/2026)

Bersaglio: commit `6a70ec81` rispetto a `08145520` (ramo `claude/agenti`): `lab/rtl-fpga/fase3/banco/test_n1.py`,
`lab/rtl-fpga/fase3/banco/test_guasti_rtl.py`, `docs/rtl-fpga/fase3/CL-bozza.md`,
`docs/rtl-fpga/fase3/P3-P7-core-rtl.md` (più i due rapporti del giro 7). RTL letto: `fnx_macchina.sv` per intero,
la porta e il buffer degli XSEND di `fnx_core.sv`; banco: `banco.cpp` (`tick`, `scrivi`, `leggi`,
`br_comando_in_corsa`), `rtl.py`. RTL, `banco.cpp` e `rtl.py` non cambiano nel bersaglio
(`git diff --stat 08145520 6a70ec81 -- lab/rtl-fpga/fase3` dà solo `test_n1.py` e `test_guasti_rtl.py`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, questa macchina, Verilator 5.054, 4 core, 22/12; copia, programmi e log in
  `/tmp/gstack-p8-giro8/`; un altro revisore girava in parallelo, carico medio 5-11):**
  - lettura riga per riga del diff dei 4 file, contro il RTL, contro il contratto di `CL-bozza.md` e contro i rilievi
    dei due rapporti del giro 7;
  - prove su una copia del commit (`git archive 6a70ec81` in `/tmp/gstack-p8-giro8/repo`, librerie in cartelle
    temporanee, mai in `banco/costruito/` del repo): `test_n1.py` **10 prove passate** (`log/n1.log`);
    `test_guasti_rtl.py` intero in 3 processi (`log/guasti_0.log`, `_1`, `_2`): **35 + 35 + 34 = 104 presi, 0 non presi**, nessuno preso per `RuntimeError`, bit 4 acceso ("errori 0b10000"), stessi nomi e stessi messaggi dei log dell'autore (`diff` vuoto), in 5.648 + 5.584 + 5.605 s con la macchina carica;
  - `GUASTI` ha 104 voci e `test_n1` 10 funzioni `prova_` (contate da Python); i log dell'autore
    (`/tmp/giro8/`): 35 + 35 + 34 presi, 0 non presi, 2.092 + 2.055 + 2.056 s, "test_n1: 10 prove passate";
  - 24 guasti miei (`prog/guasti_miei.py`: le `prepara` e `prove` di `test_guasti_rtl.py`; modo `n1` = le 10 prove
    di `test_n1.py`, modo `pieno` = `prove(40)`, cioè 40 programmi 3 × 3, i 4 larghi e tutto `test_n1.py`; prima
    riga "senza guasti: tutte le prove passano" in ogni corsa): i 12 guasti non presi del giro 7 (13 nei due
    rapporti: x1 dell'esterno è il C del gstack), 6 controlli miei (x9-x12, S1, S2), i 3 guasti cambiati dal commit
    e 3 nuovi (P1-P3) (`log/miei_n1.log`, `miei_pieno.log`, `miei_n1_0814.log`, `miei_n1_02f4.log`,
    `miei_n1_S.log`);
  - le stesse prove con il `test_n1.py` dei due commit prima (`08145520` e `02f4dd1a`, copie in
    `repo/lab/rtl-fpga/fase3/banco_vecchio_*`), per vedere cosa la correzione ha aggiunto e cosa ha tolto;
  - per i 3 guasti nuovi non presi, una prova piccola (`prog/prova_contratto.py`, catture QA 001-004 in
    `/tmp/gstack-p8-giro8/qa/`): sul commit dà il valore del contratto, con ogni guasto no (e solo il suo).
- **NON verificato:** le prove a caso (`test_caso.py`), `test_dirette.py` e i chip (`prova_v2.py`): il commit non
  tocca nessun file che usano (`test_n1` lo importa solo `test_guasti_rtl.py`), quindi vale il giro 4; sintesi e FPGA
  vera (nessuno può oggi). I miei tempi non dicono niente sui tempi del documento (macchina carica).

## Skill e revisore

- Skill: gstack `review` (`~/.claude/skills/gstack/review/SKILL.md` **v1.0.0**, gstack 1.113.1.0, preambolo
  `45dd687aefbf`), modalità "full review" con `--all-specialists`, letta ed eseguita per intero: SKILL.md, preambolo,
  `plan-completion.md`, `full-workflow.md`, `checklist.md`, `review-army.md`, `references/specialist-dispatch.md`,
  `edge-case-audit.md`, `shared-code-reuse.md`, le liste di tutti gli specialisti (`testing`, `state-machines`,
  `maintainability`, `simplification`, `cross-cutting`, `security`, `api-contract`, `data-migration`,
  `performance`, `design-checklist.md`), QA `exploratory.md`, `scope.md`, `system-functional.md`.
- Chi: un'istanza di Claude (Opus 5.5) che ha ricevuto i file e le domande del compito. Nessun file del repo cambiato
  tranne questo rapporto; niente commit né push.
- **Specialisti non lanciati come agenti separati:** in questa sessione non c'è lo strumento Agent. Lo strumento della
  skill dice "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
  testing, maintainability, simplification, cross-cutting." (`gstack-review-precision select --all-specialists`); li
  ho fatti io, uno per uno, nello stesso filo (tabella in fondo). Anche la verifica dei casi limite (Step 4.8) è nello
  stesso filo. Codex non è installato (`command -v codex`: niente): la seconda voce della skill manca; il revisore
  esterno lo lancia chi mi ha lanciato.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO** provati.

La correzione chiude i rilievi del giro 7: tutti i guasti non presi dei due rapporti del giro 7 (12 diversi) ora sono presi,
dalla riga che il rilievo chiedeva. Il RTL è giusto in tutti i casi (cattura 001). Restano tre cose piccole: la
parola del programma scritta in preparazione è nella frase "senza effetto ... valore giusto riletto", ma il valore
non lo guarda nessuna prova (BASSO 1); "avvio con qualsiasi valore scritto" è nuovo nel contratto e non lo prova
niente (BASSO 2); il controllo del buffer degli XSEND dopo le scritture nei posti "—" ora confronta con un valore
letto dopo le scritture della tabella, e così ha perso un guasto che la prova di prima prendeva (BASSO 3, l'unica cosa
che la correzione ha rotto).

## Domanda 1: la correzione chiude i rilievi del giro 7? Sì

| Rilievo del giro 7 | Guasto del rapporto | Mia corsa, `test_n1.py` del commit (`log/miei_n1.log`) |
| --- | --- | --- |
| gstack B1, esterno B1: durata e conto per VCPL, errori, core | E1, E2, E3, E4 (gstack); x5, x6, x7 (esterno) | tutti presi da `('scrittura a motore non fermo: durata', ...)` (r. 302): E1 `0x80000000, 8, 52, 47`; E2 `0x80000003, 8, 52, 47`; E3 `0x6c2, 8, 52, 47`; E4 `0x80000000, 8, 13, 47`; x5 `0x80000000, 8, 45, 47`; x6 `0x80000003, 8, 45, 47`; x7 `0x6c2, 8, 45, 47` |
| gstack B2: ciclo in preparazione dopo un Vcycle con VCPL 0 | A | preso: `('ciclo in preparazione dopo un Vcycle con VCPL 0', 4294967295, 0, 0)` (r. 330) |
| gstack B3, esterno B2: registri 6-15 | C (= x1, reg. 9 letto VCPL), x2 (scrittura in 9 che scrive il ciclo); miei x9 (reg. 12), x10 (reg. 11 letto ciclo) | C `('... valore', '0x80000009', 8, 40)`; x2 `('... durata', '0x80000009', 8, 45, 47)`; x9 `('... durata', '0x8000000c', 8, 52, 47)`; x10 `('... valore', '0x8000000b', 8, 5)` |
| esterno B3: posti "—" a motore fermo, VCPL e voci del buffer | x8 (scrittura nel ciclo a motore fermo che cambia VCPL), x4 (scrittura in 4.097 che scrive la voce 1) | x8 `scrittura a motore fermo in un posto senza scrittura` (r. 313); x4 preso (r. 350; con il `test_n1.py` di `08145520`: **non preso**, `miei_n1_0814.log`) |
| esterno B4: 3 guasti "scritti in corsa" senza `occupato` | i 3 guasti cambiati | presi dalla riga nuova (`durata` 45 e 13, `Vcycle fatti`); con il `test_n1.py` di `02f4dd1a`, prima della prova in corsa: **tutti e tre non presi** (`miei_n1_02f4.log`): ora li prende solo la prova nuova, come dice `P3-P7` r. 166 |
| esterno, note: regola 3 e `avvio` | | regola 3: vero (`fnx_core.sv` r. 293 `if (prep_inizio) xn <= '0;`; il resto che si azzera a `prep_inizio`, r. 101-103, è la lettura del programma, non stato dell'host). `avvio`: il testo è vero sul RTL (`fnx_macchina.sv` r. 58 non guarda `h_wd`), ma nessuna prova lo prova (BASSO 2) |

## Domanda 2: la correzione ha rotto qualcosa? Una cosa piccola (BASSO 3); il resto è giusto e per il motivo giusto

- `test_n1.py` sulla copia del commit: **10 prove passate**. `test_guasti_rtl.py` intero sulla copia:
  **104 presi, 0 non presi** (`log/guasti_*.log`, stessi messaggi dei log dell'autore).
- **I due guasti nuovi provano quello che dicono, dalla riga giusta:** "registro 9 della macchina letto come VCPL"
  preso da `('scrittura a motore non fermo: valore', '0x80000009', 8, 40)` (il valore letto è VCPL, 40); "ciclo letto
  in preparazione come VCPL − 1" preso da `('ciclo in preparazione dopo un Vcycle con VCPL 0', 4294967295, 0, 0)`
  (0 − 1 su 32 bit), cioè dalla riga nuova r. 330; prima di quella riga il guasto non si vede, perché lì VCPL − 1 e
  "l'ultimo del Vcycle prima" danno lo stesso numero. Log dell'autore e mio uguali.
- **I tre guasti cambiati** ora agiscono solo a motore non fermo (`&& occupato`) e li prende la riga nuova
  (durata 45 e 13 contro 47, Vcycle fatti), non più il controllo a motore fermo: tabella sopra, riga "esterno B4".
- **I casi nuovi del giro di r. 294-306 sono giusti:** sul commit passano tutti con `dl == base` (47); il conto
  dei cicli è quello del giro 7 (V + 7 qualunque sia `quando`, purché scrittura e lettura cadano prima della fine).
  Con `quando` 1 scrittura e lettura cadono ai fronti 3 e 4, ancora in preparazione (`prep_fine` al fronte 5,
  `fnx_macchina.sv` r. 62). I valori attesi: VCPL V (non scritto), errori 1 (il solo bit 0, perché gli errori sono
  spenti alla fine di ogni giro, r. 306), 6-15 e `avvio` 0 (`default`, r. 141).
- **Il blocco "a motore fermo" (r. 308-313)** ora rilegge VCPL, stato, ciclo, errori, Vcycle fatti e 6-15 dopo 13
  scritture di 123: più stretto di prima. I miei S1 e S2 (stato e ciclo scritti a motore fermo: le versioni che la
  lista non ha più dopo il cambio dei tre guasti) sono presi da `scrittura a motore fermo in un posto senza
  scrittura` (`log/miei_n1_S.log`).
- **Cosa ha rotto (BASSO 3):** il blocco del buffer degli XSEND (r. 344-350) legge `prima` *dopo* le 32 scritture
  della tabella (r. 344-345); prima del commit si confrontava la voce 4.096 con `letti[0]`, letta prima di quelle
  scritture. Un guasto in cui una scrittura della tabella sporca il buffer lo prendeva la prova di prima e non quella
  nuova (rilievo sotto).
- `GATE_SUMMARY` (`gstack-gate-diff 08145520`: `listed=6 eligible=4 inspected=4 unread=0`): 5 hunk del bersaglio
  elencati, 3 letti (quelli che tolgono righe), nessuna etichetta RH.
  `[c73b41c630c9]` (i 3 guasti con `occupato`): giustificato dal BASSO 4 esterno del giro 7, e la prova a motore
  fermo resta (S1, S2 presi). `[248e23e307c3]` (il giro e il blocco a motore fermo): più stretto. `[0c4c072f12fd]`
  (lettura nuova del ciclo in preparazione): aggiunta. `[4aa9cd75f864]` (blocco del buffer): **più largo per un tipo
  di guasto** (BASSO 3). `[b765e97090e9]` (i 2 guasti nuovi): elencato, aggiunto. L'altro hunk letto
  (`fase3a/a2/prova_misura.py`, RH-13 e RH-16) è di un altro thread, fuori dal bersaglio.

## Domanda 3: le frasi e i numeri cambiati sono veri? I numeri sì; due frasi dicono più di quello che è provato

| Voce | Documento | Mio |
| --- | --- | --- |
| `test_n1` | 10 prove | 10 funzioni `prova_`; 10 passate sulla copia e in `/tmp/giro8/n1.log` |
| guasti | 104 guasti, 104 presi, 2.092 + 2.055 + 2.056 s (`P3-P7` r. 61) | 104 voci (102 + 2 nel diff); log dell'autore 35 + 35 + 34 presi, 0 non presi, (2092 s), (2055 s), (2056 s); mia corsa: **104 presi, 0 non presi** (`log/guasti_*.log`, stessi messaggi dei log dell'autore) |
| "dopo il giro 7 (`/tmp/giro8/`: `test_n1.py` 10/10, guasti 104/104)" (`P3-P7` r. 127) | | vero (log sopra) |
| giro 7 nella tabella (`P3-P7` r. 102) | 0/0/0/3 e 0/0/0/4, PULITO | uguale ai due rapporti del giro 7 |
| `P3-P7` r. 162: "durata, conto e valore controllati anche per VCPL (preparazione e corsa), errori, un registro di un core, una parola di programma" | | durata e conto sì, per tutti; **valore no per il registro di un core e la parola del programma** (`QUALSIASI`, r. 293, 304): per il registro lo guarda `prova_comando_in_corsa` (r. 113, `quando` 1, 3, 10), per la parola del programma nessuna prova (BASSO 1) |
| `P3-P7` r. 163-166 | | veri (tabella della domanda 1) |
| `P3-P7` r. 167 (note: "testo") | | vero: è scritto che sono solo testo |
| `CL-bozza` r. 23, regola 1 (riga riscritta) | | elenco giusto, caso per caso, con la lista `casi` di r. 294-297; **"senza effetto ... valore giusto riletto dove il contratto lo dà" per la parola del programma in preparazione: il contratto dà quel valore (r. 50, lettura 64 bit a motore fermo), la prova non lo guarda** (BASSO 1) |
| `CL-bozza` r. 56: `avvio` "(con qualsiasi valore scritto)", lettura 0 | | lettura 0: provata (r. 295, `x == 0` in corsa e in preparazione; il guasto "registri 6-15 della macchina letti non 0" è preso proprio lì, `'0x80000001', 8, 40`); **"qualsiasi valore": nessuna prova** (BASSO 2) |
| `CL-bozza` r. 71, regola 3 | | vero (domanda 1); provato dal guasto "buffer XSEND non azzerato" (preso) |

Ogni riga della tabella "riga per riga" di `CL-bozza.md` (r. 15-27), con la prova che nomina:

| Riga | Controllata per quello che dice? |
| --- | --- |
| registri {C, V}, due parti, riporto | sì (`prova_scrivi_e_rileggi` r. 50-53: 0-1.791 e 1.792-2.047, valori a 17 bit; lettura a ogni Vcycle) |
| memoria, programma 64 bit, tabella, lunghezza | sì (r. 54-71) |
| numero e voci del buffer, in ordine | sì (r. 339-341, `prova_buffer_xsend_pieno`); ma vedi BASSO 3 per "le voci non cambiano" |
| VCPL, avvio, stato, ciclo, Vcycle fatti (anche dopo il reset, dopo VCPL 0, in preparazione) | sì, tranne la parte nuova della riga 56 del contratto, "con qualsiasi valore scritto" (BASSO 2) |
| posti senza scrittura, a motore fermo senza errore | sì (r. 308-313 e 344-353); la parentesi dice "registro 15" ma la prova fa 6-15 (dice meno, non è falso) |
| errori bit 0, bit 1-3, spegnimento dei soli bit a 1 | sì (r. 114-117, 221, 255-265, 297-306; `prova_errori_della_rete`) |
| regola 1 | sì per durata, conto, bit 0 e i valori elencati; no per il valore della parola del programma (BASSO 1) |
| regole 2-5 | sì (come nel giro 7; il commit non le tocca) |

## Rilievi (provati)

### BASSO 1. Parola del programma scritta in preparazione: "senza effetto" e "valore" scritti, il valore non lo guarda nessuna prova

- Dove: `CL-bozza.md` r. 23: "scritture con il bit 0 e senza effetto (stessa durata del Vcycle di una sola lettura,
  un Vcycle contato, **valore giusto riletto dove il contratto lo dà**) per ... **una parola del programma di un core
  in preparazione**"; `P3-P7-core-rtl.md` r. 162: "durata, conto e **valore** controllati anche per ... un registro di
  un core, **una parola di programma**". Il contratto dà il valore della parola a motore fermo (`CL-bozza.md` r. 50,
  lettura 64 bit).
- Codice della prova: `test_n1.py` r. 296 `(ind(1, 2, 5), 1, QUALSIASI)`, r. 304 `assert giusto is QUALSIASI or ...`:
  per i due casi dei core il valore non si guarda, né quello letto subito (`x`, che il contratto non dà) né quello
  riletto a motore fermo (`y`, che `durata` riceve e butta, r. 290-291). Nessuna altra prova scrive lo spazio 2 a
  motore non fermo (`prova_comando_in_corsa` scrive solo il registro 1.730, spazio 0).
- Prova 1 (guasto P1, `fnx_macchina.sv` r. 56: `wire cmd_core = h_req && !macch && !occupato;` →
  `wire cmd_core = h_req && !macch && (!occupato || (stato == PREP && h_we && h_addr[19:18] == 2'd2));`):

  ```text
  log/miei_n1.log:    NON PRESO P1 parola del programma scritta in preparazione  (None)  [125 s]
  log/miei_pieno.log: NON PRESO P1 parola del programma scritta in preparazione  (None)  [282 s]
  ```

- Prova 2 (catture QA 001 e 002, `prog/prova_contratto.py`: parola 5 del programma del core 1, prima 0, scritta con 7
  un ciclo dopo l'avvio, riletta a motore fermo): commit `"dopo": 0, "errori": 1`; guasto P1 **`"dopo": 7`**,
  `"errori": 1`. Il guasto lascia acceso il bit 0 e la durata uguale, quindi le tre cose che la prova guarda non
  cambiano.
- Perché solo BASSO: il RTL è giusto (cattura 001); nessun programma valido e nessun passo del banco scrive a motore non
  fermo. Ma la frase è nuova in questo commit e dice provato un valore che nessuna prova legge. Per il registro di un
  core lo stesso buco nel giro non conta: il valore lo guarda `prova_comando_in_corsa` (r. 113) e il mio x12 (scrittura
  dei registri in corsa) non cambia niente, perché in corsa il core usa la porta della pipeline (`fnx_core.sv` r.
  263-266).
- Come si sistema: nel giro, per i casi dei core leggere il valore a motore fermo prima di `durata` e confrontarlo con
  `y` (il valore riletto dopo la fine del Vcycle); P1 nella lista. Oppure togliere "una parola di programma" da
  "valore" nelle due frasi.

### BASSO 2. `avvio` "con qualsiasi valore scritto": nuovo nel contratto, nessuna prova

- Dove: `CL-bozza.md` r. 56: "| 1 | avvio di un Vcycle **(con qualsiasi valore scritto)** | 0 | sì |" (nuovo in questo
  commit); r. 9-11: ogni riga "verificata ... e per ogni riga c'è anche almeno un guasto ... che la rompe ed è preso",
  riga r. 18 "VCPL, avvio, ...". `P3-P7` r. 167 dice "testo" (lì è onesto; in `CL-bozza.md` no).
- Codice: ogni scrittura di `avvio` a motore fermo nelle prove e nel banco scrive 1 (`grep -n A_AVVIO`:
  `test_n1.py` r. 120, 152, 248, 324; `test_guasti_rtl.py` r. 222; `banco.cpp` r. 178, 465); r. 282, 295, 318 scrivono
  1 o 7 ma a motore non fermo, dove non deve partire niente.
- Prova 1 (guasto P2, `fnx_macchina.sv` r. 58: `... && !occupato && h_addr[3:0] == 4'd1;` →
  `... && !occupato && h_addr[3:0] == 4'd1 && h_wd == 64'd1;`):

  ```text
  log/miei_n1.log:    NON PRESO P2 avvio solo se il valore scritto e 1  (None)  [116 s]
  log/miei_pieno.log: NON PRESO P2 avvio solo se il valore scritto e 1  (None)  [304 s]
  ```

- Prova 2 (catture 001 e 003: `avvio` scritto con 7 a motore fermo): commit `"stato_subito_dopo": 1,
  "vcycle_fatti": 1`; guasto P2 **`0`, `0`** (il Vcycle non parte).
- Perché solo BASSO: il RTL è giusto (cattura 001) e la regola 2 dice di scrivere 1, che è quello che fa il banco.
  Ma la parentesi è nuova e la sezione in cima dice ogni riga provata.
- Come si sistema: in `prova_porta_della_macchina` partire un Vcycle scrivendo un valore diverso da 1 (per esempio 0 o
  `0xFFFF`) e guardare stato 1 subito dopo e un Vcycle contato; P2 nella lista. Oppure scrivere la parentesi nella
  parte "NON provato" di `CL-bozza.md`.

### BASSO 3. Buffer degli XSEND dopo le scritture nei posti "—": la prova nuova confronta con un valore già sporcabile, e perde un guasto che la prova di prima prendeva

- Dove: `test_n1.py` r. 344-350 (hunk `[4aa9cd75f864]`):

  ```text
  for j in range(32):
      m.scrivi_host(0, ind(0, 3, j), 0x1000 + j)          # r. 344-345: tabella
  voci = [4096 + i for i in (0, 1, 2, 4095)]
  prima = [m.leggi_host(0, ind(0, 3, a)) for a in voci]   # r. 347: letto DOPO la tabella
  ...
  assert ... [m.leggi_host(0, ind(0, 3, a)) for a in voci] == prima
  ```

  Prima del commit (`08145520`): `assert ... and m.leggi_host(0, ind(0, 3, 4096)) == letti[0]`, con `letti` letto a
  r. 340, prima delle scritture della tabella. Ora nessuna riga confronta il buffer dopo la tabella con `letti`.
  Contratto: `CL-bozza.md` r. 54 "voce i del buffer degli XSEND ... in ordine di emissione"; r. 17 della tabella
  "riga per riga".
- Prova 1 (guasto P3, `fnx_core.sv` r. 294, dopo `else if (x_we) begin ... end` una riga in più:
  `else if (h_v && h_we && h_sp == 2'd3 && h_off[17:5] == 0) xb[{{(XB-5){1'b0}}, h_off[4:0]}] <= {16'b0, h_wd[15:0]};`):

  ```text
  log/miei_n1_0814.log (test_n1.py di 08145520): preso     P3 ...  (AssertionError: )  [113 s]
  log/miei_n1.log      (test_n1.py di 6a70ec81): NON PRESO P3 ...  (None)  [115 s]
  log/miei_pieno.log   (prove(40) di 6a70ec81):  NON PRESO P3 ...  (None)  [321 s]
  ```

- Prova 2 (catture 001 e 004: tre XSEND, poi le 32 scritture della tabella): commit voci `0x50111, 0x20222, 0x90333`
  prima e dopo; guasto P3 dopo **`0x1000, 0x1001, 0x1002`**.
- Perché solo BASSO: il RTL è giusto (cattura 001); nel giro normale del banco (regola 2) l'host legge il buffer prima
  di scrivere altro, e la tabella si scrive solo al caricamento. Ma è un controllo che c'era e che la correzione ha
  tolto senza dirlo (Gate Integrity: hunk letto, l'allargamento non è giustificato da niente nel diff; per la skill
  resta una decisione dell'umano, opzione D "lasciato aperto").
- Come si sistema: dopo r. 347 `assert prima[:3] == letti` (o leggere `prima` prima di r. 344); P3 nella lista.

## Note (non rilievi: nessun errore provato)

- Mio x12 (`cmd_core` che lascia passare le scritture dei registri in corsa): non preso, ma non è un guasto: in corsa
  il core scrive i registri solo dalla pipeline (`fnx_core.sv` r. 257 `tu_v = corre`, r. 263-266), quindi il RTL con
  x12 fa lo stesso del commit.
- [ADVISORY] Dopo il cambio dei tre guasti (`&& occupato`), la lista non ha più un guasto per stato e ciclo scritti
  a motore fermo; la prova li prende (S1, S2), ma un guasto così nella lista proteggerebbe le righe r. 311-313.
- [ADVISORY] `CL-bozza.md` r. 19: la parentesi dice "registro 15 della macchina", la prova ora fa 6-15 (r. 311). Dice
  meno di quello che è provato.
- [ADVISORY] Il docstring di `prova_porta_della_macchina` (r. 238-241) non dice del giro "senza effetto", dei posti
  "—" e del ciclo dopo il reset (lo diceva anche il giro 7); non è falso.

## Come è girata la skill

| Passo | Cosa è successo |
| --- | --- |
| Preambolo | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive` (ma sono un sotto-agente senza utente: dove la skill chiede, ho preso la raccomandazione per le sessioni senza utente), `TELEMETRY: off`, nessun blocco di istruzioni. |
| Step 0-1 | Ramo `claude/agenti`. Base = `08145520` (dal compito; `BASE_REFRESH: stale`, base fissata dal compito). `gstack-review-log --start review` e `--start edge-case-audit` fatti. `contributor-mode`: spento (autore non classificabile). `gstack-review-precision select --all-specialists`: confronta con HEAD (`f1735663`), che ha anche lavori di altri thread (5.295 righe, `prType: mixed`); nel bersaglio i 4 file e i 2 rapporti, letti per intero. |
| Step 1.5 | Piano = i rilievi dei due rapporti del giro 7 e il messaggio del commit (nessun file in `docs/designs/`, nessuna PR: "Plan completion audit: not run (no plan is bound ...)", poi le fonti di riserva). PLAN COMPLETION: 7 voci (tabella della domanda 1), 6 DONE (una con un effetto non voluto: BASSO 3), 1 PARTIAL (`avvio` con qualsiasi valore: testo senza prova, BASSO 2). Scope Check: REQUIREMENTS MISSING per quella voce (dalle fonti di riserva: nessuna domanda); `Diff read: full`, 4 file, 12 hunk. Cambi di comportamento non dichiarati: il controllo del buffer più largo (BASSO 3); il RTL non cambia. |
| Step 2 / 2.5 | `checklist.md` (PR type: mixed, tutte le categorie), `specialist-dispatch.md` letti. Nessuna PR: niente commenti di bot. |
| Step 3.5 | Gate scan: `GATE_SUMMARY: listed=6 eligible=4 inspected=4 unread=0`; 5 hunk del bersaglio elencati e i 3 che tolgono righe letti (domanda 2): uno più largo per un tipo di guasto (BASSO 3, ID `4aa9cd75f864`, disposizione D "aperto"), gli altri giustificati o più stretti; l'hunk di `fase3a` fuori dal bersaglio. `banned-terms`: nessuna lista. `approval-classes`: non leggibile (base non su `origin`), nessuna classe dichiarata. `slop:diff`: non c'è. |
| Step 3.6 | 2 lezioni caricate (costo della lettura N1, modello veloce), nessuna tocca il diff. Aside non c'è (`NEEDS_ASIDE: Linux`); ricerche web non servivano (nessuna libreria o API da scegliere). |
| Step 4 | Passo critico (Pass 1 e 2): nessun CRITICO. Valori speciali (`QUALSIASI` come sentinella: confronto con `is`, giusto; `br_leggi` −1 su errore: le asserzioni confrontano con valori ≥ 0), effetti globali (nessuno nuovo), ordine delle chiamate (`n0` letto prima di `durata`; `prima` letto dopo la tabella: BASSO 3), condizioni allargate: i tre guasti più stretti (voluto). I 3 BASSO sono "Completeness Gaps" (1, 2) e "Gate Integrity" (3). Sideways sweep: ogni posto della porta (registri della macchina 0-15, spazi 0-3 dei core) in ogni stato (fermo, preparazione, corsa), per valore, durata e conto; da qui P1-P3 e i controlli x9-x12, S1, S2. |
| Step 4.5 specialisti (nello stesso filo) | *testing*: le prove nuove hanno la prova del rosso (12 guasti del giro 7 e 2 dell'autore presi dalla riga giusta; i 3 cambiati non presi dalla prova di prima); buchi: BASSO 1-3 con la prova già scritta. *state-machines*: `SCOPE_STATE_MACHINE=false`; tabella stato del motore × operazione dell'host fatta nel sideways sweep. *api-contract*: nessuna firma cambiata: NO FINDINGS. *security*: niente rete, segreti, permessi o spese: NO FINDINGS. *data-migration*: niente schemi: NO FINDINGS. *design*: `SCOPE_FRONTEND=false`, non si applica. *performance*: 13 + 10 Vcycle da 47 cicli e 20 letture in più: NO FINDINGS. *maintainability*: docstring [ADVISORY]. *simplification*: NO FINDINGS. *cross-cutting*: il buco fra prova e lista dei guasti (BASSO 3 e la nota su S1, S2). Punteggio degli specialisti: 10 − 3 × 0,5 = 8,5. |
| Step 4.7 prove | Superficie funzionale (prove a riga di comando). `gstack-qa-evidence` in `/tmp/gstack-p8-giro8/qa/`: catture 001-004 (`complete`, uscita 0): 001 il commit (valori del contratto), 002-004 i guasti P1, P2, P3 (contratto rotto, ognuno solo nel suo caso). `materialize`: `verdict: fail`, perché ho classificato 002-004 `product-defect`: sono il RTL con i guasti P1-P3 e mostrano i buchi dei BASSO 1-3, non difetti del commit (001, il commit: `pass`). `test_n1.py` e le corse dei guasti sono nei log, fuori dalle catture. |
| Step 4.8 casi limite | In linea (niente strumento Agent). Codex non installato: copertura esterna mancante. EDGE-CASE AUDIT (inline): `quando` 1 al bordo della preparazione (fronti 3 e 4, `prep_fine` al 5: dentro), VCPL scritto con 7 (sotto il ciclo letto: un guasto lo vedrebbe come Vcycle più corto), errori a 0 prima della scrittura (il valore 1 non prova che gli errori non si spengono in corsa, ma lo prova r. 231-232), voce 4.095 vuota del buffer, scrittura nella macchina con `h_addr[30:4]` diversi da 0 (non usata; il RTL guarda solo [3:0], fuori dal bersaglio): niente oltre ai BASSO 1-3, cioè `EDGE-CASE AUDIT (inline): NO FINDINGS` nuovi. |
| Step 5 | Nessuna correzione (il compito vieta di cambiare i file): solo rapporto. `gstack-review-read`: nessun salto precedente da riusare. |
| Step 5.8 | `gstack-review-log --finish` per `review` (`issues_found`, 0 critici, 3 informativi, `completed: true`) e per `edge-case-audit` (`in-host`, esterno `unavailable`). |

Pre-Landing Review: 3 issues (0 critical, 3 informational)
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/CL-bozza.md:23 — "senza effetto ... valore giusto riletto" scritto per la parola del programma in preparazione: nessuna prova legge quel valore (P1 non preso); anche `P3-P7-core-rtl.md`:162.
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/CL-bozza.md:56 — "avvio con qualsiasi valore scritto": nessuna prova (P2 non preso).
- [INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3/banco/test_n1.py:347 — `prima` letto dopo le scritture della tabella: perso il controllo del buffer contro `letti` (P3 preso dalla prova di prima, non da quella nuova).

Gate edits: 5 listed, 3 read, 1 finding — 0 kept, 0 restored, 1 open (bersaglio `08145520..6a70ec81`; `[4aa9cd75f864]` test_n1.py; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: cpp).

## Exploratory QA and Verification Results

Superficie funzionale (prove a riga di comando), `/tmp/gstack-p8-giro8/qa/`, `materialize`: `verdict: fail` (002-004 classificate `product-defect`: sono il RTL con i guasti P1-P3, messi apposta; il commit, 001, `pass`). Catture 001
(commit: valori del contratto nei tre casi), 002-004 (P1, P2, P3: contratto rotto, ognuno solo nel suo caso);
[checkpoint 002](exploration-002.json), [checkpoint 003](exploration-003.json), [checkpoint 004](exploration-004.json) in `/tmp/gstack-p8-giro8/qa/`. Limiti: `test_n1.py`,
`test_guasti_rtl.py` e i guasti contro la suite intera sono nei log, fuori dalle catture.

## Divisione dei punti

- **Confermati:** i 7 rilievi del giro 7 (3 gstack, 4 esterno) chiusi: i 12 guasti non presi del giro 7 ora presi
  dalla riga giusta, i 3 guasti cambiati presi solo dalla prova nuova; i 2 guasti nuovi presi dalla riga che nominano;
  `test_n1.py` 10/10; i numeri di `P3-P7-core-rtl.md` (10 prove, 104 guasti, tempi, giro 7 nella tabella,
  `/tmp/giro8/`); la riga nuova della regola 1 caso per caso; `avvio` letto 0; la regola 3 nuova; il RTL giusto in
  tutti i casi.
- **Corretti (con la prova):** `CL-bozza.md` r. 23 e `P3-P7` r. 162 per il valore della parola del programma
  (BASSO 1); `CL-bozza.md` r. 56 per "qualsiasi valore" (BASSO 2); `test_n1.py` r. 347 che ha perso il controllo del
  buffer contro `letti` (BASSO 3).
- **Aperti:** i BASSO 1-3; le note [ADVISORY]; quello che è nella sezione "NON verificato" (prove a caso, dirette,
  chip, sintesi).

Giro 8: CRITICO 0, ALTO 0, MEDIO 0, BASSO 3. Esito: **PULITO**.
