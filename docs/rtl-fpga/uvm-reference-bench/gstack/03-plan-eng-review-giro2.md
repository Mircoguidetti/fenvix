# plan-eng-review sul piano del banco UVM di riferimento, giro 2 (24/12/2026)

**Verdetto: NON PULITO. 0 CRITICO, 1 ALTO, 0 MEDIO, 2 BASSO.** I problemi del giro 1 sono chiusi. L'ALTO è nuovo, nato da una
correzione, e si chiude con due righe nel piano. Oggetto: `../PIANO.md` delle 10:29, con `../CRITERI.md` e `../SCELTA.md`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, facendo girare il chip:** 3×3 originale in Verilator 5.054 dentro `TestHarness` (il modello del giro 1), con un programma
  nuovo che mette i blocchi privati come dice il piano (base + (b × core + h) × 64, 330 blocchi per core); rilette le tracce del giro 1.
- **Verificato, leggendo:** porte di 3×3, 5×5 e lr10; `prepara.sh` e `involucro.py`; ramo `master` di NVDLA (è davvero 1a65f1f5).
- **NON verificato:** il banco UVM (non esiste ancora); il chip con reset sincrono; 5×5 e lr10 in corsa; lo sfasamento dei core con le
  memorie a ritardi a caso; i giri intermedi dei guasti, che non ho rifatto.

## Problemi

### 1. ALTO. Il controllo 5 dà errore sul chip giusto: i core non finiscono insieme
`PIANO.md` §3, controllo 5: "Ogni agente di memoria e di core deve vedere richieste in ogni finestra di cicli, non solo in totale".
Confidenza 9/10.
- Un core che ha finito scrive il suo risultato e si ferma, mentre il core 0 aspetta tutti (§2). Da lì il suo agente non vede più niente.
- **Misurato sul chip giusto.** Il core 5 finisce sempre per primo, e il distacco cresce con la durata:

| Programma | Core 5 dà il risultato | Test finito | Core 5 zitto |
| --- | --- | --- | --- |
| giro 1, 12 giri | 22.602 | 30.122 | 7.520 cicli |
| giro 1, stesso programma, 40 giri | 74.983 | 95.467 | 20.484 cicli (21%) |
| giro 1, 128 KiB | 65.955 | 80.887 | 14.932 cicli (18%) |
| blocchi come nel piano, 1 giro | 49.348 | 56.687 | 7.339 cicli (13%) |

- **Richieste del core 5 ogni 5.000 cicli, blocchi come nel piano:** 40, 38, 37, 37, 32, 32, 32, 32, 30, 29, **0, 0**. Nella corsa da 128 KiB
  del giro 1 le ultime tre finestre sono 0 per il core 5, e l'ultima (parziale) è 0 per tutti tranne il core 0, memoria compresa.
- **Conseguenza:** la prova 1 (3×3, 8 agenti, `UVM_ERROR 0`) fallisce con il chip giusto. Allargare la finestra non basta: il distacco
  cresce con i giri, e lo stesso programma deve durare 8 ore. Vale anche per la memoria: quando restano pochi core il traffico cala
  (accessi ogni 5.000 cicli: 318, poi 203, poi 13 nell'ultima finestra, che è parziale).
- **Correzione, da scrivere nel controllo 5:** "Per un core contano le finestre intere dall'inizio del test fino al suo risultato su mmio.
  Per la memoria, fino al primo risultato di un core. Con 1 agente il momento lo dice il modulo semplice che serve mmio. Un core
  che non dà mai il risultato resta sotto controllo fino al limite di tempo". Così il guasto "un core che non parte" si vede ancora.
- **In più, nel programma:** ogni K giri i core si aspettano. Così lavorano tutti fino quasi alla fine, e nelle 8 ore non c'è un pezzo
  finale con il chip mezzo fermo.

### 2. BASSO. Due tabelle non coprono le richieste dei canali B e D
`PIANO.md` §3, controllo 1: "ogni richiesta ha la sua risposta. Due tabelle per porta", per A e per C. Confidenza 9/10.
- Restano fuori `Probe` (B), che aspetta `ProbeAck` (C), e `Grant` (D), che aspetta `GrantAck` (E). Un `GrantAck` perso o doppio non ha
  un controllo suo.
- Aggiungerli non dà falsi errori: sul chip giusto 1.998 `Grant` e 1.998 `GrantAck`, 0 `Probe` senza risposta (pari anche in altre 6 corse).
- **Correzione:** due righe in più nel controllo 1: `Probe` si chiude con `ProbeAck` allo stesso indirizzo; `Grant` si chiude con
  `GrantAck` con lo stesso `sink`.

### 3. BASSO. Su lr10 "con 1, 8 e 22 agenti" è la stessa prova tre volte
`PIANO.md` §3: "`+AGENTS=n`, scelto al lancio senza ricompilare"; §4 prova 5: "elaborato da Verilator su lr10 con 1, 8 e 22 agenti".
Confidenza 9/10. L'elaborazione avviene prima del lancio, quindi non dipende da `+AGENTS`: tre passaggi danno lo stesso risultato.
**Correzione:** "elaborato una volta su lr10, con le porte di tutti i 97 core collegate; 1, 8 e 22 agenti solo se si riesce a lanciarlo".

## I problemi del giro 1, uno per uno
| Problema | Chiuso? | Prova |
| --- | --- | --- |
| gstack 1 e A2: fine del test, attesa infinita | sì | §3 "Fine del test": attesa con limite, limite per richiesta e totale, riassunto UVM |
| gstack 2 e A1: memoria ferma con 64 KiB | sì | 128 KiB; rifatto con i blocchi del piano: da 470 a 630 accessi ogni 10.000 cicli per 100.000 cicli, senza calo |
| gstack 3: numero usato due volte | sì | due tabelle; resta il BASSO 2 |
| gstack 4: guasto del permesso | sì | §4: permesso di scrivere a chi vuole leggere, con un'altra copia in giro, da 4 agenti |
| gstack 5: dati comuni sul 5×5 | sì | corsa con 24 agenti; ogni corsa stampa i controlli accesi |
| gstack 6: `TestHarness` | sì | solo l'esito; risultati nel primo KiB |
| A3: licenza di lr10 | sì | `SCELTA.md`, ultima sezione |
| M1: permessi come massimo | sì | regola provata su 7 corse del chip giusto: 0 permessi dichiarati più alti di quello noto; 0 violazioni di coerenza con i blocchi del piano |
| M2, B1, B2: NVDLA, Caliptra, ucie | sì | righe corrette; il commit di NVDLA l'ho ricontrollato |
| B3: guasto per il controllo 5 | sì | "un core che non parte"; ma il controllo 5 ha l'ALTO 1 |

## Obiezioni cercate e cadute
- `involucro.py` porta fuori da solo le uscite `tileK_*`: passa tutte le porte di `DigitalTop` tranne clock e reset.
- Il controllo 3 regge con i blocchi del piano: 3.634 blocchi, 0 errori.
- Il primo KiB su mmio basta anche per lr10: 97 risultati più "test finito", su 128 posti.

## Passi della skill
- **Portata:** accettata com'è, copre tutte le prove del lavoro 3 di `LAVORI-24-12.md`. File: struttura originale confermata.
- **Sezioni:** architettura 0, qualità 1 (n. 2), prove 2 (n. 1 e 3), prestazioni 0.
- **Decisioni (deciso da Claude, da rivedere):** D1-D3 = le tre correzioni, tutte raccomandate. Le applica chi scrive il piano.
- **Lavori:** T1 (P1) controllo 5; T2 e T3 (P3). In fila, stesso file. TODO: nessuno. **Fuori:** guscio, pacchetti, costo per agente.
- **Buco critico nelle prove:** nessuno. L'ALTO 1 si vede subito, non resta nascosto.
- **Non fatto:** programmi di gstack non configurati (modo ridotto, nessun registro salvato); seconda voce esterna non lanciata, vietata
  in questo incarico.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 | ISSUES OPEN (not persisted) | 3 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (agenti vietati in questo incarico).
- **VERDICT:** NOT CLEARED, eng review required: chiudere il problema 1, poi un altro giro.

NO UNRESOLVED DECISIONS
