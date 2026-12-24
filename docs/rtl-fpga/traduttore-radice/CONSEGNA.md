# Consegna: togliere gli errori silenziosi del traduttore (24/12/2026)

**In una riga:** il traduttore nuovo funziona su quasi tutto quello che è stato provato, ma **non è finito**: ha 5 difetti critici e 1 alto ancora aperti, trovati dal giro 11 di revisione, e un circuito sbagliato nella quarta corsa.
Non va innestato nel convertitore vero. Il lavoro si è fermato qui per passare al progetto nuovo; nessun programma e nessuna corsa GitHub è in volo.

## Cosa ha verificato / cosa NON ha verificato

- Verificato: i numeri della quarta corsa, letti dai registri di GitHub; il circuito sbagliato e il caso inatteso, rifatti qui; `correzioni_provate.diff` si applica al codice di oggi (`git apply --check`).
- Verificato: i 5 critici e l'alto del giro 11, rifatti qui su un circuito ciascuno con i comandi dei revisori: gli errori ci sono tutti (per l'alto: nessuna risposta dopo 40 s).
- NON verificato: i medi e i bassi del giro 11, riportati come li hanno scritti i due revisori. Le loro correzioni sono provate solo in copie, su una parte dei casi noti.
- Questo file non è passato da gstack né dal revisore esterno: è un salvataggio fatto subito, su richiesta.

## A che punto è

| Cosa | Stato |
| --- | --- |
| Traduttore `front/`, banco, nove generatori più `gen_corners` e `gen_moments`, 3.403 casi noti | scritto e sul ramo (codice: commit `70f3ff82`) |
| Giri di revisione 1-10 | chiusi, rilievi corretti |
| **Giro 11** | i due rapporti sono finiti: **NON PULITO**. Rilievi aperti, niente ancora corretto in `front/` |
| **Quarta corsa GitHub 51530703716** | finita alle 08:10 UTC, tutte e 16 le parti: **NON pulita** (sotto) |
| Esame ChiBench, dal file 4.000 in poi | **mai aperto**. Si apre una volta sola, quando 5.1 e 5.2 del piano sono a zero |
| Chip interi (22, elenco in `PIANO-v1-due-lettori.md` 5.3 A) | non provati, tranne PicoRV32 |
| Tempo su chip grandi, `RISULTATI.md`, proposta di innesto | da fare |

### Quarta corsa (MISURATO, GitHub, commit `52ee9a48`)

| Prova | Circuiti | Uguali | Fermati con messaggio | Diversi | Due risposte di Verilator | Altro |
| --- | --- | --- | --- | --- | --- | --- |
| A caso | 90.408 | 78.872 | 8.554 | **1** | 2.248 | 733 senza riferimento |
| Raccolte di altri | 18.422 | 8.878 | 288 | 0 | 34 | 9.205 saltati, 15 senza riferimento, 1 in parte, 1 troppo lento |
| ChiBench, lotto di lavoro | 4.000 | 1.449 | 85 | 0 | 4 | 2.433 saltati, 24 senza riferimento, 4 in parte, 1 troppo lento |
| I 1.651 file della prima strada | 1.651 | 1.385 | 153 | 0 | 3 | 110 |
| Casi noti | 3.403 | 3.276 | 73 | 0 | 5 | 49; **1 esito inatteso** |
| Prove di N5 che oggi passano | 8.700 | | | 0 perse | | |

- **Circuito diverso:** seme 8003987, generatore `chain`, salvato in `casi/round11/github_runs/chain_8003987.sv`. Rifatto qui: diverso anche qui (`check.py chain_8003987.sv case_8003987 - clk=2 clk2=6@1`). Causa non cercata.
- **Caso inatteso:** `casi/order/case_3000151.sv` prima passava, ora si ferma con "a loop of logic that starts a process". È un effetto delle correzioni del giro 10. Rifatto qui: si ferma.
- **Troppo lenti (oltre 240 s):** `t_for_init_bug.v` di Verilator e `1263_Async-Karin_..._counter.v` di ChiBench. Forse è lo stesso difetto A1 qui sotto: non controllato.
- Le "due risposte" sono circuiti dove Verilator con le variabili pubbliche (il nostro riferimento) e Verilator come lo lancia un cliente non sono d'accordo. Noi seguiamo il primo. Il traduttore non avvisa: vedi il punto 4.

## Rilievi aperti del giro 11, in ordine di lavoro

Rapporti interi: `gstack/21-review-giro11.md` (revisore A) e `gstack/22-revisore-esterno-giro11.md` (revisore B). Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round11/`.

1. **B-A1, alto:** il traduttore non finisce se un clock dipende da una logica profonda (sommatore a 32 bit). `Netlist.signal` in `netlist.py` non ricorda i nodi già visti. Due righe, provate dal revisore.
2. **A-C1 e A-C2, critici:** una tabella costante letta al tempo zero vale 0 (`initial m[i] = T[i]`, e un processo che parte dal bit di una tabella). `netlist.py` righe 165 e 694. Correzione in `reviewer_a/findings/correzioni_provate.diff`.
3. **B-C1, B-C2, B-C3, critici:**
   - un'asserzione la cui azione scrive una variabile sparisce (`--no-assert` in `tree.py`, `assertOn(false)` in `bench.py`): accenderle, o fermarsi quando l'azione scrive;
   - due processi con `iff` sullo stesso registro o memoria: Verilator perde una scrittura, noi no, e nessuno avvisa: fermarsi con un messaggio;
   - un clock che comanda solo latch diventa un ingresso qualunque (`netlist.py` righe 748-749 e 946-947): tenerlo nel calendario, o fermarsi; il banco muova sempre i clock con il loro periodo.
4. **Medi con lo stesso filo (B-M2, M3, M4, M5, M8; A-M3):** seguiamo il Verilator con le variabili pubbliche, il cliente usa quello di serie. Proposta dei revisori: leggere l'ordine e il primo istante da una corsa con le
   opzioni del cliente, oppure un avviso del traduttore per ognuno. "Due risposte senza avviso" deve diventare zero.
5. **Altri medi:** banchi di registri fatti di latch (A-M1, B-M6), nome del clock che comincia con una cifra o `$` (A-M2), il banco prende un reset per clock (A-M4), nessuna misura delle righe provate (A-M5: `cov.py` e `covi.py` del revisore A),
   errore `int` di Verilator senza avviso (B-M1), forme comuni fermate e non elencate nel piano (B-M7).
6. **Bassi:** B1-B5 di A, B1-B3 di B.

## Prossimo passo

1. Rifare i rilievi con i loro comandi, correggerli nell'ordine sopra, più `chain_8003987` e `case_3000151`.
2. Mettere i circuiti in `casi/known.tsv`; aggiungere ai generatori `init.py` e `zero.py` del revisore A e le forme di B; aggiungere una prova di tempo (clock dietro a sommatori da 8 a 64 bit).
3. Cambiare i criteri del piano (5.1): ogni circuito confrontato anche con Verilator senza opzioni e con le asserzioni accese; ogni riga che traduce ha almeno un caso.
4. Rifare tutti i casi noti, quinta corsa GitHub con semi nuovi (la quarta è durata 77 minuti, MISURATO), giro 12 di revisione.
5. Solo dopo un giro pulito e una corsa a zero: esame ChiBench, chip interi, tempo su chip grande, `RISULTATI.md`, proposta di innesto a Mirco.

## Comandi per ripartire

```
bash lab/rtl-fpga/installa.sh && source /home/claude/strumenti/ambiente.sh      # Verilator 5.054 e circt, non modificati
export LD_LIBRARY_PATH=/home/claude/strumenti/inst/lib PYTHONDONTWRITEBYTECODE=1
cd lab/rtl-fpga/traduttore-radice/front
python3 -I check.py FILE.sv TOP - clk=2             # un circuito contro Verilator (con FRONT_PLAIN=1 anche contro quello di un cliente)
python3 -I known.py 0/40 4                          # una parte su 40 dei casi noti; senza parte li fa tutti
python3 -I fuzz.py 200 9000000 0/1 4 corners        # circuiti a caso, semi nuovi
python3 -I fuzz.py all 9100000 0/40 4 moments       # tutte le combinazioni, una parte su 40
git apply lab/rtl-fpga/traduttore-radice/casi/round11/reviewer_a/findings/correzioni_provate.diff   # dalla radice del repo; da rivedere prima
```

**Corsa su GitHub:** parte da sola quando un push cambia `github/corsa.txt` o `github/parti.json` (16 parti). Per leggerla: `casi/round11/tools/pull.sh NUMERO` scarica i registri, `tot.py NUMERO` fa i totali, `bad.sh NUMERO` stampa le righe
non uguali (cambiare prima i percorsi `/tmp/cr/b3` dentro). I totali delle quattro corse sono in `casi/round11/github_runs/totals.txt`.

**Regole da non dimenticare:** scrivere solo in `lab/rtl-fpga/traduttore-radice/` e `docs/rtl-fpga/traduttore-radice/`; non toccare `converti.py`, `n5-clock/`, `g1-g2/`, `g0-u0/`, `fase1/`; Verilator non si modifica;
i file di ChiBench dal numero 4.000 in poi (ordine con seme 20261223) non si aprono prima dell'esame.
