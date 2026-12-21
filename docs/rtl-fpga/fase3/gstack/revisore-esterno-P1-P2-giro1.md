# Revisore esterno, P1-P2 (modello v2, compila_v2, piano §2 e §4), giro 1 (21/12/2026)

**Esito: PULITO.** 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (provati).

Revisore: un'altra istanza di Claude, che ha ricevuto solo i file e la domanda. Non ho letto i rapporti gstack di
questa parte (`04-review-P1-P2.md`). Non ho cambiato nessun file del repo tranne questo. Le prove temporanee sono in
`/tmp/rev-est-f3-p1/`.
I due processi lunghi (prova_pico.py, prova_v2.py) a inizio revisione erano già finiti (`ps aux`: nessun processo
`prova`). I loro log sono `/tmp/prova_pico.log` e `/tmp/p2_pico.log`.

## Cosa ho fatto (MISURATO su questa macchina)

- `diff -u` di ogni copia della fase 3 contro l'originale della fase 2 (`isa.py`, `modello_rif.py`, `motore.cpp`,
  `veloce.py`, `esporta.py`, `corri.cpp`, `test_fuzz.py`). `corri.cpp` è uguale. `isa.py` cambia solo nel commento.
  `git status` e `git log` su `fase2/`: nessun cambio (ultimo commit `924dc4a9`, "fase 2 chiusa").
- Tutte le prove: `test_isa` 7, `test_modello` 27 (isa 1) e 20 (isa 2), `test_v2` 26, `test_doppio` 38 (isa 1) e
  31 (isa 2), `test_guasti` 80 guasti tutti presi, `test_guasti_cpp` 97 guasti tutti presi (4 min 57 s),
  `test_corri` ok. `test_fuzz.py 3000 1`: 2.710 programmi, 515 senza errore, 2.154 con errore al primo Vcycle,
  41 con errore dopo, 290 rifiutati, nessuna differenza fra i due modelli.
- 14 guasti miei, diversi da quelli delle liste (`/tmp/rev-est-f3-p1/mut.py`, su una copia in
  `/tmp/rev-est-f3-p1/base/`). 13 sono presi, 1 no (rilievo B2). Presi, per esempio: la traccia della `LST` veloce con
  `#base` invece dell'indirizzo (da `test_fuzz`); la traccia dell'`XSEND` controllato con l'indice della casella
  invece dello slot (da `test_fuzz`); h con dx di segno opposto (da `test_v2`); la regola della pipeline con `>`
  invece di `>=` in Python e in C++ (da `test_v2`); la regola v2 applicata anche con Rn = 0 (da `test_doppio` isa 1);
  `SEND` che copia il riporto di `a` in Python o in C++ (da `test_fuzz`); `esporta` con Rn sempre 0 (da `test_v2`);
  `veloce.py` che perde il riporto della traccia (da `test_v2`).
- Il programma v2 di PicoRV32 scritto da `prova_v2.py` (`/tmp/pico_v2.fnxp.*`), ricontrollato in un secondo modo.
  Ho letto i bit 63-59 e 58-48 direttamente dal binario, con i codici presi da `isa.csv` e senza `isa.py`
  (`verifica_pico.py`). Risultati: sha256 giusto, `isa` 2, Rn 256. Pipeline: 0 violazioni, `rd` massimo 118.
  `SEND`: 0 violazioni, `rd` 1.792-1.835. In tutto 263 `SEND` e 158 `NOP`.
- Traccia su un programma vero con L = 14, mentre il fuzz usa L 1-4 (`traccia_pico.py`, `completa_pico.py`):
  - 40 Vcycle di PicoRV32 v2 con il banco del firmware: tracce ordinate uguali fra Python e C++ (80.960 effetti
    `p`, 10.520 `n`, 14 `m`) e stesso stato;
  - 300 Vcycle: lo stato a fine Vcycle è uguale allo stato a inizio Vcycle più gli effetti della traccia applicati
    in ordine. Questo vale per V, C e M nel Python e per V e C nel C++ (`veloce.py` non mostra M). Quindi la traccia
    è **completa**: nessun cambio dello stato fuori dalla traccia.

## Risposte

**A. Il modello v2 segue il contratto? Sì.** Ho controllato riga per riga contro `ISA.md` v2 §1, §2 punto 5, §4 e §8.
- Rn: deve essere presente con `isa` = 2, intero, potenza di 2 e 1 ≤ Rn ≤ R/2. È rifiutato con `isa` = 1. Lo
  controllano tutti e due i modelli: il C++ nel lettore del `.fnxm`, dove Rn = 0 vuol dire v1.
- Regola delle parti: le istruzioni che scrivono `rd` (tutte tranne `SEND`, `XSEND`, `LST`, `NOP`) devono avere
  `rd` < R − Rn; un `SEND` deve avere `#rd` ≥ R − Rn. La controlla `modello_rif` al caricamento, e il C++ la
  ricontrolla nel lettore.
- L'host scrive in una parte qualsiasi (valori iniziali, ingressi, scambi): nessun controllo lo vieta. Lo provano
  `prova_letture_e_host_in_tutte_e_due_le_parti` e il fuzz, dove i posti dell'host vanno anche nei registri 12-15.
- `LST`/`LLD`, `XSEND` e i tempi non cambiano rispetto alla v1.
- Traccia: `p` a t + L, `m` a t + L (solo con predicato 1), `x` a t + L, `n` a t + L + h + 1. Gli h sono calcolati
  come in ISA §4, nei due modi del C++ e nel Python. È uguale nei due modelli (fuzz, PicoRV32) e completa
  (`completa_pico.py`).

**B. I test provano quello che dicono? Sì, con una lacuna piccola (B2).** 13 guasti miei su 14 sono presi.

**C. compila_v2.py: sì.**
- Su PicoRV32 (FNX-IR 42c73f1085104117, k 8) dà lo stesso VCPL 587 e le stesse istruzioni della v1, un programma
  accettato dal modello v2 e lo stato uguale all'interprete per 621.533 cicli fino a "ok" (RIPORTATO da
  `/tmp/p2_pico.log`, e la regola ricontrollata da me sul binario).
- Il compilatore della fase 2 resta intatto: nessun file cambiato. Dopo `compila` (anche quando finisce con un
  errore) `CAL._registri is ORIGINALE` è vero (MISURATO, `parti_piccole.py`).
- Rilievo B1 sul commento del riparo.

**D. Piano §2 e §4: sono corretti e coerenti.**
- Costo di N1, rifatto con un programma: k · (R + W) / VCPL = 8 · 18.432 / 587 = 251,2 Vcycle e
  64 · 18.432 / 1.232 = 957,5 Vcycle. Due letture fisse su 24.000 Vcycle fanno 7,98%; N per il 10% è 2.512
  (PicoRV32) e 9.575 (Rocket). k 8 e VCPL 587 di PicoRV32 sono quelli misurati oggi (`/tmp/p2_pico.log`).
- R + W parole per core è giusto: il banco tiene V e C nella stessa voce da 17 bit (`rf_diviso_rete256_lutram.v`).
- Link y: ha i tre candidati giusti (il messaggio nuovo con dx = 0, quello arrivato da x − 1 che ha finito x, quello
  arrivato da y − 1). Uno che arriva da y − 1 non va mai in x, perché si instrada prima x e poi y (ISA §4).
- "Il banco N4 legge il valore vecchio nello stesso ciclo della scrittura": è vero, perché `rf_diviso_rete256_lutram.v`
  ha la lettura sincrona `rd <= m[ra]` sullo stesso fronte della scrittura. Quindi scrivere a t + L − 1 vuol dire
  essere visibili a t + L.
- `LLD`: una `LST` emessa dopo la `LLD` scrive a ≥ t + L, cioè dopo la lettura della memoria. Il discorso del piano
  regge, se la `LLD` legge la memoria entro t + L − 2.

## Rilievi

### Confermati (provati, non corretti: non tocco i file)

**B1 — BASSO. Il "riparo" di una parte troppo piena non fa niente.**
- Dove: `compila_v2.py`, commento di `ErroreParti`: "si riconosce come ErroreRegistri: il compilatore prova a
  ripararlo".
- Perché non è vero: `compila._riparando` prende l'errore e chiama `registri.ripara`. Questa conta i registri con
  `pianifica(..., solo_conto=True)`, cioè `_conta_registri` → `_alloca` della v1, che non è sostituito e usa la
  soglia 2.048 senza parti. Così il riparo si ferma subito senza spostare niente, e la ricompilazione dà di nuovo
  `ErroreParti`.
- Prova: `/tmp/rev-est-f3-p1/parti_piccole.py 32` (PicoRV32, k 8, Rn 32) stampa
  `ripara chiamato, info giri 0 prima {}` e poi
  `Rn 32 ErroreParti core 0: 44 registri nella parte della rete, più di 32`.
- Effetto: un errore pulito, mai un programma sbagliato. Il piano B di P2 ("k più alto") resta valido.
- Da fare: correggere il commento, oppure sostituire anche `_conta_registri`.

**B2 — BASSO. Nessuna prova copre il controllo Rn ≤ R/2 nel lettore C++.**
- Guasto: in `motore.cpp`, `p.Rn <= p.R / 2 &&` diventa `p.Rn <= p.R &&`. Nessuna prova se ne accorge: `test_v2`,
  `test_fuzz 3000 1`, `test_doppio` e `test_modello` con isa 1 e 2, `test_corri` (`mut.py`: "C++ lettore: Rn fino a
  R: NON PRESO").
- Il guasto di `test_guasti_cpp` "Rn non controllato nel lettore" toglie tutta la condizione, e lo prende solo il
  caso Rn = 3 (non potenza di 2). Un Rn potenza di 2 oltre R/2 (per esempio 2.048) non è mai provato sul C++.
- Effetto: piccolo. È il secondo controllo, perché `esporta` scrive solo programmi già controllati da `modello_rif`.
- Da fare: in `prova_fnxm_fatto_a_mano`, provare anche Rn = R (potenza di 2) nel `.fnxm` fatto a mano.

**B3 — BASSO. Citazione di riga spostata nel piano.**
- `PROGETTO-fase3.md` §2: "il modo veloce applica le scritture alla fine del ciclo di emissione (`motore.cpp`
  r. 7-9)".
- Questo è vero per `fase2/modello/motore.cpp`. Nella copia `fase3/modello/motore.cpp` le righe 7-9 sono la testata
  nuova della copia, e la frase sta alle righe 12-14 (`sed -n 5,16p`).
- Da fare: scrivere il percorso, oppure aggiornare il numero delle righe.

### Corretti
Nessuno: è il primo giro e non cambio i file.

### Aperti
Nessuno di voto CRITICO, ALTO o MEDIO.

Notato, ma non è un errore: `test_v2.prova_rete_collisioni` ha perso il secondo caso "non è nel programma" (il `SEND`
verso il core 1, nel toro ma non nel programma). Lo stesso controllo lo prova il caso del core 4, e il guasto
"SEND verso un core non nel programma" di `test_guasti` è preso.
