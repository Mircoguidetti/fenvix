# gstack review (full, --all-specialists): C5a, alberi bilanciati e scelta di k

- Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`, 16/12/2026 (log
  `d07df2ea-a837-4217-a441-f645b3f01190`). Diff `af5666e..ba069f5`: `compilatore/bilancia.py` (nuovo), `compila.py`
  (k fino a 256, il più piccolo con VCPL ≤ 1,05 × il migliore), `mgen.py`, prove, risultati, `COMPILATORE.md`.
- Specialisti in due agenti: A (checklist, testing, testing-reliability, reliability, state-machines, targeted,
  security), B (checklist, maintainability, performance, api-contract, simplification, cross-cutting, data-migration).
  Codex non installato: revisore esterno = istanza nuova di Claude (solo file e domanda).
- Approvazioni dentro la skill: *deciso da Claude, da rivedere*; nessuna rientra nei casi 1-5.

## Giro 1
Pre-Landing Review: **0 CRITICAL** (A: 4 INFORMATIONAL; B: 3 INFORMATIONAL). Revisore esterno: **PULITO**, 0 CRITICI,
0 ALTI, 0 MEDI, 1 BASSO. Rifatti da loro: 40.000 FNX-W a caso con un valutatore loro (31.000 alberi, nessuna
differenza), 3.000 circuiti a caso con k e L a caso (2.111 alberi), profondità uguale al limite esatto
⌈log2 Σ 2^arrivo⌉ su 2.120 alberi a caso e su tutti gli alberi di Rocket piccolo (731) e grande (1.954); M-GEN piccolo e
grande, i comandi di `c5a-numerazione.txt`, le tre prove: tutto uguale ai file.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | esterno (BASSO), B | `compilatore.txt` diceva "nei 752", il codice stampa 748 | file rifatto dal codice |
| 2 | A | guasto "usi contati solo da a e b" (selettore di MUX, riporto, pred di LST) non preso; circuito minimo che lo prende | circuito aggiunto a `prova_bilancia_diretta`, guasto aggiunto: preso |
| 3 | A | guasto "< invece di <=" sulla tolleranza non preso | regola spostata in `compila.scegli_k`; `prova_scegli_k` con il bordo esatto (105 contro 100); guasto aggiunto: preso |
| 4 | A | guasto "SET con profondità 1" non preso | caso con una costante e un ADD fra le foglie, nelle due numerazioni (cammino 2 contro 3 con il guasto, MISURATO); guasto aggiunto: preso (la prima versione del caso non lo prendeva, trovato da `test_guasti_compila.py`) |
| 5 | A | `info['cammino']` di `bilancia` non contava le LST e nessuno lo usava | tolto |
| 6 | A | nei casi della fase 1 il bilanciamento rifà pochi alberi (31 in 13 casi su 35) | il numero ora è stampato (`test_compila_fase1.py`) e scritto in `COMPILATORE.md` |
| 7 | A | K_MAX da 2.048 a 256: un chip che vuole più di 256 core ora si ferma | scelta già dichiarata (*deciso da Claude, da rivedere*), `mgen --k-max` |
| 8 | B | il testo della sezione C5a diceva ancora "oggi `compila` prende il k più piccolo" e "k = 32" | corretto (fatto, k = 128 con `bilancia.py`) |
| 9 | B | k = 256 prende circa il 74% del tempo della regola e non vince su nessuno dei due Rocket | non cambiato: fermarsi quando il VCPL cresce non è nel piano e su chip più grandi k = 256 può vincere; il tempo (75 s e 107 s) è scritto |

Dopo le correzioni (MISURATO, `risultati/compilatore.txt`): 14 prove, 40 guasti presi, fase 1 35 casi e 275
compilazioni uguali (31 alberi in 13 casi). Le correzioni vanno a un revisore nuovo (giro 2).

## Giro 2 (passata completa sul diff `af5666e..204a135`, specialista e revisore esterno nuovi)
Pre-Landing Review: **1 CRITICAL** (testing). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO
(profondità ottima verificata da lui su ogni radice di Rocket piccolo e grande; 150 circuiti suoi, 143 alberi, uguali).
Il giro non è pulito per il rilievo degli specialisti.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialisti (CRITICAL, provato) | guasto "nodi nuovi rimessi nella coda con arrivo 0" non preso da nessuna prova; con il guasto il cammino di Rocket è 261 (piccolo) e 217 (grande) invece di 88 e 125, e le prove restano verdi (il risultato resta giusto, solo più lento) | `_cammino_ottimo` in `test_compila.py`: il minimo ⌈log2 Σ 2^arrivo⌉ per ogni albero, calcolato senza `bilancia.py`; ogni circuito a caso bilanciato deve avere quel cammino; caso diretto con 8 foglie veloci e 2 lente (cammino 4); guasto aggiunto: preso. Su Rocket `_cammino_ottimo` dà 88 e 125, uguale a `bilancia.py` (MISURATO) |
| 2 | esterno (BASSO) | "4,8 volte" confronta con prima di C0: il guadagno è di C0 + C5a + regola di k | testo: "dopo C0 + C5a + regola di k", e 2,4 volte rispetto a dopo C0 |
| 3 | esterno (nota) | foglie ripetute danno `XOR x,x` o `AND x,x` nuovi (37 nel piccolo): giusti, occasione di piegarli a costante | non cambiato: non accorcia il cammino in modo misurato; segnato |
| 4 | specialisti (nota) | togliere `a != b` o non passare `tolleranza` non fa danni misurabili | non sono guasti veri: nessuna prova |

Dopo le correzioni (MISURATO, `risultati/compilatore.txt`): 14 prove, 41 guasti presi, fase 1 come prima.

## Giro 3 (diff `af5666e..a2bbe5c`, specialista e revisore esterno nuovi)
Pre-Landing Review: **2 CRITICAL**, 1 INFORMATIONAL (25 guasti inventati dallo specialista, 9 dal revisore esterno;
quasi tutti presi). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 1 MEDIO (ricerca esaustiva su 456 insiemi di
foglie: l'algoritmo dà sempre il minimo). Non pulito per gli specialisti: tutti i rilievi sono prove che non
prendono un guasto di velocità (il codice è giusto).

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialisti (CRITICAL) | guasto "arrivo delle foglie dal grafo di prima" non preso: Rocket 88 → 97 e 125 → 136; `_cammino_ottimo` guardava solo il massimo e i circuiti a caso non hanno alberi annidati | `ottimo_per_valore`: ogni valore che resta deve arrivare al suo minimo; caso diretto con alberi annidati (8 OR dentro un albero di XOR con 5 ADD: cammino 6); guasto aggiunto: preso |
| 2 | specialisti (CRITICAL) | guasto "migliore = VCPL del k più grande" in `scegli_k` non preso: su Rocket piccolo k = 64, VCPL 1.724 invece di 1.616 | caso `{1: 110, 2: 104, 4: 100, 8: 120}` → 2; guasto aggiunto: preso |
| 3 | esterno (MEDIO) | guasto "nodi nuovi in coda un passo dopo" non preso (arrivi 0, 0, 0, 2: 4 invece di 3; Rocket grande 126) | caso diretto con quegli arrivi (cammino 3); guasto aggiunto: preso |
| 4 | specialisti (INFORMATIONAL) | nessuna prova usa K_MAX di default (con 64 Rocket piccolo sceglierebbe k = 64) | `prova_scegli_k` controlla K_MAX = 256 e TOLLERANZA = 1,05, i valori del documento; guasto "K_MAX 64": preso |
| 5 | specialisti (nota) | con istruzioni morte nell'FNX-W il modello si ferma ("un altro effetto in volo") | fuori dal diff: oggi `legalizza` le toglie e `bilancia` non ne crea; segnato |

Dopo le correzioni (MISURATO, `risultati/compilatore.txt`): 14 prove, 45 guasti presi, fase 1 come prima.

## Giro 4 (diff `af5666e..0011aa7`, specialista e revisore esterno nuovi)
Pre-Landing Review: **0 CRITICAL**, 2 INFORMATIONAL (24 guasti inventati: 14 presi, 6 senza danno misurabile su
Rocket). Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO. **Giro pulito.** I medi, i bassi e gli
INFORMATIONAL si correggono e la correzione ripassa da un revisore nuovo (giro 5).

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | esterno (MEDIO) | il riassunto in cima a `COMPILATORE.md` dava 1.673 a k = 32 e 4,6 volte, numeri dello script del revisore del piano; il codice consegnato dà 1.929 a k = 32 | riassunto riscritto: numeri dello script segnati come tali, e quelli del codice (1.929, 2.846, 1.616 a k = 128) |
| 2 | esterno (BASSO) | "Cosa ha verificato" diceva ancora 11 prove, 30 guasti, 34 casi, 267 compilazioni | nota in cima a quel punto con i numeri dopo C5a |
| 3 | specialisti | guasto "L ignorata nella ricerca di k" non preso (danno solo con L ≠ 14: con L = 7 VCPL 1.616 invece di 1.004) | `prova_regola_di_k` controlla `doc['L']` e il VCPL contro la compilazione con quel k; guasto aggiunto: preso |
| 4 | specialisti | `mgen.main` non era eseguito da nessuna prova (default di `--k-max` a 64: +6,7% su Rocket piccolo; bilanciamento al contrario: 2,4 volte) | `mgen.argomenti(argv)` e `main(argv)`; `prova_mgen` esegue `mgen` con e senza `--senza-bilancia` e controlla i default; `mgen` entra in `test_guasti_compila.py` con 2 guasti: presi |
| 5 | specialisti (nota) | `disposizione` forzata nella ricerca di k: +1,5% su Rocket, buco che c'era già prima di C5a | non corretto: sotto soglia, segnato |

Dopo le correzioni (MISURATO, `risultati/compilatore.txt`): 15 prove, 48 guasti presi, fase 1 come prima.

## Giro 5 (diff `0011aa7..d75d465`, correzioni del giro 4; specialista e revisore esterno nuovi)
Pre-Landing Review: **0 CRITICAL**, 1 INFORMATIONAL. Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 0 BASSI.
Rifatti: le tre prove (15, 48, fase 1), `mgen` su Rocket piccolo (k = 128, VCPL 1.616; `--L 7` 1.004 e 1.616 con il
guasto), tutti i numeri nuovi del documento. **Revisione chiusa al giro 5 (pulito).**

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialisti (INFORMATIONAL) | `prova_mgen` controlla solo il testo stampato: guasti in `mgen.py` sul passaggio di `--k`, `--L`, `--k-max`, sull'uso del W bilanciato e sul confronto con l'interprete non sono presi | non corretto ora, con il motivo: `mgen.py` è il programma di misura, non il compilatore; i suoi numeri (VCPL, cicli uguali) sono stati rifatti da revisori diversi in ogni giro e tornano con i file; le prove del compilatore e del bilanciamento sono in `test_compila.py`. Da fare nella revisione di fine fase 2: una prova di `mgen` con un modello guasto e con `--k`/`--L` |
