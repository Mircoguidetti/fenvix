# Giro 2: gstack `plan-eng-review` su `SCAMBIO.md` e `PROGETTO-scambio.md` (23/12/2026)

**Esito: PULITO. Critici 0 / alti 0 / medi 4 / bassi 4.**
I sette rilievi del giro 1 sono corretti. Le parti nuove reggono: il campanello ripetuto toglie davvero l'ipotesi sull'ordine, la regola di `rx_pronto` e lo spegnimento sono giusti.
Prima di scrivere l'RTL conviene aggiungere le frasi di M1 e M2: senza, un circuito che segue i documenti può bloccarsi o consegnare righe sbagliate senza un errore acceso.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** i due documenti e il giro 1; ISA v4 §5; `fnx4_macchina`, `_raccolta`, `_consegna`, `_passo`; `banco4.cpp` (in parte); `CONFRONTO-D4.md`, `CONFRONTO-D4-stime.md` (righe sul PCIM); `CL.md` §2-6; `PROGETTO-runtime.md`;
  `fase3a/RISULTATI.md` e `corsa-21-12.txt`; spec della shell r. 225-356, `AWS_Shell_ERRATA.md`, `sde_wb.sv`, porte PCIM di `cl_ports.vh` (aws-fpga c067141).
- **Verificato eseguendo (`/tmp/rev-scambio-gs2`):** `campanelli.py`, `ricevi.py`, `sé.py`, `tardi.py` (modelli miei, a passi); `prove4.py --veloce` in una copia (292 casi, 0 errori, 235 s, 0,41 GB nel processo più grande); i conti di durata, banda, stima.
- **NON verificato:** la shell vera; clock e area (Yosys non rilanciato); 8 FPGA insieme; la durata delle prove nuove, che non esistono; il tempo di installazione su GitHub. Il modulo non c'è: si giudica il progetto. I modelli sono una mia lettura del testo.
- **Skill** (1.113.3.0): seguite tutte le sezioni di revisione. Saltati, come chiesto: script che scrivono fuori dal repo, telemetria, registri, Aside, Codex, secondo parere. "Righe di realtà" fatte a mano. Decisioni: "deciso da Claude, da rivedere".

## I rilievi del giro 1
| Rilievo | Corretto? | Dove |
| --- | --- | --- |
| A1 indirizzo del campanello | sì | `SCAMBIO.md` §5, regole del bus; l'arbitro delle prove lo guarda (`PROGETTO` §5) |
| A2 strada B e righe mescolate | sì | §6: lotto mandato solo intero; §5 errore 4: si butta tutto |
| M1 `rx_pronto` | sì | §5 (limite che non dipende da altri lotti né dal motore), §6 (memoria sua), prova apposta |
| M2 ordine di due campanelli | sì | §3 ripetizione. Provato: scritture fuori ordine, 300 corse, **senza ripetizione 19 bloccate, con ripetizione 0** (`campanelli.py`) |
| M3 spegnimento | sì | §4 regola 8, `rst` separato, `PROGETTO` §5 e §7. Resta un dettaglio sull'ordine: B2 |
| B1 lettura misurata | sì | `PROGETTO` §4. Rifatto: 8 righe 639-739, 20 righe 672-772 |
| B2 definizione del CRC | sì | §2. Rifatto: `0xE3069283` |

## Rilievi

### M1. MEDIO: il partecipante "me stesso" non è definito, e le due letture possibili rompono lo scambio (fiducia 9/10)
- **Testo:** §3: "Ogni FPGA ripete l'ultimo campanello di ogni partecipante attivo"; "Per la FPGA n il posto n (il suo) lo scrive l'host". §5 errore 3: "riga o credito per un partecipante non attivo (buttati)". Nessuna riga dice che fare con +6 del proprio numero.
  Il numero 4.608 = 9 × 512 conta nove partecipanti, ma gli altri sono otto.
- **Se è attivo:** la FPGA 3 suona a sé stessa nel posto 3 della sua riga, che è il posto dell'host. `sé.py`: la memoria resta a `coda` = 0; se succede prima dello sguardo (0,56 % dei campanelli dell'host) l'ultima `coda` dell'host
  non si vede più. L'host non ripete (§3), 0 è "più vecchio" e si ignora: fermo per sempre, **nessun errore acceso**.
- **Se è spento:** il lotto di fermata verso sé stessa (ISA v4 §5.1, c'è in ogni programma con la fermata) cade nell'errore 3 e si butta.
- **Correzione:** §5: "il proprio numero non è un partecipante: +6 si ignora, il modulo non suona e non scrive mai a sé stesso; righe e crediti per sé tornano dentro sempre". Il giro è di 8, al più 4.096 cicli. Prova: tutti e 9 i bit attivi, host che suona una volta e poi tace.

### M2. MEDIO: un posto del buffer liberato prima che la sua lettura torni dà righe sbagliate dopo un CRC buono (fiducia 8/10)
- **Testo:** `PROGETTO` §2: "quel partecipante si rilegge dal messaggio in poi; quello che era già in volo si butta". Non dice quando il posto torna libero.
- **Controesempio:** la lettura 5 (posti 100-107) è in volo, il messaggio prima fallisce, i posti si liberano e vanno alla lettura 9. La 9 torna prima (ordine sparso), il CRC è buono, poi arriva la 5 e ci scrive sopra prima della consegna.
  `ricevi.py`, buffer da 64, ritardi 20-400 cicli: **libera subito: 3 corse su 400 con righe sbagliate consegnate (10 righe)**; libera dopo la risposta: 0 su 400. Con ritardi 20-120: 0 e 0, quindi una prova con ritardi corti non lo vede.
- **Perché conta:** è l'unico modo trovato di dare alla macchina un valore sbagliato in silenzio.
- **Correzione:** "un posto si libera solo quando la sua risposta è arrivata, anche se è della generazione vecchia". Un guasto nelle prove che toglie questa attesa, con ritardi molto diversi fra le letture.

### M3. MEDIO: con i campanelli ripetuti un modulo acceso scrive per sempre, e il contratto non dice cosa succede se il programma host finisce (fiducia 7/10)
- **Testo:** §3: un campanello ogni 512 cicli "anche se non è cambiato niente". Gli indirizzi sono fisici (§5, registri 32 + 8p; spec r. 250). Prima della correzione un modulo senza traffico non scriveva niente.
- **Controesempio:** il programma host si chiude per un errore senza spegnere. Il sistema riprende le pagine grandi, ma ogni FPGA continua a scriverci 250 M / 512 = 488 mila volte al secondo: chi riceve quella pagina trova 8 byte cambiati.
  L'effetto sulla memoria riassegnata viene da come Linux gestisce le pagine grandi (conoscenza generale), non è provato qui.
- **Correzione:** regola 9 in §4: "la memoria degli anelli si libera solo dopo `fermo` di tutte; ogni programma host, appena parte, spegne tutte le FPGA e aspetta `fermo` prima di chiedere memoria; gli anelli stanno in un file di pagine grandi, che non si libera
  se il programma muore". Le prime due in `fnxs_host.h`, la terza nell'elenco di `PROGETTO` §7.

### M4. MEDIO: i giorni non tornano, 3 in testa e 5 in fondo per lo stesso lavoro (fiducia 9/10)
- **Testo:** `PROGETTO` r. 3: "5 giorni STIMATI, di cui circa 3 per questo modulo e 2 per l'innesto, che non è qui". §6: totale **5** senza nessuna riga per l'innesto (0,5 + 0,75 + 1,25 + 1 + 0,75 + 0,5 + 0,25 = 5, rifatto).
- **Effetto:** con l'innesto sono 7 giorni, non i 5 di `PIANO-v4.md` (tabella D4, passo 3) e di `CONFRONTO-D4.md` §4, che contano lo scambio "nella CL".
- **Correzione:** scrivere 5 + 2 = 7 e dirlo a Mirco come differenza di 2 giorni (0 €), oppure mostrare quali righe scendono a 3. Vale uguale per A, B e v4: la scelta D4 non cambia.

### B1. BASSO: dopo `fermo` una scrittura vecchia può vedersi ancora, e §7 dice che si dipende "per una cosa sola" (fiducia 7/10)
- §7 elenca fra le cose non note "quanto dopo `BRESP` una scrittura si vede". Se una riga della sessione vecchia arriva dopo l'azzeramento e la riga nuova, il CRC non torna mai. `tardi.py`: visibile 2.000 cicli dopo `BRESP`, riaccensione subito:
  "riletto per sempre"; con 1 ms di attesa: letto. Capita solo spegnendo in mezzo al traffico, ed è poco probabile; accende l'errore 6.
- **Correzione:** regola 7: "dopo che tutte sono ferme l'host aspetta 1 ms, poi azzera". In §7 aggiungere questa seconda cosa.

### B2. BASSO: l'ordine di riaccensione nel contratto si può leggere male in due punti (fiducia 8/10)
- Regola 7: "Accende una FPGA solo quando tutte sono spente e ferme". Alla lettera la seconda non si accende mai, perché la prima è accesa.
- Regola 8: "dopo, ogni core riceve il suo `rst`" non dice "prima di riaccendere". Se il modulo si riaccende prima, la consegna ha ancora crediti da ridare (`deve`, `fnx4_consegna.sv`) e li manda nella sessione nuova: a chi ha già avuto `rst` il conto
  a 3 bit va da 0 a 7 (`fnx4_passo.sv`, `vi_n`) e si ferma. È il caso MISURATO in `PROGETTO-runtime.md` §6: 27 su 30. `PROGETTO` §5 ha l'ordine giusto.
- **Correzione:** un elenco solo in §4: spegni tutte; aspetta `fermo` di tutte; `rst` di tutti i core (se non era vuoto); attesa e azzeramento; registri e sessione; accendi tutte; carica.

### B3. BASSO: registri ed errori, tre casi non scritti (fiducia 8/10)
- Errore 0, "registro scritto da acceso (ignorati)": alla lettera da acceso non si può né spegnere (registro 2) né pulire gli errori (registro 4). Scrivere: "tranne 2 e 4".
- Stato bit 2, "niente da mandare (... campanelli)": con la ripetizione c'è sempre un campanello da mandare. Scrivere: "quelli ripetuti non contano".
- Dopo l'errore 1 su una riga il messaggio è perso (spec: "will not be passed to the instance") e chi legge rilegge per sempre. Scrivere che cosa fa l'host dopo 1, 3, 4, 6: spegne e ricarica. Per l'errore 4 scrivere dove finisce lo scarto (fino al prossimo `tx_ultima`).

### B4. BASSO: "Dove girano" ha tutti i punti chiesti, ma due durate sono senza motivo e tre prove mancano (fiducia 8/10)
- Ci sono durata, divisione, guadagno con l'installazione, memoria, risultato uguale. "a caso" (5-10 min) e "durata, Yosys" (2-5) non dicono da dove viene il numero; `rx_pronto`, anello pieno e giro di `pos` non sono in tabella.
- I 5 minuti di installazione "MISURATO il 15/12" sono di questo contenitore (`STIMA-fasi-0-1.md`: 10:19-10:24), non di GitHub: scriverlo.
- **La scelta del contenitore è giusta.** Rifatto: guasti 2.528 / 167 × 70 = 17,7 min qui, 4,4 + 5 = 9,4 con 4 macchine. In più, un decimo dei casi del core v4 dura 235 s contro 475 di tutti: metà del tempo è compilazione, che su più macchine si rifà ogni volta.

## Le sezioni della skill
- **Scope:** circa 10 file, 3 moduli RTL (STIMATO). Accettato com'è; struttura tenuta (deciso da Claude, da rivedere). Si riusano controllo e memoria finta della 3a, schema di `prove4.py` e `guasti4.py`. Nessun circuito PCIM esiste già.
- **Architettura:** seconda forma guardata: un anello solo per lettore con più scrittori. Toglie i campanelli ma vuole un contatore comune che le FPGA non possono aggiornare senza gara. Resta la prima. Bandiera rossa: proprietà divisa del posto n (M1).
- **Qualità:** porte uguali a `fnx4_macchina.sv` r. 39-47; formati e somme di byte giusti (testata 64, campanello 8). Rilievi M4, B2, B3.
- **Prestazioni:** nessun rilievo. Rifatti: 0,4 % di banda (0,25 su 57,2 byte per ciclo), 1,33 su 50, 420 cicli, 1,22 contro 0,79 righe per ciclo, 384 posti liberi.
- **Prove:**
```
manda  ─ raffiche, 4 KB, crediti, anello pieno, AWADDR ........ [previsto]
       └ se stesso con il bit attivo .......................... [MANCA] M1
ricevi ─ fuori ordine, riletture, rx_pronto, pos, CRC ......... [previsto]
       └ risposta vecchia dopo una nuova sullo stesso posto ... [MANCA] M2
vita   ─ spegnere nel traffico, rst, sessione nuova ........... [previsto]
       ├ riga vecchia visibile dopo BRESP e fermo ............. [MANCA] B1
       └ host che riparte trovando i moduli accesi ............ [MANCA] M3
```
- **Guasti silenziosi:** M1 e M2 (nessun errore acceso, nessuna prova oggi). Con le due frasi e le due prove si chiudono.
- **Fuori ambito:** innesto, V = 2, lettura anticipata, clock sotto 250 MHz. **In parallelo:** no, un modulo solo. **TODO nuovi:** nessuno. **Decisioni aperte:** M4, i 2 giorni in più, da dire a Mirco.
- **Compiti:** T1 M1, T2 M2, T3 M3 (testo e una prova ciascuno, prima dell'RTL); T4 M4, B1-B4 (solo testo).

## Confermati, nessun rilievo
Niente blocco con anello da 512 e lotti da 255 (`campanelli.py`, 300 corse); un bit di generazione basta (400 corse, con la regola di M2); buffer da 512 sufficiente; 24 + 8 = 32 letture con `ARID` diversi; `AWADDR` del campanello come in `sde_wb.sv`;
regola di `rx_pronto` compatibile con ISA v4 §5.1; ordine per coppia più forte di quello chiesto; meno di 2 GB per processo prudente (0,41 GB per le prove del core v4).
