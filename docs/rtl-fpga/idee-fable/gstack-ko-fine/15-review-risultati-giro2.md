# Review dei risultati del knock-out più fine, giro 2 (skill gstack `review`, "full review", `--all-specialists`), 21/12/2026

Bersaglio: `RISULTATI-KO-FINE.md` (127 righe, non in commit) dopo le correzioni del giro 1 (`13-review-risultati.md`,
`14-revisore-esterno-risultati.md`); le righe cambiate di `controllo-piano/CONTROLLO.md` (riga 8 a r. 91, titolo della
riserva a r. 335, R2 a r. 343) e di `PIANO-v4.md` (D2, r. 757), da `git diff`. Regole: `PIANO-KO-FINE.md`. Dati:
`lab/rtl-fpga/idee-fable/risultati/ko-fine/` e `/home/claude/dati`. Nessun file del repo modificato, salvo questo
rapporto; i miei conti sono in `/tmp/rv15/` e in comandi `python3 -I` a riga di comando.

## Come è stata fatta (skill seguita a mano)

- Skill letta: `SKILL.md`, `sections/full-workflow.md`, `sections/edge-case-audit.md`, `checklist.md`, `specialists/*`
  (gstack `a7273c0`, copia in `/home/claude/gstack/src/review/`).
- Script `bin` di gstack **non installati** (`~/.claude/skills/gstack` non esiste): saltati `gstack-review-log`,
  `gstack-gate-diff` (Gate edits: **non disponibile**; a mano: il bersaglio non tocca test o CI), `gstack-banned-terms`,
  slop scan, learnings, Aside, `gstack-review-precision` (non serve: zero CRITICO). Codex: non installato.
- Specialisti ed edge-case audit: niente strumento Agent in questa sessione, quindi applicati a mano in un solo
  passaggio (testing, maintainability, reliability, API/dati, simplification, state machines, edge case), non come
  sotto-agenti.

## Comandi eseguiti e cosa torna (verificato)

| Controllo | Comando | Esito |
| --- | --- | --- |
| Secondo conto | `bash ko_fine_conto.sh /home/claude/dati` | 13 guadagni (266 core e core liberi) e 13 conteggi di operazioni senza `const` uguali a `conto-corsa.txt`, `conto.json` e al testo r. 26-32, 71-77 |
| Bit per ciclo F2 | `varianti-riassunto.json` `ingressi_host_bit_per_ciclo` | F-provato 1.717, F-tutto-F2 2.583, B1-provato-F2 10.236, B1-tutto-F2 10.860, S' 1.235: uguali alla tabella (ora colonna F2) |
| Soglia | `conto.json` `soglia_1_15` | F-provato-F2: 40.725 − 39.625 = 1.100 istruzioni, VCPL 3.819 contro 3.715,9; F-tutto-F2: 4.039 contro 4.025,5 (13,5 cicli), 39.359 − 39.228 = 131 istruzioni; F1 3.413 contro 3.411,3: uguali a r. 35-39, 95-97 |
| Rapporti | `python3 -I` | 1,1189/1,0954 = 1,0215 (+2,2%); 1,1189/1,1048 = 1,0128 (+1,3%); 1,15/1,1189 = 1,028 (3%); (1,1494 − 1,0954)/(1,191 − 1,0954) = 0,565 (56%); 10.236/1.235 = 8,3 e 10.860/1.235 = 8,8 (8-9 volte): **tutti giusti** |
| k provati | lettura di `compilati/*.json` | M1 da 5 a 32, M2 da 11 a 40, 671 compilazioni; il primo k di ogni variante non sta: r. 15 giusta |
| Lascia-uno-fuori | `varianti.json` (dati completi) | F-provato C3: `tlb_pmp` 40 + `pma` 7, C4: `tlb_pmp` 1 = 48; F-tutto rotture in C1-C7 (7 carichi), ognuna delle 5 istanze di `W_uno` si rompe lasciando fuori il suo carico; C8 zero: uguali a r. 29-30, 41-43, 86-90 |
| Confronti | `confronti/*.json` | 11 file × 11 varianti = 121, `primo_diverso` sempre `null`; `diff -r` con `/home/claude/dati/confronti`: uguali |
| Citazioni | `RISULTATI-RISVEGLIO.md` | salto in RAM 1.578-2.569 a r. 47; ritorno 0,855-0,997 nella tabella r. 63-70; S = 1,191 a r. 82: giuste |
| Test | `python3 -I test_ko_fine.py` | `tutto passato` (exit 0) |
| Righe cambiate fuori dal file | `git diff` | riga 8, titolo della riserva, R2 e D2 dicono 1,119 MISURATO, sotto 1,15, tetto 1,146, prossima strada K più alto: coerenti con il file |

### Le correzioni del giro 1, una per una

| Rilievo del giro 1 | Correzione | Esito |
| --- | --- | --- |
| ALTO (13) / MEDIO (14): "carichi nuovi" non porta a 1,15 | r. 43-44, 51-56: strada tolta, al suo posto K più alto e divisione | corretto nel fondo; la frase nuova dice più dei dati: problema 2 sotto |
| MEDIO: vale F2 | r. 23-24 e tabella con F2 davanti | corretto; ha portato il problema 1 sotto |
| MEDIO: "quasi tutto" | r. 40-41: 56% | corretto |
| BASSO: STIMATO | r. 36, 39, 95 | corretto |
| BASSO: k provati | r. 15 | corretto |
| BASSO: righe citate | r. 63: "r. 63-70" | corretto (la tabella sta in 63-70) |
| BASSO: chi ha rifatto la traccia | r. 127 | corretto |
| BASSO: segnaposto | r. 113-118 | corretto; conteggi dei rapporti 13 e 14 uguali |
| BASSO: tre righe di `CONTROLLO.md` | r. 91, 335, 343 | corretto |
| BASSO (14): proporzione debole | r. 98 | corretto |

## Problemi provati

### 1. MEDIO: "da 1,095 a 1,119" confronta due pulizie diverse; il 40% del salto viene dalla sola pulizia F2

- Dove: r. 22 ("alza il guadagno da 1,095 a 1,119"), r. 83-84 ("La sola pulizia F2 vale poco"), `CONTROLLO.md` r. 343
  (R2: "1,119 con 266 core (MISURATO il 21/12, da 1,095 ...)"). Nato con la correzione del giro 1 (passaggio a F2).
- Prova. Il piano, passo 5 (r. 75-76): "La base del guadagno del knock-out fine con F2 è S'-F2 contro intero-F2
  (**non 1,095**)". Con `conto.json`: S' 1,0954 (F1), S'-F2 1,1048, F-provato-F2 1,1189, F-provato-F1 1,1027.
  - Salto scritto: 1,1189 / 1,0954 = +2,2%.
  - Knock-out fine con la stessa pulizia: 1,1189 / 1,1048 = **+1,3%** (F2) e 1,1027 / 1,0954 = **+0,7%** (F1).
  - Quota della sola pulizia F2 nel salto: (1,1048 − 1,0954) / (1,1189 − 1,0954) = **0,40**. "Vale poco" (r. 83) è
    il 40% del miglioramento del titolo.
- La r. 35 dà già i due numeri (+2,2% e +1,3%), quindi il dato c'è; il titolo e la riga R2 però attribuiscono al
  knock-out più fine anche la parte della pulizia. Il verdetto (piccolo, 1,119 contro 1,15) non cambia.
- Correzione: nel titolo e in R2 "da 1,105 (S' con la stessa pulizia) a 1,119"; a r. 83-84 "la sola pulizia F2
  porta S' da 1,095 a 1,105 (+0,9%), il 40% del salto".

### 2. MEDIO: "carichi nuovi non lo possono alzare" / "possono solo togliere costanti" è più forte dei dati

- Dove: r. 43-44 ("Carichi nuovi non lo possono alzare: ... le costanti restano o calano") e r. 51-52 ("Carichi nuovi
  non servono a salire ...: possono solo togliere costanti", detto per F-provato). Frase nuova del giro 1.
- Prova (a), per F-provato è falso nel codice: la regione di F-provato è `W_prov = W − W_uno`, con `W_uno` le istanze
  svegliate da un solo carico (`ko_fine.py` r. 305-306, `quanti_carichi` contato sui carichi). Un carico nuovo che
  sveglia una delle 5 istanze di `W_uno` la sposta in `W_prov`, e F-provato **guadagna** le sue costanti (fino a quelle
  di F-tutto: 669 contro 1.368 costanti in tutto). Carichi nuovi possono quindi alzare F-provato verso F-tutto.
- Prova (b), meno costanti non vuol dire guadagno più basso: le costanti di F-provato-F2 sono un sottoinsieme di quelle
  di F-tutto-F2 (669 su 1.368, stessi valori: controllato su `varianti.json`), eppure il compilatore dà VCPL **più
  basso** con meno costanti: M1 k = 12 3.571 contro 3.640, k = 13 3.545 contro 3.627 (`compilati/F_provato_F2.json`,
  `F_tutto_F2.json`; anche le istruzioni: 40.822 contro 41.784 a k = 12). Lo stesso file lo dice a r. 58-59 (−0,4%
  istruzioni, −17% VCPL). Quindi "le costanti calano" è vero, "il guadagno non può salire" non è provato.
- Effetto: per CLAUDE.md una strada non si esclude senza dato verificato. La conclusione pratica (i carichi nuovi non
  sono la strada per 1,15: al più portano F-provato al tetto di F-tutto, 1,146, salvo il rumore del compilatore) regge;
  la parola "non possono" no.
- Correzione: "con più carichi le costanti di F-tutto non crescono, quindi i carichi nuovi non lo alzano se non per il
  rumore del compilatore (non misurato); F-provato invece può salire fino al tetto di F-tutto (1,146) se i carichi
  nuovi svegliano le 5 istanze".

### 3. MEDIO: il piano dice di misurare "K più alto" proprio in questo caso; il file lo rimanda senza dirlo

- Piano, Piano B (r. 145-146): "un K per i valori di W più alto di K_S ... può dare più costanti; **si misura solo se il
  risultato è fra 1,06 e 1,15**". Il risultato è 1,119, dentro l'intervallo.
- Il file (r. 53-56, 65-67) la propone come "prossima, quando serve", "Non misurato", e la R2 di `CONTROLLO.md` r. 343
  la stima 1-1,5 h. Non dice che il piano approvato la prevedeva in questo caso, né perché non è stata fatta.
- La frase del piano si può leggere come permesso ("solo se") e non come obbligo, e la tabella della stima del piano
  (r. 116-124) non la conta: per questo MEDIO e non ALTO. Ma in un caso o nell'altro il file deve dirlo.
- Correzione: una riga "il piano prevedeva questa misura per un risultato fra 1,06 e 1,15; non l'ho fatta perché ...;
  serve il sì di Mirco per farla ora o dopo la 3a" (con il sì di Mirco al passo, regola di CLAUDE.md).

### 4. BASSO: r. 58, "S' in 11 core con VCPL 3.819-3.907": 3.819 non è S'

- `compilati/*.json`, M1 k = 11: S' 3.907, S'-F2 3.889; 3.819 è F-provato-F2. Correzione: "S' e F-provato in 11 core
  con VCPL 3.819-3.907" oppure "S' 3.889-3.907".

### 5. BASSO: r. 15 dice 13 varianti confrontate, r. 92 dice 11

- r. 15: "13 varianti costruite, compilate (...) e confrontate con l'originale a ogni ciclo su tutti gli 11 carichi".
  `confronti/*.json`: 11 varianti per carico (mancano `intero` e `Sp_vecchia`), come dice r. 92. Correzione: "13
  costruite e compilate, 11 confrontate".

### 6. BASSO: i rapporti nuovi non stanno in un programma salvato

- +2,2%, +1,3%, 56%, "8-9 volte", "a circa il 3%" sono fatti a mano: non sono in `ko_fine.py cmd_conto` né in
  `ko_fine_conto.sh` (grep di `1.191` e dei rapporti: niente). CLAUDE.md: "Ogni calcolo ... fatto da un programma
  salvato con i dati, rifatto in un secondo modo". Li ho rifatti io (tabella sopra): sono tutti giusti.

## Cosa non ho verificato

- I sì di Mirco delle 11:51 e 11:52 UTC e gli orari del lavoro (11:52-14:25): non riletti in chat; il giro 1 ha trovato
  il "Si" delle 11:52:21.
- Non ho rifatto tracce, costruzioni, confronti o compilazioni (niente corse pesanti): ho ricontato dai file salvati e
  ho rifatto il secondo conto e il test piccolo.
- Se "K più alto" porta più costanti: non misurato da nessuno.

## Esito

Pre-Landing Review, giro 2: 6 problemi (0 CRITICO, 0 ALTO, 3 MEDIO, 3 BASSO). Gate edits: non disponibile (script
assente), a mano nessuna modifica a test. Codex: non installato. Specialisti ed edge-case audit: a mano, senza
sotto-agenti.

**PULITO** (zero CRITICO e zero ALTO provati). Tutti i numeri del file tornano con i dati salvati e con il secondo
conto; le 15 correzioni del giro 1 sono fatte; il verdetto "piccolo, 1,119 con 266 core" segue la regola del piano.
Da sistemare nel testo prima di mandarlo a Mirco: la base del "da 1,095" (1), il "non possono" sui carichi nuovi (2),
e dire perché la misura "K più alto" prevista dal piano non è stata fatta (3).
