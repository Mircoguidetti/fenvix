# gstack plan-ceo-review, giro 1: RISULTATO.md di `oltre-velocita/` (22/12/2026)

- Skill `plan-ceo-review`, gstack 1.113.1.0, commit `7a96b7f`, non modificato. Avvio: TEL_START 1797948925,
  SKILL_START_PROTO 1, SESSION_ID 540-1797948925-043ca4eb. Aside e Codex non installati: ricerca con WebSearch e WebFetch.
- Modo: HOLD SCOPE (il lavoro è una ricerca con ambito già fissato da Mirco). Profondità: solo strategia, quindi righe per
  capacità e non per metodo. Nessuna decisione nuova chiesta: ogni scelta è "deciso da Claude, da rivedere".
- **Limite:** la revisione l'ha fatta la stessa sessione che ha scritto il rapporto. La voce indipendente è il revisore
  esterno (`02-...`, `03-...`).

## Rilievi
| # | Voto | Rilievo | Esito |
|---|---|---|---|
| 1 | MEDIO | La soglia di 30 milioni di cicli per l'idea 2 non aveva un motivo scritto | corretto: 54 minuti di Verilator, dichiarato come giudizio |
| 2 | MEDIO | Vendiamo ore e l'idea 3 ne fa comprare meno (10,7 contro 2,8 nell'esempio): non era detto | corretto in §4, legato alla decisione sul prezzo |
| 3 | BASSO | Il file della fotografia contiene chip e software del cliente: non si diceva dove sta | corretto nella tabella dei costi |

0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO, tutti corretti.

## Passo 0
- **0A, premessa.** Problema: Mirco chiede se c'è altro da offrire oltre la velocità. Non fare niente costa poco per
  l'idea 2 (`git bisect` c'è già) e di più per la 3 (chi ha un banco semplice ce l'ha gratis da Verilator).
- **0B, codice da riusare.** N1, `debug_b.py`, "corri da solo", `git bisect`: niente si rifà.
- **0C, a 12 mesi.** Oggi: motore senza strumenti attorno. Con il rapporto: una funzione in più in 5b e una con soglia. Ideale:
  numero vero in fase 4 e strumenti alla pari con i concorrenti. Il rapporto non sposta il numero vero, e lo dice.
- **0G, minimo che basta.** Idea 3: solo test che sono software. Idea 2: solo un comando sopra `git bisect`.
- **0I, cosa sorprenderà chi la costruisce.** Prima ora: N2 legge ma non riparte. Ore 2-3: memoria del chip che sta
  nell'host. Ore 4-5: cache con valori vecchi dopo aver riscritto il programma. Tutte e tre sono nel rapporto.

REALITY: premise-table pass premesse con fonte, i punti senza fonte sono elencati a parte, unverified=5 docs/rtl-fpga/oltre-velocita/RISULTATO.md:203
REALITY: already-done pass idea 3 scartata come novità il 16/12 e mai stimata, idea 2 mai studiata docs/rtl-fpga/debug-e-luce/office-hours-idee-luce.md:14
REALITY: surface-check pass --savable, --timing, --coverage provati sul programma vero lab/rtl-fpga/oltre-velocita/savable.sh:12
REALITY: binding-decisions pass N2 approvata da Mirco (D6), nessuna decisione riaperta docs/rtl-fpga/PIANO-v4.md:761
REALITY: numbers pass conti rifatti in due modi con le stesse uscite lab/rtl-fpga/oltre-velocita/risultato_conti_awk.txt:1
REALITY: deferred-asks pass nessuna richiesta lasciata fuori: chi la fa, cosa resta, quanto costa docs/rtl-fpga/oltre-velocita/RISULTATO.md:12
REALITY: pr-count pass zero pull request, si lavora sul ramo claude/agenti docs/rtl-fpga/HANDOFF.md:23

## Sezioni 1-11
1. **Architettura.** `fotografia (N1/N2) -> file con impronta -> ripristino (runtime) -> nuovo programma -> corsa`.
   File assente, vuoto o di un altro programma: si ferma con un messaggio. Ritorno indietro: si rifà l'avvio.
2. **Errori.** Impronta diversa, versione che non compila (`git bisect` la salta), test ballerino (riprova degli estremi):
   coperti. Chi costruisce deve provare che un file tagliato a metà si ferma.
3. **Sicurezza.** Rilievo 3. Nessun invio fuori dalla macchina del cliente.
4. **Dati e casi limite.** Cache dopo il ripristino: è nelle prove.
5. **Qualità.** Conti corti, due modi, niente dipendenze.
6. **Prove.** 3 test da uno stato uguali a 3 test da 0, più i guasti; versione colpevole messa apposta.
7. **Prestazioni.** Il tempo del ripristino su lr10 non è noto; il rapporto dà il conto a 0 e a 60 secondi.
8. **Osservabilità.** I comandi devono dire quale fotografia e quale versione hanno usato: da mettere nel disegno.
9. **Rilascio.** Idea 3 dopo N2, idea 2 dopo N8. Nessun cambio al piano fatto qui.
10. **Futuro.** Rilievo 2. Tornare indietro è facile: due comandi in più, nessun cambio al motore.
11. SKIPPED (no UI scope).

**Esito: PULITO** (0 critici, 0 alti). Voce esterna: vedi i rapporti del revisore.
