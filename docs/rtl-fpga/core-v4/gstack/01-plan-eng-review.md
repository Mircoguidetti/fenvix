# Revisione tecnica del progetto del core v4, giro 1 (22/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 5 MEDI, 4 BASSI, tutti con la prova. Nessuna correzione applicata.

L'impianto regge: con V = 1 segue il contratto e, con L = 14, i tempi della cassetta tornano. Manca una riga allo scolo (A1), che oggi
può dare un valore sbagliato in silenzio. Due frasi, prese alla lettera, bloccano la macchina (M1, M2). Le prove vanno completate (M4, M5).

- **Skill:** gstack 1.113.1.0, `plan-eng-review` 1.0.0, letta da `/home/claude/garrytan/gstack/plan-eng-review/`.
- **Oggetto:** `PROGETTO-core-v4.md` (md5 `8c364389…`), repo a `5b909354`. Sotto, "P r. N" è una riga del progetto, "ISA §N" il contratto.

## Cosa ha verificato / cosa NON ha verificato

- **Letti:** progetto, contratto v4, `modello_v4.py`, `fnx_core.sv`, `fnx_nodo.sv`, `fnx_macchina.sv`, `compila_v2.py`; in parte
  `genera_v4.py`, `prove_v4.py`, `genera.py`, `test_caso.py`, `modello_rif.py` e il contratto v2.
- **Provato (MISURATO):** sei programmi piccoli sul modello v4 modificato in memoria. Stanno in `/tmp/rev-core4`, non nel repo.
- **Regge:**
  - credito preso al primo `XSEND`: non è mai più permissivo del contratto; con la presa giusta (M2) 120 programmi su 120 finiscono;
  - scolo che butta ingressi e fermate: permesso, perché l'avvio li aspetta di nuovo (ISA §2.6);
  - pausa di max(1, hmax), periodi attaccati, una parola per core per passo, ordine dei lotti con una coda per lotto;
  - somme dei giorni: 10, 15,5 e 13 tornano. Conto delle BRAM: 4 contro 0,5 + 0,5, cioè 3 in meno.
- **NON verificato:** l'RTL v4 (non esiste ancora), area e frequenza, i giorni stimati, la shell. Il banco C++ e i test della fase 3 non li ho
  letti riga per riga né rifatti.

## Rilievo ALTO

### A1. Lo scolo non aspetta una consegna a metà: un ingresso vecchio copre quelli scritti dall'host
`[CRITICAL per la skill] (9/10)` P r. 57: "Scolo: si aspettano la pipeline, la rete, la raccolta e i lotti di stato dell'ultimo Vcycle. Poi la
FPGA è ferma." Manca il lotto di **ingresso** che la consegna sta già scrivendo. La regola "FPGA ferma → si butta" (P r. 70) vale quando si
sceglie un lotto, non a metà. ISA §5.2: a FPGA ferma "nella cassetta non entra **nessun** lotto".

**Controesempio.** 1 FPGA, 1 core, L 14, VCPL 300, Q 1, un lotto di ingresso da 201 parole per quel core (201 passi). Corsa a flusso, la
fermata scatta al Vcycle 3. Poi l'host scrive gli ingressi fermi (0x5555) e fa una corsa da 3.

| | Ferma con la consegna a metà | Uscite sbagliate |
| --- | --- | --- |
| scolo come nel progetto | 3 corse su 40 | **3 su 40** |
| scolo che aspetta anche la consegna | 0 su 40 | 0 su 40 |

Esempio (seme 6): a FPGA ferma mancano 109 parole; l'uscita del Vcycle 6 vale 0x1004, il dato della corsa vecchia, invece di 0x5555.
Nessun errore si accende.

**Correzione.** In P r. 57 aggiungere: "e che la consegna non stia scrivendo niente". Prova diretta: lotto lungo che arriva a fine periodo,
fermata, ingressi fermi scritti subito.

## Rilievi MEDI

### M1. FPGA ferma e lotto della corsa nuova: due regole opposte, e la prima blocca
`(9/10)` P r. 70: "corsa vecchia o FPGA ferma → si butta; corsa nuova o copia ancora in uso → aspetta". Un lotto della corsa nuova che
arriva a una FPGA non ancora partita rientra in tutte e due. ISA §5.2 dice che **aspetta**.
**Prova.** Nel modello, con le regole nell'ordine scritto: su 120 programmi con V = 1, 59 si bloccano, 15 danno un altro errore, 46 passano.
Con l'ordine del contratto: 120 su 120.
**Correzione.** "corsa nuova → aspetta; poi corsa vecchia o FPGA ferma → si butta; poi copia in uso → aspetta".

### M2. Il lettore dell'agenda va avanti: se prende lì il credito, alla fermata lo perde
`(8/10)` P r. 51-53: la voce di inizio lotto "serve un credito" e il lettore la scorre "in anticipo ... al più un periodo avanti". P r. 139 dice
"preso al primo `XSEND`". Non è scritto se il credito si prende quando si legge la voce o quando la FPGA arriva a quel ciclo. Lo scolo
non parla di crediti da ridare.
**Prova.** Preso alla lettura e non ridato alla fermata: 101 programmi su 120 si bloccano in una corsa dopo. Ridato: 0 su 120.
**Correzione.** Scegliere e scrivere: si prende alla lettura, e alla fine della corsa si ridanno quelli dei Vcycle ≥ j. L'altra strada (prenderlo
al ciclo del primo `XSEND`) deve prenderne più di uno insieme: i lotti della fermata sono F + 1 e nascono dallo stesso `XSEND` (ISA §5.1).

### M3. Il caso peggiore delle code non è "senza pause"
`(8/10)` P r. 64-65: il riempimento "nel caso peggiore, senza pause, lo calcola il caricatore". In pausa il ciclo logico è fermo, quindi i
passi della raccolta non scattano (P r. 61-62), ma gli `XSEND` già partiti arrivano lo stesso.
**Prova.** 2 core, L 14, 1.000 `XSEND` ciascuno, il secondo parte 505 cicli dopo, ogni passo prende una parola da tutti e due:

| Ritardo del secondo core | Picco senza pause | Picco con una pausa | XF = 512 |
| --- | --- | --- | --- |
| 490 | 491 | 503 | va bene |
| 505 | 506 (accettato) | **518** | trabocca |
| 510 | 511 (accettato) | **523** | trabocca |

È MEDIO perché serve un programma con il picco a ridosso di 512: la finestra è di pochi posti.
**Correzione.** Rifiutare se picco senza pause + (L − 1) > XF, e accendere un errore se una coda trabocca.

### M4. I programmi densi della fase 3 non si possono convertire "con le stesse istruzioni"
`(9/10)` P r. 24 e 95. Ogni programma deve passare dal modello Python (P r. 22 e 88), e quello li rifiuta.
**Prova.** 30 programmi di `genera.py` (L 6, 8, 14, dieci macchine diverse): **0 puliti**.
- 30 su 30 scrivono più volte nello stesso Vcycle un registro letto prima di essere scritto. ISA §2.4: lo stato si scrive "una volta sola".
- 30 su 30 ricevono valori dall'host in registri ≥ 1.792, dove `XRCV` non può scrivere.
- 24 su 30 fanno una `LLD` dopo una `LST` della stessa parola nello stesso Vcycle, vietato da ISA §2.4.

Dodici, convertiti dichiarando come stato quei registri, dati a `modello_v4.py`: 12 rifiutati.

Senza i densi resta `genera_v4`, che da solo non basta: L da 1 a 5 (il core di partenza vuole L ≥ 3), al più 3 × 2 core, W 64, Cp 64. I campi
larghi, i 64 core e i programmi lunghi non li prova nessuno.
**Correzione.** Un generatore denso che nasce con le regole v4 (si riusa la struttura di `genera.py`), con le sue soglie di copertura; aggiungerlo
alla stima, oggi non c'è. `genera_v4` va chiamato con L 6, 8 e 14.

### M5. Il banco non controlla che i lotti in viaggio siano al più Q
`(9/10)` P r. 90-94 elenca i confronti: scritture, lotti parola per parola, stato, j, errori, pause. Il limite Q (ISA §5.4) non c'è.
**Prova.** Nel modello ho tolto il credito ai lotti verso l'host e il controllo di Q: **150 programmi su 150 passano** tutti gli altri confronti,
ma 16 mandano più di Q lotti (56 volte). Verso un host vero vuol dire scrivere sopra un posto ancora occupato.
**Correzione.** Il banco conta, per ogni lotto e anche verso l'host, le copie partite meno i crediti tornati: mai più di Q. Più il guasto "credito
ignorato verso l'host".

## Rilievi BASSI

- **B1. Manca il limite di DP.** P r. 49-50: "tutto quello che segue è spostato di DP cicli". La consegna però guarda il j del passo, che è avanti di
  DP. Se il periodo k comincia nel passo al ciclo c, l'ultimo `XRCV` del periodo prima (t ≤ VCPL − L) legge la cassetta alla fine di
  c − L + DP + 1, e un lotto di stato già in attesa può scrivere la stessa copia dalla fine di c. Con L 14 e DP ≤ 13 va bene. Con L 3 e DP 4 legge a
  c + 2: valore nuovo al posto del vecchio. Scrivere **DP ≤ L − 1** e farlo controllare al caricatore, oppure dare alla consegna il j ritardato.
- **B2. La prima parola del periodo prende il j sbagliato.** P r. 35-36: entra in testa all'ultimo ciclo del periodo prima. P r. 41: lì fa XOR "con
  j mod 2", che è ancora il j vecchio. ISA §2.3 vuole quello dell'emissione. Scrivere "j del periodo che comincia". Una prova lo vede subito.
- **B3. Una casella in più lotti.** ISA §5.1: "la fermata ci sta sempre", in F + 1 lotti. P r. 60-62 non dice come una parola tolta dalla coda va in
  F + 1 righe. Dire che si rilegge e si toglie all'ultimo passo, e contarlo nel riempimento.
- **B4. "Scambio più corto di X" (P r. 94) non è definito.** Un lotto da 32 parole per un core solo costa 32 passi di consegna: se il trasporto
  dura X − 1, la FPGA va in pausa lo stesso e la prova fallisce senza un errore vero. Dire che in X stanno raccolta, trasporto, consegna e
  lettura dell'agenda.

## Le sezioni della skill

**Portata.** Accettata com'è (8 o più file: la skill chiede di confermare la struttura). *Deciso da Claude, da rivedere:* si tiene la divisione in core,
passo, raccolta e consegna. L'alternativa, un modulo solo per passo, raccolta e consegna, nasconde meno e si prova peggio.

**Architettura:** A1, M1, M2, B1, B2, B3. **Qualità:** M3. **Prove:** M4, M5, B4. **Prestazioni:** nessun rilievo provato.

```
host ─► arrivo (Q posti) ─► consegna ─► cassetta ─XRCV─► core ─XSEND─► coda ─► raccolta ─► uscita
              ▲ M1             ▲ A1, B1        ▲ B2            M3 ▲        ▲ B3        │
              └──────── credito (M2, M5) ◄── passo: agenda, pausa, fermata, scolo ─────┘
```

| Percorso | Prova nel progetto | Manca |
| --- | --- | --- |
| Core: istruzioni, zone doppie, pausa | confronto a ogni ciclo vero | programmi densi v4 (M4) |
| Passo: scadenza, fermata, scolo | dirette, a caso | consegna a metà (A1) |
| Credito | Q = 1 | conto di Q, fermate con crediti già presi (M2, M5) |
| Raccolta | lotti parola per parola | picco della coda con le pause (M3) |
| Consegna | lotti vecchi e nuovi, FPGA ferma | lotto nuovo a FPGA non partita, da scrivere per nome (M1) |
| Porta dell'host | sì | — |

**Guasto silenzioso senza prova né errore:** 1, A1.

**Esiste già:** banco N4, nodo, ALU, modello Python: riuso giusto. **Fuori portata:** V = 2, compilatore v4, DMA, sintesi, runtime (P §5): va bene.
**In parallelo:** caricatore e modello C++ insieme al core; passo, raccolta e consegna dopo il caricatore; prove alla fine.

**Righe di realtà:**
- REALITY: premise-table finding i densi non sono convertibili; unverified=0 fra le premesse sul codice citate sopra docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:24
- REALITY: already-done pass nessun core v4 nel repo locale (non ho fatto `git fetch`) commit 5b909354
- REALITY: surface-check pass i file citati esistono docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:19-25
- REALITY: binding-decisions pass si comincia da V = 1, come consiglia il contratto docs/rtl-fpga/isa-v4/ISA-v4.md:429
- REALITY: numbers pass somme e BRAM rifatte; giorni non verificati docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:113
- REALITY: deferred-asks pass nessuna richiesta collegata docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:117
- REALITY: pr-count pass nessuna pull request prevista docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:1

## Lavori da fare (decisi da Claude, da rivedere)

- [ ] **T1 (P1)** Scolo: aspettare la consegna, più la prova diretta (A1)
- [ ] **T2 (P1)** Regole della consegna in ordine; momento e resa del credito (M1, M2)
- [ ] **T3 (P1)** Generatore denso v4 con copertura, e stima aggiornata (M4)
- [ ] **T4 (P2)** Margine L − 1 ed errore di coda piena (M3); conto di Q nel banco e il suo guasto (M5)
- [ ] **T5 (P2)** Le quattro frasi dei BASSI (B1-B4)

Non salvati, perché il mandato vieta di scrivere altri file: registro delle revisioni di gstack, piano di prova e lista dei lavori in JSON.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | non lanciato | Independent 2nd opinion | 0 | unavailable | Codex non installato; il mandato vieta altri agenti |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN (not persisted) | 10 issues, 1 critical gap |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** nessuna in questa skill. Il revisore esterno resta da fare a chi ha lanciato la revisione.
- **VERDICT:** NON PULITO, eng review required dopo la correzione di A1.

NO UNRESOLVED DECISIONS
