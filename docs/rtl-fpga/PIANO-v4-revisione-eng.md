# Revisione tecnica (gstack `plan-eng-review`) del piano v4

15/12/2026 · Claude, sessione "spawned" (nessuna domanda all'utente). Target fisso: `docs/rtl-fpga/PIANO-v4.md`.
Non modifica il piano: è solo revisione. Ogni punto di approvazione è "deciso da Claude, da rivedere", tranne le
spese (regola "Autorizzazione" 1 di `CLAUDE.md`), che restano aperte per Mirko.

## Cosa ha verificato / cosa NON ha verificato

**Verificato (con comando, file o fonte):**
- I 4 programmi del piano girano e danno i numeri del piano: `python3 calendario.py` e `sh calendario_awk.sh` danno
  fine 86,5 g (12/03/2027), fase 4 a 72,5 g; `python3 costi_v4.py` e `sh costi_v4_awk.sh` danno 9,06 / 813,38 /
  3.265,30 € e 1.456,36 / 1.364,23 / 443,00 €. Uguali ai file `risultato_*.txt`.
- Il margine della quota (10 g) rifatto da me con un secondo modo (forza bruta con `calendario_awk.sh` su una copia
  di `lavori.csv`): Q = 24 g → fine 86,5; Q = 25 g → fine 87,5. Margine 10 g confermato **dentro il modello**.
- Le dipendenze di `lavori.csv` confrontate riga per riga con la tabella 3 del piano: coincidono.
- Sovrapposizioni dentro lo stesso thread: nessuna (script in sezione "Prove").
- Thread attivi insieme e vCPU della quota Standard per mezzo giorno (script in sezione "Prove").
- Licenze Vivado: pagina ufficiale AMD (tier gratuito BASIC senza Virtex UltraScale+).
- Costi per ore di sintesi 6 / 11 / 16 h, in Python e in awk (stesso risultato).
- Macchina: 4 core, 15 GB, 60 GB di disco liberi; flex, sbt, Verilator mancano; bison, m4, autoconf, g++ ci sono.

**NON verificato:**
- Le durate dei lavori (sono STIMATE nel piano; nessuna misura possibile prima di farli).
- Il tempo di risposta di AWS alla quota F2 e alla quota Standard (nessun dato pubblico oltre al caso re:Post).
- Che circt-verilog legga PicoRV32 e Rocket senza errori, e che Chipyard si installi in 2 g: richiedono download e
  lavoro di fase 1, non autorizzati in questa revisione.
- Che la simulazione della CL con il kit AWS richieda proprio il dispositivo XCVU47P installato in Vivado: è la
  conseguenza diretta del fatto verificato (il tier gratuito non ha Virtex UltraScale+), ma non l'ho provato
  installando Vivado.
- Se i crediti AWS coprono le F2 (non verificabile da qui).
- Revisore esterno (outside voice): **non eseguito** in questa sessione, vedi sezione "Outside voice".

## Avvio della skill (passi a mano dove gli script mancano)

- **Scope gate:** target nominato dall'utente (percorso esplicito) → eccezione 2, nessuna domanda.
- **Preamble** `gstack-skill-start`: script non installato (`~/.claude/skills/gstack/bin` non esiste). Modo
  degradato: SESSION_KIND trattato come `spawned` perché lo dice il compito; niente telemetria.
- **Brain context** `gstack-brain-cache`: script non installato. Contesto letto a mano: `CLAUDE.md`, `HANDOFF.md`,
  `PIANO-v3.md`, `STIMA-fasi-0-1.md`, `FASE0-crediti-quota.md`.
- **Aside**: non installato (`command -v aside` vuoto). Ricerca con WebSearch/WebFetch, query senza dati del progetto.
- **Design doc check** `gstack-slug`/`gstack-design-doc-find`: script non installati. A mano: nessun design doc o
  CEO plan per questo ramo; i documenti di contesto sono quelli sopra.
- **Prerequisite skill offer**: saltata (sessione spawned, come dice la skill).
- **Prior learnings** `gstack-learnings-search`: script non installato; nessun learning letto.
- **Retrospective**: `git log --oneline -- docs/rtl-fpga lab/rtl-fpga` → 8 commit, ultimo `8ada310` (fase 0);
  `git log --grep=revert` → nessun revert. `PIANO-v4.md` e `lab/rtl-fpga/piano-v4/` non ancora committati.
- **Report file**: quello chiesto dall'utente (questo file).

## Step 0. Scope Challenge

### A. Valutazione

- **Cosa esiste già:** fase 0 scritta (`FASE0-crediti-quota.md`), stima fasi 0-1, piano v3 con costi
  (`lab/rtl-fpga/script/costi_piano_eur.py`), listino (`lab/rtl-fpga/dati/listino-14-12/`). Nessun codice di
  fase 1 o successive: niente cartelle `lab/rtl-fpga/fase1..6`.
- **Cambiamento minimo:** il v4 cambia rispetto al v3 l'ordine (parallelo), aggiunge l'interprete FNX-IR,
  l'integrazione con la shell, la simulazione della CL, `installa.sh` e i thread separati.
- **Complessità:** il piano propone più di 8 file nuovi e più di 2 componenti nuovi (convertitore, interprete,
  divisore, compilatore, modello C++, core RTL, CL, runtime, riga di comando). Il gate B scatta.
- **Search check:** fatto per il punto più nuovo (simulazione della CL senza spesa): vedi rilievo R2.
- **TODOS.md:** non esiste nel repo.
- **Distribuzione:** il prodotto finale (fase 6) è riga di comando + azione CI; non in scope ora.

**Reality rows** (script `gstack-plan-reality` non installato: righe fatte a mano):

| Premessa del piano | Stato | Prova |
| --- | --- | --- |
| Quota Standard di default 5 vCPU | RIPORTATO dal piano, non riletto da me | PIANO-v4.md:138-139 |
| 64 vCPU Standard bastano ("la r7i gira da sola") | FALSO nel calendario | rilievo R4 |
| Simulazione della CL e del circuito 3a gratis | FALSO (tier gratuito Vivado) | rilievo R2 |
| Margine di 10 g sulla quota F2 | VERO nel modello, ma in contraddizione col motivo dell'anticipo 3a | rilievo R1 |
| Costo stimato = ore centrali | FALSO per la fase 3 (6 h = minimo del range 6-16) | rilievo R3 |
| Calendario e costi riproducibili | VERO | comandi sopra |
| FNX-IR v1 (M1, solo PicoRV32) basta per l'ISA | non verificato | PIANO-v4.md:53 |
| Quota F2 in 14 g | non verificato (nessun dato pubblicato) | lavori.csv:4 |
| Durate dei lavori | non verificato (STIMATO) | PIANO-v4.md:128 |
| Una macchina separata per thread | non verificato da me (lo dice il piano) | PIANO-v4.md:108 |

REALITY: premise-table finding 10 premesse, 3 false, unverified=4 PIANO-v4.md:27-30
REALITY: already-done pass nessun lavoro di fase 1+ già fatto (git status: v4 non committato, nessuna cartella faseN) PIANO-v4.md:171
REALITY: surface-check finding il tier gratuito di Vivado non supporta il dispositivo su cui il piano simula gratis PIANO-v4.md:256
REALITY: binding-decisions finding v3 chiedeva il sì di Mirco per "Account, chiavi, budget e quota F2"; il v4 elenca solo account e quota PIANO-v3.md:92 vs PIANO-v4.md:327-333
REALITY: numbers finding costo fase 3 al minimo del range e tetto superato al massimo lab/rtl-fpga/script/costi_piano_eur.py:17
REALITY: deferred-asks pass nessuna issue collegata PIANO-v4.md:1-3
REALITY: pr-count pass nessuna PR prevista: push diretti sul ramo claude/agenti PIANO-v4.md:107-109
PLAN_REALITY: script non installato; controllo a mano: 7/7 righe tier 1 presenti.

### B. Gate di complessità

- Tagli di funzioni: nessuno proposto (ogni fase serve al numero vero o al prodotto).
- Domanda di struttura `plan-eng-review-structure`: A) Original arrangement (8 thread, uno per fase, 3 contratti
  con padrone di fase) / B) Smaller arrangement (stessi lavori, ma i contratti FNX-IR/ISA/compilatore con un
  padrone che vive per tutto il progetto; vedi "Due forme"). Pending remedies non decisi qui: R1-R11.
  **Scelta: A, deciso da Claude, da rivedere** (B si valuta come rimedio di R5, non come taglio).
- Scope record: feature answers: nessun taglio; structure: A (deciso da Claude, da rivedere); accepted scope: piano
  v4 così com'è; pending remedies: R1-R11.

### C. Rilievi della Scope Challenge

I rilievi sono numerati R1-R11 e stanno nelle sezioni 1-4 sotto (nessun rilievo solo di scope).
Risultato: **scope accepted as-is**.

## Rilievi (in ordine di gravità)

Formato: voto per Mirko (CRITICO/ALTO/MEDIO/BASSO) · voto gstack · confidenza · file:riga · prova.

### R1. ALTO · [CRITICAL] (confidence 9/10) · lavori.csv:19 e PIANO-v4.md:29-30, 69-72, 95
**Il margine di 10 giorni sulla quota F2 esiste solo perché il programma degli scambi (F2.4) non aspetta la misura,
mentre il piano dice che la misura decide come si fa F2.4.**

- Il piano (righe 69-72): "Se è troppo lento, la fase 2 cambia strada (...). Saperlo al giorno 19 (...) evita fino a 7
  giorni di lavoro sul programma degli scambi fatto sull'ipotesi sbagliata." Quindi F2.4 usa l'uscita della 3a: per la
  regola della riga 47 è una dipendenza.
- `lavori.csv:19`: `F2.4,2,7,F2.3 F1.10,...` — non aspetta 3a.3. Calendario: 3a.3 finisce a 17,0, F2.4 parte a 17,0.
- Prova (copia di `lavori.csv` in `/tmp/rev4`, F2.4 dipende anche da 3a.3):
  `margine_attesa_quota_g,0.0,quota_entro_g,15.0,30/12/2026` (fine invariata 86,5).
  Con la quota a 19 g invece di 14: fine 91,5 g (17/03/2027), fase 4 a 77,5 g: **+5 g sulla fine**.
  Senza la dipendenza (piano com'è) e quota a 19 g: fine 86,5, ma F2.4 (17-24) si fa prima della misura (19-21+2),
  cioè proprio il caso che il piano dice di voler evitare.
- Conseguenza: una delle due frasi del piano è falsa. O la quota è sul cammino critico con margine 0 (stima 14 g senza
  fonti, caso pubblico lento), o l'anticipo della 3a non dà il beneficio promesso se la quota tarda anche di 1 g.
- Rimedio proposto: scegliere e scriverlo. Raccomandazione: F2.4 diviso in F2.4a (scambi tra core su 1 FPGA, non
  dipende dalla misura) e F2.4b (scambi tra FPGA, dopo 3a.3); dichiarare il margine reale della quota con il
  programma. **Deciso da Claude, da rivedere**; non applicato (il piano non si tocca qui).

### R2. ALTO · [CRITICAL] (confidence 7/10) · PIANO-v4.md:57, 231, 256; lavori.csv:23
**La simulazione "gratis" della CL e del circuito di misura non è gratis: il Vivado gratuito non supporta la VU47P.**

- Il piano: riga 57 "Fase 3a, parte gratis (circuito di misura in simulazione)"; riga 231 "parte gratis"; riga 256
  "Prima gratis (Vivado gratuito, se il disco basta)"; `lavori.csv:23` "(in simulazione 0 euro)".
- Fonte AMD, [opzioni di licenza Vivado](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vivado/vivado-licensing-options.html):
  il tier gratuito è BASIC ("Cost: $0"), copre "All 7 Series & low-end UltraScale / UltraScale+ devices"; nella
  tabella Virtex UltraScale+ non ha il segno per BASIC. [UG973, Device Availability by Subscription
  Tier](https://docs.amd.com/r/en-US/ug973-vivado-release-notes-install-license/Device-Availability-by-Subscription-Tier):
  Virtex UltraScale+, Virtex UltraScale+ HBM e 58G: BASIC "None". La VU47P (F2) è una Virtex UltraScale+ HBM.
- Il Vivado con licenza VU47P c'è solo nell'AMI AWS (FASE0-crediti-quota.md:190-194), cioè su una macchina EC2 a
  pagamento. Quindi 3a.1 (2 g) e F3.2-F3.3 (4 g) richiedono ore pagate, oppure un simulatore diverso senza i
  modelli della shell (non previsto).
- Il costo non è contato: `costi_piano_eur.py:17` per la 3a conta solo `2*1.5` h di m7i (sintesi) e 4 h di
  f2.48xlarge; la riserva v4 aggiunge solo 10 h (9,06 €) per F3.3. Ordine di grandezza (STIMATO da me, ipotesi 8 h
  di macchina per giorno di lavoro sui 6 g): 48 h × 0,8064 $ / 1,0855 × 1,22 = **43,50 €**, più una spesa al
  giorno 1, prima del "sì alla spesa della 3a verso il giorno 3" (riga 332) e prima che le protezioni di spesa
  (che sono dentro 3a.1) esistano.
- Limite della prova: non ho installato Vivado; il legame "simulare la CL richiede il dispositivo" è dedotto dal
  fatto che i modelli della shell e gli IP si generano per XCVU47P.
- Rimedio: è una spesa → **resta aperto per Mirko** (regola Autorizzazione 1); non deciso da Claude.

### R3. ALTO · [CRITICAL] (confidence 9/10) · lab/rtl-fpga/script/costi_piano_eur.py:17; PIANO-v4.md:128-129, 261
**Il costo della fase 3 usa 6 h per sintesi, il minimo del range che il piano stesso dà (6-16 h), e il tetto
bloccato della fase 3 non copre il massimo di quel range.**

- Piano riga 128-129: "tempi di sintesi della VU47P (6-16 ore l'una, STIMATO)". Piano v3 riga 76: "Costo stimato =
  ore centrali × prezzo". `costi_piano_eur.py:17`: `("m7i.4xlarge", 30*6 + 2*1.5)` (fase 4: `20*8`).
- Calcolo (Python e awk, stesso risultato), solo ore di istanza, IVA 22%, cambio 1,0855:
  - 6 h: fase 3 = 370,59 € (il numero del piano);
  - 11 h (centro del range): fase 3 = 506,53 €, fase 4 = 876,22 €: **+190,32 €** sulle fasi 3+4 rispetto al piano;
  - 16 h: fase 3 = **642,48 € > tetto 619,94 €** (riga 261), anche senza disco, IPv4 e S3 che il tetto dovrebbe
    coprire.
- Conseguenza: con sintesi lunghe le protezioni (budget AWS al 100%) fermano la fase 3 a metà delle 30 sintesi;
  il costo stimato 1.548,48 € è il caso ottimista, non quello centrale.
- Rimedio: rifare stima e tetto della fase 3 con le ore centrali e massime. È un cambio del tetto di spesa →
  **resta aperto per Mirko**.

### R4. MEDIO · [INFORMATIONAL] (confidence 9/10) · PIANO-v4.md:140-141; lavori.csv:31, 36
**La quota Standard chiesta (64 vCPU) non basta per il calendario del piano.**

- Piano riga 141: "4 m7i.4xlarge in parallelo nella fase 4 = 64; la r7i.8xlarge da 32 gira da sola".
- Calendario: F3.4 (30 sintesi in 3 m7i.4xlarge = 48 vCPU) giorni 33-47; F4.2 (r7i.8xlarge, 32 vCPU) giorni 43-45.
  Script: `Standard vCPU 43.25 80` ... `44.75 80` → 80 > 64. Le r7i e le m7i sono tutte nella quota "Standard".
- Prova che il rimedio è gratis: con F4.2 che aspetta F3.4 (copia di `lavori.csv`) F4.2 va a 47-49, F4.3 parte
  sempre a 56,5, fine 86,5 g invariata.
- Rimedio raccomandato: aggiungere la dipendenza F4.2 ← F3.4 (oppure chiedere 96 vCPU). **Deciso da Claude, da
  rivedere** (nessuna spesa, nessun giorno in più).

### R5. MEDIO · [INFORMATIONAL] (confidence 8/10) · PIANO-v4.md:110-113, 288, 64, 264-266, 279-281
**I contratti FNX-IR, ISA e il compilatore hanno come padrone il thread di una fase che finisce, ma fasi successive
devono cambiarli.**

- Riga 111-113: un solo padrone per contratto: FNX-IR = fase 1 (finisce giorno 12,5), ISA = fase 2 (finisce
  giorno 33), CL = fase 3. Riga 110: ogni fase scrive solo nelle sue cartelle.
- Fase 5 riga 288: "Primitive ($display, $finish, memorie da file) nel modello software" (giorni 43,5-50,5): per
  avere $display nel motore servono FNX-IR (fase 1), il compilatore e l'ISA (fase 2), il core (fase 3).
- Catene: fase 3 D "istruzioni in parte nella HBM" (riga 265) cambia ISA e compilatore; fase 4 E "si lavora sul
  compilatore" (riga 281). Il compilatore sta nelle cartelle della fase 2, il cui thread è finito.
- Il piano non dice chi modifica un contratto quando il thread padrone è chiuso. Red flag "split ownership".
- Rimedio raccomandato: scrivere che il padrone passa al thread che ne ha bisogno (con versione e avviso), oppure
  un thread "compilatore" che vive fino alla fase 6. **Deciso da Claude, da rivedere.**

### R6. MEDIO · [INFORMATIONAL] (confidence 8/10) · PIANO-v4.md:103-116, 117, 327-333; PIANO-v3.md:92
**Con i thread su macchine separate mancano il lavoro e il sì per le chiavi AWS (e per la release pubblica).**

- v3 riga 92: "Account, chiavi, budget e quota F2 chiedono il sì di Mirco." Il v4 (sezione 9, righe 327-333) chiede
  il sì solo per account e quote; `grep -i "chiav\|credenzial\|IAM\|secret" PIANO-v4.md` → nessun risultato.
- Il v4 introduce macchine separate per thread (riga 108, 115-116): i thread 3a, 3, 4, 5, 6 devono accendere
  macchine AWS, quindi ognuno ha bisogno di credenziali sulla sua macchina. Nessun lavoro le prevede, né dice come
  arrivano in modo sicuro (non nel repo).
- Riga 117: file grossi "allegati a una release GitHub". Il repo è pubblico da oggi (CLAUDE.md, regola del
  15/12/2026): la release è pubblica, e "rendere pubblico qualcosa" chiede il sì (CLAUDE.md, Autorizzazione 2).
- Rimedio: aggiungere alla sezione 9 "chiavi AWS (una per thread a pagamento, con permessi minimi), budget, release
  pubblica", e un lavoro di 0,5 g in fase 0. Creare chiavi è caso 2 → **resta aperto per Mirko**.

### R7. BASSO · [INFORMATIONAL] (confidence 9/10) · PIANO-v4.md:98-99
"Al massimo 3 thread (fasi 3, 4 e 5 tra il 28/01 e il 10/02/2027)": lo script dei thread attivi dà 3 thread solo nei
giorni 17-19 (fasi 2, 3, 3a: 02/01-03/01/2027) e 43-45 (fasi 3, 4, 5: 28/01-30/01/2027). Dal giorno 45 al 56,5 la
fase 4 non ha lavori. Il massimo (3) è giusto, il periodo no.

### R8. BASSO · [INFORMATIONAL] (confidence 9/10) · PIANO-v4.md:274; lavori.csv:36
"SoC grande compilato su r7i.8xlarge (60 h)" stimato 2 g: 60 h / 24 = 2,5 g di macchina accesa. F4.2 ha 11,5 g di
margine (finisce 45, F4.3 parte 56,5): nessun effetto sulla fine.

### R9. BASSO · [INFORMATIONAL] (confidence 9/10) · calendario_awk.sh:14-18; PIANO-v4.md:30
Il margine della quota e il cammino critico sono calcolati in un solo modo: `calendario_awk.sh` stampa solo
inizio/fine per thread, fine progetto e somma sequenziale. La regola di `CLAUDE.md` chiede un secondo modo per ogni
calcolo. Rifatto qui: margine 10 g confermato (Q 24 → 86,5; Q 25 → 87,5). In più il piano etichetta il margine
"MISURATO" (riga 30), ma deriva da durate STIMATE: l'etichetta giusta è STIMATO.

### R10. BASSO · [INFORMATIONAL] (confidence 8/10) · lavori.csv:10; PIANO-v4.md:47
Chipyard (F1.6, 2 g, sul cammino critico) aspetta M1 (F1.5) ma non ne usa l'uscita: contro la regola della riga 47.
Con F1.6 dopo i soli strumenti (F1.1), fine 85,5 g invece di 86,5 (-1 g; il cammino critico passa poi per l'ISA).
Inoltre la 3a è un thread nuovo (riga 103) ma non ha la riga "installazione" (lavori.csv:23-26) né la dipendenza
da `installa.sh` (F1.1): nessun effetto sulla fine (la 3a ha 10 g di margine).

### R11. BASSO · [INFORMATIONAL] (confidence 8/10) · PIANO-v4.md:16-18; calendario.py:37-43
"Fatto tutto in fila sarebbero 21,4 settimane (...) il parallelo fa risparmiare 9 settimane": la somma in fila
include 2,5 g di installazioni (F2.0, F3.0, F4.0, F5.0, F6.0) che esistono solo perché i thread sono separati.
Senza: (150 − 2,5) / 7 = 21,07 settimane; risparmio 21,07 − 12,36 = **8,7 settimane**, non 9.

## Sezione 1. Architettura

Rilievi: R1 (ALTO), R2 (ALTO), R4 (MEDIO), R5 (MEDIO), R6 (MEDIO).

Altri controlli senza rilievo:
- Dipendenze di `lavori.csv` = tabella 3 del piano, riga per riga.
- Nessun "parallelo impossibile" dentro un thread (nessuna sovrapposizione di lavori nello stesso thread).
- F quota: le macchine F non si sovrappongono (F3.5 f2.6xlarge 47-54; F4.4 f2.48xlarge 63,5-70,5; F5.3 72,5-79,5).
- Scambio via memoria host: misurato in 3a prima dei numeri finali (F2.7 ← 3a.4): corretto, salvo R1.

**Guasto realistico per ogni percorso nuovo:**
- Quota F2 tarda (Q > 14 g): gestito dalla catena B-F, ma con R1 il margine reale è 0 per lo scopo della 3a.
- Sintesi lente (16 h): non gestito, il tetto fase 3 viene superato (R3).
- Thread padrone chiuso quando serve cambiare un contratto: non gestito (R5).
- Macchina del thread cancellata: gestito (push dopo ogni passo, riga 107-109).
- Macchina AWS accesa senza protezioni: rischio in 3a.1 se la simulazione richiede EC2 (R2).

### Due forme (design-twice)

Il piano introduce confini nuovi (contratti FNX-IR, ISA, CL).
- **Forma A (piano):** padrone del contratto = thread della fase che lo crea; i thread finiscono con la fase.
- **Forma B:** padrone = componente: un thread "compilatore" (FNX-IR, ISA, compilatore, modello C++) che vive fino
  alla fase 6; un thread "hardware" (3a, core, CL, sintesi); un thread "runtime e prodotto" (runtime, testbench,
  riga di comando). Interfacce: `FNX-IR.md`, `ISA.md`, `CL.md` come ora.
- **Confronto:** B nasconde dietro un solo padrone ogni cambio di IR/ISA/compilatore (il caso di R5), con la stessa
  superficie (3 file di contratto). A è più semplice da aprire fase per fase. **Scelta: A con il rimedio di R5**
  (passaggio di padrone scritto), deciso da Claude, da rivedere.
- **Red flag:** 5 split ownership (R5); 8 hand-synced list: la tabella 3 e la tabella 4 del piano sono copiate a mano
  da `lavori.csv` e dall'uscita del programma (R7 mostra già una frase che non segue l'uscita). Rimedio: generare le
  tabelle dal programma. Gli altri 6 flag non si applicano a un piano senza codice.

Dispositions: R1 accettato (deciso da Claude, da rivedere); R2 pending (spesa: Mirko); R4 accettato (deciso da
Claude, da rivedere); R5 accettato (deciso da Claude, da rivedere); R6 pending (chiavi/pubblicazione: Mirko).

## Sezione 2. Qualità del codice (programmi del piano)

Rilievi: R9 (BASSO), R11 (BASSO), R8 (BASSO).

- `calendario.py`: visita ricorsiva corretta; date: `data()` usa `ceil(g)-1` per le fini e `data_inizio()` usa
  `floor(g)` per gli inizi: coerente (giorno 72,5 → 26/02/2027 verificato: 16/12 + 72 g).
- Passo all'indietro (margini): `tardi[i] = min(tardi[j] - durata[j])` sui successori, in ordine di fine
  decrescente: corretto per questo grafo (verificato con la forza bruta di R9).
- `costi_v4.py` / `costi_v4_awk.sh`: formule uguali a quelle di fase 0; nessun errore. Le costanti (1.548,48;
  3.256,24; 804,32) sono copiate a mano da v3 invece di essere lette da `costi_piano_eur.py`: due posti per lo
  stesso numero (non è un errore oggi).
- Nessun test automatico per i programmi; i "secondi modi" fanno da controllo.

Dispositions: R8, R9, R11 accettati come correzioni di testo (deciso da Claude, da rivedere).

## Sezione 3. Test

Framework: nessuno (nessun `## Testing` in CLAUDE.md, nessun file di test per `lab/rtl-fpga/`).
Il piano è un piano di lavoro: i "test" sono le prove di ogni fase. Mappa:

```
PERCORSI DEL PIANO                                   PROVA PREVISTA
[+] Fase 1
  ├── convertitore CIRCT → FNX-IR                    [★★ PREVISTO] hash = Verilator ogni ciclo (PicoRV32)
  ├── interprete FNX-IR                               [★★ PREVISTO] stesso hash, 3 chip
  └── divisore v0                                     [★★ PREVISTO] chip diviso = stesso risultato
[+] Fase 2
  ├── generatore + modello C++                        [★★ PREVISTO] = interprete / Verilator sui 3 chip
  └── programma scambi tra FPGA                       [GAP] dipende dalla misura 3a ma non la aspetta (R1)
[+] Fase 3a
  └── circuito di misura                              [GAP] simulazione "gratis" non possibile (R2)
[+] Fase 3
  ├── core RTL in Verilator                           [★★ PREVISTO]
  ├── CL con kit AWS                                  [GAP] stesso problema di R2
  └── 30 sintesi                                      [GAP] tetto non copre 16 h/sintesi (R3)
[+] Fase 4-6                                          [★★ PREVISTO] misura vs Verilator/GEM/Parendi; estraneo
[+] Programmi del piano
  ├── calendario: fine, thread                        [★★ DOPPIO] Python + awk
  ├── calendario: margini, cammino critico            [GAP] un solo modo (R9)
  └── costi                                           [★★ DOPPIO] Python + awk
COPERTURA: 9/13 percorsi con prova prevista | GAP: 4
```

Test da aggiungere al piano (proposte, non costruite):
- `lab/rtl-fpga/piano-v4/calendario_awk.sh`: aggiungere margine della quota e cammino critico.
  Value: protects=margine quota 10 g; fails_when=una dipendenza cambia e il margine cambia senza che il piano lo
  dica; why_new=oggi un solo modo; seam=none; no_claim=le durate restano stime.
- Controllo quota Standard nel calendario (somma vCPU per giorno ≤ quota chiesta).
  Value: protects=nessun lancio rifiutato da AWS; fails_when=due lavori a pagamento si sovrappongono oltre 64 vCPU;
  why_new=nessun controllo oggi (R4); seam=none; no_claim=tempi di AWS.

Test Plan Artifact: percorso `$GSTACK_STATE_ROOT/projects/...` non disponibile (script `gstack-paths` non
installato) → **non salvato**, contenuto qui sopra.

Dispositions: test di R9 e R4 accettati come proposte (deciso da Claude, da rivedere).

## Sezione 4. Prestazioni (tempo macchina)

- R3: ore di sintesi (scala: 30 sintesi × 6-16 h = 180-480 h m7i in fase 3).
- R8: 60 h di r7i in 2 g di calendario.
- F3.4: 30 sintesi × 16 h / 3 macchine = 160 h = 6,7 g per macchina, dentro i 14 g: nessun rilievo.
- F4.3: 20 × 16 h / 4 = 80 h = 3,3 g, dentro i 7 g: nessun rilievo.

Dispositions: vedi R3 (pending, Mirko) e R8 (accettato).

## Outside voice

`CODEX_MODE: not_installed` (`command -v codex` vuoto). Fallback nativo: richiede un sotto-agente "Plan" con
TaskStop e timer in background; in questa sessione lo strumento Agent non è offerto.
"Outside voice unavailable: Agent/Plan subagent non offerto in questa sessione spawned. Fix: lanciare un revisore
esterno (altra istanza di Claude, solo file e domanda) dalla sessione che ha chiamato questa revisione.
(OUTSIDE_VOICE_UNAVAILABLE)". Log `gstack-review-log`: script non installato, non salvato.
Per `CLAUDE.md` il giro non è finito finché un revisore esterno non lo rilegge.

## Decisioni finali

**TODOS.md:** non esiste; nessuna proposta (i rimedi stanno nel ledger).

## Decision ledger

| ID | Rilievo | Raccomandazione | Stato |
| --- | --- | --- | --- |
| R1 | margine quota vs anticipo 3a | dividere F2.4 (a: 1 FPGA; b: dopo 3a.3) e scrivere il margine reale | approved: deciso da Claude, da rivedere |
| R2 | simulazione non gratis | prezzare le ore EC2 di simulazione (3a.1, F3.2, F3.3) o trovare un'altra via gratuita; protezioni prima della prima macchina | pending: spesa, decide Mirko |
| R3 | ore sintesi e tetto fase 3 | ricalcolare stima (ore centrali) e tetto (ore massime) | pending: tetto di spesa, decide Mirko |
| R4 | quota Standard 80 > 64 | F4.2 dopo F3.4 (fine invariata) | approved: deciso da Claude, da rivedere |
| R5 | padrone dei contratti | regola di passaggio del padrone | approved: deciso da Claude, da rivedere |
| R6 | chiavi AWS e release pubblica | aggiungere a sezione 9 e fase 0 | pending: chiavi e pubblicazione, decide Mirko |
| R7-R11 | testo e programmi | correzioni di testo; margine nel secondo programma | approved: deciso da Claude, da rivedere |

Nessuna correzione è applicata al piano (compito: solo revisione).
Approval readiness: PASS per R1, R4, R5, R7-R11 (deciso da Claude, da rivedere); R2, R3, R6 restano aperti.

## NOT in scope

- Correggere il piano: il compito è solo revisione.
- Provare circt-verilog, Chipyard, Vivado: richiedono download/lavoro di fase 1 non autorizzati qui.
- Mercato, prezzi, concorrenti: restano del piano v3 (revisione CEO, non tecnica).

## Cosa esiste già

- `lab/rtl-fpga/script/costi_piano_eur.py` (costi v3, riusato dal v4), `lab/rtl-fpga/fase0/crediti.py`
  (crediti, stesse formule di `costi_v4.py`), `lab/rtl-fpga/script/tetti_fase2.py` (obiettivo 27,8 kHz).
- Il v4 riusa questi programmi invece di rifarli: corretto.

## Diagramma (dipendenze tra thread, giorni dal calendario)

```
F0 (0-1) ──> Q attesa quota (1-15) ─────────────┐
   └──> 3a.1-3a.2 (1-4) ───────────────────────> 3a.3 misura (15-17) ─> 3a.4 (17-19)
F1.1..F1.5 M1 (0-6) ─> F1.6 Chipyard ─> F1.7 ─> F1.8 Rocket piccolo (10) ─> F1.9 ─> F1.10 (12,5)
   └──> F2.0-F2.2 ISA (6-9) ─────────────────> F2.3 generatore (10-17) ─> F2.4 scambi (17-24)*
                                                        │                     ─> F2.5 ─> F2.6 ─> F2.7 (33) <─ 3a.4
                                                        └─> F3.0-F3.1 core (17-28) ─> F3.2 (<─3a.4) ─> F3.3 (32)
F3.3 ─> F4.0-F4.1 runtime (32-43) ─> F4.2 (43-45)**     F2.7 + F3.3 ─> F3.4 sintesi (33-47) ─> F3.5 ─> F3.6 (56,5)
F3.6 ─> F4.3 (56,5-63,5) ─> F4.4 ─> F4.5 (72,5) ─> F5.3 (72,5-79,5) ─> F6.2 (79,5-86,5)
F4.1 ─> F5.0-F5.2 (43-57,5);  F4.3 ─> F6.0-F6.1 (63,5-71)
*  R1: dovrebbe aspettare 3a.3     ** R4: insieme a F3.4 supera 64 vCPU Standard
```

## Modi di guasto

| Percorso | Guasto realistico | Gestito? | Visibile? |
| --- | --- | --- | --- |
| Quota F2 | arriva dopo 14 g | catena B-F; margine reale 0 per lo scopo della 3a (R1) | sì |
| 3a.1 simulazione | Vivado gratuito senza VU47P | no (R2) | sì, al primo tentativo |
| 30 sintesi | 16 h l'una | no: il budget AWS ferma la fase (R3) | sì |
| Quota Standard | lancio r7i rifiutato | no (R4) | sì |
| Contratti | padrone chiuso | no (R5) | no: cambi non coordinati, **silenzioso** |
| Credenziali | thread senza chiavi AWS | no (R6) | sì |

Gap critici (nessuna gestione e silenzioso): 1 (R5).

## Parallelizzazione

I lavori stanno già in thread separati (uno per fase). Corsie: A fase 1 → fase 2; B fase 0 → 3a; C fase 3; D fase 4
(runtime) → fase 5 → fase 6. Conflitti: i file di contratto (R5) e la quota Standard condivisa (R4).
Massimo 3 corsie attive insieme (R7).

## Implementation Tasks

(Script `gstack-tasks` non installato: lista non salvata altrove.)

- [ ] **T1 (P1)** — calendario — F2.4 diviso in a/b con 3a.3; margine reale della quota nel piano. Da R1.
- [ ] **T2 (P1, dopo il sì di Mirko)** — costi — ore EC2 di simulazione per 3a.1, F3.2, F3.3; protezioni prima. Da R2.
- [ ] **T3 (P1, dopo il sì di Mirko)** — costi — stima fase 3 con ore centrali, tetto con ore massime. Da R3.
- [ ] **T4 (P2)** — calendario — dipendenza F4.2 ← F3.4 o quota 96 vCPU. Da R4.
- [ ] **T5 (P2)** — organizzazione — regola di passaggio del padrone dei contratti. Da R5.
- [ ] **T6 (P1, dopo il sì di Mirco)** — fase 0 / sezione 9 — chiavi AWS per thread, budget, release pubblica. Da R6.
- [ ] **T7 (P3)** — testo e programmi — R7, R8, R9 (margine nel secondo programma, etichetta STIMATO), R10, R11.

## Decisioni non risolte

- R2: spesa per la simulazione su EC2 (decide Mirko).
- R3: nuovo costo stimato e tetto della fase 3 (decide Mirko).
- R6: chiavi AWS e release pubblica (decide Mirko).

## Riepilogo

- Step 0: scope accepted as-is
- Reality rows: 7/7 righe tier 1 (a mano, script non installato), 4 premesse non verificate
- Architettura: 5 rilievi (R1, R2, R4, R5, R6)
- Qualità codice: 3 rilievi (R8, R9, R11)
- Test: diagramma fatto, 4 gap
- Prestazioni: 1 rilievo (R3) + R8
- NOT in scope: scritto; Cosa esiste già: scritto
- TODOS.md: 0 proposte
- Modi di guasto: 1 gap critico (R5)
- Decisioni non risolte: 3 (R2, R3, R6)
- Outside voice: codex non installato; fallback nativo non disponibile (nessun Agent); **unavailable**
- Parallelizzazione: 4 corsie, al massimo 3 in parallelo
- Lake Score: N/A (nessuna domanda con punteggio di completezza)
- Per voto: 0 CRITICO, 3 ALTO (R1, R2, R3), 3 MEDIO (R4, R5, R6), 5 BASSO (R7-R11)

## Prove (comandi eseguiti)

```
cd lab/rtl-fpga/piano-v4; python3 calendario.py; sh calendario_awk.sh; python3 costi_v4.py; sh costi_v4_awk.sh
  → fine_progetto_g 86.5 (12/03/2027); margine_attesa_quota_g 10.0; costi 9.06 / 813.38 / 3265.30; 1456.36 / 1364.23 / 443.00
Copia in /tmp/rev4, F2.4 dipende anche da 3a.3         → margine_attesa_quota_g 0.0; con Q=19: fine 91.5
Copia, F4.2 dipende anche da F3.4                      → F4.2 47-49, fine 86.5 invariata
Copia, F1.6 dopo F1.1                                   → fine 85.5
Forza bruta awk Q=24 / Q=25                             → 86.5 / 87.5
Script thread attivi                                    → 3 thread a 17-19 (2,3,3a) e 43-45 (3,4,5); vCPU Standard 80 a 43-45
Costi per ore di sintesi (Python, awk)                  → 6h: 370.59; 11h: 506.53 / 876.22 (+190.32 su 3+4); 16h: 642.48 > 619.94
```

## Appendice A. Copia invariata del piano revisionato (PIANO-v4.md, 15/12/2026)

````markdown
# Piano simulatore di chip su FPGA, versione 4 (rifatto da zero)

15/12/2026 · scritto da Claude su ordine di Mirco. Sostituisce `PIANO-v3.md` (che resta nel repo, non cancellato).

## 1. Le risposte, prima di tutto

**Ordine delle fasi.** La fase 0 e la fase 1 partono lo stesso giorno. La fase 2 parte quando la fase 1 ha
consegnato il formato FNX-IR con il suo interprete (traguardo M1, giorno 6). La misura dello scambio tra le 8 FPGA
(fase 3a) si prepara dal giorno 1 e si misura appena AWS concede la quota F2. La fase 3 parte quando il generatore di
istruzioni della fase 2 ha compilato un chip vero (giorno 17). Le fasi 4, 5 e 6 partono ciascuna quando esiste il
pezzo che usano (tabella 3). Ogni dipendenza ha un motivo tecnico scritto. Dove non c'è un motivo tecnico, si lavora in
parallelo.

**Quando arriva il numero vero (fase 4):** giorno 72,5, cioè il 26/02/2027 (STIMATO, calcolato da
`lab/rtl-fpga/piano-v4/calendario.py`, rifatto in `calendario_awk.sh`: stesso risultato). Prodotto pronto da
mostrare: 12/03/2027, 12,4 settimane (STIMATO). Fatto tutto in fila, una fase dopo l'altra, sarebbero 21,4
settimane (STIMATO, stesso programma). Il parallelo fa risparmiare 9 settimane senza spendere un euro in più: si
spendono gli stessi soldi, solo prima.

**Quanto costa:** come il piano v3, 1.548,48 € con IVA stimati nelle fasi 3-6 (STIMATO, `costi_piano_eur.py`
invariato). Il tetto bloccato sale da 3.256,24 € a 3.265,30 € per una voce nuova di riserva da 9,06 € (sezione 7,
`lab/rtl-fpga/piano-v4/costi_v4.py`, rifatto in `costi_v4_awk.sh`). Fasi 0, 1 e 2: 0 €.

**Cosa decide Mirco:** solo le cose della sezione 9 (sì per partire, sì per ogni spesa, una domanda sulla società).
Tutto il resto lo decido io e lo scrivo.

**Questo piano è sicuro?** Sì, nelle dipendenze e nell'ordine: ogni dipendenza è un fatto tecnico (un pezzo usa
l'uscita di un altro). Le durate e i costi sono stime con il loro motivo, etichettate STIMATO. Il rischio esterno più
grosso è la quota F2 di AWS: ha una catena di alternative propria (sezione 6, fase 0) e 10 giorni di margine prima di
spostare la fine del progetto (MISURATO dal programma del calendario).

## 2. Cosa vendiamo e a chi, e l'obiettivo

**Cosa vendiamo e a chi:** ore di simulazione RTL (Verilog/SystemVerilog) più veloci di Verilator, dentro la CI, a
startup di chip (RISC-V, AI) che usano Verilator e non comprano emulatori. Nessun colloquio con clienti finché il
prodotto non è pronto.

**Obiettivo misurabile:** sul SoC Rocket grande di riferimento (lr10) almeno 3 volte il miglior Verilator
multithread, cioè 27,8 kHz (RIPORTATO da Parendi tab. 3, conto in `lab/rtl-fpga/script/tetti_fase2.py`).

Architettura, concorrenti, vincolo F2 (le 8 FPGA si parlano solo tramite la memoria dell'host, issue 819) e prezzi
restano quelli del piano v3, sezioni "Cosa costruiamo", "Concorrenti", "Vincolo F2" e "Prezzi": sono fatti
verificati in 4 giri di revisore e non cambiano.

## 3. Cosa dipende da cosa, e perché

Regola: un lavoro aspetta un altro solo se usa la sua uscita. Altrimenti va in parallelo.

| Lavoro | Aspetta | Motivo tecnico |
| --- | --- | --- |
| Fase 0 (crediti, account, quote) | niente | è solo carta: nessun lavoro di fase 1 o 2 usa quello che produce |
| Fase 1 | niente | gira su questa macchina a 0 €, non usa AWS |
| Fase 2 | M1 della fase 1 (FNX-IR v1 + interprete, giorno 6) | la fase 2 compila FNX-IR in istruzioni del motore e confronta il risultato con l'interprete: senza i due pezzi non ha né l'ingresso né il riferimento |
| Generatore di istruzioni (fase 2) | Rocket piccolo diviso (fase 1, giorno 10) | il generatore si prova su un chip vero, non solo su PicoRV32 |
| Programma degli scambi (fase 2) | fine fase 1 (Rocket grande, giorno 12,5) | gli scambi tra 8 FPGA si dimensionano sul chip grande |
| Numeri finali della fase 2 | misura 3a (giorno 19) | il traguardo di efficienza dipende dal tempo dello scambio (≤ 4,81 con 2 µs, ≤ 4,22 con 10 µs, STIMATO, piano v3): con la misura il numero è uno, senza è un intervallo |
| Fase 3a, parte gratis (circuito di misura in simulazione) | account AWS (fase 0) | il circuito si scrive per la shell F2 e le protezioni di spesa vivono nell'account |
| Fase 3a, misura | quota F2 a 192 vCPU | la misura usa una f2.48xlarge, che ha 192 vCPU |
| Fase 3, parte gratis (core RTL in Verilator) | generatore di istruzioni (fase 2, giorno 17) | l'insieme di istruzioni è provato solo quando il generatore ha compilato un chip vero con esso: partire prima vuol dire rifare il core se l'insieme cambia |
| Fase 3, integrazione con la shell | fine 3a | si riprende il codice DMA della 3a, già provato su FPGA vera |
| Fase 3, sintesi a pagamento | fine fase 2 (giorno 33) | si spende per sintetizzare solo dopo che il modello dice quanti core e che frequenza servono |
| Fase 4, runtime host | fine simulazione della CL (fase 3, giorno 32) | il runtime parla con l'interfaccia della CL, che lì è fissata |
| Fase 4, sintesi e misura | fine fase 3 | le 8 FPGA usano il core già provato su 1 FPGA |
| Fase 5, parte gratis | runtime host (fase 4, giorno 43) | $display e $finish passano dal runtime host |
| Fase 5, prova finale | fine fase 4 | la prova è sul SoC grande sulle 8 FPGA |
| Fase 6, riga di comando e CI | sintesi della fase 4 (giorno 63,5) | la riga di comando avvia l'immagine FPGA finale |
| Fase 6, prova di un estraneo | fine fase 5 | l'estraneo usa i testbench veri |

**Perché la 3a si anticipa (rispetto al piano v3, dove veniva dopo la fase 2):** il tempo dello scambio tra le FPGA
è il dato mancante più grosso del progetto. Se è troppo lento, la fase 2 cambia strada (regressione con 8 test in
parallelo invece del chip grande diviso su 8 FPGA). Saperlo al giorno 19 invece che dopo la fase 2 evita fino a 7
giorni di lavoro sul programma degli scambi fatto sull'ipotesi sbagliata. La spesa è la stessa (73,93 €, tetto
80 €): cambia solo quando si fa. Chiede il sì di Mirco.

## 4. Calendario

Giorno 0 = 16/12/2026, se Mirco dà il sì entro il 16. Giorni di calendario, fine settimana compresi, come nel piano
v3. Tutte le durate sono STIMATE; il calendario è calcolato da `calendario.py` e rifatto in `calendario_awk.sh`
(stesso risultato, file `risultato_calendario*.txt`).

| Thread | Inizio | Fine | Lavoro (giorni) |
| --- | --- | --- | --- |
| Fase 0 | 16/12/2026 | 16/12/2026 | 1 |
| Attesa quota F2 (non è lavoro) | 17/12/2026 | 30/12/2026 | 14 |
| Fase 1 | 16/12/2026 | 28/12/2026 | 12,5 |
| Fase 2 | 22/12/2026 | 17/01/2027 | 26 |
| Fase 3a | 17/12/2026 | 03/01/2027 | 7 |
| Fase 3 | 02/01/2027 | 10/02/2027 | 38,5 |
| Fase 4 | 17/01/2027 | 26/02/2027 | 29 |
| Fase 5 | 28/01/2027 | 05/03/2027 | 21,5 |
| Fase 6 | 17/02/2027 | 12/03/2027 | 14,5 |

**Cammino critico** (i lavori che, se ritardano, spostano la fine): fase 1 fino al Rocket piccolo → fase 2 →
sintesi e prove della fase 3 → fase 4 → prova finale della fase 5 → prova dell'estraneo in fase 6. La quota F2 e la
3a non sono sul cammino critico: hanno 10 giorni di margine (la quota può arrivare fino al 09/01/2027 senza spostare
nulla).

**Quanti thread insieme:** al massimo 3 thread di costruzione nello stesso momento (fasi 3, 4 e 5 tra il 28/01 e il
10/02/2027).

## 5. Organizzazione del lavoro

- **Un thread per fase:** fase 0, 1, 2, 3a, 3, 4, 5, 6. Ogni thread lavora solo sulla sua fase. Il thread lo apre il
  coordinatore quando Mirco dà il sì alla fase.
- **Il coordinatore non scrive ai thread di costruzione.** Mirco parla con ogni thread direttamente. I thread si
  scrivono tra loro solo quando uno aspetta l'altro (tabella 3): chi consegna un traguardo lo dice a chi lo aspetta.
- **Push dopo ogni passo:** ogni riga delle tabelle della sezione 6 finisce con un commit e un push sul ramo
  `claude/agenti`. Motivo tecnico: ogni thread ha la sua macchina, che si cancella dopo un periodo senza uso; quello
  che non è sul ramo si perde. Prima di ogni push: `git fetch` e merge, mai force-push.
- **Ogni fase scrive solo nelle sue cartelle** (`lab/rtl-fpga/faseN/`, `docs/rtl-fpga/faseN/`), così più thread
  sullo stesso ramo non si pestano. I tre file di contratto tra fasi hanno un solo padrone:
  `docs/rtl-fpga/contratti/FNX-IR.md` (fase 1), `ISA.md` (fase 2), `CL.md` (fase 3). Ogni modifica alza la versione
  e il padrone avvisa i thread che li usano.
- **Strumenti uguali ovunque:** la fase 1 scrive `lab/rtl-fpga/installa.sh` con le versioni fissate; ogni thread
  nuovo lo lancia come primo passo (mezza giornata nella stima di ogni fase). Motivo: le macchine dei thread sono
  separate, gli strumenti compilati in un thread non esistono negli altri.
- **File grossi** (Verilog di Rocket, FNX-IR dei chip grandi): non vanno nel repo. A: allegati a una release GitHub
  del repo (si prova nella fase 1, passo 1); B: rigenerati da `installa.sh` in ogni thread (+2 g per thread che ne ha
  bisogno); C: compressi nel repo solo se sotto 10 MB.
- **Ogni passo passa da gstack e dal revisore esterno** prima di dirsi finito (righe "gstack e revisore" nelle
  tabelle). Ai punti di approvazione decido io e scrivo "deciso da Claude, da rivedere".
- **Ogni numero ha l'etichetta** MISURATO, STIMATO, DICHIARATO o RIPORTATO.
- **Controllo delle stime:** se una fase finisce fuori dal ±30% della sua stima, il codice si considera da junior: si
  rivede da capo e, se manca qualcosa, si butta e si rifà. Il ±30% è la mia soglia per "molto prima o molto dopo".

## 6. Le fasi, lavoro per lavoro

Tutte le durate sono STIMATE, in giorni di calendario. Base: il ritmo di Claude nel repo (1-13 ore per esperimento
completo, RIPORTATO dal piano v3) e i tempi di sintesi della VU47P (6-16 ore l'una, STIMATO, piano v3). Ogni catena
di alternative va dalla meno cara alla più cara; fermarsi è solo l'ultima voce e segue la regola dei 4 mesi
(sezione 8).

### Fase 0. Crediti e quote (1 giorno, 0 €)

Il documento `docs/rtl-fpga/FASE0-crediti-quota.md` è scritto e ha passato un giro di gstack e revisore. Rivisto qui,
ha tre punti da correggere:

1. **Manca la quota per le macchine normali.** Su un account nuovo la quota "Running On-Demand Standard" vale 5 vCPU
   (RIPORTATO, [quote EC2](https://docs.aws.amazon.com/ec2/latest/instancetypes/ec2-instance-quotas.html), letta
   oggi). Una m7i.4xlarge per Vivado ne usa 16: senza aumento non parte nemmeno la prima sintesi. **Si chiedono 64
   vCPU** (4 m7i.4xlarge in parallelo nella fase 4 = 64; la r7i.8xlarge da 32 gira da sola).
2. **I 1.200 $ di crediti non sono sicuri.** Sicuri: 100 $ all'iscrizione (RIPORTATO, FAQ Free Tier). Altri 100 $
   con le attività guidate. I 1.000 $ di Activate Founders solo se c'è una società con un sito web funzionante. In più
   i termini dei crediti dicono che un credito "may not be used in conjunction with any other promotional or
   incentive offer" (RIPORTATO, [termini AWS](https://aws.amazon.com/awscredits/), sez. 6): che i 200 $ e i 1.000 $ si
   sommino non è garantito. Le istanze F2 non sono escluse dai crediti (sez. 1 non le nomina, RIPORTATO). Da pagare
   sulle fasi 3-6 (STIMATO, `costi_v4.py`, IVA su tutto il consumo): 1.456,36 € con 100 $; 1.364,23 € con 200 $;
   443,00 € con 1.200 $.
3. **La quota F2 è il rischio più grosso.** L'unico caso pubblico trovato: un utente ha chiesto 24 vCPU e ha avuto
   solo 8, dopo 2 giorni senza risposta da Sales (RIPORTATO, [re:Post](https://www.repost.aws/questions/QU8gFl099BSQ65D1_eUlj1qQ)).
   Per questo la domanda parte il giorno 1, non dopo la fase 2.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Correggere il documento della fase 0 con i tre punti sopra; gstack e revisore | 0,5 g | testo breve, fonti già lette oggi |
| Account AWS (paid plan) e invio delle due domande di quota (F 192 vCPU, Standard 64 vCPU) | 0,5 g | moduli standard; chiede il sì di Mirco |

**Catena se la quota F2 arriva più bassa:**
- B: con 48 vCPU, la misura 3a si fa su f2.12xlarge (2 FPGA, 4 h = 17,80 €, nella riserva) e si richiedono 192 vCPU
  con lo storico d'uso prima della fase 4; +0 g sul cammino critico (la 3a ha 10 g di margine);
- C: con 24 vCPU, si anticipano le prove su 1 FPGA della fase 3 e la 3a aspetta la nuova richiesta; +0-10 g senza
  spostare la fine;
- D: domanda in parallelo in us-west-2 (F2 c'è in più regioni, RIPORTATO, AWS 11/2025), stessi passi; +0 g;
- E: piano di supporto a pagamento per parlare con un tecnico (prezzo da leggere il giorno in cui serve, sì di
  Mirco); +7 g;
- F: ultima voce: si continua con le fasi gratis (1, 2, parte gratis della 3) e si ripete la richiesta ogni 7 giorni.

**Catena crediti:** A Activate 1.000 $ (se c'è la società); B 200 $ dell'account nuovo; C 100 $ sicuri. Nessuna voce
blocca: i tetti del piano non contano i crediti.

### Fase 1. Banco di prova (12,5 giorni, 0 €, questa macchina: 4 core, 15 GB)

**Alla fine esiste:** PicoRV32, Rocket piccolo e il Rocket più grande che sta in 15 GB, letti da circt-verilog/firtool
non modificati, convertiti in FNX-IR, divisi in pezzi, eseguiti dal nostro interprete con lo stesso hash dello stato
di Verilator a ogni ciclo.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Strumenti a versione fissa e `installa.sh` per gli altri thread; prova della release GitHub per i file grossi | 1,5 g | CIRCT precompilato (MISURATO: si scarica, 145 MB); Verilator e flex da sorgente; +0,5 g rispetto al v3 per lo script che serve ai thread paralleli |
| PicoRV32 di riferimento con Verilator e hash dello stato a ogni ciclo | 1 g | banco nostro che legge i registri senza modificare Verilator |
| Convertitore IR CIRCT → FNX-IR e documento del formato (`contratti/FNX-IR.md`) | 2 g | **il v3 diceva 1 g, è sbagliato:** memorie, registri con reset e larghezze diverse sono le parti che si rompono più spesso |
| Interprete di FNX-IR, stesso hash di Verilator su PicoRV32 | 1 g | **mancava nel v3:** senza un programma che esegue il nostro formato non c'è il confronto ciclo per ciclo; la fase 2 lo usa come riferimento |
| gstack e revisore: traguardo M1 | 0,5 g | sblocca la fase 2 |
| Chipyard per generare Rocket | 2 g | Scala/sbt, installazione lenta |
| Divisore v0 (grafo → KaHyPar → pezzi) e prova del chip diviso | 1 g | formato file standard di KaHyPar |
| Rocket piccolo diviso | 1 g | stessa catena, design più grande |
| Rocket grande in 15 GB e numeri per la fase 2 | 1 g | limite di memoria da misurare |
| gstack e revisore finale | 1,5 g | 4 passi dopo M1 |

**Catena:**
- B: firtool (CIRCT, non modificato) per i chip in Chisel, +2 g, 0 €;
- C: l'interprete è troppo lento sul Rocket grande: FNX-IR tradotto in C++ e compilato invece che interpretato,
  +1 g, 0 €;
- D: Chipyard non si installa: rocket-chip da solo con il suo generatore, +1 g, 0 €;
- E: Yosys non modificato scrive una netlist, nostro lettore verso FNX-IR, +7-14 g, 0 €;
- F: fase 2 sui soli chip che passano, il Rocket grande si aggiunge in fase 4, +0 g, 0 €;
- G: manca solo memoria per il Rocket grande: 10 h di r7i.8xlarge (23,79 €, nella riserva), sì di Mirco, +1 g;
- H: ultima voce: si continua con la catena (regola dei 4 mesi).

### Fase 2. Compilatore e modello software: primo numero (26 giorni, 0 €)

**Alla fine esiste:** compilatore nostro, modello C++ del motore ciclo per ciclo, stesso risultato di Verilator sui
3 chip, e il primo numero: efficienza del compilatore e velocità stimata su 1 e 8 FPGA con lo scambio misurato in 3a.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Installazione dal nostro script | 0,5 g | macchina nuova |
| Insieme di istruzioni del core (`contratti/ISA.md` v1) | 2 g | come v3 |
| gstack e revisore sull'ISA | 0,5 g | la fase 3 costruirà il core su questo contratto |
| Generatore di istruzioni; Rocket piccolo compilato (traguardo M-GEN) | 7 g | come v3; sblocca la fase 3 |
| Programma degli scambi tra core e tra FPGA via memoria host | 7 g | come v3 |
| Modello C++ del motore ciclo per ciclo | 3 g | riusa l'interprete come riferimento |
| Confronto con Verilator sui 3 chip | 3 g | come v3 |
| Numeri con lo scambio misurato; gstack e revisore | 3 g | come v3 |

**Catena (stima sotto 3×):**
- B: clock extra della shell (375-500 MHz): l'efficienza ammessa sale da 4,81 a 6,20 (STIMATO, piano v3), +1 g, 0 €;
- C: ottimizzare il compilatore, +14 g, 0 €;
- D: copiare un po' di logica nei pezzi per avere un solo scambio piccolo per ciclo (metodo RepCut, 3,81% di logica
  copiata su un SoC grande, RIPORTATO), +14-21 g, 0 €;
- E: obiettivo sui SoC medi su 1 FPGA e sulla regressione: cambia l'obiettivo di vendita, decide Mirco, +0 g, 0 €;
- F: ultima voce: si continua con la catena (regola dei 4 mesi).

### Fase 3a. Misura dello scambio tra le 8 FPGA (7 giorni di lavoro, primo passo a pagamento)

**Alla fine esiste:** il tempo misurato di uno scambio FPGA → memoria host → FPGA fra tutte e 8, anche tra i due
socket, con un piccolo circuito nostro.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Circuito di misura in simulazione e protezioni di spesa (spegnimento automatico, allarme, script del tetto, budget) | 2 g | come v3; parte gratis |
| 2 sintesi brevi e immagine AFI su m7i.4xlarge | 1 g | sì di Mirco sulla spesa; serve la quota Standard |
| Misura sulla f2.48xlarge (4 h) | 2 g | serve la quota F a 192 vCPU |
| gstack e revisore | 2 g | come v3 |

**Perché non gratis:** serve una f2.48xlarge vera; nessuna offerta gratuita di 8 FPGA attaccate a un host è stata
trovata (fase 0: AMD non dà FPGA, EPCC non ha F2). **Costo:** 73,93 € stimato, tetto 80 € (piano v3).

**Catena (scambio troppo lento):** come v3. B: regressione con 8 test in parallelo, uno per FPGA, senza scambi, +0 g,
0 €; C: solo le 4 FPGA dello stesso socket, misurate nella stessa sessione, +2 g, 0 € in più; D: scambiare solo i
segnali che cambiano, compressi, un solo DMA per FPGA per ciclo, +14 g, 0 €; E: Open Cloud Testbed, 0 € se l'accesso
viene concesso (contatto esterno: sì di Mirco), +21-28 g; F: f2.12xlarge 4 h, 17,80 € nella riserva, +7 g; G:
ultima voce: si continua (regola dei 4 mesi).

### Fase 3. Core in RTL su 1 FPGA (38,5 giorni)

**Alla fine esiste:** il core del motore in RTL per la VU47P; PicoRV32 e Rocket piccolo sulla FPGA con lo stesso
risultato di Verilator; numero di core e frequenza dentro il traguardo di `soglia_fase3.py` con efficienza e scambio
misurati.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Installazione nel thread nuovo | 0,5 g | macchina nuova |
| Core in RTL provato con Verilator | 10,5 g | come v3 (1,5 settimane), 0 € |
| Integrazione con la shell F2: CL, DMA, caricamento delle istruzioni | 3 g | **mancava nel v3:** il core da solo non parla con l'host; si riprende il codice DMA della 3a |
| Simulazione della CL con il kit AWS | 1 g | **mancava nel v3:** prima di pagare sintesi si prova la CL con il modello della shell. Prima gratis (Vivado gratuito, se il disco basta); se non va, 10 h di m7i.4xlarge = 9,06 € dalla riserva |
| 30 sintesi in 3 macchine parallele, AFI comprese | 14 g | come v3 |
| Prove su 1 FPGA | 7 g | come v3 |
| gstack e revisore | 2,5 g | come v3 |

**Perché non gratis:** sintesi per la VU47P e FPGA vera. **Costo:** 370,59 € stimato (3a compresa), tetto 619,94 €
(piano v3, invariati).

**Catena:** come v3. B: meno core e SoC medi su 1 FPGA, +7 g, 0 € in più; C: clock extra fino a 450-500 MHz,
5 sintesi da 12 h, 54,38 €, +7 g; D: istruzioni in parte nella HBM, 54,38 €, +14 g; E: core con registri in LUT,
10 sintesi, 108,76 €, +7-14 g; F: ultima voce: dopo 4 mesi bloccati qui, decide Mirco.

### Fase 4. 8 FPGA e SoC grande: il numero vero (29 giorni)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Installazione nel thread nuovo | 0,5 g | macchina nuova |
| Runtime host per 8 FPGA, provato sul modello software | 10,5 g | come v3; parte gratis, mentre la fase 3 sintetizza |
| SoC grande compilato su r7i.8xlarge (60 h) | 2 g | questa macchina ha 15 GB, ne servono 256 |
| 20 sintesi in 4 macchine parallele | 7 g | come v3 |
| Misura e confronto con Verilator, GEM e Parendi | 7 g | come v3 |
| gstack e revisore | 2 g | **mancava nel v3** come riga a sé |

**Costo:** 821,84 € stimato, tetto 1.251,98 € (piano v3, invariati). **Catena:** come v3 (B regressione 8 test in
parallelo; C SoC medi su 1 FPGA; D 4 FPGA dello stesso socket; E risultato vicino 2-3× già buono, si lavora sul
compilatore, 15 h di f2.48xlarge 267,04 €; F ultima voce dopo 4 mesi, decide Mirco).

### Fase 5. Testbench veri (21,5 giorni)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Installazione nel thread nuovo | 0,5 g | macchina nuova |
| Primitive ($display, $finish, memorie da file) nel modello software | 7 g | 0 € |
| riscv-tests e benchmark sul modello | 7 g | 0 € |
| DPI, prova finale sul SoC grande in FPGA, revisione | 7 g | aspetta la fine della fase 4 |

**Costo:** 178,03 € stimato, tetto 278,84 € (v3). **Catena:** come v3 (B solo test sintetizzabili; C traduttore DPI
semplice; D parte C++ sulla CPU come i bridge di FireSim, 100,14 €; E il prodotto si spedisce con B).

### Fase 6. Prodotto pronto da mostrare (14,5 giorni)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Installazione nel thread nuovo | 0,5 g | macchina nuova |
| Riga di comando e azione CI | 7 g | 0 € |
| Pagina con i numeri e prova di un estraneo con un design pubblico; revisione | 7 g | aspetta la fine della fase 5 |

**Costo:** 178,03 € stimato, tetto 285,66 € (v3). **Catena:** come v3 (B demo con design pubblici preparati; C +14 g
di correzioni, 178,03 €; D si torna a B con un altro design). Solo dopo questa fase si parla con i clienti.

## 7. Soldi

| Voce | € con IVA | Fonte |
| --- | --- | --- |
| Costo stimato fasi 3-6 | 1.548,48 | v3, `costi_piano_eur.py` (STIMATO) |
| Riserva per le catene | 813,38 | v3 804,32 + simulazione CL 9,06 (STIMATO, `costi_v4.py`) |
| Tetto bloccato totale | 3.265,30 | v3 3.256,24 + 9,06 (STIMATO) |

Ogni spesa, anche dentro il tetto, chiede prima il sì di Mirco, con scritto perché non si può fare gratis. Le quattro
protezioni del tetto (spegnimento automatico, allarme, script nel repo, budget AWS) restano quelle del piano v3 e si
montano nella 3a, prima della prima macchina accesa.

## 8. Regola dei 4 mesi

Il prodotto non si ferma prima di 4 mesi di lavoro (17,4 settimane dal 16/12/2026, cioè fino al 16/04/2027).
Se una fase si blocca prima, si continua con la sua catena e si riparte dall'inizio della catena con le misure nuove.
Fermarsi è possibile solo dopo 4 mesi bloccati in fase 3 o 4, e lo decide Mirco. In fase 1 o 2 a 4 mesi non ci si
ferma: si continua e si dice a Mirco dove siamo, con i numeri e il motivo. In fase 5 o 6 non ci si ferma mai: il
numero vero esiste già. Con questo calendario il numero vero arriva il 26/02/2027, 7 settimane prima della scadenza
(STIMATO).

## 9. Cosa serve da Mirco, nell'ordine

1. **Sì alla fase 0 e alla fase 1**, insieme (giorno 0).
2. **Una risposta:** c'è una società con un sito web funzionante? Vale 1.000 $ di crediti Activate.
3. **Sì all'account AWS e alle due domande di quota** (nessuna spesa finché non si accende una macchina).
4. **Sì alla spesa della 3a** (73,93 € stimati, tetto 80 €), verso il giorno 3.
5. **Sì alla fase 2** quando la fase 1 arriva a M1 (verso il 22/12) e a ogni fase dopo, quando il suo thread lo chiede.

## 10. Revisione gstack e revisore esterno

(Da completare dopo la revisione.)

## Fonti

- Piano v3 `docs/rtl-fpga/PIANO-v3.md` (architettura, concorrenti, prezzi, tetti, catene) e stima
  `docs/rtl-fpga/STIMA-fasi-0-1.md` (fasi 0-1).
- [Quote EC2](https://docs.aws.amazon.com/ec2/latest/instancetypes/ec2-instance-quotas.html): Standard 5 vCPU, F 0
  vCPU di default, letta il 15/12/2026.
- [Termini dei crediti AWS](https://aws.amazon.com/awscredits/), sez. 1, 6 e 7, letti il 15/12/2026.
- [re:Post, quota F2 e licenza XCVU47P](https://www.repost.aws/questions/QU8gFl099BSQ65D1_eUlj1qQ), letto il
  15/12/2026.
- Programmi: `lab/rtl-fpga/piano-v4/` (`lavori.csv`, `calendario.py`, `calendario_awk.sh`, `costi_v4.py`,
  `costi_v4_awk.sh` e i risultati).
````

## Suppressed findings

Nessuno (nessun rilievo con confidenza sotto 5).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (non installato); fallback nativo non disponibile | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (non salvato nel log: script non installato) | ISSUES OPEN | 11 issues (3 ALTO, 3 MEDIO, 5 BASSO), 1 critical gap |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, phase plan-review, unavailable (non installato; nessun sotto-agente Plan in questa sessione). Serve un revisore esterno lanciato dal chiamante.
- **VERDICT:** nessuna revisione CLEAR; eng review required.

PERSIST: ~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-15T00:00:00Z","status":"issues_open","unresolved":3,"critical_gaps":1,"issues_found":11,"mode":"FULL_REVIEW","commit":"8ada310"}'

**UNRESOLVED DECISIONS:**
- R2: spesa per la simulazione della CL e del circuito 3a su EC2 (decide Mirko)
- R3: nuovo costo stimato e tetto della fase 3 con ore di sintesi centrali e massime (decide Mirko)
- R6: chiavi AWS per i thread, budget e release GitHub pubblica (decide Mirko)
