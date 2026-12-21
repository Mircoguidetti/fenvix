# Revisore esterno, giro 1: piano `PROGETTO-fase3.md` (21/12/2026)

Revisore: un'istanza di Claude nuova, che ha ricevuto solo i file e la domanda. Non ho modificato nessun file del repo
tranne questo e non ho fatto commit. I programmi di prova li ho scritti in `/tmp/rev3/`, fuori dal repo.

Domanda: il piano basta per costruire un core RTL che dia gli stessi risultati del modello dell'ISA v2, ciclo per
ciclo, e la porta dell'host N1? I tempi del §4 rispettano l'ISA per ogni programma valido? Le stime e i piani B
reggono? Manca qualcosa che farebbe fallire il lavoro?

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 2 MEDIO, 4 BASSO.

Non ho trovato un programma valido per l'ISA v2 (con L = 14) che il core del §4 eseguirebbe in modo diverso dal
modello. I due rilievi MEDIO sono buchi del piano da chiudere prima di P3 e P4. Non fanno fallire il lavoro.

## Cosa ho controllato e trovato giusto (con la prova)

1. **Scrittura della pipeline a t + L − 1, visibile da t + L.** Il banco N4 legge in modo sincrono e dà il valore
   vecchio (`if (we) m[wa] <= wd; rd <= m[ra];`, `rf_diviso_rete256_lutram.v` r. 7-10). Un'istruzione emessa al
   ciclo t + L campiona l'indirizzo sul fronte dopo la scrittura e quindi vede il valore nuovo. Leggere al ciclo
   t + L − 1 è già un errore per l'ISA (§2 punto 5: in volo da t + 1 a t + L − 1). Un programma valido quindi non può
   distinguere "scritto a t + L − 1" da "scritto a t + L".
2. **`SEND`.** Il modello fa partire il messaggio a c = t + L, occupa un collegamento per salto e arriva a t + L + h.
   Lì scrive con `visibile = c + 1` (`modello_rif.py`, ramo `SEND`: `c = ciclo + L` … `scrivi(..., c + 1, chi)`).
   È lo stesso tempo del §4 del piano. La lettura all'arrivo è in volo (primo ciclo = emissione + 1), quindi è un
   errore.
3. **`LLD` letta "qualche ciclo dopo t".** Il risultato deve entrare nel banco a t + L − 1, quindi la memoria si
   legge per forza al più tardi al ciclo t + L − 2. Un `LST` emesso dopo (t′ ≥ t + 1) è visibile da t′ + L ≥ t + L + 1,
   quindi non cambia la lettura. Uno emesso prima e ancora in volo è un errore (`mem_volo`, che conta anche i
   predicati a 0). La conclusione del piano è giusta. La sua spiegazione guarda solo gli `LST` di prima, ma il caso
   degli `LST` di dopo è coperto dal vincolo sul tempo di scrittura.
4. **Rete senza code.** Il modello dà errore per due messaggi sullo stesso collegamento nello stesso ciclo, chiave
   `(c, f, nodo, direzione)`, e per due arrivi nello stesso core nello stesso ciclo, chiave `(c, f, core)`. Quindi un
   programma valido non ha mai due candidati per lo stesso collegamento o per la porta di arrivo, e una rete senza
   arbitri basta.
5. **Porte di lettura.** Il banco N4 ne ha 4 (`ra0`-`ra3`, 17 bit = V + C). L'istruzione che legge di più è `LUT`,
   con 4 registri; `ADDC`, `SUBB`, `MUX` e `LST` ne leggono 3. Bastano.
6. **P2, sostituzione di `calendario._registri` solo nel processo.** `pianifica` chiama `_registri(P, W)` per nome,
   dentro il modulo (`calendario.py` r. 176-179 e 268-270). Sostituire la funzione nel modulo quindi funziona.
7. **PicoRV32 sta nelle due parti a k 4** (MISURATO da me). Comando:
   `registri_divisi.py /tmp/rev3/pico.fnx --F 1 --k 4`, con il FNX-IR rifatto da `picorv32.v` (installa.sh) con
   `converti.py`. Risultato: Pv massimo 197 (su 1.792), Nv massimo 32 (su 256), Hv 59. Tutti e 4 i core stanno con un
   allocatore a due parti.

## Rilievi

### R1. MEDIO: il piano non dice il minimo di L del core, né che il banco rifiuta i programmi con parametri diversi

- L'ISA e il modello accettano ogni L ≥ 1 (`modello_rif.py` r. 59-62: `intero(doc[p], ..., 1, TETTI.get(p))`, e per
  L non c'è un tetto). Le prove del modello usano L piccoli: `test_modello.py` r. 28 (`programma(..., L=3)` per
  difetto), r. 200-202 (`L=2`), r. 427, 475 e 514 (`'L': 2`).
- Il core del §4 non può eseguirli. Il banco legge in modo sincrono (r. 10), quindi gli operandi arrivano a t + 1.
  Scrivere a t + L − 1 vuole L − 1 ≥ 1 + gli stadi dell'unità. Con il prodotto e la URAM a 3-4 stadi (piano, P3) serve
  L ≥ 5-6. Controesempio: con L = 2, `MUL` emessa a t deve scrivere a t + 1, cioè nel ciclo in cui gli operandi
  escono dal banco. Non è possibile.
- P4 dice "L e toro diversi", e P1 ricopia prove con L = 2-3.
- **Correzione:** scrivere L minimo del core (e massimo, se c'è). Il caricamento del banco deve rifiutare un programma
  con L, R, Rn, P, NX, NY diversi da quelli per cui il core è stato costruito, e W più grande. Le prove a caso devono
  usare solo L ≥ L minimo.

### R2. MEDIO: il piano B di P1 perde il confronto ciclo per ciclo

- Il piano B di P1 dice di confrontare con "il modello v1 originale … campo `isa` riscritto in una copia del file".
- Il modello originale non ha nessuna traccia. `grep -n -i "traccia\|trace"` su `motore.cpp`, `veloce.py`,
  `corri.cpp` e `modello_rif.py` non trova niente. Per le regole del thread non si può cambiare.
- Con il piano B resta quindi solo il confronto 2 del §2 (stato a fine Vcycle). Il confronto 1 (traccia riga per riga,
  "ciclo compreso") sparisce, e la domanda del lavoro è proprio "ciclo per ciclo".
- **Correzione:** nel piano B la traccia va comunque in una copia del C++ v1, con la sola traccia aggiunta e la regola
  v2 controllata a parte. Oppure si dice che il piano B rinuncia al confronto ciclo per ciclo.

### R3. BASSO: P0 non installa gli strumenti di Rocket

- P0 elenca solo `installa.sh`. Il FIRRTL di Rocket piccolo, che serve a P5, viene da `installa-rocket.sh`
  (intestazione: "… e i due FIRRTL delle prove con programma (Rocket piccolo e grande)": JDK 17, mill, rocket-chip,
  dtc, ROM).
- Su questa macchina `/home/claude/strumenti` contiene `circt dl finti flex-2.6.4 inst src-picorv32 src-verilator
  venv`: non ci sono né `jdk17` né `src-rocket` (comando `ls`).
- In fase 1 il tempo misurato è di circa 5 minuti con la cache, più la rete
  (`fase1/risultati/installa-rocket.txt`). Va aggiunto a P0.

### R4. BASSO: in P5 i volumi del §2 sono grandi e il piano non dice come gestirli

Sul PicoRV32 che ho compilato (k 4, VCPL 638, W = 16.384 parole per core, 2.176 effetti per Vcycle; MISURATO con
`compila.compila(k=4, L=14)`; conti in `python3` e rifatti in `awk`):
- **Lettura completa con N1 a ogni Vcycle:** 2.048 + 16.384 = 18.432 letture per core contro 638 cicli di corsa.
  Sui 621.533 Vcycle del firmware sono 11,85 miliardi di cicli simulati contro 0,40, cioè 29,9 volte di più.
- **Traccia su file:** 621.533 × 2.176 = 1,35 miliardi di righe. A circa 25 byte per riga sono circa 34 GB per
  traccia e 68 GB per due. Su questa macchina ci sono 57 GB liberi (`df -h`).
- La stima di 1 g di P5 regge solo se il confronto avviene nello stesso processo, senza file, e se in P5 lo stato
  completo si legge dalla porta ogni N Vcycle (o dal simulatore direttamente). La velocità di Verilator per questo
  core non è misurata da nessuno. **Correzione:** scriverlo in P4 e P5.

### R5. BASSO: il modo veloce del C++ non è a tempo vero, e il piano non dice dove nasce la traccia

- `motore.cpp` r. 7-9: nel modo veloce "le scritture di un ciclo si applicano quando tutti i core hanno eseguito quel
  ciclo". Nel codice (r. 541-542) le scritture `pend` si applicano alla fine del ciclo di emissione t, non a t + L. I
  `SEND` non calcolano h (`pend.push_back({e.dest_i, ...})`).
- Una traccia scritta lì dove avviene la scrittura avrebbe il ciclo t e non t + L (o t + L + h + 1). Il modo
  controllato è a tempo vero, ma gira solo nel primo Vcycle (r. 577).
- **Correzione:** dire in P1 che nel modo veloce la traccia porta il ciclo t + L per le scritture e t + L + h + 1 per
  i `SEND`, calcolati dal programma, oppure che la traccia si confronta solo nei Vcycle in modo controllato.

### R6. BASSO: le prove v1 non si possono "ricopiare" e basta

- In `test_modello.py` ci sono 23 righe con `SEND`. I registri di arrivo sono tutti piccoli: `rd=1`, 2, 5, 9 (r. 187,
  200-260, 400-404), con R = 2.048 per difetto (r. 28). In v2 sono tutti errori (`#rd` < R − Rn).
- La prova di r. 187 (`SEND rd=5` e `ADD rd=5` nello stesso core) non può esistere in v2 com'è scritta.
- Le prove vanno riscritte, non solo ricopiate. Il lavoro resta piccolo, dentro 1,5 g (STIMATO), ma la riga di P1
  deve dirlo.

## Cosa non ho verificato

- Le stime in giorni di ogni parte: sono giudizi, non si provano con un comando. Il totale (P3 + P4 + P5 + P7 = 9 g
  contro i 10,5 g di `PIANO-v4.md`) è coerente con il piano.
- Rocket piccolo nelle due parti: non l'ho compilato (mancano gli strumenti, R3). `m-gen.txt` dice 209-210 invii e
  31-34 copie in tutto il chip, quindi è probabile che stia, ma non l'ho verificato.
- La velocità di Verilator sul core: il core non esiste ancora.
