# gstack `review`, P3-P7 (correzione dopo il giro 6), giro 7 (22/12/2026)

Bersaglio: commit `08145520` rispetto a `02f4dd1a` (ramo `claude/agenti`): `lab/rtl-fpga/fase3/banco/test_n1.py`,
`lab/rtl-fpga/fase3/banco/test_guasti_rtl.py`, `docs/rtl-fpga/fase3/CL-bozza.md`,
`docs/rtl-fpga/fase3/P3-P7-core-rtl.md` (più i due rapporti del giro 6). RTL letto: `fnx_macchina.sv`, `fnx_core.sv`
(non cambiano: `git diff --stat 02f4dd1a 08145520 -- lab/rtl-fpga/fase3/rtl lab/rtl-fpga/fase3/banco/banco.cpp
lab/rtl-fpga/fase3/banco/rtl.py` è vuoto).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, questa macchina, Verilator 5.054, 4 core, 22/12; copia, programmi e log in
  `/tmp/gstack-p8-giro7/`; la macchina era carica: un altro revisore girava in parallelo, carico medio 8-10):**
  - lettura riga per riga del diff dei 4 file, di `fnx_macchina.sv` per intero, della porta di `fnx_core.sv`,
    di `banco.cpp` (`tick`, `scrivi`, `leggi`, `br_comando_in_corsa`, `br_cicli_rtl`, `br_leggi`) e di `rtl.py`
    (`comando_in_corsa`, `cicli_rtl`, `leggi_host`), contro il contratto di `CL-bozza.md` e contro i rilievi dei due
    rapporti del giro 6;
  - prove su una copia del commit (`git archive 08145520` in `/tmp/gstack-p8-giro7/repo`, librerie costruite lì o in
    cartelle temporanee, mai in `banco/costruito/` del repo): `test_n1.py` **10 prove passate** (`log/n1.log`, 63 s);
    `test_guasti_rtl.py` intero in 3 processi (`log/guasti_0.log`, `_1`, `_2`): **34 + 34 + 34 = 102 presi, 0 non presi**, nessuno preso per
    `RuntimeError`, bit 4 acceso ("errori 0b10000"), stessi nomi e stessi messaggi dei log dell'autore (`diff`
    vuoto), in 3.979 + 4.017 + 4.123 s con la macchina carica;
  - i 9 guasti nuovi: ognuno preso, e dalla riga che nomina (log dell'autore `/tmp/giro7/guasti_*.log` e mia corsa);
  - 12 guasti miei (`prog/guasti_miei.py`: stesso meccanismo di `test_guasti_rtl.py`, cioè le sue `prepara` e `prove`
    con 40 programmi 3 × 3, i 4 larghi e le 10 prove di `test_n1.py`; prima riga "senza guasti: tutte le prove
    passano" in tutti e due i processi): **6 presi** (controlli e guasti del giro 6 che la lista dell'autore non ha
    rifatto), **6 non presi** (`log/miei.log`, `log/miei-F.log`);
  - per i 6 non presi, una prova piccola (`prog/prova_contratto.py`, catture QA 001-007 in `/tmp/gstack-p8-giro7/qa/`):
    sul commit dà il valore del contratto (9 su 9), su ogni guasto no.
- **NON verificato:** le prove a caso (`test_caso.py`), `test_dirette.py` e i chip (`prova_v2.py`): il commit non
  tocca nessun file che usano (`git diff --stat 02f4dd1a 08145520 -- lab/rtl-fpga/fase3` dà solo `test_n1.py` e
  `test_guasti_rtl.py`; `test_n1` lo importa solo `test_guasti_rtl.py`), quindi vale il giro 4; sintesi e FPGA vera
  (nessuno può oggi).

## Skill e revisore

- Skill: gstack `review` (`~/.claude/skills/gstack/review/SKILL.md` **v1.0.0**, preambolo `45dd687aefbf`), modalità
  "full review" con `--all-specialists`, letta ed eseguita per intero: SKILL.md, preambolo, `plan-completion.md`,
  `full-workflow.md`, `checklist.md`, `review-army.md`, `references/specialist-dispatch.md`, `edge-case-audit.md`,
  `shared-code-reuse.md`, le liste degli specialisti (`testing`, `state-machines`, `maintainability`,
  `simplification`, `cross-cutting`, più `security`, `api-contract`, `data-migration`, `performance` per la loro
  regola d'uso), QA `exploratory.md`, `scope.md`, `system-functional.md`.
- Chi: un'istanza di Claude (Opus 5.5) che ha ricevuto i file e le domande del compito. Nessun file del repo cambiato
  tranne questo rapporto; niente commit né push.
- **Specialisti non lanciati come agenti separati:** in questa sessione non c'è lo strumento Agent. Lo strumento della
  skill dice "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
  testing, maintainability, simplification, cross-cutting" (`gstack-review-precision select --all-specialists`); li ho
  fatti io, uno per uno, nello stesso filo (tabella in fondo). Anche la verifica dei casi limite (Step 4.8) è nello
  stesso filo. Codex non è installato (`command -v codex`: niente): la seconda voce della skill manca; il revisore
  esterno lo lancia chi mi ha lanciato.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO** provati.

La correzione chiude i rilievi del giro 6 per quello che elencavano: ciclo dopo il reset e a motore fermo dopo un
Vcycle con VCPL 0, scritture a motore non fermo nei registri 1, 2, 4, 5, 6, 15 (valore, durata, un Vcycle contato,
bit 0), posti "—" del core (lunghezza e tabella riletti), riga 6-15 nel contratto. Tutti i guasti dei due rapporti del
giro 6 che ho rifatto ora sono presi, e i 9 nuovi dalla riga giusta. Il confronto della durata è giusto (sezione
"Domanda 2"). Non rompe niente. Ma la frase nuova "senza effetto (stesso valore, stessa durata del Vcycle, un Vcycle
contato)" la tabella la scrive anche per VCPL, errori e i comandi sui core, che la prova nuova non tocca (BASSO 1);
il ciclo in preparazione dopo un Vcycle con VCPL 0 resta senza prova (BASSO 2, la parte del BASSO 1 del giro 6 che la
correzione non ha preso); i registri 6-15 sono provati solo su 6 e 15 (BASSO 3). Il RTL è giusto in tutti.

## Domanda 1: la correzione chiude i rilievi del giro 6? Sì, per quello che elencavano

| Rilievo del giro 6 | Correzione (`test_n1.py`) | Guasto | Preso da |
| --- | --- | --- | --- |
| ciclo dopo il reset (tutti e due B1) | r. 324 | "ciclo non azzerato dal reset" (dell'autore; = mio G2 e G2 esterno del giro 6) | `AssertionError: ciclo dopo il reset` |
| ciclo dopo un Vcycle con VCPL 0, a motore fermo (tutti e due B1) | r. 322 | "ciclo non azzerato da un Vcycle con VCPL 0" (= G1 esterno; mio G1 uguale nell'effetto) | `AssertionError: ciclo dopo un Vcycle con VCPL 0` |
| ciclo in preparazione dopo un Vcycle con VCPL 0 (gstack B1, G8) | **nessuna** | mio A (= G8 del giro 6) | **NON PRESO** (BASSO 2) |
| stato scritto in corsa (gstack G9, esterno G4) | ciclo r. 293-301 | "stato scritto in corsa" | `('scrittura a motore non fermo: durata', '0x80000002', 8, 13, 47)` |
| ciclo scritto in corsa (gstack G10, esterno G3) | idem | "ciclo scritto in corsa" | `(... durata', '0x80000004', 8, 45, 47)` |
| Vcycle fatti scritti in corsa (esterno G5) | idem | "Vcycle fatti scritti in corsa" | `(... Vcycle fatti', '0x80000005', 8)` |
| registro 5 senza bit 0 (gstack G5, esterno G10) | idem, `e == 1` | mio F1 | `(... errore', '0x80000005', 8, 0)` |
| registri 2 e 4 in preparazione senza bit 0 (gstack G6) | idem | mio F2 | `(... errore', '0x80000002', 1, 0)` |
| `avvio` in preparazione che riparte la preparazione (esterno G8) | idem, durata | "avvio in corsa che fa ripartire la preparazione" (dell'autore, in corsa e in preparazione); mio B (solo `pcnt`, solo in preparazione) | autore: `(... durata', '0x80000001', 8, 56, 47)`; B: `(... durata', '0x80000001', 1, 49, 47)` |
| `avvio` in corsa che rimette il ciclo a 0 (esterno G9) | idem, durata | mio F3 | `(... durata', '0x80000001', 8, 52, 47)` |
| posti "—" del core: numero (33) che scrive la lunghezza (gstack G3) | r. 334-341 | "scrittura nel numero degli XSEND che cambia la lunghezza" (= G3) | `AssertionError: lunghezza cambiata` |
| posti "—" del core: voce (4096 + i) che scrive la tabella (gstack G4) | r. 334-342 | dell'autore (`\|\| h_off >= 4096`); mio F4 (= G4 del giro 6, `h_off[11:5] == 0`) | `AssertionError: tabella cambiata` (tutti e due) |
| nota: registri 6-15 non nel contratto (tutti e due) | contratto r. 60; `test_n1.py` r. 294, 307 | "registri 6-15 della macchina letti non 0" | `(... valore', '0x80000006', 8, 40)` |
| nota: "7 guasti" del giro 5 erano 6 + 1 (gstack) | `P3-P7` r. 145 "6 guasti nuovi" | | giusto (giro 6: 6 per la preparazione e i posti "—", 1 per il bit 63) |

Log: i guasti dell'autore da `/tmp/giro7/guasti_*.log` e dalla mia corsa (`log/guasti_*.log`); i miei da
`log/miei.log` e `log/miei-F.log`.

## Domanda 2: la correzione ha rotto qualcosa? No (provato)

- `test_n1.py` sulla copia del commit: **10 prove passate**. `test_guasti_rtl.py` intero sulla copia:
  **102 presi, 0 non presi** (`log/guasti_*.log`).
- **Il confronto della durata è giusto e per il motivo giusto.** `durata` (r. 288-291) conta i fronti di clock di
  `comando_in_corsa` con `cicli_rtl` (`banco.cpp` r. 69-73: `cicli_rtl++` a ogni `tick`; anche `scrivi` e `leggi`
  fanno un `tick`). Rifatto dai tempi del RTL (`fnx_macchina.sv` r. 65-89): la scrittura di `avvio` è il fronte 0
  (FERMO → PREP); la preparazione finisce al fronte 4 (`pcnt` 3, r. 62); la corsa finisce al fronte 4 + V (`ciclo ==
  vcpl - 1`, r. 80). Il ciclo d'attesa di `br_comando_in_corsa` (r. 468-471) gira finché `o_stato` non è 0, quindi i
  fronti fino a FERMO sono V + 5 **qualunque sia `quando`**, purché scrittura e lettura (fronti `quando` + 1 e
  `quando` + 2) cadano prima della fine (con V = 40 e `quando` ≤ 8: sì); poi le due letture finali: V + 7 = **47**.
  È il `base` dei log (`dl, base` = `45, 47`, `13, 47`, `56, 47`) e vale per `quando` 1 e 8, perché la prova passa sul
  commit con tutte e 10 le voci. Quindi "stessa durata di una lettura sola" vuol dire davvero "il Vcycle non si è
  allungato né accorciato": i guasti che lo allungano (+2: B; +5: F3; +9: "avvio che fa ripartire") o lo accorciano
  (−2: "ciclo scritto in corsa"; −34: "stato scritto in corsa"; −41: mio D, stato scritto in preparazione) sono presi
  da questa riga.
- I valori attesi della tabella r. 293-294 sono quelli del RTL: stato 2 (`quando` 8, fronte 10, in corsa) e 1
  (`quando` 1, fronte 3, in preparazione); ciclo `8 + 1 − 4` = 5 (la corsa parte dopo il fronte 4, la lettura cade al
  fronte 10) e V − 1 in preparazione (il Vcycle prima, r. 293 voce 3, ha VCPL V); Vcycle fatti `n0` (letto prima);
  6, 15 e 1 (`avvio`) leggono 0 (`default`, r. 141). Il conto dei Vcycle a quel punto (13 prima di `(A_NVC, 8)`) non
  è 7, quindi un guasto che scrive 7 nei Vcycle fatti non passa per caso.
- Ogni guasto nuovo cambia una riga sola del RTL (lette nel diff di `test_guasti_rtl.py` r. 133-149) ed è preso dalla
  riga del comportamento che nomina (tabella sopra). Tre (`ciclo scritto in corsa`, `stato scritto in corsa`,
  `Vcycle fatti scritti in corsa`) non hanno `occupato` nella condizione, quindi scrivono anche a motore fermo; li
  prende comunque prima la riga in corsa (log), che è quella del nome.
- `GATE_SUMMARY` sul bersaglio: due hunk di `test_n1.py` che tolgono righe (`[f789e3c5eb3d]` r. 282-310 e
  `[ac3aa3d52b84]` r. 315-345). Il primo sostituisce 3 scritture con il solo `e == 1` con 10 scritture che guardano
  errore, durata, Vcycle fatti e valore (le 3 di prima ci sono: 4 con `quando` 8, 2 con 8, 15 con 1); il secondo
  sostituisce 2 scritture di 0 con 4 scritture di 0x5A5A e aggiunge due letture, tenendo le asserzioni di prima. Tutti
  e due più stretti. Nessun rilievo di Gate Integrity.

## Domanda 3: le frasi e i numeri cambiati sono veri? I numeri sì; tre frasi dicono più di quello che è provato

| Voce | Documento | Mio |
| --- | --- | --- |
| `test_n1` | 10 prove | 10 funzioni `prova_`; "test_n1: 10 prove passate" sulla copia e in `/tmp/giro7/n1.log` |
| guasti | 102 guasti, 102 presi, 1.966 + 1.998 + 2.115 s (`P3-P7` r. 61) | 102 voci in `GUASTI` (93 + 9 nel diff); log dell'autore 34 + 34 + 34 presi, 0 non presi, (1966 s), (1998 s), (2115 s); mia corsa sulla copia: **34 + 34 + 34 presi, 0 non presi**, stessi 102 nomi e messaggi (i tempi del documento sono quelli dei log dell'autore; i miei, 3.979 + 4.017 + 4.123 s, sono con la macchina carica) |
| "dopo il giro 6 (`/tmp/giro7/`: `test_n1.py` 10/10, guasti 102/102)" (`P3-P7` r. 126) | | vero (log sopra) |
| giro 6 nella tabella (`P3-P7` r. 101) | 0/0/0/3 e 0/0/0/3, PULITO | uguale ai due rapporti del giro 6 |
| correzione del giro 6, numeri (`P3-P7` r. 148-155) | 2 + 4 + 2 + 1 guasti | 9 voci nuove, divise così (nomi nel diff) |
| "6 guasti nuovi" per il giro 5 (`P3-P7` r. 145) | | vero |
| `CL-bozza` r. 18 (ciclo dopo il reset, dopo un Vcycle con VCPL 0 e in preparazione) | | vero per quello che elenca (r. 324, 322, 281); **il contratto r. 59 dice anche "in preparazione ... 0 se quel VCPL era 0": nessuna prova** (BASSO 2) |
| `CL-bozza` r. 19 (posti "—", lunghezza e tabella che non cambiano) | | vero (r. 334-342; guasti dell'autore e mio F4 presi) |
| `CL-bozza` r. 23 (regola 1: "VCPL, errori, avvio, registri 2, 4, 5, 6-15 senza effetto (stesso valore, stessa durata del Vcycle, un Vcycle contato)") e `P3-P7` r. 60 (stessa frase) | | vero per 1, 2, 4, 5, 6, 15; **per VCPL, errori e i comandi sui core durata e conto non li guarda nessuna prova** (BASSO 1); **6-15 provato su 6 e 15** (BASSO 3) |
| `CL-bozza` r. 60 (6-15: 0) | | vero sul RTL (`default`, r. 141); provato su 6 e 15 (BASSO 3) |
| `P3-P7` r. 155 "riga 6-15 nel contratto (letti 0, provato)" | | come sopra |

## Rilievi (provati)

### BASSO 1. "Stessa durata del Vcycle, un Vcycle contato": scritto anche per VCPL, errori e comandi sui core, provato solo per i registri della prova nuova

- Dove: `CL-bozza.md` r. 23: "regola 1, in preparazione e in corsa: scritture di core e macchina (VCPL, errori, avvio,
  registri 2, 4, 5, 6-15) senza effetto (**stesso valore, stessa durata del Vcycle, un Vcycle contato**) e con il bit
  0"; `P3-P7-core-rtl.md` r. 60: "VCPL, errori, avvio e registri 2, 4, 5, 6-15 scritti senza effetto (stesso valore,
  stessa durata, un Vcycle contato)". La parentesi è nuova in questo commit.
- Codice delle prove: durata e Vcycle contati si guardano solo nel ciclo di r. 293-301 (indirizzi 2, 4, 5, 6, 15, 1).
  VCPL scritto in corsa e in preparazione: r. 218 e r. 269, solo `(x, y, e) == (V, V, 1)`; errori scritti in corsa:
  r. 232, solo `e`; errori scritti in preparazione: r. 256-257, solo `e` e `x`; comando su un core in corsa e in
  preparazione: r. 112-115, solo `y` ed `e`.
- Prova 1 (guasti non presi, `log/miei.log`):

  ```text
  senza guasti: tutte le prove passano
  NON PRESO E1 VCPL scritto a motore non fermo rimette il ciclo a 0  (None)  [139 s]
  NON PRESO E2 errori scritti a motore non fermo rimettono il ciclo a 0  (None)  [150 s]
  NON PRESO E3 scrittura di un core a motore non fermo rimette il ciclo a 0  (None)  [160 s]
  NON PRESO E4 VCPL scritto in corsa ferma il motore (Vcycle non contato)  (None)  [172 s]
  ```

  | Guasto (`fnx_macchina.sv`, riga aggiunta dopo r. 85) |
  | --- |
  | E1: `if (h_req && macch && h_we && occupato && h_addr[3:0] == 4'd0) ciclo <= '0;` |
  | E2: `if (h_req && macch && h_we && occupato && h_addr[3:0] == 4'd3) ciclo <= '0;` |
  | E3: `if (h_req && !macch && h_we && occupato) ciclo <= '0;` |
  | E4: `if (h_req && macch && h_we && stato == CORSA && h_addr[3:0] == 4'd0) stato <= FERMO;` |

  Sono lo stesso tipo dei guasti del giro 6 che la correzione ha messo nella lista ("avvio in corsa che fa ripartire
  la preparazione", G9 esterno "avvio in corsa rimette il ciclo a 0" = mio F3, preso; "stato scritto in corsa"), solo
  su VCPL, errori e core invece che su `avvio` e stato.
- Prova 2 (`prog/prova_contratto.py`; tupla = cicli di `comando_in_corsa`, Vcycle contati; catture QA 001, 003-006):

  | Caso | Commit | Guasto |
  | --- | --- | --- |
  | lettura sola dello stato in corsa (riferimento) | (90, 1) | |
  | VCPL scritto in corsa (`quando` 8) | (90, 1) | E1 **(95, 1)**; E4 **(14, 0)**: Vcycle fermato a metà e non contato |
  | errori scritti in corsa (`quando` 8) | (90, 1) | E2 **(95, 1)** |
  | registro di un core scritto in corsa (`quando` 10) | (90, 1) | E3 **(97, 1)** |

  (Il programma di `nuova(8)` ha VCPL 82; le scritture in preparazione con E1-E3 non cambiano niente, perché alla
  fine della preparazione il ciclo va comunque a 0.)
- Perché solo BASSO: il RTL è giusto (prova 2, commit); nessun programma valido cambia; i guasti aggiungono una
  scrittura che il RTL non ha. Ma la frase è nuova e dice "stessa durata, un Vcycle contato" per tutte le scritture
  elencate, e E4 è il tipo di errore che un host vedrebbe (un Vcycle fermato e non contato).
- Come si sistema: in `prova_porta_della_macchina` mettere nel ciclo di r. 293 anche `A_VCPL` e `A_ERR` (con `giusto`
  V ed errori 0b00011 o quelli del momento) e un comando su un core (con `giusto` `None` o la lettura che
  `comando_in_corsa` dà), con `quando` 1 e 8; E1-E4 nella lista. Oppure scrivere la parentesi solo per i registri 1,
  2, 4, 5, 6-15.

### BASSO 2. Ciclo in preparazione dopo un Vcycle con VCPL 0: nel contratto, nessuna prova lo legge

- Dove: `CL-bozza.md` r. 59: "ciclo nel Vcycle (**in preparazione** e a motore fermo: l'ultimo del Vcycle prima, cioè
  il suo VCPL − 1, **o 0 se quel VCPL era 0**; 0 dopo il reset)"; r. 9-11: per ogni riga "almeno un guasto ... che la
  rompe ed è preso"; `P3-P7` r. 152: BASSO 1 del giro 6 "letti in `prova_porta_della_macchina`".
- Codice delle prove: dopo il Vcycle con VCPL 0 (r. 315-322) il ciclo si legge una volta, a motore fermo (r. 322);
  dopo, la macchina non serve più. In preparazione il ciclo si legge solo a r. 280-281 e r. 293 voce 4, tutte e due
  dopo un Vcycle con VCPL V e con VCPL ancora V: lì "l'ultimo del Vcycle prima" e "VCPL di adesso − 1" danno lo
  stesso numero.
- Prova 1 (`log/miei.log`): `NON PRESO A ciclo letto in preparazione = VCPL di adesso - 1  (None)  [147 s]`, guasto
  `fnx_macchina.sv` r. 139 `4'd4: q_reg <= {32'b0, ciclo};` → `4'd4: q_reg <= (stato == PREP) ? {32'b0, vcpl - 32'd1} :
  {32'b0, ciclo};`. È il G8 del rapporto gstack del giro 6, scritto lì nella prova del BASSO 1 con la stessa
  correzione proposta ("`comando_in_corsa(0, A_CICLO, 0, 1, solo_lettura=True) == (0, 0, 0)` (VCPL ancora 0)").
- Prova 2 (`prog/prova_contratto.py`, catture 001 e 002): commit "ciclo in preparazione dopo un Vcycle con VCPL 0
  (VCPL ancora 0): letto 0, contratto 0" e "(VCPL poi 82): letto 0, contratto 0"; guasto A: **letto 4294967295** e
  **letto 81**.
- Perché solo BASSO: il RTL è giusto (prova 2), il banco non usa il registro 4, è la parte che mancava al BASSO 1 del
  giro 6.
- Come si sistema: dopo r. 322, `comando_in_corsa(0, A_CICLO, 0, 1, solo_lettura=True)` con atteso `(0, 0, 0)` (VCPL
  ancora 0); il guasto A nella lista. Oppure togliere "in preparazione" dalla parte "0 se quel VCPL era 0" nella riga
  della tabella r. 18 dei provati.

### BASSO 3. Registri 6-15: provati solo il 6 e il 15

- Dove: `CL-bozza.md` r. 60 "6-15 | nessun registro | 0 | —" e r. 23 "registri 2, 4, 5, 6-15 senza effetto";
  `P3-P7` r. 60 e r. 155 "riga 6-15 nel contratto (letti 0, provato)".
- Codice: il 6 si scrive in corsa (r. 294, `quando` 8) e si legge a motore fermo (r. 307); il 15 si scrive in
  preparazione (r. 294, `quando` 1) e a motore fermo (r. 305), si legge a motore fermo (r. 307). 7-14 mai; 6 mai in
  preparazione, 15 mai in corsa.
- Prova 1 (`log/miei.log`): `NON PRESO C registro 9 della macchina letto = VCPL  (None)  [149 s]`, guasto r. 140 `4'd5:
  q_reg <= {32'b0, nvc};` → più `4'd9: q_reg <= {32'b0, vcpl};`.
- Prova 2 (cattura 007): commit "registro 9 della macchina letto: letto 0, contratto 0"; guasto C **letto 82**.
- Perché solo BASSO: nel RTL i registri 6-15 sono un solo ramo `default` (r. 141) e una scrittura lì non tocca
  niente (r. 85-87 scrivono solo con 0 e 3), quindi 6 e 15 provano quel ramo dai due capi; il guasto C aggiunge un
  caso che il RTL non ha. Ma la frase dice 6-15 e "provato".
- Come si sistema: leggere e scrivere tutti i registri 6-15 (10 letture a motore fermo costano 10 cicli; le scritture
  in corsa 10 Vcycle da 47 cicli), il guasto C nella lista; oppure scrivere "6 e 15" nella riga dei provati.

## Note (non rilievi: nessun errore provato)

- Il valore letto da `avvio` (registro 1) non è nel contratto (colonna "Lettura" "—"), ma la prova r. 294 si aspetta
  0: è più stretta del contratto, non falsa (il RTL dà 0, `default`).
- La riga "a motore fermo" (r. 302-306) confronta stato, ciclo, Vcycle fatti ed errori, non VCPL (lo diceva il giro 6,
  gstack BASSO 3, ultimo punto). Un guasto che scrive VCPL lì lo prende comunque `RTL: il Vcycle non finisce` (123 >
  guardia): non ho trovato un guasto non preso.
- [ADVISORY] I docstring di `test_n1.py` (r. 8-9) e di `prova_porta_della_macchina` (r. 238-241) non dicono della
  durata, dei posti "—" e del ciclo dopo il reset; non sono falsi.
- [ADVISORY] Il programma dello scontro sul collegamento x è ancora scritto tre volte (r. 145-148, 226-228, 244-246).

## Come è girata la skill

| Passo | Cosa è successo |
| --- | --- |
| Preambolo | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, nessun blocco di istruzioni. |
| Step 0-1 | Ramo `claude/agenti`. Base = `02f4dd1a` (dal compito; `BASE_REFRESH: stale`, base fissata dal compito). `gstack-review-log --start review` e `--start edge-case-audit` fatti. `contributor-mode`: spento (autore non classificabile). `gstack-review-precision select`: confronta con HEAD (`0235fe30`), che ha anche lavori di altri thread (7.612 righe); nel bersaglio i 4 file e i 2 rapporti, letti per intero. |
| Step 1.5 | Piano = i rilievi dei due rapporti del giro 6 e il messaggio del commit (nessun file in `docs/designs/`, nessuna PR). PLAN COMPLETION: 14 voci (tabella della domanda 1), 13 DONE, 1 NOT DONE (ciclo in preparazione dopo VCPL 0, impatto LOW: è il BASSO 2). Scope Check: REQUIREMENTS MISSING per quella voce (dal rapporto, non dal piano: nessuna domanda); `Diff read: full`, 4 file, 6 hunk. Cambi di comportamento non dichiarati: nessuno (il RTL non cambia). |
| Step 2 / 2.5 | `checklist.md` (PR type: mixed, tutte le categorie), `specialist-dispatch.md` letti. Nessuna PR: niente commenti di bot. |
| Step 3.5 | Gate scan: sul bersaglio due hunk di prova che tolgono righe (`[f789e3c5eb3d]`, `[ac3aa3d52b84]`), letti: più stretti, nessun rilievo; gli altri 7 hunk elencati sono di altri thread (fase3a, g0-u0), fuori dal bersaglio. `banned-terms`: nessuna lista. `approval-classes`: non leggibile (base non su `origin`), nessuna classe dichiarata. |
| Step 3.6 | 2 lezioni caricate (costo della lettura N1, modello veloce), nessuna tocca il diff. Aside non c'è; ricerche web non servivano (nessuna libreria o API da scegliere). |
| Step 4 | Passo critico (Pass 1 e 2): nessun CRITICO. Valori speciali (`br_leggi` −1 su errore: le asserzioni nuove confrontano con 0, 3, `n0 + 1`, quindi un errore della porta le fa fallire, non passare), effetti globali (nessuno nuovo), ordine delle chiamate (`n0` letto prima di `durata`; `base` misurato sulla stessa macchina e con lo stesso VCPL), condizioni allargate: nessuna. I 3 BASSO sono "Completeness Gaps" (Pass 2). Sideways sweep: per ogni registro della macchina (0-15), ogni posto dello spazio 3 e i comandi sui core, in ogni stato (fermo, preparazione, corsa), cercata la prova di valore, durata e conto (da qui i rilievi). |
| Step 4.5 specialisti (nello stesso filo) | *testing*: le prove nuove hanno la prova del rosso (9 guasti dell'autore e 6 miei presi dalla riga giusta); buchi: BASSO 1-3, con la prova già scritta (`prog/`); niente tempi dell'orologio (i cicli sono del simulatore). *state-machines*: `SCOPE_STATE_MACHINE=false`; tabella stato del motore × operazione dell'host fatta nel sideways sweep: i buchi sono i BASSO. *api-contract*: nessuna firma cambiata: NO FINDINGS. *security*: niente rete, segreti, permessi o spese: NO FINDINGS. *data-migration*: niente schemi: NO FINDINGS. *design*: non si applica. *performance*: 11 Vcycle da 47 cicli e 36 scritture in più: NO FINDINGS. *maintainability*: docstring [ADVISORY]. *simplification*: programma dello scontro ripetuto [ADVISORY]. *cross-cutting*: nessun buco fra le categorie oltre ai BASSO. Punteggio degli specialisti: 10 − 3 × 0,5 = 8,5. |
| Step 4.7 prove | Superficie funzionale (prove a riga di comando). `gstack-qa-evidence` in `/tmp/gstack-p8-giro7/qa/`: catture 001-007 (`complete`, uscita 0): 001 il commit (9 valori su 9 uguali al contratto), 002-007 i guasti A, E1, E2, E3, E4, C (contratto rotto). `materialize`: `verdict: pass`. `test_n1.py` e i guasti nei log fuori dalle catture. |
| Step 4.8 casi limite | In linea (niente strumento Agent). Codex non installato: copertura esterna mancante. EDGE-CASE AUDIT (inline): `quando` vicino alla fine del Vcycle (non usato: 1 e 8 con V = 40), VCPL 0 e VCPL cambiato fra due Vcycle, primo Vcycle dopo il reset, registri 6-15 ai due capi, scritture nel buffer al primo e all'ultimo posto (4096, 8191), porta che dà −1: niente oltre ai BASSO 1-3. |
| Step 5 | Nessuna correzione (il compito vieta di cambiare i file): solo rapporto. `gstack-review-read`: nessun salto precedente da riusare. |
| Step 5.8 | `gstack-review-log --finish` per `review` (`issues_found`, 0 critici, 3 informativi, `completed: true`) e per `edge-case-audit` (`in-host`, esterno `unavailable`). |

Pre-Landing Review: 3 issues (0 critical, 3 informational)
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/CL-bozza.md:23 — "stessa durata del Vcycle, un Vcycle contato" scritto anche per VCPL, errori e comandi sui core: nessuna prova lo guarda (E1-E4 non presi); anche `P3-P7-core-rtl.md`:60.
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/CL-bozza.md:59 — ciclo in preparazione dopo un Vcycle con VCPL 0: nessuna prova lo legge (A = G8 del giro 6 non preso).
- [INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3/CL-bozza.md:60 — registri 6-15 provati solo su 6 e 15 (C non preso); anche r. 23 e `P3-P7-core-rtl.md`:60, 155.

Gate edits: 2 listed, 2 read, 0 findings (bersaglio `02f4dd1a..08145520`; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: cpp).

## Exploratory QA and Verification Results

Superficie funzionale (prove a riga di comando), `/tmp/gstack-p8-giro7/qa/`, `materialize`: `verdict: pass`. Catture
001 (commit: 9 valori su 9 uguali al contratto), 002-007 (A, E1, E2, E3, E4, C: contratto rotto); checkpoint
[checkpoint 002](exploration-002.json) ... [checkpoint 007](exploration-007.json) in `/tmp/gstack-p8-giro7/qa/`.
Limiti: `test_n1.py`, `test_guasti_rtl.py` e i guasti contro la suite intera sono nei log, fuori dalle catture.

## Divisione dei punti

- **Confermati:** i rilievi del giro 6 chiusi per quello che elencavano (tabella della domanda 1: 9 guasti nuovi e 6
  miei del giro 6 presi dalla riga giusta); il confronto della durata (47 cicli per `quando` 1 e 8, rifatto dai tempi
  del RTL); `test_n1.py` 10/10; i numeri di `P3-P7-core-rtl.md` (10 prove, 102 guasti, tempi, giro 6 nella tabella,
  `/tmp/giro7/`, 2 + 4 + 2 + 1, "6 guasti" del giro 5); nessun controllo allentato.
- **Corretti (con la prova):** `CL-bozza.md` r. 23 e `P3-P7` r. 60 per durata e conto di VCPL, errori e comandi sui
  core (BASSO 1); r. 59 per il ciclo in preparazione dopo VCPL 0, e `P3-P7` r. 152 che dice il BASSO 1 del giro 6
  chiuso (BASSO 2); r. 60, r. 23 e `P3-P7` r. 60 e 155 per "6-15 provato" (BASSO 3).
- **Aperti:** i BASSO 1-3; quello che è nella sezione "NON verificato" (prove a caso, dirette, chip, sintesi).

Giro 7: CRITICO 0, ALTO 0, MEDIO 0, BASSO 3. Esito: **PULITO**.
