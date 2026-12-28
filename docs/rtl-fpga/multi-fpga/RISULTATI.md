# Ritardi permessi e corsia nel compilatore, per 8 FPGA: risultati (26/12/2026, §6 del 28/12)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €.
Etichette: MISURATO, STIMATO, RIPORTATO.

**Risposta: sì, sulla carta il 5,5× è raggiunto, anche senza la corsia, se il motore va a 250 MHz.** lr10 intero su 8 FPGA fa **5,6 volte Verilator senza corsia** e **6,1 con la corsia**. Se lo scambio fra le FPGA fosse più lento del previsto (2.700 cicli invece di 1.919) farebbe 5,6 e 5,8.
**A 229,9 MHz, il massimo visto finora, senza corsia si resta sotto: 5,2×. Con la corsia 5,6×, o 5,4× se lo scambio è lento.** Il circuito della corsia però non esiste ancora.
I cicli sono MISURATI su programmi veri e controllati. Il clock è STIMATO: tutto vale per il **core a 5 stadi**, che è provato solo in simulazione e non è mai stato sintetizzato con Vivado, a nessuna taglia.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (MISURATO):**
- il compilatore scrive il programma **intero** di lr10 per 8 FPGA, con e senza corsia, dentro i limiti del caricatore (con la corsia quei limiti sono STIMATI); ogni valore è seguito per nome dal controllo del programma;
- i programmi danno gli stessi valori del chip di partenza, ciclo per ciclo, da stati a caso: 172.243 registri e 9.773 memorie, per 30 cicli su ogni macchina di GitHub e per 100 in 5 programmi fatti nel container, gemelli di quelli del §1 (`lab/rtl-fpga/multi-fpga/github/results/local-100-cycles.txt`);
- quando lo scambio dura quanto detto al compilatore il motore non fa pause: provato nell'interprete su migliaia di chip piccoli, e senza corsia anche sul circuito vero del core v4 in Verilator (200 casi).

**NON verificato:**
- **il clock.** 250 MHz è un'ipotesi. 229,9 MHz viene da una sintesi con 64 core **a 14 stadi**: qui i core sono 306 o 324, a **5 stadi**. Su un core da solo la stima gratuita con Yosys non peggiora (4,7 ns contro 5,0: gli stadi tolti sono vuoti, `../../../lab/rtl-fpga/lavori-lanciabili/road/results/core-latency.txt`). Ma con la FPGA piena gli stadi vuoti possono servire per i fili lunghi: lo dice solo la sintesi vera;
- **se ci sta.** Con 324 core le Block RAM sono al 92-95% (STIMATO, `../cl-v4-merge/RISULTATI.md`), sopra il 90% che usiamo come soglia. Con 306 core più la corsia non l'ho contato qui;
- **il circuito della corsia per 8 FPGA** (lavoro C7): non esiste ancora. I programmi con la corsia girano nell'interprete, non su un circuito, e i limiti del caricatore per la corsia sono STIMATI;
- **lo scambio vero fra 8 FPGA:** 1.919 cicli è una stima (RIPORTATO, `../../../lab/rtl-fpga/lavori-lanciabili/road/road_numbers.csv`). Per questo c'è anche la prova con 2.700;
- **un banco di prova che risponde a ogni ciclo.** Il compilatore stima circa 5.050 cicli (`cycles_reactive`), cioè solo **2,5× a 250 MHz**, con o senza corsia; 1,8-1,9× con lo scambio lento. lr10 non ne ha bisogno, il suo programma sta nella memoria del chip. Un cliente con un banco così sì.

**Che cosa non c'è in questi programmi:**
- la parola che ferma il motore da dentro il chip: lr10 non la usa. In un altro chip può allungare il ciclo;
- due cicli del chip in volo insieme;
- 12.634 registri e memorie che non arrivano a nessuna uscita: sono tolti, e non si possono guardare nel debug.

## 1. I numeri
Quante volte Verilator = clock ÷ (cicli × 19,96 kHz). 19,96 kHz è MISURATO (`../verilator-lr10/RISULTATI-MISURA.md`), i cicli sono MISURATI, il clock è STIMATO. Per 5,5 volte a 250 MHz servono 2.277 cicli o meno.

Divisione `words-1`, quella scelta dalla prova del §2. In ogni riga c'è il programma più corto fra gli stessi 3 semi, con e senza corsia. Core a 5 stadi.

| Programma | Core per FPGA | Scambio | Cicli | A 250 MHz | A 229,9 MHz | Clock che serve per 5,5× |
| --- | --- | --- | --- | --- | --- | --- |
| senza corsia | 324 | 1.919 (previsto) | **2.228** | **5,62×** | 5,17× | 245 MHz |
| senza corsia | 324 | 2.700 (lento) | 2.236 | 5,60× | 5,15× | 246 MHz |
| con la corsia | 306 | 1.919 (previsto) | **2.064** | **6,07×** | 5,58× | 227 MHz |
| con la corsia | 306 | 2.700 (lento) | 2.149 | 5,83× | 5,36× | 236 MHz |

- Con altri 3 semi la corsia scende a 2.046 cicli (6,12×) e 2.142 (5,85×).
- **Il seme conta, soprattutto senza corsia.** Con 324 core i 3 semi danno 2.414, 2.228 e 2.239 cicli: il primo fa solo 5,2×. Con la corsia i 6 semi stanno tutti fra 2.046 e 2.097. Quindi senza corsia bisogna compilare più volte e tenere il programma migliore: costa solo tempo di macchina.
- Senza corsia, con 2.700, il compilatore dà il numero come **garantito** per il circuito del core v4, **se il trasporto fra le FPGA non supera 2.032 cicli** (STIMATO, `../quota-scambio/RISULTATI.md`): il suo limite prudente per tutto lo scambio, 2.637 cicli, sta sotto 2.700. Con 1.919 il limite prudente è più alto dello scambio usato: se lo scambio vero dura di più il motore resta giusto, ma fa pause.
- Con la corsia nessun numero è garantito, perché il suo circuito non c'è ancora. I 306 core sono STIMATI: la fonte dice fra 302 e 307.
- Con 330 core invece di 324, senza corsia: 2.217 e 2.242 come migliore dei 3 semi. Nessuna differenza utile, e anche lì un seme va male (2.686).
- **Prima di questo lavoro** la stima migliore, con le stesse idee, era 5,28× senza corsia e 5,61× con la corsia (`../lavori-lanciabili/RISULTATO-MENO-STADI-25-12.md` §3). Erano calendari su una divisione sola. Questi sono programmi interi, scritti e controllati.

## 2. La prova con le regole scritte prima
Regole e soglie: `gstack/03-plan-eng-review-prova-lr10.md`. 4 divisioni del chip fra le FPGA, 3 semi, macchine gratuite di GitHub. Conti: `lab/rtl-fpga/multi-fpga/github/table.py`.

24 lavori, tutti finiti, 60 programmi, ognuno uguale al chip per 30 cicli. Cicli con lo scambio previsto (1.919); senza corsia è scritto il migliore fra 324 e 330 core.

| Divisione | Con la corsia, semi 1 / 2 / 3 | Mediana | Senza corsia, semi 1 / 2 / 3 | Con la corsia, semi 4 / 5 / 6 | Mediana |
| --- | --- | --- | --- | --- | --- |
| `ops-1` (di serie) | 2.169 / 2.185 / 2.195 | 2.185 | 2.478 / 2.318 / 2.525 | 2.200 / 2.186 / 2.191 | 2.191 |
| **`words-1`** | 2.065 / 2.080 / 2.064 | **2.065** | 2.414 / 2.228 / 2.217 | 2.046 / 2.097 / 2.082 | **2.082** |
| `ops-2` | 2.163 / 2.174 / 2.159 | 2.163 | non provata | non provata | |
| `words-2` | 2.165 / 2.153 / 2.169 | 2.165 | non provata | non provata | |

- **Regola 1, la corsia: passa.** Su `ops-1` i guadagni sono 14,2% / 6,1% / 15,0%, mediana 14,2% (soglia: 5% di mediana, e più veloce in tutti e tre).
- **Regola 2, la divisione nuova: passa.** Sui semi 1-3 vince `words-1`; sui semi 4-6, che non sono serviti a sceglierla, batte `ops-1` del 5,2% come mediana (soglia 3%).
- **Quanto aggiunge la corsia sulla divisione nuova:** 16,9% / 7,1% / 7,4% sui semi 1 / 2 / 3, mediana 7,4%.
- **Con lo scambio lento (2.700)**, scritto accanto come promesso: la corsia passa su `ops-1` (mediana 14,4%), ma sulla divisione nuova aggiunge 12,3% / 3,7% / 0,4%, mediana 3,7%: sotto la soglia del 5%. `words-1` batte `ops-1` del 4,3% sui semi 4-6: passa.

**Questo è il secondo giro, e l'ho deciso dopo aver visto il primo.** Il primo (compilatore di prima, `bd0f438fd`) è finito bene: 24 lavori su 24, tutti uguali al chip. La corsia passava già (mediana 13,9%), ma la divisione scelta era `words-2` (mediana 2.163; `words-1` 2.199). Intanto avevo migliorato il compilatore, provandolo proprio su `words-1` seme 3, uno dei semi della scelta. Rifatto tutto con le stesse regole, la scelta cambia. La conferma sui semi 4-6 usa programmi mai visti prima. I due giri non sono mescolati. Dati: `lab/rtl-fpga/multi-fpga/github/results/`.

## 3. Che cosa è cambiato nel compilatore
- **Prima:** le parole fra le FPGA dovevano arrivare all'inizio del ciclo, quindi ogni ciclo pagava lo scambio per intero. Lo stesso programma, senza ritardi permessi: 3.055 cicli (MISURATO, `words-1` seme 3 con la corsia; sugli altri semi da 2.793).
- **Adesso** ogni parola ha una scadenza sua, fra il primo momento in cui può arrivare e l'ultimo utile (`PIANO.md` §3.4): 2.064 cicli, contro 2.059 di solo calcolo. Lo scambio è quasi tutto nascosto.
- **La corsia** (idea B) è scritta nel programma per 8 FPGA, parole che arrivano e partono comprese.

## 4. Prove
| Prova | Esito |
| --- | --- |
| M1, M2: circuiti a caso su 1-8 FPGA contro l'interprete del chip, e zero pause | 2.000, 0 sbagliati |
| M3: programmi rovinati apposta | 400, 0 sfuggiti |
| M4: sul circuito vero del core v4, senza corsia | 200, 0 sbagliati |
| Regole (scadenze contro tutte le risposte possibili, lunghezze note, tabella) | 3.000, 0 sbagliati |
| Stesso programma del compilatore a una FPGA; cartella di lavoro | 300 e 2, 0 sbagliati |
| M5: lr10 intero contro il chip | uguale, per ogni programma del §1 e del §2 |
| M6: guasti messi apposta nel codice | 87 su 87 visti |
| Le stesse prove dopo aver unito il lavoro degli altri thread (26/12) | 1.000 + 200 + 100 + 500 + 300 + 12 casi, 0 sbagliati; 87 guasti su 87 visti |

Cinque revisori esterni sul codice, ognuno nuovo: 1 critico e 11 alti in tutto, corretti (`gstack/02b`-`02f`). Dopo il secondo giro nessuno ha trovato un programma sbagliato. Un sesto ha riletto risultati e ultime correzioni: nessun errore nel codice, 1 alto in questo foglio, corretto (`gstack/04`). Un settimo ha riletto il foglio corretto: pulito, 0 critici e 0 alti; i 4 medi e i 4 bassi sono corretti qui.

## 5. Quanto manca davvero
1. **Prima si decide la corsia, poi si fa la sintesi.** La corsia cambia il circuito: decidere dopo vuol dire pagare la sintesi due volte (9-20 € l'una, STIMATO, `../PIANO-v4.md`). Il circuito della corsia sono 8 giorni, 0 € (STIMATO, C7). Porta da 5,6 a 6,1 volte con lo scambio previsto, da 5,6 a 5,8 con quello lento. Il suo vantaggio più concreto è il margine: il clock necessario per il 5,5× scende da 245 a 227 MHz (236 con lo scambio lento), e il risultato dipende meno dal seme.
2. **Il clock del core a 5 stadi con tutti i core, e se ci sta.** È il dubbio più grande: tutti i numeri "volte Verilator" sono in proporzione diretta al clock. Lo toglie la sintesi, che non ho avviato. **Attenzione:** i comandi di lancio di oggi usano 14 stadi; prima di spendere vanno cambiati, o si prova il core sbagliato.
3. **Lo scambio vero fra 8 FPGA:** serve una macchina con 8 FPGA.

## 6. Che cosa è cambiato il 28/12: chip che prima erano rifiutati
**In breve.** Un chip poteva essere rifiutato perché **un core solo** aveva troppi registri, della rete o suoi, con gli altri quasi vuoti. Adesso, quando il compilatore starebbe per dire no, prova altre disposizioni (`lab/rtl-fpga/multi-fpga/remedies.py`, `PIANO.md` §3.7). **I programmi che uscivano già escono identici, byte per byte.**

| Che cosa | Esito (MISURATO) |
| --- | --- |
| 2.000 chip piccoli a caso, impronte fissate prima di toccare il codice | 1.799 programmi su 1.799 identici, rapporto compreso |
| I 201 chip che erano rifiutati | 50 ora hanno un programma, tutti con i valori giusti contro l'interprete; 151 restano rifiutati, con il motivo |
| lr10 su 8 FPGA | 3 programmi identici a quelli di prima e uguali al chip per 30 cicli. Il quarto, con lo stato che nessuna uscita usa, **non è provato**: prova fermata il 28/12 |
| Prova nuova `remedies`: 24 chip rifiutati prima, con il rimedio atteso scritto nella prova, e 3 casi in cui un rimedio si ferma | 27 casi, 0 sbagliati |
| Guasti messi apposta nel codice | 102 su 102 visti (GitHub, 28/12) |
| Modifiche fatte a macchina, una per istruzione del codice | **non finita**: provate almeno 1.038 su 2.703 (GitHub), una parte su 8 intera. Restano 4 prove da scrivere, 30 modifiche non viste da leggere e le altre da provare (`RIPRESA.md`) |
| Chi usa il compilatore da fuori: `rich_tests.py`, `compiled5.py`, `host-lane/words.py`, `run_early.py` del ramo di UVM | passano tutti, 0 sbagliati |

**Quanto costa il rimedio.** Tempo di compilazione: si prova solo dopo che tutti i semi sono stati rifiutati, quindi un chip che entra già non paga niente. Il programma che ne esce può essere un po' più lungo di quello rifiutato.

**Corretto anche:** `guaranteed` ora conta il tempo per consegnare i lotti d'ingresso; un programma caricato insieme al file di un'altra compilazione è rifiutato; due compilazioni nella stessa cartella non si mescolano più.

**Non fatto, con il motivo:** `deadlines.shortest` fa fino a 1.000 giri e su chip grandi è lento. Cambiarlo può cambiare i programmi di oggi: si fa solo quando serve, dichiarandolo.

Revisioni: `gstack/06`, `07`, `08`; `09` è sulle prove nuove e non è pulita.
