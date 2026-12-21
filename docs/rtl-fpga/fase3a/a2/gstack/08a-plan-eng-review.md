# A2, piano v8: `plan-eng-review` del giro 8 (revisore indipendente, 21/12/2026)

Bersaglio fisso: `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` (v8, commit 9572a363) e il codice che lo fa:
`lab/rtl-fpga/fase3a/a2/` (verdetto.py, impacchetta.py, uguali.py, misura.py, corse.sh, righe.py e le loro prove) e
`lab/rtl-fpga/fase3a/conto/otto.py` (`--matrice`). Diff del piano: `git diff 75725ed0 9572a363 -- PIANO-A2.md`.
Revisore: un'altra istanza di Claude, che ha ricevuto i file e la domanda. Non ho letto `gstack/08*.md`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti, file in `/tmp/a2-rev8a/`):**
  - `bash a2/prova_verdetto.sh` → `PROVA VERDETTO: OK`, uscita 0, 1 min 24 s;
  - `bash a2/prova_righe.sh` → `PROVA RIGHE: OK`; `bash conto/prova_otto.sh` → `PROVA OTTO: OK`;
    `python3 -I a2/prova_impacchetta.py` (caso a mano, senza il 64 core) → `PROVA IMPACCHETTA: OK`, 15 mutanti presi;
  - la regola dei punti 1-6, riscritta da me dal piano con frazioni esatte (`diff_regola.py`), contro `verdetto.py`
    lanciato come scatola chiusa su 3.000 ingressi a caso con molte parità: **0 differenze** (184 "A2 tiene");
  - il modello "per caso" riscritto da me in numpy dal testo del piano (`mio_caso.py`, 1-2 milioni di prove), sugli
    stessi rumori dei casi di prova, più un caso nuovo (`dop.txt`) lanciato sul programma vero;
  - 1 mio mutante di `verdetto.py` contro la prova vera (`mx/`);
  - `otto.py --matrice` sulla prima misura finita (`risultati/a2-misura/oggi-k96-a-a0.txt`, solo letta);
  - le righe di `compila_fpga.py` citate (236-241, 279-288) e `dividi_fpga(... seme=1, ... fissa=None)` r. 58;
  - il confronto fra `oggi-k96-a-a0.txt` e `fase2/risultati/a2-contatori-k96.txt`;
  - i rilievi dei rapporti 07a, 07b, 07c, uno per uno (sez. 1).
- **NON verificato:**
  - i numeri veri dei passi 4-5 (le 22 compilazioni sono in corso: non ho lanciato `misura.py`, `corse.sh` né
    `compila_fpga`, e non ho toccato `/tmp/a2/`); quindi non so quanto valgono davvero sa e sb;
  - `prova_impacchetta.py` sul 64 core (ci vuole il FNX-IR in `/tmp/a2/`); ho letto il risultato salvato
    `risultati/a2-uguali-64core.txt` (`UGUALI: OK`, 140 registri nuovi);
  - k 80; i tempi del piano oltre a una compilazione (1.028 s);
  - le parti di piano B (B2-B4) oltre alla lettura del testo;
  - nessun revisore esterno lanciato da me: qui non c'è lo strumento Agent (sez. "Come ho seguito la skill").

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 2.**

- **BASSO 1:** il piano (r. 99-100) dice "Il tempo per ciclo si stampa soltanto", ma nessun programma lo stampa.
- **BASSO 2:** un mutante del modello "per caso" (A2 (b) con il rumore d'ordine di oggi invece di quello di A2)
  passa la prova: il caso 20 ha la tolleranza 16,0-17,5 e il mutante dà 17,38 %. Effetto al più 0,7 punti.

Risposte alle tre domande:
1. **Sì**, tutti i rilievi del giro 7 sono chiusi (sez. 1, con la prova per ognuno).
2. **No** errori seri nuovi. Due bassi (sopra). Piano e codice sono d'accordo su regole, passi, nomi dei file,
   chiamate e controlli.
3. **Sì**, il modello è coerente e i numeri tornano. Il mio programma dà 5,24 %, 9,60 % e 16,72 %; il programma
   stampa 5,19 %, 9,65 % e 16,61 %. Le differenze stanno dentro l'errore delle 100.000 prove (circa 0,07-0,12
   punti). Il "17-23 %" del piano torna: 16,7-23,5 % (sez. 3).

## 1. I rilievi del giro 7 sono chiusi?

| Rilievo | Chiuso? | Prova |
| --- | --- | --- |
| 07a MEDIO 1 / 07b MEDIO 1 / 07c R3 ("circa 18 %" senza rumore d'ordine) | **sì** | `verdetto.py` r. 155-188: un rumore d'ordine per circuito (`sa` di oggi da oggi (a), `sn` di A2 da A2 (a)). Il piano (r. 136-139) e il docstring (r. 29-31) dicono 17-23 %. Il caso 20 della prova (`asim.txt`): `16.61 %` con l'avviso solo per oggi. Il mio programma: 16,72 % (sez. 3) |
| 07a BASSO 1 (mutanti di `uguali.py`: uscite, operazione/larghezza, `reg` non contatori) | **sì** | piano r. 193-195; `prova_impacchetta.py` r. 134-142; uscita: `preso (uscita su un altro nodo)`, `preso (operazione di un nodo cambiata)`, `preso (larghezza di un nodo cambiata)`, `preso (larghezza di un registro normale cambiata)`, `preso (valore iniziale di un registro normale cambiato)`, `preso (registro normale diventato interno)` |
| 07a BASSO 2 (chi passa matrice e VCPL a `otto.py` e poi a `verdetto.py`) | **sì** | piano r. 158 e 207-208; `misura.py` r. 192-207 scrive `vcpl`, `vcpl_senza_sposta`, `coppie_da_<o>`; `righe.py` chiama `otto.py --matrice` e si ferma se manca una corsa, se l'intestazione è diversa o se c'è `ATTENZIONE`; `prova_righe.sh` → `PROVA RIGHE: OK` |
| 07b MEDIO 2 (chi stampa 375 MHz, senza spostamento, lr10) | **sì** | piano r. 105-108 e 131-132: li stampa `otto.py`, non `verdetto.py`. Prova: `otto.py --matrice oggi-k96-a-a0.txt` stampa `250 MHz 1.22-1.47, 375 MHz 1.84-2.21` (con spostamento), `senza spostamento (VCPL 5376)` e le righe `lr10 questa compilazione` |
| 07b BASSO 1 (controlli dell'ingresso senza prova: N11, N31, N23, N35) | **sì** | prova casi 22-23; mutanti M38, M38b, M39, M40, M14e tutti `PRESO` in `risultati/a2-mutanti-verdetto.txt` |
| 07b BASSO 2 (ripetibilità e precisione del "per caso") | **sì** | caso 18: due corse uguali e i valori esatti `5.19 %`, `9.65 %`; M17g (1.000 prove) e M17h (senza seme) `PRESO` |
| 07b BASSO 3 (µs scritti al posto di ns) | **sì** | `verdetto.py` r. 100-101 (`TX_MIN_NS = 1000`); mia prova: t_x leggero 999 o 900 → `t_x sotto 1000 ns ... unità sbagliata?`. Con la matrice vera il `lo` di oggi è 5.727,7 ns e non può scendere sotto 2 L_r = 2.304 ns (`otto.py` r. 170), quindi il limite non ferma un numero vero |
| 07b BASSO 4 (avviso anche per A2 (b)) | **sì** | `verdetto.py` r. 210-213 guarda solo `(c, 'a')`; caso 21 (`bug.txt`, A2 (b) con 3 VCPL uguali → nessun avviso) |
| 07b BASSO 5 / 07c R4 (non UTF-8, VCPL subnormale) | **sì** | r. 58, 79 (`UnicodeDecodeError`), r. 118-119 (margine non finito); caso 23; mia prova con VCPL `1e-320` → `margine non finito (VCPL troppo piccolo?)`, uscita 2 |
| 07c R1 (mutanti senza prova del programma vero) | **sì** | `mutanti_verdetto.py` r. 88-92; il file dei risultati comincia con `programma vero: PROVA VERDETTO: OK` |
| 07c R2 (X1 `abs`, X2 avviso sempre, X5 k sconosciuto) | **sì** | casi 19, 21, 23; mutanti M17f, M36b, M38b `PRESO` |
| 07a aperto 1 (a0 = oggi (b) con il seme 1) | **confermato per k 96** | `oggi-k96-a-a0.txt`: `vcpl_fpga 3909 3829 3794 5135 3873 3832 4522 3833` e righe `coppie_da_3`, `coppie_da_6` uguali a quelle della fase 2 (`a2-contatori-k96.txt` r. 4-13, divisione di serie con seme 1: 3909 … 5376 … 3833; la FPGA 3 è 5376 prima dello spostamento, `spostate 3:5376->tenuto`). Per k 80 non c'è ancora il dato |
| 07a aperto 2 (il numero stampato balla con 3 valori) | **resta aperto** (non è un errore, è STIMATO) | rifatto con un rumore per circuito (sez. 3, punto 4) |
| 07a aperto 3 ("26 casi") | **sì** | piano r. 24: "23 gruppi di casi a mano"; la prova ha i gruppi 1-23 |
| 07a aperto 4 ("Il tempo per ciclo si stampa soltanto") | **no** | ora è provato: BASSO 1 |
| 07b aperto 1 (minimo p² per i due k) | **regge nel modello** | sez. 3, punto 3 |
| 07b aperto 2 (5-7 h di macchina) | **non contraddetto** | una compilazione finita: 1.028 s, picco 6.276 MiB |
| 07c aperti (`nullo.py` citato, `subprocess.run` senza tempo massimo) | restano, non sono errori | `verdetto.py` r. 167 cita ancora `nullo.py` (non nel repo); nessuno dei 62 mutanti si blocca |

## 2. Errori nuovi

### BASSO 1 — "Il tempo per ciclo si stampa soltanto": nessun programma lo stampa

**Dove.** Piano r. 99-100: "Il tempo per ciclo si stampa soltanto". Il passo 5 (r. 158) dà a `otto.py` le stampe
"solo da guardare" (375 MHz, senza spostamento, lr10), ma non il tempo per ciclo (VCPL al clock più t_x).

**Prova.** `grep -rn "tempo per ciclo" lab/rtl-fpga/fase3a/a2/*.py lab/rtl-fpga/fase3a/conto/otto.py
lab/rtl-fpga/fase3a/conto/otto.awk` trova solo il docstring di `otto.py` r. 2, dove "tempo per ciclo" vuol dire t_x.
L'uscita di `otto.py --matrice oggi-k96-a-a0.txt` (sopra) non ha nessuna riga con VCPL / clock + t_x. Era l'aperto 4
del 07a; ora il codice è tutto scritto, quindi la frase è sbagliata, non "da fare".

**Perché BASSO.** Il verdetto non lo usa (si decide con i margini, r. 98-100), e il numero si fa a mano da VCPL e t_x.

**Come si sistema (una delle due).** Togliere la frase, o far stampare a `otto.py --matrice` la riga
`tempo per ciclo = VCPL / 250 MHz + t_x` per `lo` e `hi`.

### BASSO 2 — La prova non controlla che A2 (b) usi il rumore d'ordine di A2

**Dove.** Piano r. 133-139: "Usa i rumori presi dai dati: quello dell'ordine dei registri di ogni circuito"; codice
`verdetto.py` r. 185: `a2b = [mg(r.gauss(0, sb) + r.gauss(0, sn)) for _ in range(3)]`.

**Prova.** Mutante `r.gauss(0, sn)` → `r.gauss(0, sa)` in quella riga (A2 (b) con il rumore d'ordine di oggi),
copia in `/tmp/a2-rev8a/mx/`:
```
$ bash mx/fase3a/a2/prova_verdetto.sh            → PROVA VERDETTO: OK
$ python3 -I mx/fase3a/a2/verdetto.py asim.txt d.txt → "passa" per caso ...: 17.38 %   (vero: 16.61 %)
```
Il caso 20 accetta 16,0-17,5. Il mutante non è fra i 62 di `mutanti_verdetto.py`. Effetto con il mio programma
(`x2.py`, 1 milione di prove):

| sa oggi, sa A2, sb | giusto | mutante |
| --- | --- | --- |
| 0, 0,02, 0,02 | 16,70 % | 17,39 % |
| 0,005, 0,04, 0,02 | 13,53 % | 13,18 % |
| 0,01, 0,04, 0,04 | 11,44 % | 11,57 % |
| 0, 0,04, 0,01 | 18,47 % | 18,61 % |

**Perché BASSO.** Il verdetto non cambia, e il numero cambia al più di 0,7 punti, meno di quanto balla la stima
(sez. 3, punto 4).

**Come si sistema.** Nel caso 20 stringere la tolleranza (per esempio 16,2-17,1) o fissare il valore a 2 decimali
come nel caso 18 (`16.61 %`), e aggiungere il mutante a `mutanti_verdetto.py`.

## 3. Il modello "per caso" con un rumore d'ordine per circuito: è giusto? i numeri tornano?

Il mio programma (`/tmp/a2-rev8a/mio_caso.py`) è scritto dal testo del piano (sez. 3, r. 133-139), non dal codice:
oggi (a) = q1 + e (3 volte, e con la deviazione di oggi); oggi (b) = a0 e due divisioni nuove; A2 (a) = q1 + e' (e'
con la deviazione di A2); A2 (b) = tre divisioni nuove + e'; scelta di oggi e "passa" come nella regola.

1. **I numeri del piano tornano** (2 milioni di prove; il programma ne fa 100.000, errore circa 0,07-0,12 punti):

   | Caso (rumori come li stima il programma) | piano / programma | mio |
   | --- | --- | --- |
   | sb0: sa 0,02 tutti e due, sb 0 | 5,19 % | 5,24 % |
   | sb4: sa 0,02, sb 0,08004 | 9,65 % | 9,60 % |
   | asim: sa oggi 0, sa A2 0,02, sb 0,02 | 16,61 % | 16,72 % |
   | sa 0 tutti e due, sb 0,02 | (07b: 10,0 %) | 10,02 % (a mano 1/10) |
   | dop: sa oggi 0,02, sa A2 0,04, sb 0 (caso nuovo, programma vero) | 8,32 % | 8,45 % |

2. **Il "17-23 %" del piano (r. 138) torna.** Oggi (a) senza rumore d'ordine e A2 (a) con rumore: al variare di
   sb / sa A2 da 0 a 100 il numero va da 23,49 % a 16,73 % (minimo a sb = sa A2) e poi risale a 17,2 %. Non scende
   verso il 10 %, perché con sb grande A2 (a) resta sulla divisione di oggi (a) con il suo rumore, e 3 valori sopra
   un punto fisso capitano circa 1 volta su 8. Con lo stesso rumore nei due circuiti: 5,25 % (sb 0), 6,50 % (sb = sa),
   9,54 % (sb = 4 sa), 10,95 % (8 sa), 12,72 % (100 sa): "dal 5 % circa al 10 % circa" del piano (r. 136-137) vale
   fino a sb = 4 sa, come dice il piano.
3. **"Fra il quadrato del numero e il numero stesso" per i due k (r. 140-141) regge nel modello.** Due k con le
   stesse divisioni e un rumore d'ordine nuovo per ogni k (p80, p96, tutti e due, p²): (sa 1, sb 0) 5,25 / 5,25 /
   0,29 / 0,28 %; (sa 1, sb 4) 9,54 / 9,58 / 4,60 / 0,91 %; (sa oggi 0, sa A2 1, sb 1) 16,73 / 16,70 / 5,67 / 2,79 %;
   (sa 1, sb 1) 6,50 / 6,55 / 0,90 / 0,43 %. Sempre fra p² e p. Con il rumore d'ordine uguale nei due k il numero
   per il verdetto è p, che è il massimo del piano.
4. **Con un rumore per circuito il numero stampato balla un po' di più, ma la mediana è prudente** (`stima8.py`:
   300 insiemi di dati simulati, rumori stimati da 3 valori come fa `rumori`):

   | vero (sa oggi = sa A2 = 1) | vero | stampato, 10° / 50° / 90° percentile | 2 punti o più sotto il vero |
   | --- | --- | --- | --- |
   | sb 0 | 5,23 % | 4,6 / 6,4 / 10,6 % | 0 % |
   | sb 1 | 6,49 % | 4,6 / 7,2 / 11,2 % | 4 % |
   | sb 4 | 9,61 % | 7,2 / 10,0 / 12,7 % | 13 % |

   Prima (un solo sa, 07a) il 10° percentile con sb 0 era 5,3 %; ora può scendere sotto il 5,2 %, quando la stima di
   sa A2 viene più bassa di quella di oggi. Il piano lo scrive STIMATO; non lo conto come errore (aperto 2).
5. **Perché il modello è giusto nella forma.** A2 (a) sulla stessa q1 di oggi (a): con la divisione fissata la matrice
   è la stessa, cambia solo il VCPL. a0 in comune fra oggi (a) e oggi (b): confermato per k 96 (sez. 1). sb² =
   dev(b)² − sa oggi², mai sotto 0: in oggi (b) le tre q sono diverse e il rumore d'ordine è quello di oggi. Leggero
   uguale al pesante dà un massimo (07a e 07b lo hanno già mostrato).

## Confermati (provati giusti)

1. Le prove passano: verdetto (1 min 24 s), righe, otto, impacchetta (caso a mano). Il 64 core: `UGUALI: OK`,
   140 registri nuovi, 1.548.772 nodi abbinati, 20 semi × 20 cicli (`risultati/a2-uguali-64core.txt`, letto).
2. La regola dei punti 1-6: 0 differenze su 3.000 ingressi contro la mia riscrittura a frazioni esatte.
3. Piano e codice d'accordo:
   - sez. 2 contro `impacchetta.py`: nomi `count_pacco_<n>`, bit j = contatore 16 n + j nella lista dei soli 1 bit,
     indici controllati anche sui larghi, `concat` con il bit alto per primo, `extract` per ogni lettura, i 4 controlli
     che fermano (casi in `prova_impacchetta.py`, tutti `si ferma`);
   - sez. 4 passo 3 contro `uguali.py`: corrispondenza dalla regola dei nomi, mappa unica vecchio → nuovo dalle radici,
     dichiarazioni per nome, stati con 1 al posto s mod 16, registri da `Interprete.R`;
   - sez. 3 e passo 4 contro `misura.py`: a1/a2 con seme 1/2 e nomi cambiati (contatori in oggi, registri nuovi in
     A2), padrone dei registri nuovi dalla divisione di oggi con l'arresto se due padroni, `anticipa/<id>` per ordine,
     (b) fatta una volta per seme e circuito e riusata all'altro k, `oggi b s1` rifiutato, VCPL senza spostamento
     da `vcpl_prima`;
   - passo 5 contro `otto.py --matrice`: blocchi da 64 B per coppia, scrittore = riga più pesante, lettore più carico
     = colonna più pesante, lettore medio = media delle 8 colonne, `lo` con una L_r, K 1,0, ΔS 0; `hi` con due L_r,
     K 1,5, ΔS 404 ns (r. 170-171);
   - 22 corse in `corse.sh` (11 per k) = 24 − 2, come il piano r. 214-220.
4. I numeri della sez. 2 rifatti: 2.539 − 2.048 + 128 = 619; 631 − 194 + 14 = 451; 34.865 − 7 × 1.920 − 7 × 180 =
   20.165; FPGA 3 con A2: 625 × 2 = 1.250 B → 1.280 B per coppia × 7 = 8.960 B. Istruzioni: (2.048 × 2 + 128 × 30)
   / 263.269 = 3,0 % nella FPGA 3; 2.240 × 2 / circa 275.000 = 1,6 % nelle altre.
5. La prima misura vera (`oggi-k96-a-a0.txt`) conferma il piano: 34.865 parole, VCPL 5.135 con lo spostamento e
   5.376 senza, lettore più carico 9.792 B, t_x `lo` 5.727,7 ns e `hi` 10.822,5 ns (gli stessi del caso 4 della
   prova del verdetto).

## Aperti (non provati come errori)

1. **a0 = oggi (b) con il seme 1 a k 80.** Per k 96 i VCPL delle 8 FPGA e le coppie sono uguali alla fase 2. Lo
   decide `oggi-k80-a-a0.txt` contro `fase2/risultati/a2-contatori-k80.txt`.
2. **Quanto balla il numero "per caso"** con 3 valori per rumore (sez. 3, punto 4). Lo decide solo misurare il rumore
   su più compilazioni.
3. **A2 (a) parte?** `fissa_per` vuole una FPGA per ogni pozzo di A2 dopo `catene_mux`; se `catene_mux` fa registri
   con nomi nuovi in A2, `misura.py` si ferma con `pozzo ... senza FPGA`. Lo decide la corsa `A2-k96-a-a0`, in
   corso (il suo `.log` è vuoto). Se si ferma, si vede: `righe.py` non parte senza le 22 uscite.
4. **`corse.sh` va avanti dopo una corsa fallita** (r. 92), mentre il piano r. 185 dice "ci si ferma". Quella frase
   sta nel passo 3, quindi non è chiaro che valga per le corse del passo 4; il danno è solo tempo di macchina.

## Come ho seguito la skill

- Strumento Skill `gstack`: il router porta a `plan-eng-review`. Ho letto `plan-eng-review/SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` (tutto, 1.788 righe) e `sections/checklist.md`.
- Scope gate: bersaglio nominato dal compito (un percorso), quindi nessuna domanda: B, il piano
  `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` v8. File del rapporto: quello chiesto dal compito (questo).
- `gstack-skill-start` (SESSION_ID 408-1797893271-82b54bdd): proponeva l'aggiornamento (1.111.7.0 → 1.113.1.0) e la
  domanda sulla telemetria. Non ho aggiornato e ho lasciato la telemetria `off`: sono cambi alla macchina che non ho
  creato io (CLAUDE.md, Autorizzazione punto 4). Deciso da Claude, da rivedere.
- Preflight: brain non raggiungibile (`no cache available`); Aside non c'è (`NEEDS_ASIDE`). Nessuna ricerca web:
  il piano non porta librerie, servizi o modi di concorrenza nuovi. Design doc e piano CEO: nessuno. Offerta di
  `/office-hours`: saltata (sono un revisore con un compito fisso). Deciso da Claude, da rivedere.
- Learnings: 3 voci; `cross_project_learnings` non impostato: non l'ho cambiato (resta solo il progetto). Deciso da
  Claude, da rivedere. Applicata: "Prior learning applied: gate-diff-misses-italian-test-names (confidence 8/10,
  from 2026-12-21)" — le prove con nomi italiani le ho lette e lanciate a mano.
- Storia: `git log -- PIANO-A2.md` 9 commit (v1-v8); `git log --grep=revert` sui percorsi: nessuno.

### Step 0, Scope Challenge

- **A.** Cosa c'è già: il compilatore della fase 2 usato da fuori (`compila_fpga(..., divisione=callable)`,
  `dividi_fpga(fissa=...)`), `fnx.py`, `Interprete`, `otto.py`. Il minimo per il verdetto è già scritto. File del
  lavoro: albero, impacchetta, uguali, misura, corse, righe, verdetto, mutanti, 4 prove, otto.py/otto.awk,
  RISULTATI-A2.md: più di 8 file, 0 classi o servizi nuovi (solo due classi d'errore). TODOS.md: non c'è nel repo.
  Distribuzione: nessun artefatto da pubblicare.
- **B.** Il gate della complessità scatta (8+ file). Domanda di struttura `plan-eng-review-structure`: "Original
  arrangement" (il codice c'è già, una disposizione più piccola toglierebbe le prove) contro "Smaller arrangement".
  Scelto **Original arrangement**. Deciso da Claude, da rivedere. Nessun taglio. Registro: `feature answers: nessun
  taglio; structure: A (deciso da Claude, da rivedere); accepted scope: piano v8 com'è; pending remedies: D1, D2`.
- **C.** Nessun rilievo dello Step 0. Esito: **scope accepted as-is**.

Premesse (premise table):

| Premessa | Fonte | Esito |
| --- | --- | --- |
| a0 = oggi (b) seme 1 | `oggi-k96-a-a0.txt` contro `a2-contatori-k96.txt` r. 4-13 | sì per k 96; k 80 non verificato |
| 5,19 / 9,65 / 16,61 % | `verdetto.py` su sb0, sb4, asim; `mio_caso.py` | sì |
| 17-23 % | `mio_caso.py`: 16,73-23,49 % | sì |
| p² ≤ verdetto ≤ p | `mio_caso.py` due k | sì nel modello |
| lettore più carico 9.792 B | `otto.py --matrice oggi-k96-a-a0.txt` | sì |
| 20.165 parole con A2 | conto a mano sez. "Confermati" 4 | sì (stima; misura in corso) |
| il tempo per ciclo si stampa | grep | no (BASSO 1) |
| 140 registri nuovi | `a2-uguali-64core.txt` | sì |

```
REALITY: premise-table finding 8 premesse, 1 sbagliata (BASSO 1), unverified=1 (a0 a k 80) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:99
REALITY: already-done pass origin/claude/agenti = HEAD 9572a363; nessun lavoro rifatto: passi 1-3 fatti e misurati (lab/rtl-fpga/fase3a/risultati/a2-uguali-64core.txt:2) lab/rtl-fpga/fase3a/risultati/a2-uguali-64core.txt:2
REALITY: surface-check pass otto.py --matrice (lab/rtl-fpga/fase3a/conto/otto.py:132), dividi_fpga(fissa=) (lab/rtl-fpga/fase2/compilatore/dividi_fpga.py:58), compila_fpga(divisione=callable) (lab/rtl-fpga/fase2/compilatore/compila_fpga.py:214), uguali.py --modo/--solo-struttura (lab/rtl-fpga/fase3a/a2/uguali.py:224) lab/rtl-fpga/fase3a/conto/otto.py:132
REALITY: binding-decisions pass gstack-decision-search vuoto; il piano non ha "Binding decisions"; regola "vale il programma" rispettata (lab/rtl-fpga/fase3a/a2/verdetto.py:2) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:115
REALITY: numbers finding numeri della sez. 2 e del per caso rifatti; tutti tornano; BASSO 2 sulla tolleranza del caso 20 lab/rtl-fpga/fase3a/a2/prova_verdetto.sh:157
REALITY: deferred-asks pass nessuna issue collegata; le richieste del giro 7 sono tutte dentro (sez. 1) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:24
REALITY: pr-count pass nessuna PR: lavoro sul ramo claude/agenti, nessun .gstack/ship-policy.json docs/rtl-fpga/fase3a/a2/PIANO-A2.md:250
```

### Sezione 1, Architettura

- `[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:99-100` — BASSO 1. Testo: "Il tempo per
  ciclo si stampa soltanto"; nessun programma lo stampa (grep sopra).
- Confini: la regola sta in un solo programma (`verdetto.py`), le stampe da guardare in `otto.py`, il passaggio in
  `righe.py`; il compilatore non si tocca (si avvolge `DF.dividi_fpga` dentro `misura.py`, r. 151-158, solo nel
  processo). Un guasto realistico per strada nuova: A2 (a) senza FPGA per un pozzo → `ErroreMisura`, uscita visibile
  (aperto 3); `.pkl` di (b) rotto → errore alla rilettura, visibile.
- Due forme (design-twice): il piano non aggiunge un modulo con una superficie che altro codice chiama (sono
  programmi a riga di comando, uno per passo). Saltato, come dice la skill.
- Dispositions: BASSO 1 → D1.

### Sezione 2, Qualità

- Nessun rilievo nuovo. Piccole cose già note e non errori: `verdetto.py` r. 167 cita `nullo.py`, che non è nel
  repo; `righe.py` r. 48 darebbe una traccia Python (uscita 1) se un file di misura non avesse `vcpl`, ma
  `corse.sh` r. 91-92 rinomina il file solo se `misura.py` finisce bene, quindi il caso non arriva.
- Dispositions: nessuna.

### Sezione 3, Prove

Quadro (codice e passi):

```
CODICE                                                       PASSI DEL PIANO
[+] a2/verdetto.py                                           [+] passo 3 (uguaglianza)
  ├── leggi(): campi, nomi, doppie, finiti, VCPL, tl<=tp       ├── [★★★ TESTED] caso a mano + 15 mutanti  prova_impacchetta.py
  │   └── [★★★ TESTED] casi 7, 17, 23; M13 M14* M20 M38-M42    ├── [★★★ TESTED] 6 casi che fermano impacchetta
  ├── margini() / campo / giudizio / scegli / passa            ├── [★★  TESTED] 64 core: struttura + 20x20  a2-uguali-64core.txt
  │   └── [★★★ TESTED] casi 1-15; 62 mutanti; 3.000 a caso     └── [★★  TESTED] misura: due padroni  prova_impacchetta.py:180
  ├── rumori() / per_caso()                                  [+] passo 4-5 (misura -> righe -> verdetto)
  │   ├── [★★★ TESTED] sb0, sb4, sbneg, asim, seme, prove      ├── [★★  TESTED] righe: 22 finte, manca, intestazione, ATTENZIONE
  │   └── [GAP]        A2 (b) con il rumore di A2 (BASSO 2)    ├── [★★★ TESTED] otto --matrice: caso a mano, python = awk, riga mancante
  └── avviso                                                   └── [GAP]        a0 = oggi (b) s1 a k 80 (aperto 1, dato in arrivo)
      └── [★★★ TESTED] casi 8, 20, 21
COPERTURA: 13 strade, 11 con prova buona, 1 buco nel programma (BASSO 2), 1 in attesa del dato (aperto 1)
```

Framework: nessuno di quelli che la skill conosce; le prove sono script `bash` e `python3` (lanciati a mano).

- `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3a/a2/prova_verdetto.sh:157` — BASSO 2. Testo:
  `percaso $T/asim.txt 16.0 17.5`; il mutante di r. 185 dà 17,38 e passa.
- Prova da aggiungere (proposta, valore): `Value: protects=A2 (b) nel per caso usa il rumore d'ordine di A2;
  fails_when=r. 185 prende sa di oggi; why_new=tolleranza 16,0-17,5 troppo larga; seam=none; no_claim=giustezza del
  modello`. Test plan salvato in
  `/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261221-230110.md`.
- Prove rese inutili: nessuna.
- Dispositions: BASSO 2 → D2.

### Sezione 4, Prestazioni

- Nessun rilievo. `per_caso` fa 100.000 prove in Python per k (la prova intera dura 84 s). `misura.py` gira una
  compilazione alla volta (picco 6.276 MiB su 15 GB). `uguali.py` in modo `tabella`: 9 min 6 s sul 64 core.

### Outside Voice

- `CODEX_MODE: not_installed` (`codex_reviews` non impostato, quindi attivo). Native fallback: qui non c'è lo
  strumento Agent (il tipo `Plan` non è offerto), quindi: "Outside voice unavailable: Plan agent type not offered.
  Fix: Claude Code con lo strumento Agent e i compiti in background. Continuing to planning decisions and Approval
  readiness. (OUTSIDE_VOICE_UNAVAILABLE)". Per la regola di CLAUDE.md il revisore esterno lo lancia chi mi ha dato
  il compito, come nei giri prima (07b). Nessuna tensione fra modelli da riportare.

## Decision ledger

| ID | Rilievo | Scelta | Stato |
| --- | --- | --- | --- |
| D1 | BASSO 1 (piano r. 99-100) | A) togliere la frase "Il tempo per ciclo si stampa soltanto" (meno lavoro; il verdetto non lo usa). B) far stampare a `otto.py --matrice` il tempo per ciclo per `lo` e `hi`, con un caso in `prova_otto.sh`. Raccomandato A, perché il piano decide con i margini e una stampa in più vuole anche la sua prova | approvato A (deciso da Claude, da rivedere) |
| D2 | BASSO 2 (`prova_verdetto.sh` r. 157) | A) caso 20 con il valore a 2 decimali (`16.61 %`, come il caso 18) e il mutante in `mutanti_verdetto.py`. B) lasciare com'è. Raccomandato A: due righe, e la prova poi prende chi rompe il rumore di A2 in A2 (b) | approvato A (deciso da Claude, da rivedere) |

Approval readiness: PASS (D1 A, D2 A: decisioni di Claude, da rivedere; nessun caso 1-5 di "Autorizzazione").

## Uscite richieste

- **NOT in scope:** misurare il rumore su più di 3 compilazioni (aperto 2: costa ore di macchina, il piano lo
  scrive STIMATO); B2-B4 (piano B, solo se il verdetto dice piano B); mettere A2 nel compilatore vero (thread del
  compilatore, piano sez. 6).
- **What already exists:** `compila_fpga` e `dividi_fpga` della fase 2 usati da fuori; `fnx.py` e `Interprete`
  della fase 1; `otto.py`/`otto.awk` della fase 3a con l'opzione `--matrice`; nessun codice condiviso nuovo da
  estrarre (le due regole dei nomi in `impacchetta.py` e `uguali.py` sono doppie apposta: la prova non deve usare
  l'uscita del programma che prova, piano r. 183-184).
- **Diagrammi:**
  ```
  rocket.fnx ─┬─────────────────────────────┐
              └─ impacchetta.py ─ A2.fnx ─┐  │
                 uguali.py (struttura+sim)│  │
  misura.py (x22, corse.sh) ◄─────────────┴──┘  ── divisione (a) fissata da div-oggi.pkl / (b) KaHyPar seme, riusata
      │  vcpl, vcpl_senza_sposta, coppie_da_0..7
      ▼
  righe.py ── otto.py --matrice ── TX_NS lo hi ──► ingresso.txt ──► verdetto.py ──► VERDETTO + "per caso"
                    └── (da guardare) 375 MHz, senza spostamento, lr10
  ```
- **Failure modes:** A2 (a) senza FPGA per un pozzo → `ErroreMisura`, visibile (aperto 3); una corsa che manca →
  `righe.py` uscita 2, visibile; µs al posto di ns → `verdetto.py` uscita 2; il conto delle parole di `misura.py`
  diverso da `parole_scambiate` → `ATTENZIONE` → `righe.py` si ferma. Nessun guasto senza prova, senza gestione e
  in silenzio: **0 critical gaps**.
- **Parallelizzazione:** Sequential implementation, no parallelization opportunity (le correzioni D1-D2 sono due
  righe in due file; le corse vanno una alla volta per la memoria).

## Implementation Tasks

- [ ] **T1 (P3, human: ~10 min / CC: ~2 min)** — piano — togliere "Il tempo per ciclo si stampa soltanto"
  - Surfaced by: Sezione 1 — BASSO 1, `PIANO-A2.md:99-100`
  - Files: `docs/rtl-fpga/fase3a/a2/PIANO-A2.md`
  - Verify: `grep -n "si stampa soltanto" docs/rtl-fpga/fase3a/a2/PIANO-A2.md` vuoto
- [ ] **T2 (P3, human: ~20 min / CC: ~5 min)** — prova del verdetto — caso 20 a 2 decimali e mutante A2 (b)
  - Surfaced by: Sezione 3 — BASSO 2, `prova_verdetto.sh:157`
  - Files: `lab/rtl-fpga/fase3a/a2/prova_verdetto.sh`, `lab/rtl-fpga/fase3a/a2/mutanti_verdetto.py`
  - Verify: `python3 -I a2/mutanti_verdetto.py 2` → `mutanti presi: 63 su 63`

_No new tasks from Sezione 2 e Sezione 4._ Il file JSONL dei compiti (`.gstack/tmp/` nel repo) non l'ho scritto:
il compito vieta di cambiare file del repo tranne il rapporto (not persisted).

## Unresolved decisions

Nessuna in questo rapporto (D1 e D2 decise da Claude, da rivedere).

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted, 1 unverified premise
- Architecture Review: 1 issue found (BASSO 1)
- Code Quality Review: 0 issues found
- Test Review: diagram produced, 1 gap identified (BASSO 2)
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed (TODOS.md non c'è; i due compiti sono T1-T2)
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (not installed; Plan agent type not offered)
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: 2/2

## Giri

- Giro 7 (07a, 07b, 07c): PULITO, con MEDIO 1 + BASSO 2 (07a), MEDIO 2 + BASSO 5 (07b), BASSO 4 (07c).
- Giro 8, questo rapporto (08a): **CRITICO 0, ALTO 0, MEDIO 0, BASSO 2 → PULITO.**

## Comandi

```
cd /home/claude/fenvix/lab/rtl-fpga/fase3a
bash a2/prova_verdetto.sh                     # PROVA VERDETTO: OK (1 min 24 s)
bash a2/prova_righe.sh; bash conto/prova_otto.sh; python3 -I a2/prova_impacchetta.py
python3 -I conto/otto.py risultati/corsa-21-12.txt risultati/taratura.txt --matrice risultati/a2-misura/oggi-k96-a-a0.txt
cd /tmp/a2-rev8a
python3 diff_regola.py                        # prove 3000, A2 tiene 184, diversi 0
python3 -I mio_caso.py                        # sez. 3, punti 1-3
python3 -I verdetto.py {asim,sb0,dop}.txt d.txt   # 16.61 %, 5.19 %, 8.32 %
bash mx/fase3a/a2/prova_verdetto.sh           # mutante A2 (b): PROVA VERDETTO: OK (BASSO 2)
python3 -I x2.py; python3 -I stima8.py        # BASSO 2 e sez. 3 punto 4
```

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`/codex`), plan-review | Independent 2nd opinion | 2 (giro 7, giro 8) | unavailable | nessuna (Codex non installato, Plan agent non offerto) |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 (giro 7 07a, giro 8 08a) | issues_open (PULITO per CLAUDE.md) | 2 issues, 0 critical gaps (BASSO 1, BASSO 2) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; native fallback senza strumento Agent).
  Il revisore esterno lo lancia chi ha dato il compito (CLAUDE.md).
- **VERDICT:** nessuna revisione CLEAR nel senso di gstack (2 rilievi bassi da sistemare); per `CLAUDE.md` PULITO,
  cioè 0 CRITICO e 0 ALTO. eng review required

NO UNRESOLVED DECISIONS
