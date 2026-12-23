# 01 — `plan-eng-review` su `PIANO.md` e `corsia_lr10.py` (23/12/2026)

**Come è stata eseguita:** letti `SKILL.md`, `preamble.md` e `review-sections.md` (tranne le r. 1110-1236, che servono solo a lanciare il revisore esterno); fatti preambolo, Scope Challenge, righe di realtà, le 4 sezioni, uscite. Nessuna domanda: ogni scelta è
"deciso da Claude, da rivedere". Non fatti: revisore esterno (a parte, come chiesto), registro delle domande con le griglie (nessuna domanda permessa), aggiornamento di gstack, ricerca sul web (il metodo è già nel repo).
Commit 1335f0cc, bersagli non ancora nel git. Prove mie in `/tmp/eng` (al più 2 GB, sotto 2 minuti); usata anche l'uscita della vostra prova corta `/tmp/cl` (FPGA 5, 315 core, 1 giro e 1 passo).

**Risposte.** Domanda 1: sì, le corse bastano. Domanda 2: non ancora, manca la regola sui semi (rilievo 1). Corsia come `vincolo.py`: sì, tranne il conto dei registri (5).
Stesso programma di O8: sì. `ricontrolla.py`: la lista è giusta e fattibile, ma non guarda i banchi (4).

## Confermati (MISURATO o letto nel codice)
- Stessa strada di O8: `lr10.programma`, `o8.usa(N, seme)`, `compila.compila(..., lut=True, sposta=False)` (`corsia_lr10.py` r. 128-141 = `o8-memorie/lr10.py` r. 54-59).
- Stessa corsia di `vincolo.py`: `CC.calendario_lista = CV.calendario_vincolato`, 4 copie, tetto 256, `verifica_banchi` sul finale; opzioni 10/30/8/2 = `GRANDE` di `rifai.sh` r. 14.
- La corsia vuota deve ridare i tempi del compilatore nodo per nodo (`misura_fpga` r. 484-486): il controllo c'è e ferma la corsa.
- **Il secondo modo funziona:** ho scritto un ricontrollo di prova da W e dal `.pkl`, senza archi del compilatore: 413.257 nodi, 0 errori, VCPL 2.211 = 2.211, 10 s, 557 MiB. Una `scrivi` spostata al ciclo 1 viene trovata.
- Primo numero, parziale: FPGA 5 a 315 core 2.687 → 2.211 con la corsia (contro 2.570 a 331: velocità 1,12 con t_x 2,74, STIMATO). Limite 1.725, carico massimo 1.461: qui **non** comanda il lavoro, al contrario di quanto il piano si aspetta.

## Da correggere
1. **ALTO (9/10) — `PIANO.md` r. 35 e 53-55: la soglia del 5% della domanda 2 è più piccola della variazione fra i semi, e il piano non dice quale numero si confronta** (seme 1, mediana o migliore).
   Prova, dai JSON di O8 (N 4, semi 1/2/3): FPGA 5 a 331 = 2.570/2.843/2.568 (11%); FPGA 6 a 420 = 2.691/2.320/2.480 (16%). Macchina 420 contro 331, t_x 2,74: 0,96 col seme 1, 1,05 col 2, 0,995 col 3: la
   risposta cambia segno. Il 5% di velocità vale circa il 6% di VCPL. *Limite:* è il rumore senza corsia; con la corsia non è misurato.
   *Correzione:* scrivere prima delle corse: "semi 1, 2, 3 sulle FPGA 5 e 6 e su ogni altra entro il 7% dalla più lenta, per 315 e 420 con corsia e 331 senza; macchina del seme s = massimo delle FPGA (seme 1 dove s manca). I core
   oltre 331 servono se la mediana dà almeno 1,05 e tutti e tre i semi stanno sopra 1; non servono se tutti e tre stanno sotto 1,05; altrimenti 'non deciso' e si aggiungono i semi 4-6."
2. **MEDIO (9/10) — r. 38-41 e 68: la memoria è provata sul caso più piccolo; a 420 core due corse insieme non ci stanno.** O8 ha già misurato (`picco_mib`) 6,8-6,9 GB per 6 FPGA su 8 a 420 core: in due 13,6-13,8 GB, oltre
   l'80% dei 16 GB (12,9, regola di `CLAUDE.md`). In più la prova aveva `--affina 1`: su un chip piccolo ho contato 3 grafi vivi insieme con 1 passo e 5 con 30.
   *Correzione:* a 420 una alla volta; a 315 due solo dopo aver misurato la FPGA 6 con le opzioni vere; tempo 16 × 25-45 min = 7-12 ore più i semi, non 5-7.
3. **MEDIO (10/10) — r. 69-70: il piano B a 16 posti si ferma con un errore.** `--nf 16` → `ValueError: min() iterable argument is empty` (`calendario_vincolato.py` r. 162), perché posti, porte e `PB` restano 8.
   *Correzione* in `una`: `CV.OPZ.posti = CV.OPZ.porte = CV.PB = o.nf`. Provata: la corsa finisce, controlli vuoti (`PB` da solo a 8 farebbe sovrapporre i banchi).
4. **MEDIO (9/10) — r. 60-63: `ricontrolla.py` non guarda i banchi, il vincolo proprio della corsia.** Prova: con tutti i posti e le porte messi a 0 nel `.pkl`, il ricontrollo della lista dà 0 errori. Li guarda solo
   `verifica_banchi`, che usa le stesse `letture`, `copia` e `banco` del calendario. E non si può rifare: `disegno` non salva il banco di costanti e ingressi (2.712 letture su 18.642).
   *Correzione:* in `disegno` aggiungere `'banco': A.get('banco')`; nella lista: posto e porta unici per ciclo, un indirizzo per banco e campo per ciclo, al più 256 registri per banco, con un guasto per ogni voce. Scrivere anche che W va
   prima passato da `lut.fondi`: i `k` del `.pkl` sono quelli di W fuso (360.539 istruzioni, non 442.861).
5. **MEDIO (8/10) — `corsia_lr10.py` r. 125: `registri=False`, mentre `vincolo.py` usa `--registri`.** Nessuno conta i registri dei core normali con la corsia. O8 è già a 234 su 256 di rete (FPGA 2, 331 core). Sulla FPGA 5 ho contato 129: lì sta; le altre non si sanno.
   *Correzione:* in `ricontrolla.py` contare per core pipeline e rete (`compila_v2._scansione`) e scrivere chi supera 1.792 / 256.
6. **MEDIO (8/10) — r. 44-46: il conto delle LUT vale solo per 315.** A 420 core O8 lasciava 2.586 LUT per core (logica −28%); tolta la corsia con i 206/221 core misurati (59.080 LUT) ne restano 2.446, cioè logica **−33,5%** (STIMATO). A 315 torna: 313.
   *Correzione:* aggiungere il conto a 420 e dire, nella risposta 2, che quei core chiedono una logica più snella di quella di O8.
7. **BASSO — r. 53:** la soglia 2.450 si confronta con 2.570, che non ha la priorità corretta. *Correzione:* usare il 331 corretto (× 0,95). Effetto piccolo: sulla FPGA 5 la correzione vale 18 cicli su 2.687.
8. **BASSO — r. 27-28:** il controllo "stesso programma" è solo a 420. *Correzione:* farlo anche sulle 8 corse a 331 senza corsia, che contengono il 2.570, e farlo fare dal programma delle tabelle.
9. **BASSO — `corsia_lr10.py` r. 121:** il nome del file non dice `nf` né le opzioni: una corsa del piano B (16 posti, meno passi) cancella quella buona. *Correzione:* aggiungerli al nome, e uno `esegui.sh` con i comandi e `--o` nel repo, non in `/tmp`.

## Aperti
- Il VCPL finale con 30 passi e le altre 7 FPGA: lo dicono le corse. Se comanda ancora la FPGA 5, la differenza fra 315 e 420 può essere piccola: per questo il rilievo 1 va chiuso prima.
- Frequenza con corsia, incroci e core insieme: fuori dal piano, dichiarato.

## Uscite della skill
- Scope Challenge: accettato com'è (2 programmi, nessuna classe di servizio nuova); riuso giusto di O8 e della corsia. Architettura 2 (1, 6), codice 3 (3, 5, 9), prove 3 (4, 7, 8), prestazioni 1 (2).
- Flusso: `w{p}.pkl → fondi → divisione O8 → P0 (= JSON di O8?) → corsia + affina → verifica, verifica_banchi → JSON, .pkl → ricontrolla → tabelle`. Buco: `.pkl → ricontrolla` senza banchi. Guasti muti senza prova: 1 (registri dei core normali).
- Fuori: cambiare corsia o compilatore, Vivado, AWS. Lavoro in fila: prima 1-6, poi le corse. TODO: nessuno. Voce esterna: a parte.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|---|---|---|---|---|---|
| Eng Review | `/plan-eng-review` | Architettura e prove | 1 | ISSUES OPEN | 9 rilievi, 1 guasto muto |

**VERDICT: NON PULITO** — CRITICO 0, ALTO 1, MEDIO 5, BASSO 3. NO UNRESOLVED DECISIONS
