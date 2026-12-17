# Revisione gstack `plan-ceo-review` di `ANALISI.md` (aziende di chip per l'IA)

- **Skill:** gstack `plan-ceo-review` (SKILL.md v1.0.0, sezioni `preamble.md`, `review-sections.md`, `checklist.md` lette per intero e seguite a mano).
- **Versione di gstack:** 1.112.1.0 (`/root/.claude/skills/gstack/VERSION`).
- **Avvio:** Thu Dec 17 13:47:15 UTC 2026 (`date -u`).
- **Modalità:** HOLD SCOPE (scelta esplicita nella richiesta). Profondità: solo strategia e verifica dei dati (il documento è un'analisi, non un piano di codice).
- **Documento rivisto:** `docs/rtl-fpga/aziende-ai/ANALISI.md`, con `FONTI-GREZZE.md`, `calcoli/aziende.csv`, `calcoli/conta.py`, `calcoli/conta.awk`, `calcoli/risultato_conta*.txt`. Nessun file esistente è stato modificato.
- **Ai punti di decisione** ho scelto la raccomandazione: ogni scelta è segnata "deciso da Claude, da rivedere".

## Riepilogo dei rilievi

| Voto | Quanti | Codici |
| --- | --- | --- |
| CRITICO | 0 | - |
| ALTO | 1 | A1 |
| MEDIO | 9 | M1-M9 |
| BASSO | 12 | B1-B12 |

Le prove (comando con risultato, citazione o conto) sono sotto ogni rilievo.

---

## Preambolo (cosa è successo con gli script)

- `gstack-skill-start` ha girato: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, `BRANCH: claude/agenti`, `SESSION_ID: 538-1797515238-895e43c8`. Tre blocchi di istruzioni una tantum: due file indicatori `touch` in `/root/.gstack/` (fatti: sono file nuovi di gstack, non del repo); l'invito ad aprire il sito "Boil the Ocean" non è stato fatto (sessione senza utente); il suggerimento `/office-hours` è riportato qui e basta.
- Ricerca web con Aside: `aside` non installato (`NEEDS_ASIDE`), uso WebSearch e WebFetch.
- Controllo del documento di progetto (`gstack-design-doc-find`): nessuno trovato. Offerta di `/office-hours`: **B, saltare** (deciso da Claude, da rivedere: la richiesta è una revisione di un documento già scritto).
- Apprendimenti passati: `cross_project_learnings` non impostato. Domanda della skill: raccomandata A (attivare). **Deciso da Claude, da rivedere: A**, ma la configurazione non l'ho scritta (la richiesta vieta di cambiare file esistenti); ho solo fatto la ricerca a sola lettura con `--cross-project`: nessun risultato. Anche quella del progetto: nessun risultato.
- Contesto del "brain": `brain unreachable; no cache available` per product, goals, recent-decisions.
- `gstack-decision-search --scope branch --recent 50`: nessuna decisione registrata.
- `gstack-review-read`: `NO_REVIEWS` (nessuna revisione registrata prima).
- Log, telemetria e scritture di stato (`gstack-review-log`, `gstack-decision-log`, metriche): **non eseguiti, non salvati**, perché la richiesta vieta di toccare file esistenti e quei log sono file esistenti fuori dal compito. I campi sono riportati in fondo come "non salvato".

## Controllo del sistema (prima del passo 0)

- `git log --oneline -15`: ultimo commit `16f3b8f6`; il lavoro recente è il piano v4 e Gemmini. `git status`: solo `docs/rtl-fpga/aziende-ai/` non tracciata. Nessuno stash. Nessun `TODOS.md` nel repo.
- Letti: `CLAUDE.md`, `PIANO-v4.md` §2 e fase 4, `HANDOFF.md` §3, i memo citati.
- Nessuna interfaccia utente: la sezione 11 si salta (`SKIPPED (no UI scope)`).

### Panorama (ricerca)
- **Strato 1 (cosa si fa di solito):** chi ha i soldi usa simulatore per i blocchi ed emulatore per il chip intero.
- **Strato 2 (cosa dice la ricerca):** Cadence dichiara per Palladium Z2/Z3 "compiles in under 8 hours" e "3 turns per day for billion-gate class designs" ([pagina Palladium](https://www.cadence.com/zh_TW/home/tools/system-design-and-verification/acceleration-and-emulation/palladium-z1.html)). Questo dato sta in fondo alla forbice 8-18 h usata nel documento. Altri risultati: [ESNUG 553](https://deepchip.com/items/0553-02.html), [ESNUG 532](https://deepchip.com/items/0532-02.html), [Cadence blog Z1](https://community.cadence.com/cadence_blogs_8/b/breakfast-bytes/posts/palladium-z1).
- **Strato 3 (ragionamento):** sui blocchi piccoli il tempo di compilazione dell'emulatore scende, ma nessuna fonte trovata dà un numero per i blocchi. Sul "posto in mezzo" il vantaggio vero da dimostrare è la coda e il costo, non solo la compilazione (vedi M2).

---

## Passo 0

### 0A. La premessa
- **Il problema vero:** capire se queste 13 aziende sono clienti, e quali prove a 0 € sul motore rendono l'offerta più credibile per loro.
- **Il risultato voluto:** una scelta per Mirko (§6) e un ordine di prove.
- **Costo del non fare niente:** basso nel breve (è ricerca); alto se il piano tiene un cliente sbagliato.
- **Il documento risolve il problema o una sua ombra?** Lo risolve in parte. La tabella e le schede sono serie e quasi tutte verificabili. Ma la conclusione da CEO (§1 punto 2 e §6 punto 1) si appoggia su una frase sbagliata (A1) e su un campione che non è il cliente del piano (M1).

**Tabella delle premesse** (le premesse che reggono le conclusioni):

| Premessa | Affermazione | Prova (file:riga o fonte) | Esito |
| --- | --- | --- | --- |
| P1 | "Le altre hanno già ZeBu o Palladium" | ANALISI.md:34; CSV `emulatore`; pagina Olix | **falsa per 1, non provata per 3** (A1) |
| P2 | "12 aziende su 13 hanno l'emulatore" | ANALISI.md:412; `risultato_conta.txt`: `emulatore: 11 su 13` | **falsa** (A1) |
| P3 | il cliente del piano è "quasi solo Fractile" | ANALISI.md:33-34; `lab/rtl-fpga/testbench-clienti/aziende.csv` | vera fra le 13, campione non rappresentativo (M1) |
| P4 | emulatore 21,6-71,9 volte il nostro traguardo | ANALISI.md:39-40; DVCon 2024 tab. I | 71,9 viene dal flusso FPGA, non da Palladium ASIC (M3) |
| P5 | la nostra compilazione 26 s - 40 min | ANALISI.md:42, 116-118; memo 14-12 r.170 | è Parendi su IPU, non nostra; il piano prevede 256 GB e 60 h (M2) |
| P6 | N* = 0,74-1,89 miliardi di cicli | `conta.py` e `conta.awk` rilanciati: uguali | conto giusto |
| P7 | totali della tabella §2 | rilancio: `diff` vuoto con i file salvati | conto giusto; 3 celle senza fonte (M4, M5) |
| P8 | idee I1-I7 provabili come scritte | file del repo letti | I3 non provabile come scritta (M7); I1, I5 criteri deboli (M6, M8) |

`unverified=0` (ogni premessa ha una prova sopra).

### 0B. Cosa c'è già nel repo (e righe REALITY)

| Pezzo del lavoro | Cosa esiste | Riuso nel documento |
| --- | --- | --- |
| Divisione su confine dato (I5) | `lab/rtl-fpga/fase2/compilatore/dividi_fpga.py:58-61` ha già il parametro `fissa` ("{chiave del pozzo: FPGA}"), usato a r.184-188 | **non visto**: il documento ipotizza +3-5 h se non c'è (B7) |
| Fotografie e rigioco (I6) | `lab/rtl-fpga/fase2/debug/debug_b.py`, risultati in `fase2/risultati/debug-b.txt` ("T10 parte B: fotografie periodiche (B1) e rigioco in Verilator ... MISURATO") | il documento dice solo "già proposto" (B8) |
| Rocket a N core (I1, I2) | `lab/rtl-fpga/fase1/rocket/FnxRocket.scala:44-51` `FnxMultiProvaConfig` (N da `FNX_CORE`) | sì; ma tutti i core eseguono lo stesso programma (B9) |
| Gemmini piccolo (I1, I3, I6) | `docs/rtl-fpga/gemmini/PIANO-GEMMINI.md:18` "8 × 8, solo WS" | sì; ma rende I3 non provabile come scritta (M7) |
| Knock-out (I2) | `idee-fable/RISULTATI-TEST3-DUE-ROCKET.md:19-22` (16%, 1,19), `RISULTATI-RISVEGLIO.md:25` (1,095) | sì, numeri giusti |
| Stima cocotb (I7) | `testbench-clienti/STIMA.md:24, 168` (42-67 h) | sì, numero giusto |
| Un solo clock | `contratti/FNX-IR.md:19` "un solo clock" | sì |
| Lavoro sui più clock | `testbench-clienti/STIMA.md:201` (U6, "non stimato qui") | sì |

```
REALITY: premise-table finding unverified=0; P1, P2 false (A1); P4 mal etichettata (M3); P5 non nostra (M2) docs/rtl-fpga/aziende-ai/ANALISI.md:34
REALITY: already-done finding dividi_fpga accetta già una divisione fissata; debug B già fatto e misurato lab/rtl-fpga/fase2/compilatore/dividi_fpga.py:58
REALITY: surface-check pass i file e le funzioni citate esistono (10 percorsi controllati con test -e; dividi_fpga, FnxRocket, Gemmini piccolo trovati) docs/rtl-fpga/aziende-ai/ANALISI.md:283
REALITY: binding-decisions pass nessuna decisione registrata (gstack-decision-search vuoto); il documento rispetta PIANO-v4 §2 come riga di riferimento docs/rtl-fpga/PIANO-v4.md:36
REALITY: numbers finding conti rilanciati uguali; 2.000 kHz mal attribuito, 3 celle del CSV senza fonte, ore di corsa non dal programma docs/rtl-fpga/aziende-ai/calcoli/aziende.csv:12
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/aziende-ai/ANALISI.md:3
REALITY: pr-count pass pr_count di default (una PR per onda, .gstack/ship-policy.json non esiste); il documento non apre PR (regola: PR solo col sì di Mirko) docs/rtl-fpga/aziende-ai/ANALISI.md:417
```
`PLAN_REALITY`: il controllo `gstack-plan-reality check` è stato lanciato su questo file dopo il salvataggio (risultato in fondo, sezione "Controllo finale").

### 0C. Dove porta (stato ideale a 12 mesi)

```
  OGGI                              QUESTO DOCUMENTO                     IDEALE A 12 MESI
  cliente del piano: startup  --->  13 aziende lette; proposta di  --->  cliente scritto con dati: chi usa
  con Verilator, senza             aggiungere il "posto in mezzo";       Verilator, chi usa l'emulatore per
  emulatore; nessun dato           7 prove a 0 € sul motore              cosa; 1-2 prove sul motore su RTL
  sulle aziende IA                                                       vero di un'azienda (I7) con numeri
```
Il documento va nella direzione giusta. Mancano: un campione che sia il cliente del piano (M1) e un numero nostro di compilazione (M2).

Nessuna scelta di approccio da fare in 0D (modalità e perimetro fissati dalla richiesta).

### 0E. Modalità
Mode: HOLD SCOPE; approved decisions: none. Il perimetro resta quello del documento: 13 aziende, idee I1-I7. Non propongo aziende o idee nuove; cerco errori, buchi e prove. Provenienza: scelta esplicita nella richiesta (nessuna domanda fatta). No new approach decision was needed.

### 0G. Analisi della modalità HOLD SCOPE
1. **Complessità:** 7 idee, 34-58 h. Non serve tagliare: ogni idea è piccola e ha un suo "sì". Ordine proposto (I7 passo 0 → I1 → I5) ragionevole.
2. **Minimo per l'obiettivo:** correggere A1 e M1-M3 (le conclusioni da CEO) prima di dare il documento a Mirko. Le idee possono restare com'è con le correzioni M6-M9.
3. **Requisiti fissi:** regole di CLAUDE.md (etichette, conti fatti da un programma e rifatti, niente prove senza sì). Le violazioni trovate sono B1 (conto non da programma) e B4 (correzione non scritta).

Rinvii: nessuno proposto (niente TODOS.md: le correzioni sono dentro il perimetro).

### 0I. Interrogazione nel tempo (per chi farà le prove)
```
  ORA 1 (base):        I7 passo 0: contare clock e reset di SMC. Sorpresa: prim_sync3 sostituito per Verilator => più domini di clock.
  ORE 2-3 (cuore):     I1 passo 1: Rocket N=1,2,4,8 + Gemmini piccolo. Ambiguità: il criterio "più che lineare" (M6).
  ORE 4-5 (insieme):   I5: dividi_fpga con `fissa` c'è già (B7). Sorpresa: l'interfaccia "stretta" la costruiamo noi (M8).
  ORE 6+ (rifiniture): I3 non parte su Gemmini piccolo (solo WS, M7); I6 riusa debug_b.py (B8).
```
Ore (STIMATE): il documento dice 34-58 h (conto rifatto: min 1+8+6+4+5+4+6 = 34, max 2+14+10+8+8+6+10 = 58, giusto). Con M7 (I3 sale a 8-14 h) e B7 (I5 scende di 3-5 h di riserva) il totale diventa circa 38-66 h. Persona: lo stesso ordine (ricerca e misure, rapporto circa 3×).

---

## Sezioni di revisione

### Perimetro attuale
Modalità HOLD SCOPE (scelta esplicita). Nessuna riga approvata prima. Tutti i rilievi sotto sono "da correggere", con la scelta "applicare la correzione" decisa da Claude, da rivedere. Nessuna correzione è stata applicata al documento (la richiesta lo vieta).

### Sezione 1: Architettura (struttura del ragionamento)

```
   FONTI (annunci, articoli, GitHub)
        |
        v
   FONTI-GREZZE.md --(a mano)--> calcoli/aziende.csv --(conta.py / conta.awk)--> risultato_conta*.txt
        |                               |                                              |
        v                               v                                              v
   schede §4  ------------------>  tabella §2  ------------------------------->  §1 "In breve"
        |                                                                              |
        v                                                                              v
   idee §5 (I1-I7) <---- file del repo (Gemmini, dividi_fpga, debug, knock-out)    §6 proposta a Mirko
```
Il punto debole è il passaggio "a mano" da FONTI-GREZZE al CSV: lì nascono M4 e M5, e il programma non lo può controllare. E il passaggio da §2 a §6: lì nasce A1 (un totale citato sbagliato).

**A1 (ALTO). La premessa della conclusione da CEO è sbagliata: "Le altre hanno già ZeBu o Palladium" e "12 aziende su 13 hanno l'emulatore".**
- Dove: ANALISI.md:34 ("Le altre hanno già ZeBu o Palladium") e :412 ("12 aziende su 13 hanno l'emulatore").
- Prova 1, conto rilanciato: `python3 -I calcoli/conta.py calcoli/aziende.csv` → `emulatore: 11 su 13`; `emulatore o prototipo FPGA: 12 su 13`. Il 12 è "emulatore **o** FPGA", non "emulatore". Olix ha solo il prototipo su FPGA.
- Prova 2, fonte: la pagina di Olix (WebFetch 17/12) non nomina emulazione: "None of the page's text mentions emulation, an emulator, or Verilator"; nomina solo "Support FPGA prototyping".
- Prova 3, dal documento stesso: ZeBu o Palladium sono nominati per nome solo da 8 su 13 (Etched, SambaNova, Tenstorrent, Positron, Cerebras, FuriosaAI, Celestial AI, Enfabrica). Groq e Lightmatter dicono solo "emulation"; Taalas "potentially"; Olix e Fractile niente. E un annuncio che chiede esperienza su "Palladium, Veloce, or Zebu" non prova che l'azienda li possieda: "hanno" è provato solo per Etched (Synopsys: "Etched deployed 16 units of ZeBu Server 5").
- Perché è ALTO: è la frase che regge la scelta proposta a Mirko (§6 punto 1). Con i numeri giusti il messaggio resta valido (la maggioranza usa o cerca emulatori), ma il cliente del piano non è "quasi solo Fractile": Olix (cocotb, nessun emulatore nominato, 312 M$) è un secondo caso vicino.
- Correzione: "11 su 13 nominano l'emulazione negli annunci (10 senza Taalas, che scrive 'potentially'); 8 su 13 nominano ZeBu o Palladium per nome; il possesso è provato solo per Etched". Aggiungere Olix accanto a Fractile in §1 punto 2 e in §4.6.

**M1 (MEDIO). Il campione non è il cliente del piano, e la conclusione "non sono d'accordo con il cliente del piano" non lo dice.**
- Dove: ANALISI.md:33-34.
- Prova: il cliente del piano è "startup di chip (RISC-V, AI) che usano Verilator e non comprano emulatori" (`PIANO-v4.md:36-37`). Le 13 sono fra le startup IA con più soldi, numeri del documento stesso: Etched "oltre 1 miliardo $ di contratti" (r.127), Fractile 720 M$ (r.156), Groq 650 M$ (r.230), SambaNova 350 M$ (r.145), Olix 312 M$ (r.203); due sono già dentro Nvidia o Marvell. Nel file più largo del repo (`lab/rtl-fpga/testbench-clienti/aziende.csv`, 19 aziende) il conto `awk` dà: `19 aziende; emulazione=14; senza emulazione: Tenstorrent d-Matrix Fractile Axelera AI Codasip` (5 su 19, fra cui due aziende RISC-V).
- Correzione: dire in §1 punto 2 che il campione è "le 13 scelte da Mirco, fra le più finanziate", che per loro il posto è "in mezzo", e che il cliente del piano (startup piccole, RISC-V) non è smentito da questo campione.

**Esito sezione 1:** 2 rilievi (A1, M1).

### Sezione 2: Mappa degli errori (dove l'analisi può sbagliare in silenzio)

| Capacità | Cosa può andare storto | Classe |
| --- | --- | --- |
| Lettura delle fonti → CSV | cella messa a 1 senza una frase che la regge | CELLA_SENZA_FONTE |
| Lettura delle fonti → CSV | stessa cosa classificata in due modi (matrice sistolica) | CRITERIO_INCOERENTE |
| Conti | programma giusto, numero copiato male nel testo | TESTO_DIVERSO_DAL_CONTO |
| Conti | numero di una fonte attribuito al flusso sbagliato | FONTE_MAL_ETICHETTATA |
| Conclusioni | numero preso da un altro sistema (Parendi) come "nostro" | NUMERO_NON_NOSTRO |
| Idee | prova che non può partire come scritta | PROVA_NON_FATTIBILE |
| Idee | criterio che non misura l'idea | CRITERIO_SBAGLIATO |

| Classe | Preso? | Come | Chi lo vede |
| --- | --- | --- | --- |
| CELLA_SENZA_FONTE | **N ← GAP** | nessun controllo fra FONTI-GREZZE e CSV | nessuno: i totali sembrano MISURATI (M4) |
| CRITERIO_INCOERENTE | **N ← GAP** | - | nessuno (M5) |
| TESTO_DIVERSO_DAL_CONTO | **N ← GAP** | il programma non legge il testo | Mirko legge "12 su 13" sbagliato (A1) |
| FONTE_MAL_ETICHETTATA | N | - | M3 |
| NUMERO_NON_NOSTRO | in parte | limite (d) scritto in §3, non in §1 | M2 |
| PROVA_NON_FATTIBILE | in parte | "Rischio" scritto, ma ore non contate | M7 |
| CRITERIO_SBAGLIATO | N | - | M6, M8 |

Rimedio per i GAP (da fare da chi corregge il documento): una colonna `fonte` nel CSV con la frase che regge ogni 1 (come già fa `lab/rtl-fpga/testbench-clienti/aziende.csv` con la colonna `citazione`), e un controllo che ogni numero di §1 e §6 compaia in `risultato_conta.txt`.

**Esito sezione 2:** 7 classi mappate, 4 GAP.

### Sezione 3: Sicurezza e minacce
Il documento non ha codice, credenziali o dati personali. Rispetta "niente contatti" (r.417). Le ricerche nominano solo aziende pubbliche. Il repo è pubblico (CLAUDE.md, 15/12/2026): il documento contiene solo fonti pubbliche. Nessun rilievo.

### Sezione 4: Flussi dei dati e casi limite

```
 FONTE --> LETTURA (WebFetch) --> FONTI-GREZZE --> CSV (1/0/n) --> conta.py/awk --> testo
   |            |                     |               |                |             |
   | tolta      | pagina cambiata     | parafrasi      | n contato      | ok (diff     | numero copiato
   | (Positron, | (Olix: emulatore    | non citazione  | come "non 1"   | vuoto)       | male (A1, M3)
   | Cerebras)  | 1 nel file vecchio, | ("for model    | (scelta        |              |
   |            | 0 ora) (B4)         | builds", B5)   | dichiarata)    |              |
```
- **Ombra "valore vuoto o n":** gestita bene, `n` non conta come 1 (conta.py r.4-5). Ma la tabella §2 mette `n` dove il CSV ha `0` (Positron, UVM: B3).
- **Ombra "fonte tolta":** dichiarata (Positron "tolta il 24/04/2026", Cerebras "tolto il 15/03/2025"). Va bene.

**M4 (MEDIO). Tre celle del CSV a 1 senza fonte nelle note, che gonfiano due totali e due idee.**
- Prova: `calcoli/aziende.csv`: Lightmatter `memoria_impilata_o_hbm=1`, CelestialAI `memoria_impilata_o_hbm=1`, Cerebras `multi_chip=1`. In `FONTI-GREZZE.md` Lightmatter è "Passage M1000 interposer attivo 3D a 8 tile, 114 Tbps ottici" e Celestial AI è "chiplet Photonic Fabric 16 Tbps, impilato 3D sotto/sopra XPU": nessuna memoria impilata né HBM. Per Cerebras le note dicono "WSE-3 ... 900.000 core, 44GB SRAM", un solo wafer, nessun "più chip".
- Effetto: memoria impilata o HBM 7/13 → 5/13 con le sole celle provate; più chip o die 8/13 → 7/13; I5 dice "8 aziende su 13" (r.352) e mette Cerebras fra i "Per chi" (r.354).
- Correzione: trovare la frase della fonte o mettere `n`, e rilanciare i due programmi.

**M5 (MEDIO). Stesso oggetto contato in due modi: la matrice sistolica.**
- Prova: Etched ha `tile_ripetute=1` per "matrice sistolica" (brevetto, r.130-131); Positron ha `tile_ripetute=0` con "una matrice sistolica 512×512" (r.190) e la scheda dice "un solo blocco grande, non tile ripetute" (r.196). Ma I1 usa proprio la maglia di PE di Gemmini 8×8 come esempio di tile ripetute (r.297).
- Effetto: tile ripetute 7/13 → 8/13 con lo stesso criterio; Positron entra in I1.
- Correzione: un criterio scritto ("matrice di PE uguali = tile ripetute") applicato a tutte.

**Esito sezione 4:** 2 ombre mappate, 2 rilievi (M4, M5) più B3, B4, B5 sotto.

### Sezione 5: Qualità (coerenza interna del documento)

**M3 (MEDIO). Il "71,9 volte" usa una velocità del flusso FPGA, attribuita a Palladium Z2 nel flusso ASIC.**
- Dove: r.39-40 ("600-2.000 kHz riportati per Palladium Z2") e r.107-108.
- Prova (WebFetch del PDF DVCon India 2024): tabella I: "FPGA: 24 hours compile time, 2000 KHz"; "ASIC: 18 hours compile time, 600 KHz". Tabella IV, flusso ASIC: SoC1 1.100 e 1.400, SoC2 780 e 1.050. Il documento scrive "1.100-1.400 kHz (tabella IV)" e lascia fuori 780 e 1.050.
- Conto: nel flusso ASIC la velocità va da 600 a 1.400 kHz, cioè 21,6-50,4 volte il nostro traguardo (`1400/27,8 = 50,4`), non 71,9. Il 2.000 kHz va con 24 h di compilazione, non con 8-18 h: con 24 h e 2.000 kHz N* = 2,435e9 cicli (più alto, a nostro favore). Il conto N* quindi non peggiora; cambia il titolo.
- Correzione: "21,6-50,4 volte (flusso ASIC, 600-1.400 kHz); 71,9 volte nel flusso FPGA con 24 h di compilazione".

**M2 (MEDIO). "Sul tempo dalla modifica al risultato possiamo vincere noi" usa una compilazione che non è nostra.**
- Dove: r.41-44; il limite (d) è scritto solo in §3 (r.116-118).
- Prova: 26 s - 40 min è Parendi su IPU, "su tutti i benchmark di Parendi (minimo e massimo, non lo stesso SoC)" (`docs/memos/rtl-fpga-verifica-14-12.md:170`). Il nostro piano prevede per il SoC grande "r7i.8xlarge (60 h) ... questa macchina ha 15 GB, ne servono 256" (`PIANO-v4.md:411`), e il piano v3 scrive che la "compilazione in minuti" è un "vantaggio da dimostrare in fase 4" (`PIANO-v3.md:40`).
- Conto della sensibilità (programma a riga di comando, stessa formula di `conta.py`): con l'emulatore a 8 h e 600 kHz, N* = 7,35e8 se compiliamo in 1 h, 4,20e8 in 4 h, **0 in 8 h**. La frase di §1 regge solo se la nostra compilazione resta molto sotto le 8 h. In più Cadence dichiara "compiles in under 8 hours" per Z2/Z3 (fonte nel Panorama): il caso dell'emulatore a 8 h è quello normale, non il migliore.
- Non è un motivo per togliere l'idea del "posto in mezzo": la coda (Etched: 16 unità per 40 sviluppatori) e il costo restano a nostro favore e non sono contati. Correzione: in §1 scrivere "se la nostra compilazione resta sotto circa 1 h (da misurare in fase 4)" e mettere il limite (d) accanto al numero.

**Esito sezione 5:** 2 rilievi (M2, M3) più B1, B2, B12.

### Sezione 6: Prove (le idee della §5 sono provabili come scritte?)

| Idea | Tipo di prova | Prova che fallirebbe se sbagliata | Problema |
| --- | --- | --- | --- |
| I1 | misura su Rocket N e Gemmini | sì (VCPL tile ≤ +5%) | criterio "più che lineare" sbagliato (M6) |
| I2 | knock-out su N core | sì (stato uguale ogni ciclo) | serve un programma solo per l'hart 0 (B9) |
| I3 | Gemmini WS/OS | sì | **non parte** su Gemmini piccolo (M7) |
| I4 | ROM 64 KB in due modi, confronto con Verilator | sì | "cosa non fanno gli altri" debole (M9) |
| I5 | due Rocket, KaHyPar contro divisione fissa | sì | interfaccia stretta costruita da noi (M8); `fissa` c'è già (B7) |
| I6 | guasto in un PE, fotografie e ricerca a metà | sì (≥ 5 volte) | debug B già fatto (B8) |
| I7 | SMC di Tenstorrent contro Verilator | sì (uguale a ogni ciclo) | ok; dettaglio UVM (B10) |

**M6 (MEDIO). Il criterio di I1 rifiuta proprio il caso in cui l'idea funziona.**
- Dove: r.300-301: "l'idea vale se il tempo di compilazione di oggi cresce più che linearmente con N (allora la copia fa risparmiare)".
- Prova (ragionamento con i numeri): se la compilazione di oggi cresce **linearmente**, con N = 8 costa 8 volte una tile; compilando una tile e copiandola costa circa 1 volta. Il risparmio è già circa 8 volte. Il criterio scritto lo direbbe "non vale".
- Correzione: "vale se il tempo di oggi a N = 8 è almeno k volte quello a N = 1" (k scelto prima, per esempio 3), più la condizione sul VCPL che c'è già.

**M7 (MEDIO). I3 non può partire come scritta, e le sue ore nel totale sono quelle del caso che non c'è.**
- Prova: `docs/rtl-fpga/gemmini/PIANO-GEMMINI.md:18`: "Gemmini piccolo (8 × 8, **solo WS**, 64 KB e 32 KB)". La scelta WS/OS non esiste in quel circuito: è certo, non un "rischio" (r.333). Lo stesso file, r.27: "NON verificato: ... Gemmini di serie nel convertitore".
- Effetto: I3 costa 8-14 h (4-6 + 4-8 del documento stesso), o va fatta col piano B (registro di Rocket). Il totale 34-58 h conta 4-6.
- Correzione: partire dal piano B, o contare 8-14 h.

**M8 (MEDIO). I5: "fra due die passano pochi fili" è contraddetto da un numero del documento, e la prova lo dà vero per costruzione.**
- Prova del numero: `FONTI-GREZZE.md`, Positron: "16 Tbps chip-chip" e "systolic 512x512 a 2 GHz". Conto: 16e12 / 2e9 = **8.000 bit per ciclo** del chip fra due chip. Non è "pochi bit".
- Prova del metodo: r.359-361: "due Rocket ... collegati da un'interfaccia stretta nota". Se l'interfaccia la scegliamo stretta noi, (b) vince per costruzione: la prova non dice niente sui chip veri.
- Correzione: misurare anche un confine largo (per esempio due Rocket con il bus di memoria condiviso, o il confine AXI dell'Harness di Tenstorrent), e scrivere il numero di bit del confine prima della prova.

**M9 (MEDIO). I4: "cosa non fanno gli altri" non regge per Verilator.**
- Dove: r.339-342: una ROM in tabella costante "diventa logica" e "cambiare modello vuol dire ricompilare"; con la memoria caricata "un modello nuovo è un file di dati".
- Prova: Verilator supporta `$readmemh` e `$readmemb` (manuale Verilator, pagina "languages", WebFetch 17/12: "`$readmemb` and `$readmemh` are supported"). Sono compiti di sistema dentro un blocco `initial`, cioè si eseguono quando parte la simulazione (IEEE 1800-2017 §21.4): cambiare il file non chiede di ricompilare. Quindi Verilator fa già "un modello nuovo è un file di dati".
- La prova sul nostro motore resta utile (misura il nostro convertitore), ma come controllo interno, non come vantaggio.
- Correzione: "Verilator lo fa già con `$readmemh`; la prova controlla che anche noi non perdiamo velocità".

Prove per una notte tranquilla (per tutte le idee): ogni prova confronta con Verilator ciclo per ciclo (già scritto). Prova ostile: I5 con un confine largo (M8). Prova del caos: I2 con le interruzioni accese (già nel piano B).

**Esito sezione 6:** schema fatto, 4 rilievi (M6-M9) più B7-B10.

### Sezione 7: Prestazioni
Il documento non aggiunge codice. I numeri di velocità sono quelli di M2 e M3. Le prove I1 e I5 girano sul compilatore di oggi: I1 con Rocket a 8 core e Gemmini (83.694 operazioni, `PIANO-GEMMINI.md:23`) entra nella macchina; non l'ho provato. Nessun rilievo nuovo.

### Sezione 8: Osservabilità
Per un documento: si vede da dove viene ogni numero? Sì per i conti (programma e awk, `diff` vuoto). No per le celle del CSV (nessuna colonna fonte: M4). Nessun rilievo nuovo oltre a M4.

### Sezione 9: Uscita verso Mirko
- Il documento passa a Mirko con una scelta (§6 punto 1). Con A1 la scelta poggia su un numero sbagliato.
- Ritorno indietro: il documento non cambia niente nel repo, si corregge con un nuovo giro.
- Nessun rilievo nuovo.

### Sezione 10: Traiettoria
- Debito: il CSV senza colonna fonte (M4) e la differenza col file vecchio su Olix (B4) diventano dati sbagliati copiati da altri documenti.
- Reversibilità: 5/5 (è un documento).
- Fra 12 mesi: chiaro per un nuovo lettore se si aggiunge la riga sul campione (M1).

### Sezione 11: Design e interfaccia
SKIPPED (no UI scope).

---

## Rilievi BASSI (con prova)

- **B1.** "cioè sotto circa 7-19 ore di corsa nostra" (r.43) non è nel programma: `conta.py` stampa solo N*. Il conto è giusto (7,44e8 / 27.800 / 3.600 = 7,4 h; 1,888e9 → 18,9 h, rifatto a riga di comando), ma CLAUDE.md vuole ogni conto in un programma salvato e rifatto.
- **B2.** Conteggi deboli non tutti dichiarati: UVM 12/13 conta anche Enfabrica "UVM e C/C++ preferiti" (`FONTI-GREZZE.md`, Enfabrica), oltre a Groq e Fractile: con UVM richiesto davvero sono 9/13. La nota di r.80-82 ("Senza questi due casi deboli: emulatore 10/13") mescola i casi di UVM e quello di emulatore. In §1 punto 1 "12/13 emulatore o FPGA" conta Taalas "potentially": senza, 11/13.
- **B3.** Positron UVM: tabella §2 r.67 "n", CSV `0` (`calcoli/aziende.csv`, riga Positron, colonna 7). Le due legende sono diverse ("0 = non lo nomina", "n = non trovato").
- **B4.** Il file vecchio `lab/rtl-fpga/testbench-clienti/aziende.csv` ha Olix `emulazione=1`; il nuovo ha `emulatore=0` (confronto con un programma: `DIVERSO Olix emulazione vecchio 1 nuovo 0`). La pagina di Olix oggi dà ragione al nuovo (A1, prova 2). Il documento dice di aver riletto le 7 aziende (r.18-19) ma non scrive la correzione: il file vecchio resta sbagliato.
- **B5.** "32 'for model builds'" (r.94) è tra virgolette ma non è la frase della fonte. Synopsys (WebFetch): "16 connected to the ZeBu runtime environment and 32 supporting model build".
- **B6.** WaferSim (r.221-222) è riportato senza il limite scritto nel memo citato: "tutti i risultati vengono dal simulatore del WSE-2, non da hardware vero" (`docs/memos/rtl-fpga-verifica-14-12.md:57`); l'articolo, sez. IV-A: "all WSE results are collected from the SDK's cycle-accurate fabric simulator".
- **B7.** I5, r.363-364: "dipende da come `dividi_fpga` accetta una divisione data; se non la accetta, +3-5 h". La accetta già: `lab/rtl-fpga/fase2/compilatore/dividi_fpga.py:58` `def dividi_fpga(g, F, ..., fissa=None)`, r.60 "fissa: {chiave del pozzo: FPGA}", r.184-185 `if fissa is not None: d.metodo = 'fissa'`. Le 3-5 h di riserva non servono.
- **B8.** I6, r.372-374: "il debug a fotografia è già proposto". È già fatto e misurato: `lab/rtl-fpga/fase2/debug/debug_b.py` e `lab/rtl-fpga/fase2/risultati/debug-b.txt` ("T10 parte B: fotografie periodiche (B1) e rigioco in Verilator ... MISURATO"). Le ore di I6 si possono abbassare riusandolo.
- **B9.** I2, r.314 e r.319: "Rocket a N core con il programma che gira solo sull'hart 0 ... programmi già scritti". La configurazione che c'è fa girare a tutti i core lo stesso programma: `FnxRocket.scala:44-45` "tutti i core lo eseguono con la stessa pila". Serve un programma nuovo per fermare gli altri hart.
- **B10.** I7, r.179: "con SV-UVM solo su VCS". Il file `smc_sim_cfg.toml` (WebFetch del file grezzo su GitHub) dice che SV-UVM gira con `--framework uvm` "on VCS or Verilator". Il resto della citazione (`default_framework = "cocotb"`, `default_tool = "verilator"`, strumenti VCS, Verilator, Xcelium, sostituto `prim_sync3`) è confermato.
- **B11.** I5, r.357-358: "il rischio più grande del piano: lo scambio fra le 8 FPGA". Il piano dice altro: `PIANO-v4.md:178` "La quota F2 è il rischio più grosso"; `HANDOFF.md` §3: "Il punto aperto più grande è la comunicazione tra le 8 FPGA". Meglio "il rischio tecnico più grande".
- **B12.** §6 punto 2 (r.414): "I1 passo 1 (8-14 h)". 8-14 h è I1 intera; il passo 1 da solo è 2 + 3-5 = 5-7 h (r.302-303).

Cose controllate e giuste (nessun rilievo): i due programmi rilanciati danno gli stessi file (`diff` vuoto, `PY_SAME`, `AWK_SAME`); N* e le volte tornano; il totale 34-58 h torna; Synopsys su Etched (16 ZeBu, 48 server, 6→2 minuti, 40 sviluppatori, più di 30 corse all'ora) confermato; la frase di Fractile "Cocotb (used for all our testbench collateral), Verilator, Icarus Verilog" confermata; Samsung 8-18 h nel flusso ASIC confermato; i 10 percorsi del repo esistono; i numeri del knock-out (16%, 1,19, 1,095), di STIMA.md (42-67 h, U6), di FNX-IR (un solo clock) e di WaferSim (11,2 e 29,4, come copie dentro un solo design) sono quelli dei file. Le etichette ci sono quasi ovunque; dove mancano vale la regola scritta a r.123 ("Numeri DICHIARATI dall'azienda salvo dove scritto").

---

## Chiusura

### Revisore esterno (Outside Voice)
- Preflight: `codex_reviews` non impostato (non disabilitato); `codex` non installato → `CODEX_MODE: not_installed` → riserva nativa.
- Riserva nativa: chiede l'agente `Plan`, `TaskStop` e un timer in background. In questa sessione (un sotto-agente) non ho lo strumento per lanciare agenti.
- **Outside voice unavailable: strumento Agent/Plan non disponibile in questa sessione. Fix: lanciare il revisore esterno dalla sessione principale. Continuing to planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)**
- Per CLAUDE.md ("gstack e revisore esterno") il giro **non è finito** finché un'altra istanza di Claude, con solo i file e la domanda, non ha fatto la sua revisione. Lo deve lanciare la sessione principale.
- Campi del log (non salvato): `{"skill":"codex-plan-review","status":"unavailable","source":"none","outside_status":"unavailable","unavailable_reason":"Agent/Plan non disponibile nel sotto-agente","phase":"plan-review","commit":"16f3b8f6"}`.

### TODO rimasti
Nessuno: in HOLD SCOPE i rilievi sono correzioni dentro il perimetro, non lavori da rinviare.

### Registro delle decisioni

| ID e padrone | Contratto e prova | Attuale | Proposto | Stato | Approvazione e perimetro |
| --- | --- | --- | --- | --- | --- |
| D-MODE (richiesta) | modalità della skill | HOLD SCOPE | - | approvato | scelta esplicita nella richiesta |
| D-OH (preambolo) | offerta `/office-hours` | - | B saltare | approvato | deciso da Claude, da rivedere |
| D-LEARN (preambolo) | apprendimenti fra progetti | unset | A attivare | approvato, non scritto | deciso da Claude, da rivedere; config non toccata |
| A1 (autore di ANALISI) | §1 punto 2 e §6 punto 1 | "12 su 13 hanno l'emulatore" | 11/13 annunci, 8/13 per nome, possesso solo Etched; Olix accanto a Fractile | approvato da applicare | deciso da Claude, da rivedere; solo testo di ANALISI |
| M1-M9, B1-B12 (autore di ANALISI) | rilievi sopra | testo attuale | correzioni scritte sotto ogni rilievo | approvato da applicare | deciso da Claude, da rivedere; una correzione per rilievo, niente altro |

Approval readiness: PASS (righe D-MODE, D-OH, D-LEARN, A1, M1-M9, B1-B12; riferimenti: richiesta della sessione principale e regola "deciso da Claude, da rivedere").

---

## Uscite richieste

### Fatti della revisione
Modalità HOLD SCOPE; 22 rilievi (0 critici, 1 alto, 9 medi, 12 bassi); revisore esterno non disponibile; stato `issues_open` (A1 aperto finché non corretto; 4 GAP nella mappa degli errori).

### Righe REALITY
Vedi passo 0B (7 righe). Controllo `PLAN_REALITY` nella sezione "Controllo finale".

### Fuori perimetro
- Rinviato: niente.
- Scartato: aziende nuove e idee nuove (HOLD SCOPE); la stima del tempo di compilazione dell'emulatore sui blocchi (nessuna fonte pubblica trovata: va scritta come non trovata, vedi M2).

### Cosa esiste già
`dividi_fpga(..., fissa=...)` (I5), `debug_b.py` con fotografie e rigioco misurati (I6), `FnxMultiProvaConfig` (I1, I2), Gemmini piccolo convertito (I1, I6), knock-out del test 3 (I2), stima cocotb G0-K2 (I7), file vecchio delle 19 aziende (per M1).

### Distanza dallo stato ideale
Il documento porta il cliente "in mezzo" sul tavolo, con fonti. Mancano: un campione del cliente del piano (M1), un numero nostro di compilazione (M2, arriva in fase 4), e una prova su RTL vero di un'azienda (I7, che è proposta).

### Registro errori e rimedi (capacità)

| Capacità | Come fallisce | Effetto per Mirko | Protezione oggi | Chi deve verificare |
| --- | --- | --- | --- | --- |
| Celle del CSV | 1 senza fonte | totali gonfiati (M4, M5) | nessuna | autore: colonna `fonte` |
| Testo di §1 e §6 | numero diverso dal conto | scelta su un dato sbagliato (A1) | nessuna | autore: controllo testo/risultato |
| Numeri dei venditori | flusso sbagliato | titolo gonfiato (M3) | citazione della tabella | autore |
| Confronto di compilazione | numero di Parendi come nostro | vantaggio non provato (M2) | limite (d) in §3 | fase 4 (misura) |
| Prove I1-I7 | criterio o prova non validi | ore spese senza risposta (M6-M8) | piani B | autore prima del sì |

### Registro dei modi di fallire

```
  CAPACITÀ           | MODO DI FALLIRE          | PRESO? | PROVA? | COSA VEDE MIRKO    | SCRITTO?
  -------------------|--------------------------|--------|--------|--------------------|---------
  CSV                | cella senza fonte        | N      | N      | Silenzio           | N   <- CRITICAL GAP
  testo §1/§6        | numero diverso dal conto | N      | N      | Silenzio           | N   <- CRITICAL GAP
  velocità emulatore | flusso sbagliato         | N      | N      | numero più alto    | in parte
  compilazione       | numero non nostro        | in parte| N     | limite in §3       | sì (§3)
  I3                 | prova non fattibile      | in parte| N     | "rischio"          | sì
  I1, I5             | criterio sbagliato       | N      | N      | Silenzio           | N   <- CRITICAL GAP
```
3 righe "CRITICAL GAP" nel senso della skill (non preso, non provato, silenzioso). Sono gap del metodo del documento, non errori CRITICI provati: i rilievi provati che ne nascono hanno il voto sopra (A1, M4-M8).

### Decisioni di espansione
Nessuna (HOLD SCOPE).

### Diagrammi
1. Architettura del ragionamento (sezione 1). 2. Flusso dei dati con le ombre (sezione 4). 3. Macchina a stati: non si applica (nessun oggetto con stato). 4. Flusso degli errori (tabella sezione 2). 5. Sequenza di rilascio: non si applica. 6. Ritorno indietro: non si applica (documento).

### Diagrammi vecchi
ANALISI.md non ha diagrammi ASCII. Nessun diagramma vecchio.

## Implementation Tasks

Precedenti: `gstack-tasks prior --phase ceo-review` → `PRIOR_TASKS: none`. File JSONL dei compiti: **non salvato** (la richiesta vieta di toccare altri file; il percorso `.gstack/tmp/` nel repo non è nel perimetro).

- [ ] **T1 (P1, persona: ~1 h / CC: ~15 min)** — ANALISI §1 e §6 — correggere "hanno ZeBu o Palladium" e "12 su 13 hanno l'emulatore"
  - Da: Sezione 1 — A1
  - File: `docs/rtl-fpga/aziende-ai/ANALISI.md`
  - Verifica: ogni numero di §1 e §6 si ritrova in `calcoli/risultato_conta.txt` (grep)
- [ ] **T2 (P1, persona: ~1 h / CC: ~15 min)** — ANALISI §1 — riga sul campione e su Olix
  - Da: Sezione 1 — M1
  - File: `ANALISI.md`
  - Verifica: rilettura del revisore esterno
- [ ] **T3 (P2, persona: ~2 h / CC: ~20 min)** — CSV — colonna `fonte`; celle Lightmatter, Celestial AI, Cerebras; criterio della matrice sistolica; Positron UVM
  - Da: Sezione 4 — M4, M5, B3
  - File: `calcoli/aziende.csv`, `calcoli/risultato_conta*.txt`, `ANALISI.md`
  - Verifica: `python3 -I calcoli/conta.py calcoli/aziende.csv` e `awk -f calcoli/conta.awk calcoli/aziende.csv` uguali ai file salvati
- [ ] **T4 (P2, persona: ~1 h / CC: ~15 min)** — §1 punto 3 e §3 — 21,6-50,4 volte nel flusso ASIC; tabella IV 780-1.400 kHz; condizione sulla nostra compilazione; ore di corsa nel programma
  - Da: Sezione 5 — M2, M3, B1
  - File: `ANALISI.md`, `calcoli/conta.py`, `calcoli/conta.awk`
  - Verifica: i due programmi stampano le ore di corsa e la sensibilità; `diff` fra le due uscite
- [ ] **T5 (P2, persona: ~2 h / CC: ~20 min)** — §5 — criterio di I1, I3 dal piano B, confine largo in I5, frase di I4, `fissa`, debug B, programma solo hart 0, ore totali
  - Da: Sezione 6 — M6, M7, M8, M9, B7, B8, B9, B12
  - File: `ANALISI.md`
  - Verifica: rilettura del revisore esterno
- [ ] **T6 (P3, persona: ~30 min / CC: ~10 min)** — bassi di testo e citazioni
  - Da: B2, B4, B5, B6, B10, B11
  - File: `ANALISI.md` (B4 tocca anche `lab/rtl-fpga/testbench-clienti/aziende.csv`, con il sì di chi ne è padrone)
  - Verifica: citazioni uguali alle fonti

_No new tasks from Section 3, 7, 8, 9, 10._

### Riepilogo finale

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | doc non tracciato; conti rilanciati uguali; |
  |                      | 10 percorsi del repo esistono               |
  | Step 0               | HOLD SCOPE esplicito; premesse P1, P2 false |
  | Section 1  (Arch)    | 2 issues found (A1, M1)                     |
  | Section 2  (Errors)  | 7 error paths mapped, 4 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 2 edge cases mapped, 2 unhandled (M4, M5)   |
  | Section 5  (Quality) | 2 issues found (M2, M3)                     |
  | Section 6  (Tests)   | Diagram produced, 4 gaps (M6-M9)            |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 1 gap found (= M4)                          |
  | Section 9  (Deploy)  | 0 risks flagged                             |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 2           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 5 rows, 2 CRITICAL GAPS                     |
  | Failure modes        | 6 total, 3 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex not_installed; nativo unavailable     |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (architettura, flusso dati, errori)       |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 1 (revisore esterno mancante)               |
  | Reality rows         | 7/7 rows, 0 unverified                      |
  +====================================================================+
```

### Decisioni non risolte
Nessuna domanda è rimasta senza risposta: ai punti di decisione ho scelto la raccomandazione ("deciso da Claude, da rivedere"). Resta aperto il revisore esterno (non è una decisione, è un passo mancante).

### Log, apprendimenti, telemetria (non salvati)
- `gstack-review-log` (non salvato): `{"skill":"plan-ceo-review","timestamp":"2026-12-17T14:05:00Z","status":"issues_open","unresolved":0,"critical_gaps":3,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"16f3b8f6"}`.
- `gstack-decision-log` (non salvato): `{"decision":"CEO review (HOLD_SCOPE): held scope","rationale":"ISSUES OPEN: 1 alto, 9 medi, 12 bassi; revisore esterno mancante","scope":"branch","source":"skill","confidence":8}`.
- Apprendimento proposto (non salvato): tipo `pitfall`, chiave `csv-senza-colonna-fonte`: "nelle analisi con tabella 1/0/n, una colonna con la frase della fonte evita celle a 1 senza prova; il programma conta giusto ma non vede l'errore di lettura" (confidenza 8, observed, file `docs/rtl-fpga/aziende-ai/calcoli/aziende.csv`).
- Brain write-back: saltato (`BRAIN_CALIBRATION_WRITEBACK` non impostato). Aggiornamento della cache: non eseguito (brain non raggiungibile). Telemetria: `TELEMETRY: off`.

### Prossimo passo (catena delle revisioni)
`skip_eng_review` è `false`. Opzioni installate: `/plan-eng-review`; `/plan-design-review` non serve (nessuna interfaccia). Con meno di 2 opzioni utili non si fa la domanda. Per le regole di CLAUDE.md il passo dopo è: **revisore esterno** (istanza di Claude nuova, solo file e domanda), poi le correzioni T1-T6, poi un nuovo giro.

### Controllo finale
`gstack-plan-reality check --phase ceo` su questo file, rilanciato dopo il salvataggio:

PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=0 verdict=complete (primo controllo: 6/7, manca pr-count; riga riparata e controllo rilanciato)

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 (non salvato nel log) | ISSUES OPEN | mode: HOLD_SCOPE, 3 critical gaps; rilievi: 0 CRITICO, 1 ALTO, 9 MEDIO, 12 BASSO |
| Outside Review | codex (not_installed) → nativo | Independent 2nd opinion | 1 | unavailable | strumento Agent/Plan non disponibile nel sotto-agente; no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | non serve (nessuna interfaccia) |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non installato; riserva nativa non disponibile (manca lo strumento per lanciare agenti); 0 rilievi esterni, nessuna revisione esterna completata.
- **VERDICT:** nessuna revisione CLEAR. CEO Review: ISSUES OPEN (A1 alto da correggere). eng review required. Per CLAUDE.md serve ancora il revisore esterno.

**UNRESOLVED DECISIONS:**
- Revisore esterno non eseguito: va lanciato dalla sessione principale (istanza di Claude nuova, solo file e domanda) prima di considerare finito il giro.
