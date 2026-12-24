# plan-eng-review sul piano del banco UVM di riferimento, giro 3 (24/12/2026)

**Verdetto: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.** I problemi del giro 2 sono chiusi e le correzioni non portano errori
gravi. Oggetto: `../PIANO.md` delle 10:34.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, facendo girare i chip originali** (`BigRocket`, stessa famiglia di lr10) in Verilator 5.054 dentro `TestHarness`, con un
  programma nuovo che fa quello che dice il piano: blocchi per gruppo, zona comune, attesa a ogni giro.
  - 6 core veri (3×3) e **22 core veri (5×5)**;
  - per 97 core: la disposizione di lr10 provata sul 3×3, con i 6 core che fanno da core 0, 1, 2, 64, 65 e 66 (un gruppo in due).
- **Verificato, leggendo:** `DCache.sv` identico nei tre chip; L2 con 128 gruppi da 8 nei tre chip; 6, 22 e 97 core.
- **NON verificato:** lr10 vero in corsa e quanto costa l'attesa comune con 97 core; il banco UVM, che non esiste ancora; il reset
  sincrono; i ritardi a caso della memoria. Le corse da 6 e 22 core le ho fermate io per tempo, prima della fine del programma (a circa
  197.000 e 95.000 cicli). Quella con la disposizione di lr10 è arrivata a "test finito".

## Misure
| | 6 core | 22 core | disposizione di lr10 |
| --- | --- | --- | --- |
| Gruppi e blocchi per core | 10 gruppi, 300 blocchi | 2 gruppi, 60 blocchi | 1 gruppo in due, 15 blocchi |
| Cicli osservati | 196.913 | 94.530 | 82.160, finito |
| `Release` per core, minimo e massimo | 962-1.019 | 101-147 | 226-233 |
| Accessi alla memoria ogni 5.000 cicli, finestre intere | 512-1.364 | 374-1.486 | 585-892 |
| Silenzio più lungo di un core | 4.759 cicli | 6.210 cicli | 659 cicli |
| Dati controllati / errori | 7.058 / 0 | 3.599 / 0 | 2.358 / 0 |
| Violazioni di coerenza | 0 | 0 | 0 |
| `Probe` o `Grant` chiusi male | 0 | 0 | 0 |
| Chi chiede di scrivere e non riceve il permesso | 0 | 0 | 0 |

## Problema

### 1. BASSO. Il controllo 5 non dice quanto è lunga la finestra
`PIANO.md` §3, controllo 5: "richieste in ogni finestra intera di cicli". Confidenza 9/10.
- Un core che ha finito il giro aspetta gli altri leggendo dalla sua cache: la porta tace. È giusto, ma una finestra corta lo segna
  come errore. Finestre vuote sul chip giusto, sommate su tutti i core:

| Finestra | 6 core | 22 core | disposizione di lr10 |
| --- | --- | --- | --- |
| 1.000 cicli | 33 su 1.176 | 401 su 2.063 | 0 su 486 |
| 3.000 cicli | 2 su 390 | 9 su 682 | 0 su 162 |
| 5.000 cicli | 0 su 234 | 0 su 396 | 0 su 96 |
| 10.000 cicli | 0 su 114 | 0 su 198 | 0 su 48 |

- **Non è l'ALTO del giro 2.** Il silenzio non cresce più con la durata: sul 3×3 è 4.738 cicli al ciclo 41.852 e 4.759 al ciclo 146.342.
  Basta quindi una finestra fissa, e un numero sbagliato si vede subito alla prova 1.
- **Correzione, una riga nel controllo 5:** "La finestra è un parametro, almeno il doppio del silenzio più lungo misurato sul chip giusto
  con quel numero di core e quei ritardi della memoria; il valore si stampa a ogni corsa. Si parte da 20.000 cicli".

## I problemi del giro 2, uno per uno
| Problema | Chiuso? | Prova |
| --- | --- | --- |
| ALTO di gstack e del revisore: falsi errori del controllo 5 | sì | conta solo fino al risultato del core. Con l'attesa comune i core finiscono insieme: risultati fra i cicli 81.120 e 81.501, fine a 82.160 |
| MEDIO del revisore: 97 core non riempiono le cache | sì | con 15 blocchi in un gruppo da 4 ogni core restituisce dati (almeno 226 `Release`) |
| BASSO: `Probe` e `Grant` senza tabella | sì | quattro tabelle; 0 errori nelle tre corse |
| BASSO: lr10 elaborato tre volte | sì | §4 prova 5: una volta, con le porte di tutti i 97 core |

## Obiezioni cercate e cadute
- **L'attesa comune intasa il chip con 22 core?** No: 333 richieste su 3.665 sul blocco dell'attesa, e la memoria non tace mai.
- **Con un core che non parte tutti aspettano per sempre?** Sì, ma il piano lo copre: limite sulla prima richiesta e limite di tempo, anche
  con 1 agente.
- **Due core nello stesso gruppo confondono il controllo 3?** No: dividono i posti, non i blocchi. 0 errori su 2.358.
- **I risultati di 97 core stanno nel primo KiB?** Sì: 98 posti da 8 byte, 784 byte.

## Passi della skill
- **Portata:** accettata com'è; copre tutte le prove del lavoro 3 di `LAVORI-24-12.md`. Struttura dei file confermata.
- **Sezioni:** architettura 0, qualità 0, prove 1 (n. 1), prestazioni 0. **Buchi critici nelle prove:** nessuno.
- **Decisione (deciso da Claude, da rivedere):** D1 = la riga sulla finestra, raccomandata. La applica chi scrive il piano; non serve un
  altro giro per questo.
- **Lavori:** T1 (P3) la riga del controllo 5. TODO: nessuno. **Fuori:** guscio, pacchetti, costo per agente.
- **Non fatto:** programmi di gstack non configurati (modo ridotto, nessun registro salvato); seconda voce esterna non lanciata, vietata
  in questo incarico.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 | CLEAR (not persisted) | 1 issue, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (agenti vietati in questo incarico).
- **VERDICT:** ENG CLEARED, ready to implement.

NO UNRESOLVED DECISIONS
