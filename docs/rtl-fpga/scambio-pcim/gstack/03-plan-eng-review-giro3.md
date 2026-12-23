# Giro 3: gstack `plan-eng-review` su `SCAMBIO.md` e `PROGETTO-scambio.md` (23/12/2026)

**Esito: PULITO. Critici 0 / alti 0 / medi 1 / bassi 4.**
Gli otto rilievi del giro 2 sono corretti. Le correzioni hanno lasciato un buco solo che costa: il programma host che riparte dopo una caduta non sa se deve dare `rst` ai core, e se non lo dà il core usa un ingresso vecchio in silenzio.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** i due documenti (commit b487dd63), le differenze dal giro 1, il rapporto del giro 2; ISA v4 §5 e §6; `fnx4_consegna`, `_raccolta`, `_passo`, `_macchina` (porte e registri); `PIANO-v4.md` (§1-3 e tabella D4); spec della shell r. 225-306
  ed `AWS_Shell_ERRATA.md` (aws-fpga c0671419); `fase3a/RISULTATI.md` e `corsa-21-12.txt` (righe usate dai documenti).
- **Verificato eseguendo (`/tmp/rev-scambio-gs3`):** `cons/` = `fnx4_consegna.sv` vero in Verilator 5.054, host che cade e riparte; `ricevi3.py`, `r5.py` = il modello del ricevitore del giro 2 con buffer da 512 e ritardi 20-2.000;
  il modello C++ del revisore del giro 2 (non mio) con altri parametri: 60 corse su 60 buone; i conti di durata, giorni e latenza.
- **NON verificato:** la shell vera; clock e area; 8 FPGA insieme; la durata delle prove nuove. Il modulo non c'è: si giudica il progetto. Che cosa fa Linux con le pagine se la macchina si riavvia: non provato.
- **Skill** (1.113.3.0, 25e7792): seguite tutte le sezioni di revisione. Saltati, come chiesto: script che scrivono fuori dal repo, telemetria, registri, Aside, Codex, secondo parere. Decisioni: "deciso da Claude, da rivedere".

## I rilievi del giro 2
| Rilievo | Corretto? | Dove |
| --- | --- | --- |
| M1 me stesso | sì | `SCAMBIO.md` §4 regola 6, §3 (8 partecipanti, 8 × 512 = 4.096); prova "me stesso" |
| M2 posto liberato presto | sì | `PROGETTO` §2. Rifatto con buffer da 512: 0 righe sbagliate su 520 corse con la regola. La prova che lo guarda va precisata: B1 |
| M3 host che finisce | sì, per la memoria | regola 8, `PROGETTO` §7, prova "host che riparte". Resta il caso dei core: M1 qui sotto |
| M4 giorni | sì | 5 + 2 = 7. Somma rifatta: 5,0. `PIANO-v4.md` r. 472 e `CONFRONTO-D4.md` r. 88 dicono ancora 5: da dire a Mirco |
| B1 scritture dopo `fermo` | sì | regola 7.3 e §7. La stessa attesa manca nella regola 8: B2 |
| B2 ordine di accensione | sì | regola 7: elenco unico, `rst` prima di riaccendere |
| B3 registri ed errori | sì | §5 registri 3 e 4, regola 9. Manca quando si spengono gli errori: B3 |
| B4 durate | sì, ma il conto nuovo non torna | B4 |

## Rilievi

### M1. MEDIO: il programma host che riparte non può sapere se il trasporto era vuoto, e il contratto non dice di dare `rst` lo stesso (fiducia 8/10)
- **Testo:** regola 8: "Un programma host, appena parte, fa il punto 1 della regola 7". Regola 7.2: "Se il trasporto non era vuoto ... `rst` a tutti i core". ISA v4 §5.6: "Il conto lo legge in ogni FPGA".
  Ma le FPGA contano solo le **loro** partenze (`viaggio`, `fnx4_passo.sv`). Gli ingressi mandati dall'host li contava il programma caduto: quello nuovo legge tutti zeri e conclude "vuoto".
- **Prova (`cons/`, consegna vera, un caso):** l'host vecchio manda l'ingresso della corsa 1, k = 0, valore `aaaa`, a FPGA ferma (è permesso: "aspetta che la FPGA parta"), poi cade. Il programma nuovo ricarica senza `rst` e avvia la corsa 1 (il numero riparte da 0).
  Uscita: "dopo l'avvio della corsa 1, PRIMA di ogni ingresso nuovo: scritture 1, primo valore aaaa"; poi l'ingresso vero `bbbb` arriva ma non entra mai (chi legge guarda l'altra copia) e tornano 2 crediti per 1 lotto mandato. `e_arrivo` resta spento: **nessun errore acceso.** Con `rst`: entra `bbbb`, 1 credito.
- **Perché:** il caricamento rimette a zero i puntatori delle copie (`da_we`) ma non il conto `quanti`, che si azzera solo con `rst`.
- **Correzione:** regola 8: "un programma appena partito fa **tutta** la regola 7, con `rst` e caricamento **sempre**: quello che aveva mandato il programma di prima non lo sa nessuno. La sessione nuova è quella letta nel registro 6 più 1".
  Prova "host che riparte": cadere con un ingresso già consegnato e non ancora aperto; la corsa dopo deve dare i valori giusti.

### B1. BASSO: la prova "risposte lontane", con i ritardi scritti, può non vedere il suo guasto (fiducia 7/10)
- **Testo:** `PROGETTO` §5: "ritardi di lettura fra 20 e 2.000 cicli ... con un guasto apposta che toglie l'attesa".
- **Prova:** buffer da 512, letture 20-2.000, righe che si vedono con 50-300 cicli di ritardo: con il guasto **0 corse sbagliate su 120**. Le letture lunghe trovano le righe già arrivate, quindi si rilegge poco. Con righe in ritardo fino a 3.000 cicli:
  lotti fino a 20 righe 15 sbagliate su 100 (una riga su 8 in ritardo) e 5 su 100 (una su 100); lotti fino a 255 righe 0 su 200.
- Costa poco: la regola dei guasti ("almeno una prova se ne accorge") lo farebbe scoprire. **Correzione:** aggiungere "righe in ritardo fino a 3.000 cicli, lotti da 1-20 righe, almeno 100 corse", o un caso diretto.

### B2. BASSO: la memoria si libera "dopo `fermo`", ma una scrittura può vedersi fino a 1 ms dopo (fiducia 7/10)
- Regola 8: "L'host la libera solo dopo `fermo` di tutte". Regola 7.3: "Aspettare 1 ms (una scrittura potrebbe vedersi dopo `BRESP`)". §7 dice che quell'ipotesi "conta solo per riaccendere": conta anche qui.
- **Correzione:** regola 8: "dopo `fermo` di tutte e 1 ms". Nella prova dello spegnimento, scritture che si vedono dopo `BRESP`.

### B3. BASSO: non è scritto quando si spengono i bit di errore (fiducia 7/10)
- I contatori sono "dall'accensione"; per il registro 4 c'è solo "i bit scritti a 1 si spengono", e la regola 7 non lo nomina. Un host che dopo un errore segue la regola 9 alla lettera riaccende con il bit ancora a 1 e ricomincia da capo.
- **Correzione:** regola 7, punto 4: "leggere e spegnere gli errori (registro 4), poi scrivere i registri e la sessione".

### B4. BASSO: il motivo della durata delle prove a caso non dà 5-10 minuti (fiducia 9/10)
- "circa 1.000 corse da 50.000 cicli ... a 0,1-0,2 M cicli/s per processo, più 1-2 min di compilazione": 50 M cicli / 4 processi / 0,1-0,2 M = 63-125 s, più 1-2 min = **2-4 min**. La scelta del contenitore resta giusta, anzi di più.
- **Correzione:** scrivere 2-4 min, o dire che cosa manca nel conto (per esempio più compilazioni: "giro di `pos`" usa un parametro diverso).

## Le sezioni della skill
- **Scope:** circa 10 file, 3 moduli RTL (STIMATO). Accettato com'è, struttura tenuta. Le correzioni non aggiungono pezzi. **Righe di realtà** fatte a mano: nessun lavoro uguale già nel repo; decisione D4 rispettata; comandi: nessuno nuovo; una sola consegna.
- **Architettura:** 1 rilievo (M1). Seconda forma (un anello unico per lettore) già guardata nel giro 2: resta questa. Bandiera rossa: conto dei lotti diviso fra host e FPGA, che non sopravvive all'host.
- **Qualità:** 2 rilievi (B2, B3). Registri, indirizzi (il più alto è 32 + 64 + 6 = 102, sta in 7 bit), errori e regole 6-9 vanno d'accordo fra loro.
- **Prestazioni:** nessun rilievo. Rifatti: 8 righe 639-739 cicli, 20 righe 674-774 (il testo dice 670-770), 4 × 64 / 0,609 = 420.
- **Prove:**
```
manda  ─ me stesso, raffiche, crediti, anello pieno ........... [previsto]
ricevi ─ fuori ordine, riletture, rx_pronto, pos, CRC ......... [previsto]
       └ risposta vecchia dopo una nuova ...................... [previsto, ritardi da precisare] B1
vita   ─ spegnere nel traffico, SLVERR, moduli già accesi ..... [previsto]
       ├ host che riparte con un ingresso in attesa ........... [MANCA] M1
       └ scrittura visibile dopo fermo ........................ [MANCA] B2
```
- **Guasti silenziosi:** M1 (nessun errore acceso, nessuna prova oggi). **Fuori ambito:** innesto, V = 2, lettura anticipata. **Che cosa c'è già:** controllo e memoria finta della 3a, schema di `prove4.py` e `guasti4.py`. **In parallelo:** no. **TODO nuovi:** nessuno.
- **Decisioni aperte:** dire a Mirco i 2 giorni in più e aggiornare `PIANO-v4.md`.
- **Compiti:** T1 M1 (testo e una prova, prima di `fnxs_host.h`); T2 B1-B2 (testo delle prove e regola 8); T3 B3-B4 (solo testo).
