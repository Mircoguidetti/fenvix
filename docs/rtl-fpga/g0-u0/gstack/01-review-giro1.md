# G0 e U0: revisione gstack `review`, giro 1 (21/12/2026)

**Bersaglio:** commit `ae5fe100` del ramo `claude/agenti`, tutti i file sotto `lab/rtl-fpga/g0-u0/` (27 file, 1.314
righe: SystemVerilog, C++, Python, shell, awk, `RISULTATI.md` e `risultati/`). Fra `ae5fe100` e `HEAD` (`9595e584`)
questa cartella non cambia (`git diff --stat ae5fe100 HEAD -- lab/rtl-fpga/g0-u0` vuoto).
Contesto letto: `docs/rtl-fpga/PIANO-v4.md` r. 453-475 (G0, U0), `docs/rtl-fpga/testbench-clienti/STIMA.md` §2-§4,
`lab/rtl-fpga/testbench-clienti/velocita.py`, `fase1/banco/banco_pico.py`, `fase2/modello/veloce.py` e `motore.cpp`
(interfaccia C), `picorv32.v` (porte), l'esempio Antmicro e UVM 2020.3.1 in `/home/claude/g0u0/est`.

## Esito: NON PULITO

**0 CRITICO, 1 ALTO, 1 MEDIO, 3 BASSO.** Tutti provati qui sotto (comando e risultato, o riga di codice citata).

Il risultato principale **regge**: il guscio riproduce PicoRV32 ciclo per ciclo sui bit che il banco legge, e i numeri
di `RISULTATI.md` sono quelli di `risultati/`. Il rilievo ALTO riguarda la prova, non i numeri pubblicati: il confronto
dell'impronta, che la relazione chiama "la prova seria", nessun programma lo fa. Un guscio sbagliato in un modo meno
grossolano di quello provato passa come "OK" (controesempio sotto).

## Come ho seguito la skill

Ho seguito `/root/.claude/skills/gstack/review/SKILL.md` a mano, in modalità full con `--all-specialists`, leggendo
`sections/preamble.md`, `full-workflow.md`, `plan-completion.md`, `review-army.md`, `checklist.md`,
`references/blocker-gate.md`, `references/specialist-dispatch.md` e le liste degli specialisti.
- **Binari di gstack usati davvero:** `gstack-skill-start` (`SKILL_START_PROTO: 1`), `gstack-review-log --start`
  (review ed edge-case-audit), `gstack-review-precision select --all-specialists` (`REVIEW_MODE: multi-agent`, tipo
  `mixed`, 10 specialisti), `gstack-gate-diff`, `gstack-banned-terms` (`none`), `gstack-specialist-stats` (0 revisioni
  prima), `gstack-review-read` (`NO_REVIEWS`), `gstack-review-precision gate` sul rilievo 1 (passa le 4 condizioni).
- **Fatto a mano, al posto dei binari:** la base del diff è `ae5fe100^`, perché il commit è già sul ramo e non c'è una
  PR. Niente sotto-agenti: in questa sessione non c'è lo strumento Agent, quindi ho fatto io i 10 specialisti uno dopo
  l'altro (esiti in fondo). `gstack-approval-classes` non è partito (`APPROVAL_SOURCE_UNAVAILABLE`: manca `origin/<base>`).
  La voce esterna del passo 4.8 non c'è (`gstack-codex-probe`: `CODEX_MODE: not_installed`), quindi l'audit dei casi
  limite l'ho fatto io (vedi sotto). La QA esplorativa del passo 4.7 l'ho fatta come prove a riga di comando, non con il
  browser.
- **Scala dei voti:** gstack ha solo CRITICAL e INFORMATIONAL. Qui uso la scala chiesta. Il rilievo 1 per gstack è un
  difetto verificato (`[CRITICAL] (9/10)`). Gli do ALTO e non CRITICO perché i numeri pubblicati restano veri: le
  impronte le ho confrontate io (35 corse su 35 uguali).
- **Gate integrity:** `GATE_SUMMARY: listed=2 eligible=2 inspected=2 unread=0 tagged={RH-13:2}`. Le due righe
  segnate sono i `# noqa: E402` degli import dopo `sys.path` (`prepara_pico.py`, `prepara_reg.py`). Non allentano nessun
  controllo. **Gate edits: none** (nessun controllo allentato).
- Ogni prova l'ho fatta in `/tmp/rev-g0u0`, un processo pesante alla volta. Non ho toccato `/home/claude/g0u0` né i file
  del repo (solo letti).

## Risposte alle quattro domande

1. **Il guscio riproduce il chip ciclo per ciclo per i bit che il banco legge?** Sì, per questo firmware e per questo
   banco.
   - *Codice:* il guscio passa gli ingressi del ciclo che finisce (letti al fronte), fa un Vcycle e scrive con `<=` il
     valore dei registri padroni. È lo stesso tempo di un `output reg` di PicoRV32: le 6 uscite usate sono `output reg`
     assegnate con `<=` in blocchi al fronte (`picorv32.v` r. 91-99, 570-625, 1403, 1488). Il modo di scrivere gli
     ingressi (`v & 0xFFFF` per parola, poi `scrivi_c(...,0)`) è quello di `veloce.Macchina.scrivi_ingressi`
     (`veloce.py` r. 167-172).
   - *Prove:* nelle 35 corse misurate l'impronta è sempre la stessa
     (`grep -ohE "impronta [0-9a-f]{16}" corsa-*.log | sort | uniq -c` → `35 impronta 68aff4b0567ced7e`). Con un
     secondo firmware fatto da me (`00100073`, ebreak a 0, trap dopo 16 cicli) `rtl-base`, `rtl-uvm17`, `rtl-uvm20`,
     `gus-base` e `gus-uvm20` danno tutti `impronta 08eb1d38d4c10923`. Ho rifatto il guscio rotto con UVM:
     `UVM_ERROR : 4`, `impronta 7b7be821e2cf026e`, come scritto.
   - *Il confronto prenderebbe un errore?* Solo se è grossolano, cioè se il firmware non finisce o cambiano i cicli. Un
     errore sottile lo prende solo chi confronta l'impronta a occhio: rilievo 1.
2. **Misure di tempo e conti corretti, numeri uguali ai file?** Sì, con una frase sbagliata (rilievo 3).
   - L'avvio pesa poco. Con il firmware che va in trap subito, il programma intero dura 4-24 ms, cioè al massimo
     0,04 µs per ciclo su 621.533 cicli.
   - Il tempo è di un solo core (corsa rotta UVM: `real 48.372s`, `user 48.221s`).
   - Rifatto in un terzo modo (Python, accoppiando le ripetizioni): B = 8,988 / 9,955 / 11,479 / 12,397 µs, uguali ad
     `analisi.txt`.
   - Velocità: (107,87 + 8,99) / (35,97 + 8,99) = 2,60, come in tabella.
   - Le altre cifre controllate sono giuste: 57×, 13-33%, 153.693 accessi, "entro l'11%" (10,8%), 7,7-10,3%.
3. **Affermazioni non sostenute o con l'etichetta sbagliata?**
   - Il titolo della risposta confronta due cose diverse e non porta etichetta (rilievo 2).
   - Il controllo negativo di P1 è detto MISURATO, ma non ha né file né script (rilievo 5).
   - La frase "differenze sotto 0,05 µs" è falsa (rilievo 3).
4. **Cosa manca rispetto a G0 e U0 del piano?**
   - Il confronto automatico dell'impronta e delle prove rotte (rilievo 1). È la base di G4 ("hash per ciclo uguale").
   - In U0 la prova del guscio non prende errori di tempi: lo scoreboard di Antmicro confronta solo le lunghezze degli
     impulsi, e un registro in più o in meno non le cambia. La relazione lo dice (r. 151), quindi non lo conto come
     rilievo.
   - Il piano (r. 469) dice "il banco della prova è quello di U0". G0 usa invece un banco scritto apposta, perché
     l'esempio Antmicro non ha un chip. La scelta è motivata in r. 131, ma la deviazione va scritta nella proposta di
     modifica del piano.
   - Il resto lo dichiara la relazione stessa: banco UVM con più agenti, Verilator multithread, valori X, più clock,
     uscite combinatorie (G3), FPGA.

## Rilievi

### 1. ALTO: nessun programma confronta l'impronta, e le prove rotte non controllano nulla. Un guscio sbagliato passa come "OK"

**Cosa:** la relazione dice che la prova seria è l'impronta di ogni bit letto a ogni ciclo (`RISULTATI.md` r. 13-14,
r. 151). E dice che il guscio rotto "viene preso" e che "senza questa prova l'uguaglianza non direbbe nulla" (r. 17-18).

**Codice:**
- Il test UVM controlla solo testo, fine e cicli, non l'impronta (`uvm-pico/pico_pkg.sv` r. 213-215):
  `if (env.sb.testo != atteso_testo) `uvm_error(...)`, poi `fine` e `cicli`. Lo stesso fa `uvm-pico/tb_base.sv` r. 56
  (`if (testo != "ok\n" || fine != 32'd3331305460 || k + 1 != 621533)`).
- `misura.sh` r. 20-22 decide "OK" da `G0 base: OK` o da `UVM_ERROR :    0`.
- `rifai.sh` r. 28-29 lancia le prove rotte con `| grep ... || true`: stampa e va avanti in ogni caso.
- In tutta la cartella nessuno script confronta impronte (`grep -rn "impronta\|68aff4b0"` trova solo le stampe).
- Inoltre `tb_base.sv` esce con 0 anche in errore: ho lanciato `obj-rotto-base/Vtb` e ho avuto
  `G0 base: ERRORE: nessun trap in 1000000 cicli` con `uscita 0`.
- L'impronta non è nemmeno salvata in `risultati/`: `misure.csv` non ha una colonna per lei, e i log stanno fuori dal
  repo, in `/home/claude/g0u0/lav`.

**Controesempio (eseguito):** in `/tmp/rev-g0u0/rotto2` ho fatto una copia di `guscio_pico.cpp` con un errore vero di un
ciclo. Nel ciclo in cui il banco risponde, la porta mostra `mem_valid = 0`, mentre PicoRV32 lo tiene a 1 finché vede
`mem_ready` al fronte. Il motore riceve gli ingressi giusti. L'ho compilata con lo stesso comando di `costruisci.sh`
(banco semplice) e lanciata:
```
G0 base: cicli 621533, accessi 153693, scritture 11075, testo "ok\n", fine 3331305460, impronta cc24953d101cd4ef
G0 base: OK            (uscita 0)
```
Il guscio è sbagliato su un bit che il banco legge (`mem_valid`, hashato a ogni ciclo, come in `banco_pico.usate`), ma
`misura.sh` lo segnerebbe OK e `rifai.sh` non direbbe nulla. Solo l'impronta cambia (`cc24…` invece di `68af…`), e la
guarda soltanto chi la confronta a mano. Nel banco UVM sarebbe lo stesso: `report_phase` non legge l'impronta. La prova
rotta della relazione (uscite in ritardo di un ciclo) mostra solo che il controllo di fine prende un errore che rompe
il firmware. Non mostra che il confronto dell'impronta prende qualcosa.

**Correzione proposta:**
- passare l'impronta attesa (`+IMPRONTA=68aff4b0567ced7e`) e dare `uvm_error` / `ERRORE` se è diversa;
- salvare l'impronta in `misure.csv` e far fallire `analisi.py` se le impronte delle varianti non sono uguali;
- in `rifai.sh`, uscire con errore se una prova rotta non fallisce;
- aggiungere questo guscio "sottile" come seconda prova rotta: deve fallire solo per l'impronta;
- `$fatal` invece di `$display` + `$finish` in `tb_base.sv`, così l'uscita non è 0.

### 2. MEDIO: la risposta in breve confronta due cose diverse e senza etichetta

**Cosa (r. 30-31):**
- "Sì, la strada regge con UVM, e il numero è migliore della stima."
- "il banco misurato costa 9-12,4 µs per ciclo, cioè il 7,7-10,3% del tempo di Verilator su lr10, non il 20-50%
  supposto."

**Perché non regge così:**
- Il 20% della stima è la quota del banco UVM di un SoC vero: "esempio di van der Schoot e Yehia, DVCon" (`velocita.py`,
  docstring), "con l'80% del tempo nel chip e il 20% nel banco" (`STIMA.md` §2).
- Il banco misurato è "un banco piccolo (un agente, una porta di memoria)", e per un SoC grande "quanto costa per ciclo
  non l'ho misurato" (`RISULTATI.md` r. 22-24, scritto dalla relazione stessa). Quindi il numero misurato non è
  "migliore della stima": misura un'altra cosa.
- Inoltre il 7,7-10,3% è B / (T_VER + B), con B misurato "su questa macchina" (r. 5, r. 15: Xeon a 2,30 GHz, 4 core)
  e T_VER = 107,87 µs RIPORTATO da Parendi (r. 103) su un'altra macchina. È una STIMA che mette insieme due macchine,
  ma in r. 31 non ha etichetta e non dice delle due macchine.

**Correzione proposta:** in r. 30-31 scrivere che il costo di un banco UVM con un solo agente è MISURATO (9-12,4 µs per
ciclo su questa macchina). La quota su lr10 (7,7-10,3%) e la velocità (2,0-2,6×) vanno con l'etichetta STIMATO, con le
due macchine dette. E "migliore della stima" va solo dopo la misura con N agenti o su U5. Il risultato è buono e va
detto. Per arrivare a una risposta sui banchi dei clienti la strada c'è già, ed è il "Prossimo passo" della relazione:
1, 2, 4 e 8 agenti.

### 3. BASSO: la frase "differenze sotto 0,05 µs" fra Python e awk è falsa

`RISULTATI.md` r. 85: "stessi numeri in Python con le medie e in awk con le mediane, differenze sotto 0,05 µs". Dai
file:

| Voce | `analisi.txt` | `analisi_awk.txt` | Differenza |
|---|---|---|---|
| B UVM 2020, modo 2 | 12.397 | 12.247 | **0,150 µs** |
| quota UVM 2020, modo 2 | 10.3% | 10.2% | |
| quota UVM 2017, modo 2 | 8.4% | 8.5% | |

La causa sta in `gus-uvm20`: 2 corse su 5 sono più lente di circa 0,45 µs per ciclo (B per ripetizione: 12,698 /
12,231 / 12,636 / 12,172 / 12,247). Le velocità cambiano solo alla seconda cifra decimale (2,43 contro 2,44), quindi le
conclusioni non cambiano. **Correzione:** scrivere "differenze fino a 0,15 µs (UVM 2020 modo 2: la media risente di 2
corse più lente)".

### 4. BASSO: uscite chiamate "combinatorie" che in PicoRV32 sono registri

`RISULTATI.md` r. 62-63 e `guscio/guscio_pico.sv` r. 4-5 dicono: "le uscite combinatorie (`mem_la_*`, `pcpi_*`, `eoi`,
`trace_*`) restano a 0". In `picorv32.v`, però, sono registri assegnati con `<=` al fronte:
- `pcpi_valid` (r. 110, 1469, 1592), `pcpi_insn` (r. 111, 1038);
- `eoi` (r. 121, 1476, 1512);
- `trace_valid` e `trace_data` (r. 158-159, 1452, 1519-1523).

Sono combinatorie davvero solo `mem_la_*` (r. 379-382, 405-419) e `pcpi_rs1`/`pcpi_rs2` (r. 191-192). Il vero limite di
G0 è un altro: riproduce solo le 6 uscite che questo banco legge (`USCITE` in `prepara_pico.py` r. 33), e le altre 9
sono a 0, registri compresi. Per questo banco non cambia nulla, perché quelle porte vanno a fili non usati. Ma chi legge
può pensare che G0 copra già tutte le uscite registro. **Correzione:** "solo le 6 uscite usate dal banco; le altre
restano a 0 (alcune sono registri, altre combinatorie: queste ultime sono G3)".

### 5. BASSO: il controllo negativo di P1 è detto MISURATO ma non ha né file né script

`RISULTATI.md` r. 158-159: "Controllo negativo: una libreria che chiama `Verilated::threadContextp()->time()` ne ha 5."
Il dato non c'è in `risultati/p1_nm.txt`, che contiene solo la libreria del guscio, e non c'è nemmeno in `rifai.sh`
r. 111-113, dove c'è solo il conteggio sulla libreria del guscio. Quindi non si può rifare dal repo. **Correzione:**
mettere la libreria negativa in `rifai.sh` e salvare il suo `nm` in `risultati/`, oppure scrivere "non salvato".

## Specialisti (`--all-specialists`, fatti da me uno per uno)

| Specialista | Esito |
|---|---|
| testing | rilievo 1 |
| security | NO FINDINGS: nessun ingresso non fidato. I `subprocess` hanno argomenti in lista (`prepara_pico.py` r. 71) e gli script usano solo percorsi dati da chi li lancia |
| performance | NO FINDINGS: il guscio fa 11 scritture e 6 letture per ciclo, poco rispetto ai 36,9 µs del modello |
| api-contract | NO FINDINGS sulle firme DPI: SV e C coincidono argomento per argomento in `gu_inizia`, `gu_ciclo`, `gr_inizia` e `gr_ciclo`. L'uscita 0 in errore di `tb_base.sv` è nel rilievo 1 |
| state-machines | NO FINDINGS: lo stato `pronto`/`dato` del driver UVM, di `tb_base.sv` e di `solo_motore.cpp` è quello di `banco_pico.py` (r. 38-66), ciclo per ciclo |
| data-migration, design | non si applicano (niente dati salvati né interfaccia): NO FINDINGS |
| maintainability (solo consiglio) | percorsi fissi `/home/claude/g0u0/est/uvmcore/src` (`costruisci.sh` r. 15, `u0/costruisci_u0.sh` r. 15) e `/home/claude/venv-slang`. `rifai.sh` li sovrascrive, quindi non è un difetto |
| simplification (solo consiglio) | NO FINDINGS |
| cross-cutting | i `|| true` delle prove rotte e la mancanza di un confronto delle impronte sono nel rilievo 1. Nient'altro |

**Audit dei casi limite (fatto qui, senza voce esterna):**
- avvio con un firmware che va in trap subito: impronte uguali fra chip e guscio, avvio ≤ 24 ms;
- uscita del programma quando la prova fallisce: rilievo 1;
- un solo thread: `real` ≈ `user`;
- ultimo tag di Verilator: `git ls-remote --tags` → `v5.054`, come dice la relazione;
- commit di Antmicro, UVM, Verilator e PicoRV32: uguali alla tabella (`e2c9b49a`, `78c06547`, `bbb60a4`, `ef203c2`);
- `size()` e `used()` di UVM: `uvm_tlm_fifos.svh` r. 93-95 e r. 102-104, come scritto;
- puntatore nullo di U0: `sig_scoreboard.svh:24` in tutti e due i log rotti, come scritto.

## Cosa non ho verificato

- Che durante le misure non girasse altro sulla macchina: la relazione lo dichiara, io non posso rifarlo a posteriori.
- L'orario del sì di Mirco (11:55 UTC).
- Il funzionamento dello stesso banco UVM con il guscio "sottile" del rilievo 1. L'ho provato solo con il banco
  semplice. Che UVM non lo prenderebbe lo dico dal codice (`pico_pkg.sv` r. 213-215), non da una corsa.
