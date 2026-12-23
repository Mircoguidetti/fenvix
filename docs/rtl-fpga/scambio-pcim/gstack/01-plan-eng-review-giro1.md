# Giro 1: gstack `plan-eng-review` su `SCAMBIO.md` e `PROGETTO-scambio.md` (23/12/2026)

**Esito: NON PULITO. Critici 0 / alti 2 / medi 3 / bassi 2.**
Per il core v4 il protocollo è buono: nessun blocco, nessuna perdita, nessun dato vecchio preso per buono. I due alti si correggono con poche righe nei documenti, prima di scrivere il codice:
uno riguarda l'indirizzo dei campanelli (regola della shell), l'altro la strada B.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** i due documenti; ISA v4 §5; `fnx4_macchina`, `_raccolta`, `_consegna`, `_passo`; `CL.md`; `PROGETTO-core-v4.md` (§2.4, §2.5 e le righe su scambio, prove e attacco); `CONFRONTO-D4.md`;
  `fase3a/RISULTATI.md` e le righe grezze; `piattaforma_finta.cpp`; spec della shell r. 225-356, ERRATA, `How_To_Detect_Shell_Timeout.md`, porte PCIM in `cl_ports.vh`, gli esempi PCIM di AWS.
- **Verificato eseguendo (programmi miei in `/tmp/rev-scambio-gs1`):** `modello.py` (il protocollo con ritardi a caso), `stradaB.py`, `campanello.py`, `p/tb.cpp` (il `fnx4_passo` vero in Verilator).
- **NON verificato:** la shell vera (che cosa fa davvero con un indirizzo che non corrisponde ai byte scritti); clock e area; 8 FPGA insieme. Il modulo non esiste: qui si giudica il progetto. `modello.py` è una
  mia lettura del progetto, a passi e non a cicli: non prova l'RTL che verrà. Il CRC lì è sostituito da un confronto esatto.
- **Skill:** seguite tutte le sezioni di revisione. Saltati, come chiesto: script che scrivono fuori dal repo, telemetria, registri, Aside, Codex, secondo parere. Le "righe di realtà" sono fatte a mano, senza lo script.

## Rilievi

### A1. ALTO: manca la regola sull'indirizzo dei campanelli, e nessuna prova la guarda (fiducia 8/10)
- **Regola:** `AWS_Shell_ERRATA.md` r. 10: "Address must match DoubleWord(DW) address of the transaction". Spec r. 291-301: con byte enable illegali la scrittura torna `SLVERR` e "will not be passed to the instance".
- **Contratto:** §5 r. 97-98 dice che le regole di ERRATA sono "rispettate dal modulo", ma per il campanello scrive solo "8 byte di fila". Di `AWADDR` non dice niente. Neanche l'arbitro della memoria finta (PROGETTO r. 65-66) lo guarda.
- **Controesempio:** la FPGA 3 suona a chi ha i campanelli in P. Con `AWADDR` = P e `WSTRB` = 0xFF << 24 i byte cadono giusti in Verilator, ma il primo DW scritto è a P + 24. Riguarda tutti i posti tranne lo 0.
- **AWS fa così:** `cl_sde/design/sde_wb.sv` r. 480 e 655: `AWADDR` = indirizzo vero del dato, `WSTRB` spostato di conseguenza. Lo stesso in `cl_tst.sv` r. 728 e 792.
- **Perché conta:** se la shell rifiuta, non arriva quasi nessun campanello e lo scambio è fermo, dopo aver passato tutte le prove. Che la shell vera rifiuti non è provato; che la regola ci sia e manchi nel contratto sì.
- **Correzione:** §5: "campanello: `AWADDR` = riga + 8 × posto, `AWSIZE` = 6, `AWLEN` = 0, `WSTRB` = 0xFF << (8 × posto)". Nell'arbitro: errore se `AWADDR[5:2]` non è il primo DW scritto. Un guasto in più: indirizzo allineato a 64 B.

### A2. ALTO: la strada B, come è scritta, viola la porta del modulo (fiducia 9/10)
- **Contraddizione:** §5 r. 74: "Le righe di un lotto arrivano di fila, `tx_riga` da 0"; §5 r. 89: se no errore 4 e "il messaggio porta le righe arrivate". §6 r. 104-106: B usa **un lotto per coppia** e "manda la riga quando è piena, anche mentre calcola".
- **Controesempio:** FPGA 3 di `A2-k96-a-a0` (7 lotti da 619-625 parole), parole in ordine a caso (ordine IPOTIZZATO). `stradaB.py`: "righe piene durante il calcolo 133 di cui dopo una riga di un altro lotto 132". Sono righe
  di lotti diversi mescolate: errore 4, e chi riceve prende per buono (il CRC torna) un lotto con righe mancanti.
- **Anche con un ordine migliore:** un lotto aperto a metà calcolo ferma tutti gli altri lotti della stessa porta.
- **Correzione (consigliata, deciso da Claude, da rivedere):** il modulo resta com'è. In §6: B raccoglie le righe nella sua memoria di uscita e manda un lotto solo quando è intero, con più lotti per coppia se vuole partire prima. È quello che
  fa già `fnx4_raccolta`, che B riusa. L'altra via, un buffer aperto per destinazione nel modulo, costa memoria e serve solo a B.
- In più, un lotto con un errore 4 non deve partire come buono: meglio buttarlo tutto, l'errore resta acceso.

### M1. MEDIO: `rx_pronto` senza una regola può bloccare la strada B (fiducia 8/10)
- **Testo:** §6 r. 107-110: B riceve a motore fermo, "2 posti per lotto", e con `rx_pronto` basso "le righe aspettano nel buffer del modulo". Non dice dove stanno i 2 posti. Il buffer è **uno solo per tutti i mittenti**.
- **Regola violata:** ISA v4 §5.1: con una coda di arrivo unica la macchina si blocca (MISURATO lì: 17 programmi su 86). La prova di `PROGETTO` §3 r. 51 vale solo perché la v4 accetta sempre.
- **Controesempio:** in testa c'è il lotto k + 1 di A, che non può entrare nei registri; dietro c'è il lotto k di C, che serve per andare avanti. `stradaB.py` (4 FPGA, calcolo 3.000 cicli, 300 corse):

  | Ritardi possibili (cicli) | 2 posti solo nei registri | 2 posti in una memoria sua |
  | --- | --- | --- |
  | 890-1.878 | 0 bloccate | 0 |
  | fino a 6.000 | **300 bloccate su 300** | 0 |

  Con i ritardi attesi quindi non capita; ma l'ISA chiede che il risultato non dipenda dal ritardo (§5.4).
- **Correzione:** §5: "`rx_pronto` può restare basso solo per un numero di cicli limitato, che non dipende da altri lotti né dal motore". §6: i 2 posti stanno in una memoria di arrivo di B. Nelle prove: `rx_pronto` a caso (oggi non c'è in nessuna riga).

### M2. MEDIO: "ne dipende per una cosa sola" (§7) non è vero (fiducia 9/10)
- **Testo:** §7 r. 113-117 dà per ignoto in che ordine si vedono due scritture della stessa FPGA, e dice che il contratto dipende solo dagli 8 byte interi. Dipende anche dall'ordine di **due campanelli nello stesso posto**.
- **Controesempio:** si suona `coda` = 10, poi 20; la memoria applica 20 e poi 10; nessun altro traffico. `campanello.py`: "in ordine: legge fino a 20, al contrario: legge fino a 10 (mandate 20 righe)". Nessuno risuona: la macchina
  aspetta per sempre, senza errori accesi. Lo stesso vale per `letto`.
- **Quanto è probabile:** poco. AXI tiene in ordine due scritture con lo stesso `AWID` e PCIe le scritture normali (conoscenza generale, non trovata nei documenti di AWS). Per questo è medio.
- **Correzione:** scrivere la seconda ipotesi in §7 e tenerla nella memoria finta (stesso indirizzo = in ordine). Oppure risuonare l'ultimo campanello ogni tanto se non c'è altro traffico: costa pochi byte e toglie l'ipotesi.

### M3. MEDIO: spegnere in mezzo al traffico lascia il core v4 fermo per sempre, e il contratto non lo dice (fiducia 9/10)
- **Testo:** §4 regola 7 e §5 registri 2-3 dicono come si riaccende lo scambio, non che cosa succede a lotti e crediti persi, né quanto valgono `tx_pronto`, `cr_pronto` e `rx_v` da spento. La prova "spegnere e riaccendere in mezzo al traffico"
  (PROGETTO r. 74) non dice che risultato si aspetta.
- **Controesempio:** il conto delle copie in viaggio si azzera solo con `rst` (`fnx4_passo.sv` r. 82-87). Eseguito sul `fnx4_passo` vero, Q = 2, credito mai tornato: "corsa 3 ... stato 2 (corsa), ciclo 5, copie in viaggio 2", fermo; "dopo la
  riscrittura delle tabelle: copie in viaggio 2"; "dopo rst: 0". Neanche ricaricare il programma va bene: ISA §5.6 vuole prima il trasporto vuoto.
- **Correzione:** in §4: si spegne solo a trasporto vuoto; se no, dopo si dà `rst` al core. Quindi `rst` del core **separato** da quello dello scambio (se si azzera anche lo scambio con letture in volo, il modulo non sa più che ci sono e
  può riusare un `ARID` occupato) e un comando nell'OCL. Va nell'elenco del §7 di PROGETTO. Da spento: `tx_pronto` = `cr_pronto` = 0, `rx_v` = `cred_v` = 0, buffer vuoti alla riaccensione.

### B1. BASSO: la lettura delle righe dura un po' più di "288 + n" (fiducia 9/10)
- MISURATO nella 3a (`corsa-21-12.txt` r. 20-26): 8 righe 315 cicli (la formula dà 296), 16 righe 334 (304), 32 righe 344 (320), 64 righe 416 (352). Quindi 19-64 cicli in più, il 3-5 % del totale per i lotti da 8-20 righe.
- **Correzione:** usare la tabella misurata nella formula di PROGETTO §4 e nella memoria finta. La conclusione (sotto 890 per lotti corti, senza altri lotti) non cambia.

### B2. BASSO: la definizione del CRC nel contratto è ambigua (fiducia 9/10)
- §2 r. 33 dice "la stessa dell'istruzione `crc32`". L'istruzione da sola, partendo da 0, su "123456789" dà `0x58E3FA20`; il valore atteso in PROGETTO r. 75 è `0xE3069283` (partenza a tutti 1, inversione alla fine). Rifatti tutti e due.
- **Correzione:** scrivere nel contratto partenza `0xFFFFFFFF`, inversione finale e il valore di controllo.

## Le sezioni della skill
- **Scope challenge:** circa 10 file nuovi (STIMATO), 3 moduli RTL. Struttura tenuta: ogni file ha un compito (deciso da Claude, da rivedere). Nessun circuito PCIM nostro esiste già; si riusano controllo delle prove e memoria finta della 3a. Ambito accettato com'è.
- **Architettura, seconda forma guardata:** niente campanelli, chi riceve legge il prossimo posto dell'anello e si fida di `pos` e CRC. Toglie una lettura (288 cicli) ma ne vuole una per mittente. La scelta del progetto (una riga per tutti) è migliore
  oggi; la seconda resta il miglioramento già scritto in §4. Niente bandiere rosse oltre A2 (`rx_pronto` e il lotto aperto fanno uscire la strada B dal contratto).
- **Qualità:** nomi e larghezze delle porte uguali a `fnx4_macchina.sv` r. 39-47. Contratto e progetto non si contraddicono fuori dai rilievi.
- **Prestazioni:** nessun rilievo oltre B1.
- **Prove:** quello che manca, per rilievo:

```
manda ─ raffiche, 4 KB, crediti, anello pieno ............ [previsto]
      ├ indirizzo del campanello = primo DW ............... [MANCA] A1
      └ righe di lotti mescolate -> errore 4, lotto buttato  [previsto l'errore, MANCA l'esito] A2
ricevi ─ fuori ordine, rilettura, giro di pos, CRC ........ [previsto]
      ├ ultimo campanello, poi silenzio ................... [MANCA] M2
      └ rx_pronto basso a caso ............................. [MANCA] M1
vita   ─ spento -> acceso, trasporto vuoto ................ [previsto]
      └ spento con lotti in volo + rst del core ........... [MANCA l'esito atteso] M3
```
- **Casi di guasto silenziosi (senza errore acceso):** M1 e M2. Gli altri accendono un bit: `BRESP`, `RRESP`, campanello impossibile, 255 riletture. Consiglio: il programma host tenga comunque un tempo massimo per corsa.
- **Fuori ambito:** innesto nella CL, V = 2, lettura anticipata delle righe, clock della CL sotto 250 MHz. **Lavoro in parallelo:** no, un modulo solo. **TODO nuovi:** nessuno.

## Punti
**Confermati (nessun rilievo):**
- niente blocchi e niente perdite con la v4: `modello.py`, 150 corse, 1-8 mittenti, anelli da 512 a 2.048 righe, scritture in ritardo e fuori ordine (stesso indirizzo in ordine): "bloccate 0 riletture 41580", tutto consegnato una volta sola e in ordine;
- dati vecchi: li fermano sessione, `pos` e CRC; un bit di generazione basta, se il controllo scorre i posti nell'ordine in cui sono stati riservati (scriverlo);
- ISA v4 §5.1, §5.2, §5.5, §5.6 con la v4: ordine per coppia, lotti di mittenti diversi che non si fermano, host che svuota sempre, numero di corsa lasciato alla consegna; lotti al più 255 righe (8 bit nelle tabelle);
- shell: 4 KB, `INCR`, 64 B, `ARID` unici, 24 + 8 = 32 letture, `RREADY` e `BREADY` alti; `AxUSER` lo ignora la shell (`cl_dram_hbm_dma.sv` r. 278);
- numeri rifatti: 604 + 2n e 704 + 2n come somma; 1,33 byte su 50,4 per ciclo; 8-20 righe; 16 BRAM36 (512 / 72 = 8 per buffer); 3/4 di anello = 384; A 9-15 = 32 KiB-2 MiB; 104 registri su 128; 5 giorni; X = 1.700. Etichette giuste.

**Correzioni da fare:** A1, A2, M1, M2, M3 prima del codice (solo testo e prove in più: meno di mezz'ora per Claude, STIMATO); B1 e B2 insieme.

**Aperti (serve la F2, già dichiarati nel progetto tranne l'ultimo):** ordine delle scritture visto da un'altra FPGA; 8 byte interi; 8 FPGA insieme e l'altro socket; la banda con 8 letture da 4 KB in volo, il massimo che il buffer da 512 righe
permette (la 3a ha misurato 4 → 9,7 GB/s e 16 → 12,6, non 8).
