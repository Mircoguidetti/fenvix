# plan-ceo-review, giro 5: obiettivo 2 (banco UVM vero) in PIANO-v4 (22/12/2026)

Skill gstack `plan-ceo-review` 1.113.1.0, modo HOLD SCOPE; `SKILL.md`, `sections/preamble.md` e `sections/review-sections.md` letti per intero.
Oggetto: `git diff --cached` sopra e8f31180. L'obiettivo è dato come deciso e non si ridiscute. Nessun file cambiato tranne questo.

**Verdetto: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO.** Le sei correzioni del giro 4 ci sono; una (B3) ha un residuo. Nessun rilievo cambia la strada.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** `soglie.py` e `soglie.awk` rifatti: uscite identiche ai file salvati e fra loro. Numeri riletti su PREZZI.md §3.3, MERCATO.md §4 e §6, RISULTATI.md degli agenti,
  ANALISI.md §1, STIMA.md §4, NUMERI.md §2, `catene-mux.txt`. Le cinque fonti web, rilette oggi con lo strumento che riassume.
- **Limiti:** i conti nuovi sono di miei programmi non salvati nel repository; B1 e le righe a una corsa di B2 sono fatti in due modi (python e awk a passi), uguali entro 0,01 (B1: entro 0,2 sull'alleggerimento);
  le righe a 3 corse e le fasce di durata sono di un solo programma python.
- **NON verificato:** velocità di VCS con UVM (serve una licenza); quanto rendono i pacchetti (non esistono); la compilazione vera di lr10 (nessuno l'ha misurata). Del sì di Mirco ho visto
  solo la frase citata in REVISIONI.md.

## Come è stata eseguita la skill

- `gstack-skill-start` non lanciato (controlla gli aggiornamenti e scrive fuori dal progetto): modalità degradata. Niente telemetria, registri, learnings, brain o JSONL: **non persistiti**.
  Lanciati solo `gstack-plan-reality` e `gstack-ceo-mode-handoff`, locali.
- Offerta di `/office-hours` saltata (non si può chiedere). Codex e Aside non usati. Nessuna domanda: scelte "deciso da Claude, da rivedere".

## Rilievi del giro 4: sono corretti davvero?

| Rilievo | Esito |
| --- | --- |
| A1 soglia con la compilazione di un chip più piccolo | **corretto**: lr10 e corse per compilazione in `dati.txt`, nei due programmi, in PIANO-v4 r. 59-62 e OBIETTIVO.md §3-§4; 2,55-2,98 e 2,31-2,41 rifatti |
| M1 il 3× come caso atteso | **corretto**: PIANO-v4 r. 63-65 dà 2,5-2,7× e 2,1×; il 3× è scritto come limite in OBIETTIVO.md §3 |
| B1 "al mattino" | corretto: "lanciati alle 9" |
| B2 effetto da vedere | corretto: "gran parte dell'effetto da vedere (1,75-2,42 volte)" |
| B3 banco al 50% | **quasi**: aggiunto il punto a circa 22 agenti, ma il 50% vale solo sulla prima CPU (B1 qui) |
| B4 test di giorni | corretto: 4,7-5,6× nel piano, in OBIETTIVO.md e nei due programmi |

Prova in più su A1: la fascia "da circa 4-5 a 8,5 ore" a 2,54× per lr10 con 3 corse regge anche con l'orologio vero (tre corse alle 9 di tre giorni, compilazione solo prima della prima):
2,8-8,8 ore con la compilazione bassa, 5,3-8,3 con quella alta.

## Rilievi

### B1. BASSO. "Circa 22 agenti (lì il banco pesa il 50%)" è vero solo sulla prima CPU, che non c'è più
**Dove:** PIANO-v4 r. 629. **Prova:** retta fra 1 e 8 agenti di RISULTATI.md (modo 1, mediane), tempo di Verilator su lr10 fisso a 107,87 µs:

| CPU, UVM | Agenti per il 50% | Quota con 22 agenti | Alleggerimento per 2,40× a quella quota (viaggio 0 / 2,5 µs) |
| --- | --- | --- | --- |
| prima, 2017 / 2020 | 22,4 / 21,5 | 49,6% / 50,5% | 6,9-7,1 / 9,5-9,9 |
| seconda, 2017 / 2020 | 14,9 / 13,8 | 58,7% / 60,3% | 10,0-10,6 / 13,8-14,7 |

La prima CPU non c'è più (RISULTATI.md: "dopo il riavvio non c'è più"); OBIETTIVO.md §1 dice già che sulla seconda "bastano meno agenti". Su una CPU come la seconda il punto a 22 agenti, confrontato
con la riga del 50% di §4 (7,00 e 9,70), chiederebbe troppo poco.
**Correzione:** "1, 4, 8 agenti e il numero che porta il banco al 50% sulla CPU della misura (circa 14-22)", e la soglia calcolata sulla quota misurata, non sul numero di agenti.

### B2. BASSO. La soglia di 2,55-2,98× per lr10 conta come attesa anche le ore dopo le 17; con l'orario del testo è 2,63-3,15×
**Dove:** PIANO-v4 r. 61, OBIETTIVO.md §3 (tabella) e §4. **Prova:** con la regola dello stesso §3 (attesa solo dalle 9 alle 17), test da 8 ore lanciato lunedì alle 9:

| Compilazione | Testo | Con l'orario di lavoro |
| --- | --- | --- |
| 64 core, 1 corsa | 2,35-2,40 | 2,38-2,43 |
| lr10, 1 corsa | 2,55-2,98 | **2,63-3,15** |
| lr10, 3 corse (una al giorno alle 9) | 2,31-2,41 | 2,33-2,45 |

Il motivo: compilazione e 8 ore in Verilator finiscono dopo le 17, quindi l'attesa risparmiata è meno. OBIETTIVO.md lo dichiara ("contando come attesa tutta la durata"), il piano no. Nel caso alto, con una corsa
sola, nemmeno il 3× pieno costa meno a nessuna durata, mentre 2,98 fa pensare di sì. Le conclusioni non cambiano: 2,54× resta sopra con 3 corse e sotto con una.
**Correzione:** nel piano "**2,6-3,15×** con una sola", e in OBIETTIVO.md una colonna "lancio alle 9" calcolata dai due programmi, che hanno già la funzione dell'orario.

### B3. BASSO. Il piano usa due compilazioni diverse per lo stesso chip grande e non lo dice
**Dove:** PIANO-v4 r. 456 ("SoC grande compilato su r7i.8xlarge (60 h)") contro OBIETTIVO.md §3 ("1,3-2,4 ore"). **Prova:** le due righe; fra le due ci sono da 25 a 46 volte. ANALISI.md §1 spiega che le 60 ore sono
"un budget del piano, non una misura", ma i testi dell'obiettivo 2 non lo riportano. Con 60 ore di compilazione un test da 8 ore non si ripagherebbe a nessuna velocità (60 × 29,9 $ contro 8 × 29,9 $).
**Correzione:** in OBIETTIVO.md §3, dopo "nessuno l'ha misurata": "le 60 ore della fase 4 sono un budget di macchina, non una misura; se N8 dà più di 2,4 ore le soglie si rifanno". Nella stessa frase
scrivere che le 1,3-2,4 ore sono la nostra compilazione: quella di Verilator, con lo stesso fattore, è 0,2-0,3 ore.

## Step 0

- **0A Premessa.** Problema vero: il cliente aspetta e paga il lavoro intero. Senza pacchetti si resta a 1,5-2,1×.
- **0B Cosa c'è già.** Banco a N agenti (`genera.py` accetta qualunque N), modo 3, corse alternate, formula dei costi: tutti riusati.
- **0C Dove porta.** `chip da solo a 3× → banco con pacchetti misurato a 0 € → prova su FPGA → P3 con licenza`.
- **0D** Nessuna scelta di strada aperta. **0E** `Mode: HOLD SCOPE; approved decisions: obiettivo 2 (deciso da Mirco, 22/12).` No new approach decision was needed.
- **0F e 0H** solo per i modi di espansione. **0G** Documenti e due programmi piccoli: niente da togliere.
- **0I Prime ore.** Ora 1: chip, banco, durata, ora di lancio, corse per compilazione. Ore 2-3: driver e monitor sintetizzabili. Ore 4-5: raggruppare i viaggi. Dopo: il punto al 50% (B1).

| Affermazione | Fonte riletta | Esito |
| --- | --- | --- |
| 2,20; 5,55; 16,86 e 41,34 | `risultato_soglie.txt`, PREZZI.md §3.3 | giusto |
| 2,35-2,40; 2,52-2,63; 2,55-2,98; 3,03-4,61; 2,31-2,41; 2,42-2,67 | `risultato_soglie.txt`, rifatti | giusto con l'ipotesi scritta (B2) |
| finestre 4-5 / 8,5 e 2-2,5 / 10 ore; 4,7-5,6×; prezzi massimi | idem, rifatti da me | giusto |
| crescita 2,16-3,22 | 3,22 = 4,89 M / 1.517.711; esponente 0,66 da 160,8 s e 2.004 s | giusto |
| 2.202-2.711 s e 377 s | ANALISI.md §1 | giusto |
| tabella dei pacchetti, 2,54-2,68 e 2,06-2,14, motore sopra 2,54 | `risultato_soglie.txt` | uguale |
| 4 e 21-22 agenti; 43-58%; un quarto dei passaggi | RISULTATI.md degli agenti | giusto, prima CPU (B1) |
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
**5. Qualità.** Nessun rilievo: i due programmi usano metodi diversi e danno la stessa uscita. **6. Prove.** B1. **7. Prestazioni e costo.** B2, B3.
**8. Osservabilità.** Nessun rilievo: resta "senza licenza mai 'battuto VCS'". **9. Messa in uso.** Nessun rilievo: spese e sì sono in sezione 7 e 9.
**10. Lungo termine.** Reversibilità 4/5, nessun rilievo. **11. Design.** SKIPPED (no UI scope).

| Cosa può andare storto | Rimedio nel testo | Chi se ne accorge | Stato |
| --- | --- | --- | --- |
| driver non sintetizzabile | resta sulla CPU | chi costruisce | OK |
| guadagno falso per CPU diverse | stessa sessione, ordine bilanciato | la misura | OK |
| punto a 22 agenti confrontato con la soglia del 50% | quota non ricalcolata | chi legge la misura | WARNING: B1 |
| compilazione di lr10 più lunga della stima | misura vera in N8 | fase 4 | OK, con B3 più chiaro |
| licenza senza HyperSim | si chiede prima | prima dell'acquisto | OK |

## Voce esterna, registro e uscite

**Voce esterna:** non eseguita: l'incarico vieta altri agenti. Il revisore esterno del giro 5 resta da fare.

| ID e sezione | Prova | Oggi | Proposto | Stato | Approvazione |
| --- | --- | --- | --- | --- | --- |
| B1 (6) | sopra | testo in stage | correzione sopra | proposta | raccomandata, "deciso da Claude, da rivedere" |
| B2, B3 (7) | sopra | testo in stage | correzioni sopra | proposte | idem |

Approval readiness: PASS come revisione (nessuna correzione scritta come già accettata; righe B1-B3).

**Fuori da questa revisione:** l'obiettivo in sé; il resto di PIANO-v4 non toccato; il piano dei pacchetti, non ancora scritto.
**Distanza dall'ideale:** mancano la compilazione misurata su un chip grande, la misura dei pacchetti, la prova su FPGA e la licenza VCS. **TODO:** zero proposti. **Diagrammi vecchi:** nessuno.

## Implementation Tasks

- [ ] **T1 (P3, CC: ~3 min)** B1: PIANO-v4 r. 629-634. Verifica: agenti e soglia legati alla quota misurata.
- [ ] **T2 (P3, CC: ~10 min)** B2: soglia con lancio alle 9 in `soglie.py` e `soglie.awk`, poi PIANO-v4 r. 61 e OBIETTIVO.md §3-§4. Verifica: uscite uguali; 2,63 e 3,15 per lr10 con una corsa.
- [ ] **T3 (P3, CC: ~2 min)** B3: una frase in OBIETTIVO.md §3.

Elenco del giro 4: T1 e T2 fatti; T3 fatto tranne il residuo B1.

## Reality rows

REALITY: premise-table pass tabella in Step 0, unverified=0 docs/rtl-fpga/obiettivo-uvm/OBIETTIVO.md:55
REALITY: already-done pass obiettivo e programmi sono solo in stage docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: surface-check pass i due programmi citati esistono e girano lab/rtl-fpga/obiettivo-uvm/soglie.py:1
REALITY: binding-decisions pass ordine UVM poi cocotb rispettato docs/rtl-fpga/PIANO-v4.md:114
REALITY: numbers finding tre precisazioni BASSO (B1, B2, B3), nessuna conclusione cambia docs/rtl-fpga/PIANO-v4.md:61
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/PIANO-v4.md:1

PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=0 verdict=complete

## Completion Summary

| Voce | Esito |
| --- | --- |
| Modo | HOLD SCOPE |
| Rilievi | 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO |
| Sezioni 1-10 | tutte valutate; 11 SKIPPED (no UI scope) |
| Errori mappati | 5, buchi critici 0, avvisi 1 |
| Proposte di ampliamento, TODO | 0, 0 |
| Voce esterna | non eseguita |
| Lake Score | N/A (nessuna domanda) |
| Registri gstack | non persistiti (vietato dall'incarico) |

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 5 | ISSUES OPEN (not persisted) | mode: HOLD_SCOPE, 0 critical gaps, 3 BASSO aperti |
| Outside Review | non lanciata | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | non letta | registro gstack non consultato |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | non serve | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | non serve | nessuna interfaccia |

- **OUTSIDE COVERAGE:** nessuna; altri agenti vietati dall'incarico.
- **VERDICT:** PULITO per la regola del progetto (zero critici, zero alti); eng review required.

**UNRESOLVED DECISIONS:**
- B1, B2, B3: correzioni raccomandate, da applicare o da motivare
