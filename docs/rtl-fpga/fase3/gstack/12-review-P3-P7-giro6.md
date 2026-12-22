# gstack `review`, P3-P7 (correzione dopo il giro 5), giro 6 (21/12/2026)

Bersaglio: commit `02f4dd1a` rispetto a `906db119` (ramo `claude/agenti`): `lab/rtl-fpga/fase3/banco/test_n1.py`,
`lab/rtl-fpga/fase3/banco/test_guasti_rtl.py`, `docs/rtl-fpga/fase3/CL-bozza.md`,
`docs/rtl-fpga/fase3/P3-P7-core-rtl.md` (più i due rapporti del giro 5). RTL letto: `fnx_macchina.sv`, `fnx_core.sv`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, questa macchina, Verilator 5.054, 4 core, 21/12; copia, programmi e log in
  `/tmp/gstack-p8-giro6/`; la macchina era carica: un altro revisore girava in parallelo, carico medio 13-17):**
  - lettura riga per riga del diff dei 4 file e dello stato finale di `fnx_macchina.sv` (porta e controllo del
    Vcycle per intero), `fnx_core.sv` (porta dell'host: r. 95-96, 260-329), `banco.cpp` (`scrivi`, `leggi`,
    `corri_rtl`, `br_comando_in_corsa`, `br_leggi`), `rtl.py` (`leggi_host`, `scrivi_host`, `comando_in_corsa`),
    `test_n1.py`, `test_guasti_rtl.py`, contro il contratto di `CL-bozza.md` e la sua tabella riga per riga, e
    contro i rilievi dei due rapporti del giro 5;
  - prove su una copia del commit (`git archive 02f4dd1a` in `/tmp/gstack-p8-giro6/repo`, librerie costruite lì, mai
    in `banco/costruito/` del repo): `test_n1.py` **10 prove passate** (`log/n1.log`); `test_guasti_rtl.py` intero in 3
    processi (`log/guasti_0.log`, `_1`, `_2`): **93 presi, 0 non presi** (sezione "Domanda 3");
  - i 7 guasti nuovi: ognuno preso, e dalla riga che nomina (log dell'autore `/tmp/giro6/guasti_*.log`, e per quello
    col messaggio vuoto la riga trovata con `prog/guasti_miei.py`: `test_n1.py:294`);
  - 12 guasti miei (`prog/guasti_miei.py`, `prog/guasti_miei2.py`: stesso meccanismo di `test_guasti_rtl.py`, cioè le
    sue `prepara` e `prove` con 40 programmi 3 × 3, i 4 larghi e le 10 prove di `test_n1.py`; prima riga "senza guasti:
    tutte le prove passano" in tutti e due): **1 preso, 10 non presi** (log `log/miei.log`, `log/miei2.log`; più il
    guasto dell'autore rifatto per la riga);
  - per i non presi, prove piccole (`prog/prova_contratto.py`, `prog/prova_contratto2.py`, catture QA 001-008 in
    `/tmp/gstack-p8-giro6/qa/`): sul commit danno il valore del contratto (11 su 11), su ogni guasto no.
- **NON verificato:** le prove a caso (`test_caso.py`), `test_dirette.py` e i chip (`prova_v2.py`): il commit non
  tocca nessun file che usano (`git diff --stat 906db119 02f4dd1a -- lab/rtl-fpga/fase3` dà solo `test_n1.py` e
  `test_guasti_rtl.py`; `test_n1` lo importa solo `test_guasti_rtl.py`), quindi vale il giro 4; sintesi e FPGA vera
  (nessuno può oggi).

## Skill e revisore

- Skill: gstack `review` (`~/.claude/skills/gstack/review/SKILL.md` **v1.0.0**, gstack 1.113.1.0, preambolo
  `45dd687aefbf`), modalità "full review" con `--all-specialists`, letta ed eseguita per intero: SKILL.md, preambolo,
  `plan-completion.md`, `full-workflow.md`, `checklist.md`, `references/blocker-gate.md`,
  `references/secondary-flows.md`, `references/specialist-dispatch.md`, `greptile-triage.md`, `review-army.md`,
  `edge-case-audit.md`, `shared-code-reuse.md`, le liste degli specialisti (`testing`, `testing-reliability`,
  `reliability`, `cross-cutting`, `security`, `api-contract`, `data-migration`, `performance`, `state-machines`,
  `maintainability`, `simplification`, `targeted`), QA `exploratory.md`, `scope.md`, `system-functional.md`,
  `templates/functional-report-template.md`.
- Chi: un'istanza di Claude (Opus 5.5) che ha ricevuto i file e le domande del compito. Nessun file del repo cambiato
  tranne questo rapporto; niente commit né push.
- **Specialisti non lanciati come agenti separati:** in questa sessione non c'è lo strumento Agent. Lo strumento della
  skill dice "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
  testing, maintainability, simplification, cross-cutting" (`gstack-review-precision select --all-specialists`,
  `reviewMode: multi-agent`); li ho fatti io, uno per uno, nello stesso filo (tabella in fondo). Anche la verifica dei
  casi limite (Step 4.8) è nello stesso filo. Codex non è installato (`CODEX_MODE: not_installed`): la seconda voce
  della skill manca; il revisore esterno lo lancia chi mi ha lanciato.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO** provati.

La correzione chiude i rilievi del giro 5 per quello che elencavano (errori, Vcycle fatti e ciclo letti in
preparazione, `avvio` scritto in preparazione, scritture dei registri della macchina 2 e 4-15 con il bit 0, bit 63 del
programma riletto): 7 guasti nuovi, tutti presi dalla riga giusta. Il contratto nuovo del ciclo fuori dalla corsa è
quello che fa il RTL (prova sul commit: 5 valori su 5). Non rompe niente. Ma la correzione ha scritto nel contratto e
nella tabella tre cose nuove che le prove non guardano tutte (10 guasti miei non presi, il RTL è giusto in tutti):
il ciclo dopo un Vcycle con VCPL 0 e dopo il reset (BASSO 1), "senza effetto" per le scritture dei registri 2 e 4-15 a
motore non fermo (BASSO 2), "una scrittura non fa niente" nei posti "—" del core (BASSO 3).

## Domanda 1: la correzione chiude i rilievi del giro 5? Sì. Il contratto nuovo del ciclo è quello del RTL

| Rilievo del giro 5 | Correzione (`test_n1.py`) | Guasto nuovo | Preso da (log `/tmp/giro6/`) |
| --- | --- | --- | --- |
| errori letti in preparazione (gstack B1, esterno B1) | r. 257 `assert x == 0b00011` | errori letti 0 in preparazione | `errori letti in preparazione: 0b00000, attesi 0b00011` (r. 257) |
| Vcycle fatti letti in preparazione (gstack B1, esterno B1) | r. 278-279 | Vcycle fatti letti 0 in preparazione | `('Vcycle fatti in preparazione', 0, 6, 0, 5)` (r. 279) |
| ciclo in preparazione: valore non scritto (gstack B1, esterno B1) | contratto r. 59; r. 280-281 | ciclo azzerato all'avvio | `('ciclo in preparazione', 0, 39, 0, 40)` (r. 281) |
| `avvio` scritto in preparazione (gstack B1) | r. 282-283 | avvio scritto in preparazione senza errore | `('avvio scritto in preparazione', 0)` (r. 283) |
| registri 4-15 scritti in corsa (gstack B1) | r. 286-289 (registri 4, 15, 2) | registri 4-15 della macchina scritti in corsa senza errore | `('scrittura in corsa nel registro della macchina', '0x80000004', 8, 0)` (r. 288) |
| (posti "—", nuovo nel contratto r. 43-44) | r. 291-294, 318-322 | Vcycle fatti scritti a motore fermo | messaggio vuoto: `test_n1.py:294` (mio `guasti_miei.py`, `log/miei.log`) |
| bit 63 del programma (gstack B2) | r. 63-65 | programma letto senza il bit 63 | `(0, 0, '0x99999e3fa46d6753')` (r. 65) |

Tempi rifatti dalla porta (`banco.cpp` r. 74-87 e 460-475, `fnx_macchina.sv` r. 55-88): `scrivi(A_AVVIO)` è il
fronte 0 (FERMO → PREP, `pcnt` 0); la preparazione va dal fronte 1 al 4 (`prep_fine` con `pcnt` 3). Con `quando` 1 la
richiesta cade al fronte 2 e la lettura dopo una scrittura al fronte 3: tutte e due in preparazione. Quindi le letture
nuove di r. 257, 278, 280 sono davvero in preparazione; r. 286 con `quando` 8 cade al fronte 9, in corsa (VCPL 40).
Il conto `n0 + 3` di r. 283 è giusto: un Vcycle per r. 278, uno per r. 280, uno per r. 282.

**Il contratto nuovo del ciclo è quello del RTL.** `fnx_macchina.sv`: r. 67 (reset: `ciclo <= '0`), r. 73-74 (alla fine
della preparazione `ciclo <= '0`, anche con VCPL 0), r. 80-81 (in corsa si ferma con `ciclo == vcpl - 1`, senza
cambiarlo), e in FERMO e in PREP fino all'ultimo ciclo nessuno scrive `ciclo`. Quindi fuori dalla corsa vale VCPL − 1
del Vcycle prima, 0 se quel VCPL era 0, 0 dopo il reset: è la frase di `CL-bozza.md` r. 59. Misurato sul commit
(`prog/prova_contratto.py`, cattura QA 001): ciclo dopo il reset **0**; a motore fermo dopo VCPL 40 **39**; in
preparazione dopo VCPL 40 **(39, 39, 0)**; a motore fermo dopo VCPL 0 **0**; in preparazione dopo VCPL 0 **(0, 0, 0)**.
Anche "nei posti — una scrittura non fa niente (a motore fermo senza errore; a motore non fermo vale la regola 1)"
(r. 43-44) è quello che fa il RTL: `fnx_macchina.sv` r. 85-87 scrive solo VCPL ed errori, r. 70 avvia solo con
l'indirizzo 1; `fnx_core.sv` r. 307-309 scrive nello spazio 3 solo la tabella (0-31) e la lunghezza (32); a motore
non fermo `cmd_vietato` (r. 57) accende il bit 0 per ogni scrittura. Misurato: catture 001 e 006 (11 valori su 11).

## Domanda 2: la correzione ha rotto qualcosa? No (provato)

- `test_n1.py` sulla copia del commit: **10 prove passate**. `test_guasti_rtl.py` intero sulla copia: **93 presi, 0
  non presi**, gli stessi nomi dei log dell'autore.
- Le prove nuove sono giuste per il motivo giusto (tempi sopra) e ogni guasto nuovo cambia solo la riga del
  comportamento che nomina (letti nel diff: r. 118-132) ed è preso dall'asserzione di quel comportamento (tabella
  sopra). Il guasto vecchio "avvio scritto in corsa senza errore" (r. 99) ora lo prende prima la riga nuova della
  preparazione (r. 283): il guasto cambia `cmd_vietato` per ogni stato non fermo, quindi è giusto.
- Bit 63: `x = rnd.randrange(1 << 64) | (1 << 63)` e la maschera `& ((1 << 64) - 1)` (r. 63-65). La porta dà un
  `c_longlong` (`rtl.py` r. 128), quindi una parola con il bit 63 torna negativa: la maschera serve e non nasconde
  niente (64 bit di 64). `br_leggi` dà -1 anche per un errore della porta (`banco.cpp` r. 499-501): con la maschera
  diventa 2^64 − 1, uguale a `x` solo se `x` vale 2^64 − 1; con il seme fisso `random.Random(1)` non capita (la
  prova passa e il guasto del bit 63 è preso). Non è un controllo allentato.
- `GATE_SUMMARY` sul bersaglio: un solo hunk di prova che toglie righe (`[49d530313029]`, `test_n1.py` r. 60-65,
  sopra): rende la prova più stretta, non più larga. Nessun rilievo di Gate Integrity.

## Domanda 3: le frasi e i numeri cambiati sono veri? I numeri sì; la tabella riga per riga no in tre righe

| Voce | Documento | Mio |
| --- | --- | --- |
| `test_n1` | 10 prove | 10 funzioni `prova_` (`ast`); "test_n1: 10 prove passate" sulla copia |
| guasti | 93 guasti, 93 presi, 1.658 + 1.697 + 1.805 s (`P3-P7` r. 61) | 93 voci in `GUASTI` (`ast`; 86 prima, 7 nuove nel diff); log dell'autore 31 + 31 + 31 presi, 0 non presi, tempi uguali; mia corsa sulla copia del commit: **31 + 31 + 31 presi, 0 non presi**, stessi 93 nomi dei log dell'autore, nessuno preso per `RuntimeError`, bit 4 acceso ("errori 0b10000"), in 4.515 + 4.551 + 4.653 s con la macchina carica (i tempi del documento sono quelli dei log dell'autore) |
| "Lo stesso dopo il giro 5 (`/tmp/giro6/`: `test_n1.py` 10/10, guasti 93/93)" (`P3-P7` r. 125) | | `/tmp/giro6/n1.log`: "test_n1: 10 prove passate" (due volte); 3 log dei guasti 31/31 ciascuno |
| giro 5 nella tabella (`P3-P7` r. 100) | 0/0/0/2 e 0/0/0/1, PULITO | uguale ai due rapporti del giro 5 |
| riga N1 (`P3-P7` r. 60), parti nuove | registri 2 e 4-15 scritti senza effetto e con il bit 0; posti senza scrittura che non cambiano a motore fermo; programma riletto su 64 bit | il bit 0 sì (r. 286-289); **"senza effetto" no** (BASSO 2); i posti stessi non cambiano: vero (r. 291-294, 318-321); 64 bit: vero |
| `CL-bozza` r. 16 (programma, tutti i 64 bit) | | vero: r. 63-65, guasto del bit 63 preso |
| `CL-bozza` r. 18 (ciclo, "anche VCPL 0") | | **il ciclo dopo un Vcycle con VCPL 0 e dopo il reset non lo legge nessuna prova** (BASSO 1) |
| `CL-bozza` r. 19 (posti senza scrittura: "una scrittura non fa niente") | | **le prove guardano solo il posto scritto, non il resto del core** (BASSO 3) |
| `CL-bozza` r. 23 (regola 1: letture in preparazione errori, Vcycle fatti, ciclo; scritture dei registri 2 e 4-15 "senza effetto e con il bit 0") | | letture: vere (r. 257, 279, 281); **scritture: provato solo il bit 0** (BASSO 2) |
| `P3-P7` r. 144: "nel contratto il valore del ciclo fuori dalla corsa e cosa fa una scrittura nei posti — (provato)" | | provato in parte: BASSO 1 e 3 |

Righe della tabella di `CL-bozza.md` vere: 15, 16, 17, 20, 21, 22, 24-27, e 23 per le letture e per il bit 0. Ogni
riga ha almeno un guasto preso nella lista (anche la 19: "Vcycle fatti scritti a motore fermo").

## Rilievi (provati)

### BASSO 1. Ciclo fuori dalla corsa: "0 se quel VCPL era 0" e "0 dopo il reset" non li legge nessuna prova

- Dove: `docs/rtl-fpga/fase3/CL-bozza.md` r. 59: "ciclo nel Vcycle (in preparazione e a motore fermo: l'ultimo del
  Vcycle prima, cioè il suo VCPL − 1, o 0 se quel VCPL era 0; 0 dopo il reset)"; r. 18: "VCPL, avvio, stato, ciclo,
  Vcycle fatti | ... `prova_porta_della_macchina` (anche VCPL 0)"; `P3-P7-core-rtl.md` r. 144: "(provato)".
- Codice delle prove: il ciclo si legge solo in `prova_registri_della_macchina_in_corsa` r. 213-215 (in corsa e dopo
  un Vcycle con VCPL 40) e in `prova_porta_della_macchina` r. 280-281 (in preparazione dopo un Vcycle con VCPL 40) e
  r. 291-294 (a motore fermo, uguale a prima). Dopo il Vcycle con VCPL 0 (r. 303-308) si leggono solo Vcycle fatti ed
  errori; dopo il reset (`prova_scrivi_e_rileggi` r. 75-76) solo stato e Vcycle fatti. Il banco usa `o_ciclo` solo in
  corsa (`banco.cpp` r. 182-184).
- Prova 1 (guasti non presi, `log/miei.log`):

  ```text
  senza guasti: tutte le prove passano
  NON PRESO G1 ciclo non azzerato dopo un Vcycle con VCPL 0    [242 s]
  NON PRESO G2 ciclo 5 dopo il reset    [244 s]
  NON PRESO G8 ciclo letto in preparazione = VCPL di adesso - 1    [188 s]
  ```

  | Guasto (`fnx_macchina.sv`) | Cambio |
  | --- | --- |
  | G1 | r. 74 `ciclo <= '0;` → `if (vcpl != 0) ciclo <= '0;` |
  | G2 | r. 67 `ciclo <= '0;` → `ciclo <= 32'd5;` |
  | G8 | r. 139 `4'd4: q_reg <= {32'b0, ciclo};` → `(stato == PREP) ? {32'b0, vcpl - 32'd1} : {32'b0, ciclo}` |

- Prova 2 (i guasti cambiano il valore del contratto, il commit no; `prog/prova_contratto.py`): commit 8 su 8
  (cattura 001); G1: "ciclo a motore fermo dopo un Vcycle con VCPL 0: letto 39, contratto 0" e "in preparazione dopo
  un Vcycle con VCPL 0: letto (39, 39, 0), contratto (0, 0, 0)" (cattura 002); G2: "ciclo dopo il reset: letto 5,
  contratto 0" (cattura 003). G8 dà 0xFFFFFFFF in preparazione dopo un Vcycle con VCPL 0 (VCPL − 1 con VCPL 0): lo
  stesso caso di G1.
- Perché solo BASSO: il RTL è giusto (prova 2 sul commit), il banco non usa il registro 4, è lo stesso tipo dei BASSO
  dei giri 3-5 (il testo dice provato, una parte no), ed è una frase nuova di questa correzione.
- Come si sistema: in `prova_porta_della_macchina`, dopo il Vcycle con VCPL 0 (r. 308), `leggi_host(0, A_CICLO) == 0`
  e `comando_in_corsa(0, A_CICLO, 0, 1, solo_lettura=True) == (0, 0, 0)` (VCPL ancora 0); in
  `prova_scrivi_e_rileggi` r. 75, `leggi_host(0, A_CICLO) == 0`; G1 e G2 nella lista (le righe di
  `prog/prova_contratto.py`). Oppure togliere dalla frase le due parti non provate.

### BASSO 2. Registri 2 e 4-15 scritti a motore non fermo: "senza effetto" non lo guarda nessuna prova

- Dove: `CL-bozza.md` r. 23: "regola 1, in preparazione e in corsa: scritture di core e macchina (VCPL, errori, avvio,
  registri 2 e 4-15) **senza effetto** e con il bit 0"; `P3-P7-core-rtl.md` r. 60: "VCPL, errori, avvio e registri 2 e
  4-15 scritti **senza effetto** e con il bit 0". Contratto r. 62-64: a motore non fermo "una scrittura non fa niente".
- Codice: `test_n1.py` r. 286-289:

  ```python
  for a, q in ((0x80000004, 8), (0x8000000F, 1), (0x80000002, 8)):
      x, y, e = m.comando_in_corsa(0, a, 7, q)
      assert e == 1, (...)
  ```

  `x` (letto subito dopo la scrittura) e `y` (dopo il Vcycle) non si guardano, né i Vcycle fatti; per VCPL, errori e
  `avvio` invece sì (r. 217-218, 256-257, 268-269, 283, 300-301). Le combinazioni provate sono 3 (registro 4 in corsa,
  15 in preparazione, 2 in corsa) sulle 26 della frase.
- Prova 1 (guasti non presi, `log/miei2.log` e `log/miei.log`):

  ```text
  NON PRESO G9 scrittura dello stato in corsa ferma il motore    [243 s]
  NON PRESO G10 scrittura del ciclo a motore non fermo scrive il ciclo    [237 s]
  NON PRESO G5 registro 5 scritto in corsa senza errore    [189 s]
  NON PRESO G6 registri 2 e 4 scritti in preparazione senza errore    [191 s]
  ```

  | Guasto (`fnx_macchina.sv`) | Cambio |
  | --- | --- |
  | G9 | dopo `endcase` (r. 84): `if (h_req && macch && h_we && h_addr[3:0] == 4'd2) stato <= FERMO;` |
  | G10 | dopo r. 85: `if (h_req && macch && h_we && occupato && h_addr[3:0] == 4'd4) ciclo <= h_wd[31:0];` |
  | G5 | r. 57: `(!macch \|\| (h_we && h_addr[3:0] != 4'd5))` |
  | G6 | r. 57: `(!macch \|\| (h_we && !(stato == PREP && (h_addr[3:0] == 4'd2 \|\| h_addr[3:0] == 4'd4))))` |

- Prova 2 (`prog/prova_contratto2.py`, catture 006-008): commit 3 su 3 — stato scritto in corsa con `quando` 8:
  (letto dopo, dopo il Vcycle, errori) = **(2, 0, 1)** e Vcycle fatti +1; ciclo scritto in corsa: **(5, 39, 1)**. G9:
  **(0, 0, 1)** e Vcycle fatti +0 (il Vcycle si ferma a metà e non conta); G10: **(7, 39, 1)**.
- Perché solo BASSO: il RTL è giusto (prova 2), nessuno di questi guasti cambia un programma valido; G5 e G6 sono poco
  credibili (nel RTL `cmd_vietato` non dipende dall'indirizzo, r. 57), G9 e G10 aggiungono una scrittura che il RTL
  non ha. Ma la frase dice "senza effetto" e la prova non lo guarda, come per VCPL nel giro 1.
- Come si sistema: nel ciclo di r. 286-289 guardare anche `x`, `y` e i Vcycle fatti (stato in corsa: `(2, 0)`; ciclo
  con `quando` 8: `(5, V − 1)`; registro 15: `(0, 0)`; Vcycle fatti +1 per ogni giro); se si vuole la frase intera,
  il ciclo su tutti i registri 2, 4-15 con `quando` 1 e 8 (26 Vcycle da 40 cicli); G9 e G10 nella lista. Oppure
  scrivere nella frase cosa è provato.

### BASSO 3. Posti "—" del core: "una scrittura non fa niente" è provato solo sul posto scritto

- Dove: `CL-bozza.md` r. 19: "posti senza scrittura (—): una scrittura non fa niente, a motore fermo senza errore |
  `prova_porta_della_macchina` (..., numero e voci del buffer degli XSEND)"; contratto r. 43-44.
- Codice: `test_n1.py` r. 319-322 scrive 0 nel numero (33) e nella voce 0 (4096) e rilegge **solo quei due posti** e
  gli errori; il resto dello spazio 3 (tabella 0-31, lunghezza 32) non si rilegge. Dopo, la macchina non serve più
  (fine della prova).
- Prova 1 (`log/miei.log`):

  ```text
  NON PRESO G3 scrittura nel numero del buffer (33) scrive la lunghezza    [212 s]
  NON PRESO G4 scrittura in una voce del buffer (4096 + i) scrive la tabella    [211 s]
  ```

  | Guasto (`fnx_core.sv`) | Cambio |
  | --- | --- |
  | G3 | r. 309 `else if (h_off == 18'd32) plen <= ...` → `(h_off == 18'd32 \|\| h_off == 18'd33)` |
  | G4 | r. 308 `if (h_off[17:5] == 0) tab[...] <= ...` → `if (h_off[11:5] == 0) tab[...] <= ...` |

- Prova 2 (`prog/prova_contratto.py`): commit "lunghezza dopo una scrittura nel numero del buffer: letto 0, contratto
  0", "tabella[0] dopo una scrittura nella voce 0: letto 4660, contratto 4660" (cattura 001); G3 "letto 7" (cattura
  004); G4 "letto 21845" (cattura 005).
- Per i registri della macchina lo stesso buco è più piccolo: il mio G7 (registro 15 a motore fermo che scrive VCPL) è
  **preso**, ma da `RTL: il Vcycle non finisce` (r. 297), perché VCPL 123 supera la guardia del banco; la riga di
  r. 294 non guarda VCPL.
- Perché solo BASSO: il RTL è giusto (prova 2), il banco non scrive mai in 33 o 4096 + i, ed è una frase nuova.
- Come si sistema: in r. 319-322 rileggere anche lunghezza e tabella (prima e dopo le due scritture) e, in r. 291-294,
  anche VCPL; G3 e G4 nella lista. Oppure scrivere nella riga "il posto scritto non cambia".

## Note (non rilievi: nessun errore provato)

- `CL-bozza.md` r. 19 nomina "registro 15" fra i posti "—", ma la tabella del contratto (r. 46-59) non ha i registri
  6-15: la frase "Nei posti segnati —" non li copre. Non è falso (la regola 1 parla di tutti i registri della
  macchina), è solo più di quello che la tabella dice.
- `P3-P7-core-rtl.md` r. 144: la prova della prima riga dice "7 guasti nuovi", ma uno dei 7 ("programma letto senza il
  bit 63") è della seconda riga (r. 145): per la prima sono 6. Il totale 93 = 86 + 7 è giusto.
- [ADVISORY] Il docstring di `prova_porta_della_macchina` (r. 238-241) non dice delle letture in preparazione, di
  `avvio` in preparazione e dei posti "—"; quello in cima al file (r. 8-9) è come al giro 5. Non è falso.
- [ADVISORY] Il programma dello scontro sul collegamento x è ancora scritto tre volte (r. 145-148, 226-228, 244-246):
  come al giro 5.

## Come è girata la skill

| Passo | Cosa è successo |
| --- | --- |
| Preambolo | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, nessun blocco di istruzioni. |
| Step 0-1 | Ramo `claude/agenti`. Base = `906db119` (dal compito). `gstack-review-log --start review` e `--start edge-case-audit` fatti. `contributor-mode`: spento (autore non classificabile). `gstack-review-precision select`: confronta con HEAD (`937a14d8`), che ha anche lavori di altri thread entrati con i merge (4.967 righe); nel bersaglio i 4 file letti per intero sono quelli in cima. |
| Step 1.5 | Piano = i rilievi dei due rapporti del giro 5 e il messaggio del commit (nessun file in `docs/designs/`, nessuna PR). PLAN COMPLETION: 7 voci su 7 DONE (tabella della domanda 1). Scope Check: CLEAN (`Diff read: full`, 4 file, 12 hunk). Cambi di comportamento non dichiarati: nessuno (il RTL non cambia; le frasi nuove del contratto sono dichiarate in `P3-P7` r. 144). |
| Step 2 / 2.5 | `checklist.md` (PR type: mixed, tutte le categorie), `blocker-gate.md`, `secondary-flows.md`, `specialist-dispatch.md` letti. `REVIEW_BOTS: skip (gh not logged in)`. |
| Step 3.5 | Gate scan: sul bersaglio un hunk di prova che toglie righe (`[49d530313029]`), letto: più stretto, nessun rilievo; gli altri hunk elencati sono di altri thread (fase3a, g0-u0). `banned-terms`: nessuna lista. `approval-classes`: non leggibile (base non su `origin`), nessuna classe dichiarata. |
| Step 3.6 | 2 lezioni caricate, nessuna tocca il diff. Aside non c'è; ricerche web non servivano (nessuna libreria o API da scegliere). |
| Step 4 | Passo critico (Pass 1 e 2): nessun CRITICO. Valori speciali (`-1` di `br_leggi` con la maschera: sopra), effetti globali (`FNX_ISA`, come prima), ordine delle chiamate (`comando_in_corsa`: scrittura, lettura, attesa, rilettura, errori: come prima), condizioni allargate: nessuna. I 3 BASSO sono "Completeness Gaps" (Pass 2). Sideways sweep: per ogni registro della macchina e ogni posto dello spazio 3, in ogni stato (fermo, preparazione, corsa), cercata la lettura o scrittura nelle prove (da qui i rilievi). |
| Step 4.5 specialisti (nello stesso filo) | *testing* / *testing-reliability* / *reliability*: le prove nuove hanno la prova del rosso (7 guasti presi dalla riga giusta); buchi: BASSO 1-3, con le prove già scritte (`prog/`). *state-machines*: `SCOPE_STATE_MACHINE=false`, nessuna macchina di proposte o approvazioni; ho comunque messo in tabella stato del motore × operazione dell'host (sideways sweep): i buchi sono i BASSO. *api-contract*: nessuna firma cambiata: NO FINDINGS. *security* / *targeted*: niente rete, segreti, permessi o spese; `subprocess` con liste: NO FINDINGS. *data-migration*: niente schemi: NO FINDINGS. *design*: non si applica. *performance*: 6 Vcycle da 40 cicli in più: NO FINDINGS. *maintainability*: docstring [ADVISORY]. *simplification*: programma dello scontro ripetuto [ADVISORY]. *cross-cutting*: nessun buco fra le categorie oltre ai BASSO. Punteggio degli specialisti: 10 − 3 × 0,5 = 8,5. |
| Step 4.7 prove | Superficie funzionale (prove a riga di comando). `gstack-qa-evidence` in `/tmp/gstack-p8-giro6/qa/`: catture 001-008 (`complete`, uscita 0): 001 e 006 il commit (contratto rispettato), 002-005 e 007-008 i guasti G1-G4, G9, G10 (contratto rotto). `test_n1.py` e i guasti nei log fuori dalle catture. `materialize` fatto. |
| Step 4.8 casi limite | In linea (niente strumento Agent). `CODEX_MODE: not_installed`: copertura esterna mancante. EDGE-CASE AUDIT (inline): letture e scritture di ogni registro in fermo, preparazione e corsa, primo Vcycle dopo il reset, VCPL 0 e 1, parola di programma tutta a 1 (con il -1 della porta), posti "—" del core e della macchina: niente oltre ai BASSO 1-3. |
| Step 5 | Nessuna correzione (il compito vieta di cambiare i file): solo rapporto. `gstack-review-read`: nessun salto precedente da riusare. |
| Step 5.8 | `gstack-review-log --finish` per `review` (`issues_found`, 0 critici, 3 informativi, `completed: true`) e per `edge-case-audit` (`in-host`, esterno `unavailable`). |

Pre-Landing Review: 3 issues (0 critical, 3 informational)
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/CL-bozza.md:59 — ciclo dopo un Vcycle con VCPL 0 e dopo il reset: nessuna prova lo legge (G1, G2, G8 non presi); anche r. 18 e `P3-P7-core-rtl.md`:144.
- [INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3/banco/test_n1.py:286 — scritture dei registri 2 e 4-15 a motore non fermo: provato solo il bit 0, non "senza effetto" (G9, G10, G5, G6 non presi); frase in `CL-bozza.md`:23 e `P3-P7-core-rtl.md`:60.
- [INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3/banco/test_n1.py:319 — posti "—" del core: si rilegge solo il posto scritto (G3, G4 non presi); frase in `CL-bozza.md`:19 e 43-44.

Gate edits: 1 listed, 1 read, 0 findings (bersaglio `906db119..02f4dd1a`; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: cpp).

## Exploratory QA and Verification Results

Superficie funzionale (prove a riga di comando), rapporto `/tmp/gstack-p8-giro6/qa/report.md`, `materialize`:
`verdict: pass`. Catture 001 e 006 (commit: 11 valori su 11 uguali al contratto), 002-005 e 007-008 (G1-G4, G9, G10:
contratto rotto); checkpoint `exploration-002.json` ... `exploration-008.json` in `/tmp/gstack-p8-giro6/qa/`. Limiti:
`test_n1.py`, `test_guasti_rtl.py` e i guasti contro la suite intera sono nei log, fuori dalle catture.

## Divisione dei punti

- **Confermati:** i rilievi del giro 5 chiusi per quello che elencavano (7 guasti nuovi presi dalla riga giusta); il
  contratto nuovo del ciclo fuori dalla corsa e dei posti "—" è quello che fa il RTL (11 valori su 11 sul commit);
  `test_n1.py` 10/10; i numeri di `P3-P7-core-rtl.md` (10 prove, 93 guasti, tempi, giro 5 nella tabella, `/tmp/giro6/`);
  nessun controllo allentato.
- **Corretti (con la prova):** `CL-bozza.md` r. 18 e 59 per il ciclo dopo VCPL 0 e dopo il reset (BASSO 1); r. 23 e
  `P3-P7` r. 60 per "senza effetto" dei registri 2 e 4-15 (BASSO 2); r. 19 e 43-44 per "una scrittura non fa niente"
  nei posti del core (BASSO 3); `P3-P7` r. 144 "(provato)" per le stesse due frasi.
- **Aperti:** i BASSO 1-3; quello che è nella sezione "NON verificato" (prove a caso, dirette, chip, sintesi).

Giro 6: CRITICO 0, ALTO 0, MEDIO 0, BASSO 3. Esito: **PULITO**.
