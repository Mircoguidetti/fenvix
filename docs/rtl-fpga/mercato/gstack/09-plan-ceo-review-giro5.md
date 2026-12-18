# Revisione gstack `plan-ceo-review`, GIRO 5 (ultimo): mercato di Fenvix (18/12/2026)

## Intestazione

- **Skill:** gstack `plan-ceo-review` (`~/.claude/skills/gstack/plan-ceo-review/SKILL.md`, 175 righe), letta per intero,
  con `sections/review-sections.md` (passi 0A-0I, sezioni 1-11, chiusura, uscite richieste, rapporto) e
  `sections/preamble.md`. `checklist.md` è solo per le corse automatiche (`runner_only` nel manifest).
- **Modo:** HOLD SCOPE (chiesto dal compito). Profondità: strategia (analisi di mercato, non piano di codice): righe per
  capacità, non per metodo.
- **Avvio della skill:** `gstack-skill-start` → `SKILL_START_PROTO: 1`, `SESSION_ID 505-1797617180-c0a2ec51`,
  `TELEMETRY: off`, `QUESTION_TUNING: false`, `SESSION_KIND: interactive`, `UPGRADE_AVAILABLE 1.111.7.0 1.113.0.0`.
  Nota onesta: questo avvio ha aggiunto una riga `"event":"started"` a
  `/root/.gstack/projects/Mircoguidetti-fenvix/timeline.jsonl` (fuori dal repo; vedi rilievo B4).
- **Punti di approvazione (deciso da Claude, da rivedere):** aggiornamento di gstack non fatto (cambia la macchina oltre
  al progetto, caso 4 di `CLAUDE.md`); `touch` dei segnalini in `~/.gstack` non fatti; presentazione "Boil the Ocean" e
  offerta di `/office-hours` saltate (revisione di un documento finito, nessun utente in questa istanza); learnings fra
  progetti: `cross_project_learnings` già `false`; modo HOLD SCOPE dal compito; nessuna `AskUserQuestion` (revisione in
  sola lettura: i rilievi vanno all'autore).
- **Revisore esterno / Outside Voice:** non lanciato da questa istanza (lo lancia un'altra istanza). Codex non
  installato. Telemetria e registro di gstack (`gstack-review-log`): non lanciati.
- **Scritto solo questo file.** Programmi rifatti su una copia in `/tmp/g5`; `/home/claude/uvmprova2` solo letto.

## Audit del sistema (prima dello Step 0)

- `git log`: HEAD `b249430`. `docs/rtl-fpga/mercato/` e `lab/rtl-fpga/mercato/` non tracciati (`git status`: `??`).
  Nessuno stash, nessun `TODOS.md`, nessun `.gstack/ship-policy.json`.
- `gstack-design-doc-find`: nessun documento di progetto. `gstack-review-read`: `NO_REVIEWS`. `gstack-tasks prior
  --phase ceo-review`: `PRIOR_TASKS: none`. `gstack-learnings-search`: nessuna. `gstack-decision-search`: nessuna.
- Letti: `CLAUDE.md`; `MERCATO.md` (407 righe, tutto); `STIMA-LAVORO.md`; `gstack/07`, `08` e `revisore-esterno.md`;
  `PIANO-v4.md` §2 (righe 34-46), §4 (righe 85-118), fase 5 (righe 427-507, in particolare 474-486 e 498) e §11 (righe
  632-655); `PREZZI.md` (righe 100-125, 229-238); `testbench-clienti/STIMA.md` (righe 30, 129-130, 200-214);
  `aziende-ai/ANALISI.md` (righe 50, 94); `n5-clock/RISULTATI-n5.md` (riga 16); tutti i programmi e i dati di
  `lab/rtl-fpga/mercato/`; `uvm/RISULTATI-UVM.md` e `uvm/log/`; `guscio-slang/` (tutti i file);
  `lab/rtl-fpga/controllo-piano/` (elenco e `risultato_calendario.txt`).
- **Landscape check:** Aside non pronto; WebSearch (sola lettura, senza nomi del progetto): "Tachyum Prodigy FPGA
  emulation system built in-house" → Tachyum costruisce e vende un proprio sistema di emulazione su FPGA
  ([Business Wire 08/12/2020](https://www.businesswire.com/news/home/20201208005813/en/Tachyum-Opens-Pre-Orders-for-Prodigy-Prototype-FPGA-Emulation-Systems),
  [Tom's Hardware](https://www.tomshardware.com/pc-components/cpus/tachyum-builds-the-final-prodigy-fpga-prototype-delays-prodigy-processor-to-2025)),
  ed è descritta come startup ([TechRadar](https://www.techradar.com/news/this-us-startup-is-working-on-a-universal-cpu-that-could-threaten-intel-amd-and-nvidia)).
  Serve al rilievo B1. [Layer 1] confronti di velocità da articoli; [Layer 2] nessun dato pubblico nuovo sui simulatori a
  pagamento; [Layer 3] il punto debole resta G e q1 sui chip dei clienti (già in §6 e §8).

## Rifatto girare (copia in `/tmp/g5`, stessa struttura di cartelle del repo)

| Comando di §9 | Esito |
|---|---|
| `elenco_aziende.py`, `prove.py` | identici (`diff -q`: nessuna differenza) |
| `gruppi.py --per-azienda`, `--senza-sponsor`, `gruppi.awk` | identici, anche `gruppi-per-azienda.csv` |
| `velocita.py`, `velocita.awk` | identici; OpenPiton8 q1 12,046, G8 3,373 (3,281-3,422) |
| `costo.py`, `costo.awk` | identici; riga OpenPiton8 con G 3,373: S_c 0,90 e 0,91, max −18,53 e −18,24 in tutti e due |
| `piccoli.py`, `piccoli.awk` | identici |
| `guscio-slang/prova.py` (pyslang 9.1.0) | uscita identica a `uscita.txt`, codice di uscita 1 |
| prova UVM | non rifatta (rifatta nei giri 2-4); `uvm/log/obj_core.txt`, `obj_12a.txt`, `obj_12b.txt`: "Exiting due to 29 / 26 / 3 error(s)" |

Prova in più su slang (file miei in `/tmp/g5/sl`): `$c32(...)` → avviso `unknown-sys-name`, NON STANDARD; direttive
`` `systemc_header `` / `` `systemc_interface `` → 3 errori, NON STANDARD; `$stacktrace` e `$system` non danno avviso
(slang li conosce). La frase del documento ("segnala le funzioni di sistema proprie di Verilator", misurata su 3
esempi) regge per `$c`/`$cN`; non è un rilievo.

## Correzioni del giro 4: giuste?

| Correzione | Esito | Prova |
|---|---|---|
| Riga del piano: da 1 a 3 aziende, tutte fuori dalla Cina | **Giusta per il gruppo A, incompleta** | `PIANO-v4.md:37` "startup di chip (RISC-V, AI) che usano Verilator e non comprano emulatori"; le 4 non startup del gruppo A sono giuste (`aziende-tutte.csv`: Western Digital, T-Head, BOSC, Loongson). Manca Tachyum (gruppo B solo per un sistema FPGA proprio): vedi **B1** |
| Spostamento della fase 6 (3-5,5 giorni, §11 del piano) | **Giusta la citazione, incompleta la riga** | `PIANO-v4.md:634-637` dice 3-5,5 giorni; ma `PIANO-v4.md:482-484` aggiunge fino a 2,25-4,1 giorni (aggiunte del 17/12, non nel calendario §4): vedi **B2** |
| Vendr (28.000 $/anno, tutti i prodotti) | **Giusta nei numeri e nel limite** | `PREZZI.md:115` (28.000 $, 47 acquisti, "tutti i prodotti"); 28000/8760 = 3,196, 28000/2000 = 14,0; L* GEM media al prezzo medio 3,61-9,10 (`uscita_costo.txt`): 14 > 9,10, 3,20 < 3,61. Ma il conto non sta in un programma: vedi **B3** |
| slang conta l'avviso `unknown-sys-name`, con `misto.sv` | **Giusta** | `prova.py` conta `[-Wunknown-sys-name]` nel testo di `reportAll`, stampa tutto, esce 1; `misto.sv` → 1 sconosciuta, NON STANDARD; `standard.sv` → ok |
| OpenPiton8 con G 3,373 | **Giusta** | `uscita_velocita.txt` "GEM Verilator8/Verilator1 design OpenPiton8;3;3.281;3.373;3.422"; `costo.py` e `costo.awk` (riga 55, aritmetica diversa: `FMT/3.373`) danno 0,90/0,91 e −18,53/−18,24; testo di §6 e In breve 3 uguale |
| Regola FPGA in `prove.py`, 34/116 | **Giusta** | `prove.py:55-56` conta "haps", "protium", "fpga" per le classi P/A; le 7 righe P/A con "fpga" senza HAPS/Protium (Rebellions, Axelera, Graphcore, EnCharge, Ayar Labs, Mythic, Snowcap) nominano davvero FPGA/prototipi; `uscita_gruppi.txt` "fpga;34;1;116;3"; gruppi invariati |
| Cadence e Synopsys in D1 | **Giusta nei numeri** | `gruppi-per-azienda.csv`: tutte e due `fuori`, `D1`; 103/215 = 47,9%. Conto a mano: vedi **B3** |
| §10-§11 | **§10 coerente con i file 01-08** (C/A/M/B di ogni giro ritrovati); due frasi non vere o non ancora vere | vedi **B4** e **B5** |

## Step 0 (HOLD SCOPE)

- **0A Premessa:** il problema vero è la domanda di Mirco (quante aziende, quante con un motivo per passare). Il
  documento risponde in modo diretto: gruppi con conteggi da programma, costo orario contro F2, motivi per non passare
  con fonte, soluzione (anticipare il Piano B). Costo del non fare: decidere sul Piano B senza numeri.
- **0B Codice esistente:** riusati `PREZZI.md` (formula V), `STIMA.md` (modello del banco), `parendi_tab3.csv`, il
  censimento del 17/12, gli script di Verilator. Nessun rifacimento inutile.
- **0C Stato ideale:**
  ```
  OGGI                          QUESTO DOCUMENTO                       12 MESI
  piano per startup Verilator   280 aziende in gruppi, S_c per C,      S_c e G misurati su design veri,
  (riga di §2 del piano)  --->  Piano B da anticipare (decisione) ---> guscio provato in un simulatore a
                                                                       pagamento, gruppo D ridotto
  ```
- **0D:** nessuna scelta di approccio da fare (revisione in sola lettura). Nessuna nuova decisione di approccio.
- **0E Modo:** "Mode: HOLD SCOPE; approved decisions: none. Si rivede il documento così com'è: errori, casi limite,
  prove; nessuna aggiunta." `gstack-ceo-mode-handoff` non lanciato (nessun utente in questa istanza; deciso da Claude,
  da rivedere). No new approach decision was needed.
- **0G HOLD:** complessità adeguata (un documento, 13 programmi piccoli, ognuno rifatto in un secondo modo). Nessun
  taglio da proporre.
- **0I Ore 1→6+ (per chi usa il documento):** ora 1: gruppi ed etichette (chiari); ore 2-3: confronto con la riga del
  piano (sorpresa: Tachyum, startup di IA con Verilator e solo un sistema FPGA proprio, non è contata → B1); ore 4-5:
  quando si vende (sorpresa: la data della fase 6 non conta le aggiunte del 17/12 → B2); 6+: rifare i conti (sorpresa:
  47,9% e 3,20/14 $/h non stanno in nessun programma → B3).

### Righe di realtà (`gstack-plan-reality rows --phase ceo`)

| premessa | affermazione | ricevuta | esito |
|---|---|---|---|
| P1 | 280 aziende, 217 + 63 | `uscita_gruppi.txt` "totale;217;63;280" | vera |
| P2 | A 7, B 12, C1 82, C2 17, D1 156, D2 6 | `uscita_gruppi.txt`; awk uguale | vera |
| P3 | sulla riga del piano da 1 a 3 aziende | `MERCATO.md:15`; `PIANO-v4.md:37`; `prove.csv` Tachyum | incompleta (B1) |
| P4 | la fase 6 si sposta di 3-5,5 giorni | `MERCATO.md:11-12`; `PIANO-v4.md:482-484, 634-637` | incompleta (B2) |
| P5 | OpenTitan UART non compila su Verilator | log 29/26/3 | vera |
| P6 | OpenPiton8 con G 3,37: S_c 0,9 | `uscita_costo.txt`, `uscita_costo_awk.txt` | vera |
| P7 | 47,9% senza Cadence/Synopsys; Vendr 3,20/14 $/h | conto a mano | vera nei numeri, non da programma (B3) |
| P8 | nessun registro gstack fuori dal repo | `timeline.jsonl` | falsa (B4) |
| P9 | tempo reale 16:10-18:45, 5 giri fatti | `STIMA-LAVORO.md`, `date -u` 18:08 | non ancora vera (B5) |
| P10 | guscio portabile su VCS/Xcelium/Questa | NON provato (dichiarato) | non verificata (dichiarata) |
| P11 | numero di aziende fuori dalla Cina | nessuna fonte (dichiarato) | non verificata (dichiarata) |

`unverified=2` (P10, P11, dichiarate nel documento).

```
REALITY: premise-table finding 11 premesse, unverified=2, P3/P4/P7/P8/P9 con rilievi MERCATO.md:15
REALITY: already-done pass file non tracciati, nessun lavoro uguale nel ramo MERCATO.md:1
REALITY: surface-check pass i 13 comandi di §9 senza rete girano e danno uscite identiche MERCATO.md:363-377
REALITY: binding-decisions pass nessuna decisione registrata; riga del piano citata PIANO-v4.md:37
REALITY: numbers finding tutti i numeri rifatti; due conti a mano (47,9%; 3,20/14 $/h) MERCATO.md:85,279
REALITY: deferred-asks pass nessuna issue collegata; punti aperti in §8 MERCATO.md:349-357
REALITY: pr-count pass nessuna pull request (file non tracciati) MERCATO.md:1
```
`PLAN_REALITY`: `check` non eseguito sul file (righe complete qui sopra).

## Sezioni di revisione (1-11)

**Ambito attuale:** HOLD SCOPE; nessuna riga approvata o rinviata; tutto il documento è ambito accettato.

1. **Architettura (del ragionamento):**
   ```
   fonti (annunci, GitHub, sponsor, 17/12) -> prove.py -> prove.csv -> gruppi.py/.awk -> gruppi A..D2
   articoli (GEM, ESSENT, Snyder, BSG)     -> velocita.py/.awk -> q1, G8 (anche OpenPiton8)
   Parendi tab.3 (G lr10), PREZZI, STIMA   -> costo.py/.awk -> prezzo max A/B, S_c e L* per C
   OpenTitan UART + Verilator 5.054        -> uvm/esegui.sh -> "non compila" -> Piano B
   guscio (non esiste) -> slang (prova.py, uscita 1 su $c) -> controllo a 0 € -> licenza (sì di Mirco)
   riga del piano (PIANO-v4 §2) + segmento/ia + gruppi -> conto "sulla riga del piano" (a mano)  <- B1
   ```
   Punto unico di guasto noto: G e q1 da design diversi (scritto in §6). Rilievi: B1 (il conto sulla riga del piano
   guarda solo il gruppo A).
2. **Errori e rimedi:** vedi mappa sotto. Nessun guasto silenzioso nuovo: il controllo slang ora esce con 1.
3. **Sicurezza:** nessuna superficie nuova; ricerca sul web senza nomi del progetto. No issues found.
4. **Flussi di dati e casi limite:** nome non in elenco o file mancante → `prove.py` si ferma; slang: file con
   `` `include `` o pacchetti in altri file → errore (fallisce dalla parte sicura). Rilievo: B1 (filtro "startup che
   non compra emulatori" applicato solo ad A).
5. **Qualità:** programmi piccoli; due numeri aggiunti al giro 4 senza programma (B3).
6. **Prove:** ogni conto ha il secondo modo, tranne 47,9% e 3,20/14 $/h (B3). Prova "da ostile" su slang: `$c32` e
   direttive SystemC fermate (sopra).
7. **Prestazioni:** non applicabile. No issues found.
8. **Osservabilità:** ogni numero ha il file di uscita, tranne B3. §10 e §11 dicono cose sul processo non vere o non
   ancora vere (B4, B5).
9. **Messa in uso:** documento non tracciato; nessun rilascio. No issues found.
10. **Traiettoria:** reversibilità 5/5 (documento). Debito: riga "5 | (vedi sotto)" di §10 senza niente sotto (da
    riempire a fine giro, atteso; non conto come rilievo) e B5.
11. **Design/UX:** SKIPPED (no UI scope).

### Mappa errori e rimedi (strategia)

```
  CAPACITÀ                    | COSA PUÒ ANDARE STORTO                         | CLASSE
  ----------------------------|------------------------------------------------|----------------
  gruppi (prove.py)           | nome non in elenco / file mancante            | sys.exit (rimediato)
  confronto con il piano      | filtro applicato solo al gruppo A             | conto incompleto (B1)
  data di vendita             | aggiunte del 17/12 non contate                | data ottimista (B2)
  conti a mano                | 47,9%; 3,20/14 $/h senza programma            | non rifacibili (B3)
  controllo slang (prova.py)  | costrutto di Verilator come avviso            | contato, uscita 1 (rimediato)

  CLASSE                      | RIMEDIATO? | AZIONE                          | CHI LO VEDE
  ----------------------------|------------|---------------------------------|----------------
  sys.exit                    | sì         | si ferma con il nome            | chi rifà i conti
  conto incompleto (B1)       | NO ← GAP   | dire Tachyum (caso di confine)  | Mirco, numero basso
  data ottimista (B2)         | NO ← GAP   | aggiungere 2,25-4,1 g (17/12)   | Mirco
  non rifacibili (B3)         | NO ← GAP   | metterli in piccoli.py/.awk     | chi rifà i conti
```

### Registro dei modi di guasto

```
  CAPACITÀ        | GUASTO                             | RIMEDIO? | PROVA? | CHI LO VEDE  | REGISTRATO?
  ----------------|------------------------------------|----------|--------|--------------|------------
  riga del piano  | 1-3 invece di 1-4 (Tachyum)        | N        | N      | Mirco        | N
  fase 6          | +3-5,5 g invece di fino a +5,25-9,6 | N        | N      | Mirco        | N
  conti a mano    | 47,9%, 3,20, 14 fuori da programmi | N        | N      | revisore     | N
  §10-§11         | frasi sul processo non vere        | N        | N      | Mirco        | N
```
Nessun "CRITICAL GAP" (nessuna riga silenziosa: ogni guasto si legge nel documento).

## Rilievi nuovi (giro 5)

| Voto | Quanti | Quali |
|---|---|---|
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 0 | — |
| BASSO | 5 | B1, B2, B3, B4, B5 |

### B1 — BASSO — "Con la riga del piano restano da 1 a 3 aziende" guarda solo il gruppo A: manca Tachyum

- **Dove:** `MERCATO.md` righe 15-18; In breve 4 (riga 65); §7 righe 321-322.
- **Prova:** la riga del piano (`PIANO-v4.md:37`) dice "startup di chip (RISC-V, AI) che usano Verilator e non comprano
  emulatori": non esclude i prototipi FPGA. Tachyum:
  - Verilator, prova forte (non fra le 7 deboli): `prove.csv` "Tachyum;verilator;1;github;https://github.com/Tachyum-Open-Source/fma-rtl"
    (`github-esito.csv`: "f_mul_add Verilator testbench");
  - IA e startup: `aziende-tutte.csv` "Tachyum;censimento-169;n;n;acceleratore datacenter;s"; file del 17/12
    (`emulatore-usa-canada.csv`) "fase_finanziamento: Series C"; TechRadar la chiama "US startup";
  - nessun emulatore comprato nominato: `gruppi-per-azienda.csv` "Tachyum;…;emulatore 0;fpga 1;B"; la sola fonte
    dice "Prodigy FPGA emulation system" proprio, "vendor non nominato" (Tachyum lo costruisce e lo vende, Business
    Wire 08/12/2020).
- **Effetto:** sulla riga del piano le aziende sono da 1 a 4 (Fractile e Tachyum se il sistema FPGA costruito in casa
  non conta come "emulatore comprato"; più Morphing Machines e Morse Micro), sempre tutte fuori dalla Cina. BASSO e non
  MEDIO: è un caso di confine (Tachyum chiama il suo sistema "emulation"), e il giudizio di In breve 4 ("mercato troppo
  piccolo con i soli test Verilator") non cambia.
- **Correzione:** nominare Tachyum come caso di confine, con il motivo, in riga 15-18, In breve 4 e §7.

### B2 — BASSO — La data della fase 6 nella riga di riferimento non conta le aggiunte del 17/12

- **Dove:** `MERCATO.md` righe 10-12 ("fine 12/03/2027 … le aggiunte del 18/12 la spostano di 3-5,5 giorni").
- **Prova:** `PIANO-v4.md:114-115`: "Le aggiunte del 17/12 ('corri da solo', cocotb, UVM) non sono in questo
  calendario"; `PIANO-v4.md:482-484`: "Sul cammino critico stanno invece regola ISA (2-3 h), parte 2 (6-10 h …) e C6
  (10-20 h …): 18-33 h, cioè fino a 2,25-4,1 giorni in più sulla fine del progetto con 8 h al giorno, fino a 9-17 giorni
  con il ritmo della fase 2". `lab/rtl-fpga/controllo-piano/risultato_calendario.txt` (da cui viene 3-5,5) non contiene
  le voci UVM/cocotb del 17/12 (`grep -i "uvm\|cocotb\|C6"`: nessuna riga).
- **Effetto:** la fine della fase 6 si sposta fino a circa 5,25-9,6 giorni con 8 h al giorno (3-5,5 + 2,25-4,1, somma
  mia, STIMATO), non 3-5,5. Non cambia nessun conteggio né il giudizio.
- **Correzione:** scrivere anche lo spostamento delle aggiunte del 17/12 (o "almeno 3-5,5 giorni").

### B3 — BASSO — Due conti aggiunti al giro 4 sono fatti a mano, non da un programma

- **Dove:** `MERCATO.md` riga 85 ("47,9% (103 su 215, conto a mano …)") e righe 278-280 ("3,20 $/h su 8.760 ore e
  14 $/h su 2.000 ore", "conto mio").
- **Prova:** `grep -n "Vendr\|28000\|47.9\|103" calcoli/*.py calcoli/*.awk` → nessuna riga; le uscite salvate non li
  contengono. `CLAUDE.md`: "Ogni calcolo: … fatto da un programma salvato con i dati, rifatto in un secondo modo
  indipendente". Precedente: al giro 2 il 45,6% "non stampato da un programma" è stato rilievo e spostato in
  `piccoli.py`. I numeri sono giusti (rifatti: 103/215 = 0,4791; 28000/8760 = 3,196; 28000/2000 = 14,0).
- **Correzione:** aggiungerli a `piccoli.py` e `piccoli.awk` (D senza Cadence/Synopsys; Vendr diviso su 8.760 e 2.000
  ore, confronto con L*).

### B4 — BASSO — §10 dice che le istanze gstack non hanno scritto registri gstack fuori dal repo: falso

- **Dove:** `MERCATO.md` righe 385-386: "Le istanze gstack non hanno lanciato telemetria, registri gstack fuori dal
  repo né Codex".
- **Prova:** `/root/.gstack/projects/Mircoguidetti-fenvix/timeline.jsonl` contiene
  `{"skill":"plan-ceo-review","event":"started",…,"session":"505-1797616728-422717f2","ts":"2026-12-18T17:58:49.034Z"}`:
  è la sessione del giro 4 (`07-plan-ceo-review-giro4.md`, intestazione: "SESSION_ID 505-1797616728-422717f2"); ci sono
  anche le sessioni `505-1797615766-2ed47309` e `505-1797616733-9fecbbdd`. `/root/.gstack/security/egress.jsonl`
  registra un controllo di versione verso `raw.githubusercontent.com` alle 17:42:47 ("sink":"update-check"). Li scrive
  `gstack-skill-start`, il preambolo della skill (anche questa istanza ne ha aggiunta una, `505-1797617180-c0a2ec51`).
  Niente telemetria (`TELEMETRY: off`), niente Codex: quella parte è vera.
- **Effetto:** nessun danno (file locali; il controllo di versione non manda dati del progetto); la frase però non è
  vera.
- **Correzione:** "non hanno lanciato telemetria né Codex; il preambolo di gstack scrive una riga di avvio in
  `~/.gstack` e fa un controllo di versione".

### B5 — BASSO — §11 e `STIMA-LAVORO.md` danno come misurati un'ora di fine e 5 giri non ancora avvenuti

- **Dove:** `MERCATO.md` righe 402-405 ("Tempo reale, da orologio: dalle 16:10 alle circa 18:45 UTC"; "i 5 giri di
  revisione … servono a questo"); `STIMA-LAVORO.md` ultima sezione ("il lavoro è stato rivisto da capo con 5 giri").
- **Prova:** i due file hanno data di modifica 18:05 (`find … -printf '%TH:%TM'`); `date -u` durante questo giro:
  `Fri Dec 18 18:08:23 UTC 2026`; il giro 5 era in corso (questo file). Anche l'inizio: i file
  `lab/rtl-fpga/mercato/fonti/semieng-*.txt` hanno ora 15:57-15:58, prima delle 16:10 dette ("stima scritta prima di
  partire, 16:10"). `CLAUDE.md`: "se non l'ho verificato, scrivo 'non l'ho verificato'".
- **Effetto:** solo sul resoconto del tempo (2,5 ore contro 23-31 stimate: la conclusione "molto meno della stima" non
  cambia).
- **Correzione:** scrivere l'ora di fine vera a fine giro 5 (e "dalle 15:52-15:57", o dire da dove viene 16:10); fino
  ad allora "previsto".

## Cose controllate senza rilievo

- Numeri di In breve 1-4, §1-§7 contro le uscite: gruppi, strumenti (16/118 … 34/116), pesi di D (48,4%, 45,6%,
  90,5%, 57,9%), 7 "sì" deboli su 16, tabelle di §6 (A/B, C, fase 2, OpenPiton8 con G 3,373), pareggi 1,58 e 2,43, L*,
  S 2,2 al prezzo medio (a mano: 65,895/29,911 = 2,203), incasso 0,85/2,5/5,1 M$, 5,84-7,19, riga 498 del piano (Piano
  B), U8 in `STIMA.md:200`, 1,40/2,14 (`STIMA.md:129-130`), 21,6-50,4 (`ANALISI.md:50`), 16,86 (`PREZZI.md:238`),
  44.620/133.860 (`PREZZI.md:49`), 5.479.795 porte di OpenPiton8 (`velocita-commerciale-verilator.csv`), 127 file e 7
  `uvm_config_db#(CFG_T)` (comandi in `RISULTATI-UVM.md`).
- Tabella di §10 contro 01-08 e `revisore-esterno.md`: tutti i C/A/M/B coincidono.
- In breve 3 "Su chip che scalano poco … andremmo 1,1-1,7 volte, e il cliente perderebbe": con G 2,30, GEM media e banco
  20% il prezzo massimo a prezzo 0 è +2,12 (guadagno minimo), ma al prezzo medio perde; §6 lo dice esatto ("intorno al
  pareggio a prezzo 0 e perde al prezzo medio"). Imprecisione già trattata al giro 4 (B2): non la riconto.

## Implementation Tasks

- [ ] **T1 (P3, umano ~15 min / CC ~3 min)** — MERCATO.md righe 15-18, In breve 4, §7 — nominare Tachyum come caso di
  confine sulla riga del piano (1-4).
  - Da: B1. Verifica: `grep -n Tachyum MERCATO.md` nelle tre parti.
- [ ] **T2 (P3, ~10 min / ~2 min)** — MERCATO.md righe 10-12 — aggiungere lo spostamento delle aggiunte del 17/12
  (fino a 2,25-4,1 g, `PIANO-v4.md:482-484`).
  - Da: B2. Verifica: lettura della riga.
- [ ] **T3 (P3, ~30 min / ~5 min)** — `calcoli/piccoli.py`, `piccoli.awk` — stampare 103/215 e Vendr su 8.760 e 2.000
  ore; citare le uscite in §1 e §6.
  - Da: B3. Verifica: i due programmi danno gli stessi numeri.
- [ ] **T4 (P3, ~10 min / ~2 min)** — MERCATO.md §10, §11 e STIMA-LAVORO.md — frase sui registri di gstack; ora di
  fine vera; inizio.
  - Da: B4, B5. Verifica: confronto con `timeline.jsonl` e con l'ora di fine del giro.

_No new tasks from Sections 3, 7, 9, 11._

## Riepilogo

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | file non tracciati; NO_REVIEWS; 13 comandi rifatti: identici |
  | Step 0               | HOLD; nessuna decisione nuova               |
  | Section 1  (Arch)    | 1 issue (B1)                                |
  | Section 2  (Errors)  | 5 capacità mappate, 3 GAPS (B1, B2, B3)     |
  | Section 3  (Security)| 0 issues, 0 High                            |
  | Section 4  (Data/UX) | 4 casi limite mappati, 1 non gestito (B1)   |
  | Section 5  (Quality) | 1 issue (B3)                                |
  | Section 6  (Tests)   | Diagram produced, 1 gap (B3)                |
  | Section 7  (Perf)    | 0 issues                                    |
  | Section 8  (Observ)  | 3 gaps (B3, B4, B5)                         |
  | Section 9  (Deploy)  | 0 risks                                     |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1 (B5)      |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (0 items)                           |
  | What already exists  | written (0B)                                |
  | Dream state delta    | written (0C)                                |
  | Error/rescue registry| 5 rows, 3 GAPS                              |
  | Failure modes        | 4 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted                      |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | assegnato a un'altra istanza (non qui)      |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (architettura, stato ideale, errori)      |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 rows, 2 unverified                      |
  +====================================================================+
```

Nella scala di `CLAUDE.md`: **0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO (B1-B5).** Correzioni del giro 4: giuste nei conti
e nei programmi (slang con l'avviso e `misto.sv`, OpenPiton8 con G 3,373, regola FPGA 34/116, Vendr, Cadence/Synopsys,
tabella di §10); la riga del piano (B1) e lo spostamento della fase 6 (B2) sono giusti ma incompleti; 47,9% e Vendr
sono a mano (B3).

## Esito

**PULITO** (zero CRITICO e zero ALTO provati). B1-B5 vanno corretti o scritti con il motivo, e le correzioni ripassano
da un revisore nuovo. Registro di gstack (`gstack-review-log`) non scritto da questa istanza (deciso da Claude, da
rivedere: il compito chiede di scrivere solo questo file); campi non salvati:
`{"skill":"plan-ceo-review","status":"issues_open","unresolved":0,"critical_gaps":0,"mode":"HOLD_SCOPE",
"scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"b249430"}`.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 5 (giri 1-5; non registrati nel registro di gstack) | ISSUES OPEN (non registrato) | mode: HOLD_SCOPE, 0 critical gaps; giro 5: 0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO |
| Outside Review | istanza Claude separata (Codex non installato) | Independent 2nd opinion | — | non in questa istanza | no completed external review in questa istanza |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** revisore esterno assegnato a un'altra istanza di Claude; in questa istanza nessuna revisione
  esterna completata.
- **VERDICT:** per `CLAUDE.md` PULITO (0 CRITICO, 0 ALTO); per la skill ISSUES OPEN (5 BASSO aperti); eng review
  required (per la skill; per `CLAUDE.md` il secondo controllo è la skill `review` e il revisore esterno).

NO UNRESOLVED DECISIONS
