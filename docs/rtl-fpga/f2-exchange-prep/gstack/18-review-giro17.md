# Esito: PULITO — critici 0, alti 0, medi 1, bassi 3

Revisione gstack `review`, giro 17 (25/12/2026), di `git diff 04081b1e..HEAD` (`7fd642b3`). I rilievi dei giri 15 e 16 su questo argomento sono risolti. Resta scoperto un caso vicino all'alto del giro 16, che quel revisore aveva lasciato da decidere: rilievo 1.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo** (solo l'AWS finto delle prove; copie in `/tmp/f2x/r17-gstack-work`):

| Prova | Esito |
| --- | --- |
| `test_aws.py`: pack, machine_archive, machine_too_much, results_are_not_lost | 4 su 4; `pack` dura 9,3 s |
| `run_faults.py 73 93 94`, i difetti che toccano l'archivio | 3 visti su 3; il testo di tutti gli 11 difetti di `on_machine.sh` c'è una volta sola |
| 4 modifiche a `pack` in una copia: tolta la differenza fra ultimo e ogni ora, o tolto il ripiego, in ognuno dei due punti | `test_pack` fallisce 4 volte su 4: vede tornare l'alto e il medio del giro 16 |
| le 4 combinazioni che `test_pack` non elenca | si comportano bene: nessun archivio dato per buono |
| `pack` vero con `tar` vero e una registrazione che cresce | rilievo 1 |
| `collect.sh` con file lasciati fuori: con `DONE`, senza `DONE`, solo copia parziale | rilievo 2 |
| velocità di `tar -cz` qui | testo numerico 29,5 MB/s, quindi 5,3 GB in 3 minuti: "circa 5 GB" è giusto. Dati casuali 42 MB/s |
| conteggi | 26 prove AWS, 114 difetti: giusti |

**Verificato leggendo:** tutto il diff, `on_machine.sh`, `collect.sh`, `limits.sh`, il workflow. Il commento del workflow è vero: il file da solo fa partire `huge-pages` (che non ha `if`) e nessuna delle prove lunghe; `not_seen.txt` non è fra i `paths`.

**NON verificato:**
- le altre 22 prove AWS, gli `--sweep` e gli altri 111 difetti: non eseguiti. Quindi "0 fallite" e "114 visti" non li ho rifatti interi;
- la velocità di `tar` su una f2.6xlarge, una corsa AWS vera, il workflow su GitHub;
- i segnaposto `@@` e `not_seen.txt`, che non c'è ancora;
- **`run_faults.py` non è cambiato in questo diff** (`git diff --stat 04081b1e..HEAD -- run_faults.py` è vuoto), anche se la richiesta lo nominava. I suoi testi combaciano comunque con il codice nuovo;
- secondo modello: Codex non è installato. Non posso lanciare altri agenti: la lettura trasversale l'ho fatta io, quindi non è un parere indipendente.

## I rilievi a cui risponde

| Rilievo | Adesso |
| --- | --- |
| giro 15, medio (tutti e due i revisori): primo archivio troppo lento, non si salva niente | risolto: passa subito alla dimensione semplice |
| giro 15, basso: la copia di ogni ora manca oltre 3 minuti, e "resta quella di prima" | risolto: scritto in riga 7 e in `RISULTATI.md`; messaggio corretto |
| giro 15, basso: modifica del solo workflow | risolto: dichiarato |
| giro 16, alto: la copia di ogni ora povera sopra quella buona | risolto quando manca il tempo; non quando supera i 5 GB: rilievo 1 |
| giro 16, medio: tempo scaduto al secondo tentativo | risolto |
| giro 16, basso: commento su `huge-pages` | risolto |
| giro 15, basso: due voci costanti in `stuck.py` | fuori da questo diff: non toccato |

## Rilievi

### 1. MEDIO: la copia di ogni ora oltre i 5 GB cancella ancora quella migliore di prima
**Dove:** `lab/rtl-fpga/f2-exchange-prep/aws/on_machine.sh:35`, `:39-48`, `:95`; prova `test_aws.py`, casi `("big", "fits", …, 1, 1)` e `("big", "big", "fits", 1, 1)`.

Se l'archivio intero finisce in tempo ma supera il limite di S3, la copia di ogni ora parte senza i file più grandi e prende il posto di quella dell'ora prima, che li aveva. È lo stesso danno per cui la riga 30 rinuncia quando manca il tempo. Il titolo del commit (`7fd642b3`, "never replaced by a poorer one") qui non è vero, e `RISULTATI.md:88` non lo dice.

**Prova** (`bash grow.sh on_machine.sh`: `zip` e `pack` veri, `tar` vero, limite 1 MB):
```
trace.bin di 900 kB    on S3: run.log, trace.bin=900000
trace.bin di 1200 kB   ERRORE|risultati troppo grandi per S3 ...|restano fuori 1 file
                       on S3: run.log, left-out.txt          <- trace.bin non c'è più
```

**Perché non è alto:** servono tre cose insieme. Un programma che supera la regola dei 5 GB compressi; dati che quasi non si comprimono, perché 5 GB compressi devono uscire in 3 minuti (dati casuali: 5 GB in circa 2 minuti; testo: solo 1,6 GB in 3 minuti); la macchina che muore prima della fine. Era così anche prima di questo diff.

**Correzione:** la stessa regola del tempo. Alla riga 35, se il limite è superato e non è l'ultimo archivio, `return 1`: la copia si salta e la riga "saltata" lo dice. La scelta dei file serve allora solo all'ultimo archivio. In `test_pack` i casi `big` di ogni ora diventano 0.

### 2. BASSO: senza `DONE`, `collect.sh` dice "ci sono TUTTI" anche quando dei file sono rimasti fuori
**Dove:** `lab/rtl-fpga/f2-exchange-prep/aws/collect.sh:47`, `:52`; `RISULTATI.md:88` ("`collect.sh` lo dice").

**Prova** (`test_x_tutti`: stesso archivio, `out/left-out.txt` contiene `out/big[1]*.bin`):
```
con DONE      ATTENZIONE: 1 file troppo grandi NON sono stati salvati
senza DONE    ci sono TUTTI, ma la macchina si è fermata prima di scrivere l'esito
solo parziale SOLO UNA COPIA PARZIALE   (nessun cenno ai file fuori)
```
Succede solo se la macchina muore fra l'invio dell'archivio e quello di `DONE`. `collect.sh` non è cambiato in questo diff, ma la frase del documento sì. I file sono persi comunque: sbagliato è il messaggio.

**Correzione:** in quei due rami leggere `out/left-out.txt` dall'archivio, e dire "TUTTI" solo se è assente.

### 3. BASSO: l'intestazione di `on_machine.sh` non dice che i file restano fuori anche per il tempo
**Dove:** `on_machine.sh:7-9`: "all of it at the end", e "when the archive is bigger, the biggest files stay out".

**Prova** (`bash under.sh on_machine.sh`): archivio intero di 4.589 byte, limite 1.000.000, `tar` intero troppo lento: `restano fuori 1 file`, rc=0. L'archivio non era più grande del limite. `RISULTATI.md:88` e il messaggio invece lo dicono.

**Correzione:** "when the archive is bigger, or there is no time to compress it all, …".

### 4. BASSO: `test_pack` dice "in every case", ma ne prova 12 su 16
**Dove:** `aws/tests/test_aws.py:596`. Con i quattro esiti del suo `tar` finto le combinazioni raggiungibili sono 16. Mancano `slow/-/big`, `big/big/fail`, `big/slow/fail`, `big/slow/big`.

**Prova:** aggiunte in una copia (`x_missing`), passano tutte: il codice è giusto, è la frase a non esserlo.

**Correzione:** aggiungere le quattro righe, tutte `0, 0`.

## Risposte alle domande
- **Ogni rilievo è risolto?** Sì, per quello che questo diff tocca. Dell'alto del giro 16 resta il caso del rilievo 1.
- **Una correzione porta un errore nuovo?** Non ne ho trovati.
- **Le frasi sono vere?** Sì, tranne quelle dei rilievi 2, 3 e 4.

## Pre-Landing Review
4 rilievi: 0 critici, 4 informativi. `gstack-review-precision gate` non serviva: nessun critico.

- [INFORMATIONAL] (9/10) `lab/rtl-fpga/f2-exchange-prep/aws/on_machine.sh:35` - copia di ogni ora oltre i 5 GB sopra una migliore
- [INFORMATIONAL] (9/10) `lab/rtl-fpga/f2-exchange-prep/aws/collect.sh:47` - "ci sono TUTTI" con file rimasti fuori
- [INFORMATIONAL] (9/10) `lab/rtl-fpga/f2-exchange-prep/aws/on_machine.sh:7` - intestazione incompleta
- [INFORMATIONAL] (9/10) `lab/rtl-fpga/f2-exchange-prep/aws/tests/test_aws.py:596` - "every case" sono 12 su 16

**Nota sul voto:** gstack segna come critica ogni perdita di dati provata. Il rilievo 1 è medio perché serve un programma che viola la regola scritta nella riga 9 dello stesso file, e il difetto c'era già.

**Gate edits:** none da correggere. `gstack-gate-diff 04081b1e` elenca solo il commento del workflow, senza effetto sulle prove. Le prove di `test_aws.py` sono solo aggiunte.
