# 13 - gstack `plan-eng-review`, piano della rimisura (23/12/2026)
Oggetto: `PIANO-RIMISURA.md`, `rimisura.py`, `rimisura.sh`. Fatto in fila da un solo revisore; saltati preambolo, telemetria, domande e voce esterna. Nessuna corsa sui Rocket.

**Portata:** giusta, tre corse e due programmi piccoli. **Non guardato:** i tre Rocket con la correzione (è lo scopo della rimisura).

## Provato che va bene
- **Cambia solo la divisione.** `vincolo.py` prende le opzioni da `rifai.sh`; sul PicoRV32 k 16 `rimisura.py` ridà 200/200/160, "uguale" su tutto il json, e con `--verilator` 2.774 letture e 1.232 uscite, 0 diverse. `con_catene` vale anche nel B 2 (`affina` chiama la stessa funzione globale).
- **`con_catene` non allarga le catene:** unisce anche chi legge il riporto da una `SET`, ma questi casi sono 0 su PicoRV32, Rocket piccolo e Rocket grande (gruppi = catene: 9, 51, 115). 6 core non guardato.
- **I controlli vedono i guasti.** Senza correzione, PicoRV32 k 4 si ferma: 1 legame spezzato, `{'riporto': 1}`, nessun json. Con N=1 `ricontrolla` trova: memoria nella corsia, memoria in un altro core, `LST` spostata, legame spezzato fra due core normali, VCPL falso.
- **`rimisura.sh` si ferma** (python finto) se fallisce sr1, br1 o br6 (uscita 1), e se awk trova un legame spezzato.
- **Numeri giusti:** soglie 704,0 / 789,6 / 1.935,4; 674, 789, 1.851, 10.427; tempi 378, 556 e 1.247 s.

## Rilievi
1. **MEDIO - il piano B "più giri" non si può fare e su due chip non cambia niente.** Il piano dice `--migliora` 30 "come la corsa lunga". `rimisura.py` r. 31-34 ha solo `nome`, `--verilator`, `--o`, `--tsv`. Rocket piccolo e grande hanno già `--migliora 30 --affina 150 --pazienza 15`
   (`PIENO` in `rifai.sh`; `argv` di `vincolo-br1_k128_Lf4_s4-gruppo-n4.json`): si rifarebbe la stessa corsa. Solo il 6 core ha 10, e la corsa lunga cambia anche `--migliora-affina` (da 2 a 10).
   *Correzione:* un'opzione in `rimisura.py` che cambia i giri; 6 core = opzioni `LUNGO`; Rocket piccolo e grande = `--migliora-affina 10` (oggi 5) o `--migliora 60`. Scrivere nel json le opzioni usate.
2. **MEDIO - per dire se cambia la scelta di Lf 4 manca il confronto con i due gruppi da 4.** Il piano dice "cambierebbe solo se" Lf 4 perde contro Lf 2. Ma il margine 0,087 che cita è quello del gruppo da 4 posti (`registri/RISULTATI.md` r. 58 e 223); Lf 2 a 8 posti ha -0,229 e non regge i 250 MHz.
   L'alternativa vera è il piano C (r. 247-256), alla stessa frequenza, quindi senza il fattore 1,057: 693, 779, 1.924 (lunga 1.840). Oggi Lf 4 è a -2,7%, +1,3%, -3,8% (+0,6%).
   *Correzione:* aggiungere questa riga di confronto e la sua soglia (per esempio oltre il 4%, l'incertezza già scritta: 721, 810, 1.914 con la corsa lunga), dicendo che anche quei numeri sono colpiti o dubbi; togliere "solo".
3. **BASSO - sul Rocket grande la soglia è già toccata.** Oggi 789, soglia 789,6: un ciclo in più è insieme "rumore" (fino al 4%) e "si propone di rifare Lf 2". *Correzione:* dire quale regola vince.
4. **BASSO - "si salva il calendario" non succede.** All'errore `rimisura.py` r. 57 esce prima di scrivere il TSV (r. 59): provato, cartelle vuote. Sul 6 core sono circa 21 minuti da rifare. *Correzione:* salvare `d` (`corsia_lr10.salva`) prima di uscire, o togliere la frase.
5. **BASSO - il secondo conto accetta file vuoti.** Con 9 TSV vuoti `rimisura.sh` esce 0 ("0 0 0"): controlla gli spezzati, non quanti legami ha contato. *Correzione:* chiedere anche `$2` uguale a 108, 299 e 2.118.
6. **BASSO - se una corsa fallisce, lo script esce muto e le altre restano vive.** Provato: sr1 fallita, nessun testo, e il json di br6 compare dopo l'uscita. *Correzione:* `trap 'kill $(jobs -p) 2>/dev/null || true' EXIT` e una riga che dice quale registro guardare.

Nota, non un rilievo: `limite` nel json è quello del calendario a lista (Rocket grande 829, sopra il B 2 di 789): nella tabella va chiamato così.

NON PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 4 BASSO
