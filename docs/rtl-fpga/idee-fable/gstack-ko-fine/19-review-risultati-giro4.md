# Review dei risultati del knock-out più fine, giro 4 (skill gstack `review`, "full review", `--all-specialists`), 21/12/2026

Bersaglio: `RISULTATI-KO-FINE.md` dopo le correzioni dei giri 1-3 (rapporti 13-18), `ko_fine_rapporti.py`,
`ko_fine_k.py` con le uscite in `risultati/ko-fine/`, le righe cambiate di `controllo-piano/CONTROLLO.md` (riga 8,
titolo della riserva, R2) e di `PIANO-v4.md` (D2, sezione 11), da `git diff`. Regole: `PIANO-KO-FINE.md`.
Nessun file del repo modificato, salvo questo rapporto. Niente corse pesanti.

## Come è stata fatta (skill seguita a mano)

- Letti `SKILL.md`, `sections/full-workflow.md`, `sections/edge-case-audit.md`, `checklist.md`, `specialists/*`
  (gstack `a7273c0`, copia in `/home/claude/gstack/src/review/`).
- Script `bin` di gstack **non installati**, saltati: `gstack-review-log`, `gstack-gate-diff` (Gate edits: **non
  disponibile**; a mano: il diff tracciato tocca solo 4 righe di due documenti, nessun test o CI), `gstack-banned-terms`,
  slop scan, learnings, Aside, `gstack-next-version`. Codex: non installato.
- Specialisti ed edge-case audit: niente strumento Agent, applicati a mano in un passaggio (testing, maintainability,
  reliability, dati/API, simplification, state machines, edge case).

## Controlli fatti e che tornano (verificato)

| Controllo | Comando | Esito |
| --- | --- | --- |
| Rapporti | `python3 -I ko_fine_rapporti.py risultati/ko-fine/conto.json risultati/risveglio-base.json` | 1,0215; 1,0128; 1,0067; 0,401; 0,0147; 0,566 (S = 1,191); 0,0278; 19 k su 42; 20 k su 42; bit 8,29-9,08; K = 8.000: A 1,044, C6 1,141, C7 1,143, C8 1,132. Uguali al testo |
| Correzione ALTO del giro 3 (19 k su 42), in modo indipendente | script mio che legge le righe `COMPILA` di `compila-corsa.txt` (non `compilati/*.json`) | F-provato F2 contro S'-F2: 42 k comuni, VCPL più basso in **19**, istruzioni meno in 36; F1: **20** e 37. Uguale |
| N di C6, C7, C8 scritti a mano in `ko_fine_rapporti.py` | `python3 -I`: `risveglio.json['carichi'][c]['N']` | 147.884, 205.209, 76.072: uguali |
| Strada 1, K = 2.600 | `ko-k.json` + `costanti_da` (`ko_fine.py` r. 137-145: `all(...)` su tutti i carichi) | 360 a K = 89 (10 carichi) ⊆ costanti a K = 2.600 (10 carichi) ≤ 360 (8 carichi): stesso insieme. "Stessa variante, stesso 1,119" provato |
| 373, 463 e F-tutto 1.114/1.211/1.227/1.402 | `ko-k.json` | uguali, e ora scritti come "al massimo" su 8 carichi |
| Soglie | `conto.json` `soglia_1_15` | 40.725 − 39.625 = 1.100; 4.039 − 4.026 = 13,5 cicli, 131 istruzioni; F1 3.413 contro 3.411: giusti |
| Guadagno da VCPL | a mano: (⌊266/11⌋ / 3.819) / (⌊266/14⌋ / 3.383) | 1,1189 = `F_provato_F2` |
| "F-tutto F2 meno istruzioni e guadagna meno" | `soglia_1_15`; produttività assoluta 26/4.039 contro 22/3.413 | 39.359 < 39.527; 0,006437 < 0,006446: vero anche senza le due basi diverse |
| 671 compilazioni, k da 5 a 32 (M1) e da 11 a 40 (M2), k più piccolo che non sta | script mio su `compila-corsa.txt` | 671; per ognuna delle 26 coppie variante/M il k più piccolo provato è `nonsta`: giusto |
| 121 confronti uguali | script su `confronti/*.json` | 121, `primo_diverso` sempre None |
| Tracce e costruzione | `tracce-corsa.txt`, `costruisci-corsa.txt`, `du -sh /home/claude/dati/tracce` | 25.706 + 1.534 = 27.240; 26-406 s; 34 s; 5,0 MB; costanti nuove 360/1.059/11.007/11.706 |
| Migliori con 266 core | `conto.json` `C_266` | S'-F2 M1 k = 14 ora scritto (BASSO del giro 3 corretto) |
| Test | `python3 -I test_ko_fine.py` | `tutto passato`, exit 0 |
| Correzioni del giro 3 in `RISULTATI-KO-FINE.md` | lettura contro 17 e 18 | frase "a ogni k" sostituita col dato; "non supera 1,15" ora STIMATO; strada 1 con carichi lunghi, F-tutto e "al massimo"; conti in programma; S'-F2 k = 14: **fatte** |
| `PIANO-v4.md` D2, `CONTROLLO.md` riga 8 e titolo | `git diff` | coerenti con il file |

## Problemi provati

### 1. MEDIO: in `CONTROLLO.md` R2 resta "tetto 1,146", la correzione del giro 3 non è arrivata lì

- Dove: `CONTROLLO.md` r. 343, R2: "soglia 1,15 non raggiunta; tetto 1,146 con tutte le 16 istanze".
- Il rapporto 17 (MEDIO 2) indicava questa riga fra quelle da correggere. `RISULTATI-KO-FINE.md` ora dice che 1,146 è
  il tetto delle **costanti** e che "non supera 1,15" è STIMATO; R2 invece lo scrive come tetto del guadagno.
- Controesempio dai dati: `conto.json` `C_266` dà F-tutto F1 = **1,1494**, sopra 1,146; con i core liberi F-tutto F2 =
  1,168 (`C_libero`). Quindi 1,146 non è neanche il massimo misurato con tutte le 16 istanze: è il valore F2 a 266 core.
- Effetto: chi legge solo `CONTROLLO.md` (Mirco) vede R2 come chiusa sotto 1,15, mentre il file dei risultati tiene
  aperte le strade 1 e 2. Il verdetto (R2 in riserva) non cambia.
- Correzione: "F-tutto (tutte le 16 istanze) 1,146 (MISURATO, F2); che le costanti di queste istanze non bastino per
  1,15 è STIMATO".

### 2. BASSO: "8,3-9,1 volte i bit di S'" mescola F1 e F2, la tabella mostra solo F2

- Dove: verdetto B1 ("l'host riceve 8,3-9,1 volte i bit di S'"), con la tabella a fianco.
- Prova: `varianti-riassunto.json`: B1-provato F2 10.236, F1 10.534; B1-tutto F2 10.860, F1 **11.218**. Il 9,08 di
  `ko_fine_rapporti.py` è 11.218 / 1.235 (B1-tutto **F1**), un numero che non è in tabella; dalla tabella (10.236 e
  10.860, i valori F2) si ricava 8,29-8,79.
- Correzione: "8,3-8,8 volte (F2; 9,1 con F1)", oppure filtrare `_F2` nello script.

### 3. BASSO: strada 2, F-tutto come "punto d'arrivo" invece che come tetto

- Dove: strada 2 ("F-provato, che così si avvicina a F-tutto (1,146-1,149, STIMATO come punto d'arrivo)").
- Prova: `costanti_da` (`ko_fine.py` r. 143) tiene un valore solo se è fermo in **tutti** i carichi. Un carico nuovo
  quindi può togliere costanti anche dalle 11 istanze già in F-provato e dalle 5 che sveglia. Con carichi nuovi le
  costanti di F-provato restano ⊆ quelle di F-tutto con gli stessi carichi ⊆ le 1.059 di oggi: F-tutto è il massimo
  delle costanti, non un punto a cui si arriva. In più 1,149 è il valore F1, e il file stesso dice che vale F2.
- È la stessa logica che il file applica bene a F-tutto ("carichi nuovi non aggiungono costanti").
- Correzione: "al più le costanti di F-tutto (1,146 con F2); i carichi nuovi possono anche toglierne".

## Note senza voto (non sono errori provati)

- Strada 1, "fino a K il chip gira intero": è un'ipotesi del conto (il rapporto 17 dava 1,112 su A se S' valesse già da
  K_S, con un cambio di variante a metà corsa non verificato). Il testo la scrive come costo, va bene così.
- `ko_fine_rapporti.py` scrive a mano gli N di C6-C8 invece di leggerli da `risveglio.json`: i numeri sono giusti
  (verificato sopra); è solo più fragile. La variabile `c` è riusata nell'ultimo ciclo, senza effetto.
- `CONTROLLO.md` r. 352 ("R2 si fa subito") non è nel diff e ora è vecchia, ma non falsa.

## Cosa non ho verificato

- Non ho rifatto tracce né compilazioni (niente corse pesanti); `ko_fine_conto.sh` non rilanciato (lo ha fatto il
  revisore 18).
- Se una variante fra F-provato e F-tutto superi 1,15: non misurato.
- I sì di Mirco e gli orari: non riletti in chat.

## Esito

Pre-Landing Review, giro 4: 3 problemi (0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO). Gate edits: non disponibile (script
assente), a mano nessuna modifica a test o CI. Codex: non installato. Specialisti ed edge-case audit: a mano.

**PULITO** (zero CRITICO e zero ALTO provati). I numeri misurati tornano, rifatti anche in un secondo modo; le
correzioni dei giri 1-3 in `RISULTATI-KO-FINE.md` sono fatte e non ne introducono di gravi; il verdetto "piccolo,
1,119 con 266 core" non cambia. Resta da portare in `CONTROLLO.md` R2 la correzione del tetto (1).
