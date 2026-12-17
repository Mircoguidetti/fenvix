# Revisione gstack `plan-ceo-review`, giro 3: REVISIONE.md (aziende di chip AI)

gstack 1.112.1.0 (commit `37b3e49df`, non modificato), skill `plan-ceo-review`, modo **HOLD SCOPE**, senza utente
interattivo: ai punti di approvazione ho scelto la raccomandazione ("deciso da Claude, da rivedere"). Letti per intero:
`SKILL.md`, `sections/preamble.md`, `sections/review-sections.md`, `sections/checklist.md`. Revisore: istanza di
Claude nuova, che non ha scritto né corretto il documento. Scritto solo questo file: nessun log in `~/.gstack`, nessun
TODOS.md, nessun contatto con persone o aziende (una sola pagina pubblica letta, Electronic Design).

Oggetto: `docs/rtl-fpga/aziende-ai-revisione/REVISIONE.md` con `dati/` e `calcoli/`, al commit `bac1194`
("correzioni del giro 2"). Contesto letto: `CLAUDE.md`, `../aziende-ai/ANALISI.md`, `../testbench-clienti/STIMA.md`,
`lab/rtl-fpga/dati/parendi_tab3.csv`, rapporti `gstack/01-`, `02-`, `revisore-esterno.md`.

## Rilievi per voto

| Voto | Quanti | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | - |
| ALTO | 0 | - |
| MEDIO | 1 | H1 |
| BASSO | 3 | H2, H3, H4 |

**Verdetto:** nessun errore CRITICO o ALTO provato. Tutti i 12 programmi (6 della revisione, 6 dell'analisi originale)
rigirano con `diff` vuoto e ogni numero del testo coincide con le uscite e con i CSV. Resta 1 MEDIO: il §7 dice ancora
"tutte fatte", ma la parte (a) di G1 (fasi delle 13 e regola per Velaura) non è stata fatta. Una correzione del giro 2
ha introdotto un errore nuovo (BASSO): il totale "circa 185" toglie AWS, che non è fra le 18. Nessun rilievo cambia
una conclusione del documento.

## Rilievi, con prova e correzione

### H1 (MEDIO): §7 "tutte fatte" per il giro 2 non è vero: G1(a) non è stato fatto

**Dove:** REVISIONE.md riga 231 (§7, giro 2, colonna Correzioni: "tutte fatte"); riga 92 (§3.1: "La fase di
finanziamento mancante è presa dal censimento dove c'era"); righe 46, 101, 169 ("10 su 15").

**Prova (comandi rigirati oggi):**
1. `cut -d';' -f1-3 dati/emulatore-13.csv`: Etched, SambaNova, Tenstorrent, Positron, FuriosaAI, Taalas, Lightmatter
   hanno ancora fase `n`. Nel censimento (`grep` su `dati/censimento.csv`, colonna 6): Etched C, SambaNova Systems D+,
   Tenstorrent D+, Positron AI C, FuriosaAI D, Taalas acquisita, Lightmatter D+. La regola scritta al §3.1 non è
   applicata. G1(a) del giro 2 chiedeva proprio questo. `git diff HEAD~1` non tocca `emulatore-13.csv`.
2. La regola per i casi tipo Velaura non è scritta (`grep -n -i "velaura\|regola" REVISIONE.md`: nessuna riga nel §3).
   La cella resta "Series A 2026 (dopo Series C 153 come Auradine 2025)" e `conta_emu.py` la conta ancora fra le
   seed/A/B (uscita: `Velaura AI (ex Auradine)=A` nella lista "presto").
3. Effetto numerico se si applica la regola raccomandata al giro 2 (fase più alta raggiunta, quindi Velaura fuori),
   rifatto con awk sui tre CSV: **23 aziende, X 9, 14 con dati, P+A 9 = 64,3%** (oggi: 24, 10 su 15 = 66,7%).
   Le 7 righe di `emulatore-13.csv` non cambiano i conti (nessuna è seed/A/B).

**Perché MEDIO:** lo stesso motivo di G1 al giro 2. Il §7 serve a dire a Mirco che il giro è chiuso, e `CLAUDE.md`
vuole che le correzioni siano complete e verificate. Una dichiarazione di completezza falsa conta. Nessuna conclusione
cambia: con 9 su 14 C5 resta "indizio, non prova".

**Correzione:** (a) riempire la fase delle 7 righe di `emulatore-13.csv` con "(dal censimento)"; (b) scrivere nel §3.1
la regola. Raccomandata: fase più alta raggiunta, quindi Velaura fuori dalle seed/A/B (deciso da Claude, da rivedere).
Poi rigirare `conta_emu.py` e `.awk`, salvare i risultati e aggiornare la riga 101 (23; P 1, A 8, F 1, N 4, X 9; 9 su 14,
64%), la riga 46 e C5 (riga 169: "9 su 14"); (c) nel §7 scrivere cosa è stato fatto davvero. Se invece Mirco vuole
tenere Velaura fra le giovani: scrivere la regola opposta ("ultimo round dichiarato") e lasciare i numeri.

### H2 (BASSO): "circa 185 = 169 + 18 meno AWS e Sapeon" è sbagliato: AWS non è fra le 18, il totale è circa 186

**Dove:** REVISIONE.md righe 18-22 (§1 punto 1), introdotto dalla correzione del giro 2 (revisore esterno, BASSO
"le 18 comprendono AWS Annapurna e Sapeon").

**Prova:** confronto per nome normalizzato fra i tre CSV degli emulatori e `dati/censimento.csv`, poi controllo a mano
dei nomi scritti in modo diverso (SambaNova/SambaNova Systems, Positron/Positron AI, Cerebras/Cerebras Systems,
Biren/Biren Technology, tutti presenti). Le aziende non big tech assenti dal censimento sono **esattamente 18**: Akeana,
Ventana Micro Systems, Baya Systems, Upscale AI, Snowcap Compute, TetraMem, femtoAI, Eridu AI, Kinara, Black Sesame,
Chain Reaction, Hygon, Sapeon, SpiNNcloud, Codasip, Black Semiconductor, Salience Labs, Bitfury. È la stessa lista del
giro 2 (G1 punto 3). "AWS Annapurna (big tech)" è una delle 6 big tech, non delle 79 nuove, e il censimento l'ha già
alla riga 65 ("Amazon AWS (Trainium/Inferentia)"). Non è mai stata fra le 18. Togliere solo Sapeon (unita a
Rebellions): 169 + 18 − 1 = **186**. La quota delle 13 resta circa il 7% (13/186 = 7,0%).

**Correzione:** "circa 186 in tutto (169 + 18, meno Sapeon, che oggi è dentro Rebellions; ...)". Nel §7, giro 2,
colonna del revisore: annotare che "AWS" era un errore del revisore.

### H3 (BASSO): riga di Tachyum nel censimento: la fonte citata non è quella del dato nuovo

**Dove:** `dati/censimento.csv` riga 47 (cambiata al giro 2).

**Prova:** la riga dice fase `C`, data `2025-10-14`, nota "serie C da 220 M$ (comunicato Tachyum 14/10/2025...)", ma
`fonte_url` è ancora `https://newmarketpitch.com/blogs/news/ai-chip-top-startups-valuation`, la fonte del vecchio dato
(B, 25 M$, 2021). Il link del comunicato c'è solo in `dati/emulatore-usa-canada.csv`
(`https://www.tachyum.com/media/press-releases/2025/10/14/tachyum-signs-220-million-funding-and-500-million-purchase-order/`).

**Correzione:** mettere in `fonte_url` il link del comunicato Tachyum e lasciare newmarketpitch nella nota come fonte del
dato vecchio.

### H4 (BASSO): "due modi ciascuno" (§6) vale ancora solo in parte

**Dove:** REVISIONE.md riga 211 (§6); `calcoli/fisher.py` riga 2; §3.2 riga 113 e C5.

**Prova:** (1) `head -2 calcoli/fisher.py`: "Secondo modo: scipy non installato; il conto e' rifatto dal revisore
esterno a parte". Dopo il giro 2 il secondo modo esiste (`fisher.awk`), quindi l'intestazione è vecchia. (2)
`conta_emu.awk` conta Verilator su 92 ma non conta **cocotb 3 su 92** né "**0 su 15** seed/A/B con Verilator" (C5):
questi due numeri escono solo da `conta_emu.py`. Li ho ricontati io con awk e sono giusti: cocotb Fractile,
Tenstorrent, Olix; Verilator solo Fractile e Tenstorrent, nessuno fra le seed/A/B.

**Correzione:** in `fisher.py` scrivere "Secondo modo: `fisher.awk`". Aggiungere a `conta_emu.awk` le righe cocotb e
Verilator fra le seed/A/B, poi rigirare e salvare `risultato_conta_emu_awk.txt`.

## Le correzioni del giro 2, una per una

| Rilievo giro 2 | Stato oggi | Prova |
| --- | --- | --- |
| G1(a) Houmo B | **Fatto** | `emulatore-resto-del-mondo.csv` "Series B (dal censimento)"; seed/A/B 24, X 9 nei due programmi |
| G1(a) 7 fasi delle 13 + regola Velaura | **Non fatto** (H1) | `emulatore-13.csv` invariato; nessuna regola nel §3.1 |
| G1(b) Fisher secondo modo | **Fatto** | `fisher.awk` e `risultato_fisher_awk.txt`: p = 0.482, uguale a `fisher.py`; intestazione di `fisher.py` vecchia (H4) |
| G1(c) aziende fuori definizione | **Fatto** | §1 punto 1: "Akeana e Codasip fanno core RISC-V"; ma il totale nuovo è sbagliato (H2) |
| G1(d) §7 vero | **Non fatto** (H1) | "tutte fatte" |
| G2 "3 volte" | **Fatto** | riga 181; 1.824,55 s × 3 = 91,2 min, × 2.711,4 s → 116,7 min |
| G3 74% | **Fatto** | A4 e C1 righe 159, 165; programma 73,8% |
| G4 Tachyum C | **Fatto** | censimento C; §2 B 16, C 17, iniziali 43 rifatti con awk; fonte non aggiornata (H3) |
| G5 giro 5 non riletto | **Fatto** | §4.1 righe 150-152; ANALISI.md riga 501 lo dice; `risultato_conta.txt` usa N × N − 3 (sr2 1 core, lr10 97) |
| G6 Fractile non giovane | **Fatto** | C5: "fra le 15 seed/A/B con dati nessuna nomina Verilator (Fractile ... serie C)"; vero dalle colonne |
| Revisore giro 2 (72%, "2 volte", Houmo) | **Fatto** | come sopra; "AWS e Sapeon": vedi H2 |

## Cosa ho controllato ed è giusto

- **6 programmi della revisione** (`python3 -I` e awk): `conta_emu.py`, `conta_emu.awk`, `fisher.py`, `fisher.awk`,
  `pareggio.py`, `pareggio.awk`. Ho confrontato con `diff` le uscite con i 6 `risultato_*.txt`: tutti uguali.
- **6 programmi dell'analisi originale**: `conta.py`, `conta.awk`, `ore.py`, `ore.awk`, `parendi.awk` (con
  `lab/rtl-fpga/dati/parendi_tab3.csv`), `piccoli.awk`. `diff` vuoto per tutti e 6.
- **§2:** 169 righe; tipi 44/41/25/18/15/11/6/9; fasi seed 11, A 16, B 16, C 17, D+D+ 3+11 = 14, quotate 29, acquisite 7,
  n 59; paesi USA 73, Cina 42, UK 9, Corea 7, Israele 6, Giappone 5; iniziali 43. Tutto rifatto con awk.
- **§3.2:** le 13 (P1 A10 F1 N1 X0, 84,6%); le 79 (P8 A26 F1 N13 X31, 70,8%); 92 (P9 A36 F2 N14 X31; 73,8%; N 23,0%);
  seed/A/B 24 (P1 A9 F1 N4 X9, 66,7%); big tech 6 A. File: 13 + 43 (37 + 6) + 42 righe, 14 colonne in ogni riga.
  I 9 nomi P coincidono con i CSV.
- **Gruppo N (§1.4, §3.3, S2):** 14 nomi coincidono; UVM "si" 10 (Fractile ha "desiderabile", non contato);
  simulatore commerciale 3 (Unconventional AI, DeepX, EdgeCortix); Verilator solo Fractile; DeepX e Syntiant D.
- **Pareggio (C6, §4 conto):** 25,4 / 34,3 / 32,5 / 43,8 milioni al 3×, 50,8-87,7 all'1,5×; 46-58 e 91-117 minuti;
  (2.202 − 377)/(1/9.270 − 1/27.800) = 25,4 M. Verilator migliore lr10 9,27 kHz e lr8 12,52 kHz (colonna
  `verilator_mt_ix3_khz`, il massimo delle 4); Parendi 0,49 (lr2) e 0,52 (sr2) a 1 core; sr3/lr3 (6 core) 1,08/0,96.
- **C2:** 21,6, 50,4 e 71,9 volte in `../aziende-ai/calcoli/risultato_conta.txt`.
- **A1 / §3.3:** le 5 di STIMA.md (Tenstorrent, d-Matrix, Fractile, Axelera, Codasip): oggi A, A, N, A, X.
  Normal Computing è A; `lab/rtl-fpga/testbench-clienti/aziende.csv` riga 17 ha `emulazione` = 1.
- **Electronic Design (letta oggi):** "146", "21 by the end of 2025", "$28 billion" ci sono. C'è anche "more than 100
  AI processor startups". La frase che il revisore esterno del giro 1 non aveva trovato è nella pagina. Il documento
  non la usa, quindi non è un errore.
- **NON verificato da me:** le altre citazioni web dei CSV (controllate a campione nei giri 1-2), heise 135, TechNode
  3.901, il comunicato Tachyum (riletto al giro 2).

## Revisione gstack, sezione per sezione (HOLD SCOPE)

**Avvio e preambolo.** Ho saltato `gstack-skill-start`, la telemetria e i log, perché il compito vieta di scrivere in
`~/.gstack`. Modo degradato: nessuna domanda di onboarding. Base: `bac1194` (HEAD), confrontata con `HEAD~1`
(`ed8b17c`). Non c'è un design doc: l'offerta di `/office-hours` è saltata perché la sessione è avviata da un'altra
sessione, senza utente. Ricerca web: Aside e Codex non installati. Ho letto una sola pagina, Electronic Design, per
verificare una citazione. Learnings e brain non consultati: sono letture di stato gstack e non servono.

**Audit di sistema.** Due commit sulla cartella (`ed8b17c`, `bac1194`), nessuno stash rilevante. Il giro 2 ha toccato 8
file (+39/−16). Problema ricorrente, già visto ai giri 1 e 2: il §7 dichiara complete delle correzioni che non lo sono.
È il terzo giro di fila (R2 → G1 → H1). È un problema di processo: nessun controllo confronta la lista dei rilievi con
il diff.

**0A Premessa.** Domanda di Mirco: le aziende di chip oltre le 13, e un giudizio sull'analisi. Il documento risponde in
modo diretto: 169 + 18 aziende, 92 classificate. Costo di non farlo: il piano resterebbe basato su un campione scelto
a mano.

**0B Riuso.** Il documento riusa `../aziende-ai/calcoli/` (Parendi, conta), `STIMA.md`, `aziende.csv` del repo e
`parendi_tab3.csv`, e non rifà nessuno di questi conti.

```
REALITY: premise-table pass 12 programmi rigirati, numeri del testo controllati; unverified=4 (citazioni web non rilette, heise, TechNode, Tachyum) REVISIONE.md:18-30
REALITY: already-done pass git log della cartella: solo ed8b17c e bac1194; nessuna correzione del giro 3 già fatta docs/rtl-fpga/aziende-ai-revisione/REVISIONE.md:231
REALITY: surface-check pass le righe "Uso:" dei 12 programmi funzionano come scritte calcoli/conta_emu.py:2
REALITY: binding-decisions pass CLAUDE.md: nessun "da chiudere", due modi per calcolo (H4 parziale), stima prima del lavoro dichiarata mancante REVISIONE.md:50,219
REALITY: numbers finding 185 invece di 186 (H2); 10 su 15 dipende dalla regola Velaura non scritta (H1) REVISIONE.md:20,101
REALITY: deferred-asks pass la richiesta "altre aziende oltre le 13" è soddisfatta (169 + 18) REVISIONE.md:3-6
REALITY: pr-count n/a nessuna pull request (documento di ricerca)
```
PLAN_REALITY: non eseguito (`gstack-plan-reality check` non lanciato per non scrivere stato gstack); righe complete 7/7 a mano.

**0C Stato ideale.**
```
  OGGI (giro 3)                     QUESTA REVISIONE              TRA 12 MESI
  169+18 aziende, 92 classificate -> 0 C / 0 A; 1 M + 3 B   ->   lista di clienti veri con flusso di verifica
  programmi tutti uguali             da sistemare                  provato (2 fonti), prezzo del noleggio pubblico
```

**0D.** Non serve una nuova scelta di approccio. Una sola scelta pendente: la regola per Velaura (H1). Raccomandata
"fase più alta raggiunta", deciso da Claude, da rivedere.

**0E Modo.** HOLD SCOPE, richiesto in modo esplicito dal compito. Mode: HOLD SCOPE; approved decisions: none. Il
documento è di ricerca e ha 4 correzioni piccole. HOLD le controlla senza aggiungere scope, mentre SELECTIVE proporrebbe
ricerche nuove. Nessuna nuova decisione di approccio era necessaria.

**0G (HOLD).** Le 4 correzioni toccano 5 file (REVISIONE.md, emulatore-13.csv, censimento.csv, fisher.py,
conta_emu.awk), meno di 8. Nessuna classe nuova. È la correzione minima, e niente si può rimandare senza lasciare il
§7 falso.

**0I Interrogazione nel tempo.** Ora 1: applicare la regola Velaura e le 7 fasi. Ore 2-3: rigirare i programmi e
riallineare 3 numeri nel testo (righe 46, 101, 169). Ore 4-5: la sorpresa possibile è un altro caso come Velaura (cella
con più round). Ho controllato le 24 seed/A/B e Velaura è l'unica cella con due fasi. Ore 6+: aggiornare il §7.
Stima: circa 30 min per una squadra umana, circa 10 min con CC.

**Sezioni 1-11.**
1. *Architettura (flusso dei dati):* CSV dei dati → programmi in due modi → risultati salvati → testo. Rilievi: H1 (la
   regola del §3.1 non è applicata a un file), H4.
   ```
   censimento.csv ──(fase "dal censimento", a mano)──> emulatore-*.csv ──> conta_emu.py / .awk ──> risultato_*.txt ──> REVISIONE.md
          │                                                │ (H1: 7 righe n, Velaura)                (H4: cocotb solo .py)
          └──> conteggi §2 (awk a mano, non salvati) ──────┴──> §1 punto 1 totale (H2)
   ```
2. *Mappa errori e rimedi:* registro sotto. Rilievi: H1, H2, H3.
3. *Sicurezza:* solo dati pubblici di aziende, nessun dato personale o segreto. Nessun problema trovato.
4. *Flusso dati e casi limite:* celle composte (Velaura), nomi scritti in modo diverso fra i file (SambaNova/SambaNova
   Systems, AWS/Amazon AWS: è la causa di H2). Rilievi: H1, H2.
5. *Qualità dei programmi:* semplici e leggibili; intestazione vecchia in `fisher.py`. Rilievi: H4.
6. *Test:* manca un controllo automatico "nomi dei CSV emulatori contro il censimento" e "fase uguale". Con quel
   controllo H1 e H2 non sarebbero nati. Rilievi: H1, H2.
7. *Prestazioni:* non pertinente. Nessun problema trovato.
8. *Osservabilità:* ogni riga ha citazione e URL, tranne la fonte di Tachyum, che non è aggiornata. Rilievi: H3.
9. *Uscita:* il §7 dichiara di più di quanto è stato fatto. Rilievi: H1.
10. *Traiettoria:* reversibilità 5/5 (è testo); debito: 4 voci (H1-H4).
11. *Design e UX:* SKIPPED (no UI scope).

**Registro errori e rimedi.**

| Capacità | Cosa può andare storto | Rimedio oggi | Chi lo controlla |
| --- | --- | --- | --- |
| Fasi nei CSV emulatori | copiate a mano, regola non applicata a tutti i file | nessuno (H1) | confronto per nome nel programma |
| Totale delle aziende | nomi diversi fra i file contati come aziende diverse, o il contrario | nessuno (H2) | lista "fuori censimento" salvata da un programma |
| Fonte di una riga cambiata | dato nuovo con URL vecchio | nessuno (H3) | revisore |
| Secondo modo dei conti | alcuni numeri solo in un modo | parziale (H4) | `conta_emu.awk` esteso |

**Registro dei modi di guasto.**
```
  CAPACITÀ         | GUASTO                       | RIMEDIATO? | TEST? | CHI LEGGE VEDE?        | SCRITTO?
  -----------------|------------------------------|------------|-------|------------------------|---------
  seed/A/B         | regola Velaura non scritta   | N          | N     | 10 su 15 invece di 9/14| no (H1)
  totale aziende   | AWS tolto due volte          | N          | N     | 185 invece di 186      | no (H2)
  §7 stato giri    | "tutte fatte" falso          | N          | N     | giro creduto chiuso    | no (H1)
  fonte Tachyum    | URL vecchio                  | N          | N     | fonte che non lo dice  | no (H3)
```
Nessuna riga ha "chi legge non vede niente" con un effetto su una conclusione, quindi 0 CRITICAL GAP. I numeri sbagliati
sono visibili e piccoli.

**Voce esterna.** Non disponibile: Codex non è installato (`command -v codex`: assente), il compito vieta di contattare
altri e io non posso lanciare sottoagenti. Nessuna copertura esterna. Va lanciato un revisore esterno nuovo da chi
coordina, come chiede `CLAUDE.md`.

**TODO:** nessuno (HOLD SCOPE; il compito vieta TODOS.md).

**Approval readiness: PASS.** Unica riga del registro delle decisioni: H1-regola-Velaura, "fase più alta raggiunta",
deciso da Claude, da rivedere. È un'autodecisione autorizzata dal compito, non un'approvazione di Mirco.

## NOT in scope
- Nuove ricerche per le 31 aziende X e le 59 fasi "n" (S5 del documento: prossimo turno).
- Ririlettura delle citazioni web una per una (fatta a campione nei giri 1-2).

## What already exists
`../aziende-ai/calcoli/*` (riusati e rigirati), `STIMA.md`, `lab/rtl-fpga/testbench-clienti/aziende.csv`,
`parendi_tab3.csv`: il documento li riusa e non li rifà.

## Dream state delta
Il documento risponde alla domanda di Mirco (altre aziende oltre le 13, con classi e fonti). Mancano due cose: la
lista di clienti veri con il flusso di verifica provato, e il prezzo del noleggio (S3, S5).

## Diagrammi
Prodotti: flusso dei dati (Sezione 1), stato ideale (0C), registro dei modi di guasto. Architettura di sistema,
macchina a stati, deploy e rollback: non pertinenti, perché è un documento. Diagrammi vecchi: nessun diagramma ASCII
in REVISIONE.md.

## Implementation Tasks
- [ ] **T1 (P2, umano: ~20min / CC: ~5min)**: dati e REVISIONE: fasi delle 13, regola Velaura, numeri 9 su 14, §7 vero
  - Da: H1. File: `dati/emulatore-13.csv`, `dati/emulatore-usa-canada.csv`, `REVISIONE.md`
  - Verifica: rigirare `conta_emu.py` e `.awk`, `diff` con i risultati salvati, `grep "10 su 15"` vuoto
- [ ] **T2 (P2, ~5min / ~2min)**: totale 186. Da: H2. File: `REVISIONE.md`. Verifica: lista dei 18 rifatta con awk
- [ ] **T3 (P3, ~5min / ~1min)**: URL Tachyum. Da: H3. File: `dati/censimento.csv`
- [ ] **T4 (P3, ~15min / ~5min)**: intestazione di `fisher.py`, cocotb e Verilator seed/A/B in `conta_emu.awk`.
  Da: H4. Verifica: rigiro e `diff`

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | §7 dichiara complete correzioni non fatte, 3° giro di fila |
  | Step 0               | HOLD SCOPE; 1 decisione (Velaura) deciso da Claude, da rivedere |
  | Section 1  (Arch)    | 2 issues found (H1, H4)                     |
  | Section 2  (Errors)  | 4 error paths mapped, 4 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 2 edge cases mapped, 2 unhandled            |
  | Section 5  (Quality) | 1 issue found (H4)                          |
  | Section 6  (Tests)   | Diagram produced, 1 gap (controllo nomi/fasi) |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 1 gap found (H3)                            |
  | Section 9  (Deploy)  | 1 risk flagged (H1)                         |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 4           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 4 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 4 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted                      |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex unavailable (non installato; contatti vietati) |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (flusso dati, stato ideale, modi di guasto) |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 1 (regola Velaura, deciso da Claude, da rivedere) |
  | Reality rows         | 7/7 rows (PLAN_REALITY non eseguito), 4 unverified |
  +====================================================================+
```

## Unresolved Decisions
- Regola per Velaura (fase più alta raggiunta, oppure ultimo round dichiarato): deciso da Claude, da rivedere da Mirco.

Review Log, decision log, telemetria e refresh della cache: **not persisted** (il compito vieta di scrivere in
`~/.gstack`). Campi: `{"skill":"plan-ceo-review","status":"issues_open","unresolved":1,"critical_gaps":0,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"bac1194"}`.
`gstack-review-read` non lanciato: la dashboard non viene mostrata e non ne invento il contenuto. Prossimo passo
consigliato: un revisore esterno nuovo, poi `/plan-eng-review` se Mirco lo vuole. Una sola revisione si applica, quindi
nessun menu.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 3 | ISSUES OPEN (not persisted nel registro gstack) | mode: HOLD_SCOPE, 0 critical gaps; 0 C, 0 A, 1 M, 3 B |
| Outside Review | Codex | Independent 2nd opinion | 0 | unavailable | Codex non installato, contatti vietati: no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | non lanciata | - |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | non pertinente | - |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | non pertinente | - |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; nessun sottoagente; contatti vietati dal compito).
- **VERDICT:** nessuna revisione CLEAR per gstack (1 MEDIO e 3 BASSO aperti); per la regola di `CLAUDE.md`, nessun
  CRITICO o ALTO provato in questo giro; eng review required.

**UNRESOLVED DECISIONS:**
- Regola per la fase di Velaura AI (H1): "fase più alta raggiunta", deciso da Claude, da rivedere
