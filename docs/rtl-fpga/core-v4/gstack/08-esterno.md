# Revisore esterno: PROGETTO-core-v4.md (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 3 medi, 1 basso. File letto: sha256 `e800a01c…`.

## Cosa ho letto e provato
- Letti: il progetto; `ISA-v4.md` e `isa-v4.csv` interi; `modello_v4.py`; ISA v2 §1-§4; `RISULTATI-A2.md` (in parte); le parti di
  `PIANO-v4.md` e `PROGETTO-fase3.md` citate qui sotto. In `core-v4/` ho guardato RTL, caricatore, banco e prove solo per controllare le
  frasi del progetto.
- Provati con script in `/tmp/rev-est-g4/`, un processo, **senza compilare RTL**: ho copiato in `/tmp` le librerie già costruite (stesso
  sha dei sorgenti di oggi) e vietato la compilazione.
- Conti rifatti, tutti giusti: 18 g e 10 g; 4 BRAM36 contro 1 per core; 24 + 32 + 32 = 88; saldo −200 con 96 core e +61 con 9; 56 → 14 con
  tabelle da 1.024; X da 1.056 a 2.466 cicli prima di DP e agenda (890 + 166, 1.878 + 588).

## Cosa NON ho controllato
- I rapporti in `gstack/` (vietati). Quindi "60 su 60" (§1) e "166-588 cicli" (§4), che citano solo quelli, non li ho rifatti.
- Area, frequenza, shell; il codice riga per riga (lo rivede un altro); i guasti (non li ho lanciati).

## Rilievi

### M1 (MEDIO). Il registro delle misure non basta: un core con CN diverso dà valori sbagliati senza errore
§2.7 dice che si legge il registro perché un L diverso "darebbe valori sbagliati senza nessun errore". Il registro però ha solo L, NX, NY, W
e Cp (`fnx4_macchina.sv`, registro 18). CN ha lo stesso problema e non c'è.
- **Prova** (`cn.py`): 12 programmi densi, tabelle fatte per CN = 8, core costruito con CN = 2. Misure **accettate 12 su 12**, valori
  **sbagliati 12 su 12**, registro degli errori **0** in tutte le FPGA.
- Lo stesso vale, letto nel codice e non provato, per una tabella più corta (NRAC, NCON, NAG): l'indirizzo dell'host si taglia a
  `$clog2(...)` bit e le voci in più coprono le prime. §2.1 propone proprio di costruirle più corte.
- **Correzione:** mettere nel registro (o in un secondo) CN, XF, NLOT, NAG, NRAC, NCON, NRIGHE e Q massimo; il caricatore usa quelli
  letti, non i suoi. Aggiungere la prova con CN diverso.

### M2 (MEDIO). "A2 ne usa 547 e 336": 547 è il minimo teorico, non l'uso, e 1.024 voci possono non bastare
547 = 7 × 625 parole / 8, cioè ogni passo con 8 parole piene. La raccolta del progetto prende i valori appena arrivano, quindi con `XSEND`
sparsi i passi sono molto meno pieni. Nessun programma v4 di A2 esiste ancora: il numero non è un "uso".
- **Prova** (`passi.py`, con la funzione vera `carica4._raccolta`; lotti finti grandi come quelli della FPGA 3 di A2: 4.375 parole, 96 core,
  VCPL 4.605, core e cicli a caso):

  | `XSEND` | passi | parole per passo |
  | --- | --- | --- |
  | tutti in fondo al tempo utile | 561-611 | 7,2-7,8 |
  | sparsi, X = 2.500 | 1.824-1.996 | 2,2-2,4 |
  | sparsi, X = 2.000 | 2.096-2.476 | 1,8-2,1 |
  | sparsi, X = 1.050 | 2.547-3.195 | 1,4-1,7 |

  Con `XSEND` sparsi una raccolta da 1.024 voci rifiuterebbe questi lotti; quella da 4.096 li tiene. I 336 passi della consegna invece
  tornano, ma solo se ogni parola entra in un core solo: con 2 core sono 672, con 3 sono 1.008.
- **Correzione:** scrivere "al minimo 547 e 336 (STIMATO)", e che 14 BRAM36 invece di 56 vale solo se il caricatore impara ad aspettare
  passi più pieni (a costo di ritardo). Con la raccolta da 4.096 e la consegna da 1.024 il conto è 24 + 8 = 32. La misura si decide
  con il primo programma vero.

### M3 (MEDIO). Manca O8: i core senza memoria locale
Mirco ha detto sì a O8 (memoria solo in alcuni core, `PIANO-v4.md` D5: "il core della fase 3 si disegna con O8"). `PROGETTO-fase3.md` §4 e §5
lo dichiara, con il rifiuto dei programmi sbagliati e una prova. Questo progetto non lo nomina: né in §2.7 (cosa si rifiuta) né in §5 (cosa
resta fuori).
- **Prova:** l'RTL v4 ha il parametro `MEM_MASK` e su un core senza memoria una `LLD` legge 0 (`assign mem_q = 16'd0`), senza errore. Il commento
  in `fnx4_core.sv` r. 21 dice "il caricatore rifiuta LLD e LST su un core così", ma `grep -rn MEM_MASK` in `core-v4/` trova solo l'RTL: né
  `carica4.py` né il registro delle misure lo sanno, e nessuna prova costruisce un core così.
- **Correzione:** dichiararlo in §2.7: il caricatore riceve la maschera e rifiuta `LLD`, `LST` e memorie su quei core, con una prova come
  nella fase 3. Oppure scrivere in §5 che per ora tutti i core hanno la memoria.

### B1 (BASSO). "Dopo il primo periodo non ci devono essere pause" vale solo se le FPGA partono insieme
Il contratto permette partenze diverse (ISA §2.6). §3 non mette la condizione, e la prova usa solo partenze insieme.
- **Prova** (`pause2.py`): ingressi fermi, Q = 4, X che copre tutto lo scambio, programmi senza fermata, partenze sfalsate fino a 300 cicli. 10
  programmi hanno pause con N = 12 e nessuna con N = 1. Esempio: seme 0, X 60, scambio al più 51, una pausa di 20 cicli. I valori
  restano giusti.
- **Correzione:** aggiungere "con le FPGA che partono insieme; se no chi parte prima aspetta una volta chi parte dopo".

## Cosa regge
- **Blocchi:** ho rifatto il ragionamento di ISA §5.4 con le tre cose più severe del progetto (credito al primo `XSEND`, prenotazione un
  periodo avanti, raccolta in ordine fisso). Regge: chi aspetta al periodo j ha bisogno di lotti di j − 1, che gli altri hanno già emesso
  per intero, e la raccolta va avanti contando cicli veri.
- **Coda degli `XSEND`:** "il caso peggiore è senza pause" è vero. Una pausa sposta ogni passo al più quanto sposta gli `XSEND` che vengono dopo.
- **Consegna:** l'ordine dei controlli (corsa nuova, vecchia o ferma, apertura) è quello di ISA §5.2 e §5.6; lo scolo che aspetta una consegna a
  metà protegge gli ingressi fermi.
- **Avvio e numero di corsa nella stessa scrittura**, copie delle zone doppie, limiti di VCPL, P, R, Rn e L: d'accordo con il contratto.
- **DP ≥ L + 8** per vedere un'apertura troppo presto: torna con i tempi (ultimo `XRCV` a VCPL − L, circa 8 cicli fra apertura e scrittura).
- **Prove:** il confronto a ogni ciclo vero, le righe dei lotti mescolate e il controllo di Q vedono gli errori che ho cercato, tranne M1 e M3.
