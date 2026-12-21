# Fase 3a: revisione dei risultati (commit f70611ed, base a5566aae), giro 3

Oggetto: `lab/rtl-fpga/fase3a/RISULTATI.md` (con la sezione nuova "lr10"), `conto/otto.py`, `conto/otto.awk`,
`conto/prova_otto.sh` e le righe cambiate di `docs/rtl-fpga/fase3a/PIANO-3a.md`. Domanda: ogni frase e ogni numero è
vero rispetto alle righe grezze, al codice e alle fonti? Le etichette sono giuste? Le conclusioni dicono più dei
dati? La stima di lr10 è fatta come dice il piano e il suo limite è dichiarato? Il codice è giusto e i test provano
quello che dicono?

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti qui, temporanei in `/tmp/ris-review3/`):** `otto.py` e `otto.awk` sulla corsa vera
  (uscite uguali riga per riga, codice 0); `prova_otto.sh` (copia con i percorsi temporanei in `/tmp/ris-review3`:
  "PROVA OTTO: OK"); tutti i numeri della sezione lr10 rifatti da capo con un mio programma
  (`/tmp/ris-review3/rifai.py`: formula scritta dal piano sez. 5, fattore massimo trovato per bisezione e non con la
  formula lineare del codice); 4 mutanti del codice su copie (sotto); le fonti di ogni numero nuovo
  (`dati.txt`, `FRA-FPGA.md`, `REGISTRI.md`, `PIANO-v3.md`, `barriera-sviluppo-21-12.txt`, revisioni 08/08b/09/09b).
- **NON verificato:** quanti byte scambia davvero lr10 (non ha FNX-IR: lo dice anche RISULTATI); la barriera attiva
  con 8 thread sulla F2 (non misurata da nessuno); la fattura. Il revisore esterno della skill non c'è (sotto).

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 1, BASSO 2.**

## Confermati (con la prova)

- **Righe grezze → tabella e corsa.** M1 p50 288, p99 291; M2 343 / 404; M3 32 in volo indirizzo che cresce 12,60;
  M4 14,31 (tutti e due); M5 1.610; M6 4K 3.260; M7 h2c 64 B 26.360, 64 KB 32.880; M8 22.801 (`corsa-21-12.txt`).
  Accesa 15:10:32, `INIZIO` 15:11:27 (55 s), `FINE|1min` (da 1 a 2 min): avvio + lavoro = da 1 min 55 s a 2 min 55 s,
  cioè "2-3 min" come scritto (la frase corretta dopo 09b BASSO 2). Fine del lavoro fra 15:12:27 e 15:13:27,
  `raccogli.sh` verso le 15:35: circa 22 min. `costo.py`: tipico 60 min = 2,27 €; i 32 min sono avvio 5 + strumenti
  15 + immagine 2 + misure 10 (`costo.py` r. 11-12). L'etichetta DICHIARATO per ora, stato e disco è giusta: nel repo
  c'è solo il controllo finale (testata di `corsa-21-12.txt`).
- **Barriera attiva 1 e 2 µs.** Uscita di `otto.py` e di `otto.awk`: BAR4 12,05-34,04 (1 µs) e 13,05-35,04 (2 µs);
  XDMA 35,85-49,86 e 36,85-50,86. Margini BAR4 leggeri: k 96 a 250 MHz 1,16 / 1,12; k 80 a 250 MHz 0,98 / 0,94;
  k 80 a 375 MHz 1,47 / 1,41; k 96 a 375 MHz 1,75 / 1,67: "3 casi su 4" è giusto. XDMA al più 0,01. Con M8
  misurata BAR4 al più 0,10 (250) e 0,15 (375). Forbici: attiva 0,569-1,282 µs con 4 thread (file salvato 569-830 ns;
  09 r. 78: 1.053, 1.282, 676, 571, 584, 642; 08b 663-899; 09b 897-1.035), pthread 25,3-32,2 µs (08b 25.299; 09b
  32.234): "da 0,57 a 1,28" e "25-32" sono giusti, etichetta MISURATO lì e STIMATO per 1 e 2 µs sulla F2 giusta.
- **"Rifatti da capo ... 09* per p99 e barriera attiva"**: 09 r. 45-47 rifà a mano 14,33 (p99), BAR4 e la barriera
  attiva 12,05-34,04. Vero. La frase non dice che lr10 è stato rifatto dai revisori (non lo era): corretto.
- **lr10, il fattore R5.** f = 5.120.000 / 1.541.605 = 3,3212 (`dati.txt`: `lr10_x86` RIPORTATO Parendi, x86 del
  64 core MISURATO). È la proporzione "come fa già la fase 2" chiesta da R5 (`PIANO-3a.md` r. 252): `soglia.py`
  r. 125 stima le operazioni di lr10 come x86 / (x86 per operazione del 64 core), quindi il rapporto delle operazioni
  è lo stesso 3,3212. Il conto è fatto come dice il piano.
- **lr10, la crescita della fase 2.** 3.291 parole del Rocket grande a F = 8 (`FRA-FPGA.md` r. 253), 32.565
  operazioni (r. 11), 1.470.854 operazioni del 64 core (r. 242), 34.865 parole (`REGISTRI.md` r. 281): tutte nei
  file citati, MISURATO giusto. Esponente ln(10,594) / ln(45,166) = 0,6194; f = 3,3212^0,6194 = 2,1034. "Un punto
  solo, quindi STIMATO": dichiarato.
- **Numeri della sezione lr10, rifatti da capo** (`rifai.py`): t_x 13,128-32,548 µs (f 3,32) e 9,235-22,776 µs
  (f 2,10); margini f 3,32: k 96 0,166-1,112 / 0,249-1,667, k 80 0,140-0,938 / 0,210-1,407; fattori massimi per
  bisezione: k 96 250 MHz 4,038 e 1,186, 375 MHz 6,180 e 2,040; k 80 250 MHz 2,850 e 0,713, 375 MHz 5,388 e 1,724.
  Tutti uguali a RISULTATI. 32,55 − 14,68 = 17,87 → "17,9". Contatori 15.694 / 34.865 = 45 %, 2.048 di 2.539-2.545
  per coppia = 80-81 % (`REGISTRI.md` r. 281-283). A2 "+1-2 g" (`REGISTRI.md` r. 177), "aspetta la misura di t_x
  della fase 3a" (r. 179): "già scritto e in attesa proprio di questa misura" è vero. R4 "circa 2 g" (`PIANO-3a.md`
  r. 249).
- **Il limite di lr10 è dichiarato**: in "NON verificato" (con "pesa sulle conclusioni"), nei titoli ("con i byte
  del 64 core", "se lr10 scambiasse quanto il 64 core"), nella sezione lr10 (STIMATO) e in "Cosa resta da misurare".
  L'ALTO 1 di 09b è chiuso.
- **Punto 3 (375 MHz)**: con f 2,10 il caso pesante a k 96 / 375 MHz dà 0,963 (`rifai.py`): "circa quanto" è onesto,
  il testo non dice che si arriva a 1.
- **Punto 4**: il modo con l'host scala R / 1,26 GB/s contro R / 12,60 del PCIM: con byte più grandi è più lento.
  Vero, ed è scritto "non contato".
- **Codice.** `otto.py` r. 194-218 e `otto.awk` r. 68-82: stessa formula del PCIM diretto della sez. 5 del piano,
  scritta come a + f × b (leggero a = L_w + 2 L_r, b = W/B_w + R_min/B_r; pesante a = 1,5 (L_w + 3 L_r) + 404,
  b = 1,5 (W/B_w + R_max/B_r)), con L_w già messo a 0 se sotto zero nei due modi. Con f = 1 ridà 5,71-13,92.
  Il fattore massimo (t_max = ciclo − VCPL / clock) è giusto (uguale alla bisezione). La barriera 1 e 2 µs: `1000 *
  (giro - 1)` in awk, tupla in python, stesso ordine delle righe.
- **Le prove provano quello che dicono** (mutanti su copie in `/tmp/ris-review3/m/`): awk che legge p50 al posto
  di p99 → "ERRATO: p99 a mano (awk)", FALLITA; barriera alta 3 µs in awk → "ERRATO: barriera attiva a mano (awk)",
  FALLITA; `M8_ATTIVA_NS = (1000, 2500)` in python → "ERRATO: barriera attiva a mano (python)", FALLITA. I conti a
  mano dei commenti tornano: 8.679,06 e 15.864 ns; 18.200 ns (p99); lr10 19.179,6 e 44.186 ns. Il BASSO 3 di 09
  (p99 = p50 nel caso a mano) è chiuso. I conteggi 14 righe di margini e 8 righe senza `dati` sono quelli veri
  (uscite sopra). Nessuna prova è stata allentata (il caso p99 è più stretto di prima).
- **PIANO-3a.md** r. 401-403: "1 e 2 µs, STIMATO", "p99", "t_x di lr10 con i byte stimati (R5, righe `lr10`)":
  vero rispetto al codice.

## Rilievi (con la prova)

### MEDIO 1. "La matrice 8 × 8 vera toglie le due ipotesi più pesanti del caso pesante": ne toglie una

RISULTATI.md, sezione lr10, punto 2: "toglie le due ipotesi più pesanti del caso pesante (lettore più carico al
massimo possibile, 35.840 B) e misura A2". Fra parentesi c'è una sola ipotesi, ed è l'unica che dipende dalla matrice.

Prova (conto, `/tmp/ris-review3/rifai.py`, lr10 con f = 3,32, caso pesante 32,548 µs), quanto vale ciascuna delle
quattro ipotesi del caso pesante (elencate in RISULTATI stesso, sezione "Confronto"):
- lettore al massimo (35.840 B invece di 8.716 B): 1,5 × 3,32 × (35.840 − 8.716,25) / 12,60 = **10,72 µs**;
- k = 1,5 invece di 1,0: 0,5 × (L_w + f W/B_w + 3 L_r + f R_max/B_r) = **10,71 µs**;
- attesa delle bandierine al massimo: 1,5 × 1.152 = 1,73 µs; altro socket: 0,40 µs.

Le due più pesanti sono il lettore (10,72) e k (10,71). k non si toglie con la matrice: serve la f2.48xlarge con la
quota F (RISULTATI, "Cosa resta da misurare", e `PIANO-3a.md` sez. 5: "si misura sulla f2.48xlarge"); anche
l'attesa (α) "non misurabile da qui" (sez. 5). Effetto: tolta solo l'ipotesi del lettore il caso pesante di lr10
resta a 32,55 − 10,72 = **21,83 µs**, 7,1 µs sopra il budget di 14,68; tolte "le due più pesanti" sarebbe 11,11 µs,
sotto il budget. La frase fa sembrare che un passo gratis (2 giorni, 0 €) porti il caso pesante di lr10 sotto il
budget, mentre metà di quel guadagno chiede la macchina a pagamento. La conclusione della sezione ("nel pesante no")
resta giusta: per questo MEDIO e non ALTO.

Correzione: "toglie l'ipotesi più pesante insieme a k (il lettore più carico al massimo possibile, 35.840 B: 10,7 µs
dei 32,55 con f 3,32; il caso pesante scende a circa 21,8 µs); k (altri 10,7 µs) si misura solo sulla f2.48xlarge".

### BASSO 1. La prova non controlla da sola la stima con la crescita (2,10) né i fattori massimi

`prova_otto.sh` controlla a mano solo la riga R5 (19,18 e 44,19 µs). Le righe "crescita della fase 2" e "fattore
massimo" sono controllate solo come "python uguale ad awk", ma i due programmi scrivono a mano le stesse costanti
(`otto.py` r. 204 e `otto.awk` r. 72: `34865 / 3291`, `1470854 / 32565`) invece di leggerle da un file.

Prova (mutante, copia in `/tmp/ris-review3/m/`): in tutti e due i programmi `34865 / 3291` → `34865 / 1000` e il
fattore massimo leggero `(tmax - a_lo) / b_lo` → `(tmax - a_hi) / b_lo` (awk: `(tm - ah) / bl`). Risultato:
"PROVA OTTO: OK", codice 0, con l'uscita che stampa "x 3.06 (crescita della fase 2, esponente 0.93)" e fattore
massimo leggero k 96 250 MHz 2,98 invece di 4,04. Quindi la frase "stessi numeri nei due modi (`prova_otto.sh`, con
un caso fatto a mano)" è vera alla lettera, ma la prova non prenderebbe un errore comune alle due copie in quelle
righe. I numeri di RISULTATI sono giusti (rifatti da capo sopra, con la bisezione): per questo BASSO. Correzione:
nel caso a mano controllare anche una riga "crescita" e una riga "fattore massimo" fatte a mano (per esempio, sul
caso tondo di `mano.txt`: t_max = 35.958,3 − 5.135 / 250 × 1.000 = 15.418,3 ns, fattore massimo leggero k 96 a
250 MHz = (15.418,3 − 3.000) / 4.871,6 = 2,55), o leggere le quattro costanti da `dati.txt`.

### BASSO 2. In cima: "nel caso leggero si arriva all'obiettivo" non vale in tutti i casi con f = 3,32

RISULTATI.md, "NON verificato", ultimo punto: "cambia il quadro: nel caso leggero si arriva all'obiettivo, nel
pesante no". Con f = 3,32 il caso leggero a k 80 / 250 MHz dà **0,94** (riga `lr10 64core-F8-k80 (VCPL 6084),
PCIM diretto: 250 MHz 0.14-0.94` di `otto.py`); la sezione lr10 lo scrive giusto ("3 casi su 4"). Con f = 2,10 il
leggero arriva in 4 casi su 4 (k 80 / 250 MHz 1,098, `rifai.py`). È lo stesso tipo di rilievo del BASSO 2 di 09.
Correzione: "nel caso leggero si arriva all'obiettivo in 3 casi su 4 con f 3,32 (tutti con f 2,10), nel pesante no".

## Aperti (non provati, non contano come rilievi)

- La crescita "alla 0,62" mescola un chip che sta in una FPGA sola (Rocket grande, diviso a F = 8 solo per prova,
  `FRA-FPGA.md` r. 12-15) con il 64 core: è scritto "un punto solo, STIMATO"; quanto sbagli non si sa senza un
  secondo punto.
- Se `dati.txt` perdesse la riga `lr10_x86` o quella del 64 core k 96, `otto.py` si fermerebbe con KeyError /
  StopIteration invece del "MANCA" con codice 2 di `otto.awk`. Con il `dati.txt` di oggi non succede.
- Le costanti della fase 2 scritte a mano nei due programmi (vedi BASSO 1) sono una scelta di manutenzione, non un
  errore.

## Come ho seguito la skill

- Strumento Skill: `gstack` (router; preambolo eseguito: `UPGRADE_AVAILABLE 1.111.7.0 1.113.1.0`; l'aggiornamento
  non è fatto: cambia la macchina oltre il progetto, *deciso da Claude, da rivedere*), poi `review` con "full review
  --all-specialists". La chiamata Skill `review` è tornata subito come esecuzione separata con risultato `[]`
  ("No important findings"), senza mostrare i passi: non la conto come revisione. Ho quindi seguito a mano
  `~/.claude/skills/gstack/review/SKILL.md` e le sue sezioni (`full-workflow.md`, `review-army.md`,
  `edge-case-audit.md`, `plan-completion.md`, `shared-code-reuse.md`, `checklist.md`, specialisti).
- Step 0-1: base f70611ed^ = a5566aae (data dal compito); `gstack-review-log --start review` e `--start
  edge-case-audit` eseguiti; `gstack-review-precision select --all-specialists`: `DIFF_LINES: 469`, `REVIEW_MODE:
  multi-agent`, "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting."
- Step 1.5 (scope): il commit fa quello che dice il messaggio (lr10 con R5, barriera 1 e 2 µs, prove più strette)
  e le correzioni chieste da 09 (MEDIO 1, BASSO 1-4) e 09b (ALTO 1, BASSO 1-2): tutte fatte (sopra). Nessuna deriva.
- Step 3.5: `gstack-gate-diff`: `GATE_SUMMARY: listed=0 eligible=0 ... unmatched=8`: lo strumento non ha
  riconosciuto `prova_otto.sh` come prova, quindi la Gate Integrity l'ho letta a mano: nessuna asserzione allentata
  (il caso p99 è più stretto; i conteggi 10→14 e 6→8 seguono le righe nuove). `gstack-banned-terms`: nessuna lista.
- Step 4 (passaggio critico, checklist passi 1 e 2): SQL, LLM, enum, migrazioni, frontend, CI: non applicabili;
  concorrenza: nessun codice nuovo concorrente; coerenza fra python e awk e fra codice e testo: controllata (sopra).
- Step 4.5 (specialisti): **lo strumento Agent non c'è in questa sessione**, quindi i 10 specialisti non sono partiti
  come sotto-agenti: ho applicato io le loro liste. Testing → BASSO 1 (mutanti); maintainability → costanti a mano
  (aperto); cross-cutting/edge-case → KeyError (aperto) e la riga sulle "due ipotesi" (MEDIO 1); security,
  performance, data-migration, api-contract, design, state-machines, simplification: nessun rilievo (programmi di
  conto locali, niente ingressi esterni, nessuno stato).
- Step 4.7 (prove): smoke = `otto.py`, `otto.awk`, `prova_otto.sh` sulla corsa vera e i mutanti, tutti fatti.
- Step 4.8 (edge-case audit inline e voce esterna): `CODEX_MODE: not_installed`; `gstack-outside-voice runners`: tutti
  UNAVAILABLE; `claude -p` nel container: "Authentication error · Claude Code isn't signed in inside this container".
  **La voce esterna della skill non è partita.** Questa revisione è essa stessa l'istanza di Claude esterna chiesta dal
  CLAUDE.md (riceve file e domanda); chi l'ha lanciata deve sapere che dentro non c'è un secondo parere.
- Confidence: MEDIO 1 9/10 (conto e righe citate), BASSO 1 10/10 (mutante eseguito), BASSO 2 10/10 (riga di uscita).
  Nessun CRITICO: il controllo `gstack-review-precision gate` non serve.
- Step 5 (Fix-First): non applicato, la revisione è di sola lettura (il compito vieta di cambiare altri file).
  Raccomandazione: correggere MEDIO 1 e BASSO 2 nel testo e BASSO 1 nella prova, *deciso da Claude, da rivedere*.
- Pre-Landing Review: 3 issues (0 critical, 3 informational). Gate edits: none (letti a mano: nessuna prova allentata).
