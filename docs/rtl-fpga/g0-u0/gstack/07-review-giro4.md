# G0 e U0: revisione gstack `review`, giro 4 (21/12/2026)

**Bersaglio:** commit `6fbc8165` del ramo `claude/agenti`, cartella `lab/rtl-fpga/g0-u0/`. Ho guardato con più
attenzione le correzioni del giro 3 (`git diff 7358a16a 6fbc8165 -- lab/rtl-fpga/g0-u0`: 14 file, +320 −52).
Fra `6fbc8165` e `HEAD` (`17e4072e`) la cartella non cambia (`git diff --stat 6fbc8165 HEAD -- lab/rtl-fpga/g0-u0`
non stampa niente).

**Contesto letto:**
- `docs/rtl-fpga/PIANO-v4.md` r. 453-475;
- `lab/rtl-fpga/testbench-clienti/velocita.py`;
- `docs/rtl-fpga/testbench-clienti/STIMA.md` §2;
- i due rapporti del giro 3 (`05-review-giro3.md`, `06-revisore-esterno-giro3.md`).

**Corsa usata:** `/home/claude/g0u0-giro4` e `/home/claude/g0u0-giro4.log`, che ho solo letto. Le mie prove sono tutte
in `/tmp/rev-g0u0-g4`, un processo pesante alla volta.

## Esito: PULITO

**0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO.** Tutti e sei i rilievi del giro 3 erano giusti, e tutte le correzioni
funzionano. Le ho provate una per una (tabella sotto). Ci sono due rilievi:
- **MEDIO:** i numeri scritti per la quinta corsa non sono quelli del file che la relazione cita.
- **BASSO:** la prova negativa di `traccia.sh` non mette alla prova la traccia nuova.

Nessuna conclusione cambia: "2,0-2,6×" e "8,8-12,9 µs in cinque corse" restano giusti.

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md`, in modalità full con `--all-specialists`. Prima ho
letto queste sezioni:
- `sections/preamble.md`, `full-workflow.md`, `plan-completion.md`, `review-army.md`, `edge-case-audit.md` e
  `shared-code-reuse.md`;
- `checklist.md`;
- `references/blocker-gate.md`, `secondary-flows.md` e `specialist-dispatch.md`;
- le liste dei 12 file in `specialists/`.

**Binari di gstack usati davvero:**
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`. Il blocco `lake-intro` chiedeva di dire
  una frase all'utente e di creare un file segnaposto. Ho creato solo il file: io non parlo con l'utente.
- `gstack-review-log`: `--start review` ed `--start edge-case-audit`, poi `--finish` per tutti e due.
- `gstack-review-precision select --all-specialists --markers`: `REVIEW_MODE: multi-agent`, 10 specialisti, checklist
  attiva di 12 voci.
- `gstack-gate-diff 7358a16a`: `listed=14 eligible=13 inspected=13 unread=0`.
- `gstack-banned-terms`: `none`.
- `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`.
- `gstack-contributor-mode`: off.
- `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE`, quindi non ha controllato niente.
- `gstack-review-read`: i giri di prima, nessun rilievo saltato da riusare.

**Fatto a mano, al posto dei binari:**
- **Base del diff:** `7358a16a`, come chiesto. Gli strumenti di gstack contano tutto il ramo (20.804 righe, anche
  `fase3/`, `fase3a/` e `idee-fable/`). Io ho rivisto solo la cartella del bersaglio.
- **Sotto-agenti:** non ce ne sono, perché in questa sessione manca lo strumento Agent. Ho fatto io i 10 specialisti e
  l'audit dei casi limite, uno dopo l'altro (tabella in fondo).
- **Voce esterna del passo 4.8:** non c'è (`not_installed`).
- **Piano:** nessun piano è legato al ramo. Come "cosa doveva fare il diff" ho preso la lista "Correzioni del giro 3"
  di `RISULTATI.md` (r. 269-281) e i rilievi dei due rapporti del giro 3.
- **QA del passo 4.7:** prove a riga di comando in `/tmp/rev-g0u0-g4`.
- **`gstack-review-precision gate`:** non l'ho lanciato. Si lancia solo con un CRITICAL, e nella scala di gstack i
  miei due rilievi sono INFORMATIONAL: uno è di documentazione, l'altro è un buco di prova senza un difetto di
  comportamento.

**Gate integrity:** nessuna delle 14 parti segnate da `gstack-gate-diff` è nel bersaglio (`grep -c g0-u0` → `0`).
Nel bersaglio ho letto a mano ogni controllo cambiato:
- `rifai.sh` r. 53-54: più stretto, provato sotto;
- `traccia.sh` (nuovo) e `rifai.sh` r. 33: controllo nuovo che ferma lo script, provato sotto;
- `analisi.awk` e `analisi.py`: aggiungono solo stampe.

Nessun controllo è allentato. **Gate edits: none detected** (14 listed, 13 read; patterns: RH-1, RH-3, RH-4, RH-12,
RH-13, RH-14, RH-15, RH-16; unlisted idioms: c, cpp).

**Dove ho lavorato:** solo `/tmp/rev-g0u0-g4` (1,4 MB, non serve cancellarlo). `/home/claude/g0u0*` e il repo li ho
solo letti. Nel repo ho scritto solo questo file. Nessun commit.

## I rilievi del giro 3 sono corretti davvero? Sì, tutti

| Rilievo del giro 3 | Prova mia su `6fbc8165` | Esito |
|---|---|---|
| MEDIO (tutti e due): `cmp orig rtl && cmp rtl gus` non ferma lo script | Ho copiato `rifai.sh` r. 50-56 tali e quali con `set -euo pipefail` (`/tmp/rev-g0u0-g4/u0/pezzo.sh`) e li ho lanciati su copie dei log U0 di giro4. Log veri: "liste uguali", **uscita 0**. Tolta una riga "Sent length" da `orig-17`: `liste-orig-17.txt liste-rtl-17.txt differ`, **uscita 1**, e lo script non arriva in fondo. Tolta da `gus-17`: **uscita 1** | corretto |
| MEDIO (esterno): forchetta "9-12,6" da una sola corsa; "8,78-13,10" mischiava media e mediana | r. 19, 38 e 227 ora dicono 8,78-12,91 o 8,8-12,9 su cinque corse. Massimo e minimo delle medie Python delle cinque corse: 8,99-12,40 (`analisi-prima-corsa.txt`), 9,07-12,63, 9,02-12,58, 8,78-12,91 (`rifai-7358a16a.txt`, uguale a `git show 7358a16a:…/rifai.txt`), 9,18-12,61 (`rifai.txt`). Quindi **8,78-12,91**, giusto | corretto, ma la quinta corsa ha numeri sbagliati (rilievo 1) |
| BASSO: conti nuovi solo in Python | `analisi.awk` r. 38-57 rifà con le mediane: forchette, modi mischiati, volte, +30%, banco semplice dentro B, modo 2 meno modo 1, 59 volte. Le formule sono quelle di `analisi.py` r. 57-77 (G e RT 0/2/10 compresi; quota 20% = 0,25·T_VER). Rilanciati su `risultati/misure.csv`, `analisi.py` e `analisi.awk` danno file **identici** ad `analisi.txt` e `analisi_awk.txt` (`diff` vuoto) | corretto |
| BASSO: numeri a mano (0,17 µs; 1,3-1,4 µs; 153.693 accessi) | 0,17 tolto. "1,3-1,4" = 1,43 e 1,26 di `analisi.py` ("modo 2 meno modo 1"). `riassunti.txt` è uguale, riga per riga, alle righe "riassunti" di `rifai.txt` (`diff` vuoto) e contiene "accessi 153693" | corretto |
| BASSO: "bit per bit sulle 6 uscite" non era in nessun file | Sotto, nel punto su `traccia.sh` | corretto |
| BASSO: "20-50%, cioè un banco di un SoC" | Ora dice "il 20% da un esempio DVCon, il 50% senza fonte: `STIMA.md` §2". `docs/rtl-fpga/testbench-clienti/STIMA.md` r. 129-130 e 143-144 e `velocita.py` r. 14-15 dicono proprio questo | corretto |

**`traccia.sh` e `uvm-pico/tb_traccia.sv`, provati:**
- **Rispetto a `tb_base.sv`, `tb_traccia.sv` aggiunge solo 7 righe** (`diff`): la variabile `tutto`, le 4 righe che
  la mescolano e la stampa. Mescola `trap`, `mem_valid`, `mem_instr`, `mem_wstrb`, i 4 byte di `mem_addr` e i 4 byte
  di `mem_wdata` a ogni fronte, prima di `if (k >= RESET)`, quindi anche nel reset. I controlli di `tb_base` restano
  uguali.
- **Corsa normale:** `traccia.sh` su una cartella mia, con link ai binari di giro4, dà **uscita 0** e
  `tutto 05a0b1b32028b015` per tutti e due. È uguale a `risultati/traccia.txt` e a `/home/claude/g0u0-giro4/traccia.txt`.
- **Guscio sbagliato solo su `mem_instr`:** ho fatto una copia di `guscio_pico.cpp` con una variante nuova, che inverte
  `mem_instr` nei cicli con `mem_valid = 0`, l'ho costruita con `tb_traccia.sv` e l'ho lanciata.
  - L'impronta vecchia non lo vede: `impronta 68aff4b0567ced7e`, `G0 base: OK`.
  - `tutto` invece cambia: `b642092267ecad95` contro `05a0b1b32028b015`.
  - `traccia.sh` con questa variante al posto di `gus-traccia`: **uscita 1**.

  Quindi la traccia nuova prende proprio i bit che l'impronta vecchia non copriva.
- **Altre prove su `traccia.sh`:**
  - un binario buono al posto di `sottile-traccia`: uscita 1;
  - `obj-gus-traccia` che non c'è: uscita 127 del binario, "tutto nessuna", uscita 1.
- **Dentro `rifai.sh`:** la r. 33 lancia `traccia.sh` con `set -e`, quindi un'uscita 1 ferma tutto.

**Altre prove sul diff:**
- `risultati/rifai.txt` è uguale a `/home/claude/g0u0-giro4.log`, tolte le righe "costruito" (`diff`). Anche
  `risultati/misure.csv` è quello di prima, cioè la corsa delle tabelle; per questo è diverso da
  `g0u0-giro4/misure.csv`.
- `costruisci.sh`: `*-traccia` sceglie `tb_traccia.sv`, senza UVM. Il chip si sceglie dal prefisso, quindi
  `sottile-traccia` prende `-DGUSCIO_SOTTILE` (`costruisci-sottile-traccia.log` c'è, e il log della corsa dice
  `tb_traccia.sv:64 … G0 base: ERRORE`).
- `storico/LEGGIMI.md` descrive `rifai-7358a16a.txt` in modo giusto.

## Rilievi

### 1. MEDIO: i numeri della quinta corsa in `RISULTATI.md` non sono quelli di `risultati/rifai.txt`, e non sono in nessun file

**Cosa c'è scritto:** `lab/rtl-fpga/g0-u0/RISULTATI.md` r. 128-129:
```
… 9,00-12,45 µs
(`rifai.sh` con le correzioni del giro 3, `risultati/rifai.txt`: velocità 2,03-2,60×, 2,01-2,51× con i modi mischiati).
```

**Cosa c'è nel file citato** (`git show 6fbc8165:lab/rtl-fpga/g0-u0/risultati/rifai.txt`):
- r. 49 (`analisi.py`, medie): `B da 9.18 a 12.61 us; velocità da 2.02 a 2.59`;
- r. 54 (`analisi.py`): `modo 1 sul lato Verilator e modo 2 sul lato nostro: 2.01-2.52`;
- r. 64 (`analisi.awk`, mediane): `B da 9.16 a 12.65 us; velocità da 2.02 a 2.59; … modi mischiati 2.01-2.51`.

**Prova con un terzo programma, scritto da me** (`/tmp/rev-g0u0-g4/conti.awk`: medie per variante, B nei due modi,
formula di `velocita.py` con G e RT 0/2/10) su `/home/claude/g0u0-giro4/misure.csv`:
```
B 9.183-12.615; velocita 2.024-2.592; misto 2.007-2.521
```

**Da dove viene 9,00-12,45? Non l'ho trovato.** Ho cercato "12,45", "12.45" e "9.00 a" in `lab/rtl-fpga/g0-u0`, in
`docs/rtl-fpga/g0-u0` e in `/home/claude/*.log`: c'è solo la r. 128 di `RISULTATI.md`. Quindi B (9,00-12,45 invece
di 9,18-12,61) e la velocità (2,03-2,60 invece di 2,02-2,59) sono sbagliati. Solo "2,01-2,51" coincide, ma con la
mediana di awk, mentre le altre corse della frase usano le medie di Python (2,01-2,52).

Viene forse dalla prima corsa, quella fermata dal disco pieno (r. 278-279)? Non l'ho verificato: quella corsa non ha
lasciato file.

**Stesso punto, r. 273** ("Correzioni del giro 3"): "8,8-12,9 µs (medie) per le **quattro** corse". Le r. 19, 38, 126
e 227 dicono "cinque corse", e il conto giusto è su cinque.

**Perché MEDIO:**
- È un numero etichettato come misurato, con un file come fonte, e il file dice un'altra cosa.
- Non cambia nessuna conclusione: con 9,18-12,61 la forchetta delle cinque corse resta 8,78-12,91, e 2,02-2,59 resta
  dentro "2,0-2,6×".

**Correzione proposta:** a r. 128-129 scrivere "9,18-12,61 µs (… `risultati/rifai.txt`: velocità 2,02-2,59×,
2,01-2,52× con i modi mischiati)"; a r. 273 scrivere "cinque corse".

### 2. BASSO: in `traccia.sh` la prova negativa (`sottile`) non mette alla prova la traccia nuova `tutto`

**Codice:**
- `lab/rtl-fpga/g0-u0/traccia.sh` r. 2-3: "il guscio `sottile` deve fallire";
- r. 19: `… && [ $r3 -ne 0 ] && grep -q "G0 base: ERRORE" …`.

Il guscio `sottile` si ferma per il controllo vecchio, cioè l'impronta di `tb_base` (`tb_traccia.sv` r. 63-64). Quel
controllo viene prima della stampa di `tutto` (r. 66).

**Prova:** in `/home/claude/g0u0-giro4/traccia-sottile-traccia.log` c'è
`%Fatal: tb_traccia.sv:64: … G0 base: ERRORE` e non c'è nessuna riga `G0 traccia: tutto`.

Quindi nessun file del repo mostra che `tutto` vede un errore che l'impronta vecchia non vede. Eppure è proprio questo
che dice la riga nuova di `RISULTATI.md` (r. 171-174: "e il guscio `sottile` si ferma"). Se un giorno `tutto` smettesse
di dipendere dalle uscite, per un errore in `tb_traccia.sv`, `traccia.sh` darebbe ancora uscita 0.

**Perché BASSO:** la traccia funziona. La mia variante, che sbaglia solo `mem_instr`, passa l'impronta vecchia
(`G0 base: OK`) e viene presa da `tutto` (`b642…` contro `05a0…`, uscita 1). La frase di `RISULTATI.md` è vera. Manca
solo la prova salvata.

**Correzione proposta:** aggiungere a `guscio_pico.cpp` una variante come la mia, con `-DGUSCIO_ISTR`:
```
#elif defined(GUSCIO_ISTR)
    Uscite v = u; if (!u.valid) v.instr ^= 1;
    metti(v, trap, valid, instr, addr, wdata, wstrb);
```
Poi `istr-traccia` in `costruisci.sh`, e in `traccia.sh` la richiesta che dia `G0 base: OK` e un `tutto` diverso da
quello del chip.

## Specialisti (`--all-specialists`, fatti da me uno per uno)

| Specialista | Esito |
|---|---|
| testing | rilievo 2. Gli altri rami nuovi sono provati sopra: le due righe `cmp`, e `traccia.sh` con il guscio buono, con `mem_instr` sbagliato, con un sottile buono e con un binario mancante |
| security | NO FINDINGS. Nessun ingresso non fidato: cartelle e varianti le dà chi lancia gli script; nessun `eval`, nessun `shell=True` |
| performance | NO FINDINGS. `tb_traccia` non entra nelle misure di tempo (`misura.sh` lancia solo le 7 varianti di prima, `rifai.sh` r. 35) |
| api-contract | NO FINDINGS. `traccia.sh` esce con 0 o 1, ed è quello che `rifai.sh` (`set -e`) si aspetta |
| data-migration, state-machines, design | non si applicano: NO FINDINGS |
| cross-cutting | rilievo 1 |
| maintainability (solo consiglio) | `rifai.sh` r. 5 e r. 7 dicono due volte lo spazio ("8-11 GB"); `costruisci.sh` r. 4 elenca ancora le varianti senza `-traccia`; `risultati/riassunti.txt` non lo scrive nessuno script, ma è uguale alle righe di `rifai.txt` (`diff` vuoto). Non sono errori |
| simplification (solo consiglio) | NO FINDINGS. In `analisi.awk` r. 49 il conto dei modi mischiati si ripete due volte nel giro `j` e dà lo stesso valore: non cambia niente |

**Audit dei casi limite** (fatto qui come "defensive-security and chaos engineer", senza voce esterna):
- lista orig con un confronto in meno: presa, uscita 1;
- lista gus con un confronto in meno: presa, uscita 1;
- guscio con `mem_instr` sbagliato: preso da `tutto`, uscita 1;
- `sottile-traccia` sostituito da un binario buono: uscita 1;
- `gus-traccia` mancante: uscita 1;
- precisione di `split(b1 " " b2 …)` in `analisi.awk` r. 43 (il numero diventa testo con `CONVFMT` `%.6g`): l'errore
  è sotto 1e-5 µs, e infatti `analisi_awk.txt` rifatto è identico. Non è un rilievo.

## Cosa non ho verificato

- **Da dove viene 9,00-12,45** (rilievo 1). Ho cercato nei file del repo e nei log di `/home/claude`, e non c'è.
- **Una corsa di `rifai.sh` da zero:** non l'ho rifatta, perché la cartella di giro4 era già pronta, come chiesto. Il
  suo log finisce con `FINE 0` ed è uguale a `risultati/rifai.txt`.
- **Che i binari di `/home/claude/g0u0-giro4` siano costruiti byte per byte dal codice di `6fbc8165`.** Nel log ci
  sono le righe che stampa solo il codice nuovo ("traccia completa", "riassunti", gli "altri conti" di awk), e la mia
  variante `istr` l'ho costruita dai file di `6fbc8165`.
