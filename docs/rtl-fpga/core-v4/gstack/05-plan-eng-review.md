# Revisione tecnica del progetto del core v4, giro 3 (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI, tutti con la prova. Nessuna correzione applicata.

Le correzioni dei giri 1 e 2 al funzionamento del core sono giuste e non hanno introdotto errori nei risultati. Restano aperti: un numero
del compilatore non aggiornato dopo il giro 2 (M1), due prove che non provano quello che dicono (B1, B2) e due elenchi incompleti (B3, B4).

- **Skill:** gstack 1.113.1.0, `plan-eng-review` 1.0.0, letta da `/home/claude/garrytan/gstack/plan-eng-review/`.
- **Oggetto:** `PROGETTO-core-v4.md` (md5 `3ff8a602…`, uguale all'inizio e alla fine), repo a `cd6f2b71`. "P r. N" è una riga del progetto,
  "ISA §N" il contratto.

## Cosa ha verificato / cosa NON ha verificato

- **Letti:** progetto, contratto v4, i quattro rapporti dei giri 1 e 2, `fnx_core.sv`, l'RTL e il caricatore in `core-v4/`, `prove4.py`,
  `guasti4.py`; quasi tutto `modello_v4.py`; in parte `banco4.cpp`, `denso4.py`, `RISULTATI-A2.md`, `PIANO-3a.md`. Il codice l'ho usato
  per capire e per provare il progetto: non è una revisione del codice.
- **Provato (MISURATO), script in `/tmp/rev-eng-g3/`, non nel repo:**
  - sul core RTL già costruito (copiato, niente compilazioni): 14 partenze di corsa con molte scadenze vicine (B1); 20 casi delle prove
    del progetto, tutti passati (4 partenze con j e corsa scritti dall'host, 8 "senza pause", 6 "consegna a metà", 2 "rifiuti");
  - code: 3.000 programmi a caso, 6 periodi, 4 combinazioni di pause l'uno: una pausa non alza **mai** il picco. Se i passi sono al più
    VCPL, il ritardo della raccolta è già quello finale dopo il primo periodo: il conto a regime di P §2.7 è giusto;
  - scambio dentro la macchina con le parole vere di A2, con le tabelle del caricatore del progetto (M1);
  - apertura dei lotti, ciclo per ciclo, con un piccolo modello di passo e consegna scritto da me (B2).
- **Regge (ragionamento sulle regole, non prova):** nessun blocco. Un passo della raccolta aspetta al più un `XSEND` dello stesso Vcycle, e
  con V = 1 nessuno ha bisogno di quel lotto prima che chi lo manda abbia finito il periodo.
- **Conti rifatti:** 18 g e 10 g tornano; 11 stadi vuoti con L = 14; 3 BRAM36 in meno per core.
- **NON verificato:** area, frequenza, giorni stimati, la shell, la conversione dei chip veri (`chip4.py` è in scrittura), la lista dei guasti
  (non l'ho fatta girare: vuole compilazioni).

## Rilievo MEDIO

### M1. Il compilatore si prova con un X che conta solo il trasporto: con quello la FPGA va in pausa a ogni periodo
`[INFORMATIONAL] (9/10)` P r. 135: "si prova con X da 900 a 1.900 cicli". Dopo il giro 2, P r. 113-115 dice che X deve coprire lo scambio
dentro la macchina, i DP cicli, la coda dell'agenda **più** il trasporto. I due numeri di r. 135 non sono stati rifatti.

**Da dove vengono:** 3,56 e 7,51 µs × 250 MHz = 890 e 1.878 cicli (`conti_v4.py`, `TX`). Quel t_x conta scritture in memoria host, attesa e
letture (`PIANO-3a.md` §5, formula di t_x(8)). Raccolta e consegna non ci sono.

**Prova.** Matrice 8 × 8 vera di A2 (20.165 parole), 96 core, CN = 8, un lotto per coppia, parole sparse in modo uniforme, tabelle fatte da
`carica4.py`. La FPGA 3 fa 547 passi di raccolta per periodo, la FPGA 1 ne fa 336 di consegna.

| Scambio dentro la macchina, trasporto escluso | Cicli in più | X vero | Ultimo `XSEND` di stato, con VCPL 4.450 |
| --- | --- | --- | --- |
| come P r. 135 | 0 | 890-1.878 | entro l'80-57 % del periodo |
| un lotto da solo, al meglio (il più grande) | 166 | 1.056-2.044 | entro il 76-54 % |
| tutti gli `XSEND` insieme | 588 | 1.478-2.466 | entro il 66-44 % |

I risultati restano giusti: si perde velocità. È MEDIO perché da X dipende quanto è difficile il pezzo da 3 g e se V = 1 basta (ISA §9 ha lo
stesso "57-82 %", con lo stesso X).

**Correzione.** In r. 135: "X = trasporto (890-1.878) + scambio dentro la macchina (166-588 cicli STIMATI sulla matrice di A2) + DP + agenda; si
prova da 1.050 a 2.500". E dire al padrone del contratto che la riga "X = t_x misurato × clock" (ISA §1) e i conti di ISA §9 hanno lo stesso buco.

## Rilievi BASSI

- **B1. "Non ci devono essere pause" è ancora falso alla partenza di una corsa.** `(10/10)` P r. 113-115. Il lettore dell'agenda legge una voce
  per ciclo e parte solo nei 4 cicli di preparazione. X non c'entra: nel primo periodo lo stato è già pronto.
  **Prova sul core RTL**, ingressi fermi, 3 corse da 10 Vcycle:

  | Lotti di ingresso | Scadenza | 4 × 3, L 14, DP 2 | 3 × 2, L 3, DP 5 |
  | --- | --- | --- | --- |
  | 4 | 1 | 0 pause | 0 pause |
  | 6 | 1 | 1 pausa (5 cicli) per corsa | 1 pausa (3 cicli) per corsa |
  | 12 | 5 | 1 pausa (5 cicli) per corsa | 1 pausa (4 cicli) per corsa |

  Con 8 FPGA succede facilmente: 7 lotti di stato in arrivo più gli ingressi, e 9 crediti per la fermata sullo stesso ciclo. Costa al più
  una pausa corta per corsa. La prova "senza pause" di oggi passa solo perché i suoi programmi non hanno tante voci all'inizio.
  **Correzione.** "Dopo il primo periodo di una corsa non ci devono essere pause"; oppure la preparazione dura finché il lettore ha superato
  le voci dei primi cicli. Aggiungere il caso alle prove.
- **B2. La prova "DP = L con L = 3" (P r. 121) non vede l'errore per cui è stata aggiunta.** `(9/10)` Doveva scoprire l'apertura dei lotti
  senza spostamento (giro 2, B3). Quel conto non contava i cicli che la consegna impiega a scegliere il lotto e a scrivere la prima parola.
  **Prova** (cicli dopo la fine del periodo; prima scrittura = la più presto possibile, su tutti gli istanti di arrivo):

  | L, DP | Ultima lettura della cassetta | Prima scrittura con il guasto | Si vede |
  | --- | --- | --- | --- |
  | 3, 3 (progetto) | +1 | +6 | no |
  | 3, 5 (`prove4.py`) | +3 | +6 | no |
  | 3, 9 | +7 | +6 | **sì** |

  In generale serve DP ≥ L + 6. Il disegno è giusto; manca la prova di "con qualunque DP" (r. 53). In `guasti4.py` il guasto è "apertura prima
  del tempo": con le configurazioni di oggi questo errore non può mostrarsi.
  **Correzione.** Una configurazione con L = 3 e DP almeno 9, usata anche dai guasti.
- **B3. L'elenco di §2.7 non dice che L, NX, NY e W devono essere quelli del core costruito.** `(9/10)` P r. 99-101 rifiuta solo "L < 3" e W
  "oltre". La fase 3 lo diceva: "il banco rifiuta un programma con parametri diversi da quelli del core" (`PROGETTO-fase3.md` r. 60).
  **Prova.** Un programma con L = 3 (`SET r1, 7` al ciclo 0, `ADD r2, r1, r1` al ciclo 3) dà r = 14. Le stesse istruzioni con L = 14 leggono r1 con la
  scrittura in volo: il modello le rifiuta, un core L = 14 userebbe il valore vecchio in silenzio. `carica4.py` non confronta L, NX, NY e W
  con il core. È BASSO perché nel banco Verilator il core si costruisce sul programma e `banco4.cpp` controlla; su una FPGA vera no.
  **Correzione.** Aggiungere la regola a §2.7, e registri di sola lettura con le misure del core. Nello stesso elenco mancano due limiti che
  il caricatore ha già: 255 righe per lotto e 1.024 righe per verso, copie Q comprese.
- **B4. Il conto delle memorie dice solo quello che si risparmia.** `(8/10)` P r. 45-46: "3 BRAM36 in meno per core", 288 con 96 core. Tabelle e
  righe dei lotti non sono contate da nessuna parte. **Conto (STIMATO)** con le misure scelte (4.096 passi per tabella, 1.024 righe per
  verso): raccolta 3 × 64 bit = 24, consegna 4 × 64 bit = 32, righe 2 × 16 = 32: **88 BRAM36 per FPGA**. Su 96 core conviene lo stesso
  (200 in meno); su 9 core no (61 in più). Con A2 bastano 547 e 336 passi: tabelle da 1.024 voci ne costerebbero 14 invece di 56.
  **Correzione.** Scrivere il conto intero accanto a r. 45-46.

## Correzioni dei giri 1 e 2

| Punto | Stato |
| --- | --- |
| Scolo che aspetta la consegna; ordine dei controlli; prenotazioni azzerate; caso peggiore delle code | giuste (P r. 58-65, §2.3, §2.4) |
| Programma senza fermata; stato già pronto nel primo periodo; 4.096 parole; j e corsa scritti dall'host | giuste (P r. 56-61, r. 100, r. 121) |
| Conto delle code a regime | giusto, provato qui |
| Apertura della fermata per V = 2 (§2.6) | giusta |
| "Zero pause" con tutti i ritardi | giusta a regime; manca la partenza (B1) e il numero di §4 (M1) |
| Prova con DP grande | presente, ma non può fallire (B2) |

## Le sezioni della skill

**Portata:** accettata com'è (più di 8 file). *Deciso dal revisore:* si tiene la divisione in core, passo, raccolta e consegna. Altra forma
considerata: passo e raccolta in un modulo solo, padrone di tutti i conti dei lotti in uscita. Nasconde di più, ma il segnale che ferma i
core finirebbe nello stesso blocco delle righe da 512 bit, e i due si provano peggio.
**Architettura:** M1. **Qualità:** B3. **Prove:** B1, B2. **Prestazioni:** B4.
**Ricerca sul web:** non fatta, il disegno segue un contratto e un core già nel repo. **TODOS.md:** non esiste, niente da aggiungere.

```
host ─► arrivo (Q posti) ─► consegna ─► cassetta ─XRCV─► core ─XSEND─► coda ─► raccolta ─► uscita
  │ misure (B3)       B4 ▲      ▲ B2                       ▲ avanza            ▲ B4         │
  └──────────► passo: agenda (B1), fermata, DP, credito, scolo ◄──── crediti ◄──── X (M1) ◄──┘
```

| Percorso | Prova nel progetto | Manca |
| --- | --- | --- |
| Core: istruzioni, zone doppie, pausa | confronto a ogni ciclo vero | — |
| Passo: scadenze, fermata, scolo, senza fermata | a caso e dirette | molte voci alla partenza (B1) |
| Apertura dei lotti | DP = L con L = 3 | DP ≥ L + 6 (B2) |
| Raccolta, code, crediti | lotti parola per parola, conto di Q | — |
| Caricatore | rifiuti uno per uno | misure diverse dal core (B3) |
| Porta dell'host, partenze da j e corsa scritti | sì | — |

**Guasti silenziosi senza prova né errore:** 0 in questo lavoro. B3 lo diventa su una FPGA vera, dopo.
**Esiste già:** banco N4, nodo, ALU, modello Python: riuso giusto. **Fuori portata:** V = 2, compilatore v4, DMA, sintesi, runtime (P §5).
**In parallelo:** B1, B2 e B3 toccano prove e caricatore, si fanno in fila; M1 e B4 sono solo testo.

**Righe di realtà:**
- REALITY: premise-table finding X di r. 135 conta solo il trasporto; unverified=0 fra le premesse sul codice citate sopra docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:135
- REALITY: already-done pass il core v4 nel repo è questo lavoro, commit 69f88714 (senza `git fetch`) docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:3
- REALITY: surface-check pass nessun comando nuovo; i file citati in §1 esistono docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:19
- REALITY: binding-decisions pass si comincia da V = 1, come consiglia il contratto docs/rtl-fpga/isa-v4/ISA-v4.md:429
- REALITY: numbers finding somme giuste (18 e 10), X e memorie incompleti docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:45
- REALITY: deferred-asks pass nessuna richiesta collegata docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:140
- REALITY: pr-count pass nessuna pull request prevista docs/rtl-fpga/core-v4/PROGETTO-core-v4.md:1

## Lavori da fare (decisi dal revisore, da rivedere)

- [ ] **T1 (P2)** Progetto §4: X con lo scambio dentro la macchina, e segnalarlo per ISA §1 e §9 (M1)
- [ ] **T2 (P2)** Prove: configurazione L 3 e DP ≥ 9, anche nei guasti (B2); partenza con molte voci e frase corretta (B1)
- [ ] **T3 (P2)** Caricatore e §2.7: misure del core, con la prova del rifiuto (B3)
- [ ] **T4 (P3)** Progetto §2.1: conto intero delle memorie (B4)

Non salvati, perché il mandato vieta di scrivere altri file: registro delle revisioni di gstack, piano di prova e lista dei lavori in JSON.
Per lo stesso motivo non ho lanciato gli script di avvio e di chiusura della skill; quelli di sola lettura sì, con lo stato in `/tmp`.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | non lanciato | Independent 2nd opinion | 0 | skipped | il mandato vieta altri agenti; ne gira uno a parte |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 | ISSUES OPEN (not persisted) | 5 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** nessuna in questa skill; il revisore esterno di questo giro gira a parte.
- **VERDICT:** PULITO per la regola del progetto (0 critici, 0 alti). Restano 1 medio e 4 bassi da correggere o motivare.

NO UNRESOLVED DECISIONS
