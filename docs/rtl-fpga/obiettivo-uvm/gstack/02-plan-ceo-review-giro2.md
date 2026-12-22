# plan-ceo-review, giro 2: obiettivo 2 (banco UVM vero) in PIANO-v4 (22/12/2026)

Skill gstack `plan-ceo-review`, modo HOLD SCOPE, `SKILL.md`, `sections/preamble.md` e `sections/review-sections.md` letti per intero.
Oggetto: `git diff --cached` sopra e8f31180. L'obiettivo è deciso da Mirco e non si ridiscute. Nessun file cambiato tranne questo.

**Verdetto: NON PULITO. 0 CRITICO, 1 ALTO, 5 MEDIO, 4 BASSO.**

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** `soglie.py` e `soglie.awk` rifatti: uscite uguali ai due file salvati e fra loro. Numeri citati riletti su PREZZI.md §3.3 e §4,
  MERCATO.md §4 e §6, RISULTATI.md degli agenti, ANALISI.md §1, REVISIONE.md C6, STIMA.md §4, RICOGNIZIONE.md e RISULTATI.md di U5. Le cinque fonti web.
- **Limite:** le pagine web le ho lette con lo strumento che riassume, come l'autore. Il conto di A1 è fatto in due modi (python a passi, awk in forma
  chiusa, stessi numeri), ma con programmi non salvati nel repo: vanno messi in `soglie.py` e `soglie.awk`.
- **NON verificato:** velocità di VCS con UVM (serve una licenza); quanto rendono i pacchetti (non esistono); quando i clienti lanciano i test.

## Come è stata eseguita la skill

- `gstack-skill-start` non lanciato (controllo aggiornamenti e scritture in `~/.gstack`): modalità degradata. Niente telemetria, registri, learnings,
  brain, decision log o JSONL dei compiti: **non persistiti**. Lanciati solo due programmi locali che stampano: `gstack-plan-reality` e `gstack-ceo-mode-handoff`.
- Offerta di `/office-hours` saltata (non si può chiedere). Aside e Codex non installati. Nessuna domanda: scelte "deciso da Claude, da rivedere".

## Rilievi del giro 1: sono corretti davvero?

| Rilievo | Esito |
| --- | --- |
| A1 terzo conto | corretto: 46%, 16,86× e 41,34× tornano con `risultato_soglie.txt` r. 7 e PREZZI.md §3.3 |
| A2 criterio | corretto per Verilator; per VCS resta doppio (M2) |
| A3 prima misura | corretto: stessa sessione, ordine bilanciato, modo 3 e modo 1 |
| M1 viaggio | **a metà**: la riga da 10 µs è nel programma ma non nel testo (M3) |
| M2 compilazione | corretto nei conti; il criterio non dice se conta (M1) |
| M3 N5 | corretto per il reset; mancano i chip con più clock (B2) |
| M4 spesa | corretto in sezione 7 e 9; una frase di troppo (B3) |
| B1, B2, B3 | corretti |

## Rilievi

### A1. ALTO. La soglia di 2,20× non vale per i test che durano giorni, cioè per metà del cliente scelto
**Dove:** PIANO-v4 r. 59-60 ("Contro Verilator servono almeno 2,20×") e OBIETTIVO.md §3 ("L'obiettivo in costo è 2,20×"). Il cliente ha "test UVM che durano ore o giorni" (r. 51).
**Perché:** 2,20 conta un quarto dell'ingegnere (w = 0,25) per **ogni** ora di corsa, notte e fine settimana compresi. La fonte citata dice il contrario:
PREZZI.md §4.2, "di notte nessuno aspetta, quindi w = 0 e il cliente perde", e "S ≥ 13,60 (test lunghi di notte)" (r. 270).
**Prova 1, stessa formula** S = (15,84 + 23 + w·108,22) / (2,856 + w·108,22):

| Ore di corsa che cadono in orario di lavoro | w medio | S minima, prezzo medio | S minima, prezzo 0 |
| --- | --- | --- | --- |
| tutte (testo) | 0,25 | 2,20 | 1,43 |
| 8 su 24 | 0,083 | **4,03** | 2,09 |
| 40 su 168 | 0,060 | **4,87** | 2,40 |

Contro Verilator con gli stessi pacchetti il vantaggio non supera mai 3× (OBIETTIVO.md §3): a 3× serve w medio di almeno 0,14, cioè il 56% delle ore in orario.
**Prova 2, test singoli a 3×**, lancio lunedì alle 9, orario 9-17 dal lunedì al venerdì, w = 0,25 in orario e 0 fuori, senza compilazione. Gli ultimi tre sono i test citati al §5:

| Durata in Verilator | Costo con Verilator | Costo con noi, prezzo medio |
| --- | --- | --- |
| 8 ore | 239 $ | 176 $ |
| 24 ore | 285 $ | **527 $** |
| 53 ore | 720 $ | **903 $** |
| 86,5 ore | 1.113 $ | **1.467 $** |
| 151 ore | 1.513 $ | **2.451 $** |

Quindi a 3× il testo dice "soglia superata", ma sui tre test da oltre 50 ore il cliente spende di più. Il testo spinge anche verso test più lunghi (compilazione ripagata) senza dire che oltre la giornata il costo si gira.
**Correzione:** "2,20× vale quando il test sta nell'orario di lavoro. Se dura giorni l'attesa conta solo in orario: servono 4,0-4,9× al prezzo medio e 2,1-2,4× a prezzo 0
(STIMATO)". Mettere il conto nei due programmi. Al motore 3× il cliente in costo è chi ha test da circa 2 ore a una giornata; per i test di giorni si vince in tempo, e in costo
servono un prezzo più basso, pacchetti contro il banco di oggi o un motore più veloce. L'obiettivo di Mirco resta: cambia come si misura.

### M1. MEDIO. "Raggiunto" non dice se il costo comprende la compilazione
**Dove:** PIANO-v4 r. 59-63; OBIETTIVO.md §2 ("con la compilazione scritta a parte") e §3 (2,20× "senza compilazione").
**Prova:** con la formula di `soglie.py`, a 2,25× la compilazione si ripaga solo dopo 24,3-31,1 ore di Verilator, a 2,30× dopo 12,0-15,4. Un test di 10 ore a 2,25× supera 2,20 e risulta "raggiunto", ma il cliente spende di più.
**Correzione:** "Il costo si conta tutto compreso: compilazione più corsa, sul test di riferimento, con la sua durata scritta. 2,20× è il minimo senza compilazione, non il traguardo."

### M2. MEDIO. Contro quale VCS si vince non è detto
**Dove:** PIANO-v4 r. 56-58 e OBIETTIVO.md §2: per Verilator "il più veloce fra due modi", per VCS solo "su più core con HyperSim". La fase 5 (r. 599-600) invece misura VCS a 1 e a più core, con e senza pacchetti.
**Prova:** OBIETTIVO.md §5 cita l'unico progetto OVM della fonte, andato 1,2 volte **più piano** su 2 core (riletto oggi: "Design25 OVM based design 1 hour 2 -1.2x"). In quel caso il VCS da battere è quello a 1 core:
con noi 1,1 volte più veloci del VCS a più core, saremmo più lenti di quello a 1 core (1,1 / 1,2 = 0,92) e il testo direbbe "battuto".
**Correzione:** "e il VCS più veloce fra 1 core e più core con HyperSim, con e senza pacchetti".

### M3. MEDIO. Il viaggio di 2,5 µs vale per un solo agente; la riga da 10 µs è sparita dal testo
**Dove:** OBIETTIVO.md §4, "2,5 µs (10 µs ogni 4 cicli)"; il giro 1 (M1) chiedeva tre righe.
**Prova:** una transazione ogni 4 cicli è il dato di **un** agente, "per copia" (RISULTATI.md r. 20-21). Il §1 dice che il 20% corrisponde a circa 4 agenti e il 50% a circa 21-22. Con transazioni non allineate, i cicli con almeno un viaggio
sono 1 − 0,75^N: 68% con 4 agenti (6,8 µs), 99,8% con 21 (10 µs). Con questi viaggi R contro gli stessi pacchetti è 2,39 invece di 1,40 (20%) e 19,4 invece di 5,61 (50%). `risultato_soglie.txt` r. 13 e 20 ha già 4,90 e 19,59 a 10 µs.
**Correzione:** aggiungere le righe da 10 µs (1,77 / 4,90 e 2,08 / 19,59) e scrivere che 2,5 µs vale con un agente o con le transazioni raggruppate. Raggrupparle diventa un requisito del piano dei pacchetti.

### M4. MEDIO. Il testo tace l'unica stima del repo su quanto rendono i pacchetti, che al 50% non basta
**Dove:** OBIETTIVO.md, "NON verificato: quanto rendono i pacchetti", e §4.
**Prova:** RISULTATI.md r. 88-89, stesso file da cui viene NT = 4: "circa un quarto dei passaggi del banco (STIMATO, conto semplice, non misurato)", cioè R circa 4. Con le formule di `soglie.py` e motore 3×:

| Banco, viaggio | S contro il banco di oggi | S contro gli stessi pacchetti |
| --- | --- | --- |
| 20%, 0 / 2,5 µs | 3,16 / 2,98 | 2,68 / 2,54 |
| 50%, 0 / 2,5 µs | 3,43 / 3,30 | **2,14 / 2,06** (soglia 2,20) |

**Correzione:** aggiungere la tabella: con R circa 4 al 20% si passa con margine, al 50% si arriva vicino (2,06-2,14 su 2,20) e servono R 4,5-5,6 o un motore un po' più veloce. È un buon punto di partenza, da misurare.

### M5. MEDIO. "Il 3× resta necessario" è falso con i numeri del testo
**Dove:** OBIETTIVO.md §4, frase in neretto; la prova data è solo a 2,32×.
**Prova:** contro gli stessi pacchetti il limite del motore è 2,203 / (1 − 2,203 × 2,5 / 107,87) = **2,322×** con 2,5 µs e 2,203× con viaggio 0. A 2,32× manca lo 0,07%. A 2,5× con banco al 20% basta R = 4,44; a 2,7× basta 2,26.
**Correzione:** "Con 2,5 µs di viaggio serve un motore sopra 2,32×; a 2,5× e banco al 20% bastano pacchetti 4,4 volte più leggeri, a 3× bastano 1,4. Il 3× dà margine, soprattutto al 50%."

### B1. BASSO. Al tempo di compilazione manca l'avvertenza della fonte
**Prova:** ANALISI.md §1: misura sul Rocket a 64 core, "le parti vengono da corse diverse, quindi vale l'ordine di grandezza". Il testo (OBIETTIVO.md §3 e PIANO-v4 r. 52) la usa per "chip grandi" senza dirlo; il pareggio cresce in proporzione alla differenza di compilazione.
**Correzione:** aggiungere "misurato sul Rocket a 64 core, somma di corse diverse; su un chip più grande il pareggio si sposta più in là".

### B2. BASSO. N5 serve anche per i chip con più clock
**Dove:** PIANO-v4 r. 105, "N5 solo se il chip scelto ha il reset asincrono". **Prova:** sezione 11, N5 = "più clock e reset asincrono"; r. 102: UVM oggi vale solo per chip con un clock. **Correzione:** "N5 se il chip ha più clock o il reset asincrono".

### B3. BASSO. "Il resto è a 0 € e non chiede altri sì" è smentito dalla voce sopra
**Dove:** PIANO-v4 sezione 9 voce 11. **Prova:** "battuto VCS" richiede P3, che ha licenza a pagamento e un sì a parte (voce 10). **Correzione:** "Il resto dei pacchetti è a 0 €; per battere VCS serve anche il sì a P3 (voce 10)."

### B4. BASSO. "Da 1,3 a 3 volte sui processori e SoC della tabella 2c": l'1,3 è una memoria
**Prova:** pagina riletta oggi: "Design14 High-bandwidth memory with DRAM cell matrix [...] 1.3x"; gli altri quattro vanno da 2,3 a 3 volte. **Correzione:** "da 2,3 a 3 volte su processori e SoC, 1,3 su una memoria".

## Step 0

- **0A Premessa.** Problema vero: il cliente aspetta e paga il lavoro intero, banco compreso. Senza pacchetti si resta a 1,4-2,1×.
- **0B Cosa c'è già.** Banco a N agenti, modo 3, corse alternate, formula dei costi e modello dei tempi: il testo li riusa tutti.
- **0C Dove porta.** `chip da solo a 3× → banco con pacchetti misurato contro Verilator → prova su FPGA e VCS con licenza`.
- **0D** Nessuna scelta di strada aperta. **0E** `Mode: HOLD SCOPE; approved decisions: obiettivo 2 (deciso da Mirco, 22/12).` No new approach decision was needed.
- **0F e 0H** solo per i modi di espansione. **0G** Nove file, due programmi piccoli: niente da togliere.
- **0I Prime ore.** Ora 1: durata e orario del test di riferimento (A1, M1). Ore 2-3: quale VCS (M2). Ore 4-5: raggruppare i viaggi (M3). Dopo: chip con più clock (B2).

| Affermazione | Riga di prova | Esito |
| --- | --- | --- |
| 2,20 / 1,43 / 5,55 / 13,60 | `risultato_soglie.txt` r. 1-4 | conto giusto, uso di 2,20 troppo largo (A1) |
| 16,86 e 41,34 | PREZZI.md §3.3 | giusto |
| 1,9-2,4 e 4,3-5,5 ore | `risultato_soglie.txt` r. 5-6 | giusto, manca l'avvertenza (B1) |
| tabella dei pacchetti (6 righe) | `risultato_soglie.txt` r. 9-37 | uguale; manca il viaggio a 10 µs (M3) |
| 43-58% fra le CPU; 4 e 21-22 agenti | RISULTATI.md degli agenti | giusto |
| GEM 3,20; ESSENT 0,095-0,92; Snyder 0,23-0,42 | MERCATO.md §4 | giusto |
| nove chip, 0,5-151 ore, tre sopra 50; 60-491 volte; 47% e 2 volte; oltre 50% e 90%; HyperSim 12/11/2026 | pagine web rilette | uguali al testo |

## Sezioni 1-11

**1. Architettura.** B2. Punto unico di rottura: il guscio; ritorno indietro: driver sulla CPU (piano B della fase 5).
```
 OGGI   banco UVM (CPU) --ogni ciclo--> guscio --> motore [chip]
 DOPO   banco UVM (CPU) --ogni transazione, N agenti--> guscio --> motore [driver+monitor | chip]
 ATTESE G1-G4, U3 -> pacchetti (0 €) -> fase 4 -> prova su FPGA (sì) -> P3 con licenza (sì) -> "battuto VCS"
        N5 solo per più clock o reset asincrono
```
**2. Errori e rimedi.** Tabella sotto. **3. Sicurezza.** Nessun rilievo: nessun servizio, dato di clienti o chiave nuovi.
**4. Flusso dei dati.** Transazione persa, vuota o in ritardo: la prende "stesso esito". Più agenti insieme: M3. Nessuna interfaccia utente.
**5. Qualità.** Nessun rilievo sul codice: programmi piccoli, uscite uguali. Usano lo stesso modello, quindi non controllano le ipotesi (A1, M3).
**6. Prove.** Misura dei pacchetti ben definita (A3 del giro 1 chiuso). Prova rotta da prevedere nel piano dei pacchetti: un driver in ritardo di un ciclo deve far fallire il banco. M1 e M2 sul criterio.
**7. Prestazioni.** M3, M4, M5. **8. Osservabilità.** Nessun rilievo: resta la regola "senza licenza mai 'battuto VCS'".
**9. Messa in uso.** B3; nessuna migrazione. **10. Lungo termine.** Reversibilità 4/5. Nessun altro rilievo. **11. Design.** SKIPPED (no UI scope).

| Cosa può andare storto | Rimedio nel testo | Chi se ne accorge | Stato |
| --- | --- | --- | --- |
| driver non sintetizzabile | resta sulla CPU | chi costruisce | OK |
| guadagno falso per CPU diverse | stessa sessione, ordine bilanciato | la misura | OK |
| "battuto in costo" su un test di giorni che costa di più | nessuno | il cliente, dalla fattura | **buco: A1** |
| "battuto VCS" contro il modo più lento | nessuno | nessuno | WARNING: M2 |
| licenza senza HyperSim | si chiede prima | prima dell'acquisto | OK |

## Voce esterna, registro e uscite

**Voce esterna:** non eseguita: Codex non è installato e l'incarico vieta altri agenti. Il revisore esterno del giro 2 resta da fare.

| ID e sezione | Prova | Oggi | Proposto | Stato | Approvazione |
| --- | --- | --- | --- | --- | --- |
| A1 (7), M1 e M2 (6) | sopra | testo in stage | correzioni sopra | proposte | raccomandate, "deciso da Claude, da rivedere" |
| M3, M4, M5 (7) | sopra | testo in stage | correzioni sopra | proposte | idem |
| B1 (7), B2 (1), B3 (9), B4 (0A) | sopra | testo in stage | correzioni sopra | proposte | idem |

Approval readiness: PASS come revisione (nessuna correzione scritta come già accettata; righe A1, M1-M5, B1-B4).

**Fuori da questa revisione:** l'obiettivo in sé; il resto di PIANO-v4 non toccato; il piano dei pacchetti, non ancora scritto.
**Distanza dall'ideale:** mancano la misura dei pacchetti, la prova su FPGA e la licenza VCS. **TODO:** zero proposti. **Diagrammi vecchi:** nessuno.

## Implementation Tasks

- [ ] **T1 (P1, CC: ~15 min)** A1: orario di lavoro in `soglie.py` e `soglie.awk`, testo in PIANO-v4 §2 e OBIETTIVO.md §3. Verifica: uscite uguali; 4,03 e 4,87.
- [ ] **T2 (P2, CC: ~5 min)** M1, M2: criterio in PIANO-v4 r. 56-63 e OBIETTIVO.md §2. Verifica: i due controesempi danno una sola risposta.
- [ ] **T3 (P2, CC: ~10 min)** M3, M4, M5: OBIETTIVO.md §4. Verifica: coincide con `risultato_soglie.txt`.
- [ ] **T4 (P3, CC: ~5 min)** B1, B2, B3, B4.

Elenco del giro 1: T1, T3 e T6 fatti; T2 fatto per Verilator (resto in T2 qui); T4 a metà (resto in T3 qui); T5 fatto (resto in T4 qui).

## Reality rows

REALITY: premise-table finding tabella in Step 0, unverified=0, soglia in costo troppo larga (A1) studi/prezzi/PREZZI.md:270
REALITY: already-done pass obiettivo e programmi sono solo in stage, non nel ramo docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: surface-check pass i due programmi citati esistono e girano lab/rtl-fpga/obiettivo-uvm/soglie.py:1
REALITY: binding-decisions pass ordine UVM poi cocotb rispettato docs/rtl-fpga/PIANO-v4.md:108
REALITY: numbers finding viaggio del programma non riportato nel testo (M3) lab/rtl-fpga/obiettivo-uvm/risultato_soglie.txt:20
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/obiettivo-uvm/REVISIONI.md:1
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/PIANO-v4.md:1

## Completion Summary

| Voce | Esito |
| --- | --- |
| Modo | HOLD SCOPE |
| Rilievi | 0 CRITICO, 1 ALTO, 5 MEDIO, 4 BASSO |
| Sezioni 1-10 | tutte valutate; 11 SKIPPED (no UI scope) |
| Errori mappati | 5, buchi 1 (A1) |
| Proposte di ampliamento, TODO | 0, 0 |
| Voce esterna | non eseguita |
| Lake Score | N/A (nessuna domanda) |
| Registri gstack | non persistiti (vietato dall'incarico) |

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 2 | ISSUES OPEN (not persisted) | mode: HOLD_SCOPE, 1 critical gap (A1) |
| Outside Review | non lanciata | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | non letta | registro gstack non consultato |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | non serve | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | non serve | nessuna interfaccia |

- **OUTSIDE COVERAGE:** nessuna; Codex non installato, altri agenti vietati dall'incarico.
- **VERDICT:** NON PULITO (1 ALTO); eng review required.

**UNRESOLVED DECISIONS:**
- A1: correzione raccomandata, da applicare e da far rileggere
- M1, M2, M3, M4, M5, B1, B2, B3, B4: da correggere o da motivare
