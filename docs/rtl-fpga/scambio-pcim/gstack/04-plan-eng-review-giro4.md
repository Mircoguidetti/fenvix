# Giro 4: gstack `plan-eng-review` su `SCAMBIO.md` e `PROGETTO-scambio.md` (23/12/2026)

**Esito: PULITO. Critici 0 / alti 0 / medi 0 / bassi 2.**
I cinque rilievi del giro 3 sono corretti nel testo; uno (la prova "risposte lontane") resta debole. La correzione più importante, `rst` e caricamento sempre, è provata sulle macchine v4 vere: 600 casi su 600 giusti.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** i due documenti (commit a24b2931) e le differenze dell'ultimo commit; i rapporti dei giri 2 e 3; ISA v4 §2-6; `fnx4_macchina`, `_raccolta`, `_consegna`, `_passo`, `_core`; `CL.md` §1-4; `PIANO-v4.md` (righe sullo scambio);
  `fase3a/RISULTATI.md` (prime 80 righe); spec della shell r. 225-306 ed `AWS_Shell_ERRATA.md` (aws-fpga c067141).
- **Verificato eseguendo (`/tmp/rev-scambio-gs4`, copie, niente cambiato nel repo):** `cade.py` = banco v4 vero (Verilator 5.054) con un host che cade; `m2`-`m6.cpp` = modello del protocollo del revisore esterno del giro 3 (non mio), a cui ho aggiunto la consegna
  che legge il buffer dopo il controllo; `vecchia.py` = i controlli della regola 3 su un anello vecchio; `conti.py` = durate, giorni, indirizzi.
- **NON verificato:** la shell vera; clock e area; 8 FPGA insieme; la durata delle prove nuove. Il modulo non c'è: si giudica il progetto, e i modelli sono una lettura del testo.
- **Skill** (1.113.3.0, 25e7792): seguite tutte le sezioni di revisione. Saltati, come chiesto: script che scrivono fuori dal repo, telemetria, registri, Aside, Codex, secondo parere. "Righe di realtà" a mano. Decisioni: "deciso da Claude, da rivedere".

## I rilievi del giro 3
| Rilievo | Corretto? | Prova |
| --- | --- | --- |
| M1 host che riparte | sì | regole 7.2 e 8. Macchine v4 vere, ingressi e stati a caso già consegnati con il numero della corsa dopo: con `rst` e caricamento **300 su 300 giuste** a FPGA ferma e **300 su 300** in mezzo a una corsa; senza `rst` (controllo) **0 su 300** |
| B1 "risposte lontane" | nel testo sì, ma la prova può ancora non vedere il guasto | B2 qui sotto |
| B2 memoria dopo 1 ms | sì | regole 7.3 e 8, §7. L'ordine scritto nella regola 8 ha un difetto nuovo: B1 qui sotto |
| B3 quando si spengono gli errori | sì | regola 7.5: li azzera l'accensione. L'errore 0 (accensione prima di `fermo`) non accende, quindi resta visibile |
| B4 durate | sì | rifatto: 62-125 s più 1-2 min di compilazione = 2-4 min |

L'errore 6 a tempo (nuovo) va bene: 2-3 ms sono 500-750 mila cicli, sopra l'1 ms ammesso al §7; provarlo costa 4-8 s per corsa alla velocità scritta nel progetto.

## Rilievi

### B1. BASSO: la regola 8 mette l'azzeramento degli anelli prima di avere la memoria (fiducia 8/10)
- **Testo:** regola 8: "Un programma host appena partito fa i punti 1-3 prima di chiedere memoria". Il punto 3 finisce con "Azzerare anelli e campanelli": senza memoria non si può. Il punto 4 non lo ripete, e il file di pagine grandi "resta al suo posto", cioè con il contenuto vecchio.
- **Controesempio (`vecchia.py`):** di solito salva la sessione nuova (registro 6 = 1, sessione 2: "niente di nuovo"). Ma dopo una ricarica dell'AFI (regola 9) il registro 6 è 0 e la sessione torna 1, quella del contenuto vecchio: il messaggio vecchio passa tutti i controlli,
  CRC compreso: "CONSEGNATO lotto 5 corsa 1 k 0". Con l'azzeramento dopo l'apertura: "niente di nuovo".
- **Perché basso:** l'azzeramento è scritto, e chi programma se ne accorge appena prova a farlo senza memoria.
- **Correzione:** regola 8: "fa i punti 1 e 2 e aspetta 1 ms, poi chiede la memoria, **la azzera sempre** (il file può avere il contenuto vecchio) e va al punto 4".

### B2. BASSO: la prova "risposte lontane", con i numeri scritti adesso, può ancora non vedere il suo guasto (fiducia 7/10)
- **Testo:** `PROGETTO` §5: "letture fra 20 e 2.000 cicli, righe che si vedono fino a 3.000 cicli dopo, lotti da 1-20 righe, almeno 100 corse ... con un guasto apposta che toglie l'attesa". I numeri vengono dal modello del giro 3 (15 e 5 corse sbagliate su 100).
- **Prova:** stessi numeri in un altro modello, con il guasto: **0 corse sbagliate su 100** (tutte le righe in ritardo), 0 su 100 (una su 8), 0 su 100 (una su 100). Con `rx_pronto` alto un ciclo su 16: 2 su 100, 0, 0. Senza il guasto sempre 0. Il guasto c'è (1 su 600 con parametri a caso), ma dipende troppo da come è fatto il banco.
- **Perché basso:** la regola dei guasti ("almeno una prova se ne accorge") lo farebbe scoprire.
- **Correzione:** aggiungere un **caso diretto**: un messaggio che fallisce il controllo con dietro una lettura da 2.000 cicli; le righe nuove arrivano in 20 cicli sullo stesso posto e `rx_pronto` tiene ferma la consegna finché arriva la risposta vecchia.

## Le sezioni della skill
- **Scope:** circa 10 file, 3 moduli RTL (STIMATO). Accettato com'è, struttura tenuta. **Righe di realtà:** nessun lavoro uguale nel repo; decisione D4 rispettata; numeri rifatti (sotto); nessun comando nuovo; una sola consegna. `PIANO-v4.md` r. 472 dice ancora 5 giorni e non 7: già segnalato nel giro 3, da dire a Mirco.
- **Architettura:** nessun rilievo. Seconda forma (un anello unico per lettore) già guardata nel giro 2. Bandiera rossa del giro 3 (conto dei lotti diviso fra host e FPGA) chiusa: chi riparte non si fida del conto. Modello con consegna dopo il controllo: 600 corse, 895 mila lotti, 0 blocchi, 0 errori; senza ripetere i campanelli 35 bloccate su 300.
- **Qualità:** 1 rilievo (B1). Regole 7, 8, 9, registri 2-4 e §7 vanno d'accordo fra loro sul resto. Registro più alto 102, sta in 7 bit; 8 anelli da 128 KiB = 1 MiB, poi i campanelli.
- **Prestazioni:** nessun rilievo. Rifatti: 8 righe 639-739 cicli, 20 righe 674-774; giro dei campanelli 8 × 512 = 4.096; guasti 17,7 min; giorni 5,0 + 2.
- **Prove:** 1 rilievo (B2).
```
manda  ─ me stesso, raffiche, crediti, anello pieno ............. [previsto]
ricevi ─ fuori ordine, riletture, rx_pronto, pos, CRC ........... [previsto]
       └ risposta vecchia dopo una nuova ........................ [previsto, manca il caso diretto] B2
vita   ─ spegnere nel traffico, SLVERR, errore 6 ................ [previsto]
       ├ host che cade con un ingresso consegnato ............... [previsto; vuole la macchina v4 vera, non una finta]
       └ file di anelli con il contenuto vecchio, AFI ricaricata . [MANCA, basta un caso] B1
```
- **Guasti silenziosi:** nessuno critico; B1 lo sarebbe solo saltando un azzeramento scritto. **Fuori ambito:** innesto, V = 2, lettura anticipata. **Che cosa c'è già:** controllo e memoria finta della 3a, `prove4.py`, `guasti4.py`, `b4_azzera` del banco v4 (reset a metà corsa: si riusa per la prova dell'host che cade).
- **In parallelo:** no, un modulo solo. **TODO nuovi:** nessuno. **Decisioni aperte:** i 2 giorni in più in `PIANO-v4.md`. **Compiti:** T1 B1 (una frase), T2 B2 (un caso diretto).
