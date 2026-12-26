# Esito: NON PULITO — critici 0, alti 1, medi 0, bassi 4

Revisore esterno, giro 13. Commit `f3597de0`. Prove fatte in `/tmp/f2x/r13/ext` e in copie sotto `/tmp/f2x/r13/ext-work`. Nessun comando AWS vero, nessuna spesa.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo:**
- `aws/tests/test_aws.py`: `25 tests, 0 failed`. Letti tutti i comandi di `aws/`: non ho trovato un modo di lasciare accesa una macchina oltre il tetto, né di accenderne due di fila.
- Costi: `cost.py` dà 45,36 / 48,00 / 50,84 €, come nel documento.
- Conteggi del documento: 304 difetti (179 + 107 + 18), 23 programmi, 100 nomi in `not_shown.txt`, 23.968 bit in `not_moved.txt`.
- 4 difetti miei nel circuito vero. "Il credito prima che il lotto sia usato" (in `BROKEN`, dichiarato mai visto con i programmi di quella prova) con la prova larga si vede: `l-tables 0 2: seen 2/2`. Bene.
- Il circuito giusto non viene fermato con due programmi nuovi miei (24 giri per ognuna di 4 prove).
- `moved.py` su un programma solo (`early`), guardando i contatori grezzi.

**NON verificato:** le prove intere e quella larga (dichiarate in sospeso), `not_moved.txt` rifatto per intero, `--sizes`, `--sweep`, `run_faults.py`, pagine grandi vere, AWS e FPGA veri. I gruppi di `not_shown.txt` li ho solo letti.

## ALTO 1 — Una FPGA che tronca a 12 bit le scadenze dell'agenda passa tutti i 23 programmi, e nessuna lista lo dice
**Dove:** `tests/programs.py:169` (`long_code`, scadenza 2.056) e `tests/circuit_faults.py:24` (`PROGRAMS`); circuito `core-v4/rtl/fnx4_passo.sv:110`; documento `RISULTATI.md:140`, `:147`, `:153`.

**Difetto messo:** `voce[15:0] == t` diventa `{4'b0, voce[11:0]} == t`. È lo stesso difetto della lista del core ("agenda: ciclo a 10 bit"), con 12 bit invece di 10.

**Prova 1, passa tutto.** `circuit_faults.py 'ext, agenda 12'` (difetto aggiunto nella mia copia), 23 programmi, ogni FPGA a turno:
```
UNDECLARED ext, agenda 12 bits of the cycle | early 0 2: harmless; dense 22 2: harmless; ... code 0 2: harmless; ... l-agenda 0 2: harmless; l-long 0 2: harmless; ... l-period 0 2: harmless | 2627 s
```
**Prova 2, la FPGA è davvero sbagliata.** Stesso `long_code`, con la scadenza a 4.104 invece di 2.056 e V = 5.000 (4.104 mod 4.096 = 8):
```
R|2|4|round 3 (run 65530), replay: lot 1 for the host, Vcycle 3, word 0: 0xf492, the recording has 0x991d
```
Il circuito giusto, con lo stesso programma, fa 24 giri su 24 in tutte e 4 le prove. Quindi la FPGA rotta non aspetta il lotto e manda un valore sbagliato. Con tutte le FPGA simulate, invece, questo programma va bene 6 volte su 6: lì l'host non è mai in ritardo.

**Perché conta:** non è un caso limite. Il Rocket a 64 core ha un periodo di 4.450-5.040 cicli (`PROGETTO-core-v4.md:233`), quindi può avere scadenze oltre 4.096.

**Perché le liste non lo dicono:** `voce` non compare in `not_moved.txt`: i bit 12-15 si muovono (con `l-long`), ma lì il confronto troncato non cambia nessun valore. La tabella dice "Cicli di un Vcycle 65.535 su 65.535" e il testo dice che con `code` si vede la rottura dell'agenda, senza dire che si vede solo fino a 11 bit. La frase generale sulle "due cose insieme" (`:147`) c'è, ma non basta per capirlo.

**Correzione proposta:** aggiungere il programma con scadenza 4.104 e V = 5.000 (provato: lo vede) e il difetto a 12 bit in `OURS`. Per 13-15 bit non ho trovato un programma: con scadenza 32.776 e V = 36.000 il difetto a 12 e quello a 15 bit non si vedono (0 su 4). Quindi per quelli o si trova un programma, o si scrive il limite con il numero. In `WANTED` manca una misura "scadenza più lontana che si vede sbagliata".

## BASSO 1 — `moved.py` mette insieme i 5 `exchange_skid`, che non sono uguali: mancano almeno 489 bit fermi
**Dove:** `tests/moved.py:49` (chiave: file e segnale, senza l'istanza), `:4` ("the cores are all alike"), `RISULTATI.md:147`.
Per i core è dichiarato. Per i 5 registri dei canali AXI no, e hanno larghezze e dati diversi. Un bit fermo nel canale AR risulta mosso perché si muove nel canale W. In `not_moved.txt` per quel file c'è solo `exchange_skid.sv rst: all`.
Conto dalla lista stessa: i bit fermi di `exchange_shell.sv m_aw*`, `m_ar*`, `m_b*`, `m_r*` sono 65, 67, 18 e 13. Ognuno sta in tre registri o fili dello skid (`s_data`, `m_data`, `spare`): 163 × 3 = **489**. Contatori grezzi con `early`: canale b, 59 bit fermi su 63.
Danno piccolo: gli stessi bit sono elencati in `exchange_shell.sv`. Però 23.968 e 80.774 sono bassi.
**Correzione:** mettere l'istanza (`h`) nella chiave per i moduli che non sono core, o scriverlo.

## BASSO 2 — Il tempo massimo della corsa non vale mentre si fa la copia oraria
**Dove:** `aws/on_machine.sh:84` (`pack` dentro il giro che controlla i tempi); `RISULTATI.md:46` e `PIANO.md` §2 dicono "tempo massimo di ogni passo".
`pack` (e lo stesso nel salvataggio finale) non ha un limite. Con un `tar` che ci mette 90 minuti finti e `RUN_MAX_MIN=20`:
```
FNX|PROGRESS|8s|cycle 6
FNX|run|101s|time
```
La corsa si ferma a 99 minuti invece di 20 (1 minuto = 1 secondo). Il tetto di 1.330 minuti resta valido, quindi la spesa massima non cambia.
**Correzione:** `timeout` davanti a `tar`, o la copia in un processo a parte.

## BASSO 3 — Un registro che l'host può leggere e la ripetizione non guarda non è dichiarato
**Dove:** `tests/not_shown.txt`, gruppo `[not used]`; `core-v4/rtl/fnx4_passo.sv`, `fatti`.
Difetto: `fatti <= fatti + 1` diventa `+ 2` (il conto dei Vcycle fatti). Risultato: `R|0|4|` con `dense 22 2` e `R|0|4|` con `stop 0 2` (provati solo questi due). Il banco controlla `o_j` e non legge mai `fatti`. I bit di `fatti` fino all'11 risultano mossi: "mosso" non vuol dire "guardato".
**Correzione:** leggere `fatti` nel controllo di fine giro, o scrivere quali registri la ripetizione non legge.

## BASSO 4 — Il costo non dice che S3 è escluso
**Dove:** `aws/cost.py:3` dice "Not counted: S3 (see s3 below)", ma sotto non c'è niente su S3. `RISULTATI.md` §2 non dice che S3 è fuori dal conto, e i risultati in `results/` non scadono da soli (`aws/storage.sh`: la scadenza vale solo per `dcp/`). Sono centesimi al mese.
**Correzione:** una riga nel documento, e togliere il rimando.
