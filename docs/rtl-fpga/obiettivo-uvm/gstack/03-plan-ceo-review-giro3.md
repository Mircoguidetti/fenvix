# plan-ceo-review, giro 3: obiettivo 2 (banco UVM vero) in PIANO-v4 (22/12/2026)

Skill gstack `plan-ceo-review` 1.113.1.0, modo HOLD SCOPE; `SKILL.md`, `sections/preamble.md` e `sections/review-sections.md` letti per intero.
Oggetto: `git diff --cached` sopra e8f31180. L'obiettivo è deciso da Mirco e non si ridiscute. Nessun file cambiato tranne questo.

**Verdetto: PULITO. 0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO.**

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** `soglie.py` e `soglie.awk` rifatti: uscite identiche ai due file salvati e fra loro. Numeri citati riletti su PREZZI.md §3.3 e §4, MERCATO.md §4 e §6,
  RISULTATI.md degli agenti, ANALISI.md §1, STIMA.md §4. Le cinque fonti web, rilette oggi.
- **Limite:** le pagine web sono lette con lo strumento che riassume, come ha fatto l'autore. I conti di M1 sono fatti in due modi (python in forma chiusa, awk a passi),
  con programmi miei non salvati nel repository; quelli di M2 usano la formula di `soglie.py`, quelli di B1 un solo programma mio.
- **NON verificato:** velocità di VCS con UVM (serve una licenza); quanto rendono i pacchetti (non esistono); a che ora i clienti lanciano i test.

## Come è stata eseguita la skill

- `gstack-skill-start` non lanciato (controlla gli aggiornamenti e scrive fuori dal progetto): modalità degradata. Niente telemetria, registri, learnings, brain o JSONL:
  **non persistiti**. Lanciati solo `gstack-plan-reality` e `gstack-ceo-mode-handoff`, locali.
- Offerta di `/office-hours` saltata (non si può chiedere). Codex e Aside non installati. Nessuna domanda: scelte "deciso da Claude, da rivedere".

## Rilievi del giro 2: sono corretti davvero?

| Rilievo | Esito |
| --- | --- |
| A1 test di giorni | corretto: 4,03 e 4,87 sono nel testo e nei due programmi. Resta un'ipotesi non scritta sull'ora di lancio (M1) |
| M1 compilazione nel costo | corretto: "tutto compreso", con la durata scritta |
| M2 quale VCS | corretto in PIANO-v4 §2, fase 5 (P3) e OBIETTIVO.md §2 |
| M3 viaggio a ogni ciclo | corretto: righe da 10 µs e requisito di raggruppare |
| M4 "un quarto dei passaggi" | corretto: 2,54-2,68 e 2,06-2,14 tornano con `risultato_soglie.txt` |
| M5 motore minimo | corretto: 2,32 e 2,77 tornano (2,322 e 2,768) |
| B1, B2, B3, B4 | corretti |

## Rilievi

### M1. MEDIO. Soglia e prezzo per i test di giorni valgono solo se il lancio cade a un'ora qualsiasi, notte compresa
**Dove:** PIANO-v4 r. 60-63 (4,0-4,9×, "sotto 5,61-10,76 $/h", "con la durata scritta"); OBIETTIVO.md §3, tabella e punto sui test di giorni.
**Perché:** la formula dà la stessa quota di ore lavorative (8/24 o 40/168) alla corsa di Verilator e alla nostra. Ma chi aspetta lancia in orario di lavoro, e la nostra corsa,
più corta, cade più spesso in orario: si risparmia meno attesa.
**Prova**, stessi dati di `dati.txt`, orario 9-17 dal lunedì al venerdì, media sui lanci in orario, senza compilazione:

| Durata in Verilator | Prezzo massimo a 3× (testo: 5,61-10,76) | S minima a 23 $/h (testo: 4,03-4,87) |
| --- | --- | --- |
| 24 ore | 3,55 | 5,31 |
| 53 ore | 9,15 | 4,62 |
| 86,5 ore | 2,21 | 4,96 |
| 151 ore | 4,53 | 5,18 |

Controesempio: con il prezzo a 5,61 $/h, un test da 24 ore a 3× lanciato lunedì alle 9 costa al cliente 390 $ con noi e 288 $ con Verilator (compilazione compresa).
La durata da sola non decide nemmeno i test corti: 6 ore a 3× e 23 $/h, lancio alle 9: 150 $ contro 183 $ (vinciamo); lancio alle 14: 150 $ contro 99 $ (perdiamo).
**Correzione:** scrivere "durata **e ora di lancio**" nel criterio; per i test di giorni "circa 4,6-5,3× a 23 $/h, e a 3× un prezzo sotto circa 2-9 $/h secondo durata e lancio (STIMATO)";
aggiungere il conto con il lancio in orario a `soglie.py` e `soglie.awk`. La conclusione del testo (vinciamo in tempo, non in costo a 23 $/h) resta giusta.

### M2. MEDIO. In PIANO-v4 il prezzo per i test di giorni e la durata minima usano un 3× che, con il motore al 3×, non si raggiunge
**Dove:** PIANO-v4 r. 52 ("1,9-2,4 ore a 3×") e r. 62-63 ("al 3× [...] sotto 5,61-10,76 $/h"). OBIETTIVO.md §3 dà anche il caso a 2,5×, il piano no.
**Prova:** il criterio chiede di battere anche Verilator con gli stessi pacchetti, e lì "il vantaggio non supera mai il 3× del motore" (OBIETTIVO.md §3). Il valore atteso è 2,54-2,68× con il banco
al 20% e 2,06-2,14× al 50% (OBIETTIVO.md §4). Con la formula `prezzo_max` di `soglie.py`:

| Vantaggio con il banco compreso | Prezzo massimo, 8 su 24 | Prezzo massimo, 40 su 168 |
| --- | --- | --- |
| 3 (testo del piano) | 10,76 | 5,61 |
| 2,68 / 2,54 (banco 20%) | 6,96 / 5,30 | 2,64 / 1,33 |
| 2,14 / 2,06 (banco 50%) | 0,55 / −0,40 | −2,38 / −3,13 |

Con il banco al 50% e pacchetti 4 volte più leggeri i test di giorni non convengono quasi mai, nemmeno gratis. Mirco deciderebbe il prezzo su un numero troppo alto.
**Correzione:** in PIANO-v4 scrivere "con il banco compreso ci aspettiamo 2,5-2,7× (banco al 20%): lì il prezzo per i test di giorni sta sotto 1,3-7,0 $/h e la compilazione si ripaga da
circa 4-5 ore a 2,5×; con il banco al 50% servono prima pacchetti più leggeri o un motore più veloce". Tenere 5,61-10,76 solo come caso migliore.

### B1. BASSO. "Oppure un motore oltre 4-5×" non basta da solo
**Dove:** OBIETTIVO.md §3. **Prova:** 4,03 e 4,87 sono vantaggi con il banco compreso. Contro gli stessi pacchetti, viaggio 2,5 µs e pacchetti 4 volte più leggeri, il banco al 20% chiede un motore da
5,6× e 7,6×; con il banco al 50% 4,87 è impossibile, perché il tetto con motore infinito è 0,625 / (0,125 + 0,0116) = 4,58.
**Correzione:** "oppure un vantaggio con il banco compreso oltre 4-5×: con il banco al 20% vuol dire un motore da circa 5,6-7,6×, con il 50% anche pacchetti più leggeri".

## Step 0

- **0A Premessa.** Problema vero: il cliente aspetta e paga il lavoro intero, banco compreso. Senza pacchetti si resta a 1,4-2,1×.
- **0B Cosa c'è già.** Banco a N agenti, modo 3, corse alternate, formula dei costi: tutti riusati.
- **0C Dove porta.** `chip da solo a 3× → banco con pacchetti misurato a 0 € → prova su FPGA → P3 con licenza`.
- **0D** Nessuna scelta di strada aperta. **0E** `Mode: HOLD SCOPE; approved decisions: obiettivo 2 (deciso da Mirco, 22/12).` No new approach decision was needed.
- **0F e 0H** solo per i modi di espansione. **0G** Documenti e due programmi piccoli: niente da togliere.
- **0I Prime ore.** Ora 1: chip, banco, durata e ora di lancio di riferimento (M1). Ore 2-3: driver e monitor sintetizzabili. Ore 4-5: raggruppare i viaggi. Dopo: prezzo (M2).

| Affermazione | Fonte riletta | Esito |
| --- | --- | --- |
| 2,20 / 1,43 / 5,55 / 13,60; 16,86 e 41,34 | `risultato_soglie.txt`, PREZZI.md §3.3 e §4.1 | giusto |
| 4,03 / 4,87 e prezzi 10,76 / 5,61 / 4,83 / 0,96 | `risultato_soglie.txt` | conto giusto, ipotesi non scritta (M1) |
| compilazione 2.202-2.711 s e 377 s | ANALISI.md §1 | giusto |
| tabella dei pacchetti, 8 righe; 2,96 e 11,84 | `risultato_soglie.txt` | uguale |
| 4 e 21-22 agenti; 43-58% fra le CPU; un quarto dei passaggi | RISULTATI.md degli agenti | giusto |
| GEM 3,20; ESSENT 0,095-0,92; Snyder 0,23-0,42 | MERCATO.md §4 | giusto |
| HyperSim 12/11/2026, 4-16 core; 50% e 90% (2017); 47% e 2 volte; nove chip, 0,5-151 ore, 60-491 volte; 2,3-3, 1,3 e −1,2 | cinque pagine web | uguali al testo |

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
**5. Qualità.** Nessun rilievo sul codice; i due programmi usano lo stesso modello, quindi non controllano l'ipotesi di M1.
**6. Prove.** Misura dei pacchetti ben definita. Per il criterio in costo: M1. **7. Prestazioni.** M2 e B1.
**8. Osservabilità.** Nessun rilievo: resta la regola "senza licenza mai 'battuto VCS'". **9. Messa in uso.** Nessun rilievo: spese e sì sono in sezione 7 e 9.
**10. Lungo termine.** Reversibilità 4/5, nessun rilievo. **11. Design.** SKIPPED (no UI scope).

| Cosa può andare storto | Rimedio nel testo | Chi se ne accorge | Stato |
| --- | --- | --- | --- |
| driver non sintetizzabile | resta sulla CPU | chi costruisce | OK |
| guadagno falso per CPU diverse | stessa sessione, ordine bilanciato | la misura | OK |
| "battuto in costo" per un'ora di lancio favorevole | nessuno | il cliente, dalla fattura | WARNING: M1 |
| prezzo scelto sul 3× pieno | caso a 2,5× solo in OBIETTIVO.md | Mirco, tardi | WARNING: M2 |
| licenza senza HyperSim | si chiede prima | prima dell'acquisto | OK |

## Voce esterna, registro e uscite

**Voce esterna:** non eseguita: Codex non è installato e l'incarico vieta altri agenti. Il revisore esterno del giro 3 resta da fare.

| ID e sezione | Prova | Oggi | Proposto | Stato | Approvazione |
| --- | --- | --- | --- | --- | --- |
| M1 (6) | sopra | testo in stage | correzione sopra | proposta | raccomandata, "deciso da Claude, da rivedere" |
| M2, B1 (7) | sopra | testo in stage | correzioni sopra | proposte | idem |

Approval readiness: PASS come revisione (nessuna correzione scritta come già accettata; righe M1, M2, B1).

**Fuori da questa revisione:** l'obiettivo in sé; il resto di PIANO-v4 non toccato; il piano dei pacchetti, non ancora scritto.
**Distanza dall'ideale:** mancano la misura dei pacchetti, la prova su FPGA e la licenza VCS. **TODO:** zero proposti. **Diagrammi vecchi:** nessuno.

## Implementation Tasks

- [ ] **T1 (P2, CC: ~15 min)** M1: lancio in orario in `soglie.py` e `soglie.awk`, testo in PIANO-v4 §2 e OBIETTIVO.md §3. Verifica: uscite uguali; 3,55 e 5,31 a 24 ore.
- [ ] **T2 (P2, CC: ~5 min)** M2: PIANO-v4 r. 52 e 60-63. Verifica: numeri uguali a `prezzo_max` a 2,54 e 2,68.
- [ ] **T3 (P3, CC: ~2 min)** B1: OBIETTIVO.md §3.

Elenco del giro 2: T1, T2, T3 e T4 fatti (l'ora di lancio passa a T1 qui).

## Reality rows

REALITY: premise-table finding tabella in Step 0, unverified=0, ipotesi sul lancio non scritta (M1) docs/rtl-fpga/PIANO-v4.md:62
REALITY: already-done pass obiettivo e programmi sono solo in stage docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: surface-check pass i due programmi citati esistono e girano lab/rtl-fpga/obiettivo-uvm/soglie.py:1
REALITY: binding-decisions pass ordine UVM poi cocotb rispettato docs/rtl-fpga/PIANO-v4.md:111
REALITY: numbers finding prezzo del piano calcolato su un 3x non raggiungibile (M2) docs/rtl-fpga/PIANO-v4.md:63
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/PIANO-v4.md:1

## Completion Summary

| Voce | Esito |
| --- | --- |
| Modo | HOLD SCOPE |
| Rilievi | 0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO |
| Sezioni 1-10 | tutte valutate; 11 SKIPPED (no UI scope) |
| Errori mappati | 5, buchi critici 0, avvisi 2 |
| Proposte di ampliamento, TODO | 0, 0 |
| Voce esterna | non eseguita |
| Lake Score | N/A (nessuna domanda) |
| Registri gstack | non persistiti (vietato dall'incarico) |

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 3 | ISSUES OPEN (not persisted) | mode: HOLD_SCOPE, 0 critical gaps, 2 MEDIO e 1 BASSO aperti |
| Outside Review | non lanciata | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | non letta | registro gstack non consultato |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | non serve | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | non serve | nessuna interfaccia |

- **OUTSIDE COVERAGE:** nessuna; Codex non installato, altri agenti vietati dall'incarico.
- **VERDICT:** PULITO per la regola del progetto (zero critici, zero alti); eng review required.

**UNRESOLVED DECISIONS:**
- M1, M2, B1: correzioni raccomandate, da applicare o da motivare, e da far rileggere
