# review: codice, risultati e rapporto della sovrapposizione (S3 Parte 0 e 1), 16/12/2026

Skill: gstack `review` 1.111.7.0 (commit `c2a5f2a`), modalità full review con `--all-specialists`. Revisore esterno:
un'altra istanza di Claude che riceve solo i file e la domanda (Codex non è installato; `review` non ha un revisore
esterno suo, quindi lo si lancia per regola del progetto). Ambito: `git diff edd0026 -- lab/rtl-fpga/sovrapposizione
lab/rtl-fpga/esecuzione-selettiva/ribilancia_d.py` più `docs/rtl-fpga/sovrapposizione/RISULTATO.md`.

## Prima review: il codice (13:58-14:09 UTC)

Specialisti (un agente) e audit dei casi limite (un agente). Rilievi, tutti corretti nel commit `605d5bb`:
il ciclo che decide mancava; gli estremi delle soglie non erano controllati; gli archi piegati da `legalizza`
fermavano il programma (ora contati); int16 poteva traboccare in silenzio (ora int32); `_sottografo` lento
(sostituito da `prepara`); la Parte 0 non era controllata in automatico; gli ingressi saltati non erano contati; un
grafo senza cicli si fermava male; la prova di guasto sbagliava se nessun arco attraversa FPGA.

| giro | esito | rilievi | correzione |
|---|---|---|---|
| 1 | PULITO | 1 MEDIO, 3 BASSI | `605d5bb` |
| 2 | PULITO | 1 MEDIO (ciclo che decide sbagliato con più componenti), 1 BASSO | `b9ec4dd` (solo la componente dove Karp = massimo; controllo int64; prova con due componenti) |
| 3 | PULITO | 0 | - |

## Seconda review, da capo (regola "molto prima"), dopo la corsa su Rocket grande (14:21 UTC)

Specialisti lanciati in parallelo, ciascuno con i suoi checklist di gstack:

- **testing, testing-reliability, reliability:** nessun difetto nel codice. Prove proprie: 20.000 grafi piccoli e 300
  grandi, Karp = enumerazione = binaria = ciclo che decide, 0 fallimenti; int64 non trabocca; PicoRV32 rifatto con il
  codice di oggi: numeri identici. 1 MEDIO sul rapporto (sotto).
- **maintainability, simplification, performance, security, api-contract, data-migration, state-machines, targeted:**
  nessun rilievo provato. 4.500 grafi casuali, 0 errori; refactor di `ribilancia_d.py` rifatto su Rocket piccolo:
  uscita identica. api-contract, data-migration e state-machines non si applicano (niente API, database, stati).
  Osservazione di stile non contata: Bellman-Ford scritto due volte.
- **edge-case audit e cross-cutting:** nessun rilievo CRITICO, ALTO o MEDIO. 15.000 + 900 grafi casuali e 300 prove
  di Tarjan, 0 errori. Ha controllato che le 1.726 dipendenze tolte su Rocket vengono dalle semplificazioni esatte di
  `legalizza` (L13, r. 96-206). 1 BASSO: intestazione `codice 605d5bb` del file di PicoRV32 (numeri identici con il
  codice di oggi).

Revisore esterno, giro 1 sul rapporto: **PULITO** (0 CRITICI, 0 ALTI, 1 MEDIO, 3 BASSI). Ha rifatto tutte le 18
righe, le velocità, le soglie e le fonti (Parendi r. 24, `m-gen.txt` r. 39 e 62, `conti_fable.py`).

Rilievi e correzioni (tutti nel rapporto, il codice non cambia):

| rilievo | voto | correzione |
|---|---|---|
| il rapporto cita `gstack/02-review.md` che non esiste | MEDIO (2 revisori) | scritto questo file |
| il controllo "stessi archi" del piano è diventato a una direzione, non dichiarato; "costanti" scritto come MISURATO | BASSO | scostamento dichiarato; causa attribuita all'audit, non al programma |
| orario 13:59 in `01-plan-eng-review.md` dopo il commit delle 13:57 | BASSO | dichiarato nel rapporto; per la durata vale git |
| ciclo che decide con i nomi solo per 2 righe su 18 | BASSO | dichiarato nel rapporto |
| intestazione del file PicoRV32 con un commit vecchio | BASSO | dichiarato nel rapporto (numeri rifatti identici) |

Le correzioni ripassano da un revisore esterno nuovo: giro 2, sotto.

## Giro 2 del revisore esterno

**PULITO** (0 CRITICI, 0 ALTI, 1 MEDIO, 3 BASSI). Ha rifatto le 18 righe, i conti a mano, le fonti, i commit e
PicoRV32 con il codice di oggi (identico).

| rilievo | voto | correzione |
|---|---|---|
| "Lettura semplice": "un giro andata e ritorno per ciclo RTL" contraddice RecMII = L + 1,68 (il ciclo di 2 archi divide l'andata e ritorno su 2 cicli RTL) | MEDIO | frase corretta: un passaggio fra FPGA per ciclo RTL |
| "8,9 volte quello misurato", ma δ è un'ipotesi | BASSO | "quello ipotizzato (29,47 ns)" |
| D_IR chiesto dal piano, assente e non dichiarato | BASSO | dichiarato nel rapporto |
| "36 minuti (MISURATO da git)": l'inizio è l'orario del sì scritto nel piano | BASSO | etichetta precisata |

## Giro 3 del revisore esterno

**PULITO, 0 rilievi** (0 CRITICI, 0 ALTI, 0 MEDI, 0 BASSI). Ha rifatto prove, PicoRV32, le 18 righe, i conti a mano,
le fonti, i commit e gli scostamenti dichiarati. Osservazione senza voto: il percorso completo di `legalizza.py` è
`lab/rtl-fpga/fase2/compilatore/legalizza.py` (aggiunto nel rapporto).

Riepilogo: prima review 3 giri (ultimo PULITO, 0 rilievi); seconda review da capo 3 giri (1 MEDIO + 3 BASSI;
1 MEDIO + 3 BASSI; 0), ultimo PULITO.
