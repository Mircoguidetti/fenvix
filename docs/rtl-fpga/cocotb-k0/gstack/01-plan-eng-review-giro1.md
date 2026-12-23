# 01: plan-eng-review sul piano di K0 (cocotb), giro 1 (23/12/2026)

- **Skill:** gstack `plan-eng-review` 1.113.3.0, non modificata; `SKILL.md` e `sections/review-sections.md`.
- **Bersaglio (fisso):** `docs/rtl-fpga/cocotb-k0/PIANO.md`, sha256 `e62baebd…e9d`, non ancora nel ramo (HEAD 8db71281).
- **Prove:** in `/tmp/rev-piano-gstack/`, con Verilator 5.054, cocotb 2.0.1 e `pico.fnxm` `924658ef…` (l'impronta attesa).
- Nessun file del repository cambiato tranne questo rapporto. Niente commit. Non ho letto il rapporto del revisore esterno.

## Esito: NON PULITO

| Critici | Alti | Medi | Bassi |
| --- | --- | --- | --- |
| 0 | 1 | 3 | 3 |

- **Domanda 1 (cocotb regge il guscio?): il piano risponde.** Ho scritto un banco cocotb come lo descrive il piano: tutti
  i valori attesi che ho provato tornano (tabella sotto).
- **Le prove prendono un errore?** Sì per il chip e per il guscio. No in due casi: un test che non è stato eseguito (M1) e
  una sonda messa nel punto sbagliato (M2).
- **La misura isola il costo di cocotb?** Il modo 1 sì, a parte il costo del banco semplice che toglie (1,4-2,0 µs). Il
  modo 2 no: ci mette dentro anche il motore che rallenta (A1).

## Rilievi

### A1. ALTO (sicurezza 8/10): il "modo 2" non misura il costo di cocotb, e il piano non dice quale numero vale

- **Righe:** r. 100, "**Costo di cocotb per ciclo, modo 1** = (`rtl-banco` − `rtl-vuoto` − `rtl-base`) / 621.533. **Modo
  2** = lo stesso con `gus-`"; r. 19, "Un numero MISURATO in µs".
- **Prova (MISURATO):** corse da 100.000 cicli, chip e guscio alternati, stesso banco (`corto.sh`, `corto.txt`,
  `corto2.txt`; conti in `conti.py`, la serie 2 rifatta in awk).

| Serie | Coppie | Modo 1 | Modo 2 | Modo 2 più alto |
| --- | --- | --- | --- | --- |
| 1 | 8 | 54,5 µs | 84,1 µs | 8 volte su 8, di 11,6-54,7 µs |
| 2 | 5 | 44,1 µs | 64,7 µs | 5 volte su 5, di 11,7-25,9 µs |

- cocotb e il banco Python sono gli stessi nei due modi, quindi i 20-30 µs in più non sono "costo di cocotb": vengono
  dal lato guscio. Con il solo clock in C++ di cocotb, senza Python a ogni ciclo, la differenza scende a 7,7 µs.
- **Effetto:** sulla riga lr10, con viaggio 0, esce 1,90 con il modo 1 e 1,71 con il modo 2 (serie 2).
- **Causa:** non l'ho dimostrata. Ipotesi: Python fra un ciclo e l'altro toglie dalla cache i dati del motore.
- **Limite:** sulla macchina girava in parte anche un altro revisore. I valori assoluti non sono da citare; il segno sì,
  perché è lo stesso in 13 coppie su 13.
- **Correzione:** il costo di cocotb è il **modo 1**, ed è quello che va nella riga lr10. Il modo 2 si chiama "cocotb
  davanti al guscio", e "modo 2 − modo 1" si scrive a parte come rallentamento del motore. Aggiungere la variante
  `gus-solo_clock`, che separa il pezzo dovuto a Python: circa 3 minuti in più (STIMATO).

### M1. MEDIO (10/10): `get_results` non dice quanti test sono stati eseguiti

- **Riga:** r. 86, "lo script legge `results.xml` con `get_results` e pretende un test eseguito esattamente. P3 e P4 provano
  anche questo".
- **Causa nel codice:** cocotb scrive in `results.xml` anche i test esclusi dal filtro (`regression.py`,
  `_record_test_excluded`), e `get_results` li conta (`check_results.py` r. 36, `num_tests += 1`).
- **Prova (MISURATO):** modulo con 11 test, uno solo scelto: `get_results` dà `(11, 0)`. Con un nome di test che non esiste
  dà **ancora `(11, 0)`**, il programma non segnala errori e ci mette 0,16 s.
- **Effetto:** chiedere "1 test" fa fallire anche le corse buone. Guardare solo i fallimenti fa passare una corsa vuota, che
  nelle misure sembrerebbe velocissima. P3 e P4 non lo provano: lì il test gira.
- **Correzione:** leggere `results.xml` e pretendere un solo `testcase` senza `<skipped>`, con il nome giusto. Aggiungere una
  prova con un nome inesistente, che deve fallire.

### M2. MEDIO (9/10): P7 passa anche se la sonda è messa nel punto sbagliato

- **Riga:** r. 83, "`sonda` su chip e guscio | stesso conteggio nei due; il numero è il risultato". Il piano non dice che
  cosa si conta.
- **Prova (MISURATO):** ho messo apposta la lettura dopo `ReadOnly` (`sonda_rotta`, 100.000 cicli) e ho contato le letture
  diverse da quella ferma: 0 sul chip e 0 sul guscio, quindi P7 passa. La sonda giusta dà 307.385 letture del valore
  **vecchio** e 0 del nuovo, uguali su chip e guscio.
- **Effetto:** il risultato serve a G3 (r. 69); con la sonda rotta si scriverebbe "si vede il valore nuovo", che è falso.
- **Correzione:** contare "vecchio" e "nuovo" solo nei cicli in cui `mem_valid` cambia, e pretendere vecchio + nuovo =
  307.385. È il numero atteso anche a mano: 2 × 153.693 accessi − 1.

### M3. MEDIO (9/10): `solo_clock` può voler dire due cose, con costi diversi di 4 volte

- **Riga:** r. 70, "cocotb dà solo il clock per 621.533 cicli | da mettere accanto ai 4,7 µs RIPORTATI".
- **Prova (MISURATO, una corsa ciascuna, avvio tolto):**

| Come si aspettano i 621.533 cicli | Costo |
| --- | --- |
| `Timer` unico | 3,3 µs per ciclo |
| `RisingEdge` a ogni ciclo | 14,1 µs per ciclo |
| `Timer` unico, clock in Python (`impl='py'`) | 16,0 µs per ciclo |

- Con il runner di Verilator cocotb 2.0.1 fa il clock in C++ (`clock.py` r. 196), mentre i 4,7 µs sono di cocotb 1.x: non è
  la stessa cosa misurata due volte.
- **Correzione:** scrivere nel piano `Timer` unico e clock predefinito (C++), e accanto ai 4,7 µs "cocotb 1.x, altro clock".

### B1. BASSO (9/10): `banco_discesa`, "legge e scrive lì" porta alla versione sbagliata

- **Riga:** r. 67. Se alla discesa si scrive subito la risposta appena calcolata, il chip la vede un ciclo prima.
- **Prova (MISURATO):** 481.536 cicli e impronta `5e552bce3771c8df`. Scrivendo la risposta calcolata alla discesa
  precedente tornano 621.533 e `68aff4b0567ced7e`. P1 lo prende: si perde solo tempo.
- **Correzione:** scrivere "alla discesa legge le uscite del ciclo e scrive gli ingressi calcolati alla discesa prima".

### B2. BASSO (9/10): la formula del modo 2 si può leggere come una doppia sottrazione

- **Riga:** r. 101, "togliendo lo stesso `rtl-vuoto` più il caricamento del programma del guscio, che `gus-base` ha già
  dentro". Se `gus-base` lo ha già dentro, sottrarlo ancora è sbagliato.
- **Prova (MISURATO):** il caricamento dura 0,005-0,006 s, cioè 0,009 µs per ciclo: il numero non cambia.
- **Correzione:** modo 2 = (`gus-banco` − `rtl-vuoto` − `gus-base`) / 621.533.

### B3. BASSO (8/10): manca una regola per le corse troppo sparse

- **Riga:** r. 91, "5 ripetizioni"; nessun limite allo scarto.
- **Prova (MISURATO):** `gus-base` intero mi ha dato 33,7, 43,4 e 41,3 s, contro i 26,7 s del controllo. Un altro lavoro
  girava insieme e niente nel piano lo segnalerebbe.
- **Correzione:** scrivere lo scarto massimo-minimo e il carico della macchina; sopra il 10% rifare la serie. In G0 lo
  scarto era 1,2-5,7% (`g0-u0/risultati/analisi.txt`).

## Che cosa ho provato e torna

| Prova del piano | Risultato mio |
| --- | --- |
| P1 `banco` e `banco_discesa` sul chip | tutti i valori attesi |
| P2 sul guscio | `banco` passa con tutti i valori (3 corse). `banco_discesa` sul guscio: **non provato** |
| P3 `GUSCIO_ROTTO` | fallisce con "nessun trap in 1000000 cicli" |
| P4 `GUSCIO_SOTTILE` | sbaglia solo l'impronta, `cc24953d101cd4ef` |
| P5 `traccia` su chip e guscio | `05a0b1b32028b015` in tutti e due; sul chip anche con il clock che parte alto |
| P6 `GUSCIO_ISTR` | `banco` va bene, `tutto` = `b642092267ecad95` |
| Ingressi scritti subito invece che dopo il fronte (`Immediate`, solo chip) | preso: 481.536 cicli, impronta diversa |
| Orologio interno contro esterno meno avvio (r. 103) | scarto sotto l'1%. È la stessa corsa: non vede l'errore di A1 |
| Il nostro Python da solo (r. 105) | 1,4-1,6 µs per ciclo: quasi tutto il costo è cocotb |

**Non verificato:** la causa di A1; i tempi su una macchina ferma; `banco_discesa` sul guscio; altri simulatori.

## Come ho seguito la skill

| Passo | Fatto |
| --- | --- |
| Scope gate | bersaglio nominato da chi ha lanciato: niente menu |
| Preamble | sessione `spawned`, telemetria spenta, stato in `/tmp/rev-piano-gstack/stato` |
| Contesto e lezioni passate | nessun dato, nessun documento di progetto; `/office-hours` saltato (regola per sessioni lanciate) |
| Ricerca web | non fatta: nessun rilievo ne dipende, ho letto il codice installato |
| Scope Challenge | complessità: 8 file, 0 servizi, quindi la domanda sulla struttura scatta |
| Sezioni 1-4 | fatte, sotto |
| Voce esterna | **non disponibile** (Codex non c'è); il revisore esterno lo lancia chi mi ha chiamato |
| Scostamenti dalla skill | la copia del piano è sostituita dalla sua impronta; il registro delle decisioni è in forma breve; la lista dei compiti in JSONL non è salvata, perché andrebbe scritta nel repository |

**Righe di realtà:**

REALITY: premise-table finding 9 premesse controllate, unverified=2 docs/rtl-fpga/cocotb-k0/PIANO.md:10
REALITY: already-done pass nessun test cocotb nel ramo, git log fino a 8db71281 docs/rtl-fpga/cocotb-k0/PIANO.md:26
REALITY: surface-check finding get_results non conta i test eseguiti (M1) docs/rtl-fpga/cocotb-k0/PIANO.md:86
REALITY: binding-decisions pass solo K0 e i limiti sui file, come i punti 1-7 del controllo docs/rtl-fpga/cocotb-k0/PIANO.md:3
REALITY: numbers finding il modo 2 non è il costo di cocotb (A1) docs/rtl-fpga/cocotb-k0/PIANO.md:100
REALITY: deferred-asks pass K1 e K2 fuori, detto nel piano docs/rtl-fpga/cocotb-k0/PIANO.md:3
REALITY: pr-count pass un lavoro solo, nessuna divisione docs/rtl-fpga/cocotb-k0/PIANO.md:32

Premesse controllate (9): `runner.test()` fuori da pytest (`runner.py` r. 561-578), opzioni `--vpi --public-flat-rw`,
versione 2.0.1, valori di `tb_base.sv`, impronte di `traccia.txt`, impronta del guscio sottile, impronta di `pico.fnxm`,
numeri di `STIMA.md` §2, `velocita.py`. Non controllate (2): che la 2.1.0 esista (viene dal controllo) e che il costo di UVM
sia di un'altra CPU. Nessun rilievo ne dipende.

**Sezioni:**

1. **Architettura:** 1 rilievo (A1). Due forme confrontate: `picorv32` come modulo principale, oppure un modulo `tb` attorno
   al chip. Tengo la prima: il test non cambia fra chip e guscio.
2. **Qualità del codice:** 2 rilievi (B1, B2). `banco.py` separato da cocotb è giusto: si prova da solo.
3. **Test:** 2 rilievi (M1, M2).
4. **Prestazioni:** 2 rilievi (M3, B3).

```
rtl / guscio --> cocotb (RisingEdge, scrive, ReadOnly, legge) --> banco.py --> esito
  [★★★ P1-P2] valori attesi      [★★★ P3, P4, P6] gusci rotti presi
  [GAP M1] nessun test eseguito  [GAP M2] sonda nel punto sbagliato
misure --> misure.csv --> analisi.py / analisi.awk
  [GAP A1] modo 2 letto come costo di cocotb   [GAP B3] corse troppo sparse
COPERTURA: 5 strade su 9, 4 buchi
```

**Modi di guasto:** corsa vuota presa per buona (M1), silenziosa e senza prova: 1 buco critico secondo la skill, voto MEDIO
qui perché "tutti i valori della domanda 1" (P1) la fermerebbe nelle prove, ma non nelle misure.

**Che cosa esiste già:** guscio, banco semplice, gusci rotti e impronte di G0, riusati bene.
**Fuori:** K1, K2, uscite combinatorie, altri simulatori. **TODOS:** nessuno. **Lavoro in parallelo:** no, un modulo solo.

## Decision ledger

Tutte "**deciso da Claude, da rivedere**": sessione non interattiva, presa la raccomandazione.

| ID | Scelta | Deciso |
| --- | --- | --- |
| R0 | struttura: 8 file come in G0, o meno | 8 file, come `g0-u0/` |
| R1 (A1) | quale numero è "il costo di cocotb" | modo 1; modo 2 a parte; aggiungere `gus-solo_clock` |
| R2 (M1) | come contare i test eseguiti | leggere `<skipped>` e il nome, più una prova con nome inesistente |
| R3 (M2) | atteso di P7 | vecchio + nuovo = 307.385 |
| R4 (M3) | forma di `solo_clock` | `Timer` unico, clock C++ |
| R5 (B1-B3) | testi e regola sullo scarto | correggere come scritto sopra |

Approval readiness: PASS (R0-R5, decisioni automatiche)

## Implementation Tasks

- [ ] **T1 (P1, CC: ~5 min)**: `PIANO.md`, `misura.py`, `analisi.py`/`.awk`: modo 1 come costo, modo 2 a parte, `gus-solo_clock` (A1)
- [ ] **T2 (P1, CC: ~5 min)**: `prove.py`, `misura.py`: contare i test eseguiti, prova con nome inesistente (M1)
- [ ] **T3 (P2, CC: ~3 min)**: `test_pico.py`: sonda con vecchio e nuovo, atteso 307.385 (M2)
- [ ] **T4 (P2, CC: ~2 min)**: `test_pico.py`, `PIANO.md`: `solo_clock` con `Timer` unico (M3)
- [ ] **T5 (P3, CC: ~3 min)**: `PIANO.md`: testi di B1 e B2, regola di B3

## Completion summary

- Step 0: scope accepted as-is
- Reality rows: 7/7, 2 unverified premises
- Architecture 1, Code Quality 2, Test 2 (diagramma fatto, 4 buchi in tutto), Performance 2
- NOT in scope, What already exists: written; TODOS.md: None
- Failure modes: 1 critical gap (M1); Unresolved decisions: 0
- Outside voice: unavailable (Codex assente)
- Parallelization: sequential; Lake Score: N/A

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | - | - |
| Outside Review | Codex | Independent 2nd opinion | 0 | unavailable | - |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN | 7 issues, 1 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | - | - |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | - | - |

- **OUTSIDE COVERAGE:** Codex non disponibile; nessuna copertura esterna in questo rapporto.
- **VERDICT:** ENG non pulita: correggere A1 e rifare il giro. Eng review required.

NO UNRESOLVED DECISIONS
