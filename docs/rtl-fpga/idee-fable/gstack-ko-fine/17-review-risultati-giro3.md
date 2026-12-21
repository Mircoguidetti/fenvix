# Review dei risultati del knock-out più fine, giro 3 (skill gstack `review`, "full review", `--all-specialists`), 21/12/2026

Bersaglio: `RISULTATI-KO-FINE.md` dopo le correzioni dei giri 1 e 2 (rapporti 13-16), i programmi nuovi
`lab/rtl-fpga/idee-fable/ko_fine_k.py` e `ko_fine_rapporti.py` con `risultati/ko-fine/ko-k.json`, le righe cambiate di
`controllo-piano/CONTROLLO.md` (riga 8, titolo della riserva, R2) e di `PIANO-v4.md` (D2, sezione 11), da `git diff`.
Regole: `PIANO-KO-FINE.md`. Nessun file del repo modificato, salvo questo rapporto; i miei script sono in `/tmp/rv17/`.

## Come è stata fatta (skill seguita a mano)

- Letti `SKILL.md`, `sections/full-workflow.md`, `sections/edge-case-audit.md`, `checklist.md`, `specialists/*`
  (gstack `a7273c0`, copia in `/home/claude/gstack/src/review/`).
- Script `bin` di gstack **non installati**: saltati `gstack-review-log`, `gstack-gate-diff` (Gate edits: **non
  disponibile**; a mano: il diff tracciato tocca solo due righe di documenti, nessun test o CI), `gstack-banned-terms`,
  slop scan, learnings, Aside, `gstack-review-precision` (non serve: zero CRITICO). Codex: non installato.
- Specialisti ed edge-case audit: niente strumento Agent, quindi applicati a mano in un passaggio (testing,
  maintainability, reliability, API/dati, simplification, state machines, edge case).

## Controlli fatti e che tornano (verificato)

| Controllo | Comando | Esito |
| --- | --- | --- |
| Rapporti | `python3 -I ko_fine_rapporti.py risultati/ko-fine/conto.json risultati/risveglio-base.json` | 1,0215; 1,0128; 1,0067; 0,401; 0,0147; 0,566 (S = 1,191); 0,0278: uguali a +2,2%, +1,3%, +0,7%, 40%, 1,5%, 56%, 3% del testo |
| Riga K = 89 di `ko-k.json` rifatta da tracce diverse | `/tmp/rv17/k89.py` (tracce salvate da `ko_fine.py traccia` in `/home/claude/dati/tracce`, non quelle di `ko_fine_k.py`) | 8 carichi corti: F-provato 360, F-tutto 1.114 (= `ko-k.json`); 10 carichi: 360 e 1.059 (= "costanti nuove" del testo) |
| K = 2.600 per F-provato | ragionamento sui dati: una costante da K = 89 resta costante da 2.600; con 10 carichi il numero sta fra 360 (K = 89, 10 carichi) e 360 (K = 2.600, 8 carichi, tetto) | **esattamente 360**: stessa variante, stesso 1,119. "0 in più" è provato |
| `ko-k.json` contro revisore 16 | lettura | 360/1.114, 360/1.211, 373/1.227, 463/1.402: uguali alla tabella del rapporto 16 |
| 1,04 | `python3 -I`: 11.869 / (8.000 + 3.869 / 1,15) | 1,0444: conto giusto (ma vedi problema 1) |
| Strada 3 | `compilati/*.json` M1 k = 11 e 14 | S' 3.907, S'-F2 3.889, F-provato-F2 3.819; intero/intero-F2 a k = 14: istruzioni 45.566 → 45.401 (−0,4%), VCPL 4.095 → 3.383 (−17%): giusti |
| Soglie | `conto.json` `soglia_1_15` | 3.819 contro 3.716, 4.039 contro 4.026: giusti |
| Test | `python3 -I test_ko_fine.py` | `tutto passato`, exit 0 |
| Correzioni del giro 2 | lettura | base con la stessa pulizia (+1,3%, 40%), ±1,5%, "13 costruite, 11 confrontate", "3.889-3.907", piano che chiedeva la misura del K più alto (fatta), rapporti in programma: **fatte** |
| `CONTROLLO.md` e `PIANO-v4.md` | `git diff` | riga 8 "FATTO", R2 "1,119 ... +1,3% ... ±1,5% ... tetto 1,146 ... K più alto: non serve", D2 "1,119, sotto la soglia": coerenti con il file |

## Problemi provati

### 1. MEDIO: "la strada del K più alto è chiusa" poggia su un conto (1,04) che vale solo per i carichi corti

- Dove: `RISULTATI-KO-FINE.md`, strada 1 ("Con K alto il chip gira intero per gran parte del carico: su A ... = 1,04
  ... fatto, e la strada è chiusa"); `CONTROLLO.md` R2 ("K più alto misurato: non serve"). Nato con la correzione del
  giro 2.
- Prova. K è un ciclo assoluto (il salto in RAM è all'avvio, 1.578-2.569, uguale per tutti). Con la stessa formula del
  file e gli N di `ko_fine.base`:
  - A (11.869): 8.000 / N = 67%, risultato 1,044 (il caso scritto, il più corto degli 11).
  - C6 (147.884): 8.000 / N = 5,4%, 147.884 / (8.000 + 139.884 / 1,15) = **1,141**.
  - C7 (205.209): 3,9%, **1,143**. C8 (76.072): 10,5%, 1,132.
  Quindi "gira intero per gran parte del carico" è falso proprio per i carichi lunghi, che sono i più simili a un
  programma vero. In più la formula mette l'intero prima di K, mentre da K_S = 89 le costanti di S' valgono già: con
  S' prima di K, su A a K = 8.000 il conto dà 1,112, non 1,04 (serve però un passaggio da una variante all'altra a
  metà corsa, non verificato).
- Cosa regge: per **K = 2.600** la strada è chiusa con un dato (360 = 360 costanti, provato sopra). Per K = 4.000 e
  8.000 le costanti in più sono +13 e +103 (tetti su 8 carichi) e le varianti **non sono compilate**: "non serve" è
  probabile ma è una stima, non un MISURATO.
- Correzione: "K = 2.600: 0 costanti in più (MISURATO), strada chiusa; K = 4.000-8.000: +13 e +103 costanti al più
  (tetto su 8 carichi), non compilate; il conto 1,04 vale per il carico più corto, sui carichi lunghi il tratto prima
  di K pesa 4-10%". In R2 "K = 2.600 non serve (MISURATO); K più tardi pochi valori in più, non compilato".

### 2. MEDIO: "tetto 1,146, non supera 1,15" è un tetto sulle costanti, non sul guadagno

- Dove: strada 2 ("può salire al massimo fino a F-tutto, 1,146 (tetto: non supera 1,15)"), inizio della sezione ("il
  suo tetto (F-tutto, 1,146) è già sotto 1,15"), R2 di `CONTROLLO.md` ("tetto 1,146 con tutte le 16 istanze").
- Prova (`compilati/F_provato_F2.json` e `F_tutto_F2.json`, M1): con meno costanti (F-provato ha un sottoinsieme di
  quelle di F-tutto) il compilatore dà **VCPL più basso**: k = 12 3.571 contro 3.640, k = 13 3.545 contro 3.627. Il
  file stesso usa un salto del VCPL del 17% fra due varianti quasi uguali per giustificare la strada 3. Una variante
  fra F-provato e F-tutto (5 istanze aggiunte da carichi nuovi) può quindi compilare sopra 1,146; che superi 1,15 non
  è provato, ma neanche escluso: mancano 13,5 cicli di VCPL su 4.039 (0,3%), molto meno del rumore del 17%.
- È lo stesso punto del rapporto 15 (MEDIO 2), che chiedeva "salvo il rumore del compilatore (non misurato)": nel testo
  corretto la riserva è sparita e "non supera 1,15" è tornato secco.
- Correzione: "le costanti non salgono oltre quelle di F-tutto; il guadagno di F-tutto è 1,146, ma per il rumore del
  compilatore una variante intermedia potrebbe stare un po' sopra o sotto (non misurato)". La strada 2 resta come
  strada misurabile verso la soglia, non solo "per provare le costanti".

### 3. BASSO: "rimisurato qui con un programma salvato" e numeri di `ko-k.json` senza la parola "tetto"

- `grep -n "8000\|11869\|1.15" ko_fine_k.py ko_fine_rapporti.py`: il conto 1,04 non è in nessun programma
  (`ko_fine_k.py` conta solo costanti; `ko-k.json` non ha guadagni); anche "8-9 volte" (10.236 / 1.235 = 8,3;
  10.860 / 1.235 = 8,8, giusti) è fuori da `ko_fine_rapporti.py`, che il testo indica come la casa dei rapporti.
- Le cifre 373 (K = 4.000) e 463 (K = 8.000) sono tetti su 8 carichi (lo dice la docstring di `ko_fine_k.py`, non il
  testo). Il secondo modo indipendente per K = 2.600-8.000 è solo lo script del revisore 16, con le stesse funzioni di
  `ko_fine.py`; per K = 89 l'ho rifatto io da tracce diverse (uguale).
- Correzione: aggiungere 1,04 e 8-9 a `ko_fine_rapporti.py` (o togliere "con un programma salvato"), e "al più" davanti
  a 373 e 463.

### 4. BASSO: "Migliori con 266 core: ... S' e F-provato M1 k = 11" non vale per S'-F2

- `conto.json` `C_266`: `Sp_F2` migliore **M1 k = 14** (e `intero_F2` M1 k = 14). Il testo dà l'alternativa F2 solo per
  F-tutto ("F2: k = 10"), ma la base che decide è S'-F2. Correzione: "S' M1 k = 11 (F2: k = 14)".

## Cosa non ho verificato

- Non ho rifatto le tracce con K = 2.600-8.000 né compilato varianti con K alto (niente corse pesanti): per quelle
  righe di `ko-k.json` mi fido del programma e dello script del revisore 16.
- Se il passaggio da S' a una variante con più costanti a metà corsa si possa fare sulla FPGA: non verificato.
- I sì di Mirco e gli orari: non riletti in chat.

## Esito

Pre-Landing Review, giro 3: 4 problemi (0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO). Gate edits: non disponibile (script
assente), a mano nessuna modifica a test o CI. Codex: non installato. Specialisti ed edge-case audit: a mano.

**PULITO** (zero CRITICO e zero ALTO provati). Tutti i numeri misurati tornano; le correzioni dei giri 1 e 2 sono
fatte; il verdetto "piccolo, 1,119 con 266 core" non cambia. Le due correzioni del giro 2 sulle strade per 1,15
chiudono però con parole più forti dei dati: "strada chiusa" per il K più alto vale solo per K = 2.600 (1), e "non
supera 1,15" per F-tutto è un tetto sulle costanti, non sul guadagno (2).
