# Fase 3a: revisione dei risultati corretti (commit a5566aae), giro 2

Revisore: un'istanza di Claude nuova, che ha ricevuto solo i file e la domanda. Skill gstack: `review`, "full review"
con `--all-specialists`. Oggetto: `lab/rtl-fpga/fase3a/RISULTATI.md`, `conto/otto.py`, `conto/otto.awk`,
`conto/prova_otto.sh`, `banco/barriera.c`, `risultati/barriera-sviluppo-21-12.txt` e le righe cambiate di
`docs/rtl-fpga/fase3a/PIANO-3a.md`.

Domanda: ogni frase e ogni numero di RISULTATI.md è vero rispetto alle righe grezze, al codice e alle fonti del repo?
Le etichette sono giuste? Le conclusioni dicono più dei dati? Il codice è giusto e i test provano quello che dicono?

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** ogni numero della tabella MISURATI contro `risultati/corsa-21-12.txt` (conti sotto); i t_x e i
  margini rifatti a mano e con `otto.py` e `otto.awk` (stesse righe); le sorgenti citate (piano v3 r. 57, piano v4
  r. 65, `fase2/numeri/dati.txt`, `RISULTATI-fase2.md` r. 32, `PIANO-3a.md` sez. 5); `prova_otto.sh` eseguita (OK);
  una prova con un mutante; `barriera.c` compilato e fatto girare 7 volte su questa macchina; i costi con `costo.py`.
- **NON verificato:** niente sulla F2 (non si può rifare la corsa da qui); l'ora in cui `raccogli.sh` è partito
  (15:35), lo stato "in spegnimento" e il disco da 120 GB: non sono in nessun file del repo; quanto costa una barriera
  ad attesa attiva con 8 thread sulla F2.

## Esito: PULITO

Zero CRITICO, zero ALTO provati. Rilievi: 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO.

## Confermati (con la prova)

Comandi eseguiti da `lab/rtl-fpga/fase3a/`.

- Righe 9, 14-17: `FNX|FINE|1min|pcim=si|righe=49|errori=0`; tre `FINE_MISURA|errori=0`. Campioni: M1, M2 `n=10000`;
  M5, M6 64 B, OCL `n=2000`; M6 4 KB `n=200`; M7 200 (64 B, 4 KB) e 20 (64 KB, 1 MiB) da `misura.c`
  (`long n = g < 2 ? 200 : 20`); M8 media (`(double)t / GIRI_BARRIERA`, 100.000). p99/p50: 291/288 = 1,01;
  404/343 = 1,18; 1900/1610 = 1,18; 3330/1920 = 1,73; 7060/3260 = 2,17.
- Tabella MISURATI: 288 × 4 = 1.152 ns, p99 291 × 4 = 1.164; 416 × 4 = 1.664; 343 × 4 = 1.372, p99 404 × 4 = 1.616;
  614 × 4 = 2.456; L_w (343 − 288 − 3) × 4 = 208 ns, b(1) = 3 in `taratura.txt`; M3 12,60 (16 e 32 in volo, che
  cresce), 2,46, 9,74, fisso/cresce al più 0,10 di differenza (9,64 / 9,74); M4 14,31; M5 1.610 ns; M6 1.920, 3.260
  (4.096 / 3.260 = 1,256 GB/s), OCL 970; massimo 601.663.707 ns = 0,60 s; p99 = `v[n*99/100]`, quindi sopra p99 ci
  sono al più 19 campioni ("al più 20" è giusto); M7 26.360 / 26.090, 32.880 / 36.060, 140.700 / 150.640,
  65.536 / 32.880 = 1,99 GB/s; M8 22.801 ns, thread fissati sulle cpu 0-7 (`CPU_SET(id % nproc)`); contatore 32.768
  / 512 = 64.
- Righe 25-34: M9 dà 1 socket, 1 nodo, EPYC 7R13, cpu 0-23. `minuti()` tronca, quindi la riga `1min` vuol dire fra 60 e
  119 s; `shutdown -h +15` dopo FINE (`tetto.sh`: `DOPO_FINE_MIN=15`) dà al più 15:28:30 circa. Costi
  (`python3 costo.py` e lo stesso conto a 18 e 25 min con 120 GB): 0,674 e 0,936 €; tipico 2,27 €. 15+2+10+5 = 32;
  60 − 32 = 28. Nota, non un errore: i 32 contano anche l'avvio (5), mentre "lavoro sulla macchina" no.
- t_x, rifatti a mano: scrittura 208 + 35.840 / 14,31 = 2.712,5 ns; basso 2.712,5 + 1.152 + 1.152 + 8.716,25 / 12,60
  = 5.708 ns; alto (2.712,5 + 2.304 + 3.996,4) × 1,5 + 404 = 13.923 ns. p99: L_r 1.164, L_w (404 − 291 − 3) × 4 = 440,
  (440 + 2.504,5 + 2.328 + 1.164 + 2.844,4) × 1,5 + 404 = 14.325 ns → 14,33; 14,68 − 14,33 = 0,35. BAR4: 1.610 +
  2.504,5 + 8.716 / 1,2564 + 22.801 = 33.852 ns; alto 55.845. XDMA basso 57.649. Barriera attiva BAR4 12,05-34,04;
  XDMA 35,85-49,86.
- `python3 conto/otto.py risultati/corsa-21-12.txt` e `awk -v dati=../fase2/numeri/dati.txt -f conto/otto.awk
  risultati/taratura.txt risultati/corsa-21-12.txt` danno le stesse 16 righe (t_x e 10 righe di margini).
- Margini: 35,958 − 6.084 / 250 = 11,62 µs; 13,92 − 11,62 = 2,30; un'attesa in più 1.152 × 1,5 = 1.728 ns → 1,73.
  Fase 2 a 10 µs: 250 × (35,958 − 10) / 6.084 = 1,067 e / 5.135 = 1,264 (`RISULTATI-fase2.md` r. 32: 1,07 e 1,26).
  13,92 − 10 = 3,92.
- Fonti: piano v3 r. 57 "allo scambio restano 14,68 µs (STIMATO)"; piano v4 r. 65 "Fase 3a, misura | quota F2 a 192
  vCPU"; `dati.txt`: `obiettivo_hz 27810 RIPORTATO`, VCPL 6084 e 5135 `MISURATO`; `PIANO-3a.md` sez. 5: formula, i
  35.840 B (7 × 5.120) e la media 8.716 B come nel conto. Avviso R6: `misura.c` r. 401 stampa un AVVISO se 0x14 non
  vale 31; nelle righe grezze non c'è.
- Barriera: il file salvato ha attiva 830 / 569 / 633 ns e pthread 27.017 / 30.666 / 29.031 ns con 4 thread
  (0,57-0,83 e 27,0-30,7 µs, come scritto). `lscpu` qui: Intel Xeon 2,30 GHz, 4 core, 1 thread per core.
- Codice: `barriera.c`: la barriera attiva è giusta (l'ultimo arrivato azzera il contatore prima di cambiare il giro,
  con store seq_cst; gli altri escono solo dopo il cambio). `tipo` si cambia solo prima di `pthread_create` e dopo
  `pthread_join`. Con 1 thread esce con 2 (prova 004). `otto.awk` legge VCPL e obiettivo da capo (`d[4]` = VCPL,
  giusto per il formato di `dati.txt`); senza obiettivo esce con 2 e "MANCA" (prova 003). L'altro lettore di
  `otto.py` (`aws/test_macchina.sh` r. 100) cerca solo le righe `^PCIM diretto` e `^con l'host (BAR4`: le righe
  nuove non lo rompono.
- `PIANO-3a.md`: le due righe cambiate sono coerenti con il piano v4 r. 65 e con il conto.
- `prova_otto.sh` (copia con le cartelle di lavoro in `/tmp/ris-review2/`): `PROVA OTTO: OK`, uscita 0.

## Rilievi (con la prova)

### MEDIO 1. La barriera attiva da 1 µs con 8 thread non è sostenuta dai dati del repo

RISULTATI.md r. 96-98: "`banco/barriera.c` dà 0,57-0,83 µs con 4 thread [...]; 1 µs con 8 thread sulla F2 è quindi
STIMATO". Il "quindi" non regge: già con 4 thread il repo ha valori sopra 1 µs.
- `conto/otto.py` r. 27, commento: "sulla macchina di sviluppo 0,66-1,13 µs con 4 thread contro 25-32 µs". Non
  coincide con il file salvato (0,57-0,83 e 27,0-30,7).
- `docs/rtl-fpga/fase3a/gstack/08-review-risultati.md` r. 33: barriera attiva "682-1.127 ns" con 4 thread.
- Questa revisione, `gcc -O2 -pthread banco/barriera.c`, 4 thread, 100.000 barriere, 6 corse: attiva 1.053, 1.282,
  676 ns (prima serie) e 571, 584, 642 ns (seconda, prova 006). 2 corse su 6 sopra 1 µs.
- Con 8 thread il costo cresce (più arrivi in fila sullo stesso contatore). Quindi 1 µs non è un caso alto.
- Effetto (conto): con 2 µs il caso leggero BAR4 va a 13,05 µs, il margine k 96 a 250 MHz va da 1,16 a 1,12, il k 80
  da 0,98 a 0,94. La conclusione (leggero sì con k 96, pesante no, XDMA no) regge. Per questo MEDIO e non ALTO.
- Correzione: scrivere tutte le corse note (0,57-1,28 µs con 4 thread, file salvato, 08 e questa revisione), dire che
  1 µs con 8 thread è un caso centrale e non un caso alto, e aggiungere il caso a 2 µs (margine k 96 a 250 MHz 1,12).
  Il commento di `otto.py` r. 26-28 va allineato al file salvato.

### BASSO 1. "non sta nel ciclo da 35,96 µs" è troppo largo

RISULTATI.md r. 95: "Il modo con l'host, con la barriera misurata (`pthread_barrier`, 22,8 µs), non sta nel ciclo da
35,96 µs." Il caso leggero via BAR4 è 33,85 µs (r. 66), cioè minore di 35,96: lo scambio ci sta, ma lascia troppo poco
tempo al calcolo (margine 0,09-0,10 a 250 MHz e 0,13-0,15 a 375 MHz, uscita di `otto.py`). La conclusione giusta è
"non arriva all'obiettivo". Correzione: "non arriva all'obiettivo (margine al più 0,15)".

### BASSO 2. "nel caso leggero arriva all'obiettivo": non in tutti i casi

RISULTATI.md r. 98-99: "il modo via BAR4 andrebbe da 12,05 a 34,04 µs: nel caso leggero arriva all'obiettivo (k 96 a
250 MHz margine fino a 1,16)". L'uscita di `otto.py` dà per k 80 a 250 MHz "con l'host BAR4, barriera attiva 1 µs:
250 MHz 0.08-0.98": sotto 1 anche nel caso leggero. Arriva all'obiettivo in 3 casi su 4 (k 96 a 250 e 375 MHz, k 80 a
375 MHz). Correzione: dirlo, e scrivere che con k 80 a 250 MHz non arriva (0,98).

### BASSO 3. La prova "p99 a mano" non distingue p99 da p50

`conto/prova_otto.sh` r. 49-51 controlla 17,78 µs su un caso dove p99 = p50 (r. 15-16, 23-24). Prova (mutante, cattura
005): in una copia in `/tmp/ris-review2/m/` ho fatto leggere a `otto.awk` e `otto.py` il p50 al posto del p99 (`q1 =
v["p50"]`, `p50(m, 'M1', 'beat=1', 'p50')`); `prova_otto.sh` dà ancora `PROVA OTTO: OK` (uscita 0), mentre `otto.py`
stampa "caso pesante 13.92 µs" invece di 14,33. Il numero 14,33 di RISULTATI.md è giusto (rifatto a mano sopra); manca
solo una prova che se ne accorga. Correzione: nel caso a mano mettere p99 diversi da p50 (per esempio M1 p99 260, M2
p99 520) e controllare il valore fatto a mano.

### BASSO 4. "rifatti una terza volta dai due revisori" non vale per i numeri nuovi

RISULTATI.md r. 59-60: "I numeri sono stati rifatti una terza volta, da capo, dai due revisori dei risultati
(`gstack/08*`)". `grep -c "14,33\|14.33"` dà 0 in `08-review-risultati.md` e in `08b-revisore-esterno-risultati.md`;
08 r. 152 scrive "circa 14,27 µs" (non 14,33); "35,85" c'è solo in 08, non in 08b. I numeri nuovi di questo commit sono
rifatti in due modi (`otto.py` e `otto.awk`) e ora in questa revisione, non dai due revisori del giro 1. Correzione:
"i numeri del giro 1 sono stati rifatti dai due revisori (`gstack/08*`); il caso con i p99 e i modi con la barriera
attiva dalla revisione 09".

## Aperti (senza prova, non contano nel voto)

- R. 29-31: "lanciato da Mirco verso le 15:35, l'ha trovata in spegnimento" e "il disco vero da 120 GB" non sono in
  nessun file del repo e non hanno etichetta (DICHIARATO?). Effetto sul costo minimo: con 300 GB sarebbe 0,68-0,95 €.
- Il p99 come "caso con le code": con 8 FPGA la più lenta supera il p99 in circa 1 − 0,99^8 = 7,7 % dei cicli; per un
  tempo medio il p99 è prudente. È scritto STIMATO; non è un errore provato.
- Costo vero della barriera attiva con 8 thread sulla F2: si misura solo alla prossima corsa (lo dice anche r. 101).

## Come ho seguito la skill gstack `review`

- Preambolo: `gstack-skill-start --skill review` eseguito (SESSION_ID 406-1797868728-58b9b95a). Il blocco di
  aggiornamento di gstack e la domanda sulla telemetria **non** li ho eseguiti: sono un sottoagente senza
  AskUserQuestion, e aggiornare gstack o mandare dati fuori cambia la macchina o esce dal progetto (casi 2 e 4 della
  sezione Autorizzazione). Deciso da Claude, da rivedere.
- Base: il commit da rivedere è uno solo, quindi `DIFF_BASE=a5566aae^` (deciso da Claude, da rivedere). Diff: 576
  righe, 9 file. `gstack-contributor-mode detect`: off (nessuna PR).
- Step 1: `gstack-review-log --start review` (token cd3f7e28-...) e `--start edge-case-audit` (73d55417-...);
  `gstack-review-precision select --all-specialists`: REVIEW_MODE multi-agent, 10 specialisti scelti (security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting), edge-case in sottoagente.
- Step 1.5 (piano): nessun piano legato a una PR; come piano ho usato `PIANO-3a.md` sez. 5 e il messaggio del commit
  ("risultati corretti dopo la revisione 08/08b"). Nessuna parte fuori scopo; le correzioni del giro 1 risultano fatte.
- Step 2: letti `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`. PR type: mixed.
  Pass 1: SQL, LLM, enum, migrazioni non applicabili; concorrenza (`barriera.c`) controllata, giusta; shell
  (`prova_otto.sh`): percorsi senza virgolette ma senza spazi nel repo, nessun caso raggiungibile. Gate Integrity:
  `gstack-gate-diff` dà `listed=0` (impara la lezione salvata `gate-diff-misses-italian-test-names`); ho letto a mano
  le parti cambiate di `prova_otto.sh`: il conteggio passa da 3 a 6 righe perché le righe nuove esistono, e si
  aggiungono controlli; nessun controllo allentato. Step 2.5: nessuna PR, niente commenti di bot.
- Step 3: diff letto per intero (`git show a5566aae`), più `misura.c`, `sulla_macchina.sh`, `costo.py`, `tetto.sh`,
  `test_macchina.sh` (chi usa `otto.py`). Lezione salvata `m8-pthread-barrier-non-e-la-barriera` applicata.
- Step 3.6 ricerca web: non serviva (nessuna fonte esterna nuova nel commit).
- Step 4 e 4.7 (QA esplorativa, superficie funzionale, letti `qa/sections/exploratory.md`, `scope.md`,
  `system-functional.md`): 6 catture con `gstack-qa-evidence` in `/tmp/ris-review2/qa/` (001 `otto.py`, 002
  `otto.awk`, 003 dati senza obiettivo → uscita 2, 004 barriera con 1 thread → uscita 2, 005 mutante p99 → la prova
  passa lo stesso, 006 barriera 4 thread); `materialize` fatto, verdetto "fail" per la 005 (BASSO 3).
- Step 4.5 (Review Army): **i 10 specialisti non sono partiti come sottoagenti**: qui non c'è lo strumento Agent, e
  `claude -p` risponde "Claude Code isn't signed in inside this container". Ho applicato io le liste degli specialisti
  sul diff: security (nessun segreto nel diff: grep di chiavi e token, 0 risultati veri), testing (BASSO 3),
  maintainability (commento di `otto.py` non allineato, dentro MEDIO 1), simplification (nessun taglio utile: i due
  modi sono doppi per regola del progetto), api-contract (`otto.awk` con `-v dati=` è un'aggiunta; il lettore in
  `test_macchina.sh` non si rompe), cross-cutting (MEDIO 1, BASSO 4); data-migration, design, performance,
  state-machines: niente nel diff. La copertura multi-agente quindi manca: lo segno come incompleto.
- Step 4.8 (edge-case): fatto in linea (sottoagente non disponibile, come sopra). Revisore esterno della skill (Codex):
  `gstack-codex-probe preflight` → `CODEX_MODE: not_installed`; un'altra istanza di Claude non si può lanciare da qui
  (non autenticata). Questa revisione è già l'istanza esterna richiesta dal CLAUDE.md; lo scrivo perché chi l'ha
  lanciata lo sappia.
- Step 5 (Fix-First): rapporto solo, nessuna modifica ai file del repo (lo chiede il compito). Step 5.0: nessun salto
  precedente da riusare. Condivisione di codice: nessuna proposta.
- Riepilogo nel formato della skill: `Pre-Landing Review: 5 issues (0 critical, 5 informational)`, INCOMPLETE per la
  parte multi-agente. `Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,
  RH-16; unlisted idioms: c)`, più la lettura a mano di `prova_otto.sh` descritta sopra.
- Step 5.8: risultato salvato con `gstack-review-log` (review e edge-case-audit).
