# Opzione pacchi: revisione delle correzioni del giro 4 sul codice (revisore indipendente, 22/12/2026)

Diff rivisto: `git diff 50d7c35d dab27740 -- lab/rtl-fpga/fase3a/pacchi lab/rtl-fpga/fase3a/risultati/pacchi
docs/rtl-fpga/fase3a/pacchi/RISULTATI-PACCHI.md`, cioè 6 file, +80 −25. Ho letto i rilievi del giro 4 in
`gstack/10b-*` e `gstack/10c-*`. Come chiesto, non ho letto `gstack/11-correzioni-codice-giro4.md`.

**Esito: PULITO.** Ci sono 0 CRITICO, 0 ALTO, 0 MEDIO e 2 BASSO provati. I 5 rilievi del giro 4 sono chiusi nel
codice e nelle prove, e le correzioni non rompono niente. I 2 BASSI sono sul documento e su un file di uscita:
- una frase dice che la prova chiede un caso che in realtà non controlla;
- una delle tre uscite di A2 è salvata solo in parte.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato.** Tutto è stato eseguito su questa macchina con `/home/claude/strumenti/venv/bin/python -I -B`, su una
  copia del commit dab27740. La copia è in `/tmp/rev12c.toXc/` (`git archive dab27740 lab/rtl-fpga
  docs/rtl-fpga/contratti`): il repo non è stato toccato. I miei programmi sono in `/tmp/rev12c.toXc/s/`.
  - `prova_pacchi.py 1000`: `PROVA PACCHI: OK`, esito 0, 5 min 33 s. Le 4 righe sono identiche a
    `risultati/pacchi/prova-pacchi.txt` (`diff` vuoto, a parte la riga `esito 0` che io ho stampato a parte).
  - `mutanti_pacchi.py 150`: `mutanti presi: 22 su 22`, esito 0, 15 min 25 s. Le 24 righe sono identiche a
    `risultati/pacchi/mutanti-pacchi.txt` (stesso discorso per `esito 0`).
  - Le tre prove di A2, rifatte (`a2/prova_impacchetta.py`, `a2/prova_misura.py`, `a2/prova_controllo.sh`):
    tutte OK con esito 0, poi confrontate con `risultati/pacchi/a2-prove.txt` (B2).
  - `s/gen.py`: conta, senza compilare, i contatori con next = sé stesso o = un altro contatore. Lo fa sugli stessi
    semi di `prova_contatori` e di `casi_apposta`.
  - `s/perseme.py` + `s/analizza.py`: rifanno il ciclo di `prova_contatori` sui 1.000 semi (stessa chiamata a
    `una`) e salvano il contributo di ogni seme. Poi dicono per ogni N da 1 a 1.000 se i controlli finali si
    fermerebbero.
  - `s/mut.py`, con N 150, cioè il N di `mutanti_pacchi.py`. Prova tre mutanti:
    - il secondo mutante di 10b M1 (`solo_non_contatori`);
    - il generatore senza i casi nuovi;
    - il generatore senza i casi nuovi insieme al mutante `next = sé stesso accettato`.
    Il codice cambiato si esegue al posto del modulo, e nessun file cambia.
  - Ho letto per intero `compila_pacchi.py` e le parti di `prova_pacchi.py` e di `mutanti_pacchi.py` che il diff
    cambia o chiama. Ho letto anche il ramo F = 1 di `fase2/compilatore/compila_fpga.py` (r. 199-201).
- **NON verificato:**
  - `prova_c64.py`: non l'ho rifatto, come chiesto;
  - chip veri diversi dal 64 core.

## Skill gstack

- Ho usato `review` in modalità full review, con `--all-specialists`.
- `gstack-review-precision select --all-specialists` dà "Dispatching 10 specialists". Però conta 6.145 righe,
  perché guarda tutto il ramo da 50d7c35d (c'è anche un merge) e non solo i 6 file del diff.
- In questo contesto non ho uno strumento per lanciare altri agenti. Ho quindi applicato io:
  - la checklist principale;
  - le liste che toccano questo diff: testing, cross-cutting e gate integrity;
  - il controllo dei casi limite (edge-case audit), nel testo, senza sottoagente.

  Security, data-migration, api-contract, design, performance e state-machines non hanno niente a cui applicarsi:
  sono prove e documento, senza rete, dati o interfaccia. Per gstack la revisione è registrata come
  `completed:false`, con `specialists: {}`.
- **Revisore esterno:** Codex non è installato (`CODEX_MODE: not_installed`), quindi la skill non ha un revisore
  esterno. Questo rapporto è la seconda opinione indipendente: ho ricevuto solo i file e la domanda.
- **Passi saltati:** la skill all'avvio propone l'aggiornamento di gstack (1.111.7.0 → 1.113.1.0) e la domanda
  sulla telemetria. Non li ho fatti: servono domande all'utente, e l'aggiornamento cambierebbe la macchina.
- **Gate scan (`gstack-gate-diff 50d7c35d`):** nessun hunk nei 6 file del diff. I 3 hunk segnalati sono fuori dal
  diff (`core-v4`, `fase3/aws`, `n5-clock`). Ho letto a mano l'unica relazione di una soglia del diff: in
  `prova_pacchi.py` r. 420 la soglia passa da `n >= 50` a `n >= 100`. È giustificata da una misura (domanda 3), quindi
  non è un rilievo.
- **Etichette di gstack:** B1 e B2 sono "INFORMATIONAL" (documento e uscita salvata). Nessun programma è
  sbagliato.

## Risposte alle domande

1. **Il generatore mette davvero contatori con next uguale a sé stesso o a un altro contatore: sì.**
   `s/gen.py`:

   ```
   semi 10000+[0,1000): next=se 928, next=altro contatore 882, circuiti con almeno uno 726, primo seme se 0, primo seme altro 0; in N=100: 206, N=150: 307
   semi 50000+[0,300): next=se 300, next=altro contatore 300, circuiti con almeno uno 229, primo seme se 1, primo seme altro 0; in N=100: 211, N=150: 307
   ```

   - Sui 1.000 semi di `prova_contatori` ci sono 1.810 contatori il cui next è un contatore.
   - Tutti i 1.000 circuiti passano i controlli di `una`: esecuzione contro l'interprete, FPGA giusta e `uguali`.
   - Dei 1.769 contatori presi come next, 1.518 finiscono in `non_accettati`. Gli altri sono in bus ignorati, che
     `non_accettati` non guarda.
   - Il caso è nei circuiti cattivi: con `cattivi=False` vale `k = 1.0`, cioè sempre `xor`, e quei semi non cambiano.
   - Però la prova **non chiede** che il caso compaia, anche se il documento e il docstring lo dicono: è B1.
2. **Il caso `anticipa/x` con F 1 è giusto: sì.**
   - `compila_pacchi.py` r. 107 ferma i nomi riservati solo con `F > 1`.
   - Con F = 1, `compila_fpga` della fase 2 (r. 199-201) chiama `compila.compila` senza `anticipa`. Quindi nessun
     registro `anticipa/<n>` può scontrarsi con un nome del chip, e la frase del documento "con F > 1" è vera.
   - Il caso nuovo di `casi_apposta` (r. 342-349) usa `una`, cioè esegue il programma contro l'interprete, controlla
     le FPGA e `uguali`. Si ferma se l'opzione dà `ErrorePacchi`, che `una` non prende, o se non compila
     (`None` → `Sbagliato`).
   - La prova intera passa (domanda 5).
3. **La soglia N 100 è giusta: sì.** `s/analizza.py` sui contributi dei 1.000 semi:

   ```
   N >= 100 che si fermerebbero su codice giusto: []
   N piu grande sotto 100 che si fermerebbe: 59 motivi: ['doppi']
   primo N da cui nessun controllo si ferma più: 60
   ```

   - Con il generatore nuovo, nessun N fra 100 e 1.000 si ferma su codice giusto. Questo vale per tutti i
     controlli: per F, bus divisi, catene, interni, zeri, doppi, fuori regola e alfa.
   - Il caso di 10c B1 (N da 50 a 59) è chiuso.
   - Fra 60 e 99 i controlli passerebbero anche senza soglia, quindi la soglia a 100 lascia un margine. Il docstring
     e il documento dicono da quale N valgono.
   - I totali per seme coincidono con la corsa intera: 3.794 registri nuovi, 900 bus divisi, 448 circuiti con catene,
     35 casi di alfa, e per F `{4: (261, 1091), 8: (256, 1619), 1: (220, 372), 2: (263, 712)}`.
4. **I 2 mutanti nuovi sono presi per il motivo giusto: sì.**
   - **`next = sé stesso accettato`:** è proprio il mutante di 10b M1 (`and d['next'] != i0`). Il resto di `na` è
     uguale riga per riga a `non_accettati`. La prova si ferma con
     `ErrorePacchi: impacchettamento: b0/tl2axi4/count_10: è il next diretto di b0/tl2axi4/count_10`, cioè un
     contatore con next = sé stesso.
   - **`anticipa/ riservato anche con F 1`:** si comporta come il mutante di 10b B2 (`if riservati:`). Scatta solo
     con F = 1 e un registro `anticipa/`, e l'unico caso così è quello nuovo di `casi_apposta`.
   - **Il secondo mutante di 10b M1 (`solo_non_contatori`, `and i0 not in ids`), non messo nella lista: ora è preso
     anche lui.**
     `mut.py solo_non_contatori 150` → `PRESO ErrorePacchi: impacchettamento: b0/tl2axi4/count_10: è il next diretto
     di b0/tl2axi4/count_10 (59 s)`.
5. **`a2-prove.txt` e i numeri del documento sono quelli delle uscite: sì per i numeri. Il file `a2-prove.txt` è
   vero ma incompleto (B2).**
   - Documento e uscite:
     - 3.794, 900, 448: uguali a `prova-pacchi.txt` e alla mia corsa;
     - 285 e "22 su 22": uguali a `mutanti-pacchi.txt` e alla mia corsa;
     - "1 MEDIO e 4 BASSI" del giro 4: tornano con 10b (M1, B2, B3) e 10c (B1, B2);
     - la frase sul giro 2 ("3 sono sulle prove") ora torna con 10c B2.
   - Nel documento non restano numeri vecchi (3.780, 836, 431, 283, 20 su 20): `grep` vuoto.

## Rilievi

### Confermati (errori provati)

**B1 — BASSO (gstack: INFORMATIONAL, 9/10). Il documento e il docstring dicono che la prova chiede almeno un
contatore con next = sé stesso o un altro contatore, ma la prova non lo controlla.**

- **Cosa dicono.** `RISULTATI-PACCHI.md` r. 25-34: "Sul totale di tutti i circuiti vuole almeno un caso di ognuno di
  questi (...): ... un contatore con next uguale a sé stesso o a un altro contatore". Il docstring di
  `prova_pacchi.py` (r. 16) dice lo stesso: "con N da 100 in su la prova chiede che ognuno compaia almeno una
  volta".
- **Cosa fa la prova.** `prova_pacchi.py` r. 420-426 controlla solo
  `('bus_divisi', 'con_catene', 'interni', 'zeri', 'doppi', 'fuori_regola', 'alfa')` e il conto per F. In `conti`
  non c'è nessuna chiave per il next diretto.
- **Prova.** Ho tolto i casi nuovi dal generatore (`if k < 0.0` / `elif k < 0.0`, nel processo):

  ```
  $ python -I -B s/mut.py DIR gen_senza_next 150
  gen_senza_next N=150: la prova PASSA (SFUGGE se è un mutante) (120 s)
  $ python -I -B s/mut.py DIR gen_senza_next+next_se_stesso 150
  gen_senza_next+next_se_stesso N=150: la prova PASSA (SFUGGE se è un mutante) (118 s)
  ```

  Quindi la prova passa anche se il caso sparisce. Allora il mutante di 10b M1 torna a sfuggire, e nessun controllo
  di presenza se ne accorge.
- **Perché BASSO.** Oggi il caso c'è (1.810 contatori, domanda 1) e il mutante è preso, quindi il codice è difeso. A
  restare non è un programma sbagliato, ma una frase falsa nella parte "MISURATO" del documento.
- **Correzione**, una di queste:
  - contare in `prova_contatori` i contatori il cui next è un contatore, e metterli nella lista dei controlli di
    presenza;
  - oppure togliere la riga dal documento e dal docstring.

**B2 — BASSO (gstack: INFORMATIONAL, 8/10). `risultati/pacchi/a2-prove.txt` tiene solo le ultime 2 delle 28 righe di
`prova_impacchetta.py`, senza dirlo.**

- **Cosa dice.** Il documento (r. 41) dice "uscite in `risultati/pacchi/a2-prove.txt`", e il file si presenta come
  "prove di A2 rifatte".
- **Prova.** Ho rifatto le tre prove con la stessa forma del file:

  ```
  $ tail -n +2 a2-prove.txt | diff - /tmp/rev12c.toXc/a2.out
  1a2,28
  > caso a mano: 2 registri nuovi (16 e 1 bit), uguali per struttura e per 20 semi x 20 cicli
  > si ferma (interno): x/tl2axi4/count_2: contatore interno
  ...
  > misura si ferma (due padroni): p: i suoi contatori stanno in FPGA diverse [3, 5]
  ```

  Le 2 righe salvate sono identiche alle mie (r. 29-30). Le uscite di `prova_misura.py` e di `prova_controllo.sh`
  sono intere, e i tre esiti (0) tornano.
- **Perché BASSO.** Nessun risultato cambia: le tre prove passano davvero. Il file però non è "l'uscita" della
  prova, ma un estratto non dichiarato.
- **Correzione**, una di queste:
  - salvare l'uscita intera;
  - oppure scrivere nell'intestazione che di `prova_impacchetta.py` ci sono solo le ultime 2 righe.

### Corretti (i rilievi del giro 4 sono chiusi)

1. **10b M1 (contatori con next diretto preso da un contatore mai generati): chiuso.**
   - Il generatore li produce: 1.810 su 1.000 circuiti.
   - Tutti i circuiti compilano e sono giusti.
   - Sono presi tutti e due i mutanti di 10b: `next = sé stesso accettato` (nella lista) e `solo_non_contatori`
     (provato da me).
   - Resta B1: la presenza del caso non è controllata.
2. **10b B2 (F = 1 con `anticipa/` non provato): chiuso.** C'è un caso apposta che deve compilare ed essere giusto,
   e il mutante è preso (domande 2 e 4).
3. **10b B3 (uscite di A2 non salvate): chiuso in parte.** Ora sono salvate, ma una è parziale (B2).
4. **10c B1 (N da 50 a 59 si ferma su codice giusto): chiuso.** Con la soglia a 100 nessun N fra 100 e 1.000 si ferma
   (domanda 3), e la soglia è scritta nel docstring e nel documento.
5. **10c B2 (conteggio dei rilievi del giro 2): chiuso.** Ora c'è "3 sono sulle prove, 1 sulle memorie
   `anticipa/`", che torna con 06b e 06c.
6. **Le correzioni non rompono niente.**
   - Le due corse danno uscite identiche a quelle salvate.
   - I 1.000 semi di `prova_contatori` e i 300 di `casi_apposta` passano i controlli di `una`.
   - `compila_pacchi.py` non è cambiato (`git diff 50d7c35d dab27740 -- lab/rtl-fpga/fase3a/pacchi/compila_pacchi.py`
     vuoto).
   - Il cambio del generatore tocca solo i circuiti cattivi.
   - Il mutante `alfa ignorato` è preso ora al seme 0 invece che all'84. Lo 0 è un multiplo di 7, quindi è un seme con
     alfa ≠ 1 e KaHyPar: il motivo resta quello giusto.

### Aperti

Nessun CRITICO, ALTO o MEDIO. Restano da correggere, o da scrivere con il motivo, i 2 BASSI B1 e B2. Poi la
correzione ripassa da un revisore nuovo.

## Comandi

```
T=/tmp/rev12c.toXc; P=/home/claude/strumenti/venv/bin/python
git archive dab27740 lab/rtl-fpga docs/rtl-fpga/contratti | tar -x -C $T
cd $T/lab/rtl-fpga/fase3a/pacchi
$P -I -B prova_pacchi.py 1000                 # OK, uguale al file salvato
$P -I -B mutanti_pacchi.py 150                # 22 su 22, uguale al file salvato
$P -I -B $T/s/gen.py $T/lab/rtl-fpga/fase3a/pacchi
$P -I -B $T/s/perseme.py $T/lab/rtl-fpga/fase3a/pacchi 0 500 $T/perseme_0.json      # e 500 1000
$P -I -B $T/s/analizza.py $T/perseme_0.json $T/perseme_500.json
$P -I -B $T/s/mut.py $T/lab/rtl-fpga/fase3a/pacchi solo_non_contatori|gen_senza_next|gen_senza_next+next_se_stesso 150
cd ../a2 && $P -I -B prova_impacchetta.py; $P -I -B prova_misura.py; bash prova_controllo.sh
```

## Esito

Un giro: CRITICO 0, ALTO 0, MEDIO 0, BASSO 2 (B1, B2). **PULITO** (zero CRITICO e zero ALTO provati).
