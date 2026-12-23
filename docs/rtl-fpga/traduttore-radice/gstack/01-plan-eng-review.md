# gstack `plan-eng-review` del piano "traduttore, radice" (23/12/2026)

Bersaglio fisso: `docs/rtl-fpga/traduttore-radice/PIANO.md` (HEAD 08f61c85, file non ancora in git).
Skill letta per intero (`/tmp/gstack/plan-eng-review/SKILL.md` e `sections/`: checklist, preamble, review-sections) e
applicata a mano da un'altra istanza di Claude. Gli script di gstack (telemetria, registri, `codex`, domande) non sono
stati eseguiti: dove la skill farebbe una domanda ho scelto io e ho scritto "deciso dal revisore, da rivedere".

**Verdetto: NON pulito. 2 CRITICI, 6 ALTI, 5 MEDI, 2 BASSI, tutti provati.**
L'idea di fondo regge: per i due critici ho provato una correzione e funziona. Vanno corretti il piano e il criterio
prima di partire, non la strada.

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO qui, sonda `/tmp/p` non cambiata, banco mio in `/tmp/rev_gstack_piano/`, semi 3 e 5, 200 tick, modi
v2 e v0 se non scritto altro):
- le 26 forme con la sonda, con il convertitore di oggi e con i 4 guasti di 5.1;
- circa 60 piccoli Verilog scritti da me; PicoRV32 (non è fra i 22 chip);
- una parte della prova a caso con la sonda (stessi semi, esiti di oggi letti dal repo): tabella in fondo;
- una correzione di prova per i rilievi 1, 2, 5 e 6, messa in memoria sopra la sonda.

NON verificato:
- i 22 chip pubblici: **non convertiti**. Ho solo controllato con `grep` che ogni top e ogni porta di clock della tabella
  esista nei sorgenti scaricati (ci sono tutti);
- la prova a caso intera, i test automatici di N5, `due_pico`, `async_fifo`, Q5;
- il passo 6 (nomi dall'albero di Verilator): nella sonda non c'è;
- tempi e memoria su GitHub; stime dei piani B1-B3.
- Per una ricerca nel repo mi è comparsa una riga del rapporto 02 (tempo di installazione). Non ho aperto quel file; il
  dato l'ho rifatto dalle date dei file.

## Rilievi provati

### 1. CRITICO: valore sbagliato in silenzio sui registri di tipo array o struct
Piano, riga 85: "ogni registro riceve il valore iniziale del suo segnale". Nella sonda (`radice2.py`, righe 142-144) lo
riceve solo un registro di tipo intero. Un array packed, una struct packed o una memoria scritta tutta insieme non lo
ricevono, e la sonda non si ferma. circt li sostituisce con la costante, come prima. Oggi queste forme **si fermano**;
con "radice" i controlli che le fermavano sono tolti (passo 7).

```verilog
module q(input clk, input we, input [3:0] x, output [3:0] o0, output [3:0] o1);
  logic [1:0][1:0] pk; reg [3:0] z = 4'd0;
  always @(posedge clk) if (we) pk <= 4'd6;
  always @(posedge clk) z <= x;
  assign o0 = pk; assign o1 = z;
endmodule
```

| Forma | oggi | radice |
| --- | --- | --- |
| `pk` qui sopra | fermato | **DIFFERENZA** 4 su 4, tick 0: interprete 0x6, Verilator 0x0 |
| struct packed, `if (we) s <= 4'd6` | fermato | **DIFFERENZA** 4 su 4: 0x6 contro 0x0 |
| `reg [3:0] mm [0:3]`, `if (we) mm <= '{6,5,6,5}` | fermato | **DIFFERENZA** 4 su 4: 0x5 o 0x6 contro 0x0 |
| array packed con reset asincrono, `if (rst) pk <= 10; else pk <= pk` | fermato | **DIFFERENZA** 4 su 4: 0xa contro 0x0 |
| array packed con `negedge rst_n`, `cfg <= 8'hA5` | fermato | **DIFFERENZA** 4 su 4: 0xa5 contro 0x0 |

Li trova anche la prova a caso: `fuzz_n5` seme 1, casi 65 e 220 (oggi fermati, con la sonda diversi al tick 0).

Seguire il piano alla lettera non basta: se si mette il valore iniziale su un registro-array, il convertitore si ferma
(`converti.py:1750`, "registro-array … con valore iniziale: non supportato in v0"), quindi si fermerebbero anche le
memorie normali che oggi passano, e il passo 7 dice "resto uguale a oggi".

**Correzione provata:** scrivere il valore iniziale anche sui registri di tipo array e struct (intero largo quanto il
tipo) e toglierlo solo dopo l'ultimo passo di circt, quando nessuno può più piegare il registro. Risultato: le 5 forme si
fermano con un messaggio, le memorie normali passano ancora (`m[x] <= 5` e memoria a byte: 0 differenze). Per farle
**passare** serve che il convertitore sappia trattare registri array e struct: è un lavoro in più, da scrivere nella
sezione 4 (deciso dal revisore, da rivedere). Le 5 forme vanno aggiunte ai file di 5.1 o 5.2.

### 2. CRITICO: un secondo `llhd-deseq` crea registri dopo la Modifica 2
Il piano mette Modifica 2 e verso del fronte "nello stesso punto", dopo `llhd-deseq` (passi 4 e 5). Ma il passo 7 lascia
uguale il resto, e `PASSI_CIRCT_OPT` (`converti.py:30`) rifà `--llhd-deseq`. Se nel blocco c'è un registro morto senza
reset, il primo giro non trasforma il processo e il secondo sì: quel registro non passa mai dai passi 4 e 5.

- **Valore sbagliato in silenzio, anche con il rilievo 1 corretto:**
  `logic [1:0][1:0] h; reg [1:0] l; always @(posedge clk or posedge rst) if (rst) h <= 4'd5; else begin l <= x[1:0]; end`
  → DIFFERENZA 4 su 4, tick 0: 0x5 contro 0x0 (oggi fermato).
- **Regressione passa → fermato** (vietata da 5.2): dei 36 casi che oggi passano fra i primi 600 di `fuzz_n5`, la sonda ne
  ferma **6** (289, 294, 453, 498, 562, 563), con "reset attivo basso non scritto come negedge" o "clock in discesa non
  scritto come negedge". Forma minima: `reg r1 = 0; reg [1:0] l; always @(posedge clk or negedge rst_n) if (!rst_n)
  r1 <= 1; else begin l <= x[1:0]; r1 <= r1 + 1; end`, con `l` mai letto.

**Correzione provata:** ripetere dentro i nostri passi `llhd-sig2reg, cse, canonicalize, llhd-hoist-signals` e poi
`llhd-deseq`, **sempre seguito dalla Modifica 2 e dal conto delle inversioni**, finché nasce qualche registro nuovo.
Risultato: 36 casi su 36 passano, l'array si ferma, le 26 forme restano uguali (24 passano). Da scrivere nel piano anche
la regola che chiude il buco: ogni `seq.firreg` nel testo finale deve avere il nostro segno; se uno non ce l'ha, ci si ferma.

### 3. ALTO: il guasto "tolta la Modifica 1" non fa fallire nessun file
Piano, righe 127-128: "ogni guasto deve far fallire almeno un file". Messi i 4 guasti nella sonda, sulle 24 forme che
passano:

| Guasto | File che falliscono (su 24) |
| --- | --- |
| tolta la Modifica 1 | **0** |
| tolta la Modifica 2 | 6 |
| verso del fronte invertito | 7 |
| testo di circt al posto del testo unico | 6 |
| tolte tutte e due le modifiche (controllo mio) | 10 |

La Modifica 2 della sonda mette 0 da sola quando il segnale non ha un valore. Così com'è scritto, 5.1 risulterebbe falso
("Non riesce", si passa al piano B) anche con tutto giusto, oppure si cambierebbe la regola dopo aver misurato.

**Correzione:** aggiungere a 5.1 il file `reg [3:0] h; reg [1:0] l; always @(posedge clk or posedge rst) if (rst) h <= 5;
else begin l <= x[1:0]; end`: con il guasto 1 fallisce (0x5 contro 0x0), senza guasto passa. Attenzione: con la correzione del
rilievo 2 anche questo file passa senza Modifica 1, come tutte le forme e i 36 casi. Allora la Modifica 1 potrebbe non
servire più: o si trova un file che la richiede, o si toglie (meno codice) insieme al suo guasto. Va deciso prima di misurare.

### 4. ALTO: il confronto non guarda i registri a pezzi né quelli spariti
Piano, riga 119: "stato (registri e memorie) e uscite a ogni tick". Un registro diviso in pezzi resta senza nome e il
banco non lo confronta (`converti.py:1726`, "non confrontato con Verilator"). **7 dei 24 file che "passano" hanno 0
registri confrontati**: `pm_nome_V_array`, `pm_nome_V_c56_3`, `pm_nome_V_r55_varianti`, `pm_gen_registro_prestato`,
`pm_pezzo_costante_line_da_argomento`, `r65_conta_line`, `x_init_pezzi`. Sono proprio quelli sul valore iniziale perso.

Prova che un errore passa:
- registro `h = 6` scritto a pezzi e mostrato in uscita solo al tick 4000, con la Modifica 2 tolta: a 200 tick "0
  differenze" (1 registro confrontato, 2 no); a 4200 tick DIFFERENZA, 0x0 contro 0x6;
- registro senza valore iniziale tolto da circt, con le due modifiche tolte: a 200 tick "0 differenze" (il registro non
  c'è più e nessuno lo dice); a 4200 tick DIFFERENZA, 0x6 contro 0x0.

**Correzione:** la tabella dei numeri di segnale (passo 3) dice già a quale registro e a quali bit va ogni pezzo: ricomporre il
registro e confrontarlo. Un file passa solo se i registri confrontati sono tutti quelli scritti in un blocco con fronte
nell'albero di Verilator; quelli che mancano si stampano (`solo_verilator` esiste già, `banco2.py:239`).

### 5. ALTO: con "uguaglianza stretta" PicoRV32 risulta diverso, oggi e con radice
Riga 120: "uguaglianza stretta". PicoRV32, 1000 tick, seme 1: DIFFERENZA al tick 65 su `alu_out_q` (0x4a2 contro 0x0) **sia
oggi sia con radice**. Non è un errore del convertitore: il sorgente scrive `alu_out = 'bx`. Per questo N5 usa la maschera
P1 su PicoRV32 (`PROGETTO-n5.md`, D9; `risultato_due_pico.txt`). Il piano non ne parla. Ogni chip pubblico con un `'bx` può
risultare "diverso" e far fallire 5.3 per un motivo sbagliato.

La maschera di oggi però non va bene per questa prova: la copia 1 ha anche i valori iniziali a caso, quindi copre proprio
gli errori che si cercano.

**Correzione provata:** maschera con una copia 1 fatta con `--x-assign 1 --x-initial 0`, dove cambiano solo gli `'bx`
scritti nel sorgente. PicoRV32: 0 differenze, 150 registri, **329.544** bit liberi contro 1.395.783 della maschera di oggi.
Da fissare prima: prima il confronto stretto; se la differenza sta solo su bit che cambiano fra le due copie, l'esito è
"passa con maschera", contato a parte con il numero di bit liberi (deciso dal revisore, da rivedere).

### 6. ALTO: il testo unico ferma design che oggi passano
Passo 1 del piano. Due forme, tutte e due "passa → fermato", vietato da 5.2:
- **`` `default_nettype none `` passa da un file all'altro.** Verilator lo riporta a `wire` all'inizio di ogni file
  (`V3ParseImp.cpp:499`), nel testo unico no. Primo file con `` `default_nettype none ``, secondo con un filo implicito
  (`assign impl = …`): oggi 0 differenze, con radice "use of undeclared identifier 'impl'".
- **Codice solo per il simulatore dentro `` `ifdef VERILATOR ``.** Ora circt lo legge. Con `$c("…")`, con un `$display` in
  un blocco con clock e con un contatore `initial` + `always_ff`: oggi 0 differenze, con radice fermati tutti e tre.

**Correzioni provate:** (a) mettere un piccolo file con `` `default_nettype wire `` fra un file e l'altro nella riga di
`verilator -E -P`: passa, 0 differenze; (b) se circt rifiuta il testo unico, riprovare con `verilator -E -P -UVERILATOR`: tutti e
tre i casi passano con 0 differenze. La (b)
rimette in gioco i design con due circuiti diversi nei due rami: va usata solo con il confronto fatto e con un avviso
(deciso dal revisore, da rivedere).

### 7. ALTO: 5.3 può riuscire con zero chip confrontati, e l'elenco delle forme fermate è incompleto
Riga 175: "0 chip diversi, e nessun chip che oggi passa e con radice si ferma", senza soglia. Un convertitore che si ferma
su tutti e 22 i chip rispetta questo criterio, e 5.4 direbbe "Riesce".

Non è un caso teorico. La sezione 4 non elenca queste forme comuni, che si fermano **oggi e con radice** (provate una per una):
- un ciclo `for` dentro un `always`, anche combinatorio;
- registri con e senza reset nello stesso blocco con reset asincrono;
- struct packed, scritta intera o a campi;
- array packed, scritto con un indice variabile o a elementi (`p[0] <= x`);
- pezzi di un'uscita assegnati dentro un `generate` (`assign o0[4*i +: 4] = k`);
- array di istanze (`s u [1:0] (…)`);
- file con e senza `` `timescale `` nello stesso design;
- `initial` a pezzi (`k[1:0] = 2; k[3:2] = 1;`).

**Correzione:** completare la sezione 4 e fissare ora un minimo. Propongo: 5.3 vale come misura se almeno **5** chip arrivano al
confronto, di cui almeno 1 a due clock e almeno 1 in SystemVerilog. Sotto il minimo l'esito è "forme riuscite, chip veri non
misurati", non "Riesce" (deciso dal revisore, da rivedere).

### 8. ALTO: tolto il controllo sulle `interface`, il criterio 5.2 fallisce di sicuro
Il passo 7 toglie `stato_senza_iniziale`, che ferma anche i registri dentro una `interface`. Con la sonda passano la
conversione, ma Verilator non mostra quelle variabili al banco (elenco letto: ci sono solo le porte del top). L'esito è
"nome non trovato", cioè *diverso* (riga 121), e 5.2 vieta "qualunque cosa → diverso".

Prova: `y_if2.sv` e `y_ifin.sv` (controesempi del giro 10, già in 5.2): oggi fermati, con radice "mancano in Verilator
['b_r']". Prova a caso `fuzz_n5`, casi 60-229: 14 casi fermato → diverso, tutti per questo.

**Correzione:** tenere questa fermata (non indovina niente, è una forma non supportata) e aggiungerla alla sezione 4.

### 9. MEDIO: "istanza e posizione" non basta per i nomi
Passo 6, riga 92. In un `generate for` tutte le copie hanno la stessa istanza e la stessa posizione. Con 4 copie di `f[i].k`
la tabella della sonda dà `f_0.k`, `f_1.k`, `f_2.k`, `f_3.k`, tutte a (5,15). Oggi e con la sonda l'esito è "nome non trovato",
cioè *diverso*. **Correzione:** abbinare per istanza, posizione **e indici del generate** letti dal nome di circt fra i soli candidati a
quella posizione; se ne resta più di uno, non dare il nome e dirlo. Aggiungere a 5.1 un `generate for` con registri, uno con
memorie e uno con istanze.

### 10. MEDIO: `posedge` di un reset negato, valore diverso con le opzioni normali di Verilator
Oggi questa forma si ferma apposta (D6). Con radice passa, con il valore che Verilator dà **solo** con `--public-flat-rw`.
Senza quell'opzione, che è il caso normale di un cliente: `wire rst = ~rst_n; always @(posedge clk or posedge rst) …` dà
0x5 contro 0x0 al tick 0, in 9 corse su 9 (3 design, 3 semi). Il piano lo misura ma "non fa parte del criterio" e l'utente non riceve
nessun avviso. **Correzione:** il convertitore scrive un avviso con il nome del registro e la scelta del riferimento si porta
a Mirco come decisione. A favore della scelta del piano: per lo standard il passaggio da X a 1 è un
`posedge` (IEEE 1800, a memoria: non l'ho riletto qui).

### 11. MEDIO: in 5.3 i reset non sono fissati e il banco li cambia troppo spesso
La tabella dà i clock ma non i nomi dei reset; un reset non dichiarato al banco cambia a caso a ogni tick. Anche dichiarato,
cambia con probabilità 5% (`banco2.py:298`): in 1000 tick, il tratto più lungo senza reset attivo alto è **58, 45 e 64** tick con i
semi 1, 2, 3. SHA-256 ha 64 passi per blocco: quasi mai arriva in fondo. **Correzione:** scrivere ora nome e verso del
reset di ogni chip, usare una probabilità più bassa (per esempio 0,5%) e riportare per ogni chip quanti stati diversi si sono visti
(`stati_diversi` c'è già).

### 12. MEDIO: il criterio non dice quando si smette di correggere
5.3: se l'errore è nostro "si corregge e si rifanno 5.1 e 5.2", senza limite; per 5.1 non è scritto se conta la prima misura o quella dopo
le correzioni (5.4: "Non riesce: 5.1 falso"). Così 5.3 non può mai dare "no" per colpa nostra, e dopo la prima correzione i 22
chip non sono più una prova alla cieca. **Correzione:** riportare sempre l'esito della **prima** corsa accanto a quello finale, il numero di
correzioni e il limite di 5 giri di `CLAUDE.md`.

### 13. MEDIO: la 15ª forma è più larga di come è descritta
Il piano (righe 18-20) parla di un registro scritto a pezzi "da due `always`". Ne basta **uno** che scriva solo una parte dei
bit: `reg [3:0] n = 4'd9; always @(posedge clk) if (a) n[1:0] <= x[1:0];` → oggi DIFFERENZA 4 su 4 (0x8 contro 0x9), con radice 0
differenze. È una forma comune ed è nel convertitore che il ramo usa adesso. **Correzione:** aggiornare il testo, aggiungere il file a 5.1 e
dirlo a Mirco, perché riguarda anche i lavori in corso sul convertitore di oggi.

### 14. BASSO: GitHub vuole il sì di Mirco, e un tempo è senza etichetta
`CLAUDE.md`, Autorizzazione, punto 1: l'uso dei minuti di GitHub Actions vuole un sì. La riga 211 lo fa scattare da solo oltre 90
minuti. "5-10 min" di installazione non è marcato né MISURATO né STIMATO: qui sono stati 4 minuti e 54 secondi (date dei file
in `strumenti`, 09:15:33-09:20:27), su GitHub non è misurato.

### 15. BASSO: una variabile `real` chiude il programma di confronto
Con `real r;` nel modulo, il runtime di Verilator fa "Unsupported format (vpiHexStrVal) … Aborting" e il processo muore, oggi e con radice.
**Correzione:** un processo per chip, e una fine improvvisa contata come esito a parte, non persa.

## Punti confermati
- 14 forme su 14 sbagliate oggi in almeno un file; 24 file su 26 con DIFFERENZA, 2 fermati.
- Sonda: 24 su 26 con 0 differenze, 2 fermati per nome ripetuto.
- Passi di circt: stessi nomi e stesso ordine di `circt-verilog`; testo finale uguale su 65 design su 67. Diversi solo di forma
  PicoRV32 (che passa con la maschera del rilievo 5) e uno con una union.
- PicoRV32: 142 registri oggi, 150 con radice, cioè 8 in più come scritto.
- Verso del fronte: 5 design con 1, 2 o 3 inversioni, anche attraverso sotto-moduli, 0 differenze; altre 4 varianti si fermano.
- Gli esiti salvati valgono come "oggi": i 36 casi accettati di `fuzz_n5`, rifatti, danno 36 uguali. I conti dei 2.200 casi tornano.
- Tempo per caso: con il runtime già compilato 2,0-2,5 s con un modello; i 3-4 s del piano con due modelli sono plausibili.
- Tutti i top e le porte di clock della tabella 5.3 esistono.

## Come ho applicato la skill

**Scope gate.** Bersaglio dato esplicitamente: nessuna domanda.
**Preflight.** Script, brain, Aside e learnings non eseguiti. Nessuna ricerca web: ogni dubbio si decideva provando gli strumenti.
`TODOS.md` non esiste. Storia: 5 giri di "prova mirata" non puliti, ognuno con forme nuove; è il motivo per cui ho cercato forme nuove
e non solo riletto le 26.

**Passo 0, Scope Challenge.** Pochi file nuovi (`radice.py`, nomi, innesto, banco): sotto la soglia di complessità, ambito accettato
com'è. Possibile taglio: la Modifica 1 (rilievo 3).
- REALITY: premise-table finding, 9 premesse controllate, 7 vere, 2 da correggere (rilievi 4 e 13) PIANO.md:18, :119
- REALITY: already-done pass, nessun lavoro uguale nel ramo PIANO.md:21
- REALITY: surface-check finding, i passi esistono ma `llhd-deseq` gira due volte converti.py:30
- REALITY: binding-decisions finding, D9 (maschera) e D6 (fermata) di N5 cambiate senza dirlo PROGETTO-n5.md:144
- REALITY: numbers pass, 26 file, 2.200 casi, 8 registri rifatti PIANO.md:14
- REALITY: deferred-asks pass, i limiti del fondatore ci sono tutti PIANO.md:199
- REALITY: pr-count pass, nessuna pull request PIANO.md:7
- REALITY: contract-assumptions finding, `default_nettype` per file V3ParseImp.cpp:499

**1. Architettura** (rilievi 1, 2, 6, 10).

```
file del cliente ─┬─> Verilator (riferimento) ───────────────────────────────┐
                  └─> verilator -E -P ──> testo unico                        │
                       [6: default_nettype, ifdef VERILATOR]                 │
                                 v                                           │
                       circt-verilog --ir-llhd ─> Modifica 1                 │
                                 v                                           │
                       llhd-deseq ─> Modifica 2 + verso del fronte           │
                       [1: niente per array e struct]                        │
                                 v                                           v
                       resto dei passi ─> circt-opt ─> Convertitore2 ─> confronto
                       [2: secondo llhd-deseq, registri senza Modifica 2]    [4, 5]
```

Due forme a confronto: A) il piano, con la Modifica 2 in un punto solo; B) un giro unico "deseq + Modifica 2 + verso", ripetuto
finché nasce qualcosa, e nessun `llhd-deseq` dopo. Scelta B: una regola sola in un posto solo, niente secondo percorso. Difetto
trovato nella forma A: due modi di creare un registro. Provata anche l'opzione `--sroa` di circt: non aiuta (stessi esiti).

**2. Qualità del codice.** La sonda lascia passare in silenzio le righe di `llhd.sig` che non riconosce; il piano lo vieta già (riga 98).
Va aggiunto il controllo finale del rilievo 2. Riuso: `banco2`, `prova2`, generatori della prova a caso, senza copie.

**3. Test** (rilievi 3, 4, 5, 7, 8, 9, 11, 12, 13).

```
[+] testo unico            [★★ 26 file]  [GAP] più file con default_nettype; codice solo VERILATOR
[+] Modifica 1             [GAP] nessun file la prova da sola
[+] Modifica 2  interi     [★★ 6 file]   [GAP] un solo always che scrive una parte dei bit
                array      [GAP] 5 forme sbagliate in silenzio
                2° deseq   [GAP] registro morto nello stesso blocco
[+] verso del fronte       [★★ 7 file]   [GAP] sotto-moduli, 2 e 3 inversioni (provati qui: giusti)
[+] nomi                   [GAP] generate for: registri, memorie, istanze
[+] confronto              [GAP] registri a pezzi, registri spariti, bit X
```

File da aggiungere (tutti scritti in questo rapporto): le 5 forme del rilievo 1; le 2 del rilievo 2; quello del rilievo 3; i 2 "tick
4000" del rilievo 4; i 4 del rilievo 6; i 3 generate del rilievo 9; quello del rilievo 13. Nessun test vecchio da togliere in più.
Nella prova a caso, riportare i casi **confrontati**, non solo i casi: oggi sono 685 su 2.200 (in `fuzz_n5` 36 su 600).

**4. Prestazioni.** Nessun rilievo. La scelta "tutto nel contenitore" regge: 4 processori, 15 GB liberi all'avvio, circa 1 s per caso
con 2 processi e un modello solo. La tabella dei luoghi ha durata, motivo, divisione, installazione e memoria; "stesso
risultato nei due posti" è previsto con un caso di controllo.

**Voce esterna.** Codex non è installato e il revisore esterno lo lancia chi ha chiesto questa revisione. Io non l'ho lanciato.

**Modi di fallire.** Buchi senza test, senza messaggio e silenziosi: 2 (rilievi 1 e 2). Gli altri si vedono come fermata o differenza.

**Fuori ambito.** Far passare le forme del rilievo 7 e i registri array e struct: lavoro dopo, da ordinare con i numeri di 5.3.
**Già esistente.** Maschera P1, `solo_verilator`, `stati_diversi`, generatori ed esiti salvati: si riusano.
**Lavoro in parallelo.** In sequenza: è un modulo solo.

**Compiti** (P1 = prima di misurare):
- [ ] T1 (P1) valore iniziale anche su array e struct, tolto dopo l'ultimo passo di circt (rilievo 1)
- [ ] T2 (P1) giro unico deseq + Modifica 2 e controllo "ogni registro ha il nostro segno" (rilievo 2)
- [ ] T3 (P1) riscrivere i guasti di 5.1 e decidere sulla Modifica 1 (rilievo 3)
- [ ] T4 (P1) registri a pezzi ricomposti e registri mancanti stampati (rilievo 4)
- [ ] T5 (P1) regola per gli X fissata prima, con la copia `--x-assign 1 --x-initial 0` (rilievo 5)
- [ ] T6 (P1) confini fra file e codice solo VERILATOR nel testo unico (rilievo 6)
- [ ] T7 (P1) minimo di chip confrontati, sezione 4 completa, reset per chip, regola sulle correzioni (rilievi 7, 11, 12)
- [ ] T8 (P1) tenere la fermata sulle `interface` (rilievo 8)
- [ ] T9 (P2) chiave dei nomi con gli indici del generate; avviso sul reset negato; 15ª forma; testo su GitHub; processo per chip
      (rilievi 9, 10, 13, 14, 15)

## Prova a caso fatta qui (seme 1, 200 tick)

| Famiglia e casi | Versione | oggi uguale → uguale | oggi uguale → fermato | fermato → uguale | fermato → diverso |
| --- | --- | --- | --- | --- | --- |
| `fuzz_n5` 0-299 | sonda | 13 | 2 | 11 | 14 (**2 valori sbagliati**, 12 nomi di interface) |
| `fuzz_n5`, i 36 accettati di 0-599 | sonda | 30 | **6** | - | - |
| `fuzz_n5`, i 36 accettati di 0-599 | corretta (1+2) | 36 | 0 | - | - |
| `fuzz_n5` 60-229 | corretta (1+2) | 5 | 0 | 11 | 14 (tutti nomi di interface) |
| `mem` 0-109 | sonda | 72 | 0 | 0 | 0 |
| `vicine` 0-109 | sonda | 36 | 0 | 26 | 0 |
| `vicine` 110-204 | corretta (1+2) | 32 | 0 | 26 | 0 |
| `bersaglio` 0-99 | sonda | 17 | 0 | 42 | 0 |
| `bersaglio` 100-174 | corretta (1+2) | 10 | 0 | 40 | 0 |
| `bersaglio2` 0-59 | corretta (solo 1) | 9 | 0 | 46 | 0 |
| `firmem` 0-69 | corretta (1+2) | 57 | 0 | 0 | 0 |

Con le correzioni 1 e 2 nessun valore sbagliato in questi casi. Non è una garanzia per gli altri.

## Domande aperte (non sono rilievi)
1. Dopo la correzione 2 la Modifica 1 serve ancora? Test: toglierla e rifare i 2.200 casi; se niente cambia, si toglie.
2. Ripetere `llhd-sig2reg` prima di un nuovo `llhd-deseq` cambia qualcosa su chip grandi? Test: PicoRV32 e due PicoRV32 con il
   firmware, con e senza il giro in più.
3. `` `timescale `` presente solo in alcuni file: l'opzione `--timescale` di circt-verilog li fa passare? Test: il caso a due file, con
   l'opzione.
4. Quanti dei 22 chip arrivano al confronto? Lo dice solo la prova, che resta alla cieca.

## Riassunto finale
- Passo 0: ambito accettato com'è. Architettura 4 rilievi, qualità del codice 0 oltre al 2, test 9, prestazioni 0, più i bassi 14 e 15.
- Buchi critici silenziosi: 2. Compiti: 9. Voce esterna: non lanciata da qui.
- Scelte "deciso dal revisore, da rivedere": array e struct si fermano per ora (1), "passa con maschera" come esito a parte (5),
  secondo tentativo senza VERILATOR (6), minimo di 5 chip (7).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | - | non richiesta |
| Outside Review | altra istanza, lanciata dal chiamante | Independent 2nd opinion | 0 | non lanciata da qui | - |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN (non registrata: script gstack non eseguiti) | 15 rilievi, 2 critici silenziosi |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | - | non applicabile |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | - | non applicabile |

- **OUTSIDE COVERAGE:** Codex non installato; nessun revisore esterno lanciato da questa istanza.
- **VERDICT:** NON PULITO. 2 CRITICI, 6 ALTI, 5 MEDI, 2 BASSI. Le correzioni devono tornare a un revisore nuovo.

**UNRESOLVED DECISIONS:**
- Rilievo 1: registri array e struct fermati per ora, o fatti passare in questa prova
- Rilievo 3: tenere o togliere la Modifica 1
- Rilievo 5: regola per i bit X e copia usata per la maschera
- Rilievo 6: secondo tentativo con `-UVERILATOR`, sì o no
- Rilievo 7: minimo di chip confrontati (proposto 5)
- Rilievo 10: riferimento con o senza `--public-flat-rw` per il reset negato (decisione di Mirco)
