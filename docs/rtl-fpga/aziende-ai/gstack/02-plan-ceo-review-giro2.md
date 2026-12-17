# Revisione gstack `plan-ceo-review`, giro 2, di `ANALISI.md` (aziende di chip per l'IA)

- **Skill:** gstack `plan-ceo-review` (SKILL.md v1.0.0; `sections/preamble.md`, `sections/review-sections.md` letto per intero, `sections/checklist.md`), seguita a mano.
- **Versione di gstack:** 1.112.1.0 (`/root/.claude/skills/gstack/VERSION`).
- **Avvio:** Thu Dec 17 14:00:20 UTC 2026 (`date -u`).
- **Modalità:** HOLD SCOPE (scelta esplicita nella richiesta). Profondità: strategia e verifica dei dati (è un'analisi, non un piano di codice).
- **Documento rivisto:** `docs/rtl-fpga/aziende-ai/ANALISI.md` (commit `b2fde77a`), con `FONTI-GREZZE.md`, `calcoli/` e i due rapporti del giro 1 (`gstack/01-plan-ceo-review.md`, `gstack/revisore-esterno.md`).
- **File toccati:** solo questo file nuovo. Nessun file esistente modificato.
- **Ai punti di decisione** ho scelto la raccomandazione, segnata "deciso da Claude, da rivedere" (eccezione motivata: telemetria, sotto).

## Riepilogo dei rilievi

| Voto | Quanti | Codici |
| --- | --- | --- |
| CRITICO | 0 | - |
| ALTO | 2 | A1, A2 |
| MEDIO | 4 | M1-M4 |
| BASSO | 10 | B1-B10 |

In breve:
- **A1 (ALTO):** il numero che il documento chiama "decisivo" (il nostro tempo di compilazione) è preso da un budget di ore-macchina (60 h), mentre nel repo c'è una misura vera del nostro compilatore: Rocket a 64 core in 0,61-0,75 h. Con la misura il margine contro l'emulatore è 0,74-1,83 miliardi di cicli, non zero. Il documento presenta come "non dimostrato" un risultato già vicino alla tesi.
- **A2 (ALTO):** il "posto in mezzo" (blocchi e sottosistemi) non dice che il nostro vantaggio su Verilator cresce con la taglia del design: con il metodo di riferimento (Parendi) sui design piccoli si va 0,5 volte il miglior Verilator. Manca la condizione di taglia.
- **M1-M4:** due correzioni del giro 1 fatte a metà (lista "Per chi" di I5; scheda Positron), il secondo modo del conto delle ore che non esiste, e la tabella §7 che dice "corretti tutti".

---

## Preambolo (cosa è successo con gli script)

- `gstack-skill-start` ha girato: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, `BRANCH: claude/agenti`, `SESSION_ID: 538-1797516231-6ab63df6`.
- Blocco "telemetry-prompt": la raccomandazione della skill è "A, attivare". **Non l'ho attivata e non ho toccato la configurazione** (deciso da Claude, da rivedere): mandare dati fuori è un consenso che può dare solo Mirco, e la richiesta vieta di cambiare file esistenti. La telemetria resta `off`.
- Blocco "first-loop-tip": riportato qui e basta (suggerisce `/office-hours` → `/review` → `/gstack-ship`).
- Controllo del documento di progetto (`gstack-design-doc-find`): nessuno trovato. Offerta di `/office-hours`: **B, saltare** (deciso da Claude, da rivedere: è una revisione di un documento già scritto, giro 2).
- Apprendimenti: `cross_project_learnings` non impostato. Raccomandata A; **deciso da Claude, da rivedere: A, ma la configurazione non l'ho scritta** (stesso motivo del giro 1). `gstack-learnings-search --limit 10`: nessun risultato.
- Contesto "brain": non caricato (nessuna cache, come al giro 1).
- `gstack-decision-search --scope branch --recent 50`: vuoto. `gstack-review-read`: `NO_REVIEWS`. `gstack-tasks prior --phase ceo-review`: `PRIOR_TASKS: none`.
- Ricerca web: `aside` non installato (`NEEDS_ASIDE`); ho usato WebFetch per verificare citazioni (Olix, Groq ISCA 2020, GitHub tt-oca-harness). Il panorama (strato 1-3) del giro 1 resta valido e non l'ho rifatto.
- Nota di onestà sul preambolo: in un comando ho usato `env | grep -c CODEX_` (solo un conteggio, risultato `0`); il preambolo vieta `env`. Nessun valore è stato stampato.
- Log, telemetria, metriche, task JSONL: **non scritti, non salvati** (la richiesta vieta di toccare file esistenti; i campi sono in fondo).

## Controllo del sistema (prima del passo 0)

- `git log --oneline -10`: ultimo commit `b2fde77a` ("aziende-ai: analisi delle 13 aziende ..., correzioni del giro 1"). `git status`: pulito. Nessuno stash. Nessun `TODOS.md`.
- Letti: `CLAUDE.md`, `PIANO-v4.md` §2 e fase 4, `HANDOFF.md` §3, `PIANO-revisione.md` §4, i memo e i file citati dal documento (elenco nella sezione 5).
- Nessuna interfaccia utente: sezione 11 `SKIPPED (no UI scope)`.

### Conti rilanciati (richiesti)

```
python3 -I calcoli/conta.py calcoli/aziende.csv > /tmp/c1.txt   -> rc=0
awk -f calcoli/conta.awk calcoli/aziende.csv > /tmp/c2.txt      -> rc=0
python3 -I calcoli/ore.py > /tmp/c3.txt                          -> rc=0
diff /tmp/c1.txt calcoli/risultato_conta.txt      -> uguale
diff /tmp/c2.txt calcoli/risultato_conta_awk.txt  -> uguale
diff /tmp/c3.txt calcoli/risultato_ore.txt        -> uguale ("minimo 37 massimo 65")
diff /tmp/c1.txt /tmp/c2.txt -> numeri uguali; formato diverso (vedi B5)
```

Numeri del testo confrontati con l'uscita: 21,6 / 28,1 / 50,4 / 71,9 volte; N* con compilazione 26 s - 40 min sulle 5 coppie Palladium = 7,488e8 - 1,888e9 (testo: 0,75-1,89 miliardi, 7,5-18,9 h); a 8 h 0 - 1,049e9 (testo: 0-1,05); a 60 h 0; totali della tabella §2 (8, 5, 8, 12, 9, 3, 2, 3, 11, 12, 8, 1, 10). **Tutti uguali.** Ore §5 sommate a mano: I1 5-7 + 3-7 = 8-14; I3 4-8 + 4-6 = 8-14; I5 2-3 + 3-5 = 5-8: uguali al testo.

---

## Controllo dei rilievi del giro 1 (uno per uno)

| Rilievo | Cosa chiedeva | Stato al giro 2 | Prova |
| --- | --- | --- | --- |
| gstack A1 | 11/13 emulatore, non 12; Olix | **corretto** | §1 punto 1; `risultato_conta.txt`: `emulatore: 11 su 13` |
| M1 | dire che il campione non è il cliente del piano | corretto | §1 punto 2 |
| M2 | compilazione di Parendi non nostra | corretto nel testo, **ma la cifra nuova (60 h) è sbagliata di natura** | vedi A1 |
| M3 | 71,9 è il flusso FPGA | corretto | §1 punto 3, §3 |
| M4 | 3 celle CSV senza fonte | CSV corretto; **lista "Per chi" di I5 no** | vedi M1 |
| M5 | matrice sistolica contata in due modi | CSV e tabella corretti; **scheda §4.5 no** | vedi M2 |
| M6 | criterio di I1 | corretto ("almeno 4 volte") | §5 I1 |
| M7 | I3 non parte su Gemmini piccolo | corretto (piano B 4-6 h nel totale) | §5 I3, `ore.py` |
| M8 | I5 confine largo, numero di bit | corretto (confine TileLink, 8.000 bit/ciclo detti) | §5 I5 |
| M9 | I4 e `$readmemh` | corretto (I4 tolta) | §5 "Cosa non propongo" |
| B1 | ore di corsa nel programma | corretto | `conta.py` stampa le ore |
| B2-B3, B5-B7, B9-B12 | dettagli | corretti | letti nel testo |
| B4 | Olix nel file vecchio | corretto (segnalato in §2) | §2 |
| B8 | debug B già fatto | **a metà** | vedi B4 di questo giro |
| Revisore ALTO 1 | I4 non fattibile | corretto (tolta) | §5 |
| Revisore ALTO 2 | 2.000 kHz non è Palladium | corretto in §1.3, §3, §5; **residuo in §1.6** | vedi B1 |
| Revisore MEDIO 1-2 | 12/13; SV-UVM su Verilator | corretti | §1, §4.4 |
| Revisore BASSI | tab. IV, Cerebras/Groq, citazioni, Positron | corretti nel CSV e nelle citazioni; **I5 no** | vedi M1; citazione Olix verificata parola per parola (WebFetch 17/12) |

---

## Passo 0

### 0A. La premessa
- **Problema vero:** capire se queste 13 aziende sono clienti, dove ci mettiamo con loro e quali prove a 0 € rendono l'offerta credibile.
- **Risultato voluto:** una scelta per Mirko (§6 punto 1) e un ordine di prove (§6 punto 2).
- **Costo del non fare niente:** basso (è ricerca); alto se la scelta di posizionamento poggia su un numero sbagliato, e qui il numero decisivo (compilazione) è preso male (A1) e manca una condizione (A2).
- **Risolve il problema o un'ombra?** Lo risolve quasi tutto: dati, tabella, schede e conti sono verificati e coerenti. La conclusione "in mezzo" è giusta come direzione ma è scritta più debole del dato (A1) e senza la condizione di taglia (A2).

**Tabella delle premesse**

| Premessa | Affermazione | Prova | Esito |
| --- | --- | --- | --- |
| P1 | 11/13 nominano un emulatore | `risultato_conta.txt` | vera |
| P2 | "il nostro tempo di compilazione ... va misurato"; "oggi il piano la stima a 60 h" | `PIANO-v4.md:411`; `PIANO-revisione.md:73`; `fase2/CATENE-MUX.md:25` | **falsa come etichetta**: 60 h è un budget di macchina; esiste una misura (A1) |
| P3 | posto "in mezzo": blocchi e sottosistemi | `lab/rtl-fpga/dati/parendi_tab3.csv`; memo 14-12 r.166-167 | **manca la condizione di taglia** (A2) |
| P4 | il chip intero non entra nelle 8 FPGA | Synopsys (16 ZeBu per Sohu) | STIMATO, dichiarato come tale: ok |
| P5 | 37-65 h per le prove | `ore.py` | conto giusto; secondo modo assente (M3) |

`unverified=0` (ogni premessa ha una prova sopra).

### 0B. Cosa c'è già nel repo (e righe REALITY)

| Pezzo dell'analisi | Cosa esiste | Riusato dal documento? |
| --- | --- | --- |
| tempo di compilazione nostro | `fase2/CATENE-MUX.md:25` (64 core: 2.004 s), `fase2/SPOSTA.md:61` (2.359 s), `fase2/FRA-FPGA.md:279` (2.058 s), `lab/rtl-fpga/fase1/risultati/misura-core-64.txt` (elaborazione 54 s, conversione 144 s) | **no** (A1) |
| crescita della compilazione con N (I1) | `fase2/COMPILATORE.md:62` (Rocket grande 1 core, 107 s), misure a 64 e 80 core (`misura-core-64.txt`, `misura-core-80.txt`: conversione 144 s e 181 s) | **no** (B8) |
| vantaggio contro Verilator per taglia | `lab/rtl-fpga/dati/parendi_tab3.csv` | **no** (A2) |
| divisione fissata (I5) | `lab/rtl-fpga/fase2/compilatore/dividi_fpga.py:58` `fissa=None` | sì |
| Rocket a N core (I1, I2) | `lab/rtl-fpga/fase1/rocket/FnxRocket.scala:46-49` (`FnxMultiProvaConfig`, `FNX_CORE`), `misura_core.sh` | sì |
| knock-out (I2) | `idee-fable/RISULTATI-TEST3-DUE-ROCKET.md:19-22`, `RISULTATI-RISVEGLIO.md:25` | sì, numeri giusti (16%, 1,19, 1,095) |
| debug a fotografia (I6) | `fase2/DEBUG-A.md`, `fase2/DEBUG-B.md` §9 (MISURATO) | in parte (B4) |
| cocotb (I7) | `testbench-clienti/STIMA.md` §3 (42-67 h), §4 riga U6 (più clock) | sì |

Righe REALITY (`gstack-plan-reality rows --phase ceo`):

```
REALITY: premise-table finding 5 premesse, unverified=0; P2 e P3 sbagliate o incomplete (A1, A2) docs/rtl-fpga/aziende-ai/ANALISI.md:46-53
REALITY: already-done finding misure di compilazione del nostro compilatore già nel repo e non usate docs/rtl-fpga/fase2/CATENE-MUX.md:25
REALITY: surface-check pass comandi dei calcoli rilanciati, uscite uguali ai file salvati; funzioni e configurazioni citate esistono lab/rtl-fpga/fase2/compilatore/dividi_fpga.py:58
REALITY: binding-decisions pass nessuna decisione registrata (gstack-decision-search vuoto); regole di CLAUDE.md rispettate salvo il secondo modo del conto delle ore (M3) CLAUDE.md:36
REALITY: numbers finding tutti i numeri rifatti; 60 h etichettata come stima ma è un budget (A1); ore senza secondo modo (M3) docs/rtl-fpga/PIANO-v4.md:411
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/aziende-ai/ANALISI.md:3-5
REALITY: pr-count pass documento di ricerca: nessuna PR prevista; nessun .gstack/ship-policy.json, quindi vale il default (una PR per ondata) docs/rtl-fpga/aziende-ai/ANALISI.md:1
```

### 0C. Dove porta (stato ideale a 12 mesi)

```
  OGGI                              QUESTO DOCUMENTO                       FRA 12 MESI
  cliente del piano: startup  --->  13 aziende IA lette; posto "in    ---> offerta con 2 posti scritti nel piano:
  con Verilator, senza              mezzo" proposto; 6 prove a 0 €         (1) chi usa Verilator, (2) regressioni
  emulatore                         ordinate                               "in mezzo" con soglia di taglia e
                                                                           tempo di compilazione MISURATO su lr10
```
Il documento va nella direzione giusta. Mancano due pezzi perché il punto (2) sia vendibile: il tempo di compilazione detto con il dato misurato (A1) e la soglia di taglia (A2).

Nessuna scelta d'approccio aperta prima di 0E: "No new approach decision was needed".

### 0E. Modalità
`Mode: HOLD SCOPE; approved decisions: none.` (uscita di `gstack-ceo-mode-handoff "HOLD SCOPE" --decisions "none"`). Provenienza: scelta esplicita nella richiesta ("modalità HOLD SCOPE"), nessuna domanda fatta. Applicazione: nessuna espansione; si controlla che il documento regga le sue conclusioni e le sue prove.

### 0G. Analisi HOLD SCOPE
1. **Complessità:** 1 documento, 6 prove, 3 programmi. Niente da togliere.
2. **Minimo per l'obiettivo:** correggere A1 e A2 (due paragrafi di §1 e §6), M1-M4 (righe singole). Nessuna prova nuova serve per correggerli: i dati sono già nel repo.
3. **Invarianti:** etichette su ogni numero; ogni conto in un programma e rifatto in un secondo modo (CLAUDE.md); niente prove senza il sì di Mirco. Il secondo vincolo è rotto da M3.

Nessuna voce da rimandare.

### 0I. Interrogazione nel tempo (per chi farà le prove)

```
  ORA 1 (basi):        I7 passo 0 è lettura pura: serve sapere quanti clock ha SMC (il convertitore si ferma con più clock: FNX-IR.md §5).
  ORE 2-3 (logica):    I1 passo 1: ci sono già due punti (1 core 107 s, 64 core 2.004 s) ma con k e F diversi: rifarli con gli stessi k e F, se no il rapporto non vale (B8).
  ORE 4-5 (insieme):   I5: KaHyPar ha un epsilon (0,03): la divisione fissata sul confine delle tile può essere sbilanciata; confrontare a carico uguale.
  ORE 6+ (prove):      I2: il criterio "si avvicina a (N−1)/N" non ha un numero (B9): fissarlo prima di correre.
```
Sforzo: le prove restano 37-65 h di lavoro di Claude (STIMATO dal documento); gruppo umano non stimato.

---

## Sezioni di revisione

**Perimetro attuale:** HOLD SCOPE, nessuna riga approvata, nessuna espansione. Tutti i rilievi sono "da correggere nel documento" e restano in attesa di Mirko.

### Sezione 1: Architettura (struttura del ragionamento)

```
 FONTI (web) --> FONTI-GREZZE --> aziende.csv --> conta.py / conta.awk --> tabella §2, §1 punto 1
                                                                       \
 repo (PIANO, memo, fase1, fase2) -------------------------------------> §1 punti 2-4, §3 conto N*
                                                                       /
                                            ore.py ------------------> §6 punto 2
 §2 + §3 + §4 --> §5 idee (I1..I7) --> §6 scelta per Mirko
```
Il punto debole è la freccia "repo → §1 punto 3": il documento prende dal piano un budget (60 h) e non prende le misure della fase 2 (A1); e prende il 27,8 kHz di lr10 per un "posto in mezzo" fatto di blocchi più piccoli di lr10 (A2).

**A1 (ALTO). Il tempo di compilazione "che decide la strada" è preso da un budget, mentre nel repo c'è una misura del nostro compilatore che dà ragione alla tesi.**
- Dove: §1 punto 3 ("con le 60 h stimate in `../PIANO-v4.md` per il SoC grande ... il margine è **zero**"; "oggi non è dimostrato"), §3 limite (d) ("la nostra compilazione su questi chip non è misurata ... il nostro piano stima 60 h"), §6 punto 1 ("oggi il piano la stima a 60 h sul SoC grande").
- Prova 1, cosa sono le 60 h: `PIANO-v4.md:411`: "SoC grande compilato su r7i.8xlarge (60 h) | 2,5 g | questa macchina ha 15 GB, ne servono 256; 60 h di macchina sono 2,5 giorni". L'origine è `PIANO-revisione.md:73`: "Prima correzione: istanza r7i.8xlarge per 60 h, 127 $", nata da un rilievo sulla **memoria** (Parendi fino a 55 GB, Verilator fino a 1.043 GB). È un affitto di macchina per il lavoro della fase, non la durata stimata di una compilazione.
- Prova 2, misure nel repo (MISURATO dagli altri thread, questa macchina, 4 core):
  - `docs/rtl-fpga/fase2/CATENE-MUX.md:23-25`: "64 core, F = 8, k 256 per FPGA ... Compilazione 2.004 s."
  - `docs/rtl-fpga/fase2/SPOSTA.md:61`: "ricompilare il 64 core (2.359 s)"; `FRA-FPGA.md:279`: "compilazione 2.058 s".
  - `lab/rtl-fpga/fase1/risultati/misura-core-64.txt`: elaborazione 54 s, conversione 144 s (in un'altra corsa 298,4 s); 1.517.711 operazioni.
  - Totale dalla modifica dell'RTL al programma: 54 + 144 + 2.004 = 2.202 s = **0,61 h**; 54 + 298,4 + 2.359 = 2.711 s = **0,75 h**.
- Prova 3, conto (programma in `/tmp/giro2/nstar.py`, stessa formula di `conta.py`; rifatto in awk con N* = dC·f_noi·f_emu/(f_emu − f_noi)), sulle 5 coppie Palladium della §3:
  ```
  64core min: C_noi=0.61 h  N* min 7.544e+08 max 1.825e+09  ore nostre 7.5-18.2
  64core max: C_noi=0.75 h  N* min 7.400e+08 max 1.810e+09  ore nostre 7.4-18.1
  lr10 lin min: C_noi=1.97 h  N* min 6.156e+08 max 1.682e+09  ore nostre 6.2-16.8
  lr10 lin max: C_noi=2.43 h  N* min 5.691e+08 max 1.634e+09  ore nostre 5.7-16.3
  awk: C_noi=0.61 h N* 7.544e+08-1.825e+09 | 0.75 h 7.400e+08-1.810e+09 | 1.97 h 6.156e+08-1.682e+09 | 2.43 h 5.691e+08-1.634e+09
  ```
  Righe "lr10 lin" = STIMATO: 64 core scalato in modo lineare alle operazioni di lr10 (4,89 M, STIMATO in `fase2/NUMERI.md:59`; 4,89 M / 1,518 M = 3,22 volte).
- Lettura: con il compilatore di oggi, misurato, il margine contro Palladium è 0,74-1,83 miliardi di cicli (circa 7-18 ore di corsa nostra), quasi uguale a quello che il documento calcola con i tempi di Parendi; anche scalando a lr10 resta 0,57-1,68 miliardi. Il documento dice invece "margine zero" e "non dimostrato".
- Limiti di questa prova (da scrivere accanto): il 64 core non è lr10 né un chip IA; la scala lineare è una stima; la misura è su questa macchina (4 core, 15 GB) e lr10 non ci sta in memoria; la velocità 27,8 kHz resta un traguardo, non una misura.
- Perché ALTO: è il numero che il documento stesso chiama decisivo (§1 punto 3: "il nostro tempo di compilazione è il numero che decide questa strada") e regge la condizione posta a Mirko in §6 punto 1. Scritto così, presenta come fallimento possibile un risultato già vicino all'obiettivo, contro la regola di CLAUDE.md "Mai presentare un risultato vicino come un fallimento".
- Correzione proposta (in attesa): in §1 punto 3, §3 (d) e §6 punto 1, sostituire "60 h stimate" con il dato misurato (0,61-0,75 h sul Rocket a 64 core, MISURATO, file sopra) e la stima per lr10 (circa 2-2,4 h se lineare, STIMATO); dire che 60 h sono ore di macchina affittata nel piano, non la durata di una compilazione; mettere le righe nuove in `conta.py` e `conta.awk`.

**A2 (ALTO). Il "posto in mezzo" (blocchi e sottosistemi) non dice che il nostro vantaggio su Verilator dipende dalla taglia, e sui design piccoli manca.**
- Dove: §1 punto 2 ("Il posto possibile è **in mezzo** ... blocchi e sottosistemi, regressioni che ripartono a ogni modifica dell'RTL. Lì l'emulatore paga la compilazione e la coda, e Verilator paga la velocità"), §6 punto 1 ("dalla modifica al risultato prima, sui blocchi").
- Prova 1, Parendi (il metodo a cui ci confrontiamo; tab. 3 nel repo), velocità Parendi / miglior Verilator, comando `python3 -I` sul file `lab/rtl-fpga/dati/parendi_tab3.csv`:
  ```
  sr2 0.52; sr3 1.08; sr4 1.55; sr5 2.1; ... sr15 3.44; lr2 0.49; lr3 0.96; lr4 1.31; lr5 2.13; ... lr9 3.6; lr10 4.13
  ```
  Sui design piccoli (sr2, lr2) il metodo va **la metà** del miglior Verilator; sopra 3 volte solo da sr7 e lr8 in su.
- Prova 2: `docs/memos/rtl-fpga-verifica-14-12.md:166-167` (WaferSim): "anche qui il vantaggio cresce con la dimensione"; `HANDOFF.md` §3: Manticore "1,58× il miglior Verilator di media su benchmark piccoli".
- Prova 3: il nostro traguardo 27,8 kHz è su lr10, "circa 20 milioni di porte" (`PIANO-v4.md:40-41`; memo r.149). Il conto N* di §3 usa 27,8 kHz anche per blocchi e sottosistemi: vale solo se il blocco è della taglia di lr10 o più.
- Perché ALTO: è la proposta a Mirko (§6 punto 1). Per un blocco piccolo il concorrente non è l'emulatore ma Verilator sulla loro macchina, e lì oggi non abbiamo vantaggio. Non è un motivo per togliere il posto "in mezzo": un sottosistema di un chip da 1-2 miliardi di porte può superare i 20 milioni (STIMATO, nessuna fonte sulle taglie dei loro sottosistemi).
- Correzione proposta (in attesa): scrivere in §1 punto 2 e §6 punto 1 la condizione "sottosistemi grandi almeno quanto lr8-lr10 (milioni di porte); sotto, Verilator basta", con la riga di Parendi come prova, e dire che la taglia dei sottosistemi di queste aziende non è pubblica.

**Esito sezione 1:** 2 rilievi (A1, A2).

### Sezione 2: Mappa degli errori (dove l'analisi può sbagliare in silenzio)

| Capacità | Cosa può andare storto | Classe | Preso? | Chi lo vede |
| --- | --- | --- | --- | --- |
| repo → testo | numero preso da un budget come se fosse una stima della durata | NUMERO_DI_ALTRA_NATURA | **N ← GAP** | nessuno; Mirko legge "margine zero" (A1) |
| repo → testo | misura esistente non cercata | DATO_IGNORATO | **N ← GAP** | nessuno (A1, B8) |
| traguardo → caso d'uso | velocità di lr10 usata per design più piccoli | FUORI_DOMINIO | **N ← GAP** | nessuno (A2) |
| CSV → idee | lista "Per chi" scritta a mano, non dal CSV | LISTA_A_MANO | **N ← GAP** | nessuno (M1) |
| correzione → altri punti | correzione fatta in un posto e non negli altri | CORREZIONE_PARZIALE | N | (M1, M2, B1, B4) |
| conto → secondo modo | secondo modo dichiarato ma assente | VERIFICA_DICHIARATA_NON_FATTA | N | (M3) |
| testo dei conti | numero copiato male | TESTO_DIVERSO_DAL_CONTO | sì | diff e confronto rifatti: tutto uguale |

Rimedio per i GAP (per chi corregge): le liste "Per chi" generate da `conta.py` (già stampa i nomi); un `grep` di ogni numero di §1 e §6 nei file `risultato_*.txt`; per ogni numero preso dal repo, la riga "che cos'è" (misura, stima, budget).

**Esito sezione 2:** 7 classi, 4 GAP.

### Sezione 3: Sicurezza e minacce
Il documento non ha codice né credenziali; contiene solo fonti pubbliche; rispetta "niente contatti" (§6 punto 3). Nessun rilievo. "No issues found."

### Sezione 4: Flussi dei dati e casi limite

```
 FONTE -> FONTI-GREZZE -> CSV (1/0/n) -> conta.py/awk -> tabella §2 -> liste "Per chi" (§5, a mano)
                                 |                                         |
                                 | n contato come non-1 (ok)               | Cerebras dentro, Groq fuori (M1)
                                 | riscv: Positron 0, gli altri n (B3)     | Positron "non tile" nella scheda (M2)
```
- Ombra "n": gestita bene (`n` non conta come 1).
- Ombra "fonte tolta": dichiarata (Positron, Cerebras).

**M1 (MEDIO). I5 "Per chi" contraddice il CSV: c'è Cerebras (multi_chip = n) e manca Groq (multi_chip = 1).**
- Prova: `risultato_conta.txt`: `multi_chip: 8 su 13 -> Etched,SambaNova,Tenstorrent,Positron,Olix,Groq,Lightmatter,CelestialAI`. ANALISI §5 I5: "Per chi: Etched ..., SambaNova ..., Positron ..., Tenstorrent ..., Olix ..., Lightmatter, Celestial AI, Cerebras". Il titolo dice "8 aziende su 13" (giusto), la lista no.
- È il rilievo M4 del giro 1 ("I5 ... mette Cerebras fra i 'Per chi'") e il BASSO del revisore su Groq e C2C, corretti nel CSV ma non qui. La fonte di Groq c'è: ISCA 2020, "Chip-to-chip (C2C) modules provide Send and Receive primitives for exchanging 320-byte vectors between a pair of chips" (WebFetch 17/12).
- Correzione: togliere Cerebras, mettere Groq (moduli C2C).

**M2 (MEDIO). La scheda di Positron dice ancora "non tile ripetute", contro tabella, CSV e I1.**
- Prova: §4.5 "**Fenvix:** poco a livello di chip intero (un solo blocco grande, non tile ripetute)"; tabella §2 "1 (matrice sistolica)"; CSV `Positron;...;tile_ripetute=1`; I1 "Per chi" contiene Positron; §2 "una matrice sistolica conta come blocchi ripetuti, quindi anche Positron".
- È il rilievo M5 del giro 1 corretto a metà.
- Correzione: in §4.5 scrivere I1 (matrice 512×512 di PE uguali) accanto a I5.

**Esito sezione 4:** 2 ombre, 2 rilievi (M1, M2) più B3.

### Sezione 5: Qualità (coerenza interna e file citati)

File del repo citati: esistono tutti (`ls` su 15 percorsi: tutti OK; `testbench-clienti/aziende.csv` è in `lab/`, ed è citato giusto). Contenuti controllati e giusti: `PIANO-v4.md:36-41` (riga "cosa vendiamo", 27,8 kHz), `PIANO-v4.md:178` (quota F2 rischio più grosso), `HANDOFF.md` §3 ("Il punto aperto più grande è la comunicazione tra le 8 FPGA"), `FnxRocket.scala:46-49`, `dividi_fpga.py:58,184`, `PIANO-GEMMINI.md:18` ("solo WS"), `FNX-IR.md` §5 (`$readmemh` fuori supporto), `converti.py:977` ("non supportato in v0"), `REGISTRO-GSTACK.md:50` (S8h, `WithBootROMFile`) e `:56` (S8l), `RISULTATI-TEST3-DUE-ROCKET.md:19-22`, `RISULTATI-RISVEGLIO.md:25`, memo 14-12 r.57, 166-170, `STIMA.md` §3 (42-67 h) e §4 riga U6. Citazioni web verificate oggi: Olix ("verifying designs operating in GHz-class clock domains, including CDC/RDC analysis", nessuna emulazione nella pagina), Groq ISCA ("deterministic and precisely predictable", "to the cycle", C2C), Tenstorrent tt-oca-harness ("AXI-over-UCIe Bridge (AoU)", Apache-2.0, sottosistemi `smc`, `sep`, `smu`, `dtp`).

**M3 (MEDIO). Il conto delle ore dice "rifatto con awk: stesso risultato", ma il secondo modo non esiste.**
- Prova: §6 punto 2: "Totale STIMATO 37-65 h ... (conto in `calcoli/ore.py`, rifatto con awk: stesso risultato)". `ore.py` (488 byte) ha nel commento "Secondo modo: somma in awk sotto", ma dopo c'è solo il codice Python; `ls calcoli/`: nessun file awk per le ore; `risultato_ore.txt` ha una riga sola ("minimo 37 massimo 65").
- Regola: CLAUDE.md "Ogni calcolo: ... fatto da un programma salvato con i dati, rifatto in un secondo modo indipendente". La somma è giusta (rifatta a mano sopra), ma la frase dichiara una verifica che non è salvata.
- Correzione: aggiungere la somma in awk (in `ore.py` come scritto, o in un file a parte) e il suo risultato.

**M4 (MEDIO). La tabella §7 dice "corretti tutti" per il giro 1, ma tre correzioni sono a metà.**
- Prova: §7, riga giro 1: "corretti tutti (M1 ..., M4-M5 celle del CSV, ...)" e per il revisore "corretti tutti". Restano aperti: M1 di questo giro (residuo di M4 e del BASSO del revisore), M2 (residuo di M5), B4 (residuo di B8), B1 (residuo dell'ALTO 2 del revisore).
- Perché MEDIO: Mirko legge lo stato della revisione da quella tabella.
- Correzione: dopo le correzioni del giro 2, scrivere la riga del giro 2 con lo stato vero.

**Esito sezione 5:** 2 rilievi (M3, M4) più B1, B2, B5, B7, B10.

### Sezione 6: Prove (le idee della §5 sono provabili come scritte?)

| Idea | Prova che fallirebbe se sbagliata | Fattibile con il codice di oggi? | Problema |
| --- | --- | --- | --- |
| I1 | sì (≥ 4 volte; VCPL ≤ +5%) | passo 1 sì (`FnxMultiProvaConfig`, `misura_core.sh`); passo 2 incerto (dichiarato) | dati già presenti non usati; "tempo quasi fermo" senza etichetta (B8) |
| I2 | sì (stato uguale ogni ciclo) | sì, con un programma nuovo per fermare gli hart (detto) | criterio senza numero (B9) |
| I3 | sì (< 10% VCPL) | piano B sì; Gemmini di serie non provato (detto) | nessuno |
| I5 | sì (≥ 30% bit in meno a VCPL ≤ +5%) | sì (`fissa`) | "Per chi" (M1) |
| I6 | sì (≥ 5 volte) | dopo Gemmini (detto); parte B del debug già fatta | ore non riviste (B4) |
| I7 | sì (uguale a Verilator a ogni ciclo) | passo 0 sì; passo 1 dipende dai clock (detto) | nessuno |

Prova "per una notte tranquilla": tutte confrontano con Verilator ciclo per ciclo. Prova ostile: I5 sul confine TileLink (già scelta, non vince per costruzione). Prova del caos: I2 con le interruzioni (piano B).

**Esito sezione 6:** nessun rilievo sopra BASSO (B4, B8, B9).

### Sezione 7: Prestazioni
Nessun codice nuovo. I numeri di velocità sono in A1 e A2. Le misure di I1 a N = 8 stanno nella macchina (64 core sta sotto il tetto di 10,7 GB: `fase1/RISULTATI-fase1.md:34`). Nessun rilievo nuovo.

### Sezione 8: Osservabilità
Per un documento: si vede da dove viene ogni numero? Sì per i conti (`diff` vuoti). No per le celle del CSV (nessuna colonna fonte: B6) e per i numeri presi dal repo senza dire che cosa sono (A1). Nessun rilievo nuovo oltre a quelli.

### Sezione 9: Uscita verso Mirko
- Il documento passa a Mirko con una scelta (§6 punto 1). Con A1 e A2 la scelta è giusta di direzione ma la condizione è scritta male (troppo pessimista sulla compilazione, senza soglia sulla taglia).
- Ritorno indietro: si corregge con un nuovo giro; nessun file del motore toccato.
- Nessun rilievo nuovo.

### Sezione 10: Traiettoria
- Debito: liste scritte a mano che si staccano dal CSV (M1); secondo modo dichiarato e non fatto (M3).
- Reversibilità: 5/5.
- Fra 12 mesi: chiaro, se le due condizioni (compilazione misurata, taglia) sono scritte in §1.

### Sezione 11: Design e interfaccia
SKIPPED (no UI scope).

---

## Rilievi BASSI (con prova)

- **B1.** §1 punto 6: "lì l'emulatore va 20-70 volte più veloce di noi". Il resto del documento dice 21,6-50,4 (Palladium) e 71,9 (FPGA con 24 h): `risultato_conta.txt`. "20-70" mescola i due flussi e arrotonda: residuo dell'ALTO 2 del revisore. Correzione: "21,6-50,4 volte (Palladium; 71,9 con l'emulatore su FPGA)".
- **B2.** §1 punto 6: "Lightmatter, Celestial AI: modelli RNM/AMS". RNM e AMS sono solo nell'annuncio di Lightmatter (`FONTI-GREZZE.md`, Lightmatter: "RNM e AMS"); per Celestial AI le note dicono "SV/UVM, Xcelium/VCS/Questa, Palladium/Protium, ZeBu, Veloce, Python, CI"; CSV `CelestialAI ... analogico=0`. Celestial resta fuori per la fotonica, non per RNM/AMS.
- **B3.** "RISC-V dentro 12 chip su 13 (non trovato: 'n' nel CSV)": nel CSV Positron ha `riscv=0` (Armv9), quindi le "n" sono 11. In più l'annuncio DV di FuriosaAI nomina "sottosistemi ARM/RISC-V" (`FONTI-GREZZE.md:44`) e il CSV ha `n`: va detto perché (verifica di sottosistemi, non core nel chip).
- **B4.** I6: "la parte A è già fatta e misurata ...; la parte B è in `../fase2/DEBUG-B.md`". La parte B (fotografie periodiche e rigioco in Verilator) è già fatta e MISURATA: `DEBUG-B.md` §9 "Risultati (MISURATO, 17/12/2026, `lab/rtl-fpga/fase2/risultati/debug-b.txt`)", con `debug_b.py`. Le ore di I6 (6-10) non sono riviste. Residuo di B8 del giro 1.
- **B5.** Intestazione: "rifatti a parte in `calcoli/conta.awk` (stesse uscite ...)". Le uscite non sono uguali: `diff` mostra che l'awk non stampa i nomi né la riga `nessun emulatore nominato: Fractile,Olix`. I numeri sono uguali. Correzione: "stessi numeri".
- **B6.** Il CSV non ha ancora la colonna con la frase che regge ogni 1 (rimedio dei GAP del giro 1, sezione 2): le celle si controllano solo a mano contro `FONTI-GREZZE.md`.
- **B7.** §1 punto 2: "quasi tutte molto finanziate (Fractile 720 M$, Etched più di 1 miliardo di contratti)". Un contratto non è un finanziamento; per Etched il titolo TNW citato in §4.1 parla di 800 M$ (`etched-800-million-jane-street-...`). Usare il numero del finanziamento o dire "contratti".
- **B8.** I1: (a) "tempo di compilazione quasi fermo al crescere di N" è scritto come fatto, senza STIMATO, e non conta la rete fra le tile, che va compilata e messa in calendario comunque; (b) il passo 1 ha già due punti nel repo: Rocket grande 1 core "compilazione 107 s" (`fase2/COMPILATORE.md:62`) e 64 core 2.004 s (`CATENE-MUX.md:25`), con k e F diversi; conversione 144 s a 64 core e 181 s a 80 core (`misura-core-64.txt`, `misura-core-80.txt`). Citarli e rifarli con gli stessi k e F.
- **B9.** I2, criterio: "utile se la parte tolta si avvicina a (N−1)/N". Senza un numero la prova non fallisce in modo netto. Il dato di oggi (16% a N = 2, `RISULTATI-TEST3-DUE-ROCKET.md:21`, contro un massimo di 50%) mostra che serve una soglia scritta prima (per esempio "almeno metà di (N−1)/N a N = 8").
- **B10.** §4.8 Groq: "stimate dal compilatore 'to the cycle'". L'articolo dice "we can project the performance of ResNet101 and ResNet152 to the cycle" (ISCA 2020, sez. IV.F, WebFetch 17/12): è una proiezione delle prestazioni, il compilatore non è nominato in quella frase.

---

## Chiusura

### Revisore esterno (Outside Voice)
- Preflight: `codex_reviews` non impostato; `codex` non installato → `CODEX_MODE: not_installed`. Ripiego nativo: richiede l'agente "Plan", `TaskStop` e un timer in background; in questa sessione non ho lo strumento per lanciare agenti. **Outside voice unavailable: Codex non installato e nessun agente Plan disponibile. Fix: installare Codex o lanciare la revisione da una sessione con agenti. (OUTSIDE_VOICE_UNAVAILABLE)**. Nessuna copertura esterna. CLAUDE.md (sezione gstack) chiede in questo caso un'altra istanza di Claude con solo i file e la domanda: da questa sessione non la posso lanciare, quindi lo segnalo a chi coordina, che al giro 1 l'ha lanciata a parte (`gstack/revisore-esterno.md`). Il giro 2 non è finito finché quel revisore non ha riletto.
- Log di questo esito: non scritto (file esistenti vietati), campi sotto.

### TODO rimasti
Nessun `TODOS.md` nel repo. In HOLD SCOPE nessuna proposta di TODO: tutti i rilievi sono correzioni del documento stesso.

### Registro delle decisioni

| ID e chi | Contratto e prova | Attuale | Proposto | Stato | Approvazione |
| --- | --- | --- | --- | --- | --- |
| D-modo (richiesta) | richiesta: "modalità HOLD SCOPE" | HOLD SCOPE | - | approvato | richiesta del coordinatore |
| D-office-hours (Claude) | nessun documento di progetto | - | B saltare | deciso da Claude, da rivedere | regola "scelgo la raccomandazione" |
| D-learnings (Claude) | `cross_project_learnings` non impostato | non scritto | A | deciso da Claude, da rivedere; configurazione non scritta | file esistenti vietati |
| D-telemetria (Claude) | blocco telemetry-prompt | off | (raccomandata A) | **non attivata**, da rivedere | consenso solo di Mirko |
| A1 (chi corregge ANALISI) | sezione 1, prove sopra | "60 h", margine zero | dato misurato 0,61-0,75 h, stima lr10 | in attesa | serve il sì di Mirko |
| A2 (idem) | sezione 1 | nessuna soglia di taglia | soglia lr8-lr10 con riga Parendi | in attesa | idem |
| M1-M4, B1-B10 (idem) | sezioni 4-6 e BASSI | come nel documento | correzioni scritte sopra | in attesa | idem |

Approval readiness: PASS (righe controllate: D-modo approvata dalla richiesta; D-office-hours, D-learnings, D-telemetria decise da Claude come da regola della richiesta; A1-B10 restano "in attesa", nessuna è stata applicata).

---

## Uscite richieste

### Fatti della revisione
Modo HOLD SCOPE; 0 CRITICO, 2 ALTO, 4 MEDIO, 10 BASSO; 0 scelte di perimetro; outside voice non disponibile; stato `issues_open`.

### Righe REALITY
Le 7 righe sono in 0B. Controllo `gstack-plan-reality check --phase ceo`: esito in fondo a questo file.

### Fuori perimetro (NOT in scope)
- Rifare le ricerche web delle 13 aziende (giro 1 e revisore le hanno già controllate; qui solo 3 citazioni a campione).
- Correggere `lab/rtl-fpga/testbench-clienti/aziende.csv` (Olix): fuori da questa cartella, già segnalato dal documento.
- Misurare la compilazione di lr10: è lavoro di fase 4, serve il sì di Mirko.

### Cosa esiste già
Tabella in 0B: misure di compilazione (fase 1 e 2), `parendi_tab3.csv`, `dividi_fpga(fissa=)`, `FnxMultiProvaConfig`, knock-out, debug A e B, stima cocotb. Il documento riusa bene i pezzi delle prove; non riusa le misure di compilazione e la tabella di Parendi per taglia.

### Distanza dallo stato ideale
Dopo le correzioni A1 e A2 il documento porta a Mirko il posto "in mezzo" con due condizioni chiare e misurabili; manca poi solo la misura su lr10 (fase 4).

### Registro errori e rimedi (per capacità, profondità strategia)

| Capacità | Come fallisce | Chi lo vede | Protezione oggi | Chi deve verificare |
| --- | --- | --- | --- | --- |
| numeri presi dal repo | natura sbagliata (budget come stima) | nessuno | nessuna | chi corregge: riga "che cos'è" per ogni numero |
| liste "Per chi" | staccate dal CSV | nessuno | nessuna | `conta.py` stampa i nomi: copiarli |
| velocità usata fuori dominio | 27,8 kHz su blocchi piccoli | nessuno | nessuna | soglia di taglia (A2) |
| conti | testo diverso dal programma | revisore | `diff` e due modi | rispettato, salvo M3 |
| prove §5 | criterio vago (I2) | chi prova | criterio scritto | fissare il numero prima (B9) |

### Registro dei modi di fallire

```
  CAPACITÀ                | MODO DI FALLIRE                     | PRESO? | PROVA? | MIRKO VEDE?        | SCRITTO?
  ------------------------|-------------------------------------|--------|--------|--------------------|---------
  compilazione nostra     | 60 h budget letto come durata       | N      | N      | "margine zero"     | N  <- A1 (non silenzioso: il testo è sbagliato e visibile)
  posto "in mezzo"        | blocchi piccoli sotto Verilator     | N      | N      | proposta senza     | N  <- A2
                          |                                     |        |        | condizione         |
  liste per idea          | Cerebras/Groq scambiati             | N      | N      | lista sbagliata    | N  <- M1
  scheda Positron         | "non tile" contro CSV               | N      | N      | contraddizione     | N  <- M2
  conto ore               | secondo modo assente                | N      | N      | "rifatto con awk"  | N  <- M3
  stato revisione         | "corretti tutti" falso              | N      | N      | sì                 | N  <- M4
```
Nessuna riga è "silenziosa" nel senso della skill (il testo sbagliato è visibile a chi legge): 0 CRITICAL GAP.

### Decisioni di espansione
HOLD SCOPE: nessuna proposta.

### Diagrammi
1. Architettura del ragionamento (sezione 1). 2. Flusso dei dati con ombre (sezione 4). 3. Stato: non applicabile (nessun oggetto con stato). 4. Flusso degli errori: registro dei modi di fallire. 5-6. Rilascio e ritorno indietro: non applicabili (documento; si torna indietro con un nuovo giro).

### Diagrammi vecchi
`ANALISI.md` non ha diagrammi ASCII. Il diagramma del giro 1 (sezione 4) è ancora valido.

## Implementation Tasks
Ricavati dai rilievi. Nessuno parte senza il sì di Mirko.

- [ ] **T1 (P1, umano: ~1h / CC: ~15min)** — ANALISI §1.3, §3, §6.1 — Sostituire "60 h" con il dato misurato (0,61-0,75 h) e la stima lr10; righe nuove in `conta.py` e `conta.awk`
  - Origine: A1
  - File: `docs/rtl-fpga/aziende-ai/ANALISI.md`, `calcoli/conta.py`, `calcoli/conta.awk`, `calcoli/risultato_conta*.txt`
  - Verifica: rilanciare i due programmi; `diff` delle uscite; ogni numero di §1.3 presente nell'uscita
- [ ] **T2 (P1, umano: ~30min / CC: ~10min)** — ANALISI §1.2, §6.1 — Scrivere la soglia di taglia del posto "in mezzo" con la riga di Parendi
  - Origine: A2
  - File: `ANALISI.md`
  - Verifica: rapporti Parendi/Verilator citati uguali a `parendi_tab3.csv`
- [ ] **T3 (P2, umano: ~15min / CC: ~5min)** — ANALISI §5 I5, §4.5 — Lista I5 dal CSV (Groq dentro, Cerebras fuori); I1 nella scheda Positron
  - Origine: M1, M2
  - File: `ANALISI.md`
  - Verifica: liste uguali alle righe `multi_chip` e `tile_ripetute` di `risultato_conta.txt`
- [ ] **T4 (P2, umano: ~15min / CC: ~5min)** — calcoli — Secondo modo della somma delle ore in awk, con risultato salvato
  - Origine: M3
  - File: `calcoli/ore.py` o un file nuovo, `calcoli/risultato_ore.txt`
  - Verifica: stessa uscita "minimo 37 massimo 65"
- [ ] **T5 (P3, umano: ~45min / CC: ~15min)** — ANALISI — BASSI B1-B10 e riga del giro 2 in §7
  - Origine: M4, B1-B10
  - File: `ANALISI.md`, `aziende.csv` (colonna fonte, B6)
  - Verifica: rilettura del revisore esterno, giro 2

JSONL dei task: non scritto (non persistito: la richiesta vieta file fuori da questo rapporto).

### Riepilogo finale

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | conti rilanciati uguali; misure di compila- |
  |                      | zione e tabella Parendi nel repo non usate  |
  | Step 0               | HOLD SCOPE da richiesta; nessuna scelta     |
  | Section 1  (Arch)    | 2 issues found (A1, A2)                     |
  | Section 2  (Errors)  | 7 error paths mapped, 4 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 2 edge cases mapped, 2 unhandled (M1, M2)   |
  | Section 5  (Quality) | 2 issues found (M3, M4) + 5 BASSI           |
  | Section 6  (Tests)   | Diagram produced, 3 gaps (B4, B8, B9)       |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 0 gaps nuovi (rimandi a A1, B6)             |
  | Section 9  (Deploy)  | 0 risks flagged                             |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 2           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 5 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 6 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: unavailable (not installed, no Plan  |
  |                      | agent)                                      |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (architettura, flusso dati, modi di fal.) |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0 (correzioni in attesa del sì di Mirko)    |
  | Reality rows         | 7/7 rows, 0 unverified                      |
  +====================================================================+
```

### Decisioni non risolte
Nessuna domanda è rimasta senza risposta: le scelte della skill le ho prese io (registro sopra). Le correzioni A1-B10 aspettano il sì di Mirko.

### Log, apprendimenti, telemetria (non salvati)
- `gstack-review-log` (non salvato): `{"skill":"plan-ceo-review","status":"issues_open","unresolved":0,"critical_gaps":0,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"b2fde77a"}`.
- `gstack-decision-log` (non salvato): "CEO review (HOLD_SCOPE): held scope" / "2 ALTO: compilazione misurata non usata; soglia di taglia mancante".
- Outside voice (non salvato): `{"skill":"codex-plan-review","status":"unavailable","source":"none","outside_status":"unavailable","unavailable_reason":"codex non installato, nessun agente Plan"}`.
- Apprendimento proposto (non salvato): tipo `pitfall`, chiave `budget-non-durata`: "nei piani di Fenvix le ore di macchina affittata (es. 60 h di r7i) non sono durate di compilazione; le misure vere sono in `docs/rtl-fpga/fase2/` (CATENE-MUX, SPOSTA, FRA-FPGA)", fiducia 8, fonte observed.
- Telemetria: off, non eseguita. Cache del "brain": non aggiornata.

### Prossimo passo (catena delle revisioni)
`/plan-eng-review` non serve (non c'è codice). Prossimo passo: correzioni T1-T5 con il sì di Mirko, poi revisore esterno giro 2.

### Controllo finale
- `review-sections.md` letto per intero (righe 1-1933); fatti: controllo del sistema, passo 0 (0A, 0B, 0C, 0E, 0G, 0I; 0D, 0F, 0H non applicabili in HOLD SCOPE senza scelte), sezioni 1-10, 11 saltata, chiusura, uscite, rapporto.
- `gstack-plan-reality check --phase ceo` (primo tentativo): `rows=6/7 missing=pr-count verdict=repair` (avevo scritto `n/a`, vietato per le righe di livello 1); riga corretta a `pass`, controllo rifatto: esito nella riga sotto.
- `PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=0 verdict=complete`
- Controllo di uscita (5 punti): file riletto; ultima intestazione `## GSTACK REVIEW REPORT`; tabella e VERDICT presenti; ultima riga `NO UNRESOLVED DECISIONS`; log vietati, nessuna scrittura tentata, `gstack-review-read` eseguito (`NO_REVIEWS`). Esito: **pass con buchi solo nei log** (non salvati).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 2 (giro 1 e giro 2, nessuno nel log) | ISSUES OPEN | mode: HOLD_SCOPE, 0 critical gaps; rilievi: 0 CRITICO, 2 ALTO, 4 MEDIO, 10 BASSO |
| Outside Review | codex (default-on) | Independent 2nd opinion | 1 | unavailable | codex non installato, nessun agente Plan; no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | non applicabile (documento di ricerca) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not installed; native fallback senza agente Plan), 0 findings registrati, nessuna revisione esterna completata.
- **VERDICT:** nessuna revisione CLEAR. CEO Review ISSUES OPEN (A1, A2 da correggere); eng review required.

NO UNRESOLVED DECISIONS
