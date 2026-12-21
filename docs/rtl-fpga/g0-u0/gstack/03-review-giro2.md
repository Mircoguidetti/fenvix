# G0 e U0: revisione gstack `review`, giro 2 (21/12/2026)

**Bersaglio:** commit `6724e0e4` del ramo `claude/agenti`, tutti i file sotto `lab/rtl-fpga/g0-u0/` (37 file), con più
attenzione al diff del giro 2 (`git diff ae5fe100 6724e0e4 -- lab/rtl-fpga/g0-u0`: 24 file, 619 righe). Fra `6724e0e4` e
`HEAD` (`27c048e7`) questa cartella non cambia (`git diff --stat 6724e0e4 HEAD -- lab/rtl-fpga/g0-u0` vuoto).
Contesto letto: `docs/rtl-fpga/PIANO-v4.md` r. 453-475 (G0, U0), `docs/rtl-fpga/testbench-clienti/STIMA.md` §2-§4,
`lab/rtl-fpga/testbench-clienti/velocita.py`, `fase1/banco/banco_pico.py`, le due revisioni del giro 1
(`01-review-giro1.md`, `02-revisore-esterno-giro1.md`).

## Esito: PULITO

**0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO.** Ogni rilievo ha la sua prova qui sotto.

Il risultato principale **regge**, e ora lo controllano i programmi:
- il guscio dà, a ogni ciclo, gli stessi valori del chip su tutte e 6 le uscite che riproduce (prova mia, traccia
  completa, sotto);
- un guscio sbagliato anche di un solo bit in un solo ciclo viene preso (prova mia, sotto);
- `rifai.sh` rifatto da zero su una copia pulita del commit finisce con 0 e dà numeri nella forchetta di `RISULTATI.md`.

I 4 rilievi BASSO non cambiano nessun numero pubblicato.

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md`, modalità full con `--all-specialists`. Ho letto
`sections/preamble.md`, `plan-completion.md`, `full-workflow.md`, `review-army.md`, `checklist.md`,
`references/specialist-dispatch.md`, `references/blocker-gate.md`, `references/secondary-flows.md` e le liste degli
specialisti (`testing.md`, `cross-cutting.md` e gli altri).

- **Binari di gstack usati davvero:**
  - `gstack-skill-start`: `SKILL_START_PROTO: 1`. Il blocco di benvenuto (`lake-intro`) non l'ho seguito, perché qui
    non c'è un utente;
  - `gstack-review-log --start review` ed `--start edge-case-audit`, poi `--finish`;
  - `gstack-review-precision select --all-specialists --markers`: `REVIEW_MODE: multi-agent`, 10 specialisti,
    checklist attiva di 12 voci;
  - `gstack-gate-diff`: `GATE_SUMMARY: listed=15 eligible=15 inspected=15 unread=0 tagged={RH-13:11,RH-14:4}`;
  - `gstack-banned-terms` (`none`), `gstack-specialist-stats` (0 revisioni), `gstack-review-read`.
- **Fatto a mano, al posto dei binari:**
  - Base del diff: `ae5fe100`. Il commit è già sul ramo e non c'è una PR, quindi `origin/<base>` non serve. Gli
    strumenti di gstack contano tutto il repo (12.874 righe, anche `fase3/` e `fase3a/`). Ho guardato solo la
    cartella del bersaglio.
  - Niente sotto-agenti: in questa sessione non c'è lo strumento Agent. Ho fatto io i 10 specialisti, uno dopo
    l'altro (tabella in fondo).
  - `gstack-approval-classes` non ha controllato nulla (`APPROVAL_SOURCE_UNAVAILABLE`).
  - Voce esterna del passo 4.8: `CODEX_MODE: not_installed`. Non ho usato il runner `api`, perché manderebbe il codice
    a un servizio esterno. L'audit dei casi limite l'ho fatto io (sotto).
  - La QA del passo 4.7 l'ho fatta come prove a riga di comando.
- **Gate integrity:**
  - Le 15 righe segnate da `gstack-gate-diff` sono tutte fuori dal bersaglio (`fase3/modello/test/*.py`,
    `fase3/programmi/*.py` e 4 messaggi di commit).
  - Nel bersaglio ho letto a mano ogni controllo cambiato: banchi, `misura.sh`, `analisi.py`, `analisi.awk`,
    `prove_rotte.sh` e `rifai.sh`. Sono tutti più stretti di prima (per esempio `UVM_ERROR : +0$` ora è ancorato, ed è
    richiesta la riga `[G0] cicli`). Nessuno è allentato.
  - **Gate edits: none** (nessun controllo allentato nel bersaglio).
- **Scala dei voti:** gstack ha solo CRITICAL e INFORMATIONAL; qui uso la scala chiesta. Nessun rilievo passa le 4
  condizioni di gstack per un CRITICAL che rompe un risultato, quindi `gstack-review-precision gate` non serviva.
- **Dove ho lavorato:**
  - tutte le prove in `/tmp/rev-g0u0-g2`, un processo pesante alla volta;
  - `rifai.sh` l'ho lanciato su una copia del commit fatta con `git archive 6724e0e4 lab/rtl-fpga docs/rtl-fpga/contratti`,
    in `/tmp/rev-g0u0-g2/copia`, così non ha scritto nulla nel repo;
  - `/home/claude/g0u0*` e i file del repo li ho solo letti. Ho scritto solo questo file.

## Risposte alle quattro domande

### 1. Il guscio riproduce il chip ciclo per ciclo? I controlli prendono un guscio o una corsa sbagliati?

**Sì, a tutte e due.**

- **Traccia completa, prova mia (MISURATO).** Ho fatto una copia di `tb_base.sv` che scrive a ogni fronte `trap`,
  `mem_valid`, `mem_instr`, `mem_addr`, `mem_wdata`, `mem_wstrb` e `resetn`. Copre anche i cicli di reset e i bit che
  il banco non legge. L'ho compilata due volte, una con `picorv32.v` e una con `guscio_pico.sv` + `guscio_pico.cpp`
  del repo, sopra `libmotore.so` e `pico.fnxm` di `/home/claude/g0u0-giro2`.
  - Risultato: 621.532 righe ciascuna, `cmp` → `TRACCE UGUALI`, md5 `371dcf39feb83ba54d0de50b1d9bbfc9` per tutte e due.
  - Quindi il guscio è uguale al chip a ogni ciclo su tutte e 6 le uscite che riproduce, non solo sui bit che entrano
    nell'impronta. Manca l'ultima riga (il ciclo del trap), in tutte e due le tracce, perché il file si chiude prima.
- **Un solo bit sbagliato in un solo ciclo viene preso (MISURATO).** Ho fatto una copia di `guscio_pico.cpp` con
  l'errore del guscio `sottile` fatto **una volta sola**, al primo ciclo buono dopo il Vcycle 300.000. Risultato:
  `G0 base: cicli 621533, ..., testo "ok\n", fine 3331305460, impronta 82509a0efff532e3`, poi
  `%Fatal: tb_base.sv:58 ... G0 base: ERRORE`, uscita 1.
  - Il firmware finisce uguale e solo l'impronta lo vede, come dice il commento di `pico_pkg.sv` r. 198-199.
  - Lo dice anche il codice. FNV-1a fa `h = (h ^ b) * P` con P dispari: ogni passo è una biiezione. Se due flussi di
    byte lunghi uguali differiscono in un solo byte, le impronte finali sono per forza diverse.
- **I controlli, letti nel codice:**
  - `tb_base.sv` r. 57-58: `$fatal` se l'impronta è diversa;
  - `pico_pkg.sv` r. 219-220: `uvm_error` se l'impronta è diversa;
  - `solo_motore.cpp` r. 62;
  - `misura.sh` r. 24-27: OK solo con uscita 0 e il messaggio di riuscita;
  - `analisi.py` r. 30-32 e `analisi.awk` r. 4 e r. 15-16: ogni corsa deve avere l'impronta del chip, e tutte la
    stessa;
  - `rifai.sh` (`set -euo pipefail`) si ferma su `prove_rotte.sh` (che esce con 1 se una prova rotta passa), su
    `analisi.*`, sui controlli di U0 (r. 38-39) e su P1 (r. 50).
- **Le 6 prove rotte, rifatte da me da zero:** stessi esiti di `risultati/prove_rotte.txt`, riga per riga. `sottile`
  finisce il firmware uguale e cade solo sull'impronta (`UVM_ERROR 1`).
- **Limiti trovati:** `prove_rotte.sh` accetta qualsiasi fallimento (rilievo 1). Il controllo automatico di U0 non vede
  una transazione persa (rilievo 2).

### 2. Tempi e conti giusti? Numeri di `RISULTATI.md` uguali ai file?

**Sì.**

- **File del repo e cartella di lavoro:** `misure.csv`, `prove_rotte.txt` e `u0.txt` del repo sono uguali a quelli di
  `/home/claude/g0u0-giro2` (`diff -q` vuoto). `misure.csv` ha 35 righe, 5 per variante, tutte con impronta
  `68aff4b0567ced7e` (`uniq -c` → `35`).
- **Tabelle e testo contro `analisi.txt` e `analisi_awk.txt`:** tutti uguali.
- **Cifre rifatte da me** con `/tmp/rev-g0u0-g2/conti.py`, un programma nuovo:
  - scarto max-min sulla media 1,20% (`gus-uvm20`) … 5,71% (`rtl-base`), come "1,2-5,7%" (r. 104);
  - 2,577 e 2,501 con il banco semplice dentro B, come "2,58" e "2,50" (r. 118);
  - 59,3 volte (r. 124);
  - 4,04 cicli per accesso (r. 149).
- **Cifre rifatte a mano:**
  - 26,97/12,58 = 2,14; 26,97/9,02 = 2,99; 107,87/12,58 = 8,58; 107,87/9,02 = 11,96: come "2,1-3" e "8,6-12"
    (r. 40-41);
  - 12,577 × 1,3 = 16,35, poi (107,87 + 16,35) / (35,97 + 16,35) = 2,37 (r. 144);
  - 2,60/3 → −13%, 2,03/3 → −32% (r. 145);
  - le righe 20% e 50% della tabella (2,14 / 2,08 / 1,85 e 1,50 / 1,48 / 1,40) sono uguali a `velocita.py` e a
    `STIMA.md` §2.
- **Storico:** "8,99-12,40", "9,07-12,63" e "9,02-12,58" (r. 120-121) sono uguali ad
  `storico/analisi-prima-corsa.txt`, a `storico/rifai-ae5fe100.txt` e ad `analisi.txt`.
- **Quarta corsa completa, mia:** `rifai.sh /tmp/rev-g0u0-g2/lav-rifai 5` sulla copia pulita, 31 min, `FINE 0`.
  - 35 corse valide con la stessa impronta.
  - B = 9,070 / 10,564 µs (UVM 2017) e 11,260 / 12,179 µs (UVM 2020).
  - Velocità 2,04-2,60×.
  - U0 uguale (9 / 10 confronti, rotti con uscita 1), P0 "ok", P1 0 e 5.
  - Tutto dentro le forchette di `RISULTATI.md` (9,0-12,6 µs, 2,03-2,60×).
- **Versioni e macchina, controllate:**
  - `verilator --version` → 5.054 `rev v5.054`;
  - commit `bbb60a40`, `ef203c2b`, `e2c9b49a` e `78c06547` (`git rev-parse`);
  - 4 core, `Intel(R) Xeon(R) Processor @ 2.30GHz`, 15 GB.

### 3. Affermazioni non sostenute o con l'etichetta sbagliata?

Le etichette MISURATO, STIMATO e RIPORTATO di r. 10-29 e r. 127-145 sono giuste: B è MISURATO; T_VER è RIPORTATO;
la quota e la velocità sono STIMATE, con le due macchine dette in r. 24-27 e r. 131-132. Due punti deboli:
- "stessi confronti, uguali uno per uno" (r. 22-23, r. 173) è vero, ma non è in nessun file di `risultati/`
  (rilievo 2);
- alcuni conti derivati non stanno in un programma salvato (rilievo 3).

Poi una citazione sbagliata (rilievo 4).

### 4. Cosa manca rispetto a G0 e U0 del piano?

Niente di serio.
- **G0** (PIANO r. 469): Verilator da sorgente, guscio a mano su PicoRV32 e misura del costo del banco per ciclo ci
  sono tutti e tre. La differenza "il banco della prova è quello di U0" è scritta e motivata (r. 78-80), e c'è anche
  nella proposta di modifica del piano (r. 211-212).
- **U0** (PIANO r. 470): esempio Antmicro con UVM 2017 (e 2020), prima tutto in Verilator, poi con il guscio. Fatto.
  Che lo scoreboard di Antmicro non veda gli errori di tempi la relazione lo dice (r. 184-185).
- **Resto:** banco con più agenti, G1-G4, U3-U5, X, più clock, Verilator multithread, FPGA. La relazione lo dichiara
  come non fatto (r. 28-29, r. 43-45, r. 212).

## Rilievi

### 1. BASSO: `prove_rotte.sh` conta come "preso" qualsiasi fallimento, anche un nome sbagliato o un file che manca

**Codice:** `prove_rotte.sh` r. 19:
`if [ $rc -ne 0 ] || [ "${e:-0}" -gt 0 ]; then esito="fallisce come deve"`.
Non controlla **perché** la corsa fallisce. Per il guscio `sottile` non controlla nemmeno che sia l'impronta a
prenderlo, che è lo scopo della prova (r. 160).

**Prova (eseguita):** in `/tmp/rev-g0u0-g2/lavfinto` ho messo solo `firmware.hex` e un collegamento a
`obj-gus-base`, cioè al guscio **buono**. Poi ho lanciato
`bash prove_rotte.sh lavfinto sottile-bse gus-base`:
```
sottile-bse: fallisce come deve (uscita 127, UVM_ERROR -); nessun riassunto;
gus-base: fallisce come deve (uscita 1, UVM_ERROR -); nessun riassunto;
uscita 0
```
- Un nome scritto male (programma che non c'è, uscita 127) passa come prova riuscita.
- Il guscio buono senza `pico.fnxm` cade sul `$fatal` del caricamento, e passa anche lui come "guscio rotto preso".

**Perché è BASSO:** dentro `rifai.sh` questo non succede. Prima vengono `prepara_pico.py` e `costruisci.sh`, con
`set -e`, che creano `pico.fnxm` e tutti i binari. Le uscite delle prove rotte di oggi mostrano il motivo giusto
(`risultati/prove_rotte.txt`; le ho rifatte uguali). Il buco vale per chi lancia `prove_rotte.sh` da solo, o per una
modifica futura del guscio `sottile`.

**Correzione proposta:** per `sottile-*` chiedere anche il riassunto del firmware giusto
(`cicli 621533`, `"ok\n"`, `3331305460`) e un'impronta diversa da `68aff4b0567ced7e`. Per `rotto-*` chiedere il
messaggio atteso. Uscire con 2 se `obj-$v/Vtb`, `firmware.hex` o `pico.fnxm` mancano.

### 2. BASSO: in U0, "stessi confronti, uguali uno per uno" non è in `risultati/`, e il controllo di `rifai.sh` non vedrebbe una transazione persa

**Cosa:** `RISULTATI.md` r. 22-23 dice "danno gli stessi confronti, uguali uno per uno". La r. 173 dice "stessa lista
di lunghezze di `orig-17`", con fonte `risultati/u0.txt`.

**Prova:**
- `risultati/u0.txt` ha solo i conteggi (`gus-17: ... confronti uguali 9, diversi 0`), non le liste.
  `grep -rn "Sent length" lab/rtl-fpga/g0-u0/risultati` non trova niente.
- `rifai.sh` r. 38 controlla solo `uscita 0, UVM_ERROR 0, UVM_FATAL 0`: niente numero di confronti, niente liste.
- Che una transazione persa non dia errore lo mostra l'esempio stesso. `orig-17` fa 9 confronti e `orig-20` ne fa 10,
  tutti e due con `UVM_ERROR 0` (r. 178-180). Quindi un guscio che perde una transazione passerebbe il controllo di
  `rifai.sh`.
- L'affermazione resta vera. Dai registri di `/home/claude/g0u0-giro2` (`grep "are the same" | grep -oE 'Sent length: [0-9a-f]+'`):
  - `orig-17`, `rtl-17` e `gus-17` danno `f 5 5 c 2 3 a b c`;
  - `orig-20`, `rtl-20` e `gus-20` danno `2 1 1 3 7 d 9 e d 9`.

**Perché è BASSO:** la relazione dice già che la prova seria del guscio è G0 (r. 184-185), e le liste sono uguali. Manca
solo il file, e manca il controllo automatico.

**Correzione proposta:** in `esegui_u0.sh` scrivere anche la lista delle lunghezze. In `rifai.sh` chiedere che `rtl-NN`
e `gus-NN` abbiano la stessa lista di `orig-NN` (9 e 10 confronti).

### 3. BASSO: alcuni conti di `RISULTATI.md` non li fa nessun programma salvato

**Regola:** CLAUDE.md, "Calcoli e mercato": "Ogni calcolo: ... fatto da un programma salvato con i dati, rifatto in un
secondo modo indipendente."

**Prova:** questi numeri non escono né da `analisi.py` né da `analisi.awk` (`grep -rln "2.58\|2,58\|16,4\|16.4"`
nella cartella trova solo `RISULTATI.md`):
- "1,2-5,7%" (r. 104);
- "1,3-1,4 µs in più" (r. 116);
- "2,58" e "2,50" (r. 118);
- "2,1-3 volte" e "8,6-12 volte" (r. 40-41);
- "16,4 µs → 2,37×" (r. 144);
- "13-32%" (r. 145).

**Perché è BASSO:** li ho rifatti tutti (domanda 2) e sono giusti.

**Correzione proposta:** aggiungere queste righe ad `analisi.py` e ad `analisi.awk`.

### 4. BASSO: citazione sbagliata del registro gstack

**Cosa:** `RISULTATI.md` r. 202: "come per la fase 1 (`REGISTRO-GSTACK.md` r. 21)".

**Prova:** la riga 21 di `docs/rtl-fpga/REGISTRO-GSTACK.md` (uguale al commit `6724e0e4`, `git show 6724e0e4:...`) è la
voce 9, "11:00 | plan-eng-review | correzioni N1-N2". La voce sulla regola "molto prima" è la numero 21, ma sta alla
riga 34 ("regola "molto prima" scattata"). Nel resto della relazione "r." vuol dire riga del file.

**Correzione proposta:** "voce 21 (riga 34)".

## Specialisti (`--all-specialists`, fatti da me uno per uno)

| Specialista | Esito |
|---|---|
| testing | rilievi 1 e 2 |
| security | NO FINDINGS. Nessun ingresso non fidato: percorsi e varianti li dà chi lancia gli script; `subprocess` con argomenti in lista (`prepara_pico.py` r. 71) |
| performance | NO FINDINGS. Nota: G (`gus-base` − `solo`) è la differenza di due numeri grandi e cambia molto fra le corse: 1,03 / 0,84 / 0,63 µs (prima corsa, oggi, la mia), con dev. std 0,3-0,6 µs per variante. Sulla velocità pesa al massimo 0,05 e la relazione lo chiama "tetto alto" |
| api-contract | NO FINDINGS. Firme DPI uguali in SV e in C, argomento per argomento (`gu_inizia`, `gu_ciclo`, `gr_inizia`, `gr_ciclo`). `tb_base.sv` ora esce con 1 in errore (`$fatal`, provato: uscita 1 nel guscio a un ciclo) |
| state-machines | NO FINDINGS. `pronto` e `dato` di driver, monitor, `tb_base.sv` e `solo_motore.cpp` sono come `banco_pico.py` r. 42-66. La condizione di `sottile` (`guscio_pico.cpp` r. 148) tocca solo i cicli con `mem_ready = 1`, in cui il banco non guarda `mem_valid` |
| data-migration, design | non si applicano: NO FINDINGS |
| maintainability (solo consiglio) | `UVM20=${UVM20:-/home/claude/g0u0/est/uvmcore/src}` (`costruisci.sh` r. 16, `u0/costruisci_u0.sh` r. 33): percorso fisso, ma `rifai.sh` r. 19 lo cambia. Non è un difetto |
| simplification (solo consiglio) | NO FINDINGS |
| cross-cutting | rilievo 3. Nient'altro: un `misure.csv` vecchio a 5 colonne fa fermare `analisi.py` (`KeyError`), quindi fallisce in modo chiaro e non in silenzio |

**Audit dei casi limite** (fatto qui, senza voce esterna, come "defensive-security and chaos engineer"):
- traccia completa di tutti i cicli, anche quelli del reset: uguale;
- un solo bit sbagliato in un solo ciclo: preso;
- nome di variante scritto male e file che manca in `prove_rotte.sh`: rilievo 1;
- `rifai.sh` da zero in una copia pulita, con le cartelle di gstack tolte: finisce con 0. Il primo tentativo era su una
  copia senza `docs/rtl-fpga/contratti` e si è fermato subito con `FileNotFoundError` (uscita 1), cioè si ferma come
  deve;
- uscita in errore di `tb_base.sv`: 1;
- `misura.sh` su un `misure.csv` che c'è già: aggiunge righe, ma `rifai.sh` usa sempre una cartella nuova (r. 9).

## Cosa non ho verificato

- L'ora del sì di Mirco (11:55 UTC). Il primo file della prima corsa è delle 12:01:00 (`fw/`), l'ultimo delle 12:48:08
  (`p1_pico.txt`), e questo torna con "12:48". L'inizio alle 11:55 non è in nessun file.
- Che durante le misure del repo non girasse altro sulla macchina: la relazione lo dichiara, io non posso rifarlo dopo.
  Durante la mia corsa girava solo `rifai.sh`.
- Il banco UVM con il mio guscio "a un ciclo": l'ho provato solo con il banco semplice. Che UVM lo prenda lo dico dal
  codice (`pico_pkg.sv` r. 219-220) e dal guscio `sottile` con UVM, che è preso (`UVM_ERROR 1`).
