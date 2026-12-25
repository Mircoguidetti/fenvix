# K1, giro 5, skill gstack `review` completa: **PULITO**

Commit 9ec866d0. Riviste le correzioni del giro 4 e i risultati nuovi (contro 5d2945c3), nel contesto di tutto K1 (contro 653ecef1). **0 critici, 0 alti, 0 medi, 2 bassi.**

I tre rilievi del giro 4 sono chiusi e le correzioni non portano errori nuovi. I due bassi riguardano solo quali registri sono salvati accanto ai risultati: le frasi sono vere, il circuito e i programmi non c'entrano.

## Rilievi

### 1. BASSO: la prova "un guasto nel file vero del core" di K1 non è nel file dei risultati
- **Dove:** `docs/rtl-fpga/cl-v4-merge/RISULTATI.md:75` ("la coda sbagliata, e 32.768 parole che diventano 16.384: visti da ogni prova che legge quel file") e `lab/rtl-fpga/cl-v4-merge/results/faults.txt`.
- **Prova:** `grep -cE "queue of the XSENDs|only 16,384|pair-e2|another number of cores" lab/rtl-fpga/cl-v4-merge/results/faults.txt` dà **0**. Il file è ancora quello del riporto (ultimo commit c093175a): 5 guasti, nessuno di K1. Il README della cartella lo chiama "last run".
- **La frase però è vera:** ho rifatto i tre casi nuovi in una copia (`/tmp/rev11/firf.log`). Coda: visto da `model` e da `pair-e2`. 32.768 parole: visto da `wide-memory:0`. Taglia: visto da `large:0`. Esito "every test sees the fault in the real file, alone".
- **Correzione:** quando finisce il caso "core, memory", salvare in `results/faults.txt` il registro di tutti i casi, non solo di quello.

### 2. BASSO: la riga dei 183 guasti del riporto rimanda a registri che ora sono di un'altra corsa
- **Dove:** `docs/rtl-fpga/cl-v4-merge/RISULTATI.md:24`: "183 su 183 … corsa 51682277577 … Registri in `lab/rtl-fpga/cl-v4-exchange/results/`". La stessa riga dice che il circuito di 5d21c288 "dopo non è cambiato", ma K1 l'ha cambiato.
- **Prova:** `grep -c 51682277577 lab/rtl-fpga/cl-v4-exchange/results/*.txt` dà **0** in tutti e tre i file. `faults.txt` e `tests.txt` adesso sono della corsa 51701565621, con 192 guasti. A 653ecef1 il file era quello giusto.
- **Correzione:** nella riga 24 scrivere "registri al commit 653ecef1; quelli di adesso sono di K1", e "non è cambiato fino a K1".

## I rilievi del giro 4

| Rilievo | Stato | Come l'ho controllato |
| --- | --- | --- |
| Skill 1 (BASSO): `LEGGIMI.md` non dice che con la taglia sbagliata non si decide | **chiuso** | c'è la riga nuova, uguale a quello che fa il programma; `regola.py --prova` passa |
| Esterno 1 (MEDIO): spazi in più nelle altre righe di `regola.py` | **chiuso** | 8 corse, 16 modi di sporcare il testo (spazi, tabulazioni, caratteri invisibili, di controllo, accentati) in **ogni** punto: 45.072 risposte, sempre quella del file intatto (31.459) o "NON SI DECIDE NIENTE" (13.613). Anche togliendo, cambiando o raddoppiando ogni carattere: 8.427 risposte, nessuna diversa. Sulle 8 corse intatte la risposta è la stessa di 5d2945c3. Tolta una delle due pulizie, `--prova` fallisce |
| Esterno 2 (MEDIO): in `space_large.py` i due modi con la memoria in 1 su 4 erano in parte lo stesso conto | **chiuso** | due CL intere 2 × 2 con la memoria in un core solo, 5 e 6 URAM come deve essere. Ho ridato al programma vero i numeri salvati, cambiandone uno alla volta: ogni Block RAM e ogni URAM sbagliata fa fallire la prova, tranne le URAM dello scambio, che entra uguale nei due modi, come dice il commento |

## Le frasi e i numeri di RISULTATI §2
- **256, 266, 324 core:** con i numeri dei pezzi salvati, il programma riscrive `space_large.txt` identico. Le percentuali della tabella tornano tutte. Le LUT dei due modi distano al più il 3,2 %, le rette il 3,3 %.
- **Guasti:** nel file ci sono 192 righe, numeri tutti diversi, di cui 4 "it changes nothing": 188 presi. Più 179 su 179 di `guasti4.py`.
- **Registri di GitHub:** ogni riga di `faults.txt` e `tests.txt` è nei registri originali della corsa 51701565621; le 8 parti dei guasti risultano riuscite.
- **"Dopo 9dc83739 il circuito non è cambiato":** vero, nessun file `.sv`, `.vh`, `.v` o `.cpp` cambia.
- **Cicli affiancati a E2:** 6.584.398 + 7.219.882 = 13,8 milioni. **LUT in più per core:** 2.020 − 1.772 = 248.
- **Percorsi, area 8 × 8, maschera:** uguali a `space.txt`, `stima-yosys.txt` e `memory_mask.txt`.
- **51 taglie rifiutate e 3 al limite:** contate in `test_aws_finto.sh`. **12 errori** di `prova_design.py`: contati nel registro. **16 errori** di `prova_rapporti.py`: rilanciata, visti tutti.

## File permessi e dati privati
- I 47 file toccati da K1 sono tutti fra quelli permessi. `PIANO-sintesi-v4.md` cambia solo nel §4. Nessun file cancellato.
- Nessuna chiave, password, email o numero di conto AWS nel diff.

## Altre prove passate
`regola.py --prova`, `make_rtl.py --check`, `fai_aws.py --controlla` (7 file, 22 della corsa), `prova_rapporti.py`, `test_macchina.sh fino_opt`.

## Note, non sono rilievi
- Nella corsa 51701565621 `space.py`, `stima_yosys.py`, `space_large.py` e il gruppo di `fault_in_real_file.py` con "core, memory" risultano **falliti** su GitHub, e il caso senza guasto non era finito. I tre risultati di Yosys salvati quindi non vengono da lì. Il workflow è stato corretto dopo: che basti lo dirà la prossima corsa.
- "Una CL di 6 × 6 non passa in Yosys" (`RISULTATI.md:110`) non ha un registro salvato. Non l'ho rifatta: niente sintesi intere.

## Che cosa non ho provato
Sintesi di CL intere, `space.py`, `space_large.py` e `stima_yosys.py` con Yosys vero; `run_faults.py` e `guasti4.py` interi (letti i registri); `test_aws_finto.sh`, `test_collect.py`, `prova_design.py` e gli altri casi di `test_macchina.sh` (letto l'esito dell'ultimo lancio); Vivado vero, che gratis non si può.

## Come ho lavorato
Skill `review` per intero, sola lettura. Prove allentate (`gstack-gate-diff`): nessuna in elenco nel diff del giro 5; in tutto K1 3 pezzi in elenco, 2 segnalati solo per i `# noqa` sugli import dopo `sys.path`, che non spengono nessuna prova. Gate edits: nessuna. Ruolo trasversale (`cross-cutting`, l'unico specialista installato) fatto da me in sequenza, come chiesto: non è un secondo lettore indipendente. Codex non è installato, quindi la seconda voce della skill manca. Nessuna domanda della skill da decidere. Statistiche non mandate, registro di gstack non scritto.
`/tmp/rk5` non è cambiato. Le mie copie sono in `/tmp/rev11`. Nessuna spesa, nessuna macchina accesa.
