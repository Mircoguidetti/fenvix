# K1, piano: gstack `plan-eng-review`, giro 2 (23/12/2026)

Bersaglio: `docs/rtl-fpga/cocotb-k1/PIANO.md` (righe citate come r. N). Revisore nuovo, sessione non interattiva.
**Esito: NON PULITO. 0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO.** Il MEDIO riguarda solo il rilancio dopo G3. Al commit di oggi non ho
trovato prove che falliscono con il guscio sano. Scelte: "deciso da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato

- **Con corse mie** (`/tmp/rev-k1-piano2-gstack/`): Q14 con i test di K0 non cambiati sul guscio generato; un guscio con le
  `mem_la_*` sbagliate apposta.
- **Riletto nei log del giro 1, senza rifare le corse:** Q2-Q5, Q5b, Q7-Q9, Q11, Q13, Q15.
- **NON verificato:** il codice di K1 (non esiste); il rilancio con G3 o G4 (non esistono); la causa di Q15.
- **La voce esterna della skill non è disponibile:** Codex non è installato. Non fatti, come chiesto: avvio della skill con
  telemetria e onboarding, registro delle revisioni.

## I rilievi del giro 1 sono corretti?

| Rilievo | Corretto? | Prova |
| --- | --- | --- |
| Q9 non poteva tornare | sì | modulo sopra: il chip va avanti, il guscio si ferma con il messaggio giusto, in tutte e due le prove del giro 1 |
| Q5 non vedeva il fronte perso | sì, Q5b | sano 621.534, rotto 621.533, il resto uguale |
| Q8 legata al commit | sì | "almeno una diversa": a 6db27969 cambia `tutto`, a 2f214d97 `altre` (misura del revisore esterno) |
| Due test in fila | sì, Q13 | chip e guscio uguali, 1.243.066 Vcycle |
| Q3, guscio giusto nell'eseguibile | sì | ogni eseguibile contiene solo l'impronta del suo `.fnxm` |
| Letture subito e alla discesa | sì, Q14 | corsa mia: tutti i valori, 307.385 vecchie e 0 nuove |
| Q4, K0 dal ramo, limite sul reset | sì | `Makefile.inc` r. 135-136 letto; Q15 come nei log |
| Q11 con un atteso | **a metà** | vedi M1 |

## Rilievi
**M1. MEDIO (fiducia 10/10). Dopo G3 il rilancio dice "sì" anche se le `mem_la_*` sono sbagliate.**
- Il piano: r. 40-41 "`SENZA`: dopo G3 sarà vuota"; r. 84, Q11 "conta i cicli in cui `mem_la_read` vale 1". La domanda (r. 15-16)
  è "su tutte le uscite che il guscio riproduce": dopo G3 sono 18, ma `tutto` e `altre` ne guardano sempre 13.
- **Prova 1.** Nella copia generata ho cambiato 3 righe: `mem_la_read` un ciclo in ritardo, `mem_la_write` sempre 0,
  `mem_la_addr` sempre `deadbeef`. Corsa intera: firmware, `tutto` e `altre` giusti, 621.533 Vcycle e **142.618** cicli con
  `mem_la_read` a 1, **come il chip**. Nei primi 40 cicli si vede che è sbagliato: nel chip `mem_la_read` viene un ciclo prima di
  `mem_valid`, qui insieme. Il conto non vede il ritardo, e le altre 4 `mem_la_*` non le guarda nessuna prova.
- **Prova 2.** Anche lo 0 in silenzio passa: Q11 si ferma solo se il guscio dà una cosa diversa "sia dal limite scritto sia
  dal chip", e 0 è il limite scritto. Vale anche con `SENZA` vuota, cioè quando il guscio dice di riprodurle.
- **Rimedio (consigliato):** la regola segue `SENZA`. Uscite in `SENZA`: come oggi. `mem_la_*` non in `SENZA`: impronta di
  tutti i bit a ogni ciclo, letta dopo `ReadOnly`, uguale fra chip e guscio, e la prova conta per il sì. In alternativa
  scrivere che K1 vale sempre e solo per 13 uscite e che le `mem_la_*` le prova K2.

**B1. BASSO (10/10). Q14 passa anche se davanti c'è il chip al posto del guscio.** r. 87-88: "Q2-Q4 e Q6 pretendono 621.533";
Q5 e Q13 hanno il numero in tabella, Q14 no.
- Prova: sul chip `sonda` dà gli stessi valori attesi (`cocotb-k0/risultati/prove.txt` r. 11: 307.385 e 0). Se lo script fa partire
  l'eseguibile sbagliato, Q14 torna senza aver provato niente del guscio.
- Rimedio: 621.533 Vcycle anche per Q14 (misurato da me su tutti e due i test). Meglio una regola sola: ogni corsa sul
  guscio vuole la riga dei Vcycle, ogni corsa sul chip vuole che non ci sia.

## Da sapere scrivendo il codice (non sono rilievi)

- Per Q13 `giudica` di K0 non basta: accetta un nome solo e boccia due test sani (provato). E `scrivi_esito` riscrive il file:
  il secondo test cancella i valori del primo.
- Q5b: se un giorno la riga da cambiare non si trova, `rifai.sh` deve dire quello e non "Q5b non torna".
- Il numero di Vcycle lo scrive il guscio. `testbench-clienti/STIMA.md` r. 163 prevede per G3 un `vcycle` in più con ripristino:
  se il contatore conterà anche quelli, 621.533 non tornerà con un guscio sano. Oggi non si può provare.

## Le quattro sezioni della skill

**Portata:** accettata così com'è (5 file). **Architettura:** M1. **Codice:** nessun problema. **Prove:** M1, B1. **Prestazioni:**
nessun problema. **Guasto silenzioso:** M1. **Fuori da K1:** attese di fronte (K2), segnali interni (G5), causa di Q15.
```
test cocotb -> porte -> guscio -> motore
  ├── [★★★] 13 uscite a ogni ciclo, 1 e 2 FPGA, Makefile, fronte al tempo 0   Q1-Q6, Q5b
  ├── [★★★] gusci rotti, scrittura da fuori, nome interno, due test in fila   Q7-Q10, Q12, Q13
  ├── [★★ ] letture subito e alla discesa                                     Q14 (B1)
  └── [GAP] mem_la_* quando il guscio le darà                                 Q11 (M1)
```
- [ ] T1 (M1): Q11 legata a `SENZA`, con l'impronta delle `mem_la_*`. [ ] T2 (B1): riga dei Vcycle in ogni corsa sul guscio.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 | ISSUES OPEN (non registrata) | 2: 1 medio, 1 basso; 1 critical gap (M1, solo dopo G3) |
| Outside Review | Codex | Independent 2nd opinion | 0 | unavailable | – |

- **OUTSIDE COVERAGE:** Codex non disponibile. **VERDICT:** NOT CLEARED, eng review required: correggere M1 e B1. NO UNRESOLVED DECISIONS
