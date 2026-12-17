# gstack review (full review, --all-specialists) dei conti di studi/prezzi

- **Skill:** gstack `review` (SKILL.md versione 1.0.0, contratto v1), gstack 1.112.1.0 commit d1f628eba, non modificata.
- **Ora di avvio:** 17/12/2026 15:56:45 UTC (`gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_ID 501-1797523005-3462dc14`, `TEL_START 1797523005`). Fine: 16:03 UTC circa.
- **Cosa ho rivisto:** commit 8567e24 (ramo `claude/agenti`) contro la base HEAD~1 = 26a24ad. 21 file, 1.056 righe (`DIFF_LINES: 1056`, PR type: application).
- **Modo:** "full review" con `--all-specialists`. `gstack-review-precision select --all-specialists` dice: `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting.`
- **Lanciato da un'altra sessione:** nessuna domanda; ai punti di approvazione ho scelto la raccomandazione, segnata "deciso da Claude, da rivedere".

## Pre-Landing Review: 4 issues (2 critical, 2 informational) — INCOMPLETO

INCOMPLETO solo per due motivi di copertura, non per i conti: (1) in questa sessione non c'è lo strumento Agent, quindi i 10 specialisti li ho applicati io uno per uno, non come revisori separati; (2) il revisore esterno (Codex) non l'ho lanciato: lo lancia la sessione principale.

| # | Voto skill | Voto semplice | Dove | Cosa |
|---|---|---|---|---|
| 1 | CRITICAL (9/10) | ALTO | `PREZZI.md:224` (anche 47 e 258-259) | La soglia S = 8,6 vale solo a prezzo 0: è presentata come soglia per vendere al prezzo medio. Al prezzo medio di notte servono S 13,60 (contro Verilator multithread) o 21,13 (in regressione) |
| 2 | CRITICAL (9/10) | MEDIO | `calcoli/per_test.awk:45` (anche `:20,35,51`, `valore.py:63,76`, `PREZZI.md:263-264`) | S, w e le 2.000 ore sono scritti nel codice, non in `ingressi.csv`. La procedura di PREZZI.md ("si cambia una riga di ingressi.csv") non cambia S, e cambiando le ore il secondo modo diverge senza dire niente |
| 3 | INFORMATIONAL (8/10) | MEDIO | `PREZZI.md:21-22, 154, 213` | "Rifatto in un secondo modo, risultati uguali": 11 numeri del documento il secondo modo non li calcola; il costo dell'ingegnere è la stessa formula copiata |
| 4 | INFORMATIONAL (8/10) | BASSO | `PREZZI.md:116` | "24-44 volte più veloce del nostro traguardo (800 kHz contro 18-33 kHz)": 18-33 kHz è la stima di fase 2, non il traguardo (27,8 kHz, cioè 28,8 volte) |
| A | [ADVISORY] | — | `calcoli/prezzi_f2.py:37-40` | Il ramo "Reserved" di `prezzo()` nessuno lo chiama (codice morto, circa 4 righe). È un consiglio, non un errore |

Gate edits: none detected (2 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)

Il precision gate (`gstack-review-precision gate --read-only`) ha tenuto i due CRITICAL come bloccanti, entrambi a 9/10.

**Cosa va bene (controllato, nessun errore):**
- Lettura del listino AWS: le colonne cambiano fra regioni (94, 92, 93 e 87 colonne; per esempio `Pre Installed S/W` è la colonna 85 in us-east-1 e la 78 in eu-west-2). Tutti e due i programmi trovano le colonne per nome, file per file. Ho confrontato il file eu-west-2 con l'originale AWS di oggi: 34 righe f2.48xlarge identiche, stessa intestazione, versione 20261217002633.
- Filtri: per ogni regione ci sono 3 righe on-demand Linux Shared (Used, UnusedCapacityReservation, AllocatedCapacityReservation a 0 $). Il filtro `CapacityStatus=Used` prende quella giusta. Il prezzo di Unused è uguale, quindi anche un filtro sbagliato non avrebbe cambiato il numero.
- Savings Plan: i 24 valori di `dati/aws-savings-plan-f2-48xlarge-us-east-1.csv` coincidono tutti con il listino AWS ufficiale di oggi (versione 20261217002643; li ho letti scaricando il file in flusso, senza salvarlo).
- Formule di `valore.py` controllate a mano con i commenti in testa: V, V − F2, prezzi = floor(quota × netto), S minimo = (F2 + p + w·ING)/(CPU + w·ING), incasso = p × 0,97 × ore × macchine. Tutto torna.
- I numeri di PREZZI.md coincidono con le uscite dei programmi (tabella 3.3, sez. 4.1, 4.2, 5, Tokyo, DRAGEN, Payscale), salvo i rilievi 1 e 4.
- Le 4 uscite rifatte oggi sono identiche ai file salvati (`diff` vuoto per tutte e quattro).
- Ingressi aperti alla fonte, tutti giusti: Olix "Bristol: Starting from £123K" (DICHIARATO, giusto); gov.uk 2026-27: soglia 5.000 £ e 15%; Payscale 48.508 £, 39 profili, aggiornato il 28/01/2024; DRAGEN 30 $/h su f2.6xlarge e 45 $/h su f2.12xlarge; Fractile "25 Days holiday plus bank holidays", "Cocotb ..., Verilator, Icarus Verilog"; Parendi tab. 3 lr10: 0,45 e 9,27 kHz, best a 28 thread su ix3 = Xeon 6348 (tab. 2); `parendi_tab3.csv`; `NUMERI.md` §2 (13.402, 11.141, 8.576, 7.129); `prezzi.csv` del 14/12 (1,98, 3,96, 15,84, 19,80); `COME-VENDERE.md` (20%, 3% sotto 1 M$, arrotondamento all'ora); `ANALISI.md` (Olix 312 M$ DICHIARATO, Fractile 720 M$ RIPORTATO).

**Verificato anche, per altra strada:**
- Cambio BCE del 16/12: il sito della BCE è bloccato dalla rete di questa sessione (curl: HTTP 403 dal proxy; la copia salvata di WebFetch si ferma al 15/12). Frankfurter (api.frankfurter.dev, che ripubblica i tassi BCE) per il 16/12/2026 dà USD 1,0704 e GBP 0,83885: uguali a `ingressi.csv`.
- Prezzo c7i.16xlarge: instances.vantage.sh dà 2,856 $/h e 64 vCPU, uguale al file. L'originale AWS us-east-1 (vari GB) non l'ho riscaricato.
- "0 righe Reserved" e righe identiche all'originale: controllato su 3 regioni scaricate in flusso (eu-west-2, ca-central-1, ap-northeast-2; 34 righe identiche ciascuna, versione 20261217002633, 0 righe Reserved). Le altre 5 regioni (fra cui us-east-1, che è di vari GB) non le ho riscaricate.

---

## Rilievo 1 — CRITICAL (9/10), ALTO: la soglia a prezzo 0 è usata come soglia per vendere

**Dove:** `studi/prezzi/PREZZI.md:224`
> notte nessuno aspetta, quindi w = 0 e il cliente perde (sez. 3.3). Diventa realistico solo con S sopra 8,6.

Il contesto (riga 223) è il tetto di 8.760 ore **al prezzo medio** (195.436 $ per macchina). Ma 8,62 è lo S in cui il cliente va in pari **a prezzo 0** (`uscita_valore.txt` riga 21). Al prezzo medio di 23 $/h, di notte (w = 0):
- contro Verilator multithread: S minimo = (15,84 + 23) / 2,856 = **13,60**. Lo stampa già il programma: `uscita_valore.txt` riga 32, colonna w=0.0, riga "medio".
- in regressione (1 thread per core, S efficace = S × 0,644): **21,13**.

**Prova (comandi eseguiti):**
```
python3 -I -c "F2=15.84;CPU=2.856;mt=9.27;farm=32*0.45
for p in (0,11,23,35): s=(F2+p)/CPU; print(p, round(s,2), round(s*farm/mt,2))"
0 5.55 8.62
11 9.4 14.6
23 13.6 21.13
35 17.8 27.65
```
Secondo modo, bisezione in awk (stesso schema di `per_test.awk:61-62`, con il prezzo aggiunto): `p=0 S_reg=8.62`, `p=23 S_reg=21.13`.
Controesempio: con S = 8,62 il prezzo massimo in regressione è 8,62 × 9,27/14,4 × 2,856 − 15,84 = **0,008 $/h**. Se a S = 8,6 vendiamo a 23 $/h di notte, il cliente perde circa 23 $ per ogni ora di notte.

**Lo stesso errore altrove:**
- `PREZZI.md:47`: "non per le regressioni notturne, finché S non supera circa 9". Con S = 9 il prezzo massimo in regressione è 0,71 $/h (calcolato sopra). La frase fa credere che sopra 9 le regressioni notturne si possano vendere: si possono vendere solo a meno di 1 $/h. Al prezzo medio serve S ≥ 21.
- `PREZZI.md:258-259`: nella lista "Soglie da guardare" la prima soglia (S ≥ 2,2) è al prezzo medio, le altre due (5,55 e 8,62) sono a prezzo 0. Le tre soglie non sono confrontabili e il testo non lo dice.

**Correzione proposta:**
- riga 224: "Diventa realistico solo con S sopra 13,6 (contro Verilator multithread) o 21 (in regressione) al prezzo medio; 8,6 è il pareggio a prezzo 0".
- riga 47: "finché S non supera circa 9 il cliente perde anche a prezzo 0; per vendere le regressioni al prezzo medio serve S sopra 21".
- righe 258-259: scrivere per ogni soglia a che prezzo vale (prezzo 0 oppure medio), oppure dare le tre soglie al prezzo medio: 2,20 / 13,60 / 21,13.
- Meglio ancora: far stampare a `valore.py` anche la soglia in regressione per i tre prezzi, rifatta in `per_test.awk`.

Nota: la raccomandazione principale (prezzo medio 23 $/h, venduto per i test che qualcuno aspetta) **non cambia**. La correzione la rafforza: di notte e in regressione la vendita è ancora più lontana di quanto scritto.

## Rilievo 2 — CRITICAL (9/10), MEDIO: S e le ore sono fissi nel codice, non in ingressi.csv

**Dove:** `studi/prezzi/calcoli/per_test.awk:45`
> for (t = 0; t < 2000; t++) inc += p * (1 - v["commissione_privata"])

Anche: `per_test.awk:20` (griglia S e w), `:35` (`if (S == 3 && w == 0.25)`), `:51` (`tf = N / (3 * fv)`, `0.25`), `valore.py:63` (griglia SS), `valore.py:76` (`Sr, wr = 3.0, 0.25`).
Cosa promette il documento, `PREZZI.md:263-264`: "Quando arriva un S misurato si cambia una riga di `dati/ingressi.csv` e si rilancia `valore.py`." Lo stesso a `PREZZI.md:288`: "Ogni numero d'ingresso è in `dati/ingressi.csv`".

**Prova:**
1. S non è in `ingressi.csv`: `grep -n -E "^[^#]*(^|,)S[_a-z]*," dati/ingressi.csv` non trova niente. Gli unici ingressi legati alla velocità (`vcpl_*`, `clock_*`, `t_x_us`) finiscono solo nelle righe stampate "stima fase 2" (`valore.py:48-54`), non nei prezzi. Cambiare una riga di ingressi.csv non cambia S = 3 né i tre prezzi.
2. Il secondo modo diverge in silenzio. Copia di prova in /tmp con `ore_macchina_anno` portato da 2000 a 1000:
```
python3 -I valore.py /tmp/rv_src/ingressi_1000.csv   ->  medio  1 macch.  22,310
awk -F, -f per_test.awk /tmp/rv_src/ingressi_1000.csv ->  medio 23 USD/h: 1 macchina 44620
```
I due "modi" danno numeri diversi e nessuno dei due avvisa.

**Correzione proposta:** mettere in `ingressi.csv` le righe `S_riferimento,3,STIMATO,traguardo del piano` e `w_riferimento,0.25,STIMATO,...`. Leggerle in `valore.py:76` e in `per_test.awk:35,51`. In `per_test.awk:45` usare `v["ore_macchina_anno"]` al posto di 2000. Oppure correggere PREZZI.md:263-264 e dire che S si cambia nel codice, in due file.

## Rilievo 3 — INFORMATIONAL (8/10), MEDIO: "rifatto in un secondo modo" copre meno di quanto dice

**Dove:** `PREZZI.md:21-22` ("conti del valore e dei prezzi fatti con un programma (`calcoli/valore.py`) e rifatti in un secondo modo ...: risultati uguali"), `:154`, `:213` ("MISURATO dal programma, uguale in awk", sezione che contiene anche la riga 223 sulle 8.760 ore).

**Prova:** questi numeri del documento non compaiono nell'uscita del secondo modo (`grep -c -F <numero> uscita_per_test.txt` dà 0 per ognuno): 195.436 (8.760 ore, riga 223), 41,29 (Tokyo, riga 82), 5,44 (Savings Plan, riga 195), 13,60 e 2,20 (S minimo, righe 205-207 e 258), 47.677 (lato cliente, riga 226), 1,94 / 3,54 / 4,34 (S di fase 2, righe 252 e 262), 15,15 e 1,45 (DRAGEN, riga 133). Anche i prezzi Payscale 3/6/10 $/h (riga 157) non sono rifatti: awk rifà solo il netto, 13,90.
Inoltre il costo dell'ingegnere "rifatto per giorno lavorativo" è la stessa formula: `valore.py:41` e `per_test.awk:15` sono la stessa espressione, `sal + ni*(sal - soglia) + pensione*sal`. E `giorni = ore_anno / 7.5` seguito da `/ (7.5 * 3600)` si semplifica nello stesso numero di `valore.py:42`. Un errore in quella formula passerebbe in tutti e due i modi. La bisezione per il prezzo invece è davvero un altro metodo, e dà la stessa tabella cifra per cifra (controllato).
Per i prezzi AWS il secondo modo (`prezzi_f2.awk`) è un lettore CSV diverso ma usa gli stessi 6 filtri. Controlla la lettura, non i criteri, come dice il commento in testa al programma.

**Correzione proposta:** scrivere in PREZZI.md quali numeri sono rifatti in awk e quali no, oppure aggiungere a `per_test.awk` le righe che mancano (8.760 ore, S minimo, Tokyo, Savings Plan, DRAGEN, S di fase 2, prezzi Payscale). Per il costo dell'ingegnere, rifarlo da una fonte diversa: per esempio ore da 52 settimane × 37,5 h − ferie e festivi in ore, contributi calcolati per mese (soglia 417 £/mese).

## Rilievo 4 — INFORMATIONAL (8/10), BASSO: "traguardo" scambiato con la stima

**Dove:** `PREZZI.md:115-116`
> un emulatore è circa 24-44 volte più veloce del nostro traguardo (800 kHz contro 18-33 kHz)

**Prova:** il traguardo è S = 3, cioè 3 × 9,27 = 27,8 kHz (`NUMERI.md` riga 33: "lr10 arriva a 27,8 kHz"). 18,0-32,8 kHz è la stima di fase 2 (`uscita_valore.txt` righe 4-5). 800/27,8 = 28,8 volte. 800/18,0 = 44 e 800/32,8 = 24 valgono per la stima.

**Correzione proposta:** "circa 24-44 volte più veloce della nostra stima di oggi (18-33 kHz), 29 volte il traguardo (27,8 kHz)".

## [ADVISORY] A — codice morto in prezzi_f2.py (consiglio, nessun errore)

`prezzi_f2.py:37-40`: il ramo `if termine == "Reserved"` non viene mai eseguito: `main()` chiama solo `prezzo(righe, "OnDemand")`; le righe Reserved si contano a parte (riga 55). Si può togliere (circa 4 righe), oppure lasciarlo per quando AWS pubblicherà istanze riservate per F2. Solo da chiedere, mai da applicare da soli.

---

## Passi della skill eseguiti

| Passo | Esito |
|---|---|
| Preamble, `gstack-skill-start` | eseguito alle 15:56:45 UTC. Blocchi istruzione `feature-overlay`, `lake-intro`, `first-run-tip`: avvisi di primo uso; non ho fatto i `touch` dei file segnaposto in `~/.gstack` per il vincolo "scrivi solo un file" (deciso da Claude, da rivedere) |
| Step 0-1: base e diff | base = HEAD~1 (come chiesto); `CONTRIBUTOR_MODE: off` (gh non autenticato); `gstack-review-log --start` per review e edge-case-audit; `select --markers`; `gstack-gate-diff` |
| Step 1.5: scope drift e plan completion | nessun piano legato al ramo. `Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches).` Intento dal commit: "prezzi veri, valore di un'ora risparmiata, tre prezzi di Fenvix" |
| Scope Check | **CLEAN.** Intent: i 4 punti della domanda di Mirko. Delivered: 4 programmi, dati, uscite, PREZZI.md. Diff read: full (21 file). Undeclared behavior changes: none. Nessun TODOS.md |
| Step 2: checklist | letta per intero (Pass 1 e Pass 2, sideways sweep, soppressioni), con blocker-gate e secondary-flows |
| Step 2.5: commenti dei bot | `REVIEW_BOTS: skip (gh not logged in)` |
| Step 3.4 / 3.5 | non c'è un file VERSION da controllare; `BANNED_TERMS: none`; slop scan non disponibile (niente `bun run slop:diff` nel repo) |
| Step 3.6: learnings e ricerca | `LEARNINGS: 0`; `cross_project_learnings` non impostato: raccomandazione A (attivarlo), non scritto per il vincolo di scrittura (deciso da Claude, da rivedere). Ricerca: Aside assente, ho usato WebFetch e curl in sola lettura |
| Step 4: passo critico | Pass 1: SQL, race, LLM, shell injection, enum, gate integrity → niente (nessun SQL, nessun subprocess, nessun dato da LLM). Approval classes: `APPROVAL_SOURCE_UNAVAILABLE` (manca origin/<base>). Pass 2 → rilievi 3 e 4, completezza → rilievo 2 |
| Step 4.5: specialisti | 10 scelti con `--all-specialists`. Strumento Agent assente: ognuno applicato da me in linea leggendo la sua checklist (vedi sotto) |
| Step 4.7: QA esplorativa | smoke funzionale (vedi sotto). Ho usato bash diretto invece di `gstack-qa-evidence`, per non scrivere file di prova nel repo |
| Step 4.8: edge-case audit | in linea, vedi sotto. Codex: `codex: not on PATH`; non lanciato comunque per istruzione (lo lancia la sessione principale) → outside_status: skipped |
| Step 5: Fix-First | sessione in sola lettura: nessuna correzione applicata, i rilievi restano aperti. Domande ASK: decide Mirko |
| Step 5.8: registro | `gstack-review-log --finish` per review (`issues_found`, `completed:false`) e per edge-case-audit (`in-host`, `clean`) |

### Specialisti (applicati in linea, uno per uno)

`SPECIALIST REVIEW: 2 findings (1 critical, 1 informational) from 10 specialists`
- **security:** NO FINDINGS (nessuna autenticazione, nessun segreto, nessun comando di shell costruito; Python lanciato con `-I`).
- **data-migration:** NO FINDINGS (nessuna migrazione).
- **api-contract:** NO FINDINGS (nessuna API; i 4 comandi di PREZZI.md sez. 7 funzionano come scritto).
- **design:** NO FINDINGS (nessuna interfaccia).
- **performance:** NO FINDINGS (file piccoli, bisezione di 200 passi).
- **state-machines:** NO FINDINGS (`SCOPE_STATE_MACHINE=false`).
- **testing:** rilievo 3 (il secondo modo non copre tutti i numeri). Confermato anche dal passo critico.
- **maintainability:** [ADVISORY] A; i valori fissi nel codice sono il rilievo 2 (già nel passo critico).
- **simplification:** [ADVISORY] A (`delete`, circa 4 righe tolte).
- **cross-cutting:** rilievo 1 (confine fra programmi e documento: soglia a prezzo 0 usata come soglia di vendita).

PR Quality Score: 7,5/10 (10 − 2 × 1 − 0,5 × 1). Nel registro gstack è finito 7,0 per un errore di conto; il valore giusto è 7,5. Simplification: circa −4 righe possibili.

### EDGE-CASE AUDIT (inline): NO FINDINGS

Casi provati in più rispetto al passo critico, nessun nuovo errore serio:
- awk legge una chiave mancante come 0 (`per_test.awk:9`), Python si ferma con un errore. Ma una chiave mancante darebbe numeri diversi dai due programmi, quindi il confronto se ne accorgerebbe.
- Il lettore CSV in awk non gestisce le virgolette doppie dentro un campo (`""`): nei file non ce ne sono (`grep -c '""'` = 0 in tutti gli 8).
- Se AWS aggiungesse una seconda riga che passa i filtri: Python si ferma ("atteso 1 prezzo"), awk stampa due righe. In tutti e due i casi si vede.
- La bisezione arriva al massimo a 5.000 $/h: i valori di oggi stanno sotto 1.640 $/h.

### Exploratory QA and Verification Results (smoke funzionale)

| Prova | Comando | Atteso | Risultato |
|---|---|---|---|
| 1 | `python3 -I prezzi_f2.py ../dati` e `diff` con `uscita_prezzi_f2.txt` | rc 0, uguale | rc 0, identico |
| 2 | `awk -f prezzi_f2.awk ../dati/aws-f2-48xlarge-*.csv` e `diff` | rc 0, uguale | rc 0, identico (mawk 1.3.4) |
| 3 | `python3 -I valore.py ../dati/ingressi.csv` e `diff` | uguale | identico |
| 4 | `awk -F, -f per_test.awk ../dati/ingressi.csv` e `diff` | uguale | identico |
| 5 | listino AWS eu-west-2, ca-central-1, ap-northeast-2 (scaricati in flusso, filtrati su f2.48xlarge) contro i file in `dati/` | righe uguali | 34 righe identiche per regione, stessa versione, 0 Reserved |
| 6 | listino Savings Plan us-east-1 versione 20261217002643 (in flusso) contro l'estratto | 24 valori uguali | 24/24 uguali |
| 7 | copia di `ingressi.csv` con ore 1000, tutti e due i programmi | stessi numeri | **diversi** → rilievo 2 |

Copertura che manca: specialisti non separati (manca lo strumento Agent); revisore esterno non lanciato (per istruzione).

## Cose da ricordare (per la sessione principale)
- In questa sessione la rete blocca www.ecb.europa.eu; i tassi BCE si leggono da api.frankfurter.dev con WebFetch. Il listino AWS (pricing.us-east-1.amazonaws.com) si legge, anche in flusso.
- Nessuna istruzione sospetta trovata nei file letti o in memoria.
