# Revisione tecnica del progetto del core v4, giro 4 (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 4 BASSI, tutti con la prova. Nessuna correzione applicata.

Le correzioni del giro 3 sono giuste nella sostanza e non hanno rotto niente. Una è incompleta (B1), una frase nuova è troppo ottimista
(B2), e alcune frasi non dicono quello che fa il codice (B3, B4).

- **Skill:** gstack 1.113.1.0, `plan-eng-review` 1.0.0, letta da `/home/claude/garrytan/gstack/plan-eng-review/`.
- **Oggetto:** `PROGETTO-core-v4.md` (md5 `21c8826b…`, uguale all'inizio e alla fine), repo a `8efcf69f`. "P r. N" è una riga del progetto.

## Cosa ha verificato / cosa NON ha verificato

- **Letti:** progetto, correzioni dal commit `69f88714`, contratto v4 quasi tutto, rapporti 05 e 06, tutto l'RTL tranne `fnx4_alu.sv`, `carica4.py`,
  `rtl4.py`, `chip4.py`, `guasti4.py`, `prove4.py`; in parte `banco4.cpp` e `denso4.py`. Il codice serve a vedere se le frasi sono vere: non
  è una revisione del codice.
- **Provato (MISURATO), script in `/tmp/rev-eng-g4/`, non nel repo:** sul core RTL già costruito, copiato, senza compilare: 60 programmi
  caricati con le misure sbagliate (B1); 18 casi di scadenze vicine all'avvio, per 1 e 10 Vcycle (B2).
- **Conti rifatti:** memorie (88, 200 in meno, 61 in più, 14 contro 56), X, giorni (18 e 10): tornano. Soglie di DP (B4): contate a mano
  sui registri dell'RTL.
- **NON verificato:**
  - "provato con il guasto" (P r. 132): in `risultati/` non c'è ancora l'uscita dei guasti, e rifarli vuole compilazioni. Il conto a mano dà la
    stessa soglia;
  - area, frequenza, giorni stimati, shell; le corse dei chip veri (ho letto solo la conversione); i numeri 166-588, 547 e 336, presi da `05`;
  - rapporti 01-04: visti solo attraverso la tabella del progetto e il rapporto 05.

## Correzioni del giro 3

| Correzione | Esito |
| --- | --- |
| Numero di corsa e avvio nella stessa scrittura (P r. 93) | giusta: `5'd1, 5'd9: corsa <= h_wd` e `avvio` è la scrittura 1. "Lo faceva già" è vero: era così anche in `69f88714` |
| X = trasporto + scambio + DP + agenda (P r. 147) | giusta: 890 + 166 = 1.056 e 1.878 + 588 = 2.466, più DP e agenda |
| Conto intero delle memorie (P r. 46-49) | giusto |
| Limiti delle righe (P r. 107), L, NX, NY uguali e W non più grande (P r. 108) | giusti, uguali a `carica4.py` |
| Registro delle misure (P r. 95, 109) | c'è e funziona per L, NX, NY, W, Cp; **mancano le altre misure (B1)** |
| Pause solo nel primo periodo (P r. 124) | giusto "solo nel primo"; **non è "una" (B2)** |
| Prova con DP = 12 e L = 3 (P r. 132) | la configurazione è giusta e può vedere il guasto; due soglie diverse nel testo (B4) |
| Conversione dei chip veri (P r. 137) | giusta, uguale a `chip4.py` |

## Rilievi BASSI

### B1. Il registro delle misure non dice tutte le misure: un core costruito diverso passa il controllo e dà valori sbagliati
`[INFORMATIONAL] (10/10)` P r. 95: "Un registro di sola lettura dice le misure del core costruito: chi carica lo confronta con il programma".
P r. 107 rifiuta anche "numero di lotti o lunghezza delle tabelle oltre quelli **costruiti**". Il registro (`fnx4_macchina.sv`, posto 18) ha solo
L, NX, NY, W e CP. Mancano CN, XF, NLOT, NAG, NRAC, NCON, NRIGHE e quali core hanno la memoria (`MEM_MASK`).

**Prova** (`t1b.py`): 60 programmi densi, toro 2 × 3, L = 7, core costruito con CN = 2, tabelle fatte per CN = 8. `controlla_misure` accetta
**60 su 60**. In **18** il core scrive valori diversi dal modello, e in quel momento il registro degli errori vale **0**. Con le tabelle giuste
(CN = 2) sono uguali 60 su 60.

Per la memoria (citazione, non provato): `fnx4_core.sv` dice "0: core senza memoria (il caricatore rifiuta LLD e LST su un core così)", ma `carica4.py`
non ha quel controllo, e §2.7 non lo nomina. La fase 3 lo aveva (`CL-bozza.md`, regola 5).

È BASSO come il B3 del giro 3, per lo stesso motivo: nel banco il core si costruisce sulle misure del caricatore. Diventa serio su una FPGA
vera, e P r. 48 propone già tabelle da 1.024 voci invece di 4.096.

**Correzione.** Un secondo registro di sola lettura con CN, XF, NLOT, NAG, NRAC, NCON, NRIGHE; `controlla_misure` li confronta (CN uguale, gli altri non
più piccoli). In §2.7 aggiungere "`LLD` o `LST` su un core costruito senza memoria", oppure scrivere che `MEM_MASK` resta tutto a 1.

### B2. All'avvio le pause possono essere più di una
`[INFORMATIONAL] (10/10)` P r. 124: "Nel primo ce ne può essere **una corta**". Ogni gruppo di scadenze vicine può farne una.

**Prova** (`t2.py`), ingressi fermi, Q = 2, un lotto per scadenza, gruppi a 3 cicli l'uno dall'altro. Pause per corsa (cicli in tutto):

| Gruppi × lotti | 2 × 2, L 4, DP 2 | 3 × 2, L 3, DP 12 | 4 × 3, L 14, DP 2 |
| --- | --- | --- | --- |
| 1 × 4 | 0 | 0 | 0 |
| 1 × 8 | 1 (4) | 1 (4) | 1 (5) |
| 2 × 8 | 2 (9) | 2 (9) | 2 (10) |
| 4 × 8 | 4 (19) | 4 (19) | 4 (20) |
| 4 × 12 | 4 (35) | 4 (35) | 4 (35) |

Con 1 o con 10 Vcycle il numero è lo stesso: "dopo il primo periodo" è vero. Il risultato resta giusto, costa pochi cicli per corsa.

**Correzione.** "Nel primo ce ne possono essere alcune corte, al più una per ogni gruppo di scadenze vicine".

### B3. Due frasi di §3 dicono che il banco fa più di quello che fa
`[INFORMATIONAL] (9/10)`
- P r. 121: "lo stato intero a **ogni fermata** (diretto e **con la porta dell'host**)". Diretto sì. Con la porta solo una volta per programma,
  dopo l'ultima corsa (`prove4.py`, `if n1 and g == giri - 1: m.confronta_n1()`). **Prova** (`prove4.json`): circuiti 491 programmi da 6 corse e
  491 letture; densi 400 programmi da 5 corse e 400 letture.
- P r. 122-123: "Misura lo scambio (ultimo `XSEND` arrivato → lotto pronto, **più i DP cicli della decisione e la coda dell'agenda**)". `banco4.cpp`
  r. 226 misura solo la prima parte, solo per i lotti di stato, e **compreso il trasporto** (`caso_senza_pause` lo toglie dopo). DP e agenda
  stanno solo nel limite calcolato da `scambio_massimo`.

**Correzione.** "diretto a ogni fermata, con la porta dell'host alla fine di ogni programma"; "misura ultimo `XSEND` → lotto pronto, trasporto
compreso; DP e agenda si aggiungono nel conto del caricatore".

### B4. Apertura dei lotti: due soglie diverse e uno spostamento che non c'è
`[INFORMATIONAL] (9/10)`
- P r. 132 dice "serve DP ≥ L + 8", P r. 190 dice "prova con DP ≥ L + 6". **Conto**, in cicli dopo l'ultima decisione del periodo: l'ultima
  `XRCV` legge la cassetta al ciclo DP − L + 2. Con il guasto la prima scrittura è al ciclo 7 per un lotto appena arrivato (si vede da L + 6), al
  ciclo 9 per uno che già aspettava (da L + 8). Sono vere tutte e due, per casi diversi. DP = 12 con L = 3 le copre.
- P r. 54-55: "guarda j spostato di altrettanto, **più la lettura della cassetta**". L'RTL sposta di DP cicli e basta (`assign j_ap_su = r_j[DP-1]`,
  "in ritardo di DP cicli"). È giusto lo stesso: la prima scrittura è al ciclo DP + 7, dopo l'ultima lettura per L + 5 cicli.

**Correzione.** r. 132 e 190: "DP ≥ L + 8 (L + 6 per un lotto che arriva proprio in quel momento)". r. 55: "spostato di altrettanto: la lettura
della cassetta è già finita, perché l'ultima `XRCV` sta almeno L cicli prima della fine del periodo".

## Le sezioni della skill

**Portata:** accettata com'è (più di 8 file). *Deciso dal revisore:* si tiene la divisione in core, passo, raccolta e consegna, già scelta nel
giro 3 dopo il confronto con passo e raccolta in un modulo solo. **Ricerca sul web:** non fatta, il disegno segue un contratto e un core già nel repo.
**Architettura:** B1, B4. Delle otto bandierine della skill ne scatta una, "lista tenuta a mano": le misure stanno nei parametri dell'RTL e in `LIMITI` di
`carica4.py` (B1). **Qualità:** B3. **Prove:** B2 e la tabella qui sotto. **Prestazioni:** nessun rilievo nuovo.

```
host ─► arrivo (Q posti) ─► consegna ─► cassetta ─XRCV─► core ─XSEND─► coda ─► raccolta ─► uscita
  │ misure (B1)                 ▲ apertura (B4)            ▲ avanza                          │
  └──────────► passo: agenda (B2), fermata, DP, credito, scolo ◄──────── crediti ◄───────────┘
```

| Percorso | Prova | Manca |
| --- | --- | --- |
| Core, zone doppie, pausa | [★★★] confronto a ogni ciclo vero | — |
| Passo: scadenze, credito, fermata, scolo | [★★★] a caso e dirette | — |
| Partenza con molte voci | [GAP] | un caso in `caso_senza_pause`: pause solo nel primo periodo (B2) |
| Apertura dei lotti | [★★★] L 3 con DP 12 | — |
| Raccolta, code, crediti | [★★★] parola per parola, Q, "uscite lunghe" | — |
| Caricatore contro core costruito | [★★] L, NX, NY, W, Cp | [GAP] CN, XF, tabelle, lotti, righe (B1) |
| Porta dell'host | [★★★] lettura intera e comandi in corsa | — |

Prove da ritirare: nessuna. **Guasti silenziosi senza prova né errore:** 0 in questo lavoro; B1 lo diventa su una FPGA vera.
**Esiste già:** banco N4, nodo, ALU, modello Python: riuso giusto. **Fuori portata:** V = 2, compilatore v4, DMA, sintesi, runtime (P §5).
**In parallelo:** no, B1 e B2 toccano gli stessi file; B3 e B4 sono solo testo. **TODOS.md:** non esiste, niente da aggiungere.

**Righe di realtà:**
- REALITY: premise-table finding quattro frasi non esatte (B1-B4); unverified=1 ("provato con il guasto") docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:132
- REALITY: already-done pass il core v4 nel repo è questo lavoro (senza `git fetch`) docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:3
- REALITY: surface-check pass nessun comando nuovo; `chip/chip4.py` esiste docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:138
- REALITY: binding-decisions pass si comincia da V = 1, come consiglia il contratto docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:1
- REALITY: numbers pass memorie, X, 18 g e 10 g rifatti docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:46
- REALITY: deferred-asks pass nessuna richiesta collegata docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:152
- REALITY: pr-count pass nessuna pull request prevista docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:1

## Lavori da fare (decisi dal revisore, da rivedere)

- [ ] **T1 (P2)** Registro e controllo per le altre misure, regola su `MEM_MASK`, con la prova del rifiuto (B1)
- [ ] **T2 (P3)** Frase sulle pause all'avvio e un caso di prova (B2)
- [ ] **T3 (P3)** Testo di P r. 55, 121-123, 132, 190 (B3, B4)

Non salvati, perché il mandato vieta di scrivere altri file: registro delle revisioni di gstack, piano di prova e lista dei lavori in JSON.
Per lo stesso motivo non ho lanciato gli script di avvio e di chiusura della skill.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | non lanciato | Independent 2nd opinion | 0 | skipped | il mandato vieta altri agenti; ne gira uno a parte |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 4 | ISSUES OPEN (not persisted) | 4 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** nessuna in questa skill; il revisore esterno di questo giro gira a parte.
- **VERDICT:** PULITO per la regola del progetto (0 critici, 0 alti). Restano 4 bassi da correggere o motivare.

NO UNRESOLVED DECISIONS
