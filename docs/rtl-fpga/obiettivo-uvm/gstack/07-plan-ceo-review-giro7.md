# plan-ceo-review, giro 7: obiettivo 2 (banco UVM vero) in PIANO-v4 (22/12/2026)

Skill gstack `plan-ceo-review`, modo HOLD SCOPE; `SKILL.md`, `sections/preamble.md`, `checklist.md` e `review-sections.md` letti per intero.
Oggetto: `git diff --cached` sopra e8f31180. L'obiettivo è dato come deciso e non si ridiscute. Nessun file cambiato tranne questo.

**Verdetto: PULITO. 0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO.** I tre rilievi gstack del giro 6 sono corretti davvero. Il MEDIO: P3, come è scritta, non misura VCS sul test di riferimento fissato al giro 6.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** `soglie.py` e `soglie.awk` rifatti: uscite identiche ai file salvati e fra loro. Soglie da 8 ore su lr10, tabella dei pacchetti (viaggio 0 e 2,5 µs), S con R = 4, crescita della
  compilazione e agenti rifatti con un mio programma (attesa contata minuto per minuto). Numeri riletti su `studi/prezzi/PREZZI.md` §3.3, MERCATO.md §4 e §6, RISULTATI.md degli agenti, ANALISI.md §1,
  STIMA.md §4, NUMERI.md, `catene-mux.txt`. Le cinque fonti web, rilette oggi con lo strumento che riassume le pagine, non sull'originale.
- **Limiti:** il mio programma non è salvato nel repository. Le finestre di durata e i prezzi massimi li ho solo letti dalle uscite dei due programmi rifatti, senza un terzo conto.
- **NON verificato:** velocità di VCS con UVM (serve una licenza); quanto rendono i pacchetti (non esistono); la compilazione vera di lr10. Del sì di Mirco ho visto solo la frase citata in REVISIONI.md.

## Come è stata eseguita la skill

- `gstack-skill-start` non lanciato (controlla gli aggiornamenti e scrive fuori dal progetto): modalità degradata. Telemetria, registri, learnings, brain e JSONL non scritti: **non persistiti**.
  Lanciati solo `gstack-plan-reality` e `gstack-ceo-mode-handoff`.
- Offerta di `/office-hours` saltata (non si può chiedere). Aside non usato; Codex non installato. Nessuna domanda: scelte "deciso da Claude, da rivedere".
- Controllo del sistema: nessuno stash, nessun TODOS.md; `git fetch` non fatto.

## Rilievi del giro 6: sono corretti davvero?

| Rilievo | Esito |
| --- | --- |
| gstack M1, due soglie e nessun test di riferimento | **corretto**: PIANO-v4 r. 68-71 e OBIETTIVO.md r. 87-90 fissano 8 ore, lr10, 3 corse, lancio alle 9; la media dei lanci si scrive accanto. Rifatto: 2,33-2,45× alle 9, 3,81-4,07× in media |
| gstack B1, ora e compilazione nel "caso stretto" | **corretto**: PIANO-v4 r. 64-65 e OBIETTIVO.md r. 72-74; dai programmi 2,8-8,8 / 5,3-8,3 ore alle 9, massimo 6,4 / 5,9 alle 11, "nessuna" con 1 corsa |
| gstack B2, prezzo dei test di giorni | **corretto**: OBIETTIVO.md r. 77-78; dai programmi −1,0…3,7 a 2,54× e 2,1…8,9 a 3× |
| esterno (riga 6 di REVISIONI.md): fascia del chip a 64 core | **corretto**: la fascia ora è quella di lr10 con 3 corse |

Il rapporto del revisore esterno del giro 6 non è nel repository: ho controllato solo ciò che ne dice la riga 6.

## Rilievi

### M1. MEDIO. P3, come è scritta, non può dare "battuto VCS" sul test di riferimento
**Dove:** PIANO-v4 r. 604-611 (P3), r. 114 (cosa aspetta P3), r. 759 (voce 11).
**Prova, dal testo:**
- r. 68-70: l'obiettivo è raggiunto se vinciamo contro **tutti** i confronti, VCS compreso, sul test di riferimento: 8 ore in Verilator, lr10 o un chip della stessa taglia, su FPGA vera.
- r. 604-605: P3 si fa "**una volta**: prima su un banco di U5, poi sul banco della UART". r. 637-638: "i banchi pubblici di U5 sono su blocchi, non su chip interi". Il chip di riferimento non c'è.
- r. 114: P3 aspetta G4, un banco di U5 e il sì, non i pacchetti; ma r. 606-607 chiede di misurare VCS "con e senza pacchetti". Se la licenza si prende quando dice la tabella, i pacchetti possono non esserci ancora.
- r. 759: "Per dire 'battuto VCS' serve anche il sì a P3". Mirco può pagare la licenza, vedere P3 riuscita, e non poter dire "battuto VCS".

**Quanto pesa sulla licenza (STIMATO):** 8 ore a 9,27 kHz sono 267 milioni di cicli. Con Verilator a 1 thread a 0,45 kHz (`parendi_tab3.csv`, lr10) e i rapporti di MERCATO.md §4 e §6, VCS a 1 core ci
mette, solo chip, 51,5 ore (media di GEM, 3,20), 13,7 (OpenPiton8, 12,05) o 6,8 (caso peggiore, 24,26), per ogni corsa. La durata della licenza va chiesta sapendo questo.
**Correzione** (deciso da Claude, da rivedere):
1. r. 604-608, aggiungere: "Per l'obiettivo 2 serve anche una misura sul test di riferimento (sezione 2), con gli stessi pacchetti, quando i pacchetti esistono e il chip di riferimento è scelto. Meglio una licenza sola,
   presa allora, che copra tutte e due le misure. A 1 core una corsa può durare da circa 7 a 52 ore (STIMATO): la durata della licenza si chiede con questo numero."
2. r. 114, aggiungere: "per l'obiettivo 2 anche i pacchetti e il chip di riferimento".
3. r. 759: "serve anche il sì a P3 (voce 10), con la misura sul test di riferimento".

### Guardato e non contato come rilievo
- "8 ore in Verilator" non dice con quale dei due banchi. Con il banco al 20% e pacchetti 4 volte più leggeri il Verilator più veloce ci mette 6,8 ore: la soglia alle 9 resta 2,33-2,45×. Non cambia l'esito.
- La compilazione divisa per 3 è un'approssimazione. Con una corsa che la paga intera e due che non la pagano: alle 9 uguale (2,33-2,45×), in media 3,79-4,01× invece di 3,81-4,07×.
- Con la crescita di 4,4 volte la soglia sale a 2,55× e a 2,54× si perdono 0,7 $ a corsa. OBIETTIVO.md r. 68-70 dà il 4,4 e dice di rifare le soglie oltre 2,4 ore.

## Step 0

- **0A Premessa.** Il cliente aspetta e paga il lavoro intero, banco compreso. Senza pacchetti si resta a 1,5-2,1×. Il piano colpisce il problema, non un suo sostituto.
- **0B Cosa c'è già.** Banco a N agenti, modo 3, corse alternate, formula dei costi: tutti riusati, niente rifatto.
- **0C Dove porta.** `chip da solo a 3× → pacchetti misurati a 0 € → prova su FPGA → VCS sul test di riferimento (M1) → obiettivo 2`.
- **0D** Nessuna scelta di strada aperta. **0E** `Mode: HOLD SCOPE; approved decisions: obiettivo 2 (deciso da Mirco, 22/12).` No new approach decision was needed.
- **0F e 0H** solo per i modi di espansione. **0G** Documenti e due programmi piccoli: niente da togliere.
- **0I Prime ore.** Ora 1: chip e banco di riferimento. Ore 2-3: driver e monitor sintetizzabili. Ore 4-5: raggruppare i viaggi. Dopo: misura alternata, soglie sulla quota vera, poi la licenza (M1).

| Affermazione | Fonte riletta | Esito |
| --- | --- | --- |
| 2,3-2,4 e 3,8-4,1; 2,6-3,1 e 4,5-5,8 | programmi e mio conto | uguale |
| finestre di durata e prezzi massimi | `risultato_soglie.txt`, programmi rifatti | uguale al testo |
| pacchetti: 1,98 / 2,86, 7,91 / 11,46, 11,86 / 17,19; 2,54-2,68; 2,06-2,14 | mio conto | uguale |
| motore minimo 2,60; "impossibile" a 10 µs (servirebbe 3,17) | programmi | uguale |
| 5,55; 16,86; 41,34 | PREZZI.md §3.3 e §4 | giusto |
| 2.202-2.711 s, 377 s, 60 ore budget | ANALISI.md §1 | giusto |
| 2,16-3,22 e "fino a 4,4" | `catene-mux.txt`: 160,8 → 2.004 s dà 2,16; 16,3 → 2.004 s dà 4,33 con 1.517.711 operazioni | giusto |
| 4 e 21-22 agenti; 14-22; 43-58%; un quarto dei passaggi | RISULTATI.md degli agenti; mio conto 22,4 / 21,5 e 15,0 / 13,8 | giusto |
| GEM 3,20; ESSENT; Snyder; (S_c − 1) × L; da 0,76× a oltre 11× | MERCATO.md §4 e §6 | giusto |
| HyperSim 12/11/2026, 4-16 core, nessuna velocità; 50% e 90%; 47% e 2 volte (40 M porte); nove chip 0,5-151 ore, 60-491 volte; 2,3-3, 1,3 e −1,2 | cinque pagine web | uguali al testo |

## Sezioni 1-11

**1. Architettura.** M1: manca la freccia dal chip di riferimento a P3. Punto unico di rottura: il guscio; ritorno indietro: driver sulla CPU (piano B).
```
 OGGI   banco UVM (CPU) --ogni ciclo--> guscio --> motore [chip]
 DOPO   banco UVM (CPU) --pacchetti raggruppati--> guscio --> motore [driver+monitor | chip]
 ATTESE G1-G4, U3 -> pacchetti (0 €) -> fase 4 -> prova su FPGA (sì) ----------------+
        G4, U5 -> P3 su blocchi (licenza, sì) ..manca: P3 sul test di riferimento..> +-> "battuto VCS"
```
**2. Errori e rimedi.** Tabella sotto. **3. Sicurezza.** Nessun rilievo: nessun servizio, dato di clienti o chiave nuovi.
**4. Flusso dei dati.** Nessun rilievo: transazione persa, vuota o in ritardo la prende "stesso esito". Nessuna interfaccia utente.
**5. Qualità.** Nessun rilievo sui due programmi. **6. Prove.** M1: la prova contro VCS non è sul test che decide.
**7. Prestazioni e costo.** M1: durata della licenza. **8. Osservabilità.** Nessun rilievo: resta "senza licenza mai 'battuto VCS'".
**9. Messa in uso.** Nessun rilievo oltre M1: spese e sì sono nelle sezioni 7 e 9 del piano. **10. Lungo termine.** Reversibilità 4/5, nessun rilievo. **11. Design.** SKIPPED (no UI scope).

| Cosa può andare storto | Rimedio nel testo | Chi se ne accorge | Stato |
| --- | --- | --- | --- |
| driver non sintetizzabile | resta sulla CPU | chi costruisce | OK |
| guadagno falso per CPU diverse | stessa sessione, ordine bilanciato | la misura | OK |
| ora di lancio scelta dopo | test di riferimento fissato | chi legge il risultato | OK |
| compilazione di lr10 più lunga della stima | N8, poi soglie rifatte | fase 4 | OK |
| licenza senza HyperSim | si chiede prima | prima dell'acquisto | OK |
| licenza usata su blocchi, confronto sul test di riferimento mai fatto | nessuno | alla fine, quando si vuole dire "battuto VCS" | WARNING: M1 |

## Voce esterna, registro e uscite

**Voce esterna:** non eseguita: Codex non è installato e l'incarico vieta altri agenti. Il revisore esterno del giro 7 resta da fare.

| ID e sezione | Prova | Oggi | Proposto | Stato | Approvazione |
| --- | --- | --- | --- | --- | --- |
| M1 (1, 6, 7) | sopra | testo in stage | correzione sopra | proposta | raccomandata, "deciso da Claude, da rivedere" |

Approval readiness: PASS come revisione (nessuna correzione scritta come già accettata; riga M1).

**Fuori da questa revisione:** l'obiettivo in sé; il resto di PIANO-v4 non toccato; il piano dei pacchetti, non ancora scritto.
**Distanza dall'ideale:** mancano la compilazione misurata su un chip grande, la misura dei pacchetti, la prova su FPGA e VCS sul test di riferimento. **TODO:** zero proposti. **Diagrammi vecchi:** nessuno.

## Implementation Tasks

- [ ] **T1 (P2, CC: ~3 min)** M1: PIANO-v4 r. 114, 604-608 e 759. Verifica: P3 nomina il test di riferimento, aspetta i pacchetti per l'obiettivo 2 e dice quanto può durare una corsa.

Elenco del giro 6: T1, T2 e T3 fatti.

## Reality rows

REALITY: premise-table pass tabella in Step 0, unverified=0 docs/rtl-fpga/obiettivo-uvm/OBIETTIVO.md:57
REALITY: already-done pass obiettivo e programmi sono solo in stage, git fetch non fatto docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: surface-check pass i due programmi citati esistono e girano lab/rtl-fpga/obiettivo-uvm/soglie.py:1
REALITY: binding-decisions pass ordine UVM poi cocotb rispettato docs/rtl-fpga/PIANO-v4.md:627
REALITY: numbers pass numeri uguali alle fonti e ai conti rifatti docs/rtl-fpga/obiettivo-uvm/OBIETTIVO.md:59
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/PIANO-v4.md:1

PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=0 verdict=complete

## Completion Summary

| Voce | Esito |
| --- | --- |
| Modo | HOLD SCOPE |
| Rilievi | 0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO |
| Sezioni 1-10 | tutte valutate; 11 SKIPPED (no UI scope) |
| Errori mappati | 6, buchi critici 0, avvisi 1 |
| Proposte di ampliamento, TODO | 0, 0 |
| Voce esterna | non eseguita |
| Lake Score | N/A (nessuna domanda) |
| Registri gstack | non persistiti (vietato dall'incarico) |

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 7 | ISSUES OPEN (not persisted) | mode: HOLD_SCOPE, 0 critical gaps, 1 MEDIO aperto |
| Outside Review | non lanciata | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | non letta | registro gstack non consultato |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | non serve | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | non serve | nessuna interfaccia |

- **OUTSIDE COVERAGE:** nessuna; Codex non installato, altri agenti vietati dall'incarico.
- **VERDICT:** PULITO per la regola del progetto (zero critici, zero alti); eng review required.

**UNRESOLVED DECISIONS:**
- M1: correzione raccomandata, da applicare o da motivare
