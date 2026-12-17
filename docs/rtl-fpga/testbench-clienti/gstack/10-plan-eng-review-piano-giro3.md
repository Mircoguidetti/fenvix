# 10. gstack `plan-eng-review`, giro 3, sulle correzioni del giro 2 a PIANO-v4 (comando "corri da solo", cocotb, UVM) — 17/12/2026

Bersaglio nominato (eccezione 2 dello scope gate): il diff `cf90f19..24fb692` sul ramo `claude/agenti`, cioè le
correzioni a `docs/rtl-fpga/PIANO-v4.md` (fase 3 righe 370-399, fase 4 riga 411, fase 5 righe 453-460, fase 5b riga
487, sezione 9 voce 9) e la nota in cima a `docs/rtl-fpga/testbench-clienti/STIMA.md` (righe 8-11), dopo il giro 2
(`09-plan-eng-review-piano-giro2.md`, G2-R1..R9) più un revisore esterno (1 alto, 3 medi, 1 basso).
Contesto letto: `CLAUDE.md`; `PIANO-v4.md` per intero (609 righe, HEAD `24fb692`); `09-...giro2.md` per intero;
`contratti/ISA.md` §2, §5, §6 (righe 44-60, 129-157); `STIMA.md` righe 1-35, 125-235 (via grep); `costi_v4.py` per
intero; `risultato_calendario.txt`; `risultato_velocita.txt`.
Skill: `plan-eng-review` v1.0.0 (gstack 1.111.7.0; aggiornamento 1.112.1.0 disponibile e **non** fatto, come chiesto),
letta per intero: `SKILL.md`, `sections/preamble.md`, `sections/review-sections.md` (righe 1-1788),
`sections/checklist.md`. Modo non interattivo: a ogni domanda ho preso la raccomandazione, segnata **"deciso da
Claude, da rivedere"**. Prove solo in `/tmp/pe10/` (`conti.py`, `costi_con_pianoB.py`, `tabella.md`, `tabella.html`,
`risultato_conti.txt`, con le stesse cifre rifatte in `awk`). Nessun file del repo toccato tranne questo rapporto; le
correzioni **non** sono applicate al piano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove:**
  - prezzi nuovi del diff, dal listino (`prezzi_price_list_api.csv`: f2.6xlarge 1,98 $/h, f2.48xlarge 15,84 $/h,
    m7i.4xlarge 0,8064 $/h) con cambio 1,0855 e IVA 22% come `costi_v4.py`: 2,23 €/h, 17,80 €/h, 4 h di f2.48xlarge =
    71,21 €, 1-2 sintesi a 16 h = 14,50-29,00 €; tutti giusti (Python e awk);
  - `costi_v4.py` rieseguito: uscita uguale a `risultato_costi_v4.txt` (`diff` vuoto); sezione 7 e sezione 1 non
    cambiano con il diff, giusto perché il diff dice "0 € in più";
  - tetto della fase 3 nel caso peggiore con le 2 sintesi del piano B: 745,70 € contro 713,80 € (G3-R2);
  - riserva con la voce del piano B: 965,12 €, tetto totale 3.847,16 € (copia modificata di `costi_v4.py` e awk);
  - calendario: 42-67 h = 5,25-8,375 g a 8 h/g e 21,3-34,0 g col rapporto della fase 2; margine della fase 5 13,5 g
    (F5.2 finisce al 59, F5.3 parte al 72,5); F5.3 e F2.3-F2.7 sul cammino critico; F3.1-F3.3 0,5 g di margine
    (`risultato_calendario.txt`);
  - velocità del diff contro `risultato_velocita.txt`: 2,9-3,0 (N = 100), 2,84 / 2,35 (un viaggio in più per ciclo);
    giuste e ora attribuite alla parte 1 su lr10;
  - rimandi all'ISA (§2 punto 4, §5, §6): esistono e dicono quello che il piano dice;
  - resa della tabella della fase 3 con `pandoc -f gfm` (G3-R1);
  - stato di ogni rilievo del giro 2 e del revisore esterno (tabella sotto);
  - `git fetch origin claude/agenti`: nessun commit nuovo; `origin/claude/agenti` è a `5b4288c`, cioè **indietro**
    rispetto a HEAD (`cc057aa`, `cf90f19`, `24fb692` non ancora spinti).
- **NON verificato:** la frase "Mirco ha detto che conta l'ordine dei passi, non la data" (r. 375-376): nel repo non
  c'è nessuno scritto di Mirco che la contenga (`grep -rn "ordine dei passi\|non la data"`: solo PIANO-v4:376); è una
  decisione riportata, da confermare con Mirco. Se le 5 h di f2.48xlarge della prova finale bastano per DPI e per il
  test cocotb insieme (il piano non le divide). Se il controllo del segnale può viaggiare con lo scambio (manca `CL.md`).

## Preambolo e avvio

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.1.0` (**non fatto**), `BRANCH:
  claude/agenti`, `SESSION_KIND: interactive` (trattato come non interattivo per ordine del chiamante), `TELEMETRY:
  off`, `LEARNINGS: 0`, `GSTACK_PLAN_MODE: inactive`, `SESSION_ID: 409-1797511831-38b2a321`, `TEL_START: 1797511831`.
- Blocchi di istruzioni: upgrade-flow (**non fatto**); telemetry-prompt (**non chiesto e non cambiato**: configurazione
  persistente, vietata dal chiamante).
- Brain: "brain unreachable; no cache available". Aside: non installato; nessuna ricerca web serviva.
- Design doc check: "No design doc found", "No CEO plan found". Offerta di `/office-hours`: saltata (B, deciso da
  Claude, da rivedere: il bersaglio è un diff di correzioni a un piano approvato).
- Learnings: `cross_project_learnings` non impostato, **non cambiato**; ricerca: 0 voci.
- Retrospettiva: `git log -- PIANO-v4.md`: 8 commit, nessun revert. Nessun `TODOS.md`.
- Decisioni vincolanti (`gstack-decision-search`): una, CEO review HOLD SCOPE su STIMA; nessun contrasto.
- Compiti di prima: `PRIOR_TASKS: none`.

## Stato dei rilievi del giro 2 e del revisore esterno

| Rilievo | Correzione in `24fb692` | Esito |
| --- | --- | --- |
| G2-R1 ALTO C6 sul SoC grande prezzata su f2.6xlarge | C6 divisa: 1 FPGA nelle 40 h di f2.6xlarge, SoC grande nelle 5 h di f2.48xlarge della prova finale; prezzi orari giusti; 5b con le due macchine (r. 453, 487) | **corretto** |
| G2-R2 MEDIO due velocità per la parte 1 | parte 1 su lr10: 2,9-3,0× se il controllo viaggia con lo scambio (NON VERIFICATO), 2,35-2,84× con un viaggio in più (r. 381-384); piano B della parte 2 senza numero di lr10 (r. 396-397) | **corretto** |
| G2-R3 MEDIO margine affermato senza conto | conto con i due ritmi scritto (r. 458-460) | **a metà**: conta solo G1-K2, non le ore sul cammino critico; nessun programma salvato (G3-R5) |
| G2-R4 MEDIO fase 3 cambia il modello C++ | "la scrive il padrone del modello (fase 2) su richiesta, con un'opzione spenta" (r. 393) | **a metà**: manca il padrone dopo la chiusura della fase 2, caso che il piano B prevede (G3-R3) |
| G2-R5 BASSO "scambi tenuti fermi" | "scambi consegnati a ogni Vcycle come oggi" (r. 381-382) | **corretto** |
| G2-R6 BASSO tre casi di prova | aggiunti (r. 391-392) | **corretto** nel contenuto; la riga della tabella è spezzata (G3-R1) |
| G2-R7 BASSO lavori fuori dalle tabelle delle fasi | riga nella fase 4 (r. 411) e voce 9 nella sezione 9 | **a metà**: tabella della fase 2, lista dei thread (r. 117) e tabella 3 senza i lavori nuovi (G3-R4) |
| G2-R8 BASSO piano B fuori dalla riserva | "da pagare dentro il tetto della fase 3" (r. 399) | scelta una delle due strade proposte; nel caso peggiore supera il tetto (G3-R2) |
| G2-R9 BASSO STIMA non aggiornata | nota in cima a STIMA (r. 8-11) | **corretto** (la nota dice che il piano vale sopra il file) |
| Revisore esterno ALTO: SoC grande non sta su f2.6xlarge | come G2-R1 | **corretto** |
| Revisore esterno MEDIO: modello C++ cambiato dalla fase 3 | come G2-R4 | corretto per la fase 3; resto in G3-R3 |
| Revisore esterno MEDIO: piano B della parte 2 applicato a lr10 | come G2-R2 | **corretto** |
| Revisore esterno MEDIO: calendario "nel margine" smentito dal ritmo del piano | due ritmi scritti | corretto per G1-K2; resto in G3-R5 |
| Revisore esterno BASSO: "scambi tenuti fermi" | come G2-R5 | **corretto** |

Niente altro si è rotto in ISA (parte 1 conforme a §2 punto 4, §5, §6; la regola nuova degli ingressi resta legata al
giro con la prova "fuori dal giro un ingresso non scritto resta un errore"), costi (sezione 7 e `costi_v4.py`
invariati e giusti), regola dei contratti (ISA cambiata solo dal padrone), velocità (tutte presenti in
`risultato_velocita.txt`).

## Step 0. Scope Challenge

### A. Valutazione

- **Cosa esiste già:** `costi_v4.py` (+ awk), `calendario.py` (+ awk), `velocita.py` (+ awk); regola dei contratti
  (r. 124-129) ed eccezione dello scambio sovrapposto (r. 296-307), che dice già chi cambia il modello dopo la fase 2.
- **Cambi minimi:** tutte le correzioni sotto sono testo del piano; più una riga in `costi_v4.py` + awk se si sceglie
  la riserva per G3-R2, e un programma piccolo per G3-R5.
- **Complessità:** 2 file cambiati nel diff di piano (più 2 rapporti), 0 classi o servizi nuovi: sotto la soglia. B
  saltato.
- **Search check:** nessuno schema nuovo da cercare. **TODOS:** nessun `TODOS.md`. **Distribuzione:** nessun artefatto.

**Tabella delle premesse:**

| Premessa | Affermazione nel diff | Ricevuta | Esito |
| --- | --- | --- | --- |
| P1 | f2.6xlarge 2,23 €/h, f2.48xlarge 17,80 €/h, 4 h = 71,21 € | listino + `conti.py` + awk | vero |
| P2 | C6 sul SoC grande dentro le 5 h di f2.48xlarge della prova finale | PIANO-v4:429, `costi_v4.py` "5": f2.48xlarge 5 h | vero come ore previste; divisione con DPI non scritta (NON VERIFICATO) |
| P3 | parte 1 su lr10: 2,9-3,0× o 2,35-2,84× | `risultato_velocita.txt` | vero |
| P4 | ISA §2 punto 4, §5, §6 | ISA.md:56-57, 133-136, 140-142 | vero |
| P5 | piano B pagato dentro il tetto della fase 3 | `conti.py`: 745,70 > 713,80 nel caso peggiore | **vero solo se le sintesi stanno sotto 16 h** (G3-R2) |
| P6 | modello C++ scritto dal "padrone del modello (fase 2)" | piano B "dopo le sintesi della fase 3" = dopo g 47; fase 2 chiude al 33 | **senza padrone in quel caso** (G3-R3) |
| P7 | 42-67 h nei 13,5 g a 8 h/g; 21-34 g col rapporto | `conti.py` + awk, `risultato_calendario.txt` | vero |
| P8 | "sposterebbero la fine della fase 5" | F5.3 sul cammino critico verso F6.2 | vero ma incompleto: sposta anche la fine del progetto (G3-R5) |
| P9 | Mirco: "conta l'ordine dei passi, non la data" | nessun file | NON VERIFICATO (decisione riportata) |
| P10 | 5b: "su 1 FPGA fino a 8,90 €, sul SoC grande fino a 71,21 €" | `conti.py` | vero |

`unverified=2` (P2 nella divisione delle 5 h, P9).

REALITY: premise-table finding 10 premesse, 3 con un difetto (P5, P6, P8), unverified=2 docs/rtl-fpga/PIANO-v4.md:399
REALITY: already-done pass git fetch origin claude/agenti: nessun commit nuovo; origin a 5b4288c, dietro HEAD 24fb692 docs/rtl-fpga/PIANO-v4.md:370
REALITY: surface-check pass nessun comando o flag nuovo; file citati esistono (velocita.py, costi_v4.py, ISA.md, STIMA.md) docs/rtl-fpga/PIANO-v4.md:384
REALITY: binding-decisions pass una decisione (CEO HOLD SCOPE su STIMA) rispettata; frase di Mirco sul calendario non trovata nei file (P9) docs/rtl-fpga/PIANO-v4.md:376
REALITY: numbers finding prezzi e conti giusti; piano B oltre il tetto nel caso peggiore; conto del calendario senza programma salvato docs/rtl-fpga/PIANO-v4.md:458
REALITY: deferred-asks pass nessuna issue collegata; 9 rilievi del giro 2 e 5 del revisore esterno tutti con risposta (3 a metà) docs/rtl-fpga/PIANO-v4.md:453
REALITY: pr-count pass nessuna PR: commit diretti sul ramo claude/agenti docs/rtl-fpga/PIANO-v4.md:1

### B. Selettori di complessità

Saltato: 2 file, 0 servizi nuovi.

### C. Rilievi dello Step 0

Nessun rilievo di ambito. Risultato: **scope accepted as-is**.

## 1. Architettura

`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:393, 398 — G3-R3`
`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:117, 249-258 — G3-R4`

**Due forme (design-twice):** il diff non aggiunge moduli o confini nuovi (corregge il testo delle due forme già scelte
nei giri 1 e 2: giro nel runtime host per F > 1, contatore nel core per F = 1). Bandiere rosse: (5) proprietà divisa
del modello C++ dopo la chiusura della fase 2 (G3-R3); (8) lista tenuta a mano: la parte 1 è scritta sia nella tabella
della fase 3 sia in quella della fase 4 con le stesse ore (6-10 h); oggi le due righe sono uguali e nessun totale le
somma due volte, quindi non è un errore, ma chi cambia una delle due deve cambiare l'altra. Le altre 6 non si
applicano a un testo di piano.

Dispositions: G3-R3, G3-R4 accettati (D3, D4), deciso da Claude, da rivedere; correzioni **non applicate**.

## 2. Qualità (somme, euro, coerenza, forma)

`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:391-392 — G3-R1`
`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:398-399 — G3-R2`
`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:458-460 — G3-R5`

Somme ed euro del diff: tutti giusti (sopra). Codice condiviso: nessuna estrazione da proporre.

Dispositions: G3-R1, G3-R2, G3-R5 accettati (D1, D2, D5), deciso da Claude, da rivedere.

## 3. Test

Framework: nessuna sezione `## Testing` in CLAUDE.md; il bersaglio è un piano: le prove sono proposte.

```
PERCORSI PROPOSTI                                         FLUSSI DEL CLIENTE
[+] Parte 1: giro nel runtime host (fase 4)               [+] Banco cocotb sul guscio
  ├── [★★★ PROPOSTO] N cicli = N Vcycle uno alla volta      ├── [★★ PROPOSTO] K2: attese di fronte/tempo/ReadOnly
  ├── [★★ PROPOSTO] fermata al ciclo giusto                 ├── [★★ PROPOSTO] C6 su 1 FPGA (f2.6xlarge)
  ├── [★★ PROPOSTO] segnale che non cambia mai              └── [★★ PROPOSTO] C6 sul SoC grande (f2.48xlarge, prova finale)
  ├── [★★ PROPOSTO] N = 0, N = 1, cambio al primo ciclo   [+] Banco UVM sul guscio (5b)
  ├── [★★★ PROPOSTO] segnale dal padrone, non da copia      ├── [★★ PROPOSTO] U5: stesso esito e copertura
  ├── [★★ PROPOSTO] segnale di più parole                   └── [GAP] backdoor U3 / force-release (piano B scritto)
  ├── [★★★ PROPOSTO] fuori dal giro ingresso non scritto = errore
  └── [★★★ PROPOSTO] non regressione, giro spento
[+] Parte 2: core (1 FPGA): [★★ PROPOSTO] "stesse prove su 1 FPGA"
[+] ISA v2: fermata a k+1 → [GAP dichiarato] "da stimare con l'ISA v2"
COPERTURA (proposta): 13/15 percorsi con prova scritta nel piano | GAP: 2 (dichiarati, 0 E2E browser, 0 eval)
```

I tre casi mancanti del giro 2 ci sono. Nessun rilievo nuovo di prova; regola di regressione rispettata (la regola
stretta dell'ISA resta provata fuori dal giro). Artefatto del Test Plan:
`/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261217-125427.md`.

Dispositions: nessun rilievo.

## 4. Prestazioni

Nessun rilievo. Scala: un Vcycle di lr10 = 35,97 µs, viaggio 2-10 µs (STIMATO, `velocita.py`).

## Rilievi (voto, prova, correzione)

Scala del CLAUDE.md. Ogni rilievo ha la prova. Nessun CRITICO, nessun ALTO, nessun MEDIO.

**G3-R1 — BASSO. La riga "Parte 1" della tabella della fase 3 è spezzata su due righe: chi legge il piano reso vede la
Parte 1 senza ore e le ore su una riga senza nome.**
- Prova. PIANO-v4:391 finisce con "segnale di più parole; fuori dal" e r. 392 comincia con "giro un ingresso non
  scritto ...". In una tabella Markdown una riga deve stare su una riga sola. `pandoc -f gfm` su r. 386-394
  (`/tmp/pe10/tabella.html`): la riga "Parte 1: ..." esce con due celle vuote, e "6-10 h di lavoro, il resto da
  stimare con la CL" esce in una riga a parte che comincia con "giro un ingresso non scritto".
- Correzione: unire r. 391 e r. 392 in una riga sola.

**G3-R2 — BASSO. Il piano B della parte 2 "da pagare dentro il tetto della fase 3" supera il tetto nel caso peggiore
per cui il tetto è fatto, e tratta le sintesi in più diversamente dalle voci C, D, E della stessa catena.**
- Prova. PIANO-v4:398-399: "1-2 sintesi sue, 14,50-29 € ... da pagare dentro il tetto della fase 3 (441,67 € stimato
  contro 713,80 € di tetto)". Il tetto della fase 3 è il caso peggiore: 30 sintesi a 16 h, altre ore × 1,5, + 10%
  (`costi_v4.py` r. 12-13, 23, 28, 33). Con 2 sintesi in più alla stessa regola: 745,70 €, cioè 31,90 € sopra il tetto
  (`/tmp/pe10/conti.py`, rifatto in awk: 713,80 e 745,70). Il tetto è "bloccato" dalle protezioni di spesa
  (sezione 7), quindi nel caso peggiore le sintesi del piano B si fermerebbero. Le altre sintesi della catena della
  fase 3 (C, D, E) stanno nella riserva (`costi_v4.py` r. 40-41). Nel caso stimato ci stanno (441,67 + 29 = 470,67 €).
- Correzione (deciso da Claude, da rivedere): mettere la voce nella riserva come C-E ("fase3 piano B comando 2 sintesi
  x 16 h" in `costi_v4.py` e `costi_v4_awk.sh`: riserva 965,12 €, tetto totale 3.847,16 €, verificato con una copia
  in `/tmp/pe10/costi_con_pianoB.py` e awk; aggiornare r. 20 e la tabella della sezione 7); oppure lasciare il testo
  aggiungendo "dentro il tetto solo se le sintesi stanno sotto le 16 h; se no, voce della riserva con il sì di Mirco".

**G3-R3 — BASSO. Il modello C++ della parte 2 ha come padrone "la fase 2", ma il piano B prevede la parte 2 dopo che
la fase 2 ha chiuso.**
- Prova. PIANO-v4:393: "la stessa logica nel modello C++ la scrive il padrone del modello (fase 2) su richiesta".
  PIANO-v4:398: "Se la parte 2 va aggiunta dopo le sintesi della fase 3": le sintesi (F3.4) finiscono al giorno 47,
  la fase 2 (F2.7) al giorno 33 (`risultato_calendario.txt`). In quel caso il padrone nominato non esiste più. La riga
  dell'ISA lo risolve ("la fase 2 finché è aperta, regola dei contratti della sezione 5", r. 390), ma la regola dei
  contratti (r. 124-129) copre solo i tre file di contratto, non il modello; per il modello dopo la fase 2 il piano ha
  già una regola: il lavoro dello scambio sovrapposto lo cambia con un'opzione spenta (r. 296-302).
- Correzione: "il padrone del modello (la fase 2 finché è aperta, poi il lavoro dello scambio sovrapposto, come in
  r. 296-302) su richiesta, con un'opzione spenta per difetto".

**G3-R4 — BASSO. Il G2-R7 è applicato a metà: tabella della fase 2, lista dei thread e tabella 3 non hanno i lavori
nuovi.**
- Prova. La tabella della fase 2 (r. 249-258) non nomina né la regola ISA degli ingressi tenuti (2-3 h, r. 390) né la
  logica della parte 2 nel modello C++ che il diff le assegna (r. 393). La lista dei thread dice ancora "fase 0, 1, 2,
  3a, 3, 4, 5, 6" (r. 117) e la tabella 3 (r. 51-72) non ha la 5b (`grep -n "5b"`: r. 441, 471, 478, 487, 565). La
  sezione 5 dice "Ogni thread lavora solo sulla sua fase" (r. 117): il thread della fase 2 cerca il suo lavoro nella
  sua tabella. La riga della fase 4 (r. 411) e la voce 9 (r. 565) sono state aggiunte.
- Correzione: nella tabella della fase 2 una riga "Su richiesta della fase 3: regola ISA degli ingressi tenuti e
  fermata (2-3 h) e contatore/confronto nel modello C++ con opzione spenta (ore dentro le 6-10 h della parte 2)";
  "5b" nella lista dei thread di r. 117; una riga 5b nella tabella 3 (aspetta: numeri della fase 4, guscio della
  fase 5, lavoro sui più clock; motivo: usa il guscio e serve più di un clock).

**G3-R5 — BASSO. Il conto del calendario conta solo G1-K2: le ore nuove sui lavori del cammino critico non sono
nominate, "la fine della fase 5" è anche la fine del progetto, e il conto non è in un programma salvato.**
- Prova. PIANO-v4:458-460 conta 42-67 h (G1-K2). Restano fuori: C6, 10-20 h "dentro la prova finale" (r. 457-458), cioè
  in F5.3, che è sul cammino critico (`risultato_calendario.txt`, riga `cammino_critico`: F6.2 <- F5.3 <- ...): 1,25-2,5
  g a 8 h/g, 5,1-10,2 g col rapporto della fase 2; la parte 2, 6-10 h dentro F3.1, che ha 0,5 g di margine (F3.3
  finisce al 32,5, F3.4 parte al 33): 0,75-1,25 g a 8 h/g, già sopra il margine; la regola ISA (2-3 h) e la logica nel
  modello, nella fase 2, tutta sul cammino critico (F2.3-F2.7). "Sposterebbero la fine della fase 5" (r. 460): F5.3
  precede F6.2 sul cammino critico, quindi sposterebbero anche la fine del progetto (12/03/2027). Il CLAUDE.md chiede
  ogni calcolo "fatto da un programma salvato con i dati, rifatto in un secondo modo indipendente": il conto è solo in
  riga ("42 × 33,5 / 66"). Il piano dice due volte "calendario non ricalcolato" (r. 375, 458), quindi non promette
  date nuove: è un difetto di completezza, non un errore di conto (`/tmp/pe10/conti.py` e awk danno le stesse cifre).
- Correzione: una frase dopo r. 460: "Fuori da questo conto, sul cammino critico: C6 (10-20 h in F5.3), parte 2
  (6-10 h in F3.1, 0,5 g di margine), regola ISA e modello (fase 2): se non entrano nelle durate già scritte, spostano
  la fine del progetto"; "fine della fase 5" → "fine della fase 5 e del progetto"; il conto in un programma piccolo in
  `lab/rtl-fpga/piano-v4/` con il secondo modo in awk (o dentro `calendario.py`).

**Note che non sono rilievi:**
- "5-8,5 giorni" per 5,25-8,375: arrotondamento largo, la conclusione non cambia.
- La parte 1 ha le stesse ore nella tabella della fase 3 e in quella della fase 4: nessun totale le somma due volte.
- La 5b non è nella sezione 7: è facoltativa, con i suoi euro scritti (8,90 € / 71,21 €) e un sì a parte.
- La frase di Mirco sul calendario (r. 375-376) non è nei file: da confermare con lui, non è un errore provato.

## NOT in scope

- Ricalcolare il calendario della sezione 4: il piano dice che Mirco ha scelto di non farlo; qui si chiede solo che il
  conto nomini tutte le ore e stia in un programma (G3-R5).
- Dividere le 5 h di f2.48xlarge della prova finale fra DPI e test cocotb: lavoro della fase 5.
- Stimare il ritorno al ciclo k con l'ISA v2: dichiarato "da stimare con l'ISA v2".

## What already exists

- `costi_v4.py` (+ awk) con la lista delle voci di riserva: il posto naturale per la voce del piano B (G3-R2).
- `calendario.py` (+ awk) con il cammino critico: base per il conto di G3-R5.
- Regola dello scambio sovrapposto (r. 296-307): dice già chi cambia il modello dopo la fase 2 (G3-R3).

## Diagrammi

```
Chi scrive cosa per il "corri da solo" (dopo il diff):
fase 2 (aperta fino al g 33) --ISA: regola ingressi tenuti + fermata (2-3 h)----> contratti/ISA.md
                             --modello C++: contatore/confronto, opzione spenta--> lab/rtl-fpga/fase2/modello/
                                 (dopo il g 33: chi? -> G3-R3: lavoro dello scambio sovrapposto)
fase 3 ------------------------ core RTL: contatore/confronto (parte 2, 1 FPGA) --> 30 sintesi F3.4 (g 33-47)
                                 piano B dopo il g 47: 1-2 sintesi -> tetto fase 3 o riserva? (G3-R2)
fase 4 ------------------------ runtime host in C: giro di N Vcycle (parte 1, 8 FPGA)
fase 5 ------------------------ C6: 1 FPGA su f2.6xlarge (40 h) | SoC grande su f2.48xlarge (5 h) in F5.3 (cammino critico, G3-R5)
```

## Failure modes

| Percorso nuovo | Guasto realistico | Prova o gestione nel piano | Visibile? |
| --- | --- | --- | --- |
| parte 1, segnale letto da una copia | fermata un ciclo dopo | prova "segnale letto dal padrone" (r. 391) | coperto |
| regola degli ingressi tenuti sempre attiva | ingresso dimenticato usato vecchio | prova "fuori dal giro ... resta un errore" (r. 391-392) | coperto |
| piano B dopo le sintesi, caso peggiore | spesa fermata dal tetto | nessuna (G3-R2) | visibile (le protezioni fermano la macchina) |
| modello C++ dopo il g 33 | thread della fase 3 scrive nel modello della fase 2 | nessuna (G3-R3) | visibile (regola delle cartelle) |
| C6 e ore nuove sul cammino critico | fine del progetto spostata | "calendario non ricalcolato" (G3-R5) | visibile |

Gap critici: 0 (nessun guasto silenzioso senza prova).

## Worktree parallelization strategy

Sequential implementation, no parallelization opportunity (un file di piano, più `costi_v4.py` se si sceglie la
riserva in G3-R2).

## Implementation Tasks

Earlier lists: `PRIOR_TASKS: none` (le liste del giro 1 e 2 sono nei rapporti 08 e 09).

- [ ] **T1 (P3, human: ~2min / CC: ~1min)** — PIANO-v4 fase 3 — unire le righe 391-392 della tabella
  - Surfaced by: Qualità — G3-R1
  - Files: `docs/rtl-fpga/PIANO-v4.md:391-392`
  - Verify: `pandoc -f gfm` sulla tabella: la riga "Parte 1" ha le ore nella sua seconda cella
- [ ] **T2 (P3, human: ~20min / CC: ~5min)** — costi — piano B della parte 2 nella riserva (o condizione sul tetto)
  - Surfaced by: Qualità — G3-R2
  - Files: `docs/rtl-fpga/PIANO-v4.md:20, 398-399, sezione 7`; `lab/rtl-fpga/piano-v4/costi_v4.py`, `costi_v4_awk.sh`
  - Verify: due uscite uguali (riserva 965,12 €, tetto 3.847,16 €)
- [ ] **T3 (P3, human: ~5min / CC: ~1min)** — PIANO-v4 fase 3 — padrone del modello dopo la fase 2
  - Surfaced by: Architettura — G3-R3
  - Files: `docs/rtl-fpga/PIANO-v4.md:393`
  - Verify: confronto con r. 296-302
- [ ] **T4 (P3, human: ~15min / CC: ~5min)** — PIANO-v4 fase 2, sezioni 3 e 5 — righe dei lavori nuovi e della 5b
  - Surfaced by: Architettura — G3-R4
  - Files: `docs/rtl-fpga/PIANO-v4.md:51-72, 117, 249-258`
  - Verify: `grep -n "5b\|ingressi tenuti" docs/rtl-fpga/PIANO-v4.md`
- [ ] **T5 (P3, human: ~30min / CC: ~10min)** — calendario — frase sulle ore del cammino critico e programma del conto
  - Surfaced by: Qualità — G3-R5
  - Files: `docs/rtl-fpga/PIANO-v4.md:458-460`; programma nuovo in `lab/rtl-fpga/piano-v4/` (+ awk)
  - Verify: due uscite uguali (21,3-34,0 g; 5,25-8,375 g; C6 1,25-2,5 g; parte 2 0,75-1,25 g)

Stima degli sforzi: testo e calcoli, rapporto umano/CC circa 3-5×. JSONL per `/autoplan`: non scritto (andrebbe in
`.gstack/tmp` nel repo; il chiamante vieta file nel repo oltre al rapporto) — **not persisted**.

## Outside Voice

Preflight: `codex_reviews` non impostato (non disabilitato), `codex` non installato → `CODEX_MODE: not_installed`.
Native fallback: richiede il tipo di agente Plan, TaskStop e i compiti in sottofondo; **questa sessione non offre lo
strumento Agent**. "Outside voice unavailable: codex not_installed; Plan agent type not offered. Fix: install Codex or
run where the Agent tool is offered. Continuing to planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)"
Registrato con `gstack-review-log` come `unavailable`. **Per la regola del CLAUDE.md il revisore esterno (un'altra
istanza di Claude con solo i file e la domanda) va lanciato dal chiamante:** questo rapporto non lo sostituisce.

## TODOS.md

Nessun `TODOS.md`; nessun TODO proposto (tutte le correzioni sono testo e conti: T1-T5).

## Decision ledger

Modo non interattivo: ogni domanda preparata con la raccomandazione e decisa così, **"deciso da Claude, da rivedere"**.
Per ogni D: A) correggere come scritto nel rilievo; B) lasciare il testo; raccomandazione A perché il rilievo ha la
prova. Griglia: una riga per scelta indipendente, valore attuale = testo di `24fb692`.

| ID | Rilievo | Plan baseline | Scelta | Accepted scope |
| --- | --- | --- | --- | --- |
| D1 | G3-R1 BASSO | riga Parte 1 spezzata | A (deciso da Claude, da rivedere) | unire le righe |
| D2 | G3-R2 BASSO | piano B nel tetto della fase 3 | A: riserva (deciso da Claude, da rivedere) | voce in `costi_v4.py` + awk, o condizione scritta |
| D3 | G3-R3 BASSO | padrone del modello "fase 2" | A | padrone dopo la fase 2 scritto |
| D4 | G3-R4 BASSO | fase 2, r. 117, tabella 3 senza lavori nuovi | A | righe di rimando |
| D5 | G3-R5 BASSO | conto solo di G1-K2, in riga | A | frase sul cammino critico e programma |

Approval readiness: PASS (D1-D5, risposte: decisioni automatiche autorizzate dal chiamante, "deciso da Claude, da
rivedere"; nessuna correzione applicata in questo passo).

## Unresolved decisions

Nessuna di questa revisione (tutte decise da Claude, da rivedere). Restano 14 decisioni aperte della CEO review di
STIMA (registro gstack), non di questo bersaglio.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY` sotto), 2 unverified premises
- Architecture Review: 2 issues found (G3-R3, G3-R4, BASSI)
- Code Quality Review: 3 issues found (G3-R1, G3-R2, G3-R5, BASSI)
- Test Review: diagram produced, 2 gaps identified (dichiarati nel piano, nessun rilievo)
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (not installed; Plan agent type not offered) — revisore esterno da lanciare dal chiamante
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: N/A (nessuna risposta con punteggio di completezza)

**In breve: 0 CRITICI, 0 ALTI, 0 MEDI, 5 BASSI (G3-R1..R5). Esito per la regola del CLAUDE.md: PULITO (zero critici
o alti provati); i 5 bassi vanno corretti o scritti con il motivo, e la correzione ripassa da un revisore nuovo.** Del
giro 2: G2-R1, R2, R5, R6, R9 corretti; G2-R3, R4, R7 a metà (resti in G3-R5, R3, R4); G2-R8 corretto con una strada
che nel caso peggiore supera il tetto (G3-R2). Dei 5 rilievi del revisore esterno: l'alto e il basso corretti, i tre
medi corretti nel punto sollevato (resti bassi in G3-R3 e G3-R5). ISA, costi della sezione 7, regola dei contratti e
velocità: niente rotto.

`gstack-plan-reality check --phase eng` su questo file: `PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=2 verdict=complete`.
Review log: `plan-eng-review` issues_open (5 issues, 0 critical gaps), `codex-plan-review` unavailable, commit `24fb692`.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | issues_open (su STIMA, non su questo diff) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | codex via `/plan-eng-review` | Independent 2nd opinion | 4 | unavailable | codex not_installed; Plan agent type not offered |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 | ISSUES OPEN | 5 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not installed; Plan agent type not offered); nessun reperto.
  Il revisore esterno del CLAUDE.md va lanciato dal chiamante.
- **VERDICT:** nessuna revisione CLEAR per gstack (5 rilievi BASSI aperti); eng review required. Per la regola del
  CLAUDE.md: 0 critici e 0 alti, quindi pulito con 5 bassi da correggere o motivare.

**UNRESOLVED DECISIONS:**
- nessuna di questa revisione (D1-D5 decise da Claude, da rivedere)
- + 14 unresolved from prior reviews
