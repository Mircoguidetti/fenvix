# Revisore esterno, giro 3 — PROGETTO-core-v4.md (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 3 bassi.

## Cosa ho letto e provato
- Letti: il progetto; `ISA-v4.md` e `isa-v4.csv` interi; `modello_v4.py` intero; in parte `genera_v4.py` e `prove_v4.py`; l'ISA v2
  (`contratti/ISA.md`); `fnx_core.sv`, `fnx_macchina.sv`, `fnx_nodo.sv`; pezzi di `compila.py`, `compila_v2.py`, `conti_v4.py`,
  `PIANO-v4.md`, `RISULTATI-A2.md`.
- Provato: ho riscritto **il progetto** (non l'RTL) dentro il modello v4, che continua a controllare le regole del contratto: decisione
  spostata di DP cicli, agenda letta in anticipo una voce per ciclo, prenotazioni, code FIFO e raccolta a tabella con CN = 8,
  consegna a giro che scrive una parola per ciclo, scolo. Confronto con l'interprete di `genera_v4`: stato, uscite, j.
  Script in `/tmp/rev-est-g3/` (`progetto.py`, `prova.py`, `code_pause.py`, `primo_periodo.py`).

## Cosa NON ho provato
- L'RTL e il codice in `lab/rtl-fpga/core-v4/` (non guardati, come chiesto). I rapporti degli altri revisori (non letti).
- Programmi densi, L > 5, tori più grandi di 3 × 2, i limiti di misura (64 lotti, XF = 512): nella mia prova una coda non passa 3 parole.
- "60 programmi v2 su 60 rifiutati" (§1): non rifatto. Area e frequenza: non misurabili qui.

## Rilievi

### M1 — MEDIO. Non è scritto quando vale il numero di corsa nuovo; se vale prima dell'avvio, la macchina si blocca
- §2.5 mette "numero di corsa" fra i registri della porta dell'host, accanto a N e maschera. In quella porta (v2,
  `fnx_macchina.sv`) ogni registro è una scrittura a parte e `avvio` è un'altra. §2.4 dice: corsa più nuova → aspetta; FPGA
  ferma → si butta. Fra la scrittura del numero e l'avvio la FPGA è ferma con il numero **già nuovo**: i lotti buoni di una FPGA
  partita prima, o dell'host, non sono più "più nuovi" e si buttano. ISA §5.2 e §5.6 dicono che devono aspettare.
- Prova: `prova.py 0,150 "numero_presto=True"` (numero scritto subito, avvio dopo): 57 programmi giusti, 77 "macchina bloccata",
  gli altri con un lotto fuori ordine. Gli stessi semi con il numero che cambia all'avvio: tutti giusti.
- La prova "FPGA che parte tardi" (§3) lo vede solo se il ritardo sta fra le due scritture: non è scritto.
- Correzione: in §2.5 una riga: "il numero scritto dall'host vale per la consegna solo dal ciclo dell'avvio; fino ad allora la FPGA
  confronta con quello di prima; il caricamento e il ripristino scrivono invece il numero in uso". In §3: il ritardo della FPGA che
  parte tardi sta fra la scrittura del numero e l'avvio, con lotti che arrivano in mezzo.

### B1 — BASSO. "Non ci devono essere pause" (§3) è falso nel primo periodo di una corsa
- L'agenda si legge una voce per ciclo e all'avvio non ha anticipo, solo i 4 cicli di preparazione. Se le voci dei primi cicli sono
  di più, la FPGA si ferma con qualunque X e qualunque Q.
- Prova: `primo_periodo.py`, ingressi fermi, Q = 4, X = 200, scambio di 1 ciclo, 3 FPGA: 2 pause in 150 programmi, tutte nel primo
  periodo (seme 93: 8 voci entro il ciclo 2); zero nei periodi dopo. Con 8 FPGA le voci all'inizio sono di più.
- Il risultato resta giusto: costa pochi cicli per corsa. Correzione: scrivere "dal secondo periodo", oppure preparazione lunga
  quanto le voci che servono.

### B2 — BASSO. §2.7 non dichiara il limite sulle righe dei lotti
- La memoria di uscita e quella di arrivo tengono Q copie intere di ogni lotto (§2.3, §2.4), quindi hanno un numero massimo di righe.
  §2.7 elenca Cp, W, Q, numero di lotti e lunghezza delle tabelle, non le righe. Il contratto non mette un tetto alle voci di un lotto
  (ISA §5.1, §8). Le due memorie mancano anche dai conti di memoria.
- Correzione: aggiungere "righe totali dei lotti × Q" ai rifiuti, e una riga STIMATA per queste memorie.

### B3 — BASSO. La conversione per i chip veri con F = 1 (§4) chiede più di quello che è scritto
- §4 dice: `XRCV` in testa, `XSEND` in coda, "tutto il resto spostato". Ma `compila_v2.py` usa `compila.py`, che mette in `init`
  solo i valori diversi da zero (r. 149-155, `if v:`). In v4 una costante a zero fuori da `init` è un temporaneo e leggerla è
  un errore (ISA §2.5; `modello_v4.py`, "legge r…, non scritto in questo Vcycle"). Lo stesso progetto mette "costanti a zero, uscite
  riscritte, mappa" fra le cose che mancano (1 g), ma solo per più FPGA.
- Correzione: aggiungere costanti a zero, uscite costanti e mappa v4 alla conversione di §4.

## Cosa ho attaccato e regge
- **Blocchi e corse critiche:** 299 + 1.396 programmi a caso (22.008 Vcycle, 1.256 programmi con più FPGA), DP da 1 a 8, partenze sfasate,
  Q da 1 a 4, ritardi fino a 60, ingressi a flusso, fermi e reattivi, fermate, ripristini a j = 7, 65.533 e 2^32 − 5, corse vicine a
  65.535: nessun errore, nessun blocco. Altri 150 con DP = 20: giusti.
- **La prova vede gli errori:** senza azzerare le prenotazioni all'avvio (§2.2) si bloccano 94 programmi su 149. Senza aspettare la
  consegna nello scolo, invece, la mia prova a caso non vede niente (300 semi): serve davvero la prova diretta che §3 già prevede.
- **"Il caso peggiore per le code è senza pause" (§2.3):** 14.285 casi a caso con pause, nessuna coda più piena.
- **Credito al primo `XSEND`:** più severo del contratto e non blocca, anche con Q = 1. **Scolo che butta ingressi e fermate:** va bene,
  l'host rimanda tutto (ISA §5.5).
- **Apertura con j spostato di DP:** nessuna copia riscritta mentre si legge (provato). Il ciclo in più per la lettura della cassetta
  l'ho controllato solo ragionando: nella mia prova `XRCV` legge al ciclo di emissione.
- **Conti:** §6 fa 18 g, §4 fa 10 g; 5 + 2 g e 3 + 1 g tornano con le fonti; XF + cassetta contro il buffer v2: 1 BRAM36 contro 4,
  cioè 3 in meno; con L = 14 gli stadi vuoti sono 11.
