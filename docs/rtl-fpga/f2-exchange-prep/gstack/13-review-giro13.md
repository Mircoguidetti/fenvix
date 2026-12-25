# Esito: NON PULITO. 0 critici, 1 alto, 0 medi, 2 bassi

Revisione gstack `review`, giro 13, di `f2-exchange-prep` (25/12/2026). Revisione completa con tutti gli specialisti, solo lettura. Base `81d57f47`, codice al commit `f3597de0`; le correzioni nuove sono la differenza da `9265ca10`.
Nei comandi AWS e nel programma del computer non ho trovato errori. Le tre rotture del giro 12 adesso si vedono. L'alto è ancora nell'elenco dei bit mai mossi: la correzione del giro 12 è a metà.

## Cosa ha verificato / cosa NON ha verificato
**Letto:** i comandi di `aws/`; `host/peers.c`, `replay.c`, `replay.h`, `mixed_platform.c`; `bench/replay_bench.cpp`; `programs.py`, `record_replay.py`, `circuit_faults.py`, `moved.py`, `not_shown.txt`; parte di `not_moved.txt`; `run_tests.py`, la fine di `run_faults.py`; il workflow; `README.md`, `PIANO.md`, `RISULTATI.md`, `PASSAGGIO.md`. Del circuito: `fnx4_raccolta`, `fnx4_consegna`, `fnx4_passo`, parte di `fnx4_core` e di `fnxs_send`.

**Eseguito da me** (esperimenti su copie in `/tmp/f2x/r13/gstack-work`):

| Prova | Esito |
| --- | --- |
| `run_tests.py --quick lint platform peers` | tutto passato, 82 s |
| `run_tests.py aws` | passato, 393 s |
| `circuit_faults.py --sizes` | passa; la tabella di `RISULTATI.md` §7 torna |
| le tre rotture del giro 12, ognuna con il suo programma | viste: 4 su 4, 2 su 4, 2 su 16, come nei documenti |
| `moved.py --one` sui 23 programmi, uno alla volta, con i registri che partono da zero | rilievo 1 |
| due rotture mie, e 16 programmi `dense` con un circuito rotto | rilievo 1 |
| conteggi: 304 difetti (18 nostri), 100 in `not_shown.txt`, 23 programmi, 27 `matrix`, 18 modi, 114 nostri, 23.968 bit, 3.423 e 6.454 | come nei documenti (ma i conteggi di bit descrivono un elenco incompleto) |
| costo, nei due modi | 45,36 € per 20 ore, 50,84 € al tetto |

**NON verificato:**
- la prova larga dei 304 difetti, i segnaposto `@@`, `run_faults.py`, gli `--sweep`, `far`, `long` e gran parte delle prove `replay`: non eseguiti;
- `platform_test.c`, `peers_bench.cpp`, `fake_aws.py`, `test_aws.py`: eseguiti, non riletti;
- i motivi scritti in `not_shown.txt`: letti, non provati;
- se le prove simulate del core vedono la mia rottura della memoria;
- pagine grandi vere, AWS vero, FPGA vera.

## Rilievi

### 1. ALTO: l'elenco dei bit mai mossi conta ancora l'accensione come movimento
**Dove:** `lab/rtl-fpga/f2-exchange-prep/bench/replay_bench.cpp:36` e `:43-46`; `tests/moved.py:2-4`; `tests/not_moved.txt`; `RISULTATI.md:147`; `PIANO.md` prova 8; `README.md` ("What is never tried is in tests/not_moved.txt and not_shown.txt").

**Che cosa dicono i documenti:** le ripetizioni muovono "su e giù dopo l'accensione, 56.806 bit su 80.774", e "l'elenco sbaglia per eccesso". **Sono false tutte e due.**

**Perché.** `VerilatedCov::zero()` azzera i conti 64 cicli dopo il reset. Così toglie il salto dei registri che hanno un reset. Ma tabelle, memorie e code non hanno reset: dopo quei 64 cicli contengono ancora valori a caso (`randReset(2)`). Il primo caricamento, e le letture di posti mai scritti, muovono i bit e vengono contati.

**Prova A, il conto.** In una copia ho cambiato solo il valore di partenza (`randReset(0)`: tutto parte da zero) e ho rifatto i 23 programmi con le stesse FPGA, gli stessi semi e gli stessi giri:

| | Bit |
| --- | --- |
| Totale, uguale ai documenti | 80.774 |
| Mossi secondo i documenti | 56.806 |
| Mossi davvero su e giù, partendo da zero | **51.987** |
| Dichiarati mossi, ma non si muovono su e giù | **4.826** |
| fra questi: mai a 1 in nessun programma | **1.341** |
| fra questi: salgono e non scendono mai (scritti una volta) | 3.485 |

L'elenco giusto ha 28.787 bit, non 23.968. I 3.485 sono proprio i registri "scritti una volta sola", che secondo il documento nell'elenco ci sono già.

Esempi di bit che non valgono mai 1 e che nell'elenco **non** ci sono:

| Segnale | Bit | Come si vede che è impossibile |
| --- | --- | --- |
| `fnxs_send.sv t_k` (numero del Vcycle in un messaggio) | 9-31 | la corsa più lunga è di 300 Vcycle, quindi il bit 9 (512) non può accendersi |
| `fnxs_send.sv t_lot` (numero del lotto) | 10-15 | i lotti sono al più 520 |
| `fnxs_receive.sv k_err` (errore del bus) | tutto | qui il bus non dà mai errore: lo dice anche `not_shown.txt` |
| `fnxs_exchange.sv cred_lotto` | 6-15 | nello stesso elenco `fnxs_receive.sv cred_lotto: 6-15` risulta fermo |
| `fnx4_core.sv g_mem.mem_riga` (parola letta dalla memoria locale) | 17-30, 55-63 | vedi prova B |

**Prova B, una FPGA rotta passa e l'elenco non avverte.** Ho rotto la memoria locale dei core: nelle parole con indirizzo 1, 5, 9… restano solo i bit 0 e 15 (`fnx4_core.sv`, `... <= q == 1 ? m_wd & 16'h8001 : m_wd`). Con `circuit_faults.py --replayed`:
```
dense 22 2: R|0|4     dense 32 3: R|0|6     dense 2 3: R|0|6
dense 4 8:  R|0|16    dense 14 8: R|0|16    l-index 0 2: R|0|2
```
Il primo numero dice quante volte la ripetizione si è fermata: sempre 0. Questi sono tutti i programmi che leggono dalla memoria un valore diverso da zero. Gli altri 17 non li ho rifatti: leggono solo zeri, e la rottura non può cambiarli.
Il difetto fa danni veri. Con lo stesso circuito rotto, sui programmi `dense` da 0 a 15 con 2 FPGA simulate, **7 su 16 sbagliano** (0, 1, 7, 9, 10, 11, 15):
```
0 WRONG different state, FPGA 0 core 0, address 0x4002d: machine 32769, model 65153
```
Anche `t_k` con il bit 12 fermo a 0 passa `stop` ed `early` (0 su 4 e 0 su 4). Questo buco però è già coperto dal limite sulle corse lunghe: qui conta solo che l'elenco lo dà per mosso.

**Perché è alto.** L'elenco è il limite dichiarato di tutta la ripetizione, e la prova `moved` su GitHub passa anche così. Chi lo legge crede provati 1.341 bit che nessun programma accende. È la stessa causa dell'alto 1 del giro 12, corretta solo per i registri con il reset. Che un bit mosso non sia un bit provato è dichiarato, e va bene. Qui è falso che il bit si sia mosso.

**Correzione:**
1. in `replay_bench.cpp`, con `F2X_MOVED` usare `Verilated::randReset(0)`; le altre prove restano con i valori a caso. È la modifica che ho provato;
2. rifare `not_moved.txt` con `moved.py --write` e aggiornare i numeri di `RISULTATI.md` §7 (56.806, 23.968, 3.423, 6.454) e la riga del giro 12;
3. aggiungere un controllo che non dipenda dal caso: per esempio `t_k` 9-31 e `k_err` devono essere nell'elenco;
4. per la memoria locale basta uno dei programmi che la usano, per esempio `dense 0 2` o `dense 1 2`. Se non si aggiunge, con l'elenco corretto il limite almeno è scritto.

### 2. BASSO: `PASSAGGIO.md` e `PIANO.md` dicono ancora che il giro 12 è da correggere
**Dove:** `PIANO.md:104` ("da correggere: `PASSAGGIO.md`"); `PASSAGGIO.md:9`, `:42`, `:68`.
`RISULTATI.md:5` dice che i 3 alti sono corretti, e il codice lo conferma. `PASSAGGIO.md` dice che le correzioni non sono applicate e chiede di applicare `PASSAGGIO-giro12.patch`, che nel repository non c'è più (`ls docs/rtl-fpga/f2-exchange-prep/*.patch`: nessun file).
**Correzione:** aggiornare la riga 12 del piano; in cima a `PASSAGGIO.md` scrivere che è superato, o toglierlo dai rimandi.

### 3. BASSO: "tutte sono viste dalle prove simulate da cui vengono le liste" non vale per una
**Dove:** `RISULTATI.md:155`; `tests/not_shown.txt`, seconda riga.
Delle 100 rotture di `not_shown.txt` una, `ours, 16 bits of the position in the ring`, non viene da nessuna delle due liste: l'ha aggiunta un revisore. Quindi i conti 179 su 179 e 137 su 137 non la comprendono. La copre `replay_tests.py far`, come dice il file stesso più in basso.
**Correzione:** "tutte tranne una, che fa vedere la prova `far`".

## Controllo dell'ambito
Le modifiche da `9265ca10` nelle cartelle di questo lavoro sono quelle chieste: conteggio dopo il reset, FPGA liberate una alla volta, due programmi, tre rotture, misure nuove, nome sbagliato che adesso fallisce, documenti. Il workflow ha in più il ramo `claude/project-thread-4odp16` e scende da 10 a 4 macchine insieme: giustificato dal commento sulle macchine condivise. Fuori dalle cartelle non ho revisionato.

## Gate edits
`gstack-gate-diff 9265ca10`: nelle cartelle di questo lavoro nessun pezzo con un'etichetta di allarme. Li ho letti: nessuna prova tolta o allentata.
- `not_shown.txt`: 14 nomi aggiunti e 4 tolti. Per i 14 il motivo è scritto, ma lo può confermare solo la prova larga.
- `not_moved.txt` rifatto: rilievo 1.

Gate edits: none (nessun controllo allentato senza motivo)

## Passaggi fatti
- **Danno che non si può annullare** (spesa, cancellazioni, dati): riletti i comandi AWS; niente.
- **Revisione trasversale e casi limite:** fatti da me, perché non posso lanciare altri agenti. Non sono pareri indipendenti.
- **Secondo modello:** Codex non è installato; copertura esterna assente in questo rapporto.
- **`gstack-review-precision gate --read-only`:** eseguito sul rilievo 1, che resta bloccante.
- Il rapporto del giro 12 l'ho aperto dopo aver provato il rilievo 1.
- Nel checkout non ho modificato niente: `git status` è pulito.

**Pre-Landing Review: 3 issues (1 critical, 2 informational)**
- [CRITICAL] (10/10) `lab/rtl-fpga/f2-exchange-prep/bench/replay_bench.cpp:45` - 4.826 bit dichiarati mossi si muovono solo per i valori a caso dell'accensione
- [INFORMATIONAL] (10/10) `docs/rtl-fpga/f2-exchange-prep/PIANO.md:104` - giro 12 ancora "da correggere", patch che non c'è più
- [INFORMATIONAL] (10/10) `docs/rtl-fpga/f2-exchange-prep/RISULTATI.md:155` - una rottura su 100 non viene dalle liste

(Per gstack un numero pubblicato sbagliato è CRITICAL; nella scala di questo lavoro il voto è ALTO.)
