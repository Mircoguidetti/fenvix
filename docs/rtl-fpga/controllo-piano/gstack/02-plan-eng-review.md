# plan-eng-review (a mano) delle aggiunte C0-C9 e della riserva delle leve (18/12/2026)

Bersaglio (fisso, nominato da chi ha chiesto la revisione): `docs/rtl-fpga/controllo-piano/CONTROLLO.md` sezione 2
(C0-C9 e "Riserva delle leve"), `docs/rtl-fpga/PIANO-v4.md` sezione 11, i programmi in `lab/rtl-fpga/controllo-piano/`.
Revisore: istanza di Claude separata, che ha eseguito a mano la skill gstack `plan-eng-review`
(`/tmp/gstack/plan-eng-review/SKILL.md` e `sections/review-sections.md`, letti per intero). Nessun file cambiato oltre
a questo rapporto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (programma, rifatto oggi):** `calendario.py` e `calendario_awk.sh` (caso alto e `minimo/`), `somma.py`
  e `somma.awk`, `conta_stati.py` e `conta_stati.awk`. Le uscite sono uguali ai file `risultato_*.txt` salvati.
  Fine 86,5 (piano), 89,0 (basso), 91,0 (alto); aggiunte 23,5 e 33,0 g; stati PIANO 9, FATTO 8, SUPERATO 4,
  FUORI 17, MANCA 17, APERTO 3, totale 58 (righe 1-58, nessun numero doppio né saltato).
- **Verificato (lettura):** ogni dipendenza nuova di `lavori.csv` (diff contro `lab/rtl-fpga/piano-v4/lavori.csv`)
  contro il testo di `PIANO-v4.md`; `contratti/ISA.md` §2 e §5-§6; `fase2/FRA-FPGA.md` r. 85;
  `esecuzione-selettiva/RISULTATO.md` r. 100-190 e 250-268; `gemmini/RISULTATI-GEMMINI.md` r. 124-135; i numeri di
  riga citati da C0-C9 nel `PIANO-v4.md` al commit `924dc4a` (19 righe controllate, tutte giuste);
  `ordine-uvm/margine.py` (rifatto).
- **Verificato (git):** date, antenati e albero dei commit `35211c7` e `9407c5b`.
- **NON verificato:** il comportamento dei clock derivati in Verilator con una corsa. Cosa ho tentato: Verilator e
  iverilog non sono sulla macchina (`find /` vuoto); iverilog non esiste come pacchetto Python; Verilator 5.054 esiste
  come pacchetto Python precompilato (`verilator-5.54.0`, stessa versione del progetto) e l'ho installato in un
  ambiente isolato in `/tmp/vlenv`, ma il permesso di eseguirlo è stato negato dal sistema di permessi della sessione.
  Quindi il rilievo 3 si basa sulla regola dello standard SystemVerilog, non su un esperimento: la prova si fa con
  quel pacchetto appena c'è il permesso (circa 10 minuti, 0 €). Non verificato: porte libere delle URAM (C1), sorgenti di Lotus (C7), configurazione di lr10 nella
  fonte di Parendi (C4). Le durate sono STIMATE da chi ha scritto il piano: le ho giudicate, non misurate.
- **Passi della skill saltati, e perché:** gli script gstack (`gstack-skill-start`, `gstack-skill-load`,
  `gstack-slug`, `gstack-design-doc-find`, `gstack-learnings-search`, `gstack-plan-reality`, `gstack-review-log`,
  `gstack-skill-end`, telemetria) non sono installati: saltati, modo "degradato" come dice la skill. Domande
  AskUserQuestion: non fatte, la sessione è lanciata da un'altra (spawned): le scelte sono "deciso da Claude, da
  rivedere". Ricerca web (Aside/WebSearch): non fatta, tutte le domande riguardano il repo. Nessun TODOS.md nel repo.

## Scope gate e preparazione

- Scope gate: eccezione 2 (bersaglio nominato con i percorsi). Tipo: piano (B).
- Design doc, CEO plan, learnings precedenti: script assenti, nessuno caricato.
- Storia (`git log` sui file del bersaglio): un solo commit del controllo (`151a420`, bozza prima di gstack); nessun
  revert.

## Scope Challenge

**A. Cosa c'è già.** Debug A e B sul modello (`fase2/debug/debug_a.py`, `debug_b.py`); scrittura dei registri da parte
dell'host (ISA §2 punto 4, §6 "Posti dell'host"); caricamento delle istruzioni (PIANO r. 362); circuito di misura della
3a; compilatore D. Le aggiunte li riusano, come dichiarano.

**Complessità.** File del piano che cambiano: 2 documenti, 1 contratto da cambiare (`CL.md`, più ISA per C1, FNX-IR per
C5); servizi nuovi: nessuno (C5 è un thread nuovo, non un servizio). Sotto la soglia (8 file, 2 classi): parte B
saltata. Esito: *scope accepted as-is*.

**Righe di realtà** (script `gstack-plan-reality` assente, righe fatte a mano):

- `REALITY: premise-table finding 5 premesse controllate (selettiva su D = 1,00; nessuna lettura dello stato dall'host; Gemmini prima del riparto; clock a rapporto intero esatti; numeri del calendario); unverified=1 (clock derivati, niente simulatore) CONTROLLO.md r. 239-246`
- `REALITY: already-done pass D è già il compilatore della fase 2 e C0 lo scrive (PIANO-v4.md r. 269); debug A e B sul modello già fatti (RISULTATI-fase2.md r. 28)`
- `REALITY: surface-check pass ISA §2 punto 4 e §6: l'host scrive solo ingressi e scambi; nessun CL.md nel repo (contratti/ contiene FNX-IR.md, ISA.md, isa.csv)`
- `REALITY: binding-decisions pass ordine UVM poi cocotb (Mirco 17/12) rispettato; C2 parte B in 5b "deciso da Claude, da rivedere" (CONTROLLO.md r. 204-206)`
- `REALITY: numbers finding 86,5/89/91 e 23,5/33 escono dai programmi; somme per voce: C6 e C7 diverse dalle loro righe (rilievo 5); il calendario non tiene conto di UVM nel margine della fase 5 (rilievo 1) CONTROLLO.md r. 44-46`
- `REALITY: deferred-asks pass nessuna issue collegata`
- `REALITY: pr-count pass nessuna PR: lavoro di documento`

**C. Rilievi dello Scope Challenge:** quelli sotto (sezioni 1-4). Nessun taglio proposto.

## Rilievi (i più gravi prima)

Formato: voto, confidenza, file:riga, prova.

### 1. MEDIO (confidenza 8/10) — Il rimedio di C2 non basta nel caso alto: la fine può spostarsi fino a circa 8,5 giorni, non 4,5

Riga che lo motiva, `CONTROLLO.md` r. 204-206: "la fase 5 ha già il margine occupato da guscio e UVM (r. 478-481): C2
lo supera. Rimedio: C2 parte B (fotografie periodiche, 1-1,5 g) passa in 5b". E r. 45-47: "Il resto va in parallelo o
nel margine".

Prova (comandi rifatti oggi): con `lavori.csv` del controllo, F5.2 finisce al giorno 63,0 e F5.3 parte al 77,0 (caso
alto; `minimo/`: 61,5 e 75,0). Spazio nel thread della fase 5: 14,0 g (alto), 13,5 g (basso). Guscio e UVM, da
`ordine-uvm/margine.py` (rifatto): 8,88-14,38 g, e 12,08-12,50 g nel caso alto con il loro rimedio (U4 e parte di U5
in 5b).

| caso | spazio | C2 col rimedio | UVM | avanzo |
| --- | --- | --- | --- | --- |
| basso | 13,5 | 5 − 1 = 4 | 8,88 | +0,62 (sta) |
| alto | 14,0 | 7 − 1,5 = 5,5 | 12,08-12,50 | **−3,58 / −4,00** |

Secondo modo, a mano: 14 − 5,5 − 12,5 = −4,0; 14 − 5,5 − 12,08 = −3,58. F5.3 è sul cammino critico, quindi nel caso
alto la fine va a circa 94,6-95 giorni (5-8,5 g sopra 86,5), se il guscio e UVM si contano come fa la fase 5 del
piano (8 h = un giorno). Senza il rimedio di C2, nel caso basso manca anche 0,38 g.
Attenuante: il piano dice che il calendario non conta le aggiunte del 17/12 e che per Mirco conta l'ordine, non la data
(PIANO r. 105-107, r. 633-634). Ma il testo di C2 presenta il rimedio come se chiudesse il problema, e non lo chiude.
Correzione proposta (deciso da Claude, da rivedere): scrivere i numeri sopra in C2; nel caso alto spostare in 5b anche
"Collegare debug_a.py e debug_b.py" e la prova su 1 FPGA della parte A (2-2,5 g), oppure dire che la fine si sposta
di 3,6-4 g in più.

### 2. MEDIO (confidenza 9/10) — Dipendenza di C7 impossibile: la velocità di Lotus sulle 8 FPGA è calcolata prima che esistano le immagini delle 8 FPGA

Righe: `lavori.csv` "C7,4,3.5,F4.2,..." e "F4.4,4,7,F4.3 C7 C8"; `CONTROLLO.md` r. 274: "Velocità sulle FPGA | 0,5-1 g |
dentro le 30 h di f2.48xlarge della fase 4 (r. 414)".
Prova: `python3 calendario.py` dà C7 dal giorno 53,0 al 56,5 e F4.3 (le 20 sintesi per le 8 FPGA) dal 61,0 al 68,0.
Misurare un design sulle 8 FPGA vuol dire usare le immagini di F4.3 (il motore non si risintetizza per ogni design, ma
le immagini servono). Quindi la riga "velocità sulle FPGA" (0,5-1 g) viene dopo F4.3, accanto a F4.4, che è sul
cammino critico: fine 89,5-92 g invece di 89-91. Oppure, se sta davvero dentro F4.4, quei giorni non vanno sommati
(somma 22,5-32 invece di 23,5-33). In tutti e due i casi un numero del documento è sbagliato di 0,5-1 g.
In più C7 e C8 partono tutti e due al giorno 53,0 nello stesso thread, contro la regola "un thread fa un lavoro alla
volta" (PIANO r. 81); qui non cambia la fine (4,5 g stanno nei giorni 53-61 di attesa), ma va scritto in fila.
Correzione: dividere C7 in C7a (sorgenti, flusso, modello: dipende da F4.2) e C7b (velocità su FPGA: dipende da F4.3,
prima di F4.4 o dentro F4.4 con i giorni tolti dalla somma).

### 3. MEDIO (confidenza 7/10; non provato con un simulatore) — C5: clock a rapporto intero come abilitazioni è esatto solo per i clock che arrivano da fuori; per clock e reset generati dentro il chip sbaglia di un ciclo, se l'abilitazione usa i valori di inizio ciclo

Righe, `CONTROLLO.md` r. 245: "Convertitore: clock con rapporto intero diventano un solo clock base con
un'abilitazione per dominio ... un'abilitazione è logica normale"; r. 247: "Reset asincrono trattato al tick base ...
uguale a Verilator ai fronti". Il modello FNX-IR (`contratti/FNX-IR.md` §1, r. 17-23): "tutte le operazioni si
calcolano dai valori di inizio ciclo ... al fronte del clock: ogni registro prende il suo next".

Ragionamento (regola dello standard SystemVerilog, non esperimento): con
`always @(posedge clk) begin clk2 <= ~clk2; a <= a + 1; end` e `always @(posedge clk2) q <= a;`, al fronte di `clk`
le assegnazioni non bloccanti aggiornano `clk2` e `a` insieme; il fronte di `clk2` nasce dopo, nello stesso istante, e
`q` legge la `a` **nuova**. Con l'abilitazione calcolata dai valori di inizio ciclo (`q.next = en ? a : q`) `q`
prende la `a` **vecchia**: un ciclo di differenza, visibile ai fronti, cioè dove C5 promette l'uguaglianza. Lo stesso
vale per un reset asincrono che esce da un registro del chip (sincronizzatore di reset): in Verilog il registro va a
zero nello stesso istante, nel modello al tick dopo, e la differenza si vede nello stato dopo il fronte, non solo "fra
due fronti".
- Esatto invece: clock e reset che sono ingressi del chip, con fronti allineati, mossi dal banco; clock con porta
  (cella ICG con latch), che è già un'abilitazione.
- Correzione: in FNX-IR v2 scrivere che un clock o un reset prodotto da logica del chip usa i valori `next` dei
  registri (oppure è "non supportato nella v1", con un messaggio, come il piano B dei domini asincroni); mettere un
  divisore di clock interno e un sincronizzatore di reset tra le prove contro Verilator di C5 (riga da 3-4 g): con
  quella prova l'errore si vede subito.
- Nello stesso punto c'è una contraddizione: "FNX-IR v2: clock di ogni registro" (r. 244) e "il compilatore non
  cambia" (r. 245). Se il FNX-IR porta il clock di ogni registro, chi lo legge (compilatore, lettore stretto
  `fnx.py`) cambia; se il convertitore abbassa tutto a un clock con abilitazioni, il FNX-IR v2 non serve. Va scelta
  una delle due.

### 4. MEDIO (confidenza 8/10) — C5 non conta il guscio e il runtime per più clock, ma il suo motivo è UVM sui chip con più clock

Righe: `CONTROLLO.md` r. 239-241 (perché: "UVM su chip con più clock non si può offrire") e la tabella di C5
(r. 243-249: FNX-IR, convertitore, interprete e prove, reset, gstack). Il guscio è "un modulo SystemVerilog ... a ogni
fronte di clock passa gli ingressi al motore" (PIANO r. 445), generato da G1-G2 per un solo clock. Con due clock dal
banco, il guscio deve trasformare i fronti di ogni clock in tick del clock base e il runtime deve fare lo stesso sulla
FPGA. Nessuna riga di C5 lo fa, e G1-G4 sono stimati per un clock. Correzione: una riga "guscio e runtime con più
clock, prove con un banco UVM a 2 clock" (da stimare, deciso da Claude: 0,5-1,5 g); con quella riga C5 sale a
8,5-11,5 g (fuori dal cammino critico: C5 finisce al giorno 22,5, F6.2 parte all'84).

### 5. BASSO (confidenza 10/10) — Due somme per voce non tornano con le loro righe

- C6: titolo "0,5-1,5 g" (`CONTROLLO.md` r. 255, PIANO r. 645); righe a 0,5 + b 0,5-1 = **1-1,5 g**; `minimo/lavori.csv`
  usa 1,0 (C6a 0,5 + C6b 0,5). Il titolo va corretto a 1-1,5.
- C7: titolo "2-3,5 g"; righe 0,25 + 1-2 + 0,5-1 + 0,25-0,5 = **2-3,75 g**; `lavori.csv` usa 3,5. Somma alta 33,25 invece
  di 33,0 (o 3,5 si spiega).

### 6. BASSO (confidenza 10/10) — Nome "C6" usato per due lavori diversi nello stesso PIANO-v4.md

`grep -n 'C6' docs/rtl-fpga/PIANO-v4.md`: r. 404, 471, 475, 483, 562 = "C6: su FPGA, il guscio usa il giro corri da
solo" (fase 5); r. 645 = C6 Gemmini. La r. 404 ("le ore in più di C6") si legge in due modi. Rinominare le aggiunte
(per esempio K1-K9 o "CP1-CP9").

### 7. BASSO (confidenza 9/10) — "Selettiva su D mai misurata": il repo dice misurata 1,0001

`CONTROLLO.md` r. 49-50 ("Non è misurato su D: è una stima") e r. 318 ("selettiva su D mai misurata");
`esecuzione-selettiva/RISULTATO.md` r. 255-256: "il guadagno selettivo non vale per D, che non ha giri (misurato
1,0001)". L'etichetta è troppo prudente: la tesi del controllo ne esce più forte, non più debole.

### 8. BASSO (confidenza 9/10) — C5 nel calendario parte dopo la fase 1, nel testo dopo la fase 2

`lavori.csv`: "C5,U6,10,F1.10" (giorni 12,5-22,5, mentre la fase 2, che legge il FNX-IR, è aperta: giorni 6,5-33);
`CONTROLLO.md` r. 250: "un thread suo, dopo la fase 2". Cambiare il FNX-IR con la fase 2 aperta tocca il suo
ingresso (regola dei contratti, PIANO sezione 5). Sulla fine non cambia niente (F6.2 parte all'84). Correzione: dipendenza
F2.7.

### 9. BASSO (confidenza 9/10) — C1 e la raccomandazione D4 non sono legate

D4 raccomanda di scrivere il core direttamente sull'ISA v2 (`CONTROLLO.md` r. 321); con l'ISA v2 ci sono due Vcycle in
volo e lo stato in doppia copia (PIANO r. 283-288). La regola di C1 "solo fra due Vcycle, a motore fermo" (r. 179)
è scritta sull'ISA v1: con la v2 serve svuotare i due cicli in volo e scegliere la copia giusta. Il piano lo dice già
per la fotografia di G3 ("da stimare con l'ISA v2", PIANO r. 506-507); C1 no. Aggiungere la stessa nota a C1.

## Risposte alle cinque domande

1. **Sì.** Il compilatore della fase 2 è D: `fase2/FRA-FPGA.md` r. 85 "X2. Divisione fra FPGA con copia ... come
   RepCut", e l'ISA consente un solo scambio per Vcycle (`ISA.md` r. 110: "una volta per Vcycle"; r. 133 ogni casella
   "esattamente una volta per Vcycle"). Con D il guadagno selettivo è 1,00: `RISULTATO.md` r. 114 "per D solo 1,00",
   r. 132 "il salto selettivo qui non aggiunge niente", r. 176 "in D il salto selettivo non aiuta", e r. 255 misurato
   1,0001 (rilievo 7).
2. **Sì.** `ISA.md` §2 punto 4 e §6 "Posti dell'host": l'host scrive ingressi e destinazioni degli scambi, non legge
   registri né memorie dei core; la lettura dei nomi a fine Vcycle (§6) è definita per il modello, senza un mezzo sulla
   FPGA. `CL.md` non esiste ancora. La fase 3 (PIANO r. 360-366) ha "CL, DMA, caricamento delle istruzioni", nessuna
   lettura dello stato. Nota che rafforza C1: l'obiettivo della fase 3, "PicoRV32 e Rocket piccolo sulla FPGA con lo
   stesso risultato di Verilator" (r. 355), ha già bisogno di leggere qualcosa dalla FPGA.
3. **Le stime sono ragionevoli, voce per voce** (C1 2,5-4; C2 5-7; C3 1,5-2; C4 1-1,5; C5 8-10 g): le somme delle righe
   tornano (C1, C2, C3, C4, C5 controllate), con i difetti dei rilievi 1, 4 e 5. Piani B: C1 (programma di scarico con
   `XSEND`), C3 (solo il driver), C4 (memoria divisa o 4 URAM), C2 (solo A, solo test sintetizzabili) stanno in piedi.
   Una nota sul piano B di C1, non un errore: oggi l'ISA carica il programma "una volta" (`ISA.md` r. 45); per caricare
   lo scarico fra due Vcycle e poi rimettere il programma serve una riga in più nell'ISA, oltre al runtime.
4. **Sì, nella sostanza.** `35211c7` (Gemmini) è delle 17:25:56 del 17/12, `9407c5b` (riparto dei registri) delle
   19:17:08; nell'albero di `35211c7` `registri.py` non c'è (`git ls-tree -r 35211c7`). Precisione: nel grafo nessuno dei
   due è antenato dell'altro (`git merge-base --is-ancestor` dà 1 in tutti e due i sensi): sono due rami paralleli,
   uniti dopo. "Prima" vale per l'ora e per il codice usato, che è quello che conta per C6a.
5. **Esatta solo in parte** (rilievo 3): sì per clock e reset che arrivano da fuori con fronti allineati e per i clock
   con porta; no, come è scritta, per clock e reset generati da registri del chip.

## Sezioni 1-4 della skill

**1. Architettura.** Nessun modulo o confine nuovo che altro codice chiama, tranne la porta host di C1, che è un
cambio di `CL.md` e dell'ISA. Seconda forma (design-twice) per C1: (A) porta dell'host sulle memorie e sui registri,
in RTL; (B) programma di scarico con `XSEND`, nessun RTL. A nasconde di più dietro una superficie piccola (una regola
"a motore fermo" nel contratto); B tocca ISA (ricarica del programma), runtime e tabella degli scambi. Scelta: A, come
il documento. Bandiere rosse: "split ownership" sul nome C6 (rilievo 6); "due modi per una cosa" fra C1 e la
scrittura dello stato richiesta da G3/U3 (PIANO r. 467, r. 471): C1 dice di coprirli, bene, va scritto in G3 e U3 che
usano C1. Rilievi: 1, 3, 4, 9.

**2. Qualità.** Programmi corti e leggibili; `lavori.csv` ha fine riga CRLF (`file lavori.csv`), il piano no: i
programmi lo reggono (uscite uguali), nessun effetto. Rilievi: 2, 5, 8.

**3. Test.** C1 ha le prove giuste (stato letto uguale al modello, scrittura e rilettura, niente effetti a motore in
corsa). Manca in C5 la prova con clock derivato e reset sincronizzato (rilievo 3). Manca in C7 il legame con le
immagini di F4.3 (rilievo 2). Nessun file di piano di test salvato (script assenti): il piano di test è questo
paragrafo.

**4. Prestazioni.** Riserva delle leve controllata sulle fonti (R1 `sovrapposizione/RISULTATO.md` r. 21; R2
`RISULTATI-RISVEGLIO.md` r. 25 e r. 103-107; R3 e R5 `VERIFICA.md` r. 123-124; margine 1,40-1,65 e 1,07-1,26
`RISULTATI-fase2.md` r. 31-32): numeri giusti. C5 ha un costo di velocità scritto (multiplexer per registro dei
domini lenti); in più il motore calcola tutta la logica lenta a ogni tick base: va misurato con C5.

## Uscite richieste dalla skill (in breve)

- **NOT in scope:** sezione 1 (58 righe) e sezione 3 (D1-D4) del CONTROLLO, se non dove toccano C0-C9.
- **What already exists:** vedi Scope Challenge A.
- **Diagramma (cammino critico dopo le aggiunte, caso alto, da `calendario.py`):**
  `F1.1..F1.8 → F2.3 → S3 → F3.0 → F3.1 → C1 → F3.2 → F3.3 → F3.4 → F3.5 → C6b → F3.6 → F4.3 → F4.4 → F4.5 → F5.3 → F6.2`
  (prima: `... F2.3 → F2.4 → ... → F2.7 → F3.4 ...`; C1 sposta il cammino da F2.4-F2.7 a F3.1-F3.3).
- **Modi di guasto:** C1 aggiunto dopo le 30 sintesi (1-2 sintesi in più, scritto); C5 che sbaglia di un ciclo in
  silenzio su clock derivati (rilievo 3, si vede con la prova giusta); margine della fase 5 superato (rilievo 1).
- **Parallelo fra thread:** come il calendario, con le correzioni dei rilievi 2 e 8.
- **Decisioni non risolte:** correzioni dei rilievi 1-9 proposte, "deciso da Claude, da rivedere"; nessuna applicata.
- **Review log:** script assente, non salvato.

## Esito

| CRITICO | ALTO | MEDIO | BASSO |
| --- | --- | --- | --- |
| 0 | 0 | 4 | 5 |

**PULITO** (zero CRITICO, zero ALTO). I numeri del documento escono dai programmi; i quattro MEDIO correggono il
margine della fase 5 (fino a circa 4 g in più nel caso alto), la dipendenza di C7 (0,5-1 g), l'esattezza di C5 sui
clock derivati e il guscio con più clock in C5.
