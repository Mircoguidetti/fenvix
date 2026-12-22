# gstack `review`, P3-P7 (correzione dopo il giro 8), giro 9 (22/12/2026)

Bersaglio: commit `132005c5` rispetto a `6a70ec81` (ramo `claude/agenti`): `lab/rtl-fpga/fase3/banco/test_n1.py`,
`lab/rtl-fpga/fase3/banco/test_guasti_rtl.py`, `docs/rtl-fpga/fase3/CL-bozza.md`,
`docs/rtl-fpga/fase3/P3-P7-core-rtl.md` (più i due rapporti del giro 8). RTL (`fnx_macchina.sv`, `fnx_core.sv`),
`banco.cpp` e `rtl.py` non cambiano nel bersaglio (`git show --stat 132005c5`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, questa macchina, Verilator 5.054, 4 core, 22/12; copia, programmi e log in
  `/tmp/gstack-p8-giro9/`; un altro revisore girava in parallelo):**
  - lettura riga per riga del diff dei 4 file, contro il RTL (`fnx_macchina.sv` per intero; buffer degli XSEND e
    porta di `fnx_core.sv`), contro `banco.cpp` (`br_comando_in_corsa`, `br_leggi`), contro il contratto di
    `CL-bozza.md` e contro i rilievi dei due rapporti del giro 8;
  - copia del commit (`git archive 132005c5` in `/tmp/gstack-p8-giro9/repo`, librerie in cartelle temporanee, mai
    `banco/costruito/` del repo); copia dei file del repo uguale al commit per `test_n1.py` e `test_guasti_rtl.py`
    (`diff` vuoto);
  - `test_n1.py` sulla copia: **10 prove passate** (`log/n1.log`, 114 s);
  - `GUASTI` ha **111** voci e `test_n1` 10 funzioni `prova_` (contate da Python); i log dell'autore
    `/tmp/giro9/`: 37 + 37 + 37 presi, 0 non presi, 3.284 + 3.344 + 3.492 s, bit 4 acceso (`errori 0b10000`),
    nessuno preso per `RuntimeError`; i 111 nomi dei log sono esattamente le 111 voci di `GUASTI` (confronto da
    Python); `/tmp/giro9/n1.log`: "10 prove passate";
  - i **7 guasti nuovi** rifatti sulla copia con `prove(40)` intera (40 programmi 3 × 3, i 4 larghi e tutto
    `test_n1.py`): **7 presi**, stessi messaggi dei log dell'autore (`log/pieno_1.log`, `log/pieno_2.log`);
  - gli stessi 7 con il `test_n1.py` di prima della correzione (`6a70ec81`, copia in `banco_vecchio/`), per vedere
    quale riga nuova li prende (`log/vecchio_n1.log`);
  - 4 guasti miei (`prog/guasti_miei.py`): y3 del revisore esterno del giro 8 (avvio letto VCPL solo a motore
    fermo), P1 del gstack del giro 8 (parola del programma scritta solo in preparazione), A0 e A2 (`avvio` che non
    parte con 0, con 2), con `test_n1.py` nuovo e vecchio (`log/miei_n1.log`, `log/vecchio_n1.log`,
    `log/pieno_2.log`);
  - una prova piccola (`prog/prova_contratto.py`, catture QA 001-002 in `/tmp/gstack-p8-giro9/qa/`): sul commit i tre
    punti della correzione danno i valori del contratto; con y3 solo la lettura di `avvio` a motore fermo cambia.
- **NON verificato:** non ho rifatto `test_guasti_rtl.py` intero (111 guasti, circa un'ora in 3 processi): per i 104
  guasti che non cambiano ho letto i log dell'autore; ho rifatto i 7 nuovi. Le prove a caso (`test_caso.py`),
  `test_dirette.py` e i chip (`prova_v2.py`): il commit non tocca nessun file che usano, vale il giro 4. Che i log
  `/tmp/giro9/` siano proprio dei file del commit lo dico dai messaggi (sono quelli delle righe nuove, per esempio
  "avvio con il valore", "valore dopo") e dalla mia corsa di `test_n1.py` sul commit; `n1.log` ha l'ora 05:00, il
  commit è delle 06:00. Sintesi e FPGA vera: nessuno può oggi.

## Skill e revisore

- Skill: gstack `review` (`~/.claude/skills/gstack/review/SKILL.md` **v1.0.0**, preambolo `45dd687aefbf`),
  modalità "full review" con `--all-specialists`, letta ed eseguita per intero: SKILL.md, preambolo,
  `plan-completion.md`, `full-workflow.md`, `checklist.md`, `review-army.md`, `references/blocker-gate.md`,
  `specialist-dispatch.md`, `secondary-flows.md`, `edge-case-audit.md`, `shared-code-reuse.md`, le liste di tutti gli
  specialisti (`testing`, `state-machines`, `maintainability`, `simplification`, `cross-cutting`, `security`,
  `api-contract`, `data-migration`, `performance`, `design-checklist.md`), QA `exploratory.md`, `scope.md`,
  `system-functional.md`.
- Chi: un'istanza di Claude (Opus 5.5) che ha ricevuto i file e le domande del compito. Nessun file del repo cambiato
  tranne questo rapporto; niente commit né push.
- **Specialisti non lanciati come agenti separati:** in questa sessione non c'è lo strumento Agent. Lo strumento della
  skill dice "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
  testing, maintainability, simplification, cross-cutting." (`gstack-review-precision select --all-specialists`); li
  ho fatti io, uno per uno, nello stesso filo (tabella in fondo). Anche la verifica dei casi limite (Step 4.8) è nello
  stesso filo. Codex non è installato (`command -v codex`: niente): la seconda voce della skill manca; il revisore
  esterno lo lancia chi mi ha lanciato.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO** provati.

La correzione chiude i rilievi del giro 8: le tre cose che mancavano ora le guarda una riga nuova di `test_n1.py`, e
ogni riga nuova la rompe un guasto che solo lei prende, tranne una: la lettura di `avvio` a motore fermo (riga nuova
r. 365) è giusta e prende il guasto y3, ma il guasto messo nella lista per lei ("avvio letto come VCPL") lo prende
già la riga di prima, in corsa (BASSO 1). Nessun controllo tolto; il RTL è giusto in tutti i casi (cattura 001).

## Domanda 1: la correzione chiude i rilievi del giro 8? Sì

| Rilievo del giro 8 | Riga nuova | Guasto: `test_n1.py` vecchio (`6a70ec81`) → nuovo |
| --- | --- | --- |
| gstack B1, esterno B1: parola del programma scritta in preparazione, valore non riletto | r. 301-303 (`vecchio` letto a motore fermo, confrontato con `y`) | "programma scritto anche a motore non fermo": **NON PRESO → preso** `('... in un core: valore dopo', '0x180005', 1, 7)`; mio P1 (solo in preparazione, come nel giro 8): preso dallo stesso messaggio (`miei_n1.log`) |
| gstack B2, esterno B2: `avvio` "con qualsiasi valore" | r. 359-364 (scritto con 0, 2, 0xFFFF, 1, un Vcycle ogni volta) | "avvio solo con il bit 0 a 1" e "avvio solo con il valore 1": **NON PRESO → preso** `('avvio con il valore', 0)`; miei A0 `('avvio con il valore', 0)` e A2 `('avvio con il valore', 2)` presi |
| esterno B2: `avvio` "letto 0" a motore fermo | r. 365 | mio y3 (`4'd1: q_reg <= occupato ? 64'b0 : {32'b0, vcpl};`): **NON PRESO → preso** `('avvio letto a motore fermo', 0)` (`vecchio_n1.log`, `miei_n1.log`, `pieno_2.log`). Il guasto della lista per questa riga no: BASSO 1 |
| gstack B3: controllo del buffer degli XSEND perso | r. 351 `assert prima[:3] == letti` | "tabella scritta anche nel buffer degli XSEND": **NON PRESO → preso** `('buffer degli XSEND dopo le scritture della tabella', ['0x1000', '0x1001', '0x1002', '0x0'])` |
| gstack nota: stato e ciclo scritti a motore fermo non più nella lista | i 2 guasti rimessi | presi con il vecchio e con il nuovo da `scrittura a motore fermo in un posto senza scrittura` (r. 316): proteggono una riga che c'era, come chiedeva la nota |
| gstack nota: "registro 15" in `CL-bozza.md` r. 19 | "registri 6-15" | vero: `regm` di r. 311 ha 6-15, scritti con 123 e riletti uguali (r. 313-316) |
| esterno nota: data | "21-22/12" (`CL-bozza.md` r. 9) | vero: le prove della correzione sono del 22/12 (`/tmp/giro9/`) |
| gstack nota: docstring | r. 238-242 | vero: dice il giro "senza effetto", ciclo, posti "—", 6-15 e `avvio` con qualsiasi valore, che la funzione fa |

## Domanda 2: la correzione ha rotto qualcosa? No

- `test_n1.py` sulla copia del commit: **10 prove passate**. I 7 guasti nuovi con `prove(40)` sulla copia: **7 presi**,
  con gli stessi messaggi dei log dell'autore; i log dell'autore danno 111/111.
- **Prove giuste per il motivo giusto.** Cattura 001 (commit): `avvio` scritto con 0, 2, 65.535, 1 → stato 1 subito
  dopo e Vcycle fatti 0→1, 1→2, 2→3, 3→4, `avvio` letto 0 a motore fermo; parola 5 del programma del core 1: prima 0,
  scritta 7 un ciclo dopo l'avvio, dopo 0, errori 1; buffer: `0x50111, 0x20222, 0x90333` prima e dopo le 32 scritture
  della tabella. Sono i valori del contratto (`CL-bozza.md` r. 50, 54, 56, regola 1). Il valore scritto (7) è diverso
  da quello di prima (0), quindi il confronto di r. 303 può fallire (lo fa con il guasto: `y` = 7). Il `vecchio` è
  letto dopo `n0` e prima di `durata`, che prende `c0` dentro: la lettura in più non entra né nella durata né nel conto.
- **I guasti nuovi provano quello che dicono**, dalla riga nuova (tabella della domanda 1), tranne "avvio letto come
  VCPL": quello lo prende anche il `test_n1.py` vecchio, dalla riga r. 307 in corsa (`('scrittura a motore non fermo:
  valore', '0x80000001', 8, 40)`, `vecchio_n1.log`), quindi non prova la riga nuova r. 365 (BASSO 1). I 2 guasti di
  stato e ciclo a motore fermo sono messi in un `always_ff` unico con `stato` e `ciclo` (`fnx_macchina.sv` r. 65-89:
  la riga nuova va dopo l'`if` di una riga di r. 85, non dentro), quindi agiscono davvero; il guasto del buffer è nello
  stesso `always_ff` di `xb` (`fnx_core.sv` r. 292-295). Nessuno dei 111 è preso per errore di compilazione
  (`prepara` e `main` fermano tutto in quel caso) né per `RuntimeError` (0 nei log).
- **Nessun controllo tolto.** `GATE_SUMMARY: listed=4 eligible=1 inspected=1 unread=0 tagged={}`
  (`gstack-gate-diff 6a70ec81`): l'unico hunk che toglie righe è il docstring (`[a79aa906010a]`, una riga cambiata
  in due, nessun controllo). Le righe nuove sono solo aggiunte di `assert` e di una lettura.

## Domanda 3: le frasi e i numeri cambiati sono veri? Sì, tranne una parola della tabella dei rilievi del giro 8 (BASSO 1)

| Voce | Documento | Mio |
| --- | --- | --- |
| `CL-bozza.md` r. 9 | "21-22/12", "10 prove" | vero (date dei log; 10 funzioni, 10 passate) |
| `CL-bozza.md` r. 19 | "registri 6-15 della macchina" | vero (r. 311-316) |
| `P3-P7` r. 61 | 111 guasti, 111 presi, 3.284 + 3.344 + 3.492 s | 111 voci; log dell'autore 37 + 37 + 37 presi, stessi secondi, stessi 111 nomi |
| `P3-P7` r. 103 | giro 8: 0/0/0/3 e 0/0/0/2, PULITO | uguale ai due rapporti del giro 8 |
| `P3-P7` r. 128 | "dopo il giro 8 (`/tmp/giro9/`: `test_n1.py` 10/10, guasti 111/111)" | vero (log) |
| `P3-P7` r. 174 (parola del programma) | riletta e confrontata; guasto "programma scritto anche a motore non fermo" | vero |
| `P3-P7` r. 175 (`avvio`) | "scritto con 0, 2, 0xFFFF, 1: ogni volta un Vcycle; letto 0 \| 3 guasti nuovi" | la prova è vera; **dei 3 guasti nuovi, 2 provano "qualsiasi valore" e il terzo non prova "letto 0" a motore fermo** (BASSO 1) |
| `P3-P7` r. 176 (buffer) | rimesso; guasto "tabella scritta anche nel buffer" | vero |
| `P3-P7` r. 177 (note) | 2 guasti rimessi, "registri 6-15", data | vero |
| `CL-bozza.md` r. 23, regola 1 (non cambiata) | "valore giusto riletto dove il contratto lo dà ... una parola del programma ... in preparazione" | ora vero: r. 303 |
| `CL-bozza.md` r. 56 (non cambiata) | `avvio` "con qualsiasi valore scritto", lettura 0 | ora provati: r. 359-365 |

## Rilievi (provati)

### BASSO 1. La lettura di `avvio` a motore fermo (riga nuova) non ha un guasto nella lista: quello messo per lei lo prende la riga di prima

- Dove: `test_n1.py` r. 365 `assert m.leggi_host(0, A_AVVIO) == 0, ('avvio letto a motore fermo', d)` (nuova);
  `test_guasti_rtl.py` r. 160 `'host: avvio letto come VCPL': (M, "default: q_reg <= '0;", "4'd1: q_reg <= {32'b0,
  vcpl};\n      default: q_reg <= '0;")` (nuovo); `P3-P7-core-rtl.md` r. 175: "`avvio` ... "letto 0" a motore fermo
  senza prova | scritto con 0, 2, 0xFFFF, 1: ogni volta un Vcycle; letto 0 | **3 guasti nuovi**".
- Prova 1 (il guasto della lista non dipende dalla riga nuova): con il `test_n1.py` di `6a70ec81`, che non ha r. 365,
  "avvio letto come VCPL" è già **preso**, da r. 307 in corsa:

  ```text
  log/vecchio_n1.log: preso     host: avvio letto come VCPL  (AssertionError: ('scrittura a motore non fermo: valore', '0x80000001', 8, 40))
  log/pieno_1.log (nuovo): preso     host: avvio letto come VCPL  (AssertionError: ('scrittura a motore non fermo: valore', '0x80000001', 8, 40))
  ```

  È il controllo `c3` che il revisore esterno del giro 8 aveva già trovato preso; il guasto che quel revisore dava per
  la lettura a motore fermo era `y3`, che non è nella lista.
- Prova 2 (la riga nuova funziona, ma solo un guasto fuori dalla lista lo mostra): `y3` (`4'd1: q_reg <= occupato ?
  64'b0 : {32'b0, vcpl};`):

  ```text
  log/vecchio_n1.log (test_n1 di 6a70ec81): NON PRESO y3 avvio letto VCPL a motore fermo  (None)  [115 s]
  log/miei_n1.log    (test_n1 di 132005c5): preso     y3 ...  (AssertionError: ('avvio letto a motore fermo', 0))  [59 s]
  log/pieno_2.log    (prove(40) di 132005c5): preso   y3 ...  (AssertionError: ('avvio letto a motore fermo', 0))  [175 s]
  ```

  Catture QA 001 e 002: commit `avvio_letto_a_motore_fermo: 0` nei 4 casi; `y3` **40** nei 4 casi, tutto il resto
  uguale.
- Perché solo BASSO: il RTL è giusto, la prova è giusta e prende il guasto; manca solo il guasto nella lista. Ma se
  qualcuno togliesse r. 365, la lista resterebbe 111/111, e la tabella dei rilievi del giro 8 dà quella riga per
  provata dai "3 guasti nuovi".
- Come si sistema: mettere `y3` nella lista (al posto di "avvio letto come VCPL" o accanto), oppure scrivere in
  `P3-P7` r. 175 "2 guasti nuovi; letto 0 a motore fermo: nessun guasto della lista".

## Note (non rilievi: nessun errore provato)

- `test_guasti_rtl.py` (r. 266-269, non cambiato dal commit) conta come preso un `RuntimeError` che non è di
  compilazione, mentre `P3-P7` r. 61 dice "Conta come preso solo una differenza col modello o una prova fallita": nei
  log del giro 9 nessun guasto è preso così (0 righe `RuntimeError`), quindi oggi la frase è vera per i numeri.
- I cicli `while m.leggi_host(0, A_STATO) != 0: pass` (anche quello nuovo, r. 362-363) non hanno un limite: un guasto
  che lasciasse il motore sempre acceso fermerebbe la prova invece di farla fallire. È lo schema di prima (r. 250,
  328) e nessuno dei 111 lo fa (tutte le corse finiscono).
- [ADVISORY] I quattro valori scritti (0, 2, 0xFFFF, 1) hanno tutti i bit 16-63 di `h_wd` a 0; un `avvio` che
  partisse solo con quei bit a 0 non lo vedrebbe nessuna prova. Il contratto dice "qualsiasi valore" e il RTL non
  guarda `h_wd` (`fnx_macchina.sv` r. 58): nessun guasto provato, solo un caso in più possibile.

## Come è girata la skill

| Passo | Cosa è successo |
| --- | --- |
| Preambolo | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive` (ma sono un sotto-agente senza utente: dove la skill chiede, ho preso la raccomandazione per le sessioni senza utente), `TELEMETRY: off`, nessun blocco di istruzioni. |
| Step 0-1 | Ramo `claude/agenti`. Base = `6a70ec81` (dal compito; `BASE_REFRESH: stale`, base fissata dal compito). `gstack-review-log --start review` e `--start edge-case-audit` fatti. `contributor-mode`: spento (autore non classificabile). `gstack-review-precision select --all-specialists`: confronta con HEAD (`a73ca087`, un merge con lavori di altri thread: 5.242 righe, `PR_TYPE: mixed`); nel bersaglio i 4 file, letti per intero nelle parti cambiate e intorno. |
| Step 1.5 | Piano = i rilievi dei due rapporti del giro 8 e il messaggio del commit (nessun file in `docs/designs/`, nessuna PR: "Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches)", poi le fonti di riserva). PLAN COMPLETION: 8 voci (tabella della domanda 1), 7 DONE, 1 PARTIAL ("letto 0" a motore fermo: prova fatta, guasto della lista sbagliato, BASSO 1, impatto LOW). Scope Check: REQUIREMENTS MISSING per quella voce (dalle fonti di riserva: nessuna domanda); `Diff read: full`, 4 file, 9 hunk; cambi di comportamento non dichiarati: nessuno (il RTL non cambia). |
| Step 2 / 2.5 | `checklist.md` (PR type: mixed, tutte le categorie), `blocker-gate.md`, `specialist-dispatch.md`, `secondary-flows.md` letti. Nessuna PR: niente commenti di bot. |
| Step 3.5 | Gate scan: `GATE_SUMMARY: listed=4 eligible=1 inspected=1 unread=0 tagged={}`; l'unico hunk letto è il docstring (`[a79aa906010a]`), nessun controllo allentato. `banned-terms`: nessuna lista. `approval-classes`: non leggibile (base non su `origin`), nessuna classe dichiarata. `slop:diff`: non c'è. |
| Step 3.6 | 2 lezioni caricate (costo della lettura N1, modello veloce), nessuna tocca il diff. Ricerche web non servivano (nessuna libreria o API da scegliere). |
| Step 4 | Passo critico (Pass 1 e 2): nessun CRITICO. Valori speciali: `vecchio is None` per i posti della macchina, giusto (`a & 0x80000000`); `br_leggi` dà −1 su errore, ma per la parola del programma le letture riescono (y = 7 col guasto). Effetti globali: nessuno nuovo. Ordine delle chiamate: `n0`, poi `vecchio`, poi `durata` (che misura da `c0` suo): giusto. Condizioni allargate: nessuna. Il BASSO è "Completeness Gaps" / Gate (il guasto della lista non protegge la riga). Sideways sweep: tutte le righe nuove del diff, ognuna con un guasto che solo lei prende (tabella della domanda 1). |
| Step 4.5 specialisti (nello stesso filo) | *testing*: prova del rosso per ogni riga nuova (vecchio `test_n1.py` non prende, nuovo sì), tranne r. 365 per il guasto della lista: BASSO 1. *state-machines*: `SCOPE_STATE_MACHINE=false`; stato del motore × scrittura di `avvio` (fermo: parte con ogni valore; preparazione e corsa: niente, bit 0) coperto da r. 280-307 e 359-365: NO FINDINGS. *api-contract*: nessuna firma cambiata: NO FINDINGS. *security*: niente rete, segreti, permessi o spese: NO FINDINGS. *data-migration*: niente schemi: NO FINDINGS. *design*: `SCOPE_FRONTEND=false`, rilevatore `IMPECCABLE_NOT_AVAILABLE`: non si applica. *performance*: 4 Vcycle da 44 cicli e 15 letture in più: NO FINDINGS. *maintainability*: docstring aggiornato e vero: NO FINDINGS. *simplification*: NO FINDINGS. *cross-cutting*: il buco fra prova e lista dei guasti è il BASSO 1; niente altro. Punteggio degli specialisti: 10 − 1 × 0,5 = 9,5. |
| Step 4.7 prove | Superficie funzionale (prove a riga di comando). `gstack-qa-evidence` in `/tmp/gstack-p8-giro9/qa/`: catture 001 (commit: valori del contratto) e 002 (y3: solo la lettura di `avvio` a motore fermo cambia), `complete`, uscita 0. `materialize`: `verdict: fail`, perché ho classificato 002 `product-defect`: è il RTL con il guasto y3 messo apposta e mostra il buco del BASSO 1, non un difetto del commit (001: `pass`). [checkpoint 002](exploration-002.json) in `/tmp/gstack-p8-giro9/qa/`. `test_n1.py` e le corse dei guasti sono nei log, fuori dalle catture. |
| Step 4.8 casi limite | In linea (niente strumento Agent). Codex non installato: copertura esterna mancante. EDGE-CASE AUDIT (inline): valore scritto uguale a quello di prima (0 contro 7: no), lettura a motore fermo che fallisce (−1 = −1: non succede, la lettura riesce), primo giro del ciclo `avvio` con d = 0 (il guasto lo vede subito), stato letto prima che il motore parta (stato 1 subito dopo, cattura 001), ciclo senza limite (nota): `EDGE-CASE AUDIT (inline): NO FINDINGS` nuovi. |
| Step 5 | Nessuna correzione (il compito vieta di cambiare i file): solo rapporto. `gstack-review-read`: nessun salto precedente da riusare. |
| Step 5.8 | `gstack-review-log --finish` per `review` (`issues_found`, 0 critici, 1 informativo, `completed: true`) e per `edge-case-audit` (`in-host`, esterno `unavailable`). |

Pre-Landing Review: 1 issues (0 critical, 1 informational)
- [INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3/banco/test_guasti_rtl.py:160 — il guasto "avvio letto come VCPL" lo prende già la riga di prima (r. 307, in corsa); la riga nuova `test_n1.py`:365 ("avvio letto 0 a motore fermo") la prova solo y3, che non è nella lista; `P3-P7-core-rtl.md`:175 dice "3 guasti nuovi".

Gate edits: none detected (4 listed, 1 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: cpp)

## Exploratory QA and Verification Results

Superficie funzionale (prove a riga di comando), `/tmp/gstack-p8-giro9/qa/`, `materialize`: `verdict: fail` (002
classificata `product-defect`: è il RTL con il guasto y3 messo apposta; il commit, 001, `pass`). Catture 001 (commit:
valori del contratto nei tre punti della correzione) e 002 (y3: lettura di `avvio` a motore fermo 40 invece di 0);
[checkpoint 002](exploration-002.json). Limiti: `test_n1.py`, i 7 guasti nuovi e i 4 miei contro la suite sono nei
log (`/tmp/gstack-p8-giro9/log/`), fuori dalle catture.

## Divisione dei punti

- **Confermati:** i rilievi del giro 8 chiusi (3 gstack, 2 esterno, e le note): parola del programma riletta (guasto
  della lista e mio P1 presi solo dalla riga nuova), `avvio` con qualsiasi valore (2 guasti della lista e miei A0, A2
  presi solo dalla riga nuova), `avvio` letto 0 a motore fermo (riga nuova giusta: y3 preso solo da lei), controllo
  del buffer rimesso (guasto preso solo dalla riga nuova), 2 guasti di stato e ciclo rimessi, "registri 6-15", data,
  docstring; `test_n1.py` 10/10; 111 guasti, 111 presi nei log, con i tempi del documento; nessun controllo tolto;
  il RTL giusto.
- **Corretti (con la prova):** `P3-P7-core-rtl.md` r. 175 "3 guasti nuovi" per "letto 0" a motore fermo: il terzo
  guasto non prova quella riga (BASSO 1).
- **Aperti:** il BASSO 1; le note; quello che è nella sezione "NON verificato" (corsa intera dei 111 non rifatta,
  prove a caso, dirette, chip, sintesi).

Giro 9: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1. Esito: **PULITO**.
