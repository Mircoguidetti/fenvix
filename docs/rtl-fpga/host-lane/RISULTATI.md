# Programma host per i programmi con la corsia: risultati (26/12/2026)

**Sì, funziona in simulazione.** Il programma in C che comanda le FPGA adesso carica anche i programmi con la corsia veloce (formato `isa` 5), li fa correre e ne legge e scrive registri, memorie e fotografie. Per i programmi senza corsia non cambia una parola.
**lr10 con la corsia,** 8 FPGA, 2.064 cicli per ciclo del chip: il programma in C lo apre in 3-4 secondi e lo carica in meno di uno. Le parole scritte sono quelle del caricatore Python. In 10.000 cicli dal reset le uscite sono uguali a ogni ciclo al riferimento, e alla fine lo sono tutti i registri e le memorie.
**Che cosa manca:** una F2 vera, come per tutto `host-v4`. Shell, driver e tempi di AWS qui sono imitati.

Codice: `lab/rtl-fpga/runtime-host/` e `lab/rtl-fpga/host-v4/`; prove nuove in `lab/rtl-fpga/host-lane/` (il `README.md` dice come si lanciano). Piano: `PIANO.md`. Costo 0 €, nessuna macchina GitHub, nessuna sintesi, nessun file dell'altro account toccato. Le scelte sono "decise da Claude, da rivedere".

Parole: **corsia** è un core in più per ogni FPGA, con istruzioni che danno il risultato dopo 4 cicli; **CL** è la parte nostra dentro la FPGA di AWS; **guasto** è un errore messo apposta per vedere se le prove lo trovano; **K1-K13** sono le regole del contratto della corsia (`../corsia-v4/CORSIA-v4.md` §9).

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO in simulazione:** tutto quello che sta nel §1. Le parole contro il caricatore in Python (`lane-circuit/loader5.py`), le sequenze sul modello C++ e sulla CL intera in Verilator, sul circuito che sta su `claude/agenti` al commit 0961c531.
- **LETTO nel codice:** contratto, caricatore Python, porta dell'host e registro 21 del circuito.
- **NON verificabile gratis:** la F2, la shell e il driver veri.
- **NON provato qui:**
  - la CL intera con la corsia con più di 3 FPGA: con 8 c'è solo il modello C++ (lr10);
  - una corsia con attese diverse da 4 e 4 sul circuito: il circuito si costruisce solo così. Sul modello le misure cambiano;
  - `small-cl`, che ha copie sue di questi file: non aggiornate da qui.

## 1. Le prove di chiusura
| # | Prova | Esito |
| --- | --- | --- |
| 1 | parole scritte dal C contro `loader5.py`, stessi sì e stessi no | **1.360 programmi buoni e circa 13.100 da rifiutare, 0 differenze** (2.641 cambiati a caso, 8.603 una regola alla volta, il resto con misure o limiti diversi). Ogni regola K1-K13 è scattata almeno 156 volte. In più 19 casi di macchina strana e 244 richieste di memoria negate, ognuna in due modi |
| 2 | senza corsia non cambia niente | **2.080 programmi: 860 buoni, con 28 milioni di parole nello stesso ordine di prima, e 1.220 rifiutati allo stesso modo** (cambia solo il testo di 7, quelli cambiati apposta proprio nel formato; `same.py`, contro la libreria del commit di partenza). Tutte le prove che c'erano passano: `run_tests.py`, `loader.py`, `runs.py`, `cl.py`, `reset.py`, `pico.py`, `map.py`, `credits.py` |
| 3 | sequenze a caso sul modello con la corsia, 1-3 FPGA | **1.000 sequenze giuste** (1.722 programmi, anche senza corsia e `isa` 4) |
| 4 | CL intera con la corsia accesa, solo dalle porte della shell, 1-3 FPGA | **72 sequenze giuste.** Con, senza e di nuovo con la corsia; una corsia vecchia scritta dalla porta viene spenta dal programma dopo |
| 5 | numeri nuovi della mappa | 6 numeri provati sul circuito, **12 cambi apposta su 12 visti** |
| 6 | lr10 con la corsia, 8 FPGA, caricato dal C sul modello | **10.000 cicli dal reset** (378 di reset, 9.622 liberi): uscite uguali a ogni ciclo a `fast_multi.py`; alla fine uguali 172.243 registri (1.894 vivono in una corsia) e 9.773 memorie. Un bit cambiato apposta in una corsia è visto (prova da 450 cicli) |
| 7 | guasti nel codice nuovo | **64 su 64 visti**, almeno uno per ogni regola e per ogni scrittura nuova. In più 173 cambi riga per riga nel nucleo: 171 visti, 2 non cambiano niente (`known-faults.txt`). Guasti vecchi di `host-v4`: **133 su 133 visti**. Uno, al primo giro, non lo era: la lettura in più all'apertura sposta le pause a caso del modello e la sua prova non cadeva più nel punto giusto. Cambiate le sequenze di quella prova, non il codice |
| 8 | memoria (ASan e UBSan) | 0 errori su nucleo, parole (800 programmi rotti), 120 sequenze del modello e 4 della CL |
| 9 | prove degli altri lavori, prima e dopo | uguali: `host.py` 34 + 24 + 42 casi, `stops.py` 156 fermate, `outside.py` 50 passi, `faults.py` di big-memories 35 guasti; `host_faults.py` 162 guasti prima e 211 dopo, 0 sfuggiti (2 non finiscono, gli stessi); `owners_faults.py` 255 guasti prima e 428 dopo (le righe nuove sono di più), 0 sfuggiti: visti o già noti, tranne 3 che non finiscono e 1 che non si compila, gli stessi prima e dopo. `opening.py --scan` si ferma come prima su 13 file di altri lavori, nessuno nostro |
| 10 | gstack e revisore esterno | §4 |

## 2. Che cosa deve sapere chi usa questo programma
- **La macchina dice se ha la corsia,** nel registro 21. Un programma con la corsia su una macchina senza, o con attese diverse, è rifiutato con un testo chiaro prima di scrivere una parola.
- **Un programma senza corsia su una macchina con la corsia** la spegne sempre: le otto lunghezze e i 4.096 registri si scrivono a zero.
- **Chi scrive un suo backend** per `runtime-host` trova un campo nuovo in fondo alla struttura, `lane`. È facoltativo: se manca, `isa` 5 è "non adatto".
- **I formati 6, 104 e 105** restano rifiutati da `host-v4`. 105 (corsia e memorie da file insieme) ha un testo suo.
- **La corsia si vede come un core in più,** numero NX·NY, con i registri da 0 a 4.095.
- **Ogni volta che si apre c'è una lettura in più,** quella del registro 21. È l'unica differenza su una macchina senza corsia.

## 3. Limiti e differenze con Python
- Con numeri enormi nel documento (VCPL sopra 2^40) il C dice "sbagliato" e Python "non adatto". Rifiutano tutti e due e nessuno scrive. Era così anche prima.
- Un campo `copie` scritto male il C lo rifiuta e Python a volte no. Era così anche prima.
- Nove tipi di guasto le prove di `host-lane` non li vedono, quasi sempre perché due controlli guardano la stessa cosa. Sono elencati in fondo a `faults.py` con il motivo. Sette li vede la prova del nucleo (`run_tests.py lane`), due nessuno.
- Un guasto vecchio di `host-v4` (`pause`) lo vede solo 1 sequenza su 3.000. Se cambia ancora il numero di letture all'apertura, la sua prova può non vederlo più: `faults.py` lo dice, e si cercano altre sequenze.
- Quando su `claude/agenti` arriva il circuito a orologio più veloce, il ponte della CL cambia: vanno rifatti `map.py` e un gruppo di `cl.py`.

## 4. Le revisioni
Ogni giro ha due revisori: la skill gstack completa e un revisore esterno nuovo, con i soli file e la domanda. Fa eccezione il giro 2 del piano, solo esterno: la skill gstack ha poi riletto piano e codice insieme. Rapporti in `gstack/`. Numeri: critici / alti / medi / bassi.

| Pezzo | Rapporti | gstack | esterno |
| --- | --- | --- | --- |
| Piano, giro 1 | 01, 02 | 0/1/2/3 | 0/1/4/2 |
| Piano, giro 2 | 03 | non rifatta | 0/0/1/2 **pulito** |
| Codice, giro 1 | 04 | 0/0/0/2 **pulito** | 0/0/0/2 **pulito** |
| Codice e risultati, giro 2 | 05 | 0/0/1/3 **pulito** | 0/0/1/4 **pulito** |
| Correzioni, giro 3 | 06 | 0/0/0/1 **pulito** | 0/0/0/0 **pulito** |
