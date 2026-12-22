# plan-ceo-review, giro 6: obiettivo 2 (banco UVM vero) in PIANO-v4 (22/12/2026)

Skill gstack `plan-ceo-review`, modo HOLD SCOPE; `SKILL.md`, `sections/preamble.md` e `sections/review-sections.md` letti per intero.
Oggetto: `git diff --cached` sopra e8f31180. L'obiettivo è dato come deciso e non si ridiscute. Nessun file cambiato tranne questo.

**Verdetto: PULITO. 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO.** I rilievi del giro 5 sono corretti davvero. Il MEDIO nasce dalla correzione del giro 5: ora le soglie di costo sono due e
"Raggiunto quando" non dice quale vale.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** `soglie.py` e `soglie.awk` rifatti: uscite identiche ai file salvati e fra loro. Soglie, finestre e prezzi ricontrollati con due miei programmi (python a passi di un minuto, awk a somma
  per giorno); tabella dei pacchetti e agenti al 50% rifatti a parte. Numeri riletti su PREZZI.md §3.3, MERCATO.md §4 e §6, RISULTATI.md degli agenti, ANALISI.md §1, STIMA.md §4, NUMERI.md, `catene-mux.txt`.
  Le cinque fonti web, rilette oggi con lo strumento che riassume le pagine, non sull'originale.
- **Limiti:** i miei due programmi non sono salvati nel repository. I prezzi massimi per durata di B2 vengono da `risultato_soglie.txt`, le durate in più (30 e 72 ore) da un solo mio programma.
- **NON verificato:** velocità di VCS con UVM (serve una licenza); quanto rendono i pacchetti (non esistono); la compilazione vera di lr10. Del sì di Mirco ho visto solo la frase citata in REVISIONI.md.

## Come è stata eseguita la skill

- `gstack-skill-start` non lanciato (controlla gli aggiornamenti e scrive fuori dal progetto): modalità degradata. Niente telemetria, registri, learnings, brain o JSONL: **non persistiti**.
  Lanciati solo `gstack-plan-reality rows` e `gstack-ceo-mode-handoff`, locali.
- Offerta di `/office-hours` saltata (non si può chiedere). Aside e Codex non usati. Nessuna domanda: scelte "deciso da Claude, da rivedere".

## Rilievi del giro 5: sono corretti davvero?

| Rilievo | Esito |
| --- | --- |
| gstack B1, 22 agenti solo sulla prima CPU | **corretto**: PIANO-v4 r. 627-634 "sulla CPU della misura (circa 14-22)", soglie "rifatte sulla quota misurata"; rifatto: 22,4 / 21,5 e 14,9 / 13,8 |
| gstack B2, attesa contata dopo le 17 | **corretto**: colonna "Lancio alle 9" nei due programmi; 2,6-3,1 e 2,3-2,4 tornano |
| gstack B3, 60 ore contro 1,3-2,4 | **corretto**: OBIETTIVO.md r. 67-70, con la compilazione di Verilator (0,2-0,3 ore) e N8 |
| esterno (riga 5 di REVISIONI.md): media dei lanci | corretto nei numeri (3,8-4,1×); lascia aperto M1 qui sotto |
| esterno: "vinciamo" contro chi; fascia 10-24 ore | corretti: "contro Verilator", "Contro VCS non si sa"; riga da 16,5 ore |

Il rapporto del revisore esterno del giro 5 non è nel repository: ho controllato i suoi rilievi solo dalla riga di REVISIONI.md.

## Rilievi

### M1. MEDIO. "Raggiunto quando" non dice quale delle due soglie di costo vale, e il risultato atteso sta in mezzo
**Dove:** PIANO-v4 r. 68 ("tempo e costo sono migliori di tutti i confronti qui sopra") con r. 59-61 ("servono" 2,3-2,4× se parte alle 9 e 3,8-4,1× in media).
**Prova:** test da 8 ore su lr10, 3 corse per compilazione, 23 $/h, S = 2,54 (dentro il 2,5-2,7× atteso a r. 63). Risparmio del cliente per corsa, compilazione bassa / alta, uguale nei due programmi:

| Lancio | Risparmio | Obiettivo in costo |
| --- | --- | --- |
| alle 9 | +18,8 / +7,9 $ | raggiunto |
| alle 10 | −8,3 / −19,2 $ | non raggiunto |
| media dei lanci | servono 3,8-4,1× | non raggiunto |

Con la stessa misura l'obiettivo è raggiunto o no secondo l'ora scelta dopo. OBIETTIVO.md §4 usa la soglia delle 9 (2,45×), il piano non lo dice. L'obbligo di scrivere durata, ora e corse evita l'inganno, non l'ambiguità.
**Correzione** (deciso da Claude, da rivedere): a r. 68 aggiungere "In costo il test di riferimento è: 8 ore in Verilator, lr10, 3 corse per compilazione, lancio alle 9 (soglia 2,45×, `OBIETTIVO.md` §4).
Accanto si scrive sempre il risultato in media sui lanci; se lì si perde, si dice 'più economico solo per i test lanciati la mattina'". Il test si fissa prima della misura.

### B1. BASSO. La frase sul "caso stretto" nel piano sbaglia l'ora e tace la compilazione
**Dove:** PIANO-v4 r. 64-65: "solo in un caso stretto: test da circa 4-5 a 8,5 ore, lanciati alle 9". **Prova** (S = 2,54, 23 $/h, due programmi):
- **"Solo alle 9" è falso:** con la compilazione del 64 core conviene anche alle 10 (da 3,9-4,9 a 7,2-7,4 ore) e alle 11 (fino a 6,0-6,2). Un test da 6 ore lanciato alle 11 fa risparmiare 1,6-5,8 $.
- **Manca la condizione sulla compilazione:** su lr10 con 1 corsa per compilazione non conviene a nessuna durata e a nessuna ora: il caso migliore è −2,2 $ (compilazione bassa) e −14,7 $ (alta).
  OBIETTIVO.md r. 72-74 dice "la compilazione del 64 core", il piano no.

**Correzione:** "test da circa 4-5 a 8,5 ore lanciati alle 9 (fino a circa 6 ore se lanciati alle 11), con il banco al 20% e la compilazione divisa su più corse (3 su lr10); con una corsa sola su lr10 no, a 2,54×".

### B2. BASSO. Per i test di giorni il prezzo massimo è dato solo per 53 ore, il migliore dei quattro calcolati
**Dove:** OBIETTIVO.md r. 77-78 ("da 53 ore 3,7 e 8,9"). **Prova:** `risultato_soglie.txt`, prezzo massimo a 2,54× / 3×, in $/h:

| 24 ore | 53 ore | 86,5 ore | 151 ore |
| --- | --- | --- | --- |
| −0,5 / 2,3 | **3,7 / 8,9** | −1,0 / 2,1 | 0,8 / 4,4 |

A 2,54× con 24 e 86,5 ore il cliente perde anche se regaliamo il prezzo. Chi legge per decidere il prezzo vede solo il caso buono.
**Correzione:** "test di giorni (24-151 ore) da nessun prezzo a 3,7 $/h a 2,54× e da 2,1 a 8,9 a 3×, secondo la durata".

## Step 0

- **0A Premessa.** Problema vero: il cliente aspetta e paga il lavoro intero, banco compreso. Senza pacchetti si resta a 1,5-2,1×.
- **0B Cosa c'è già.** Banco a N agenti, modo 3, corse alternate, formula dei costi: tutti riusati.
- **0C Dove porta.** `chip da solo a 3× → banco con pacchetti misurato a 0 € → prova su FPGA → P3 con licenza`.
- **0D** Nessuna scelta di strada aperta. **0E** `Mode: HOLD SCOPE; approved decisions: obiettivo 2 (deciso da Mirco, 22/12).` No new approach decision was needed.
- **0F e 0H** solo per i modi di espansione. **0G** Documenti e due programmi piccoli: niente da togliere.
- **0I Prime ore.** Ora 1: chip, banco e test di riferimento fissato (M1). Ore 2-3: driver e monitor sintetizzabili. Ore 4-5: raggruppare i viaggi. Dopo: la misura alternata e le soglie sulla quota vera.

| Affermazione | Fonte riletta | Esito |
| --- | --- | --- |
| soglie delle due colonne, 1,3-2,4 e 0,2-0,3 ore, finestre a 2,54× e 3× | `risultato_soglie.txt`, rifatti | giusto; il piano le riassume male (B1) |
| prezzi massimi | idem | giusti, scelta parziale (B2) |
| 5,55; 16,86; 41,34 | PREZZI.md §3.3 | giusto |
| 2.202-2.711 s, 377 s, 60 ore budget | ANALISI.md §1 | giusto |
| 2,16-3,22 | 4,89 M / 1.517.711 = 3,22; 160,8 s e 2.004 s in `catene-mux.txt` | giusto |
| tabella dei pacchetti; 2,54-2,68; 2,06-2,14; motore 2,60 | rifatti per bisezione | uguale |
| 4 e 21-22 agenti; 43-58%; un quarto dei passaggi | RISULTATI.md degli agenti | giusto |
| GEM 3,20; ESSENT; Snyder; (S_c − 1) × L; da 0,76× a oltre 11× | MERCATO.md §4 e §6 | giusto |
| HyperSim 12/11/2026, 4-16 core, nessuna velocità; 50% e 90%; 47% e 2 volte (BFM, SoC da circa 40 M); nove chip 0,5-151 ore, 60-491 volte; 2,3-3, 1,3 e −1,2 | cinque pagine web | uguali al testo |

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
**5. Qualità.** Nessun rilievo sui due programmi. **6. Prove.** M1: il criterio di arrivo. **7. Prestazioni e costo.** B1, B2.
**8. Osservabilità.** Nessun rilievo: resta "senza licenza mai 'battuto VCS'". **9. Messa in uso.** Nessun rilievo: spese e sì sono nelle sezioni 7 e 9 del piano.
**10. Lungo termine.** Reversibilità 4/5, nessun rilievo. **11. Design.** SKIPPED (no UI scope).

| Cosa può andare storto | Rimedio nel testo | Chi se ne accorge | Stato |
| --- | --- | --- | --- |
| driver non sintetizzabile | resta sulla CPU | chi costruisce | OK |
| guadagno falso per CPU diverse | stessa sessione, ordine bilanciato | la misura | OK |
| "raggiunto" dichiarato con l'ora di lancio più comoda | si scrive l'ora, ma non è fissata prima | chi legge il risultato | WARNING: M1 |
| compilazione di lr10 più lunga della stima | N8, poi soglie rifatte | fase 4 | OK |
| licenza senza HyperSim | si chiede prima | prima dell'acquisto | OK |

## Voce esterna, registro e uscite

**Voce esterna:** non eseguita: l'incarico vieta altri agenti. Il revisore esterno del giro 6 resta da fare.

| ID e sezione | Prova | Oggi | Proposto | Stato | Approvazione |
| --- | --- | --- | --- | --- | --- |
| M1 (6) | sopra | testo in stage | correzione sopra | proposta | raccomandata, "deciso da Claude, da rivedere" |
| B1, B2 (7) | sopra | testo in stage | correzioni sopra | proposte | idem |

Approval readiness: PASS come revisione (nessuna correzione scritta come già accettata; righe M1, B1, B2).

**Fuori da questa revisione:** l'obiettivo in sé; il resto di PIANO-v4 non toccato; il piano dei pacchetti, non ancora scritto.
**Distanza dall'ideale:** mancano la compilazione misurata su un chip grande, la misura dei pacchetti, la prova su FPGA e la licenza VCS. **TODO:** zero proposti. **Diagrammi vecchi:** nessuno.

## Implementation Tasks

- [ ] **T1 (P2, CC: ~3 min)** M1: PIANO-v4 r. 68. Verifica: un solo test di riferimento, fissato prima, con la soglia 2,45×.
- [ ] **T2 (P3, CC: ~3 min)** B1: PIANO-v4 r. 64-65. Verifica: ora e compilazione scritte.
- [ ] **T3 (P3, CC: ~2 min)** B2: OBIETTIVO.md r. 78. Verifica: intervalli uguali a `risultato_soglie.txt`.

Elenco del giro 5: T1, T2 e T3 fatti.

## Reality rows

REALITY: premise-table pass tabella in Step 0, unverified=0 docs/rtl-fpga/obiettivo-uvm/OBIETTIVO.md:57
REALITY: already-done pass obiettivo e programmi sono solo in stage docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: surface-check pass i due programmi citati esistono e girano lab/rtl-fpga/obiettivo-uvm/soglie.py:1
REALITY: binding-decisions pass ordine UVM poi cocotb rispettato docs/rtl-fpga/PIANO-v4.md:114
REALITY: numbers finding numeri giusti, riassunti in modo incompleto (M1, B1, B2) docs/rtl-fpga/PIANO-v4.md:64
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/PIANO-v4.md:1

PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=0 verdict=complete

## Completion Summary

| Voce | Esito |
| --- | --- |
| Modo | HOLD SCOPE |
| Rilievi | 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO |
| Sezioni 1-10 | tutte valutate; 11 SKIPPED (no UI scope) |
| Errori mappati | 5, buchi critici 0, avvisi 1 |
| Proposte di ampliamento, TODO | 0, 0 |
| Voce esterna | non eseguita |
| Lake Score | N/A (nessuna domanda) |
| Registri gstack | non persistiti (vietato dall'incarico) |

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 6 | ISSUES OPEN (not persisted) | mode: HOLD_SCOPE, 0 critical gaps, 1 MEDIO e 2 BASSO aperti |
| Outside Review | non lanciata | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | non letta | registro gstack non consultato |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | non serve | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | non serve | nessuna interfaccia |

- **OUTSIDE COVERAGE:** nessuna; altri agenti vietati dall'incarico.
- **VERDICT:** PULITO per la regola del progetto (zero critici, zero alti); eng review required.

**UNRESOLVED DECISIONS:**
- M1, B1, B2: correzioni raccomandate, da applicare o da motivare
