**Esito: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO.**

# Giro 2 sul kit: `review` di gstack (24/12/2026)

**Skill:** `review` di gstack, tutto il contenuto ("full review"), con tutti gli specialisti (`--all-specialists`). La cartella ne contiene uno solo, `cross-cutting.md`: l'ho passato io, senza altri agenti. In più ho riletto i file per: costo e freni, segreti, prove, correttezza del numero, tempi, prove allentate.
**Non fatto, come da incarico:** registro gstack, telemetria, GitHub, correzioni. Il secondo modello (passo 4 della skill) è il revisore esterno, lanciato a parte.
**Oggetto:** `lab/rtl-fpga/verilator-lr10/` e `../PIANO.md`, file nuovi non ancora nel ramo.

**In breve:** le correzioni del giro 1 reggono tutte. Le ho riprovate con i guasti di allora. Restano quattro dettagli: nessuno cambia il numero, il costo o lo spegnimento.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** le vecchie prove rifatte, le quattro prove del kit, guasti nuovi con gli strumenti finti, la posizione dei thread con il Verilator 5.054 vero su un circuito minimo.
- **NON verificato:** niente è girato su AWS, quindi pacchetti veri, freni veri e durata si vedono solo lì. Le corse vere qui (lr10 e 3×3) erano ancora accese: §6.1 e §6.2 del piano restano aperti. Sul 3×3 non ho visto finire le configurazioni con i profili.

## Le correzioni del giro 1
| Rilievo | Stato | Prova rifatta |
| --- | --- | --- |
| gstack 1 (ALTO), esterno 1: "non manca niente" | **Chiuso** | `guide-20` non compilato: `MISSING\|guide-20-pinned guide-20-auto\|the number is "at least"`. Bloccato una volta in automatico: esce `ERROR` e `MISSING\|guide-20-auto` |
| gstack 2 (MEDIO): una corsa lenta elimina anche l'altro modo | **Chiuso** | Stesso guasto: ora il numero è 13,65 su `20 pinned`, prima era 13,13 |
| gstack 3 (MEDIO): corse finali sprecate, nessun resoconto | **Chiuso** | Blocco alla terza finale: si ferma lì e passa a `thread-pgo` con 5 corse. Tappa finale fermata dal tempo: `test_machine.sh final` dà `NUMBER\|none` e `MISSING` |
| gstack 4, esterno 4: `LINES` | **Chiuso** | In un terminale di 40 righe nasce `lines.txt`, nessun file "40" |
| gstack 5: ucciso scritto come tempo scaduto | **Chiuso** | Ucciso subito: `wrong\|exit code 137`. Programma che ignora lo stop: `late` |
| gstack 6, esterno 2: 64 thread, due modi uguali | **Chiuso** | Verilator vero, 4 thread su 4 CPU: prima li metteva lui anche in "fissato", ora no. Vedi rilievi 3 e 4 |
| gstack 7: macchina ferma dopo un guasto iniziale | **Chiuso** | `launch.sh` chiede una raccolta al minuto 35. Con AWS finto: preparazione fallita, macchina terminata; corsa viva, non toccata |
| esterno 3: errore falso di `scan` | **Chiuso** | Ultimo numero di thread non compilato: zero righe `ERROR\|stage` |
| esterno 5 e 6: numeri del piano, nome nel commento | **Chiuso** | 7,5 GB, 60 GB, 49 corse su c8a; il commento dice `test_fake_aws.py` |
| esterno, `apt-get update` senza attesa | **Chiuso** | `apt-get` finto che fallisce tre volte: alla quarta passa e installa |

## Rilievi nuovi
| N | Voto | Dove | Che cosa e prova | Correzione |
| --- | --- | --- | --- | --- |
| 1 | BASSO | `bench.sh:51` (`say`) | **La riga `MISSING` si taglia a 300 caratteri.** Lista di c8a (9 numeri), solo il 28 compilato e nessuna opzione riuscita: finisce con `guide-8-auto\|the number is ` e perde `"at least"`. L'elenco di quello che manca c'è tutto. Serve che salti quasi ogni cosa | Mettere `at least` prima dell'elenco |
| 2 | BASSO | PIANO §3 punto 6 | **Il piano si contraddice sul blocco.** Dice che un "blocco" elimina il programma, e subito dopo che una corsa non finita elimina solo quel modo. Il codice fa la seconda cosa: una corsa bloccata esce `late`. Ogni corsa resta controllata, quindi il numero è giusto | Togliere "blocco" dalla prima frase, prima di misurare |
| 3 | BASSO | `fake_tools.sh`, `test_bench.sh` | **Una correzione senza prova.** Tolto `VERILATOR_NUMA_STRATEGY=none` da una copia di `bench.sh`: i casi `good`, `slow` e `slow_auto` passano lo stesso. Le altre tre correzioni che ho tolto apposta vengono viste | Far controllare la variabile al `numactl` finto |
| 4 | BASSO | PIANO §2 | **"Lasciar fare a Linux non si prova" non è più esatto.** Con thread pari a tutte le CPU (64 su c8a) "fissato" è proprio quello. Con 4 thread su 4 CPU ogni thread può stare su `0-3` | Aggiungere mezza riga |

## Controlli senza rilievi
- **Prove del kit:** `test_choose.py 60`, `test_bench.sh`, `test_fake_aws.py`, `test_machine.sh` (tutti gli 8 casi): passano.
- **Soldi:** `cost.py` e `cost.awk` danno le stesse 9 righe, uguali alla tabella del piano.
- **Macchina accesa:** freni prima di ogni scaricamento, allarme riletto, terminazione confermata prima di togliere l'allarme.
- **Tempi:** il resoconto di riserva finisce al minuto 285, prima dell'ora limite di raccolta (290).
- **Numero:** le due regole di scelta danno risposte uguali; le 5 finali sono nuove; se la prima scelta cade, il resoconto la mette fra le cose che mancano.
- **Segreti:** ricerca di chiavi e token nei file nuovi: niente.
- **Prove allentate** (`gate-integrity.md`): nessuna.

`Pre-Landing Review: 4 issues (0 critical, 4 informational)`. `Gate edits: none: sola lettura`.

PULITO
