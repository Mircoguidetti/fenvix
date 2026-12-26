# Guscio per chip con reset asincrono e più orologi (RA): risultati (26/12/2026)

Piano e limiti completi: `PIANO.md`. Codice: `lab/rtl-fpga/g1-g2/` (`genera.py --clock`, `multi_clock.py`). Prove: `lab/rtl-fpga/multi-clock-wrapper/`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** le prove della tabella, fatte sul codice finale (commit `addbe0ac`, più il messaggio per i periodi scomodi del limite 5). Le prove 1, 3, 9, `-D`, i banchi C++ e gli ordini mescolati sono state fatte su un commit poco prima, `9c4b6b72`. Da allora sono cambiate due cose sole, tutte e due solo con `--clock`: dove il guscio con `--backdoor` dichiara alcune variabili, e un messaggio di errore. Senza `--backdoor` il guscio è identico (controllato). Il confronto è sempre con il chip originale in Verilator 5.054.
- **NON verificato:** altri simulatori oltre a Verilator; chip con più orologi più grandi di due PicoRV32; una FPGA vera (qui il motore è simulato in C++); un banco con reset asincrono e più orologi preso da un cliente.

## Che cosa fa
`genera.py` ora accetta chip con reset asincrono dato da una porta e con più orologi che arrivano da fuori. Il guscio dà le stesse uscite del chip, anche fra due fronti. Se non può, si ferma con un messaggio che dice perché.

Come si usa: `--clock NOME=PERIODO[@FASE]`, una volta per ogni orologio (con un orologio solo: `--clock clk=2`). Il periodo è in passi a scelta, basta che il rapporto fra gli orologi sia quello del banco. La fase dice quanto dopo il primo orologio sale questo la prima volta: con `always #5000 ca = ~ca;` e `always #3750 cb = ~cb;`, che partono da 0, si scrive `--clock ca=10000@1250 --clock cb=7500`. Se la fase manca o è sbagliata il guscio si ferma e lo dice. Senza `--clock` niente cambia.

Le due scomodità di prima:
- **`-D NOME=VALORE`** ora c'è. Un banco costruito con un valore diverso da quello del chip si ferma.
- **Rilettura dello stato più veloce** nel confronto a caso, con un controllo intero ogni 50 cicli.

## Le prove di chiusura
| # | Prova | Risultato |
|---|---|---|
| 1 | Stesso banco su chip e guscio, uscite confrontate ogni volta che qualcosa cambia, reset a caso anche fra i fronti | **Uguali** su 6 chip: sommatore pubblico (16 corse), `due.v` (16), `tre.v` (9, altre 7 fermate con un messaggio), `async_fifo` (4, altre 12 fermate), due PicoRV32 su due orologi (16), Rocket piccolo **originale** con i suoi reset asincroni (16). Le fermate sono giuste: il banco a caso cambia un ingresso con `=` nel fronte che lo legge (limite 1), e in 3 corse di `tre.v` il reset è già a 1 all'inizio (limite 3). Ripetuta sul codice finale con più banchi a caso (48 corse per chip, 16 uguali a prima e 32 nuove): `tre.v` 37 uguali e 11 fermate, `async_fifo` 24 e 24 |
| 2 | Banco UVM pubblico del sommatore, non cambiato | Con 3 semi le stesse 57 righe di messaggi del chip, 0 errori; con il chip guasto 18 errori, come il chip vero |
| 3 | Le 25 forme di banco di N5, più 21 chieste dai revisori | 46 su 46 giuste: le 13 buone di N5 danno i valori del chip, le 12 da fermare si fermano |
| 4 | Chip a caso con 1, 2 e 3 orologi | 60 chip, 316.907 istanti confrontati: 378 corse uguali e 66 fermate con un messaggio, su 56 chip; 3 chip rifiutati dal traduttore e 1 fermato in tutte le corse. **Mai un valore diverso senza messaggio.** Il confronto a caso di `genera.py` copre questi chip e resta acceso |
| 5 | Accesso per nome | Rocket originale: 1.000 cicli, 943 scritture, 640 registri e 35 memorie riletti due volte per ciclo, tutto uguale al chip. Questo guscio nasce dal FIRRTL (`rocket_v2.py` e `--fnx`), perché dal solo Verilog Rocket non si converte in questa macchina (`g3-g4/RISULTATI-g4.md`), e senza il confronto a caso di `genera.py`: lo sostituiscono le prove 1 e 5. Ora anche i 3 registri con reset asincrono hanno un nome |
| 6 | Un chip a un orologio non cambia | 112 chip, 56 con `--backdoor` e 56 senza: 103 gusci con i file uguali a prima, byte per byte (tranne le righe con il comando e le versioni), 9 fermati con lo stesso messaggio di prima |
| 7 | Lettura veloce e `-D` | Stesso esito di prima su 4 chip, buoni e con un guasto (8 prove su 8). Con 1.500 registri rileggere lo stato costa 0,9 ms invece di 2,8 (`read_speed.py`, le due versioni insieme); sui chip piccoli il tempo totale non cambia, perché lo decide la costruzione di Verilator. `-D`: 7 prove su 7 |
| 8 | Guasti messi apposta nel codice nuovo | 23 guasti, 23 visti |
| 9 | Prove di G1-G3, registri per nome, P0 e P1 | `rifai_g12.sh`: 17 passi su 17, 216 casi su 216 come attesi. `rifai_uvm.sh`: tutte le parti giuste, 73 guasti su 73 visti, 60 prove con i chip di G3 su 60. P0 e P1 su 9 gusci nuovi, compreso Rocket: 0 sbagliati |
| 10 | gstack e revisore esterno | Ultimo giro sul codice pulito per tutti e due: vedi sotto |

In più:
- **Ordini mescolati** (`prova_orders.py`): 16.000 corse, 4.455 uguali fino in fondo, 11.545 uguali fino a una fermata con messaggio, 0 diverse.
- **Banchi C++**: 20 corse su 20 giuste, con il tempo che avanza e fermo.
- **`-Wall`**: il guscio non aggiunge avvisi (6 gusci, sul codice finale).

## Che cosa hanno trovato le revisioni
Cinque giri sul codice (skill gstack `review` più un revisore esterno nuovo ogni volta) e due riletture brevi delle ultime correzioni. I fogli sono in `gstack/`; il 04 e il 05 sono riassunti, gli altri sono interi. In tutte le revisioni gstack lo specialista unico e il passaggio avversario li ha fatti lo stesso revisore, perché non poteva lanciarne altri.

| Giro | gstack | Revisore esterno |
|---|---|---|
| 1 | 1 alto, 4 bassi | 1 critico, 3 medi, 2 bassi |
| 2 | 2 medi (pulito) | 1 critico, 2 medi |
| 3 | 1 alto | 1 alto |
| 4 | 1 alto, 1 medio | 1 medio (pulito) |
| 5 | 2 medi (**pulito**) | nessuno (**pulito**) |
| rilettura 1 | | 4 bassi (**pulito**) |
| rilettura 2 | | 1 basso (**pulito**) |
| questo foglio | 1 medio, 4 bassi (**pulito**) | 1 alto, 5 medi, 1 basso |
| rilettura del foglio | | 1 medio, 5 bassi (**pulito**) |
| seconda rilettura | | 1 medio (**pulito**) |

Gli errori gravi, tutti corretti e con una prova che li vede se tornano:
1. Un banco C++ che non fa avanzare il tempo riceveva un valore sbagliato senza messaggio.
2. Una memoria azzerata da un reset asincrono: il traduttore perde quel reset senza dirlo. Ora `genera.py` si ferma e dice come scrivere il chip.
3. Un reset dato e tolto nello stesso istante, in tre forme diverse.
4. Trovato dalle prove finali, non dai revisori: con reset asincrono e accesso per nome insieme, il guscio usava alcune variabili prima di dichiararle. Verilator lo accetta, lo standard no. Corretto, con una prova nuova (`prova_p0_p1.py`).

**Metodo cambiato dopo il giro 3.** I rilievi erano tutti dello stesso tipo, quindi ho scritto `prova_orders.py`: mescola a caso orologi, reset e ingressi nello stesso istante, in migliaia di corse brevi. Ha trovato da sola un errore che i revisori non avevano visto: un reset e un orologio che salgono insieme al tempo 0.

## Limiti
1. **Si ferma, con un messaggio,** se il banco cambia con `=` un ingresso o un reset proprio nel fronte che lo legge. Rimedio: `<=`, o un momento diverso.
2. **Si ferma** se un reset è dato e tolto senza un fronte attivo in mezzo.
3. **Si ferma** in due casi comuni, quando il valore di reset è diverso da quello iniziale: `rst_n` che parte da 1 e scende prima del primo fronte (rimedio: partire con `rst_n` a 0), e un reset attivo alto già a 1 nella dichiarazione, `reg rst = 1;` (rimedio: `initial rst = 1;`).
4. **Non genera il guscio** per gli array scritti in un blocco con reset asincrono, e per altre forme che il traduttore non accetta: `if (!rst_n || clr)`, `<= #1`, un reset o un orologio fatto dentro il chip, un registro con e uno senza reset nello stesso blocco. Sono forme comuni: toglierle è lavoro del traduttore.
5. **Più orologi: solo un disegno di fronti fisso, dato con `--clock`.**
   - I fronti di tutti gli orologi insieme devono ripetersi in fretta: al massimo 4.194.304 passi e 65.536 istanti. 100 MHz con 133 MHz scritti come 10.000 e 7.518 ps, o 100 con 48 MHz, sono troppo: `genera.py` si ferma e lo dice. Rimedio: nel banco periodi con un rapporto semplice, per esempio 10.000 e 7.500 (con la fase, come sopra).
   - Un disegno irregolare può rendere il motore più lento e più grande: lo stesso chip piccolo passa da 127 passi per ciclo su 1 core con `2` e `6@2` a 245 su 32 core con `2000` e `1502`.
   - Il guscio si ferma, con un messaggio, se il banco tiene fermo un orologio per un po' o lo fa partire da 1.
6. **Accesso per nome: scritture che non passano.** Quella su un registro col reset asincrono è rifiutata con un messaggio quando il passo dopo la coprirebbe: reset attivo alto ancora attivo, o attivo basso appena sceso. Una scrittura nello stesso istante di un fronte, prima che siano finite le `<=`, è rifiutata o ferma la simulazione con un messaggio. Rimedio: scrivere fra due fronti.
7. **Prima del primo reset** un chip con `full_case` può dare valori diversi da Verilator (visto sul picorv32). Era così anche prima di questo lavoro.
8. **Un'uscita scritta con `=`** in un blocco con reset asincrono, letta dal banco proprio nel fronte del reset, può dare il valore nuovo invece del vecchio.
9. **Verilator stesso** con le opzioni normali può tenere vecchia per qualche nanosecondo un'uscita del chip vero, se un ingresso cambia lontano dal fronte. Il guscio dà il valore giusto.

## Da fare, non in questo lavoro
- **Traduttore:** la memoria che perde il reset asincrono, e un chip a caso in cui circt-verilog perde la scelta in `a == b ? a : c` (il confronto di `genera.py` lo ferma).
- **Il limite 3** si può togliere con un lavoro piccolo. Lo decide gstack.
- **Il limite 5** (orologi con un rapporto qualsiasi, o che si fermano) chiede un motore che non segua un disegno fisso: è un lavoro grande, da decidere con gstack.

## File cambiati fuori dalla cartella del lavoro
Tutti in `lab/rtl-fpga/g1-g2/`. L'elenco riga per riga: `git diff 32d3599e -- lab/rtl-fpga/g1-g2`.

| File | Righe | Perché |
|---|---|---|
| `multi_clock.py` | nuovo, 543 | tutto quello che riguarda reset asincrono e più orologi |
| `genera.py` | +198 −75 | `--clock`, `-D`, i ganci verso `multi_clock.py`, le fermate nuove |
| `guscio_comune.cpp`, `.h` | +194 | il controllo di fronti, ingressi e reset |
| `confronto_casuale.py` | +43 −13 | la rilettura veloce |
| `cone.py` | +6 −3 | un'uscita legge la copia di un registro con reset asincrono |
| `deposit_check.py`, `.cpp` | +61 −15 | il controllo delle scritture per nome con più orologi |
| `firtool_names.py` | +7 −4 | i nomi dei registri con reset asincrono, da FNX-IR v2 |

`programma.py` e `nomi.cpp` non sono stati toccati, né i file di `uvm-registers/`: la prova 5 non ne ha avuto bisogno.

## Come rifare le prove
```
cd lab/rtl-fpga/multi-clock-wrapper        # ogni CARTELLA è nuova
python3 -I prova_forms.py CARTELLA         # le forme di banco
python3 -I prova_orders.py CARTELLA 1000   # orologi, reset e ingressi mescolati nello stesso istante
python3 -I fuzz_multi.py CARTELLA 1:60 300 # chip a caso
python3 -I prova_faults.py CARTELLA        # i guasti messi apposta
```
Le altre: `prova_p0_p1.py`, `prova_outputs.py`, `prova_uvm_adder.sh`, `prova_rocket.py`, `prova_same.py`, `prova_reading.py`, `read_speed.py`, `prova_defines.sh`, `prova_wall.py`, `prova_eval.py`; l'uso è scritto nel commento in cima a ognuna.
