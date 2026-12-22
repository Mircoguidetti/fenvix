# Revisione tecnica del progetto del core v4, giro 2 (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 4 BASSI, tutti con la prova. Nessuna correzione applicata.

Con V = 1 il disegno segue il contratto. I punti del giro 1 sono corretti. Restano una frase che, alla lettera, blocca i programmi
senza fermata (M1), e una prova che manca sui numeri scritti dall'host (M2).

- **Skill:** gstack 1.113.1.0, `plan-eng-review` 1.0.0, letta da `/home/claude/garrytan/gstack/plan-eng-review/`.
- **Oggetto:** `PROGETTO-core-v4.md` (md5 `63f2754c…`, uguale all'inizio e alla fine), repo a `5b909354`. "P r. N" è una riga del
  progetto, "ISA §N" il contratto.

## Cosa ha verificato / cosa NON ha verificato

- **Letti:** progetto, contratto v4 e v2, `modello_v4.py`, `fnx_core.sv`, `fnx_nodo.sv`, `fnx_macchina.sv`, `compila_v2.py`, i due
  rapporti del giro 1; in parte `genera_v4.py` e `prove_v4.py`.
- **Provato (MISURATO):** 60 programmi di `genera_v4` con V = 1, Rn = 256, L da 3 a 5 (46 con più FPGA) sul modello v4, cambiato in
  memoria nel punto in esame. Script in `/tmp/rev-eng3`, non nel repo.
- **Regge:**
  - scolo che prende solo lo stato e butta ingressi e fermate: 60 su 60 giusti, con 139 fermate prima di N e 301 lotti buttati;
  - "senza pause è il caso peggiore per le code": 3.000 casi a caso, una pausa non alza mai il picco. Il motivo: una pausa sposta
    in avanti il permesso di un passo al più quanto gli arrivi che lo seguono;
  - niente blocchi: agenda in ordine di ciclo, credito al primo `XSEND`, prenotazioni azzerate all'avvio, una coda per lotto. Con V = 1
    un lotto del Vcycle k serve ad altri solo dopo la fine di k, quando chi lo manda ha già emesso tutti i suoi `XSEND`
    (ragionamento, non prova; il credito al primo `XSEND` l'ha provato il giro 1);
  - ordine della consegna, pausa di max(1, hmax), periodi attaccati, parità della parola `primo`, lettura della cassetta allo stadio 1;
  - somme: 18 g e 10 g tornano.
- **NON verificato:** il codice in `lab/rtl-fpga/core-v4/` (non guardato, come chiesto), area, frequenza, giorni stimati, la conversione dei
  chip veri, la shell. Il banco C++ della fase 3 non l'ho letto riga per riga.

## Rilievi MEDI

### M1. Un programma senza fermata resta fermo alla fine del primo periodo, e nessuna prova lo vede
`[INFORMATIONAL] (9/10)` P r. 60: "Fine del periodo: serve la parola della fermata di j." Non c'è l'eccezione. Il contratto permette
programmi senza fermata: ISA §2.6 punto 3, "0 se il programma non ha la fermata"; `modello_v4.py`, `if self.fermata and ...`.

**Prova.** Agli stessi 60 programmi ho tolto il lotto di fermata e il suo `XSEND`. Regola del modello: 60 giusti. Regola di P r. 60: **60 bloccati**.

Le prove elencate non lo coprono: `genera_v4` mette sempre la fermata (programmi senza: 0 su 60) e l'elenco di P r. 116-119 non nomina
il caso. La conversione dei chip veri (P §4) parla solo di ingressi e uscite, quindi il primo chip vero ci cade dentro.

**Correzione.** "Se il programma ha la fermata, serve la parola di j; se no decide solo N". Più una prova diretta senza fermata.

### M2. Nessuna prova parte da un j o da un numero di corsa scritto dall'host
`[INFORMATIONAL] (9/10)` P r. 116-119 non lo elenca. ISA §5.1 vuole il confronto "per differenza, modulo 2^32 e 2^16"; ISA §6 fa scrivere
all'host j e il numero di corsa.

**Prova.** Tre errori messi nel modello:

| Errore | Partenza da 0 | Partenza scritta dall'host |
| --- | --- | --- |
| numero di corsa confrontato senza giro | 60 giusti: non si vede | corsa 65.533: **37 su 60 sbagliano** |
| numero del Vcycle confrontato senza giro | 60 giusti: non si vede | j = 2^32 − 5: **60 su 60** |
| parità del core che conta da sola e ignora il j scritto | 60 giusti: non si vede | j = 7: **60 su 60** |

Il modello giusto passa 60 su 60 in tutte le partenze. Il primo caso arriva presto: con corse da un Vcycle bastano 65.536 corse.

**Correzione.** Nel banco, una parte dei programmi parte con j e numero di corsa scritti dalla porta dell'host: j dispari, vicino a 2^32,
corsa vicina a 65.535 (`prove_v4.py` lo fa già). Più i tre guasti qui sopra.

## Rilievi BASSI

- **B1. Nel primo periodo di una corsa lo stato non si aspetta: manca nel progetto.** `(9/10)` P r. 54-56 dice solo che ci si ferma a una voce
  non soddisfatta. ISA §5.2: "Nel primo periodo di una corsa lo stato è già nella cassetta: si aspettano solo gli ingressi". **Prova:**
  senza l'eccezione, 45 programmi su 45 con lotti di stato si bloccano. È BASSO perché il primo programma con più FPGA lo mostra.
- **B2. Il controllo "non ci devono essere pause" dà falsi allarmi.** `(9/10)` P r. 110-112 conta scambio e trasporto, ma non i DP cicli:
  il passo decide DP cicli prima dell'emissione. **Prova:** scambio lungo giusto X, Q largo, ingressi fermi, corse da 10.

  | DP | Programmi con pause | Pause |
  | --- | --- | --- |
  | 0 | 0 su 60 | 0 |
  | 1 | 7 su 60 | 33 |
  | 3 | 9 su 60 | 76 |

  Correzione: la condizione è scambio + trasporto + DP + attesa del lettore dell'agenda ≤ X. Lo stesso conto va dato al compilatore per X.
- **B3. "Con qualunque DP" (P r. 52-53) non ha una prova.** `(8/10)` L'ultimo `XRCV` sta a VCPL − L e legge la cassetta al ciclo VCPL − L + 1 + DP
  del passo; senza lo spostamento, la copia si può riscrivere dal ciclo VCPL. **Conto:** l'errore si vede solo se DP ≥ L − 1. Con L 14 e DP 3
  la lettura è a VCPL − 10: tutto verde anche con lo spostamento tolto. Correzione: fra le prove, L 3 con DP almeno 3, e il guasto
  "apertura senza spostamento".
- **B4. Il conto delle code va fatto su molti periodi.** `(8/10)` P r. 100 rifiuta le "code che traboccano" ma non dice su quanti periodi. **Prova:**
  1 core, VCPL 1.000, 150 `XSEND`, ognuno in 7 lotti di stato (F = 8), Q 4: 1.050 passi per periodo. Picco 129 nel primo periodo, 158 dopo
  5, **551 dopo 60**, oltre i 512 posti. Un conto su un periodo accetta un programma che poi si ferma con l'errore di coda piena. Con 140
  `XSEND` (980 passi) il picco resta 121. Correzione: contare fino a regime, o rifiutare se i passi superano VCPL.

## Punti del giro 1

| Punto | Stato |
| --- | --- |
| Scolo che aspetta la consegna; ordine dei controlli; code e pause; credito alla fermata | corretti (P r. 57-64, §2.3, §2.4) |
| Generatore denso e stima; Q controllato nel banco; Rn e L rifiutati; casella in più lotti | corretti (P §2.3, §2.7, §3, §6) |
| Margine di DP; parità della parola `primo` | corretti nel testo; la prova di DP manca (B3) |
| Definizione dello scambio per "niente pause" | corretta a metà (B2) |

## Le sezioni della skill

**Portata:** accettata com'è (più di 8 file). *Deciso da Claude, da rivedere:* si tiene la divisione in core, passo, raccolta e consegna.
Altra forma considerata: un modulo unico per i lotti (raccolta, consegna, crediti). Nasconde di più, ma i due versi si provano peggio da soli.
**Architettura:** M1, B1. **Qualità:** B4. **Prove:** M2, B2, B3. **Prestazioni:** nessun rilievo provato.
**Ricerca sul web:** non fatta; il disegno segue un contratto e un core già nel repo. **TODOS.md:** non esiste.

```
host ─► arrivo (Q posti) ─► consegna ─► cassetta ─XRCV─► core ─XSEND─► coda ─► raccolta ─► uscita
  │ j, corsa (M2)               ▲ B3                       ▲ avanza      ▲ B4                 │
  └──────────► passo: agenda (B1), fermata (M1), DP (B2, B3), credito, scolo ◄── crediti ◄────┘
```

| Percorso | Prova nel progetto | Manca |
| --- | --- | --- |
| Core: istruzioni, zone doppie, pausa | confronto a ogni ciclo vero | parità dopo un j scritto (M2) |
| Passo: scadenze, fermata, scolo | a caso e dirette | senza fermata (M1), DP grande con L piccolo (B3) |
| Numeri dei lotti | lotti vecchi e nuovi | giro a 2^16 e 2^32 (M2) |
| Raccolta e code | lotti parola per parola, errore di coda | conto a regime (B4) |
| Consegna e crediti | consegna a metà, Q = 1, conto di Q | — |

**Guasti silenziosi senza prova né errore:** 0. M1 è un blocco, che si vede; in M2 il codice non è scritto male, manca la prova.
**Esiste già:** banco N4, nodo, ALU, modello Python: riuso giusto. **Fuori portata:** V = 2, compilatore v4, DMA, sintesi, runtime (P §5).
**In parallelo:** caricatore e modello C++ insieme al core; passo, raccolta e consegna dopo il caricatore; prove alla fine.

**Righe di realtà:**
- REALITY: premise-table pass premesse sul codice citate sopra controllate, unverified=0 docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:24
- REALITY: already-done pass nessun core v4 nei commit locali (senza `git fetch`); quello in scrittura non l'ho guardato docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:3
- REALITY: surface-check pass nessun comando nuovo; i file citati della fase 3 e della v4 esistono docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:19
- REALITY: binding-decisions pass si comincia da V = 1, come consiglia il contratto docs/rtl-fpga/isa-v4/ISA-v4.md:429
- REALITY: numbers pass somme rifatte (18 e 10); giorni non verificati docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:158
- REALITY: deferred-asks pass nessuna richiesta collegata docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:140
- REALITY: pr-count pass nessuna pull request prevista docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:1

## Lavori da fare (decisi da Claude, da rivedere)

- [ ] **T1 (P2)** Passo: regola senza fermata e primo periodo, più la prova diretta senza fermata (M1, B1)
- [ ] **T2 (P2)** Banco: partenze con j e corsa scritti dall'host, più i tre guasti (M2)
- [ ] **T3 (P2)** Condizione "niente pause" con DP e agenda; prova con L 3 e DP almeno 3 (B2, B3)
- [ ] **T4 (P2)** Caricatore: conto delle code a regime (B4)

Non salvati, perché il mandato vieta di scrivere altri file: registro delle revisioni di gstack, piano di prova e lista dei lavori in JSON.
Per lo stesso motivo non ho lanciato gli script di avvio e di chiusura della skill.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | non lanciato | Independent 2nd opinion | 0 | unavailable | Codex non installato; il mandato vieta altri agenti |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 | ISSUES OPEN (not persisted) | 6 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** nessuna in questa skill. Il revisore esterno di questo giro resta da fare a chi ha lanciato la revisione.
- **VERDICT:** PULITO per la regola del progetto (0 critici, 0 alti). Restano 2 medi e 4 bassi da correggere o motivare.

NO UNRESOLVED DECISIONS
