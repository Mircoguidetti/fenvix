# Consegna: togliere gli errori silenziosi del traduttore (24/12/2026)

**In una riga:** i difetti noti sono corretti con le prove, il giro 12 di revisione è alla terza lettura e l'ottava corsa è in coda su GitHub: **non è finito** finché la terza lettura non dice "pulito" e la corsa non è a zero.
Il traduttore non va innestato nel convertitore vero (`converti.py`) senza il sì di Mirco e finché è in corso il lavoro UVM.

## Cosa ha verificato / cosa NON ha verificato

- Verificato: ogni rilievo dei giri 11 e 12 rifatto da chi scrive il codice prima di correggerlo, e il suo circuito rifatto dopo; i circuiti sono in `casi/known.tsv` con l'esito atteso.
- Verificato: i numeri delle corse 5, 6 e 7, letti dai registri di GitHub (`casi/round11/github_runs/totals.txt`, `casi/round12/github_runs/totals.txt`).
- Verificato: dopo le correzioni della seconda lettura i 3.801 casi noti si traducono o si fermano come prima (nessuna fermata nuova). Il confronto intero con Verilator di tutti i casi noti lo fa l'ottava corsa.
- NON verificato: la terza lettura e l'ottava corsa, non ancora finite; l'esame ChiBench e i chip interi, che si fanno solo dopo.

## A che punto è

| Cosa | Stato |
| --- | --- |
| Rilievi del giro 11 (5 critici, 1 alto, medi e bassi) e circuito sbagliato `chain_8003987` | corretti (commit `b9dcf793`, `ca172406`, `312ce890`) |
| Giro 12, prima lettura (2 critici, 4 alti, 4 medi, 2 bassi) | corretti (commit `1502b58d`), ma tre solo in parte: chiusi dopo la seconda lettura |
| Giro 12, seconda lettura (tre lettori: 3 critici, 4 alti, 9 medi, 5 bassi, 3 informativi; alcuni sono lo stesso difetto) | corretti (commit `60e0f115`), tranne due forme che si fermano con un messaggio: sezione 3 del piano |
| Giro 12, terza lettura | da fare con revisori nuovi |
| Quinta corsa 51563996605 | finita, non pulita: corretta |
| Sesta corsa 51583075820 | finita, 10 circuiti segnalati su circa 145.000, nessun valore sbagliato del traduttore: corretti |
| Settima corsa 51601031906 | fermata a 8 parti su 17 perché il codice era cambiato; 11 circuiti segnalati, corretti |
| Ottava corsa 51617964605 | in coda dalle 15:46 UTC, 28 parti, commit `02f90194` |
| Esame ChiBench, dal file 4.000 in poi | **mai aperto**. Si apre una volta sola, dopo un giro pulito e una corsa a zero |
| Chip interi (22), tempo su chip grandi, `RISULTATI.md`, proposta di innesto | da fare dopo l'esame |

## Le cause trovate nel giro 12, e come si evita che tornino

1. **Una variabile letta prima che ogni strada l'abbia scritta, e poi riscritta** (critico in tutte e due le letture). Verilator ("dangerous assumption" in `V3OrderGraphBuilder.cpp`) non sa che il processo ha bisogno del valore vecchio.
   Ora ci si ferma. `gen_twice.py` scrive tutti i 16.900 processi di due istruzioni e sa da solo quali hanno un risultato solo.
2. **Il passo `dfg` di Verilator 5.054 sbaglia** con i salti (`return`, `break`) da dentro un `if` e con un latch in un vettore di cui lo stesso processo scrive altri bit: noi diamo il valore giusto e un avviso.
3. **Il banco scusava troppo**: un altro modello di Verilator vale come prova solo se si può mettere negli stessi stati. Gli errori messi apposta (`mutants.py`) passano ora da tutto il giudizio.
4. **Gli ingressi cambiavano tutti insieme a ogni tick**: ora una parte resta ferma.
5. **Tempi**: vettori scritti bit per bit (da 525 s a 3 s) e tabelle con due processi che scrivono (da "non finisce" a 1 s).

## Prossimo passo

1. Leggere l'ottava corsa (`casi/round11/tools/pull.sh 51617964605`, poi `tot.py`), correggere quello che segnala.
2. Terza lettura del giro 12: skill `review` completa, lettore "cross-cutting" a parte, revisore esterno nuovo. Si ripete finché dice "pulito".
3. Solo dopo un giro pulito e una corsa a zero: esame ChiBench, chip interi, tempo su chip grande, `RISULTATI.md`, proposta di innesto a Mirco.

## Comandi per ripartire

```
bash lab/rtl-fpga/installa.sh && source /home/claude/strumenti/ambiente.sh      # Verilator 5.054 e circt, non modificati
export LD_LIBRARY_PATH=/home/claude/strumenti/inst/lib PYTHONDONTWRITEBYTECODE=1
cd lab/rtl-fpga/traduttore-radice/front
python3 -I check.py FILE.sv TOP - clk=2             # un circuito contro Verilator (anche contro quello di un cliente; con FRONT_PLAIN=all anche contro -O0)
python3 -I known.py 0/40 4                          # una parte su 40 dei casi noti; senza parte li fa tutti
python3 -I fuzz.py 200 9000000 0/1 4 corners        # circuiti a caso, semi nuovi
python3 -I fuzz.py all 9100000 0/40 4 moments       # tutte le combinazioni, una parte su 40
python3 -I fuzz.py 200 11000000 0/1 4 twice         # processi che rileggono le loro variabili (generatori: elenco in fuzz.py)
```

**Corsa su GitHub:** parte da sola quando un push cambia `github/corsa.txt` o `github/parti.json` (28 parti, 16 insieme). Per leggerla: `casi/round11/tools/pull.sh NUMERO` scarica i registri, `tot.py NUMERO` fa i totali, `bad.sh NUMERO` stampa le righe
non uguali (cambiare prima i percorsi `/tmp/cr/b3` dentro). I totali sono in `casi/round11/github_runs/totals.txt` (corse 1-5) e `casi/round12/github_runs/totals.txt` (dalla 6).

**Regole da non dimenticare:** scrivere solo in `lab/rtl-fpga/traduttore-radice/` e `docs/rtl-fpga/traduttore-radice/`; non toccare `converti.py`, `n5-clock/`, `g1-g2/`, `g0-u0/`, `fase1/`; Verilator non si modifica;
i file di ChiBench dal numero 4.000 in poi (ordine con seme 20261223) non si aprono prima dell'esame.
