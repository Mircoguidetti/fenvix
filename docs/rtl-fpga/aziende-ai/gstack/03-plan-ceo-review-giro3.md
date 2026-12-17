# Revisione gstack `plan-ceo-review`, giro 3, di `ANALISI.md` (aziende di chip per l'IA)

- **Skill:** gstack `plan-ceo-review` (SKILL.md v1.0.0; `sections/preamble.md`, `sections/review-sections.md` letto per intero, `sections/checklist.md`, `sections/manifest.json`), seguita a mano.
- **Versione di gstack:** 1.112.1.0 (`/root/.claude/skills/gstack/VERSION`; commit `2f35fe3fa`, albero pulito).
- **Avvio:** Thu Dec 17 14:10:11 UTC 2026 (`date -u`).
- **Modalità:** HOLD SCOPE (scelta esplicita nella richiesta). Profondità: strategia e verifica dei dati (è un'analisi, non un piano di codice).
- **Documento rivisto:** `docs/rtl-fpga/aziende-ai/ANALISI.md` al commit `9ba04e41` ("correzioni del giro 2"), con `FONTI-GREZZE.md`, `calcoli/`, `gstack/01-...`, `gstack/02-...`, `gstack/revisore-esterno.md`.
- **File toccati:** solo questo file nuovo. Nessun file esistente modificato. Il programma nuovo di questo giro è scritto qui sotto (sezione 1) ed è stato fatto girare da `/tmp/giro3/prog/`.
- **Ai punti di decisione** ho scelto la raccomandazione, segnata "deciso da Claude, da rivedere" (eccezione motivata: telemetria, sotto).

## Riepilogo dei rilievi

| Voto | Quanti | Codici |
| --- | --- | --- |
| CRITICO | 0 | - |
| ALTO | 2 | A1, A2 |
| MEDIO | 2 | M1, M2 |
| BASSO | 7 | B1-B7 |

In breve:
- **A1 (ALTO):** il posto "in mezzo" ha anche un limite **in basso**, contro il simulatore, che il documento non calcola. Il nostro compilatore è più lento di Verilator (2.202-2.711 s contro 755 s sullo stesso Rocket a 64 core, MISURATO nel repo): per battere Verilator la nostra corsa deve durare almeno (differenza di compilazione)/(r − 1). Alla soglia scritta nel documento ("da circa 3-4 core Rocket in su", r = 0,96-1,08) servono corse di 5-6,8 h o non si vince mai, mentre contro l'emulatore si vince sotto 7,4-18,2 h: la finestra è vuota o quasi. Sono proprio i "test corti" che il documento promette.
- **A2 (ALTO):** per i clienti "in mezzo" il documento usa la velocità di 27,8 kHz (3× Verilator), ma il repo stesso stima che con il loro banco (UVM richiesto da 9 su 13) si scende a 1,4-2,1× (UVM) e 1,25-2,3× (cocotb) (`testbench-clienti/STIMA.md` punto 4, `PIANO-v4.md` r.380 e 484), e che UVM aspetta la fase 5b e il lavoro sui più clock, che non ha padrone. Con 1,4× la corsa minima per battere Verilator è 1,0-1,4 h. La condizione posta a Mirco (§6 punto 1) non lo dice.
- **M1-M2, B1-B7:** fonti chiave assenti da `FONTI-GREZZE.md` (Samsung, TNW, Antmicro); il rapporto di Parendi applicato al nostro motore con l'etichetta RIPORTATO; dettagli.
- **Correzioni dei giri 1 e 2:** tutte fatte davvero, tranne un residuo di B8 del giro 2 (rete fra le tile in I1, qui B4). Tabella sotto.
- **Conti rilanciati:** tutti uguali ai file salvati e al testo.

---

## Preambolo (cosa è successo con gli script)

- `gstack-skill-start` ha girato: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, `BRANCH: claude/agenti`, `SESSION_ID: 538-1797516634-bd643a44`, `QUESTION_TUNING: false`.
- Blocco "telemetry-prompt" (stesso SESSION_ID): raccomandazione della skill "A, attivare". **Non attivata, configurazione non toccata** (deciso da Claude, da rivedere): mandare dati fuori è un consenso che può dare solo Mirco (CLAUDE.md, Autorizzazione punto 2), e la richiesta vieta di cambiare file esistenti. Non ho fatto `touch` di `.telemetry-prompted`.
- Controllo del documento di progetto (`gstack-design-doc-find Mircoguidetti-fenvix claude-agenti`): uscita vuota, nessun documento. Offerta di `/office-hours`: **B, saltare** (deciso da Claude, da rivedere: revisione di un documento già scritto, giro 3).
- Apprendimenti: `cross_project_learnings` non impostato; raccomandata A; **deciso da Claude, da rivedere: A, ma la configurazione non l'ho scritta** (file esistenti vietati). `gstack-learnings-search --limit 10`: nessun risultato.
- Contesto "brain": nessuna cache (come nei giri 1-2).
- `gstack-decision-search --scope branch --recent 50`: vuoto. `gstack-review-read`: `NO_REVIEWS`. `gstack-tasks prior --phase ceo-review`: `PRIOR_TASKS: none`. Nessun `TODOS.md`.
- Ricerca web: `aside` non installato (`NEEDS_ASIDE`); ho usato WebSearch e WebFetch, solo lettura, senza nomi del progetto: articolo Samsung (DVCon India 2024), TNW su Etched, Marvell su Celestial AI, Antmicro e la guida di Verilator.
- Variabili d'ambiente: non lette (come chiesto). Il preflight della voce esterna legge variabili: non l'ho fatto girare; ho usato `command -v codex` (assente) e `gstack-config get --stored codex_reviews` (vuoto, rc 0).
- Log, telemetria, metriche, task JSONL: **non scritti, non salvati** (file esistenti vietati); i campi sono in fondo.

## Controllo del sistema (prima del passo 0)

- `git log`: ultimo commit `9ba04e41` (correzioni del giro 2), uguale a `origin/claude/agenti`. `git status`: pulito (`---DIRTY--- false`). Nessuno stash.
- Letti: `CLAUDE.md`, `PIANO-v4.md` §2, fase 4 (r.405-413), fase 5 (r.442-501), `HANDOFF.md` §3, `testbench-clienti/STIMA.md` r.1-50, i file citati dal documento (sezione 5).
- Nessuna interfaccia utente: sezione 11 `SKIPPED (no UI scope)`.
- Retrospettiva: in tre giri il problema che torna è lo stesso tipo: **un numero o una condizione presa da una sola parte** (giro 1: compilazione di Parendi; giro 2: 60 h di budget e manca la soglia di taglia; giro 3: manca il simulatore come concorrente sui test corti e manca il banco del cliente). La conclusione "in mezzo" viene corretta pezzo per pezzo ma non è mai stata messa a confronto con tutti e due i concorrenti insieme.

### Conti rilanciati (richiesti)

```
cd docs/rtl-fpga/aziende-ai/calcoli
python3 -I conta.py aziende.csv   > /tmp/giro3/c1.txt  -> rc=0
awk -f conta.awk aziende.csv      > /tmp/giro3/c2.txt  -> rc=0
python3 -I ore.py                 > /tmp/giro3/o1.txt  -> rc=0
awk -f ore.awk ore.dati           > /tmp/giro3/o2.txt  -> rc=0
(dalla radice) awk -F, -f docs/rtl-fpga/aziende-ai/calcoli/parendi.awk lab/rtl-fpga/dati/parendi_tab3.csv > /tmp/giro3/p.txt -> rc=0
diff con risultato_conta.txt, risultato_conta_awk.txt, risultato_ore.txt, risultato_ore_awk.txt, risultato_parendi_awk.txt -> tutti uguali
```

Confronto con il testo (tutto uguale):
- Tabella §2 e totali: tile 8, HBM 5, più chip 8, UVM 12, UVM richiesto 9, cocotb 3, Verilator 2, simulatore commerciale 3, emulatore 11, ZeBu/Palladium 8, emulatore o FPGA 12, RISC-V 1, indipendenti 10. Ogni cella della tabella §2 confrontata con `aziende.csv`, riga per riga: uguali.
- 21,6 / 28,1 / 50,4 / 71,9 volte; N* con Parendi 0,75-1,89 miliardi (7,488e8-1,888e9); con il Rocket a 64 core 0,74-1,83 miliardi (7,400e8-1,825e9), 7,4-18,2 h; a 8 h 0-1,05 miliardi (solo coppie Palladium).
- Parendi / miglior Verilator: sr2 0,52, lr2 0,49, lr3 0,96, sr3 1,08, lr10 4,13: uguali a §1 punto 2.
- Ore: 35-62 in tutti e due i modi; somma delle voci di §6 punto 2 rifatta a mano: 1+5+5+3+5+4+4+8 = 35, 2+7+8+7+10+6+7+15 = 62.
- Conti nel testo fuori dai programmi, rifatti: 2.004/107 = 18,7; 2.359/107 = 22,0; 16 Tbps / 2 GHz = 8.000 bit per ciclo; 54+144+2.004 = 2.202 s = 0,61 h; 54+298+2.359 = 2.711 s = 0,75 h. Giusti (vedi B7 sulla regola).

---

## Controllo dei rilievi dei giri 1 e 2 (uno per uno)

| Rilievo | Cosa chiedeva | Stato al giro 3 | Prova |
| --- | --- | --- | --- |
| G1 A1 | 11/13 emulatore, Olix | corretto | §1 punto 1; `risultato_conta.txt` |
| G1 M1 | campione diverso dal cliente del piano | corretto | §1 punto 2 (5 su 19 di STIMA.md, verificato a STIMA.md r.22) |
| G1 M2 | compilazione di Parendi non nostra | corretto | §1 punto 3 usa la misura nostra; §3 (d) |
| G1 M3 | 71,9 è il flusso FPGA | corretto | §1 punti 3 e 6, §3 |
| G1 M4 | celle CSV senza fonte | corretto (CSV e lista I5) | `multi_chip` = lista I5 |
| G1 M5 | matrice sistolica contata in due modi | corretto | §2, §4.5, I1 |
| G1 M6 | criterio di I1 | corretto ("almeno 4 volte") | §5 I1 |
| G1 M7 | I3 non parte su Gemmini piccolo | corretto | §5 I3; `PIANO-GEMMINI.md:18` "solo WS" |
| G1 M8 | I5 bit fra die | corretto | §5 I5 (8.000 bit/ciclo, confine TileLink) |
| G1 M9 | I4 e `$readmemh` | corretto (I4 tolta) | `FNX-IR.md:134`, `converti.py` "non supportato in v0" |
| G1 B1-B12 | dettagli | corretti | B5 citazione Synopsys ora parafrasata; B7 `fissa` (`dividi_fpga.py:58`); B9 programma per l'hart 0 detto in I2; B11 "punto aperto tecnico" (`HANDOFF.md:43`); B12 5-7 h |
| G2 A1 | 60 h erano un budget; usare la misura | corretto | §1 punto 3: 0,61-0,75 h, file citati esistono e dicono quei numeri (`CATENE-MUX.md:25` 2.004 s; `SPOSTA.md:61` 2.359 s; `misura-core-64.txt` 54 s, 144 s, 298,4 s, Verilator 754,9 s); nota sulle 60 h (`PIANO-v4.md:411`, `PIANO.md:117`) |
| G2 A2 | soglia di taglia | **scritta, ma sbagliata nel merito** | vedi A1 di questo giro |
| G2 M1 | I5 "Per chi" | corretto (Groq dentro, Cerebras fuori) | §5 I5 = `multi_chip` |
| G2 M2 | Positron scheda | corretto | §4.5 |
| G2 M3 | secondo modo delle ore | corretto | `ore.awk` + `ore.dati`, uscite uguali |
| G2 M4 | tabella §7 | corretto per i giri 1-2 | §7; ma vedi B4 (residuo non segnato) |
| G2 B1 | 20-70 volte | corretto | §1 punto 6: 21,6-50,4, 71,9 |
| G2 B2 | RNM/AMS solo Lightmatter | corretto | §1 punto 6 |
| G2 B3 | RISC-V: 11 "n", Positron 0, FuriosaAI | corretto | §"NON verificato" |
| G2 B4 | debug B già fatto | corretto, ore di I6 abbassate a 4-7 | `DEBUG-B.md:123` §9 MISURATO |
| G2 B5 | "stessi numeri" | corretto | intestazione |
| G2 B6 | fonte per cella | **tenuto** con motivo (scritto in §7) | accettabile: scelta dichiarata |
| G2 B7 | Etched 800 M$ | corretto e verificato oggi | TNW: "$800m raised across a run of undisclosed rounds" |
| G2 B8 | I1: STIMATO, dati 107 s, rete fra le tile | **a metà**: STIMATO e 107 s ci sono; la rete fra le tile no | vedi B4 |
| G2 B9 | criterio I2 con un numero | corretto (50% a N = 8) | §5 I2 |
| G2 B10 | Groq "to the cycle" | corretto | §4.8 |
| Rev. G1 ALTO 1-2, MEDIO 1-2, BASSI | I4, 2.000 kHz, 12/13, SV-UVM, tab. IV, citazioni | corretti | §5, §1, §3, §4.4; tabella IV verificata oggi sul PDF (12/8 h a 1.100/1.400 kHz, 18/13 h a 780/1.050 kHz) |
| Rev. G2 ALTO | 60 h | corretto | come G2 A1 |
| Rev. G2 MEDIO | I5 Cerebras/Groq; Samsung tutto netlist; secondo modo ore | corretti | §5 I5; §3 ("tutti questi numeri sono di emulazione a livello di porte"); `ore.awk` |
| Rev. G2 BASSO | Positron tile; Palladium Z2 dedotto | corretti | §4.5; §3 ("per deduzione"); frase del PDF: "implemented on the Cadence Palladium Z2 emulator" |

Nuova frase del giro 2 verificata sul PDF: tabella II "42:36:00" (flusso RTL) e "04:57:00" (flusso netlist esplicito) sono **tempi totali di compilazione**: il testo è giusto.

---

## Passo 0

### 0A. La premessa
- **Problema vero:** capire se queste 13 aziende sono clienti, in quale posto ci mettiamo con loro e quali prove a 0 € rendono l'offerta credibile.
- **Risultato voluto:** una scelta per Mirko (§6 punto 1, scrivere anche il posto "in mezzo") e un ordine di prove (§6 punto 2).
- **Costo del non fare niente:** basso per la ricerca; alto se la scelta per Mirko poggia su una finestra che, fatti i conti con tutti e due i concorrenti, è molto più stretta di come è scritta (A1, A2).
- **Risolve il problema o un'ombra?** Dati, tabella, schede, conti: solidi e verificati. La conclusione "in mezzo" guarda un solo concorrente per volta: contro l'emulatore usa il tempo di compilazione, contro Verilator usa solo la velocità. Il cliente "in mezzo" ha tutti e due.

**Tabella delle premesse**

| Premessa | Affermazione | Prova | Esito |
| --- | --- | --- | --- |
| P1 | 11/13 nominano un emulatore | `risultato_conta.txt` | vera |
| P2 | nostra compilazione misurata 0,61-0,75 h | `misura-core-64.txt`, `CATENE-MUX.md:25`, `SPOSTA.md:61` | vera (sul Rocket a 64 core) |
| P3 | contro l'emulatore vinciamo sotto 7,4-18,2 h di corsa | `conta.py` | vera come conto |
| P4 | "il posto in mezzo vale da circa 3-4 core Rocket in su" | `parendi_tab3.csv` | **falsa per il tempo dalla modifica al risultato** (A1) |
| P5 | per i clienti "in mezzo" vale il 27,8 kHz | `PIANO-v4.md:40-41` | **incompleta**: con il loro banco 1,25-2,3× (A2) |
| P6 | il chip intero non entra nelle 8 FPGA | Synopsys (16 ZeBu per Sohu) | STIMATO, dichiarato: ok |
| P7 | prove 35-62 h | `ore.py`, `ore.awk` | conto giusto; cosa esclude non è detto (B2) |

`unverified=0`.

### 0B. Cosa c'è già nel repo (e righe REALITY)

| Pezzo dell'analisi | Cosa esiste | Riusato dal documento? |
| --- | --- | --- |
| compilazione nostra e di Verilator sullo stesso design | `misura-core-64.txt` (Verilator 754,9 s) | in parte: la cita per dire "Verilator compila prima", non la usa nel conto (A1) |
| velocità con il banco del cliente | `testbench-clienti/STIMA.md` punto 4; `PIANO-v4.md:380, 484` | **no** (A2) |
| ordine di UVM e più clock nel piano | `PIANO-v4.md:72` (fase 5b), r.484-486 (più clock senza fase né padrone) | in parte: i più clock sono in "Cosa non propongo" |
| compilazione incrementale di Verilator | Antmicro (citato in I1) | non usata contro di noi in A1 |
| misure di compilazione per I1 | `COMPILATORE.md:62` (107 s) | sì |
| `dividi_fpga(fissa=)`, `FnxMultiProvaConfig` | `dividi_fpga.py:58`, `FnxRocket.scala:46-49` | sì |
| knock-out, debug A e B, stima cocotb | `idee-fable/`, `DEBUG-B.md:123`, `STIMA.md:168` | sì |

```
REALITY: premise-table finding 7 premesse, unverified=0; P4 falsa per il tempo al risultato (A1), P5 incompleta (A2) docs/rtl-fpga/aziende-ai/ANALISI.md:46-51
REALITY: already-done finding stima della velocità con il banco del cliente già nel repo e non usata docs/rtl-fpga/testbench-clienti/STIMA.md:29-31
REALITY: surface-check pass 5 comandi dei conti rilanciati, uscite uguali; file e funzioni citati esistono (21 percorsi) lab/rtl-fpga/fase2/compilatore/dividi_fpga.py:58
REALITY: binding-decisions pass nessuna decisione registrata (gstack-decision-search vuoto); il piano dice cliente "usa Verilator e non compra emulatori" e il documento propone di aggiungere, non di sostituire docs/rtl-fpga/PIANO-v4.md:36-37
REALITY: numbers finding tutti i numeri rifatti e uguali; manca il conto del limite in basso contro Verilator (A1); rapporto Parendi etichettato RIPORTATO ma applicato a noi (M2) docs/rtl-fpga/aziende-ai/ANALISI.md:48-50
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/aziende-ai/ANALISI.md:3-5
REALITY: pr-count pass documento di ricerca, nessuna PR; nessun .gstack/ship-policy.json docs/rtl-fpga/aziende-ai/ANALISI.md:1
```

`gstack-plan-reality check --phase ceo`: non fatto girare sul file (il rapporto si scrive alla fine; vedi "Righe REALITY" sotto).

### 0C. Dove porta (stato ideale a 12 mesi)

```
  OGGI                              QUESTO DOCUMENTO                         FRA 12 MESI
  cliente del piano: startup  --->  13 aziende lette; posto "in mezzo"  ---> offerta con 2 posti nel piano:
  con Verilator, senza              con soglia di taglia e compilazione       (1) chi usa Verilator (test lunghi, 3x);
  emulatore                         misurata; 6 prove a 0 EUR                 (2) "in mezzo": finestra [t_min, t_max]
                                                                              scritta con TUTTI e due i concorrenti,
                                                                              col banco del cliente e la nostra
                                                                              compilazione misurata su lr10
```
Il documento va nella direzione giusta; manca il limite in basso della finestra e la velocità con il banco (A1, A2).

Nessuna scelta di approccio aperta prima di 0E: "No new approach decision was needed".

### 0E. Modalità
`Mode: HOLD SCOPE; approved decisions: none.` (uscita di `gstack-ceo-mode-handoff "HOLD SCOPE" --decisions "none"`). Provenienza: scelta esplicita nella richiesta, nessuna domanda fatta, nessun log. Applicazione: nessuna espansione; si controlla che le conclusioni reggano con i dati già nel repo.

### 0G. Analisi HOLD SCOPE
1. Complessità: 1 documento, 6 prove, 5 programmi. Niente da togliere.
2. Minimo per l'obiettivo: correggere §1 punto 2, §1 punto 3 e §6 punto 1 con la finestra completa (A1, A2); il resto sono righe singole. Nessuna prova nuova serve: i dati sono nel repo.
3. Invarianti (CLAUDE.md): etichetta su ogni numero; ogni conto in un programma e rifatto in un secondo modo; niente prove senza il sì di Mirco. Rispettati, salvo M2 (etichetta) e B7 (conti a mano nel testo).

Nessuna voce da rimandare.

### 0I. Interrogazione nel tempo (per chi correggerà e per chi farà le prove)

```
  ORA 1 (basi):        la finestra "in mezzo" ha due bordi: t_min contro il simulatore, t_max contro l'emulatore. Scriverli tutti e due.
  ORE 2-3 (logica):    r (nostra velocità / simulatore) dipende da taglia E banco: lr10 senza banco 3,0; con UVM 1,4-2,1; Parendi piccolo < 1.
  ORE 4-5 (insieme):   il simulatore dei clienti UVM è spesso commerciale (VCS, Xcelium): velocità e compilazione non pubbliche (STIMA.md r.45-48).
  ORE 6+ (prove):      I1 conta anche per t_min: ricompilare solo la tile cambiata riduce la nostra compilazione, come fa Verilator in modo gerarchico.
```
Sforzo: le prove restano 35-62 h di lavoro (STIMATO dal documento); gruppo umano non stimato.

---

## Sezioni di revisione

**Perimetro attuale:** HOLD SCOPE, nessuna riga approvata, nessuna espansione. Tutti i rilievi sono "da correggere nel documento" e restano in attesa.

### Sezione 1: Architettura (struttura del ragionamento)

```
 FONTI web --> FONTI-GREZZE --> aziende.csv --> conta.py / conta.awk --> tabella §2, §1 punto 1
                (mancano Samsung, TNW, Antmicro: M1)
 repo: misura-core-64 (noi 0,61-0,75 h; Verilator 755 s) ----+
 repo: parendi_tab3 (r per taglia) --------------------------+--> §1 punti 2-3, §3, §6 punto 1
 repo: STIMA.md (r con il banco: 1,25-2,3) ---- NON USATO ---+        |
                                                                      v
               contro EMULATORE: t_max = 7,4-18,2 h (fatto)    contro SIMULATORE: t_min = dC/(r-1) (MANCA: A1)
```

**A1 (ALTO). Il posto "in mezzo" ha un limite in basso contro il simulatore che il documento non calcola; alla soglia scritta ("da circa 3-4 core Rocket in su") la finestra è vuota o quasi.**
- Dove: §1 punto 2 ("Lì l'emulatore paga la compilazione e la coda, e Verilator paga la velocità ... quindi il posto 'in mezzo' vale da circa 3-4 core Rocket in su"), §1 punto 3 ("Sul tempo dalla modifica al risultato potremmo vincere noi per i test corti"; "un test di regressione dura in genere molto meno"), §6 punto 1 ("regge solo su blocchi grandi (da circa 3-4 core Rocket in su)").
- Prova 1, il dato è già nel documento: §1 punto 3 "Verilator sullo stesso Rocket a 64 core si compila in 755 s, più in fretta di noi" (`misura-core-64.txt`: "Verilator 754.9 s"); noi 2.202-2.711 s. Differenza dC = 1.447-1.956 s.
- Prova 2, il conto (stessa forma di `conta.py`: tempo = compilazione + cicli/velocità). Contro il simulatore vinciamo se la nostra corsa dura almeno t_min = dC/(r − 1), con r = nostra velocità / velocità del simulatore. Programma (salvato qui, girato da `/tmp/giro3/prog/finestra.py`):

  ```python
  C_ver = 754.9
  for nome, r in [("lr3 Parendi", 0.96), ("sr3 Parendi", 1.08), ("cocotb min", 1.25), ("lr4 Parendi", 1.31),
                  ("UVM min", 1.4), ("UVM max", 2.1), ("traguardo lr10 27,8/9,27", 27.8/9.27), ("lr10 Parendi", 4.13)]:
      out = []
      for C_noi in (2202.0, 2711.0):
          out.append("mai" if r <= 1 else f"{(C_noi - C_ver)/(r-1)/3600:.2f} h")
      print(f"{nome}: r = {r:.2f} -> corsa nostra minima {out[0]} - {out[1]}")
  ```
  Uscita, uguale nel secondo modo (awk con la stessa formula scritta a parte):
  ```
  lr3 Parendi: r = 0.96 -> mai
  sr3 Parendi: r = 1.08 -> 5.02 h - 6.79 h
  cocotb min:  r = 1.25 -> 1.61 h - 2.17 h
  lr4 Parendi: r = 1.31 -> 1.30 h - 1.75 h
  UVM min:     r = 1.40 -> 1.00 h - 1.36 h
  UVM max:     r = 2.10 -> 0.37 h - 0.49 h
  traguardo lr10 (27,8/9,27): r = 3.00 -> 0.20 h - 0.27 h
  lr10 Parendi: r = 4.13 -> 0.13 h - 0.17 h
  ```
- Lettura: contro l'emulatore vinciamo sotto t_max = 7,4-18,2 h (`conta.py`). Alla soglia del documento (lr3 0,96, sr3 1,08) t_min è "mai" o 5,0-6,8 h: la finestra [t_min, t_max] è vuota o di poche ore, e solo per corse lunghe, non per i "test corti". La finestra si apre bene solo con r ≥ 2 circa (t_min sotto mezz'ora): in Parendi da lr5/sr5 in su (2,13 e 2,10), non da 3-4 core.
- Peggiora con un fatto già citato dal documento in I1: Verilator in modalità gerarchica "ricompila solo quelli cambiati" (Antmicro), mentre il nostro compilatore "appiattisce tutto" (S8l): dopo una modifica piccola dC cresce ancora.
- Limiti di questa prova (da scrivere accanto): dC è misurato su un solo design (Rocket a 64 core) su questa macchina; per i clienti UVM il simulatore è spesso commerciale, con velocità e compilazione non pubbliche (`STIMA.md:45-48`); r per noi è un traguardo, non una misura.
- Perché ALTO: è la condizione posta a Mirco in §6 punto 1 e il messaggio di vendita "dalla modifica al risultato prima, sui blocchi". Scritta così, promette un vantaggio sui test corti dove, con i dati del repo, vince il simulatore. Non è un motivo per togliere il posto "in mezzo": con r da 2 a 3 la finestra va da circa 0,2-0,5 h a 7,4-18,2 h, che è larga.
- Correzione proposta (in attesa): in §1 punto 2, §1 punto 3 e §6 punto 1 scrivere la finestra con i due bordi (t_min = dC/(r − 1), t_max = N*/f), mettere il conto di t_min in `conta.py` e `conta.awk`, e cambiare la soglia in "blocchi dove andiamo almeno circa 2 volte il simulatore (Parendi: da lr5/sr5 in su)".

**A2 (ALTO). Per i clienti "in mezzo" il documento usa 27,8 kHz (3×), ma il repo stima che con il loro banco la velocità scende a 1,25-2,3×, e che UVM e più clock vengono dopo la fase 4.**
- Dove: §1 punto 3 e §3 (N* con 27,8 kHz), §1 punto 2 (cliente "in mezzo": "regressioni che ripartono a ogni modifica dell'RTL"), §6 punto 1 (le sole condizioni sono taglia e compilazione).
- Prova 1, velocità: `testbench-clienti/STIMA.md:29-31`: "se il banco del cliente tocca il chip a ogni ciclo, il 3× su lr10 scende a 1,25-2,3× con cocotb (1,4-1,5× con il banco misurato da coreblocks) e a 1,4-2,1× con UVM"; `STIMA.md:39-40`: "UVM serve per il lavoro di tutti i giorni dei team di verifica ...: regressioni corte sui blocchi. Lì il banco tocca il chip spesso e il nostro vantaggio scende a 1,4-2,1×". Ripreso in `PIANO-v4.md:380` e `:484`. Sono proprio le "regressioni corte sui blocchi" del posto "in mezzo".
- Prova 2, chi le userebbe: UVM richiesto davvero da 9 su 13 (`risultato_conta.txt`, `uvm_richiesto`), e i 9 sono tutti fra gli 11 con un emulatore nominato.
- Prova 3, quando: `PIANO-v4.md:72` "Fase 5b (UVM) | guscio della fase 5 ..., numeri della fase 4, lavoro sui più clock"; `:484-486` "Parte solo con un sì di Mirco dopo i numeri della fase 4 ... e dopo il lavoro sui più clock nel motore (... quel lavoro non ha ancora fase né padrone ...)". Il documento cita i più clock solo in "Cosa non propongo" (4 aziende), non come condizione del posto "in mezzo".
- Conto: con r = 1,4-2,1 (UVM), t_min = 0,37-1,36 h (programma in A1). Contro l'emulatore, t_max in ore cambia poco (dipende soprattutto dalla differenza di compilazione), ma il numero di cicli N* scende circa in proporzione alla velocità.
- Perché ALTO: cambia la condizione della scelta per Mirco (§6 punto 1) con un dato che il repo ha già scritto e rivisto (STIMA.md: 7 giri, ultimo pulito, `PIANO-v4.md:376`).
- Correzione proposta (in attesa): in §6 punto 1 aggiungere la terza condizione "velocità con il banco del cliente (oggi STIMATA 1,4-2,1× con UVM) e lavoro sui più clock, che nel piano viene dopo la fase 4"; nel conto di §3 una riga con 1,4-2,1×.

**Esito sezione 1:** 2 rilievi (A1, A2).

### Sezione 2: Mappa degli errori (dove l'analisi può sbagliare in silenzio)

| Capacità | Cosa può andare storto | Classe | Preso? | Chi lo vede |
| --- | --- | --- | --- | --- |
| conclusione "in mezzo" | un concorrente guardato solo sulla velocità, l'altro solo sulla compilazione | CONFRONTO_A_META | **N ← GAP** | nessuno (A1) |
| repo → testo | stima esistente non usata (banco del cliente) | DATO_IGNORATO | **N ← GAP** | nessuno (A2) |
| riportato → nostro | rapporto di un altro metodo applicato a noi con RIPORTATO | ETICHETTA_SBAGLIATA | **N ← GAP** | nessuno (M2) |
| fonti → note grezze | fonte usata nel testo ma non nelle note | FONTE_FUORI_NOTE | N | (M1) |
| correzione → altri punti | correzione a metà | CORREZIONE_PARZIALE | N | (B4) |
| testo dei conti | numero copiato male | TESTO_DIVERSO_DAL_CONTO | sì | diff e confronto: tutto uguale |
| CSV → tabella e liste | cella o lista diversa | LISTA_A_MANO | sì | tabella, I1, I5, I7 uguali al CSV; I6 no (B3) |

Rimedio per i GAP: ogni conclusione "vinciamo" scritta contro tutti i concorrenti del posto, ciascuno con tempo di compilazione e velocità; per ogni numero preso da altri, la riga "vale per noi? misurato/stimato".

**Esito sezione 2:** 7 classi, 3 GAP.

### Sezione 3: Sicurezza e minacce
Solo fonti pubbliche, nessun codice, nessuna credenziale; "niente contatti" rispettato (§6 punto 3); le mie ricerche web non contenevano nomi del progetto. No issues found.

### Sezione 4: Flussi dei dati e casi limite

```
 FONTE -> FONTI-GREZZE -> CSV (1/0/n) -> conta.py/awk -> tabella §2 -> liste "Per chi" (§5) -> schede (§4)
             | mancano 5 fonti (M1)                          | I1, I5, I7 = CSV (ok)       | SambaNova: I6 in scheda,
                                                             | I6 a mano (B3)              |   non nella lista (B3)
 Samsung (PDF) -> conta.py (coppie) -> N*, 21,6-71,9        verificato oggi sul PDF: ok
```
- Ombra "n": contata come non-1 (giusto).
- Ombra "fonte tolta": dichiarata (Positron, Cerebras).
- Ombra "fonte vecchia": Celestial AI (B1).

**Esito sezione 4:** nessun rilievo sopra BASSO (B1, B3).

### Sezione 5: Qualità (coerenza interna, file e fonti citati)

File del repo citati: esistono tutti (21 percorsi controllati con `test -f`) e dicono quello che il documento dice: `PIANO-v4.md:36-41` (riga "cosa vendiamo", 27,8 kHz), `:29` (quota F2 rischio esterno più grosso), `:411` (60 h), `PIANO.md:117`, `HANDOFF.md:43`, `CATENE-MUX.md:25`, `SPOSTA.md:61`, `COMPILATORE.md:62`, `misura-core-64.txt`, `REGISTRO-GSTACK.md:50,56` (S8h, S8l), `FNX-IR.md:126,134`, `converti.py:909-926` ("non supportato in v0"), `PIANO-GEMMINI.md:18`, `RISULTATI-TEST3-DUE-ROCKET.md:19-22` (16%, 1,19), `RISULTATI-RISVEGLIO.md:25` (1,095), `DEBUG-B.md:123`, `STIMA.md:22` (5 su 19), `:168` (42-67 h), memo 14-12 r.166 (11,2× e 29,4×) e r.170 (26 s - 40 min), `FnxRocket.scala:46-49`, `dividi_fpga.py:58`, `lab/rtl-fpga/testbench-clienti/aziende.csv`.

Fonti web verificate oggi: Samsung DVCon India 2024 (tabelle I, II, IV e frase su Palladium Z2: giuste); TNW su Etched (800 M$ raccolti, A0 al primo giro su N4P, più di 400 persone, più di 1 miliardo $ di contratti: giuste); Antmicro e guida di Verilator (nessuna delle due dice se le copie dello stesso blocco gerarchico si compilano una volta: la frase prudente del documento, "la pagina non dice", è giusta; non ho trovato una fonte che dica il contrario).

**M1 (MEDIO). `FONTI-GREZZE.md` ("base di ANALISI.md") non ha la fonte di tutti i numeri sugli emulatori né altre quattro fonti usate.**
- Prova: `grep -ci` in `FONTI-GREZZE.md`: "DVCon" 0, "Samsung" 0, "TNW"/"thenextweb" 0, "Antmicro" 0, "SN50" 0, "650" 0. Nel testo: Samsung (§1 punto 3, §3, `conta.py`), TNW (§4.1, §1 punto 2), Antmicro (I1), SiliconANGLE SN50 (§4.2), SiliconANGLE Groq 650 M$ (§4.8).
- Perché MEDIO: la richiesta chiede coerenza testo-FONTI-GREZZE, e Samsung regge 21,6-71,9 volte e tutto N*. Ho verificato oggi Samsung e TNW e i numeri sono giusti: il problema è la traccia, non il dato.
- Correzione: aggiungere le 5 fonti a `FONTI-GREZZE.md` con le frasi usate (per Samsung: tabelle I, II, IV).

**M2 (MEDIO). Il rapporto Parendi / Verilator è etichettato RIPORTATO ma è usato come se valesse per il nostro motore.**
- Dove: §1 punto 2 "(Parendi diviso il miglior Verilator: ... RIPORTATO ...), quindi il posto 'in mezzo' vale da circa 3-4 core Rocket in su".
- Prova: i rapporti sono di Parendi su IPU (`parendi_tab3.csv`, intestazione "Parendi (arXiv 2403.04714 ...)"). Il nostro traguardo su lr10 è 27,8 kHz = 3,0 volte il miglior Verilator (`PIANO-v4.md:40-41`), non 4,13 come Parendi. Passare da "Parendi a lr3 fa 0,96" a "noi da 3-4 core" è un ragionamento mio, cioè STIMATO, e se la nostra curva sta sotto quella di Parendi come su lr10 (3,0 contro 4,13) la soglia sale.
- Correzione: etichettare la soglia STIMATO e dire che la nostra curva per taglia non è misurata (si misura in fase 4).

**Esito sezione 5:** 2 rilievi (M1, M2) più B2, B5, B7.

### Sezione 6: Prove (le idee della §5 sono provabili come scritte?)

| Idea | Prova che fallirebbe se sbagliata | Fattibile con il codice di oggi? | Stima | Problema |
| --- | --- | --- | --- | --- |
| I1 | sì (≥ 4 volte; VCPL ≤ +5%) | passo 1 sì (`FnxMultiProvaConfig`, `FNX_CORE`); passo 2 incerto, detto | 8-14 h, voci sommate giuste | rete fra le tile non detta (B4); vale anche per t_min di A1 |
| I2 | sì (stato uguale ogni ciclo; ≥ 50% a N = 8) | sì, con programma nuovo per l'hart 0, detto | 5-10 h | nessuno |
| I3 | sì (< 10% VCPL) | piano B sì; Gemmini di serie non provato, detto | 4-6 / 8-14 h | nessuno |
| I5 | sì (≥ 30% bit in meno a VCPL ≤ +5%) | sì (`fissa`) | 5-8 h | nessuno |
| I6 | sì (≥ 5 volte) | dopo Gemmini, detto; debug B fatto (`DEBUG-B.md:123`) | 4-7 h | "Per chi" senza SambaNova (B3) |
| I7 | sì (uguale a Verilator a ogni ciclo) | passo 0 sì; passo 1 dipende dai clock, detto | 1-2 + 8-15 h | nessuno |

Prova per la notte tranquilla: tutte confrontano con Verilator ciclo per ciclo. Prova ostile: I5 sul confine TileLink scritto da rocket-chip (non vince per costruzione). Prova del caos: I2 con le interruzioni (piano B). Manca una prova che misuri t_min di A1 (compilazione nostra contro Verilator dopo una modifica piccola): è una misura, va nel piano solo con il sì di Mirco, non la aggiungo (HOLD SCOPE).

**Esito sezione 6:** nessun rilievo sopra BASSO (B3, B4).

### Sezione 7: Prestazioni
Nessun codice nuovo. I numeri di velocità e compilazione sono in A1 e A2. In più (B6): la condizione "compilazione sotto le 8 h sul chip del cliente" non dice la memoria: per il SoC grande il piano mette una macchina da 256 GB (`PIANO-v4.md:411`: "questa macchina ha 15 GB, ne servono 256").

### Sezione 8: Osservabilità
Si vede da dove viene ogni numero? Per i conti sì (`diff` vuoti, cinque programmi). Per le fonti, cinque mancano dalle note grezze (M1). Per la soglia di taglia l'etichetta è sbagliata (M2).

### Sezione 9: Uscita verso Mirko
- Il documento passa a Mirco una scelta (§6 punto 1). La direzione è giusta, ma le condizioni sono due su quattro: mancano il limite contro il simulatore (A1) e la velocità con il banco (A2).
- Ritorno indietro: un nuovo giro sul documento; nessun file del motore toccato.

### Sezione 10: Traiettoria
- Debito: note grezze incomplete (M1); liste "Per chi" ancora in parte a mano (B3).
- Reversibilità: 5/5.
- Fra 12 mesi: chiaro se la finestra è scritta con i due bordi e il banco.

### Sezione 11: Design e interfaccia
SKIPPED (no UI scope).

---

## Rilievi BASSI (con prova)

- **B1.** §4.12 Celestial AI: "chiusura prevista nel primo trimestre 2026". L'acquisto è chiuso: Marvell, "Marvell Completes Acquisition of Celestial AI", comunicato del 02/02/2026 (`investor.marvell.com/.../detail/1005/...`, trovato con WebSearch oggi). La tabella dice già "comprata": la scheda va aggiornata con la fonte della chiusura.
- **B2.** §6 punto 2, "Totale STIMATO 35-62 h": non dice che conta I3 sul piano B (4-6, non 8-14), che esclude I7 passo 2 (42-67 h, già nel piano in fase 5, `PIANO-v4.md:442`) e di chi sono le ore (in §5 "da senior", in STIMA.md "di Claude"). La docstring di `ore.py` lo dice, il testo no.
- **B3.** I6 "Per chi": Etched, Tenstorrent, Groq, Olix; ma §4.2 SambaNova propone "I6 (rigioco con visibilità ...)". Lista e scheda diverse.
- **B4.** Residuo di B8 del giro 2: I1 dice "tempo di compilazione quasi fermo al crescere di N ... (STIMATO)" ma non dice che la rete fra le N copie va comunque compilata e messa in calendario. La tabella §7 segna il giro 2 "corretti, tranne B6", senza questo residuo.
- **B5.** §3: "Contro: Cadence dichiara compilazioni più corte per Palladium (rilievo della revisione gstack, M2)". Nessun link né numero nel documento né in `FONTI-GREZZE.md`; la frase viene dal rapporto del giro 1 ("compiles in under 8 hours", `01-plan-ceo-review.md:229`). Una dichiarazione di un venditore va citata con fonte e DICHIARATO.
- **B6.** §1 punto 3 e §6 punto 1: "la compilazione deve restare sotto le 8 h anche sul chip del cliente" non dice la memoria; il piano mette 256 GB per compilare il SoC grande (`PIANO-v4.md:411`), questa macchina ne ha 15.
- **B7.** Conti scritti nel testo e non in un programma: 2.004/107 = 18,7 e 2.359/107 = 22,0 (I1), 16.000/2 = 8.000 bit per ciclo (I5), 54+144+2.004 e 54+298+2.359 (§1 punto 3: sono nella docstring di `conta.py`, non calcolati). Rifatti oggi, sono giusti; la regola di CLAUDE.md vuole ogni calcolo in un programma rifatto in un secondo modo.

---

## Chiusura

### Revisore esterno (Outside Voice)
- Preflight: `codex` non installato (`command -v codex` vuoto) → `CODEX_MODE: not_installed`. `codex_reviews` non impostato (non disabilitato). Variabili d'ambiente del preflight non lette (richiesta).
- Ripiego nativo: richiede l'agente "Plan", `TaskStop` e un timer in background; in questa sessione non ho lo strumento per lanciare agenti. **Outside voice unavailable: Codex non installato e nessun agente Plan disponibile in questa sessione. Fix: installare Codex o lanciare la revisione da una sessione con agenti. (OUTSIDE_VOICE_UNAVAILABLE)**. Nessuna copertura esterna.
- CLAUDE.md (sezione gstack) chiede in questo caso un'altra istanza di Claude con solo i file e la domanda: da qui non la posso lanciare; lo segnalo a chi coordina (ai giri 1 e 2 l'ha lanciata a parte, `gstack/revisore-esterno.md`). Il giro 3 non è finito finché quel revisore non ha riletto.
- Log di questo esito: non scritto (file esistenti vietati). Campi: `{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"codex non installato; nessun agente Plan","phase":"plan-review","commit":"9ba04e41"}` — **non salvato**.

### TODO rimasti
Nessun `TODOS.md`. In HOLD SCOPE nessuna proposta di TODO: tutti i rilievi sono correzioni del documento stesso.

### Registro delle decisioni

| ID e chi | Contratto e prova | Attuale | Proposto | Stato | Approvazione |
| --- | --- | --- | --- | --- | --- |
| D-modo (richiesta) | "modalità HOLD SCOPE" | HOLD SCOPE | - | approvato | richiesta del coordinatore |
| D-office-hours (Claude) | nessun documento di progetto | - | B saltare | deciso da Claude, da rivedere | regola "scelgo la raccomandazione" |
| D-learnings (Claude) | `cross_project_learnings` non impostato | non scritto | A | deciso da Claude, da rivedere; configurazione non scritta | file esistenti vietati |
| D-telemetria (Claude) | blocco telemetry-prompt | off | (raccomandata A) | **non attivata**, da rivedere | consenso solo di Mirko (CLAUDE.md, Autorizzazione 2) |
| A1 (chi corregge ANALISI) | sezione 1, programma e uscita | soglia "3-4 core", nessun t_min | finestra [t_min, t_max], soglia r ≥ 2 circa | in attesa | serve il giro di correzione |
| A2 (idem) | sezione 1, STIMA.md, PIANO-v4 | 27,8 kHz per tutti | condizione "banco del cliente e più clock" | in attesa | idem |
| M1, M2, B1-B7 (idem) | sezioni 5 e BASSI | come nel documento | correzioni scritte sopra | in attesa | idem |

Approval readiness: PASS (D-modo approvata dalla richiesta; D-office-hours, D-learnings, D-telemetria decise da Claude come da regola della richiesta; A1-B7 restano in attesa, nessuna applicata).

---

## Uscite richieste

### Fatti della revisione
Modo HOLD SCOPE; 0 CRITICO, 2 ALTO, 2 MEDIO, 7 BASSO; 0 proposte di perimetro; voce esterna non disponibile; stato `issues_open`.

### Righe REALITY
Le 7 righe sono in 0B. `PLAN_REALITY`: controllo con `gstack-plan-reality check --phase ceo` non fatto girare (scriverebbe solo un esito; il file è questo) — righe presenti 7/7, `unverified=0`.

### Fuori perimetro (NOT in scope)
- Rifare la ricerca delle 13 aziende da capo: già controllata nei giri 1-2; qui 4 fonti verificate a campione (Samsung, TNW, Marvell, Antmicro/Verilator).
- Misurare t_min (compilazione nostra contro Verilator dopo una modifica piccola): è una prova, serve il sì di Mirco.
- Correggere `lab/rtl-fpga/testbench-clienti/aziende.csv` (Olix): fuori cartella, già segnalato dal documento.

### Cosa esiste già
Misure di compilazione nostre e di Verilator (`misura-core-64.txt`), rapporti per taglia (`parendi_tab3.csv`), velocità con il banco (`STIMA.md`), ordine di UVM e più clock (`PIANO-v4.md` fase 5b), `dividi_fpga(fissa=)`, `FnxMultiProvaConfig`, knock-out, debug A e B, stima cocotb. Il documento riusa tutto tranne la velocità con il banco e la compilazione di Verilator nel conto.

### Distanza dallo stato ideale
Dopo A1 e A2 il posto "in mezzo" diventa una finestra con due bordi e quattro condizioni (taglia, compilazione, banco, più clock), tutte misurabili in fase 4-5.

### Registro errori e rimedi (per capacità, profondità strategia)

| Capacità | Come fallisce | Chi lo vede | Protezione oggi | Chi deve verificare |
| --- | --- | --- | --- | --- |
| conclusione "vinciamo" | un concorrente guardato a metà | nessuno | nessuna | chi corregge: finestra a due bordi (A1) |
| velocità per un cliente | traguardo senza banco | nessuno | nessuna | chi corregge: riga 1,4-2,1× (A2) |
| numero preso da altri | etichetta sbagliata | nessuno | nessuna | chi corregge (M2) |
| fonti | assenti dalle note | revisore | parziale | chi corregge (M1) |

### Registro dei modi di fallire

```
  CAPACITÀ                | MODO DI FALLIRE                     | PRESO? | PROVA? | MIRKO VEDE?        | SCRITTO?
  ------------------------|-------------------------------------|--------|--------|--------------------|---------
  finestra "in mezzo"     | t_min contro il simulatore assente  | N      | N      | promessa sui test corti | N  <- CRITICAL GAP
  velocità per cliente    | 27,8 kHz senza banco                | N      | N      | finestra troppo larga   | N  <- CRITICAL GAP
  soglia di taglia        | Parendi come se fosse noi           | N      | N      | soglia troppo bassa     | parziale
  fonti grezze            | 5 fonti fuori                       | N      | sì (grep) | no              | N
  conti                   | testo diverso dal programma         | sì     | sì (diff) | no              | sì
```
Due righe hanno PRESO=N, PROVA=N e non sono dette al lettore: sono le due **CRITICAL GAP** del registro (corrispondono ad A1 e A2, votati ALTO e non CRITICO perché non ribaltano la conclusione: con r ≥ 2 la finestra esiste ed è larga).

### Diagrammi
Prodotti: architettura del ragionamento (sezione 1), flusso dei dati (sezione 4), stato ideale (0C), registro dei modi di fallire. Macchina a stati, flusso di errore, rilascio e ritorno indietro: non applicabili (documento, nessun codice).

### Controllo dei diagrammi vecchi
`ANALISI.md` non ha diagrammi ASCII. Nessuno da controllare.

## Implementation Tasks
Sintetizzati dai rilievi; nessuno parte senza il giro di correzione.

- [ ] **T1 (P1, umano: ~2h / CC: ~15min)** — ANALISI §1 punti 2-3, §3, §6 punto 1 — scrivere la finestra [t_min, t_max] e la soglia r ≥ 2 circa
  - Surfaced by: Sezione 1 — A1
  - Files: `docs/rtl-fpga/aziende-ai/ANALISI.md`, `calcoli/conta.py`, `calcoli/conta.awk`
  - Verify: rilanciare i due programmi; uscite uguali; t_min uguale alla tabella di A1
- [ ] **T2 (P1, umano: ~1h / CC: ~10min)** — ANALISI §6 punto 1 e §3 — condizione "banco del cliente e più clock" con 1,4-2,1×
  - Surfaced by: Sezione 1 — A2
  - Files: `ANALISI.md`, `calcoli/conta.py`, `calcoli/conta.awk`
  - Verify: righe con 1,4-2,1× in tutti e due i programmi
- [ ] **T3 (P2, umano: ~1h / CC: ~10min)** — FONTI-GREZZE — aggiungere Samsung, TNW, Antmicro, SiliconANGLE (SN50, Groq)
  - Surfaced by: Sezione 5 — M1
  - Files: `FONTI-GREZZE.md`
  - Verify: `grep -c` delle 5 fonti ≥ 1
- [ ] **T4 (P2, umano: ~15min / CC: ~5min)** — ANALISI §1 punto 2 — etichetta STIMATO sulla soglia di taglia
  - Surfaced by: Sezione 5 — M2
  - Files: `ANALISI.md`
  - Verify: lettura
- [ ] **T5 (P3, umano: ~1h / CC: ~10min)** — B1-B7
  - Surfaced by: Rilievi BASSI
  - Files: `ANALISI.md`, `calcoli/`
  - Verify: lettura; conti nuovi in programma e secondo modo

_No new tasks from Section 3, 7 (oltre B6), 8, 9, 10._ Task JSONL: **non scritto** (file e cartelle esistenti vietati).

### Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | commit 9ba04e41 pulito; conti rilanciati =  |
  | Step 0               | HOLD SCOPE; nessuna scelta d'approccio      |
  | Section 1  (Arch)    | 2 issues found (A1, A2)                     |
  | Section 2  (Errors)  | 7 error paths mapped, 3 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 3 edge cases mapped, 0 unhandled sopra BASSO|
  | Section 5  (Quality) | 2 issues found (M1, M2)                     |
  | Section 6  (Tests)   | Diagram produced, 0 gaps sopra BASSO        |
  | Section 7  (Perf)    | 1 issue found (B6)                          |
  | Section 8  (Observ)  | 0 gaps nuovi (M1, M2)                       |
  | Section 9  (Deploy)  | 0 risks nuovi                               |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 2           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 4 rows, 2 CRITICAL GAPS                     |
  | Failure modes        | 5 total, 2 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: unavailable (not_installed, no Plan) |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 4 (architettura, flusso, 0C, modi)          |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 2 (A1, A2 in attesa del giro di correzione) |
  | Reality rows         | 7/7 rows, 0 unverified                      |
  +====================================================================+
```

### Unresolved Decisions
Nessuna domanda è rimasta senza risposta (decisioni prese da Claude come da regola). Restano in attesa le correzioni A1 e A2 (e M1-M2, B1-B7), che non sono domande ma lavoro del giro di correzione.

### Review Log (non salvato)
`gstack-review-log` e `gstack-decision-log` non fatti girare (file esistenti vietati). Campi: `{"skill":"plan-ceo-review","timestamp":"2026-12-17T14:2xZ","status":"issues_open","unresolved":2,"critical_gaps":2,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"9ba04e41"}`; decisione: "CEO review (HOLD_SCOPE): held scope", "posto in mezzo da scrivere con finestra a due bordi e banco del cliente" — **non salvati**. `gstack-review-read` ha girato: `NO_REVIEWS`.

### Dashboard
```
+====================================================================+
|                    REVIEW READINESS DASHBOARD                       |
+====================================================================+
| Review          | Runs | Last Run            | Status       | Required |
|-----------------|------|---------------------|--------------|----------|
| Eng Review      |  0   | —                   | —            | YES      |
| CEO Review      |  0   | — (questo giro non salvato) | ISSUES OPEN (non salvato) | no |
| Design Review   |  0   | —                   | —            | no       |
| Adversarial     |  0   | —                   | —            | no       |
| Outside Voice   |  0   | —                   | unavailable  | no       |
+--------------------------------------------------------------------+
| VERDICT: NOT CLEARED — nessuna Eng Review registrata                |
+====================================================================+
```

### Prossimi passi
Per un documento di analisi la skill raccomanda `/plan-eng-review`; qui non serve (nessun codice). Deciso da Claude, da rivedere: **C, nessuna altra revisione gstack ora**; il passo successivo è il revisore esterno (istanza di Claude con solo i file e la domanda), poi il giro di correzione.

### Apprendimenti (non salvati)
Proposto, non scritto: `{"type":"pitfall","key":"finestra-due-concorrenti","insight":"una conclusione 'vinciamo sul tempo al risultato' va scritta contro tutti i concorrenti del posto (simulatore e emulatore), ciascuno con compilazione e velocità; contro il simulatore conta t_min = dC/(r-1)","confidence":8,"source":"observed"}`.

### Telemetria
Non fatta girare (`TELEMETRY: off`, file esistenti vietati). Esito: DONE_WITH_CONCERNS (voce esterna non disponibile; log non salvati).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
| --- | --- | --- | --- | --- | --- |
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 (questo giro; storico non salvato) | ISSUES OPEN (non salvato) | mode: HOLD_SCOPE, 2 critical gaps; 0 CRITICO, 2 ALTO, 2 MEDIO, 7 BASSO |
| Outside Review | codex (not_installed), ripiego nativo non disponibile | Independent 2nd opinion | 0 | unavailable | codex non installato e nessun agente Plan: no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not_installed; ripiego nativo non disponibile in questa sessione), nessun rilievo esterno. Da coprire con il revisore esterno lanciato da chi coordina.
- **VERDICT:** nessuna revisione CLEAR; eng review required (non pertinente per un documento di analisi, segnalato).

**UNRESOLVED DECISIONS:**
- A1 (ALTO): finestra "in mezzo" senza limite in basso contro il simulatore; soglia "3-4 core" da rifare (in attesa del giro di correzione)
- A2 (ALTO): velocità con il banco del cliente (1,4-2,1× UVM) e più clock non nelle condizioni di §6 punto 1 (in attesa del giro di correzione)
