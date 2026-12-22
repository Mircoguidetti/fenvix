# plan-ceo-review, giro 8: obiettivo 2 (banco UVM vero) in PIANO-v4 (22/12/2026)

Skill gstack `plan-ceo-review` 1.113.1.0, modo HOLD SCOPE; `SKILL.md`, `sections/preamble.md`, `checklist.md` e `review-sections.md` letti per intero.
Oggetto: `git diff --cached` sopra e8f31180. L'obiettivo è dato come deciso e non si ridiscute. Nessun file cambiato tranne questo.

**Verdetto: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO.** I rilievi del giro 7 sono corretti davvero.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** `soglie.py` e `soglie.awk` rifatti: uscite identiche ai file salvati e fra loro. Con un mio programma (attesa contata minuto per minuto) rifatti: soglie da 8 ore su lr10,
  prezzi massimi, S con R = 4, motore minimo, cicli e ore di VCS, crescita della compilazione. Numeri riletti su PREZZI.md §3.3 e §5, MERCATO.md §4 e §6, RISULTATI.md degli agenti, ANALISI.md §1,
  RISULTATI-A2.md §3, NUMERI.md, STIMA.md §4-5, `catene-mux.txt`, `parendi_tab3.csv`. Le cinque fonti web rilette oggi, con lo strumento che riassume le pagine, non sull'originale.
- **Limiti:** il mio programma non è salvato nel repository. Le finestre di durata (3-5, 8-9 ore) le ho lette dai due programmi rifatti, senza un terzo conto.
- **NON verificato:** velocità di VCS con UVM (serve una licenza); quanto rendono i pacchetti (non esistono); la compilazione vera di lr10. Del sì di Mirco ho visto solo la frase citata in REVISIONI.md.

## Come è stata eseguita la skill

- `gstack-skill-start` non lanciato (controlla gli aggiornamenti e scrive fuori dal progetto): modalità degradata. Telemetria, registri, learnings, brain e JSONL non scritti: **non persistiti**.
  Lanciati solo `gstack-plan-reality` e `gstack-ceo-mode-handoff`.
- Offerta di `/office-hours` saltata (non si può chiedere). Aside e Codex non installati. Nessuna domanda: scelte "deciso da Claude, da rivedere".
- Controllo del sistema: nessuno stash, nessun TODOS.md; `git fetch` non fatto. Nessun segreto nel diff in stage (ricerca di chiavi e token: zero righe).

## Rilievi del giro 7: sono corretti davvero?

| Rilievo | Esito |
| --- | --- |
| gstack M1, P3 non poteva dire "battuto VCS" | **corretto** nei tre punti: PIANO-v4 r. 118 (P3 aspetta pacchetti, chip di riferimento e fase 4), P3 in fase 5 (r. 611-614: un blocco non basta, serve il test di riferimento, una licenza sola, 7-52 ore a corsa), voce 11 della sezione 9. Rifatto: 267,0 milioni di cicli, 51,5 e 6,8 ore |
| esterno: "il 3× dà il margine" | **corretto**: 2,69-2,87× in PIANO-v4 §2 e OBIETTIVO.md §4; mio conto 2,694 / 2,874, e 3,84 / 4,22 con il banco al 50% |
| esterno: stima di lr10 sostituita | **corretto**: 0,56-1,11 oggi e 0,56-1,63 con A2 sono i capi della tabella di RISULTATI-A2.md §3; la 2,74-3,26× di PREZZI.md §5 usa un VCPL riscalato, più vecchio |
| esterno: fasce dei test di giorni | **corretto**: ogni mezz'ora da 24 a 151 ore, 4,6-5,6×; prezzi −2,0…5,3 e 1,6…9,1 |
| esterno: "vinciamo in tempo" senza compilazione | **corretto**: scritto in PIANO-v4 §2 e OBIETTIVO.md §2, con il pareggio a 1,8-3,4 e 2,1-4,1 ore |
| esterno: nota in STIMA.md | **corretto**: nota sotto la strada B, vale anche per la riga della §5 |

Il rapporto del revisore esterno del giro 7 non è nel repository: ho controllato solo ciò che ne dice la riga 7.

## Rilievi

### B1. BASSO. Il prezzo massimo per i test da 4 e 8 ore è dato solo con la compilazione più corta
**Dove:** OBIETTIVO.md §3, "Come si allarga il caso": "compilazione del 64 core: test da 4 ore 12,6 $/h a 2,54× e 21,6 a 3×; da 8 ore 3,0 e 9,4".
**Prova:** il testo dà la compilazione del 64 core come 2.202-2.711 s, ma `soglie.py` stampa il prezzo massimo solo per 2.202 s ("compilazione 2202 s: prezzo massimo…"). Rifatto con i due capi, $/h:

| Test | 2,54×: 2.202 s / 2.711 s | 3×: 2.202 s / 2.711 s |
| --- | --- | --- |
| 4 ore | 12,6 / **10,5** | 21,6 / **19,0** |
| 8 ore | 3,0 / **2,1** | 9,4 / **8,4** |
| 24-151 ore | −2,0…5,3 / −2,1…5,3 | 1,6…9,1 / 1,5…9,1 |

A 12,6 $/h, il "prezzo a cui il cliente non perde", con 2.711 s il cliente perde 3,25 $ a corsa. È il numero su cui Mirco sceglie il prezzo dopo la fase 4. Per i test di giorni non cambia niente.
**Correzione:** "da 4 ore 10,5-12,6 $/h a 2,54× e 19,0-21,6 a 3×; da 8 ore 2,1-3,0 e 8,4-9,4", con i due programmi che stampano anche il capo da 2.711 s. In alternativa scrivere "con la compilazione più corta, 2.202 s".

### B2. BASSO. Il ripiego "un chip grande che abbiamo già" non soddisfa il test di riferimento
**Dove:** PIANO-v4 fase 5, "Chip e banco di riferimento": se manca un banco pubblico "si scrive il nostro su un chip grande che abbiamo già". §2, "Raggiunto quando": "lr10 o un chip della stessa taglia".
**Prova:** il chip più grande che abbiamo provato fino in fondo è il Rocket a 64 core, 1.517.711 operazioni; quello a 80 core si converte (1.877.463) ma il confronto con Verilator si ferma per la memoria, 96 core non si elaborano (`fase1/RISULTATI-fase1.md` r. 16-20). lr10 ne ha circa 4,89 milioni (`fase2/NUMERI.md`): 3,22 e 2,60 volte. Il FNX-IR di lr10 "oggi non c'è"
(RISULTATI-A2.md §4). Chi segue il ripiego alla lettera oggi sceglie il 64 core, e su quello l'obiettivo 2 non si può dichiarare raggiunto.
**Perché solo BASSO:** §2 resta chiaro, lr10 si compila comunque in fase 4 e la prova su FPGA la aspetta già.
**Correzione:** aggiungere "per la misura a 0 € va bene il 64 core; per il test di riferimento il banco si porta su lr10 (Verilog pubblico degli autori di Parendi, `n4-memoria/N4-MEMORIA.md` §1), quindi si scrive da subito perché valga su tutti e due".

### Guardato e non contato come rilievo
- PIANO-v4 §2 non dice "con e senza pacchetti" per VCS, OBIETTIVO.md §2 sì. La voce P3 dello stesso piano chiede tutte e due le misure e gli stessi pacchetti sul test di riferimento: nessun buco.
- STIMA.md §4, "Piani B UVM", dice ancora che la strada B "si valuta dopo la fase 4"; la nota "Superato" sta poche righe sopra e la copre nella sostanza.
- "Fino a 4,4 volte": con 32.565 operazioni di partenza esce 4,33, con le 33.833 dopo la divisione della stessa corsa 4,39. Giusto.

## Step 0

- **0A Premessa.** Il cliente aspetta e paga il lavoro intero, banco compreso. Senza pacchetti si resta a 1,5-2,1×. Il piano colpisce il problema, non un suo sostituto.
- **0B Cosa c'è già.** Banco a N agenti, modo 3, corse alternate, formula dei costi: tutti riusati, niente rifatto.
- **0C Dove porta.** `chip da solo a 3× → pacchetti misurati a 0 € → prova su FPGA → VCS sul test di riferimento → obiettivo 2`.
- **0D** Nessuna scelta di strada aperta. **0E** `Mode: HOLD SCOPE; approved decisions: obiettivo 2 (deciso da Mirco, 22/12).` No new approach decision was needed.
- **0F e 0H** solo per i modi di espansione. **0G** Documenti e due programmi piccoli: niente da togliere.
- **0I Prime ore.** Ora 1: chip e banco (B2). Ore 2-3: driver e monitor sintetizzabili. Ore 4-5: raggruppare i viaggi. Dopo: misura alternata, soglie sulla quota vera, poi la licenza.

| Affermazione | Fonte riletta | Esito |
| --- | --- | --- |
| 2,3-2,4 (mio conto 2,33-2,45) e 3,8-4,1; 2,6-3,1 e 4,5-5,8 | programmi e mio conto | uguale |
| finestre di durata | `risultato_soglie.txt`, programmi rifatti | uguale al testo |
| prezzi massimi | programmi e mio conto | uguale a 2.202 s; manca l'altro capo (B1) |
| 2,54-2,68; 2,06-2,14; motore 2,60, 2,69-2,87, 3,84-4,22 | programmi e mio conto | uguale |
| 5,55; 16,86; 41,34; 2,74-3,26 | PREZZI.md §3.3 e §5 | giusto |
| 0,56-1,11 e 0,56-1,63 a 250 MHz | RISULTATI-A2.md §3 | giusto |
| 2.202-2.711 s, 377 s, 60 ore budget | ANALISI.md §1 | giusto |
| 4 e 21-22 agenti; 43-58%; un quarto dei passaggi | RISULTATI.md degli agenti | giusto |
| GEM 3,20 e 24,26; ESSENT; Snyder; (S_c − 1) × L; da 0,76× a oltre 11× | MERCATO.md §4 e §6 | giusto |
| HyperSim 12/11/2026, 4-16 core, nessuna velocità; 50% e 90% (2017); 47% e 2 volte (40 M porte, Questa); nove chip 0,5-151 ore, tre sopra 50, 60-491 volte; 2,3-3, 1,3 e −1,2 | cinque pagine web | uguali al testo |

## Sezioni 1-11

**1. Architettura.** Nessun rilievo. Punto unico di rottura: il guscio; ritorno indietro: driver sulla CPU (piano B).
```
 OGGI   banco UVM (CPU) --ogni ciclo--> guscio --> motore [chip]
 DOPO   banco UVM (CPU) --pacchetti raggruppati--> guscio --> motore [driver+monitor | chip]
 ATTESE G1-G4, U3 -> pacchetti (0 €) -> fase 4 -> prova su FPGA (sì) -+-> "battuto Verilator"
        G4, U5 -> P3 su blocchi (licenza, sì) ------------------------+-> P3 sul test di riferimento -> "battuto VCS"
```
**2. Errori e rimedi.** Tabella sotto. **3. Sicurezza.** Nessun rilievo: nessun servizio, dato di clienti o chiave nuovi.
**4. Flusso dei dati.** Nessun rilievo: transazione persa, vuota o in ritardo la prende "stesso esito". Nessuna interfaccia utente.
**5. Qualità.** B1: i due programmi stampano un capo solo. **6. Prove.** B2: chip della prova; il resto (stessa sessione, ordine bilanciato, soglie rifatte) è a posto.
**7. Prestazioni e costo.** B1. **8. Osservabilità.** Nessun rilievo: resta "senza licenza mai 'battuto VCS'".
**9. Messa in uso.** Nessun rilievo: spese e sì sono nelle sezioni 7 e 9 del piano. **10. Lungo termine.** Reversibilità 4/5, nessun rilievo. **11. Design.** SKIPPED (no UI scope).

| Cosa può andare storto | Rimedio nel testo | Chi se ne accorge | Stato |
| --- | --- | --- | --- |
| driver non sintetizzabile | resta sulla CPU | chi costruisce | OK |
| guadagno falso per CPU diverse | stessa sessione, ordine bilanciato | la misura | OK |
| ora di lancio scelta dopo | test di riferimento fissato | chi legge il risultato | OK |
| compilazione di lr10 più lunga della stima | N8, poi soglie rifatte | fase 4 | OK |
| licenza senza HyperSim o troppo corta | si chiede prima, con le 7-52 ore | prima dell'acquisto | OK |
| banco scritto su un chip più piccolo del riferimento | §2 lo esclude, il ripiego no | alla dichiarazione | WARNING: B2 |

## Voce esterna, registro e uscite

**Voce esterna:** non eseguita: Codex non è installato e l'incarico vieta altri agenti. Il revisore esterno del giro 8 resta da fare.

| ID e sezione | Prova | Oggi | Proposto | Stato | Approvazione |
| --- | --- | --- | --- | --- | --- |
| B1 (5, 7) | sopra | testo in stage | correzione sopra | proposta | raccomandata, "deciso da Claude, da rivedere" |
| B2 (6) | sopra | testo in stage | correzione sopra | proposta | raccomandata, "deciso da Claude, da rivedere" |

Approval readiness: PASS come revisione (nessuna correzione scritta come già accettata; righe B1, B2).

**Fuori da questa revisione:** l'obiettivo in sé; il resto di PIANO-v4 non toccato; il piano dei pacchetti, non ancora scritto.
**Distanza dall'ideale:** mancano la compilazione misurata su lr10, la misura dei pacchetti, la prova su FPGA e VCS sul test di riferimento. **TODO:** zero proposti. **Diagrammi vecchi:** nessuno.

## Implementation Tasks

- [ ] **T1 (P3, CC: ~5 min)** B1: `soglie.py`, `soglie.awk`, i due risultati e OBIETTIVO.md §3. Verifica: i due programmi danno 10,5 / 19,0 e 2,1 / 8,4 a 2.711 s, uscite uguali.
- [ ] **T2 (P3, CC: ~2 min)** B2: PIANO-v4, "Chip e banco di riferimento". Verifica: il ripiego nomina lr10 per il test di riferimento.

Elenco del giro 7: T1 fatto.

## Reality rows

REALITY: premise-table pass tabella in Step 0, unverified=0 docs/rtl-fpga/obiettivo-uvm/OBIETTIVO.md:57
REALITY: already-done pass obiettivo e programmi sono solo in stage, git fetch non fatto docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: surface-check pass i due programmi citati esistono e girano lab/rtl-fpga/obiettivo-uvm/soglie.py:1
REALITY: binding-decisions pass ordine UVM poi cocotb rispettato docs/rtl-fpga/PIANO-v4.md:119
REALITY: numbers finding prezzo massimo dato solo con la compilazione da 2.202 s (B1) docs/rtl-fpga/obiettivo-uvm/OBIETTIVO.md:83
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/PIANO-v4.md:1

PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=0 verdict=complete

## Completion Summary

| Voce | Esito |
| --- | --- |
| Modo | HOLD SCOPE |
| Rilievi | 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO |
| Sezioni 1-10 | tutte valutate; 11 SKIPPED (no UI scope) |
| Errori mappati | 6, buchi critici 0, avvisi 1 |
| Proposte di ampliamento, TODO | 0, 0 |
| Voce esterna | non eseguita |
| Lake Score | N/A (nessuna domanda) |
| Registri gstack | non persistiti (vietato dall'incarico) |

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 8 | ISSUES OPEN (not persisted) | mode: HOLD_SCOPE, 0 critical gaps, 2 BASSO aperti |
| Outside Review | non lanciata | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | non letta | registro gstack non consultato |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | non serve | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | non serve | nessuna interfaccia |

- **OUTSIDE COVERAGE:** nessuna; Codex non installato, altri agenti vietati dall'incarico.
- **VERDICT:** PULITO per la regola del progetto (zero critici, zero alti); eng review required.

**UNRESOLVED DECISIONS:**
- B1: correzione raccomandata, da applicare o da motivare
- B2: correzione raccomandata, da applicare o da motivare
