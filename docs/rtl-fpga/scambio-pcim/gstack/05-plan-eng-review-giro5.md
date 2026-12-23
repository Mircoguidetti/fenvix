# Giro 5: gstack `plan-eng-review` su `SCAMBIO.md` e `PROGETTO-scambio.md` (23/12/2026)

**Esito: PULITO. Critici 0 / alti 0 / medi 0 / bassi 2.**
Il primo basso del giro 4 è corretto. Il secondo (il caso diretto) è corretto a metà: manca quante righe nuove servono. L'altro basso è nuovo: il controllo CRC lascia una probabilità piccola che il contratto non dice.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** i due documenti (commit 0aa2107d) e le differenze dell'ultimo commit; i rapporti dei giri 1-4 (il 3 in parte); ISA v4 §5-6, §8, §9; `fnx4_macchina`, `_raccolta`, `_consegna`; `banco4.cpp` (porte e trasporto); `CL.md` §4-6; `runtime-host/DOPO-parte-v4.md`;
  `PIANO-v4.md` (righe sullo scambio); `fase3a/RISULTATI.md` (prime 110 righe) e `corsa-21-12.txt`; spec della shell r. 225-306 ed `AWS_Shell_ERRATA.md` (aws-fpga c067141).
- **Verificato eseguendo (`/tmp/rev-scambio-gs5`, niente cambiato nel repo):** `m.cpp` = il modello del revisore esterno del giro 4 (non mio) con in più **un host vero**: non ripete i campanelli, scrive in ordine, ogni tanto si ferma fino a 40.000 cicli;
  `pezzi.py` = testate viste a pezzi da 8 byte; `crc.py` = quanto spesso una riga vecchia passa il CRC; `posto.py` = quante righe servono al caso diretto; i conti di durate, giorni, banda, indirizzi.
- **NON verificato:** la shell vera; clock e area (Yosys non è installato qui); 8 FPGA insieme; la durata delle prove nuove; le macchine v4 vere non sono state rilanciate (fatto nel giro 4). Il modulo non c'è: si giudica il progetto.
- **Skill** (1.113.3.0, 25e7792): seguite tutte le sezioni di revisione. Saltati, come chiesto: script che scrivono fuori dal repo, telemetria, registri, Aside, Codex, secondo parere. "Righe di realtà" a mano. Decisioni: "deciso da Claude, da rivedere".

## I rilievi del giro 4
| Rilievo | Corretto? | Prova |
| --- | --- | --- |
| B1 azzeramento prima di avere la memoria | sì | regola 7, punti 3 e 4 separati; regola 8: "punti 1-3, poi chiede la memoria e fa i punti 4-6". I rimandi agli altri punti (regole 8 e 9, §7) sono ancora giusti. La prova con l'AFI ricaricata e il suo guasto c'è |
| B2 caso diretto per le risposte lontane | a metà | c'è, ma senza "sullo stesso posto": B1 qui sotto |

Le altre due frasi nuove (`coda` a fine messaggio; "fine del tratto chiesto") vanno d'accordo con il resto. Righe a pezzi: 61.440 testate con pezzi vecchi (zeri, giro prima, dati, soli crediti): **0 accettate** con un pezzo diverso.

## Rilievi

### B1. BASSO: il caso diretto delle "risposte lontane" non vede il suo guasto se le righe nuove sono poche (fiducia 9/10)
- **Testo:** `PROGETTO` §5: "un messaggio che fallisce, dietro una lettura da 2.000 cicli, righe nuove in 20 cicli, consegna fermata da `rx_pronto`". Il giro 4 chiedeva anche "sullo stesso posto": non è passato nel testo.
- **Prova (`posto.py`):** i posti del buffer si danno in fila, a giro su 512. Con il guasto, una riga nuova cade sul posto della lettura vecchia solo dopo quasi un giro intero: lettura vecchia da 64 righe **449 righe nuove**, da 20 righe 493, da 8 righe 505. Con 20 o 100 righe nuove: 0 posti coperti, il guasto non si vede.
- **Perché basso:** il guasto apposta che non viene trovato lo farebbe scoprire; costa un giro di prove.
- **Correzione:** aggiungere "almeno 512 righe da leggere dopo il fallimento, così una cade sul posto della risposta vecchia".

### B2. BASSO: "non ne dipende per i dati" vale a meno di 1 caso su 4,3 miliardi per ogni controllo fallito, e non è scritto (fiducia 8/10)
- **Testo:** §4 regola 3: "il risultato non dipende da un ordine fra scritture"; §7: "Il contratto non ne dipende per i dati". Le righe del lotto non hanno `pos`: se la testata è nuova e una riga è del giro prima, la ferma solo il CRC da 32 bit.
- **Prova (`crc.py`):** la mappa da una riga ai 32 bit ha rango 32, quindi una differenza a caso passa 1 volta su 2^32 (controllo tagliato a 12 bit, 1,5 milioni di righe: 365 passate, 366 attese). Rocket a 64 core, VCPL 5.135, un lotto per coppia: 2,7 milioni di lotti al secondo.
  Se **ogni** lotto fallisse una volta: un valore sbagliato in silenzio ogni 0,44 ore; se uno su 1.000, ogni 18 giorni. Se l'ordine c'è (è quello che ci si aspetta), mai.
- **Perché basso:** quante volte fallisce non lo sa nessuno finché non c'è la F2, e il contatore delle riletture c'è già. Chi scrive il codice non sbaglia niente.
- **Correzione:** una frase in §7: "resta 1 su 2^32 per ogni controllo fallito: l'host scrive le riletture (registro 22) accanto al risultato, e se sono tante lo segnala". Il formato non cambia.

## Le sezioni della skill
- **Scope:** circa 10 file, 3 moduli RTL (STIMATO). Accettato com'è, struttura tenuta. **Righe di realtà:** nessun lavoro uguale già fatto (`lab/rtl-fpga/scambio-pcim/` non esiste); decisione D4 rispettata; numeri rifatti; nessun comando nuovo; una sola consegna; nessuna richiesta lasciata fuori. `PIANO-v4.md` r. 472 dice ancora 5 giorni e non 7: già segnalato.
- **Architettura:** nessun rilievo. Con l'host che si ferma: 229 corse, 190.800 lotti, 3-9 partecipanti, anello da 512 e 1.024, spegnimenti in mezzo: **0 blocchi, 0 errori**. La porta di `DOPO-parte-v4.md` §1 (spedire, ricevere, crediti, azzerare tutto insieme) ci sta. Seconda forma e bandiere rosse: niente di nuovo dopo i giri 2-4.
- **Qualità:** 1 rilievo (B2). Regole 7-9, registri e §7 vanno d'accordo; registro più alto 102 su 128.
- **Prestazioni:** nessun rilievo. Rifatti: 8 righe 639-739 cicli, 20 righe 672-772; 1,33 byte per ciclo; 0,44 %; 1,22 contro 0,79 righe per ciclo; guasti 17,7 min; giorni 5,0 + 2.
- **Prove:** 1 rilievo (B1).
```
manda  ─ me stesso, raffiche, crediti, anello pieno, AWADDR ..... [previsto]
ricevi ─ fuori ordine, a pezzi, riletture, rx_pronto, pos, CRC .. [previsto]
       └ risposta vecchia sul posto di una riga nuova ........... [previsto, mancano le 512 righe] B1
vita   ─ spegnere nel traffico, SLVERR, host che cade, AFI ...... [previsto]
```
- **Guasti silenziosi:** solo B2, piccolo e con un contatore che lo mostra. **Fuori ambito:** innesto, V = 2, lettura anticipata. **Che cosa c'è già:** memoria finta della 3a, `prove4.py`, `guasti4.py`; `banco4.cpp` mescola già le righe di lotti diversi in arrivo (r. 314).
- **In parallelo:** no, un modulo solo. **TODO nuovi:** nessuno. **Decisioni aperte:** i 2 giorni in più in `PIANO-v4.md`. **Compiti:** T1 B1 (mezza frase), T2 B2 (una frase).
