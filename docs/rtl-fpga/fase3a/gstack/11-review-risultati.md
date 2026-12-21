# Fase 3a: revisione dei risultati (commit ce03c66d, base f70611ed), giro 4

Oggetto: le righe cambiate dal commit ce03c66d in `lab/rtl-fpga/fase3a/` (`RISULTATI.md`, `conto/otto.py`,
`conto/otto.awk`, `conto/prova_otto.sh`), lette dentro tutto `RISULTATI.md`. Domanda: le frasi e i numeri cambiati
sono veri rispetto ai dati, al codice e alle fonti? Le etichette sono giuste? Le conclusioni dicono più dei dati? Il
codice e le prove nuove sono giusti, e le prove si accorgono di un errore (mutanti)?

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti qui, temporanei in `/tmp/ris-review4/`):** i file del commit estratti con
  `git archive ce03c66d` in `/tmp/ris-review4/lab/rtl-fpga/`; `prova_otto.sh` dalla copia (cartella di costruzione e
  copia di `aws-fpga` spostate in `/tmp/ris-review4`, `TMPDIR` lì): "PROVA OTTO: OK", codice 0; `otto.py` e `otto.awk`
  sulla corsa vera (righe `lr10` uguali); ogni numero cambiato rifatto da capo con un mio programma (formula del
  piano sez. 5, fattori massimi per bisezione); 7 mutanti sulle copie; il controllo nuovo di `otto.py` senza
  `lr10_x86` e senza la riga del 64 core k 96; le fonti (`corsa-21-12.txt`, `PIANO-3a.md` sez. 5 e 7, `dati.txt`,
  `PIANO-v3.md` r. 57) e le due revisioni del giro 3 (`10-review-risultati.md`, `10b-revisore-esterno-risultati.md`).
- **NON verificato:** quanti byte scambia davvero lr10 (non ha FNX-IR; RISULTATI lo dice); la matrice 8 × 8 vera e
  k con 8 FPGA (non misurati da nessuno). Gli specialisti della skill non sono partiti come sotto-agenti e la voce
  esterna della skill non c'è (sezione "Come ho seguito la skill").

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 2.**

## Confermati (con la prova)

- **In cima, r. 26-27: "3 casi su 4 con i byte × 3,32 (in 4 su 4 con × 2,10), nel pesante no".** Margini rifatti
  da capo, caso leggero con f = 3,32: k 96 1,112 (250) e 1,667 (375), k 80 0,938 (250) e 1,407 (375) → 3 su 4. Con
  f = 2,10: 1,301, 1,952, 1,098, 1,647 → 4 su 4. Caso pesante: con 3,32 al più 0,249, con 2,10 al più 0,963 (k 96,
  375 MHz) → "nel pesante no" vale per tutte e due le stime. Il "4 su 4" si legge anche dalle righe stampate dai
  programmi: i fattori massimi del caso leggero sono 4,04, 6,18, 5,39, 2,85, tutti sopra 2,10; quelli del pesante
  1,19, 2,04, 1,72, 0,71, tutti sotto 2,10. I rilievi BASSO 2 del giro 3 (10) e BASSO 1 (10b) sono chiusi.
- **Intestazione della tabella, r. 45: "bande M3 e M4: una corsa di 512 raffiche per punto".** `corsa-21-12.txt`
  ha 8 righe M3 e 2 righe M4, una per punto, tutte con `raffiche=512`, dentro tre chiamate con `errori=0`. Vero.
  BASSO 4 di 10b chiuso.
- **Citazione di R5, r. 118.** `PIANO-3a.md` r. 252: "i suoi byte scambiati si stimano dal 64 core in proporzione,
  come fa già la fase 2". La citazione ora è parola per parola. BASSO 3 di 10b chiuso.
- **Punto 2 della sezione lr10, r. 143-148.** "toglie una delle quattro ipotesi prudenti": le quattro sono elencate
  a r. 100-103 (lettore al massimo, attesa doppia, k = 1,5, 404 ns); la matrice cambia solo R_i (piano sez. 5 e R4).
  Vero. Numeri rifatti: lettore al massimo invece della media vale 10,724 µs; caso pesante con il lettore medio
  21,823 µs (stampato uguale da `otto.py` e da `otto.awk`: "21.82"); 21,82 − 14,68 = 7,14 → "7,1 µs sopra il
  budget"; k = 1,5 invece di 1,0 vale 10,715 µs sul caso pesante intero. "si toglie solo misurando sulla
  f2.48xlarge": come il piano sez. 5 ("si misura sulla f2.48xlarge") e "Cosa resta da misurare" r. 158-159. "A2 è
  l'unico che riduce i byte stessi": dei quattro passi elencati (A2, matrice, 375 MHz, modo con l'host) è vero.
  MEDIO 1 di 10 e BASSO 2 di 10b chiusi.
- **Codice nuovo.** `otto.py` r. 205-206 e `otto.awk` r. 72 scrivono la stessa formula: a_hi + f × 1,5 × (W/B_w +
  R_min/B_r), cioè il caso pesante con R_min al posto di R_max; in awk `f` a r. 72 è già `lx / cx` (r. 69), non la
  variabile del giro dei clock di r. 64. Il controllo nuovo di `otto.py` r. 194-197 funziona: senza la riga
  `lr10_x86` in `dati.txt` stampa "MANCA: lr10_x86 o la riga del 64 core in dati.txt" ed esce con 2; senza la riga
  `64core-F8-k96` lo stesso, codice 2 (prima: StopIteration o KeyError). L'aperto del giro 3 è chiuso.
- **Conti a mano nei commenti di `prova_otto.sh` r. 63-66.** Esponente ln(34865/3291)/ln(1470854/32565) = 0,61944;
  f2 = 3,32121^0,61944 = 2,10335; 3.000 + 2,1034 × 4.871,6 = 13.247; 6.404 + 2,1034 × 11.376 = 30.332; lettore medio
  6.404 + 3,3212 × 1,5 × 4.871,6 = 30.674; t_max = 35.958 − 20.540 = 15.418; (15.418 − 3.000)/4.871,6 = 2,549 → 2,55;
  (15.418 − 6.404)/11.376 = 0,792 → 0,79. Tutti giusti, e le stringhe cercate sono quelle stampate.
- **Le prove si accorgono degli errori (mutanti sulle copie, ognuno rimesso a posto dopo):**
  1. awk, lettore medio con RHI → "DIVERSI python e awk" e "MANCA (awk, lr10 a mano)", FALLITA;
  2. python e awk insieme, lettore medio senza k = 1,5 → "MANCA (python ...)" e "MANCA (awk ...)", FALLITA;
  3. python e awk insieme, f2 con esponente 0,5 → MANCA nei due, FALLITA;
  4. python e awk insieme, fattore massimo pesante con a_lo → MANCA nei due, FALLITA;
  5. il mutante del BASSO 1 del giro 3 (`34865 / 3291` → `34865 / 1000` nei due) → MANCA nei due, FALLITA
     (nel giro 3 passava);
  6. il secondo mutante del BASSO 1 del giro 3 (fattore massimo leggero con a_hi nei due) → MANCA nei due, FALLITA
     (nel giro 3 passava). Il BASSO 1 del giro 3 è chiuso;
  7. vedi "Aperti": un errore solo a 375 MHz, uguale nei due programmi, passa.
- **Gate Integrity, letta a mano** (prior learning applied: `gate-diff-misses-italian-test-names`, confidenza 8/10,
  del 21/12): `prova_otto.sh` ha solo righe aggiunte; nessuna prova tolta o allentata.

## Rilievi (con la prova)

### BASSO 1. Punto 2: 21,82 µs è il caso migliore dopo la matrice, non il risultato

RISULTATI.md r. 145-146: "Con f = 3,32 quell'ipotesi vale circa 10,7 µs: con il lettore alla media il caso pesante
scende da 32,55 a 21,82 µs". Il piano (`PIANO-3a.md` r. 179-180) dice che il lettore più carico "sta fra la media
(8.716 B) e 7 × 5.120 B = 35.840 B", e il più carico non può stare sotto la media. Quindi la matrice vera dà un caso
pesante fra 21,82 e 32,55 µs: 10,7 µs è il guadagno **massimo**, e "7,1 µs sopra il budget" è il **minimo** che
resta. La frase scrive il caso "lettore alla media" (quindi alla lettera è vera), ma "quell'ipotesi vale 10,7 µs"
si legge come il guadagno della matrice. La conclusione ("ancora sopra il budget", "A2 è il passo che conta") con la
lettura giusta diventa più forte, non più debole: per questo BASSO. Correzione: "vale al più circa 10,7 µs: anche
con il lettore alla media (il caso migliore) il caso pesante scende solo a 21,82 µs, almeno 7,1 µs sopra il budget".
Confidenza 9/10.

### BASSO 2. Punto 2: i due "10,7 µs" non si sommano

RISULTATI.md r. 146-147: "L'altra ipotesi grande, k = 1,5 per 8 FPGA insieme (anche lei circa 10,7 µs)". È vero sul
caso pesante intero (10,715 µs), ma le due ipotesi si moltiplicano: dopo la matrice (lettore alla media) k = 1,5
vale (21,823 − 0,404) / 3 = **7,14 µs**. Tolte tutte e due il caso pesante di lr10 con f = 3,32 è
L_w + f W/B_w + 3 L_r + f R_min/B_r + 404 = **14,68 µs** (mio conto: 14,684), proprio al budget di 14,68, e non
32,55 − 10,7 − 10,7 = 11,1 µs come darebbe la somma. Il testo non scrive la somma, ma mette i due numeri uno dopo
l'altro, e la somma sbaglia di 3,6 µs nel verso che piace. Da notare anche il contrario: matrice al caso migliore
più k = 1 misurato portano il caso pesante al budget (margine k 96 a 250 MHz 1,036; k 80 a 250 MHz 0,874), quindi
"A2 è il passo che conta" è un giudizio ragionevole (è l'unico passo sicuro sui byte), non l'unica via possibile.
Correzione: "(10,7 µs sul caso pesante intero, 7,1 µs dopo la matrice: tolte tutte e due, nel caso migliore, il
caso pesante arriva a 14,68 µs, al budget)". Confidenza 9/10.

## Aperti (non contano come rilievi)

- **Mutante che passa:** un errore uguale nei due programmi solo nel fattore massimo a 375 MHz (t_max con 400 MHz
  al posto di 375) dà "PROVA OTTO: OK". La prova a mano controlla una sola cella (k 96, 250 MHz) delle quattro; le
  altre tre usano la stessa espressione, quindi un errore comune nella formula si vede. I numeri veri a 375 MHz e per
  k 80 li ho rifatti per bisezione: 6,18 e 2,04 (k 96), 5,388 e 1,724 (k 80), 2,850 e 0,713 (k 80, 250): uguali a
  RISULTATI.
- Il controllo nuovo di `otto.py` (r. 194-197) non ha una prova in `prova_otto.sh`; l'ho provato a mano (sopra).
- L'intestazione di r. 45 dice "latenze: mediana" e M8 è una media; la riga di M8 scrive "media", quindi chi legge
  non sbaglia.

## Come ho seguito la skill

- Strumento Skill: `gstack` (router; preambolo eseguito: `UPGRADE_AVAILABLE 1.111.7.0 1.113.1.0` e domanda sulla
  telemetria: non ho aggiornato e non ho cambiato la telemetria, che resta `off`, perché toccano la macchina e le
  impostazioni oltre il progetto, *deciso da Claude, da rivedere*), poi `review` "full review --all-specialists"
  seguendo `~/.claude/skills/gstack/review/SKILL.md` e le sezioni `full-workflow.md`, `review-army.md`,
  `edge-case-audit.md`, `plan-completion.md`, `shared-code-reuse.md`, `checklist.md`. `gstack-skill-start --skill
  review` eseguito.
- Step 0-1: base ce03c66d^ = f70611ed (data dal compito). `gstack-review-log --start review` e `--start
  edge-case-audit` eseguiti. Il lavoro (HEAD 6bdcb5cd) ha gli stessi file di fase3a del commit (`git diff ce03c66d
  HEAD -- lab/rtl-fpga/fase3a/` vuoto). `gstack-review-precision select --all-specialists` sul diff intero dalla
  base (che contiene anche il merge di altri lavori, 1.866 righe): "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting". Sulle sole righe in esame (28 righe in 4 file) sarebbe "piccolo diff", ma `--all-specialists` li
  forza. `gstack-contributor-mode`: off.
- Step 1.5 (deriva): il commit fa quello che dice il messaggio e chiude tutti i rilievi del giro 3 (10: MEDIO 1,
  BASSO 1, BASSO 2 e l'aperto del KeyError; 10b: BASSO 1-4). Nessuna deriva, nessun requisito mancante.
- Step 2-3: checklist letta; tipo di PR: mixed (Markdown, Python, awk, shell). SQL, concorrenza, LLM, enum,
  migrazioni, frontend, tempi: non applicabili (programmi di conto locali). Nessun commento di bot.
- Step 3.5: `gstack-gate-diff`: `GATE_SUMMARY: listed=2 eligible=2 inspected=2 ... tagged={RH-13:1} unmatched=50`;
  i due blocchi elencati sono fuori da fase3a; `prova_otto.sh` non è riconosciuto come prova (prior learning), quindi
  Gate Integrity letta a mano: nessuna prova allentata. `gstack-banned-terms`: nessuna lista.
- Step 4.5 (specialisti): **lo strumento Agent non c'è in questa sessione**: i 10 specialisti non sono partiti come
  sotto-agenti, ho applicato io le loro liste. Testing → i 7 mutanti (uno passa, aperto); maintainability e
  simplification → nessun rilievo (due righe nuove e un controllo); cross-cutting/edge-case → controllo dei dati
  mancanti provato, variabile `f` di awk controllata; security, performance, data-migration, api-contract, design,
  state-machines → non applicabili, nessun rilievo. `gstack-specialist-stats` letto (nessuno spento dalle soglie).
- Step 4.7 (prove): smoke = `otto.py`, `otto.awk` sulla corsa vera, `prova_otto.sh` dalla copia, mutanti, controllo
  senza `lr10_x86`: tutto fatto, tutto su ingressi attuali.
- Step 4.8 (edge-case audit inline e voce esterna): `CODEX_MODE: not_installed`; `gstack-outside-voice runners`:
  tutti UNAVAILABLE; `claude -p` nel container: "Authentication error · Claude Code isn't signed in inside this
  container". **La voce esterna della skill non è partita.** Questa revisione è essa stessa l'istanza di Claude esterna
  chiesta dal CLAUDE.md (ha ricevuto file e domanda); chi l'ha lanciata deve sapere che dentro non c'è un secondo
  parere.
- Confidence: BASSO 1 e 2 9/10 (righe citate e conto). Nessun CRITICO: `gstack-review-precision gate` non serve.
- Step 5 (Fix-First): non applicato, la revisione è di sola lettura (il compito vieta di cambiare altri file).
  Raccomandazione: correggere le due frasi del punto 2, *deciso da Claude, da rivedere*.
- Step 5.8: record scritto con `gstack-review-log`, `status: issues_found`, `completed: false` (specialisti non
  partiti come sotto-agenti, voce esterna assente).
- Pre-Landing Review: 2 issues (0 critical, 2 informational). INCOMPLETE per la skill (specialisti e voce esterna).
  Gate edits: none detected in fase3a (letti a mano: solo righe aggiunte in `prova_otto.sh`).
