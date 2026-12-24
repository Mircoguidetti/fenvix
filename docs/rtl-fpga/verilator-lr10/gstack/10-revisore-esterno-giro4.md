# Revisore esterno, giro 4 (24/12/2026)

**In breve:** nessun errore critico o alto provato. `bench.sh`, `choose.py` e `choose.awk` applicano i dieci punti del §3. Resta un caso raro in cui il riferimento del 5,5× scende sotto una mediana già misurata: il kit scrive "almeno", ma non dice che il riferimento è sceso.

## Rilievi
| Voto | Dove | Prova | Correzione |
| --- | --- | --- | --- |
| **MEDIO** | `choose.py:26,56`, `choose.awk:4,42`, `PIANO.md` §3 punti 6 e 10 | Prova 1, sotto | Per il solo REFERENCE contare anche le mediane complete dei gruppi che poi hanno avuto una corsa "late" (non quelle "wrong"). Oppure scrivere l'eccezione nel punto 10 e nella riga stampata |
| BASSO | `bench.sh:51` (`cut -c1-300`), righe UNSTEADY e MISSING | Prova 2, sotto | Spezzare le due righe quando sono lunghe, o scrivere "..." dove sono tagliate |
| BASSO | `PIANO.md` §3 punto 9 (Limite) | Prova 3, sotto. Il piano dichiara questo limite solo per il giro largo | Aggiungere: "tre corse di fila rallentate allo stesso modo non si vedono" |
| BASSO | `RISULTATI-KIT.md:25` | Dice che per il 5,5× il kit "usa la velocità più alta che ha visto". Usa la **mediana** più alta: in `results/3x3-five-configurations.txt` la corsa più veloce è 30,7380, il riferimento è 30,7249 | "usa la mediana più alta" |
| BASSO | `RISULTATI-KIT.md:17` | Dice "non manca niente" e cita il file del 3×3. In fondo a quel file il rapporto con la regola di oggi dice `MISSING ... control`: la corsa di controllo non c'era ancora | Scrivere che la corsa di controllo è provata solo con gli strumenti finti |
| BASSO | `PIANO.md:10` | "519 s (MISURATO)" per preparare lr10 con 4 thread. Il file salvato (`results/lr10-2-and-4-threads.txt`) e `RISULTATI-KIT.md:15` dicono 423 s. I 519 s sono veri, ma stanno solo in un file temporaneo fuori dal repo (`/tmp/v/t4/verilator.log`): è un'altra corsa | Citare 423 s, o dire che sono due corse diverse |

I numeri delle prove 1, 2 e 3 sono inventati da me per provare la regola. `choose.py` e `choose.awk` danno la stessa risposta nelle prove 1 e 2; la 3 l'ho chiesta solo a `choose.py`.

### Prova 1 (MEDIO)
- Scelta: guida 28 fissato fa 12,9 / 12,9 / 12,9. Opzioni: full-pgo 12,5 per tre volte. La corsa di controllo di guida non finisce in tempo. Finali di full-pgo: 12,4.
- Esce `REFERENCE|12.5000 kHz|the highest of the medians of this run ...|5.5x = 68.75 kHz`. La mediana più alta era 12,9, cioè 70,95 kHz.
- Il punto 10 promette che un disturbo "non può abbassare il confronto sotto una velocità che Verilator ha già fatto". Qui succede, perché il punto 6 elimina tutto il gruppo. UNSTEADY non nomina guida 28.
- **Perché non è ALTO:** il kit stampa la riga ERROR della corsa e `MISSING|the number is "at least"|control guide-28-pinned ...`. Serve inoltre una corsa oltre 360 s, sotto circa 1,25 kHz.

### Prova 2 (BASSO)
Righe stampate da `bench.sh report`:
- con otto gruppi disturbati, UNSTEADY finisce con `full-pgo-28-pinned 10`;
- con il giro largo fermato quasi subito, MISSING finisce con `guide-8-au` e perde `guide-28-pinned(select)`.

L'avviso resta e le righe RUN escono tutte: si perde solo la fine dell'elenco.

### Prova 3 (BASSO)
guida sempre a 12; full-pgo rallentato in tutte e tre le corse: 11,5 / 11,4 / 11,6. Esce `REFERENCE 12.0000`, `UNSTEADY|nothing`, `MISSING|nothing`, qualunque sia la velocità vera di full-pgo. Dai soli numeri non si può scoprire: basta dichiararlo.

## Controllato senza rilievi
- **Regola del §3:** letta punto per punto nel codice. `test_choose.py 60`: casi noti e 60 file a caso, i due modi uguali.
- **Tempo riservato alle finali:** da 250 a 283 minuti sono 1.980 s, contro 5 × 360 = 1.800 s.
- **AWS finto:** `test_fake_aws.py`, tutti i casi a posto (19 + 15 + 1 = 35).
- **Script del server:** `test_machine.sh brakes sums user-data packages chip`, a posto.
- **Freni, letti nel codice:** spegnimento a 330 minuti, secondo spegnimento forzato, allarme da fuori, disco cancellato con la macchina. Se la corsa non parte in 15 minuti la macchina viene terminata, e se la terminazione non riesce l'allarme resta. Non ho trovato percorsi che la lascino accesa oltre il tetto senza dirlo.
- **Costi:** `cost.py` e `cost.awk` uguali fra loro e alle tabelle dei due documenti.
- **Verilator 5.054 (commit bbb60a40):** le opzioni "guida" sono quelle della sua guida, e `VERILATOR_NUMA_STRATEGY=none` spegne davvero la scelta automatica.
- **Makefile di Parendi al commit 46cb8a7:** `-O3 --x-assign 0` e `mt-mm_32.hex` di serie.
- **Numeri:** 48 e 50 corse, 35-50 minuti a 7-10 kHz, ciclo e impronte di lr10 uguali a `corsa-s8192.txt`, 25 corse sul 3×3, 17 e 8 casi di prova, 4.520 e 2.190 uguali a `RISULTATI-MULTITHREAD.md`.

## Non controllato
- `test_bench.sh` e i casi `full`, `final` e `stopped` di `test_machine.sh`: non rifatti.
- L'articolo di Parendi e il listino di AWS: non riaperti. L'immagine Ubuntu è nell'elenco pubblico di Canonical per us-east-1; la data non l'ho ricontrollata.
- Si vedono solo sul server: pacchetti, memoria con 64 compilazioni insieme, tempi, spegnimento vero.
- Il rapporto del giro 3 (`gstack/08`) l'ho letto solo dopo aver chiuso la mia lista.

PULITO
