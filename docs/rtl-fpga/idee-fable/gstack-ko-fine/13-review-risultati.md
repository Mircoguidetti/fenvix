# Review dei risultati del knock-out più fine (skill gstack `review`, "full review", `--all-specialists`), 21/12/2026

Bersaglio: `RISULTATI-KO-FINE.md` (114 righe, non in commit), il commit `8f1f506d` (decisioni D1-D6 in
`PIANO-v4.md` §11 e `controllo-piano/CONTROLLO.md` §3), la correzione di `ko_fine.py` (`cmd_conto` legge i
confronti). Regole: `PIANO-KO-FINE.md`. Dati: `lab/rtl-fpga/idee-fable/risultati/ko-fine/` e `/home/claude/dati`.
Nessun file del repo modificato, salvo questo rapporto.

## Come è stata fatta (skill seguita a mano)

- Skill letta: `SKILL.md`, `sections/full-workflow.md`, `sections/edge-case-audit.md`, `checklist.md`, `specialists/*`
  (gstack `a7273c0`, copia in `/home/claude/gstack/src/review/`).
- Script `bin` di gstack **non installati** (`~/.claude/skills/gstack` non esiste): saltati `gstack-review-log`,
  `gstack-gate-diff` (Gate edits: **non disponibile, script assente**; a mano: nel bersaglio non ci sono modifiche a
  test o CI, `test_ko_fine.py` è nuovo e non tocca altri test), `gstack-banned-terms`, slop scan, learnings, Aside,
  `gstack-review-precision`. Codex: `which codex` vuoto, quindi **non installato**: niente voce esterna.
- Specialisti ed edge-case audit: in questa sessione non c'è lo strumento Agent, quindi **non sono stati lanciati come
  sotto-agenti**; le loro liste (testing, maintainability, reliability, API/dati, simplification, state machines,
  edge-case "defensive-security and chaos engineer") sono state applicate a mano, in un solo passaggio.
- Questa è la skill gstack, non il revisore esterno: per CLAUDE.md il giro sui risultati chiede anche un'altra istanza
  di Claude che riceva solo i file e la domanda. Da qui non posso lanciarla (niente strumento Agent): lo deve fare chi
  mi ha lanciato.

## Comandi eseguiti e cosa torna (verificato)

| Controllo | Comando | Esito |
| --- | --- | --- |
| Guadagni (secondo conto) | `bash lab/rtl-fpga/idee-fable/ko_fine_conto.sh /home/claude/dati` | 13 guadagni C266 e C libero uguali a `conto.json` alla 4a cifra; operazioni senza `const` uguali per 13 varianti |
| Tabella "In breve", dettagli, soglia | lettura di `conto.json` e `varianti-riassunto.json` con `python3 -I` | 1,0954 / 1,103 / 1,149 / 1,892 / 1,968, F2 1,119 / 1,146 / 1,939 / 2,047, bit 1.235 / 1.717 / 2.584 / 10.534 / 11.218, costanti nuove 360 / 1.059 / 11.007 / 11.706, migliori k, core liberi: **tutti uguali** |
| Lascia-uno-fuori | conteggio di `lascia_uno_fuori` | F-provato 48 (C3 40 `tlb_pmp` + 7 `pma`, C4 1); F-tutto rotture in 7 carichi; B1 in 10; B rompe 1.610: **uguali** |
| Confronti | 121 file-voce in `confronti/*.json` | tutti `primo_diverso = null`, K = 89 (intero_F2 K = 0); C7 408-519 s; media 118 s contro 100-110 s stimati |
| Copie dei dati | `diff -r confronti`, `cmp conto.json`, `diff compila-corsa.txt` repo contro `/home/claude/dati` | uguali |
| Conversione | `cmp` di `A.fnx`, `A.ist.json`, `B.fnx`, `B.ist.json` contro `head/` | uguali byte per byte |
| Prova (b) | `compilati/intero.json` M1 k = 12 | VCPL 3.954 |
| Tracce | `tracce-corsa.txt` | 25.706 nodi + 1.534 registri = 27.240, 26-406 s |
| Correzione di `cmd_conto` | copia dei dati in `/tmp/rv13`, `primo_diverso = 500` messo a mano su C3, poi su C8 | C3: `ErroreKoFine: F_tutto_F1 diverge su C3 al ciclo 500`; C8: il conto va avanti e scrive `diverge_su_C8: {F_tutto_F1: 500}`. **La correzione funziona** |
| Test | `python3 -I test_ko_fine.py` | `tutto passato` (exit 0) |
| D1-D6 | `git diff HEAD~1`, `n4-memoria/N4-MEMORIA.md` r. 90-91 | D5 "O8 sì, O5 no per ora", 18/12 12:59: **uguale**. D1 no, D2 sì R2 e no alla misura insieme, D3 sì con sì il giorno della spesa e non prima della quota F2, D4 v1 subito e v4 in parallelo, D6 sì a N2 e N7 (a): **uguali** in tutti e due i file (sui messaggi della chat vedi "Cosa non ho verificato") |
| Revisioni citate | lettura di `01-12` | esiti e conteggi dei giri 1-5 e del codice uguali a r. 98-105 |

Verdetto contro le regole del piano: F-provato 1,103 (F1) o 1,119 (F2), tutti e due in 1,06-1,15, quindi "piccolo"
come scritto. Il verdetto in sé segue la regola. I problemi sotto riguardano come è presentato e la proposta.

## Problemi provati

### 1. ALTO: la proposta "Come arrivare a 1,15 provato" (r. 44-56) non può arrivare a 1,15 con 266 core

- r. 46: "F-tutto arriva a 1,149: la strada più corta è provare le costanti delle 5 istanze con più carichi"; r. 51:
  "F-tutto diventa 'provato' con il suo numero"; r. 54: "Se il numero scende sotto 1,15 con i carichi nuovi".
- Prova. (a) Il numero di F-tutto è già **sotto** 1,15: `conto.json` `C_266.F_tutto_F1.guadagno = 1.14943`,
  `F_tutto_F2 = 1.14617`. Con la regola del piano (r. 99-100 del piano, "1,06-1,15 piccolo") F-tutto "provato con il
  suo numero" resta **piccolo**, non VIVA. (b) Con carichi in più le costanti possono solo diminuire: costante = "non
  cambia in tutti i carichi e ha lo stesso valore" (piano, passo 2), quindi l'insieme imparato da più carichi è un
  sottoinsieme delle 1.059 di oggi. Se nessuna si rompe, il `.fnx` è lo stesso e la compilazione ridà 1,1494; se una si
  rompe, restano più operazioni. Il passo 1 dà quindi al massimo 1,1494 con 266 core.
- Il passo 3 ("se scende sotto 1,15") è quindi sempre vero, e l'appoggio "fa già 1,168" (r. 55) è il numero con i core
  liberi, mentre il verdetto si decide con 266 core (piano r. 95).
- Effetto: Mirco potrebbe dare il sì a 2-3 h di lavoro (r. 50) aspettandosi un VIVA che quei passi non possono dare.
  La regola di CLAUDE.md chiede la strada per l'obiettivo "con i numeri".
- Correzione: scrivere che il passo 1 prova F-tutto ma lo lascia a 1,149 al massimo (piccolo); che per passare 1,15
  servono istruzioni in meno (circa 20 con F1, circa 131 con F2, vedi 2), cioè la proposta 2 di
  `RISULTATI-RISVEGLIO.md`, o la strada del piano r. 145-146 (K più alto di K_S, che può dare **più** costanti), che
  il piano permette proprio quando il risultato è fra 1,06 e 1,15 e che il file dei risultati non nomina.

### 2. MEDIO: il numero che decide è F1, ma il piano dice che vale F2 quando l'intero-F2 è misurato, e il file non spiega la scelta

- Piano r. 112: "Vale il numero di F2 solo se l'intero con la pulizia F2 è compilato e misurato come gli altri;
  altrimenti vale F1." `compilati/intero_F2.json` esiste, k 9-32 e 16-40 come gli altri, e i confronti di intero_F2
  sono tutti uguali: la condizione c'è.
- Il file mette F1 come numero principale (r. 28 "quella che decide" 1,103; r. 34; r. 36) senza dire perché. Il piano
  r. 96 ("la stessa pulizia usate per S'") si può leggere anche a favore di F1: le due righe del piano non sono
  allineate, ma il file deve dire quale ha usato.
- Con F2 cambiano due numeri: F-provato 1,119 (1.100 istruzioni da togliere, non 1.700); F-tutto 1,146, con **13,5 cicli
  di VCPL e circa 131 istruzioni** mancanti (`soglia_1_15.F_tutto_F2`: vcpl 4.039 contro 4.025,5; istruzioni 39.359
  contro 39.228), non 2 cicli e 20 istruzioni (r. 36, r. 89). Per F-tutto il file prende il numero migliore (F1); con i
  core liberi prende F2 (1,168, r. 55). Il verdetto non cambia (piccolo in tutti e due i casi).
- Correzione: una riga che dice quale vale e perché, e i due "quanto manca" tutti e due.

### 3. MEDIO: "recupera quasi tutto quello che il risveglio aveva tolto" (r. 37) è circa la metà

- Calcolo (`python3 -I`, da `conto.json` e `RISULTATI-RISVEGLIO.md` r. 82, S = 1,191 con 266 core):
  (1,1494 - 1,0954) / (1,191 - 1,0954) = **0,565**. In istruzioni: (41.323 - 39.527) / 3.245 = **0,553**
  (3.245 = S' meno S a k = 11, `RISULTATI-RISVEGLIO.md` r. 36).
- "Quasi tutto" dice più dei dati. Correzione: "circa il 55% di quello che il risveglio aveva tolto".

### 4. BASSO: due numeri del "quanto manca" sono stime, non misure

- r. 89-90, nella sezione "Dettagli (MISURATO)": "circa 20 istruzioni" e "circa 1.700 istruzioni" vengono da
  `istruzioni_obiettivo = vcpl_max × istruzioni / vcpl` (`ko_fine.py` `cmd_conto`), cioè da una proporzione che
  suppone lo stesso rapporto VCPL/istruzioni. Andrebbero scritti STIMATO (il VCPL 3.413 contro 3.411 invece è misurato).

### 5. BASSO: k provati scritti male (r. 15)

- r. 15: "M1 k = 6-32, M2 k = 16-40". Nei `compilati/*.json` le B1 sono state provate da M1 k = 5 (B1_provato_F2,
  B1_tutto_F1, B1_tutto_F2) e M2 da k = 11-12. 671 compilazioni in tutto (il piano ne stimava circa 590). Correzione:
  "M1 k = 5-32, M2 k = 11-40 (sotto 9 e 16 solo con la regola k - 1)".

### 6. BASSO: citazione con righe sbagliate (r. 60)

- r. 60: "0,85-0,99, `RISULTATI-RISVEGLIO.md` r. 72-84". In quel file i numeri del ritorno sono a r. 27 e nella
  tabella di r. 63-70 (0,855-0,997); r. 72 è il caso peggiore (0,931-0,995) e r. 74-84 sono di S' senza ritorni.
  Correzione: r. 63-72.

### 7. BASSO: "due revisori ... hanno anche rifatto una traccia (C4)" (r. 113-114): l'ha rifatta uno solo

- `11-review-codice.md` r. 31: traccia C4 rifatta, 0 diversi. `12-revisore-esterno-codice.md` non la rifà: r. 79-80
  dice solo che `test_ko_fine.py` non prova `traccia()`. Correzione: "uno dei due (`11-...`) ha rifatto una traccia".

### 8. BASSO: segnaposto non riempito (r. 105)

- r. 105 finisce con "Risultati: RISULTATI_REVISIONE". Va sostituito con l'esito di questa review (e di quella del
  revisore esterno sui risultati, se c'è).

### 9. BASSO: due righe di `CONTROLLO.md` restano com'erano dopo la D2

- r. 91, riga 8: lo stato è "DECISO SÌ A R2", ma l'ultima colonna dice ancora "in riserva per decisione di Mirco".
- r. 335, titolo "Riserva delle leve di velocità (nessun lavoro finché la 3a non dà t_x)": manca l'eccezione per R2, che
  invece c'è a r. 351 e in `PIANO-v4.md` r. 745. La riga R2 (r. 343) dice ancora "circa 3 h" e non porta al risultato.
- Sono incoerenze di testo; le decisioni scritte sono giuste (vedi tabella sopra).

## Cosa non ho verificato

- I sì di Mirco: il "Si" delle 11:52:21 UTC c'è (`read_thread` del thread "Scrivere le decisioni D1-D6 nel piano",
  primo messaggio, autore Mirco). Il "Sì a tutto" delle 11:51 e il messaggio del coordinatore delle 11:45 non li ho
  ritrovati: la chat del progetto si legge solo dall'inizio, e due pagine da 100 messaggi coprono solo il 14/12
  21:29-22:19; non ho sfogliato i 7 giorni fino al 21/12. Ho controllato che i file dicano le decisioni D1-D6 date
  nel compito.
- Gli orari del lavoro: il thread è nato alle 11:52:32 UTC (`list_threads`) e i file dei risultati hanno l'ora 14:24,
  quindi 11:52-14:25 torna.
- Non ho rifatto tracce, costruzioni, confronti o compilazioni: ho ricontato dai file salvati.

## Esito

Pre-Landing Review: 9 problemi (0 CRITICO, 1 ALTO, 2 MEDIO, 6 BASSO). Gate edits: non disponibile (script
`gstack-gate-diff` assente); a mano nessuna modifica a test esistenti. Codex: non installato. Specialisti ed
edge-case audit: fatti a mano, senza sotto-agenti (strumento Agent assente).

**NON PULITO** (1 ALTO provato: la proposta per arrivare a 1,15 non può arrivarci con 266 core). I numeri del file
tornano tutti con i dati e con il secondo conto; il verdetto "piccolo" segue la regola del piano; le decisioni D1-D6
scritte sono quelle date da Mirco; la correzione di `cmd_conto` funziona.

Recommendation: correggere la sezione "Come arrivare a 1,15" (r. 44-56) prima di mandarla a Mirco, perché il suo
passo 1 lascia F-tutto al massimo a 1,1494 con 266 core, cioè sotto la soglia.
