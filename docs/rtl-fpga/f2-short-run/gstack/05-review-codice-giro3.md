# Revisione gstack `review`, giro 3: kit della seconda corsa breve (commit a1a12974)

**CRITICI 0, ALTI 0, MEDI 0, BASSI 2. PULITO.**

Le correzioni del giro 2 ci sono tutte e fanno quello che dicono. Non ho trovato nessun caso in cui una macchina resta accesa oltre i freni, un risultato si perde o l'esito dell'allarme è falso. I due bassi non fermano il lancio.

## BASSI

### B1. Se la macchina non riesce a scaricare i file, l'ora scritta da `launch.sh` è troppo tarda di 30 minuti
`aws/on_machine.sh:140` (`HOLD_MIN=60`) e `aws/launch.sh:31-32` (3600 secondi, `shutdown -h +60`)
- **Che cosa succede:** `launch.sh` scrive "NON DOPO LE" partenza + 60 minuti, contando che la macchina resti accesa 90 minuti dopo la fine. Se però un file manca o è diverso dal commit, la macchina si ferma subito e si spegne dopo 60. L'ora vera per provare l'allarme diventa partenza + 30.
- **Prova (AWS finto):** file `misura.c` cambiato, ora limite scritta 14:48 (partenza + 60), spegnimento a 60 minuti. Raccolta dopo 40 minuti, quindi in tempo:
  `PROVA DELL'ALLARME: NON FATTA: la macchina si spegne da sola fra meno di 30 minuti, la prova non direbbe niente`
- **Perché basso:** in quel caso le misure mancano comunque e la corsa va rifatta. Si perde solo la prova dell'allarme, e l'esito scritto è vero.
- **Correzione, provata in una copia:** 90 al posto di 60 in `on_machine.sh:140` e in `launch.sh:32`, 5400 al posto di 3600 in `launch.sh:31`. Lo stesso caso dà RIUSCITA; `machine_changed_file`, `static` e `user_data_size` passano. Il massimo di 5,10 € non cambia; se nessuno raccoglie, in quel caso la macchina resta accesa 30 minuti in più.

### B2. "Aspetta che finisca (al più 40 minuti)": può durarne 45
`aws/common.sh:11`
- **Prova, dai numeri:** attesa della fine 10 (`WAIT_END_MIN`) + allarme pronto 15 (`ALARM_READY_MIN`) + giudizio 10 (`JUDGE_MIN`) + attesa della terminazione 10 (40 controlli ogni 15 secondi, letti nella AWS CLI) = 45.
- **Perché basso:** chi rilancia a 40 minuti rilegge lo stesso avviso. Non si rompe niente.
- **Correzione:** scrivere "al più 45 minuti".

## Le correzioni del giro 2, rilette una per una
| Correzione | Esito | La prova la controlla davvero? |
| --- | --- | --- |
| un comando alla volta (`only_one`), nei due comandi | giusta; se `flock` manca non si blocca | sì: tolta, `two_pages` fallisce |
| CloudShell in un'altra regione: si ferma prima di parlare con AWS | giusta | sì: tolta, `other_region` fallisce |
| allarme mancante rifatto dentro il ciclo di attesa | giusta, riprova anche dopo un errore di AWS | sì: tolta, o con risposta 2 invece di 1 in `judge.py`, `alarm_missing` fallisce |
| macchina terminata senza azione nella storia: "DA LEGGERE" | giusta | sì, `alarm_no_action_written`; il guasto l'ho letto, non rifatto |
| storia dell'allarme stampata sempre | giusta. Si chiede anche dopo aver cancellato l'allarme: la descrizione del servizio dentro la AWS CLI dice che la storia resta | sì: tolta, falliscono 3 prove |
| riga `MACCHINA` solo se c'è stata la prova | giusta | sì: tolta, falliscono 2 prove |
| testo da incollare salvato in `report.txt` | giusta: a raccolta finita scrive la riga `cat` pronta | sì: tolta, `whole_turn` fallisce |
| conto a 8 FPGA senza l'immagine di riserva | giusta: "NON CALCOLATO. MANCA: M1" | sì: tolta, `compare` fallisce |
| guasto di prova 53, che era rotto | riparato, visto | sì |
| 19,96 kHz | è il numero di `verilator-lr10/RISULTATI-MISURA.md`. 1.000 / (5,5 × 19,96) = 9,11 µs; 2.607 / 250 = 10,43 µs | sì, `compare` |

## Prove eseguite
- **Prove del kit:** 56 su 57, tutte passate. `network_real_sdk`, che scarica da GitHub, non l'ho rifatta.
- **`launch.sh` chiuso a ognuna delle sue 15 chiamate:** 0 sbagliati. Il giro completo dei 127 casi non l'ho rifatto.
- **Errore di AWS dentro `launch.sh`** (non è nelle vostre prove): 27 casi, cioè errore a ognuna delle prime 16 chiamate e risposta persa alle prime 11. Mai due macchine; dopo `collect.sh` non resta mai niente.
- **Errori e pagine chiuse a caso in `collect.sh`:** 60 storie, con allarme buono, morto, bugiardo, fallito e macchina che si spegne da sola, e spegnimenti da 1 a 12 minuti. Allarme buono sempre "RIUSCITA", rotto mai, uno scatto solo, niente rimasto.
- **`launch.sh` e `collect.sh` insieme, macchina che non parte:** finisce bene, macchina terminata.
- **Guasti:** ne ho rifatti 10 (53, 58, 60-62, 79, 86-89) più 4 miei: visti tutti. Il vostro giro completo in sottofondo è finito mentre lavoravo: `results/faults.txt` dice `91 of 91 faults seen` (letto, non rifatto; il file non è ancora in un commit).
- **`compare.py`** con primo tentativo fallito e secondo buono (37 su 37), con l'immagine di riserva (12 su 37) e con un file vuoto (0 su 37): esiti giusti.

## Che cosa ho riletto e va bene
- **Spesa:** senza `FNX_SPENDO=si` non parla con AWS. 2,27 € e 5,10 € tornano.
- **Freni:** 120 minuti e `poweroff` prima di tutto il resto; l'ordine a 90 minuti non supera mai il tetto; l'allarme si toglie solo a macchina terminata.
- **Ordine:** prima i risultati salvi, poi lo scatto, poi l'esito, poi la terminazione.
- **Tempi:** 102 minuti di massimi, sotto 120.
- **Misure:** sorgenti uguali al commit `fb19a1f2`; caricamento dell'immagine uguale a quello del 21/12; i 21 file di `files.txt` ci sono.
- **Segreti nel diff:** nessuno.

**Osservazione, non contata:** se una riga delle misure arrivasse rovinata a metà, `compare.py` si ferma con un errore di Python invece di scartarla. L'ho visto solo con una riga inventata; quelle del 21/12 sono tutte sane. Non dà numeri falsi.

## Le otto prove dell'incarico
1-7 coperte, contro AWS e FPGA finti. La 8 (revisioni pulite) è a posto per questa parte; manca l'esito del revisore esterno di questo giro.

## Come ho lavorato
- **Skill `review` completa:** `SKILL.md`, il preambolo e le due `sections/`, `second-look.md`, `gate-integrity.md` e l'unico file in `specialists/` (`cross-cutting.md`), fatto da me su tutti i file, prove comprese. In questa versione di gstack non ci sono altre liste di specialisti.
- **Saltati:** telemetria, registri, GitHub. **Manca la seconda opinione della skill:** Codex non è installato e non dovevo lanciare altre istanze.
- **Danno che non si annulla, se va male:** soldi spesi in una corsa da rifare.
- **Gate edits:** `gstack-gate-diff` non segna nessuna modifica nei file di prova del kit. Restano i `[skip ci]` nei due commit (RH-14), giustificati dalla regola del progetto sui push. I testi cambiati nelle prove seguono i messaggi nuovi; nessuna prova allentata.
- **Non verificato:** AWS vero, FPGA vera, compilazione su Rocky 8, e se `flock` c'è in CloudShell.
- **File miei:** `/tmp/rg3m/` (`mut.py`, `fuzz.py`, `more.py`, `li.py`, `cmp.py`; `fix/` è la copia con la correzione di B1) e la copia `/tmp/review-gstack-3`. In `/home/claude/fenvix` non ho cambiato niente.
- **Da sapere:** il processo 23757 (`barriera 8 100000000`, cartella `/tmp/fnx-short-k79iaff7`) gira da più di un'ora senza un padre e consuma più di mezzo processore. Viene da una prova, non è mio e non l'ho fermato.
