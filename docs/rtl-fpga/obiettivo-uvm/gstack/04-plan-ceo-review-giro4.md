# plan-ceo-review, giro 4: obiettivo 2 (banco UVM vero) in PIANO-v4 (22/12/2026)

Skill gstack `plan-ceo-review` 1.113.1.0, modo HOLD SCOPE; `SKILL.md`, `sections/preamble.md` e `sections/review-sections.md` letti per intero.
Oggetto: `git diff --cached` sopra e8f31180. L'obiettivo è dato come deciso e non si ridiscute. Nessun file cambiato tranne questo.

**Verdetto: NON PULITO. 0 CRITICO, 1 ALTO, 1 MEDIO, 4 BASSO.** L'obiettivo e la strada dei pacchetti restano in piedi: è sbagliata la soglia di costo sul chip di riferimento, e si corregge.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** `soglie.py` e `soglie.awk` rifatti: uscite identiche ai file salvati e fra loro. Numeri riletti su PREZZI.md §3.3, MERCATO.md §4 e §6, RISULTATI.md degli agenti,
  ANALISI.md §1, STIMA.md §4, NUMERI.md, `catene-mux.txt`, `misura-core-64.txt`. Le cinque fonti web, rilette oggi con lo strumento che riassume.
- **Limiti:** i conti nuovi sono di un mio programma python non salvato nel repository, che con i dati di `dati.txt` ridà le finestre e i prezzi di `risultato_soglie.txt`; solo la soglia di A1
  (2,77 e 2,98) è rifatta anche in awk. La compilazione di lr10 è STIMATA per proporzione: nessuno l'ha misurata.
- **NON verificato:** velocità di VCS con UVM (serve una licenza); quanto rendono i pacchetti (non esistono). Del sì di Mirco ho visto solo la frase citata in REVISIONI.md, non il messaggio a cui rispondeva.

## Come è stata eseguita la skill

- `gstack-skill-start` non lanciato (controlla gli aggiornamenti e scrive fuori dal progetto): modalità degradata. Niente telemetria, registri, learnings, brain o JSONL: **non persistiti**.
  Lanciati solo `gstack-plan-reality` e `gstack-ceo-mode-handoff`, locali.
- Offerta di `/office-hours` saltata (non si può chiedere). Codex e Aside non usati. Nessuna domanda: scelte "deciso da Claude, da rivedere".

## Rilievi del giro 3: sono corretti davvero?

| Rilievo | Esito |
| --- | --- |
| M1 ora di lancio | corretto: durata e ora di lancio nel criterio, conto in orario di lavoro nei due programmi. La soglia di velocità per i test di giorni è sparita invece di essere corretta (B4) |
| M2 il 3× non raggiungibile | **corretto a metà**: OBIETTIVO.md §3 ora dà anche il 2,54×; PIANO-v4 ha solo aggiunto "banco compreso" e tiene il 3× (M1 qui) |
| B1 "motore oltre 4-5×" | corretto: la frase non c'è più |

## Rilievi

### A1. ALTO. Le soglie di costo mettono insieme la velocità di lr10 e la compilazione di un chip circa 3,2 volte più piccolo
**Dove:** PIANO-v4 r. 59-62 ("almeno 2,35-2,40×", "da circa 2-2,5 a 10 ore"); OBIETTIVO.md §3 (tabella, finestre a 3× e 2,54×) e §4 (2,40× come soglia; "2,54-2,68× [...] sopra la soglia").
**Prova:**
- `dati.txt`: `TVER` e `K` sono di lr10; `CN1`, `CN2` e `CV` sono del Rocket a 64 core (ANALISI.md §1).
- Il 64 core ha 1.517.711 operazioni (`misura-core-64.txt`), lr10 circa 4,89 milioni (STIMATO, NUMERI.md §2): 3,22 volte.
- Quanto cresce la compilazione: dal Rocket grande (32.565 operazioni, 160,8 s) al 64 core (1.470.854, 2.004-2.474 s) l'esponente è 0,66-0,72 (`catene-mux.txt`; i 2.474 s sono la corsa intera).
  Su lr10 fa 2,2-2,3 volte; in proporzione, 3,2. Stesso fattore dato anche a Verilator:

| Compilazione su lr10 (STIMATO) | Soglia per 8 ore, formula di `soglie.py` | Finestra a 2,54×, lancio alle 9 | Finestra a 2,68× | Finestra a 3× |
| --- | --- | --- | --- | --- |
| testo di oggi, 0,61-0,75 h | 2,35-2,40 | 3,9-8,5 / 4,9-8,4 ore | 2,9-9,1 / 3,7-8,9 | 2,0-10,3 / 2,5-10,1 |
| × 2,16-2,32: 1,3-1,75 h | **2,55-2,71** | **nessuna** | 6,2-8,1 ore / nessuna | 4,2-9,2 / 5,7-8,6 ore |
| × 3,22: 2,0-2,4 h | **2,77-2,98** | **nessuna** | **nessuna** | 6,2-8,2 ore / nessuna |

Le 9 sono il caso migliore. Quindi per una corsa a compilazione, sul chip di riferimento, il 2,54× non fa costare meno e il 2,68× quasi mai: "sopra la soglia" si rovescia. Con la soglia a 2,77 il banco al 20% deve pesare 5,7 volte meno (viaggio 0)
o 34 volte meno (2,5 µs), non 1,75 e 2,42: la misura a 0 € direbbe "passa" quando non passa. OBIETTIVO.md avverte che "su un chip più grande sale", ma sposta solo la durata minima;
la soglia e la finestra no, e il piano non avverte.
**Correzione (il risultato è vicino, e si può arrivare):**
1. Scrivere che 2,35-2,40× vale per un chip come il Rocket a 64 core, e che su lr10 la stima è 2,55-2,98× per una corsa da 8 ore a compilazione.
2. Dire come ci si arriva: con 3 corse da 8 ore in orario per ogni compilazione la soglia su lr10 torna a 2,36-2,41 (proporzione piena); oppure, con una corsa sola, banco al 20% e pacchetti 4 volte più leggeri,
   un motore da 2,8-3,7×; oppure una compilazione più veloce.
3. Mettere nel criterio "durata, ora di lancio **e corse per compilazione**". Aggiungere la riga di lr10 a `soglie.py` e `soglie.awk` e rifare con quella la tabella di §4.

### M1. MEDIO. Il piano dice dove vinciamo in costo "se arriviamo al 3× banco compreso", che con il motore al 3× non si raggiunge
**Dove:** PIANO-v4 r. 62. È la metà non corretta di M2 del giro 3.
**Prova:** il criterio (r. 56-57) chiede di battere anche Verilator con gli stessi pacchetti. Lì il vantaggio è (b/R + 1 − b) / (b/R + (1 − b)/3 + v): con R infinito fa 3,00 a viaggio 0 e 2,81 a 2,5 µs, quindi
con un banco vero sta sempre sotto 3. Il valore atteso è 2,54-2,68 (banco 20%) e 2,06-2,14 (banco 50%), OBIETTIVO.md §4. Anche con la compilazione del testo di oggi, a 2,54× la finestra è 4-5 / 8,5 ore,
non 2-2,5 / 10; a 2,06 e 2,14× non c'è nessuna durata a nessuna ora di lancio (provate da 0,1 a 168 ore, lunedì dalle 9 alle 16).
**Correzione:** in PIANO-v4: "ci aspettiamo 2,5-2,7× con il banco al 20%: lì vinciamo in costo da circa 4-5 a 8,5 ore su un chip come il Rocket a 64 core, lanciato alle 9; con il banco al 50% (2,1×) vinciamo in tempo ma
non in costo, finché i pacchetti non sono più leggeri o il motore più veloce. Il 3× è il limite". Rifare i numeri con A1.

### B1. BASSO. "Lanciati al mattino" vale solo alle 9
**Dove:** PIANO-v4 r. 62-63. **Prova:** a 3×, prezzo 23 $/h, compilazione di oggi, la finestra finisce a 10,1-10,3 ore con il lancio alle 9, 8,7-8,9 alle 10, 7,3-7,5 alle 11, 5,9-6,1 alle 12.
**Correzione:** "lanciati alle 9" (come OBIETTIVO.md §3), oppure "fino a 7-10 ore secondo l'ora del mattino".

### B2. BASSO. "Più dell'effetto da vedere con il banco al 20%" non è più vero con la soglia nuova
**Dove:** PIANO-v4 r. 628-629. **Prova:** la CPU sposta il costo di 1,43-1,58 volte; con la soglia a 2,40 l'effetto da vedere è 1,75-2,42 volte (OBIETTIVO.md §4). Era vero con la soglia di prima (1,13-1,40 volte).
La regola "stessa sessione, corse alternate" resta giusta. **Correzione:** "abbastanza da coprire gran parte dell'effetto da vedere (1,75-2,42 volte)".

### B3. BASSO. La misura con 1, 4 e 8 agenti non arriva al banco al 50% con cui va confrontata
**Dove:** PIANO-v4 r. 624-630. **Prova:** con 8 agenti la quota è 28,4-30,0% sulla prima CPU e 36,9-38,8% sulla seconda (RISULTATI.md degli agenti); il 50% arriva a circa 21-22 agenti. Le soglie di §4 sono solo per 20% e 50%.
**Correzione:** aggiungere un punto a circa 22 agenti, oppure calcolare la soglia sulla quota misurata: con la soglia a 2,40, a quota 30% servono 3,00-4,16 volte, a 38,8% 4,44-6,15.

### B4. BASSO. Per i test di giorni manca il numero da raggiungere
**Dove:** OBIETTIVO.md §3 ("la strada vera è un vantaggio più grande") e PIANO-v4 r. 63-64. Il cliente scelto ha test di giorni e il testo non dice quanto più grande.
**Prova:** con il modello di `soglie.py` (media dei 40 lanci, 23 $/h, compilazione di oggi) servono 5,6× a 24 ore, 4,7× a 53, 5,0× a 86,5 e 5,2× a 151.
**Correzione:** scrivere "circa 4,7-5,7× banco compreso (STIMATO)" e aggiungere la riga ai due programmi.

## Step 0

- **0A Premessa.** Problema vero: il cliente aspetta e paga il lavoro intero. Senza pacchetti si resta a 1,5-2,1×.
- **0B Cosa c'è già.** Banco a N agenti, modo 3, corse alternate, formula dei costi: tutti riusati.
- **0C Dove porta.** `chip da solo a 3× → banco con pacchetti misurato a 0 € → prova su FPGA → P3 con licenza`.
- **0D** Nessuna scelta di strada aperta. **0E** `Mode: HOLD SCOPE; approved decisions: obiettivo 2 (deciso da Mirco, 22/12).` No new approach decision was needed.
- **0F e 0H** solo per i modi di espansione. **0G** Documenti e due programmi piccoli: niente da togliere.
- **0I Prime ore.** Ora 1: chip, banco, durata, ora di lancio e corse per compilazione (A1). Ore 2-3: driver e monitor sintetizzabili. Ore 4-5: raggruppare i viaggi. Dopo: banco al 50% (B3).

| Affermazione | Fonte riletta | Esito |
| --- | --- | --- |
| 2,20; 5,55; 16,86 e 41,34 | `risultato_soglie.txt`, PREZZI.md §3.3 | giusto |
| 2,35-2,40; 2,52-2,63; finestre e prezzi massimi | `risultato_soglie.txt`, rifatti da me | conto giusto, chip diverso da lr10 (A1) |
| 2.202-2.711 s e 377 s | ANALISI.md §1 | giusto per il Rocket a 64 core |
| tabella dei pacchetti, 2,54-2,68 e 2,06-2,14, motore sopra 2,54 | `risultato_soglie.txt` | uguale |
| 4 e 21-22 agenti; 43-58%; un quarto dei passaggi | RISULTATI.md degli agenti | giusto |
| GEM 3,20; ESSENT 0,095-0,92; Snyder 0,23-0,42; (S_c − 1) × L | MERCATO.md §4 e §6 | giusto |
| HyperSim 12/11/2026, 4-16 core, nessuna velocità; 50% e 90% (2017); 47% e 2 volte; nove chip 0,5-151 ore, 60-491 volte; 2,3-3, 1,3 e −1,2 | cinque pagine web | uguali al testo |

## Sezioni 1-11

**1. Architettura.** Nessun rilievo. Punto unico di rottura: il guscio; ritorno indietro: driver sulla CPU (piano B).
```
 OGGI   banco UVM (CPU) --ogni ciclo--> guscio --> motore [chip]
 DOPO   banco UVM (CPU) --pacchetti raggruppati--> guscio --> motore [driver+monitor | chip]
 ATTESE G1-G4, U3 -> pacchetti (0 €) -> fase 4 -> prova su FPGA (sì) -> P3 con licenza (sì) -> "battuto VCS"
        N5 solo per più clock o reset asincrono
```
**2. Errori e rimedi.** Tabella sotto. **3. Sicurezza.** Nessun rilievo: nessun servizio, dato di clienti o chiave nuovi.
**4. Flusso dei dati.** Nessun rilievo: transazione persa, vuota o in ritardo la prende "stesso esito". Nessuna interfaccia utente.
**5. Qualità.** Nessun errore di codice; i due programmi usano gli stessi ingressi, quindi non vedono A1. **6. Prove.** B2, B3. **7. Prestazioni e costo.** A1, M1, B1, B4.
**8. Osservabilità.** Nessun rilievo: resta "senza licenza mai 'battuto VCS'". **9. Messa in uso.** Nessun rilievo: spese e sì sono in sezione 7 e 9.
**10. Lungo termine.** Reversibilità 4/5, nessun rilievo. **11. Design.** SKIPPED (no UI scope).

| Cosa può andare storto | Rimedio nel testo | Chi se ne accorge | Stato |
| --- | --- | --- | --- |
| driver non sintetizzabile | resta sulla CPU | chi costruisce | OK |
| guadagno falso per CPU diverse | stessa sessione, ordine bilanciato | la misura | OK |
| pacchetti giudicati buoni con la soglia di un chip più piccolo | avvertenza solo sulla durata minima | il cliente, dalla fattura | WARNING: A1 |
| cliente scelto sul 3× pieno | caso a 2,54× solo in OBIETTIVO.md | Mirco, tardi | WARNING: M1 |
| licenza senza HyperSim | si chiede prima | prima dell'acquisto | OK |

## Voce esterna, registro e uscite

**Voce esterna:** non eseguita: l'incarico vieta altri agenti. Il revisore esterno del giro 4 resta da fare.

| ID e sezione | Prova | Oggi | Proposto | Stato | Approvazione |
| --- | --- | --- | --- | --- | --- |
| A1, M1, B1, B4 (7) | sopra | testo in stage | correzioni sopra | proposte | raccomandate, "deciso da Claude, da rivedere" |
| B2, B3 (6) | sopra | testo in stage | correzioni sopra | proposte | idem |

Approval readiness: PASS come revisione (nessuna correzione scritta come già accettata; righe A1, M1, B1-B4).

**Fuori da questa revisione:** l'obiettivo in sé; il resto di PIANO-v4 non toccato; il piano dei pacchetti, non ancora scritto.
**Distanza dall'ideale:** mancano la compilazione misurata su un chip grande, la misura dei pacchetti, la prova su FPGA e la licenza VCS. **TODO:** zero proposti. **Diagrammi vecchi:** nessuno.

## Implementation Tasks

- [ ] **T1 (P1, CC: ~15 min)** A1: riga lr10 e corse per compilazione in `dati.txt`, `soglie.py`, `soglie.awk`; testo in PIANO-v4 §2 e OBIETTIVO.md §3-§4. Verifica: uscite uguali; 2,77 e 2,98 con × 3,22.
- [ ] **T2 (P2, CC: ~5 min)** M1 e B1: PIANO-v4 r. 62-63. Verifica: numeri uguali alle finestre dei programmi a 2,54×.
- [ ] **T3 (P3, CC: ~5 min)** B2, B3, B4: PIANO-v4 r. 624-630, OBIETTIVO.md §3.

Elenco del giro 3: T1 e T3 fatti; T2 a metà, passa a T2 qui.

## Reality rows

REALITY: premise-table finding tabella in Step 0, unverified=0, compilazione di un chip diverso da lr10 (A1) lab/rtl-fpga/obiettivo-uvm/dati.txt:12
REALITY: already-done pass obiettivo e programmi sono solo in stage docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: surface-check pass i due programmi citati esistono e girano lab/rtl-fpga/obiettivo-uvm/soglie.py:1
REALITY: binding-decisions pass ordine UVM poi cocotb rispettato docs/rtl-fpga/PIANO-v4.md:111
REALITY: numbers finding soglia e finestra di costo non valgono sul chip di riferimento (A1, M1) docs/rtl-fpga/PIANO-v4.md:60
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/PIANO-v4.md:1

## Completion Summary

| Voce | Esito |
| --- | --- |
| Modo | HOLD SCOPE |
| Rilievi | 0 CRITICO, 1 ALTO, 1 MEDIO, 4 BASSO |
| Sezioni 1-10 | tutte valutate; 11 SKIPPED (no UI scope) |
| Errori mappati | 5, buchi critici 0, avvisi 2 |
| Proposte di ampliamento, TODO | 0, 0 |
| Voce esterna | non eseguita |
| Lake Score | N/A (nessuna domanda) |
| Registri gstack | non persistiti (vietato dall'incarico) |

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 4 | ISSUES OPEN (not persisted) | mode: HOLD_SCOPE, 0 critical gaps, 1 ALTO, 1 MEDIO e 4 BASSO aperti |
| Outside Review | non lanciata | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | non letta | registro gstack non consultato |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | non serve | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | non serve | nessuna interfaccia |

- **OUTSIDE COVERAGE:** nessuna; altri agenti vietati dall'incarico.
- **VERDICT:** NON PULITO per la regola del progetto (un ALTO); eng review required.

**UNRESOLVED DECISIONS:**
- A1, M1, B1, B2, B3, B4: correzioni raccomandate, da applicare o da motivare, e da far rileggere
