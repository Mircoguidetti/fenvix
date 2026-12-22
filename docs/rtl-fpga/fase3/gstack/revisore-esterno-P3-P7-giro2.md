# Revisore esterno, P3-P7 (core RTL, banco, prove, documenti), giro 2 (21/12/2026)

**Esito: PULITO** (zero CRITICO, zero ALTO provati). Rilievi provati: CRITICO 0, ALTO 0, MEDIO 0, BASSO 3.

Commit rivisto: 89006eda (ramo `claude/agenti`; su `lab/rtl-fpga/fase3` e `docs/rtl-fpga/fase3` `git diff 89006eda HEAD`
è vuoto). Ho ricevuto solo i file e la domanda. Non ho cambiato nessun file del repo tranne questo. Programmi e log
miei in `/tmp/rev-est-p8-giro2/` (fuori dal repo): `conta.py` (copertura ricontata dalla traccia del modello),
`guasti_rev.py` (guasti nuovi, stesso meccanismo di `test_guasti_rtl.py`: copie in una cartella temporanea),
`caso6.log`, `caso8.log`, `caso14.log`, `dirette.log`, `conta6.log`, `conta8.log`, `conta14.log`, `guasti_rev*.log`,
`pico.fnxp.*`. Librerie costruite in `/tmp/rev-est-p8-giro2/costruito` (copia della cartella `costruito/` del banco:
le etichette sono lo sha dei sorgenti, quindi sono le stesse del codice rivisto); i guasti costruiti da capo.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator della macchina, 21/12):
  - letto tutto il RTL (`fnx_core.sv`, `fnx_nodo.sv`, `fnx_macchina.sv`, `fnx.vlt`, banco N4
    `rf_diviso_rete256_lutram.v`) contro ISA.md §1-§7 e `isa.csv`, campo per campo e istruzione per istruzione;
    letti `banco.cpp`, `rtl.py`, `genera.py` e le quattro prove; letto il diff di 89006eda;
  - rifatte: `test_caso.py --L 6`, `--L 8`, `--L 14` (righe dei risultati identiche a quelle dei log `/tmp/giro2/`
    tolto il tempo), `test_dirette.py`, `test_n1.py`;
  - copertura ricontata in modo indipendente dalla traccia del modello C++ (non dal generatore) per gli stessi
    programmi di `test_caso`; campi più larghi raggiunti, misurati sui programmi;
  - 10 guasti nuovi (sotto), ognuno contro le prove dei guasti del commit e 24 programmi come `test_caso`;
  - che il modello rifiuta i tre programmi di `prova_errori_della_rete`;
  - `NOP #n` più lungo nel programma v2 di PicoRV32 (ricompilato con `prova_v2.py --uscita`);
  - numeri dei chip e dei guasti confrontati con i log `/tmp/giro2/` e rifatti i conti (cicli RTL, letture N1,
    percentuali, orari dei commit).
- NON verificato: le corse dei chip (PicoRV32, Rocket) non le ho rifatte, solo letti i log `/tmp/giro2/pico.log` e
  `rocket.log`; `test_guasti_rtl.py` intero non l'ho rifatto (letti i log `guasti_0/1/2.log`, `guasti_nuovi.log`,
  `bitcoda.log`; un altro revisore rifaceva in parallelo i guasti "campo:" e "non segnalat"); il `NOP #n` più lungo di
  Rocket (739) è RIPORTATO dal giro 1, non rimisurato (il FNX-IR di Rocket non c'è più in `/tmp/prova_rocket_p/`);
  sintesi e frequenza (fuori da questo lavoro).

## Risposte alle domande

**Il core esegue l'ISA v2 come il contratto?** Sì, su tutto quello che ho letto e provato; nessun programma valido
trovato su cui il core sbagli.
- Codifica: `rd` 58-48, `a` 47-37, `b` 36-26, `c` 25-15, `d` 14-4, `#v`/`#n` 47-32, `#k` 29-26 (≤ 15), `#k` di FSHR
  18-15, `#lo` 30-26, `#w` 19-15, `#f` = {59, 3-0}, `#base` 14-0, `#core` 36-26, `#slot` 36-21, LUT con 63-60 = 1111:
  come `isa.csv` (i bit alti dei campi corti sono 0 in un programma valido: li controlla il decodificatore).
- Semantica delle 26 istruzioni: riporti di ADD/ADDC (17 bit), prestito di SUB/SUBB (a < b + C[c]), GETC = C[a],
  SRA con segno, FSHR {b, a} >> k, SLICE con w fino a 16, MUX sul bit 0 di c, LUT con indice a + 2b + 4c + 8d, LLD
  con C = 0, LST con predicato bit 0 di c e valore b, arrivo dei SEND con C = 0: come ISA §3.
- Tempi: lettura del banco a t, scrittura alla fine di t+L−1 (lettura del valore vecchio nello stesso fronte, banco
  N4), visibile da t+L; SEND nella rete a t+L, un salto per ciclo, prima x poi y, arrivo scritto alla fine di t+L+h,
  visibile da t+L+h+1; `NOP #n` n cicli. `LLD` legge la memoria alla fine di t+1: diverso da t solo con una LST
  emessa a t−L+1, che il modello rifiuta (finestra t0+1 ... t0+L−1). Scontri: gli stessi tre casi del modello
  (collegamento x, collegamento y, arrivo).

**Le prove dimostrano quello che dicono i documenti?**
- Confronto ciclo per ciclo: sì. `banco.cpp` prende i segnali veri di scrittura (porta della pipeline, porta della
  rete, memoria, buffer degli XSEND) a ogni ciclo di corsa, con il ciclo da cui sono visibili, e confronta la lista
  intera ordinata con la traccia del modello (un effetto in più, in meno o a un altro ciclo si vede).
- Stato intero: sì. V e C dei 2.048 registri nelle 4 copie del banco (le copie devono essere uguali), tutte le W
  parole di memoria, anche dei core fuori dal programma, a ogni Vcycle; con N1 a ogni Vcycle nelle prove a caso e
  dirette. Il guasto mio "copia 3 della rete non scritta" lo prende ("copie del banco diverse").
- Copertura: vera. Ricontata dalla traccia del modello (tabella sotto): la voce "LLD a t+L dopo LST" con una LST che
  scrive davvero passa 1.000 a ogni L.
- Campi larghi: veri i valori scritti in cima a `P3-P7-core-rtl.md` (tabella sotto). Due misure restano strette e un
  testo dice di più di quello che è provato (BASSO 1, 2, 3).
- Bit di errore: bit 0-3 accesi da `test_n1.py` (6 prove passate, rifatte); i tre programmi di scontro il modello li
  rifiuta davvero (provato: "collisione al ciclo 7 sul collegamento x / y", "due arrivi al core 1 al ciclo 7"); bit 4
  dal guasto "coda del programma corta" (log `bitcoda.log`: errori 0b10000).
- Guasti presi: 65 voci in `GUASTI` (contate); i log dicono 22 + 22 + 21 presi, 0 non presi. Il conteggio non conta
  più un `ErroreModello` come preso (`test_guasti_rtl.py` r. 187).

**I numeri dei documenti sono veri?** Sì, quelli che ho rifatto o rifatto dai log:

| Voce | Documento | Mio |
|---|---|---|
| `test_caso --L 6` | 209 programmi, 627 Vcycle, 12 configurazioni, LLD dopo LST 1.004, NOP ≥ 256 24, programma > 2.048 17 | uguale (riga identica tolto il tempo; 88 s con librerie già fatte) |
| `test_caso --L 8` | 180, 540, LLD dopo LST 1.002 | uguale |
| `test_caso --L 14` | 167, 501, LLD dopo LST 1.005 | uguale |
| `test_dirette` | 25 passate, 19 saltate (15 con L 1-2, 4 con isa 1 o R ≠ 2.048) | uguale (L 1: 2, L 2: 13; isa 1: 3, R 8: 1) |
| `test_n1` | 6 prove | 6 prove passate |
| LLD a t+L dopo una LST che scrive (dalla traccia, tutti e 3 i Vcycle) | — | 1.042 (L 6), 1.039 (L 8), 1.038 (L 14) |
| programma più lungo | 3.582 parole | 3.554 (L 6), 3.488 (L 8), **3.582** (L 14) |
| `NOP #n` più lungo | 497 | 483, **497**, **497** |
| base, casella, registro d'arrivo, core d'arrivo | 32.767, 65.535, 2.039, 63 | uguali |
| PicoRV32: cicli RTL | 406.420.983 = prima corsa + 9 × 621.533 | 400.827.186 + 5.593.797 = 406.420.983; log uguale |
| Rocket: cicli RTL | 36.972.627 = prima + 64 × 24.000 | 35.436.627 + 1.536.000 = 36.972.627; log uguale |
| letture N1 | 126 e 3 | 125 + 1 (Vcycle 0, 5.000 ... 620.000 e dopo l'ultimo); 2 + 1 |
| costo N1 | circa 2% e 6,5% | 126 × 0,1 s / 599 s = 2,1%; 3 × 7,2 s / 333 s = 6,5% |
| orari git | f61eb465 14:04, dd33b9a7 15:02 | 14:03:54 e 15:01:43 |
| guasti | 65, presi in 750 + 948 + 832 s | 65 voci; log uguali |
| `NOP #n` più lungo di PicoRV32 | — | 116 (158 NOP su 2.447 parole) |

## Rilievi del giro 1: chiusi?

| Rilievo del giro 1 | Stato | Prova |
|---|---|---|
| M1: "LLD a t+L dopo LST" contava LST con predicato 0 | **chiuso** | dalla traccia del modello: 1.042 / 1.039 / 1.038 casi con la scrittura vera in tutti e 3 i Vcycle (`conta*.log`) |
| M2 (e B2 gstack): campi larghi mai provati | **chiuso, tranne `NOP #n` oltre 9 bit (BASSO 1)** | caselle fino a 65.535, base 32.767, registro d'arrivo 2.039, core 63, programmi 3.582 parole; miei guasti "casella su 15 bit", "base su 14 bit", "registro d'arrivo su 7 bit", "core d'arrivo su 5 bit", "LUT senza il bit 59" tutti presi |
| B1 / B3: bit 1-4 degli errori senza prova | **chiuso** | `test_n1.py` 6/6; il modello rifiuta i tre programmi (provato); `bitcoda.log` 0b10000 |
| B2 (revisore): lettura per nome prima dello scambio | **chiuso** | `CL-bozza.md` regola 2 la dice ora, come ISA §6 e `motore.cpp` `fine()` |
| Nota: guasti contati presi su errore del modello | **chiuso** | `test_guasti_rtl.py` r. 187 prende solo `DifferenzaRTL` e `AssertionError` |

## Rilievi (provati)

### BASSO 1. `NOP #n`: i bit 9-15 del campo non li prova nessuna prova veloce, e il testo delle correzioni dice "tutti i bit dei campi"

- Dove: `genera.py` r. 168 (`rnd.randint(256, max(256, V // 8))`, con VCPL ≤ 4.000 quindi n ≤ 500); le prove
  dirette non hanno `NOP` lunghi (`grep` in `modello/test/`: nessun `NOP` con n di 3 cifre). `P3-P7-core-rtl.md`,
  tabella "Rilievi del giro 1", riga M2: "generatore su tutti i bit dei campi".
- Prova: guasto mio "NOP n su 9 bit" (`? {7'b0, coda[c_testa][40:32]} : 16'd1;`, cioè n mod 512): **non preso** dalle
  prove dei guasti del commit (40 programmi 3 × 3 + LARGHI + test_n1) né da 24 programmi come `test_caso` su tutti i
  12 tori a L 6 e 14 (`guasti_rev.log`: "NOP n su 9 bit: G: passa; C: passa"). Misurato: n più lungo 483 / 497 / 497
  nelle prove a caso (`conta*.log`), 116 in PicoRV32 (`pico.fnxp.bin`), 739 in Rocket (RIPORTATO dal giro 1). Quindi
  n mod 512 lo vedrebbe solo la corsa di Rocket, e n mod 1.024 nessuna prova.
- Perché solo BASSO: la sezione in cima di `P3-P7-core-rtl.md` dice già "NOP fino a 497 cicli (16 bit nel campo)" fra
  i limiti; il core vero copia tutti i 16 bit (`resto <= coda[c_testa][47:32]`, letto). È la frase della correzione
  che dice più del vero.
- Come si sistema: `NOP` fino a 65.535 in qualche programma (VCPL più lungo con poche istruzioni, oppure una prova
  diretta `SET`, `NOP #60000`, `OR`) e un guasto "NOP n su 10 bit"; oppure togliere "tutti i bit" dalla riga.

### BASSO 2. Buffer degli XSEND: le prove usano al più 133 voci delle 4.096, il testo fa pensare a quasi 4.000

- Dove: `P3-P7-core-rtl.md`, sezione in cima: "Il buffer degli XSEND ha 4.096 voci per core: un programma con più di
  4.096 XSEND in un Vcycle non entra (nelle prove al più uno per ciclo, VCPL ≤ 4.000)".
- Prova: XSEND per core in un Vcycle, contati sui programmi di `test_caso`: al più 127 (L 6), 112 (L 8), 133 (L 14)
  (`conta*.log`); i chip non hanno XSEND (F = 1). Guasto mio "buffer XSEND di 256 voci" (`xb[{4'b0, xn[7:0]}] <= ...`):
  **non preso** dalle prove dei guasti né dai 24 programmi a caso (`guasti_rev_a.log`).
- Perché solo BASSO: il core vero ha 4.096 voci (letto: `xb [0:XD-1]`, indice `xn[XB-1:0]`, XD = 4.096 = P, quindi
  basta sempre); un core sbagliato così perderebbe valori solo con più di 256 XSEND per core in un Vcycle.
- Come si sistema: scrivere "nelle prove al più 133 voci per core" o un programma con qualche migliaio di XSEND in un
  core (VCPL 4.000, F = 1 o 2), più il guasto sopra nella lista.

### BASSO 3. "Toro più grande di 8 × 8 e più di 2 FPGA: provati solo con Rocket (8 × 8, F = 1)" non è vero

- Dove: `P3-P7-core-rtl.md`, sezione in cima, fine del capoverso "Campi".
- Prova: Rocket corre su 8 × 8 con F = 1 (log `/tmp/giro2/rocket.log`: "k = 64 (toro 8 x 8)"; nessun XSEND). Quindi
  Rocket non prova un toro più grande di 8 × 8 né più di 2 FPGA; nessuna prova lo fa (`test_caso.TORI`: al più 8 × 8,
  F ≤ 2). La frase dice "provati" per una cosa che non prova nessuno.
- Come si sistema: "Toro più grande di 8 × 8 e più di 2 FPGA: non provati (il toro più grande è 8 × 8, nelle prove a
  caso e con Rocket)".

## Note (non rilievi)

- **La durata del Vcycle non la controlla nessuna prova.** Guasto mio "Vcycle un ciclo più lungo"
  (`if (ciclo == vcpl) begin`): non preso (`guasti_rev_a.log`). Non cambia nessun effetto né lo stato (un programma
  valido finisce entro VCPL), quindi non è un errore del confronto dichiarato; ma ISA §2 dice che un Vcycle dura VCPL
  cicli, e la velocità è quello che il prodotto vende. Un controllo costa poco: in `corri_rtl` contare i cicli con
  `o_corre` e confrontarli con `vcpl`.
- I guasti miei presi (per conferma della copertura nuova): "copia 3 della rete non scritta" (copie del banco
  diverse), "registro d'arrivo su 7 bit", "core d'arrivo su 5 bit", "LUT senza il bit 59 di f", "casella su 15 bit",
  "base su 14 bit": tutti presi sia dalle prove dei guasti sia dai programmi a caso.
- In `genera.py` r. 321 la voce "LLD a t+L dopo LST" si conta prima di sapere se l'istruzione resta (r. 357-359 può
  ancora rifiutarla se non c'è un registro di destinazione libero); conta quindi qualche caso in più. Non cambia
  niente: dalla traccia i casi veri sono di più di quelli contati (1.042 contro 1.004 a L 6).
- `banco.cpp` r. 309 controlla a zero sopra 1.791 solo la copia 0 della pipeline: le altre copie lassù non si leggono
  mai (le letture di 1.792-2.047 vanno alla parte della rete), quindi non serve.
