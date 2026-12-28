# Core diviso nel circuito vero, e corsia accesa dai comandi (26/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO:** la divisione del core in una copia, prima della corsia (`RISULTATI.md`, punto 5): 424 milioni di cicli uguali al core di oggi, 2.025 casi, circuito intero.
- **LETTO:** la sintesi del 24/12 (il core si ferma a 229,9 MHz), i comandi di lancio, lo spazio della corsia (`lane-circuit/results/space.txt`).
- **STIMATO con Yosys:** ns e spazio. **NON verificato:** il clock vero. Non parte nessuna sintesi e non si spende niente.
- **NON verificato, ed è lo scopo delle prove del §4:** la divisione insieme alla corsia e nel file vero.

**Perché.** 1) Il core è il pezzo che fermava la sintesi. Il divieto sul suo file valeva finché la corsia era in corso, e la corsia è sul ramo comune. 2) `FNX4_LANE` resta 0 in ogni sintesi: la forma da 306 core si costruirebbe **senza** corsia, e nessuno se ne accorgerebbe prima di avere pagato.

## 1. Core diviso in `core-v4/rtl/fnx4_core.sv`
Una costante, `SPLIT = L >= 5`. Un solo testo, non due core uno accanto all'altro:
- lo stadio 2 nuovo tiene in registri l'istruzione e i quattro valori letti. I segnali del calcolo si chiamano `x_*`: con `SPLIT` vengono da lì, senza vengono dallo stadio 1 di oggi;
- la prima casella della catena è la 3 invece della 2, e la scelta fra memoria, cassetta e calcolo è alla 4 invece che alla 2. La parola della memoria passa per un registro suo;
- **con 3 e 4 stadi il circuito è quello di oggi**, e si dimostra: le reti di Yosys prima e dopo, con L = 3 e 4, devono essere uguali;
- da 5 stadi in su i cicli di ogni scrittura, `SEND`, `XSEND` e messaggio per la corsia non cambiano. Cambia solo quando si legge la memoria: un ciclo dopo. Il contratto (`ISA-v4` §2) vieta già di leggere una parola con una scrittura in volo.

Scartate: *chiedere almeno 5 stadi a tutti*, perché molte prove e molti programmi registrati sono a 3 e 4 stadi; *due rami interi con `generate`*, perché i guasti cercano righe che ci siano una volta sola.

**Che cosa cambia con lui:**
| File | Cambio |
| --- | --- |
| `core-v4/guasti4.py`, `lane-circuit/faults5.py`, le altre liste che guardano il core | le righe cambiate. I guasti sui registri nuovi restano in `core_beside.py` (11), che è fra le prove di `after-graft.txt` |
| `cl-v4-exchange/bench/core_alone.py` | i gruppi `pair*` confrontano ogni registro con un core vecchio congelato: da 5 stadi i registri `st_*` e `mem_q` non hanno più un gemello allo stesso ciclo. Si confrontano solo sotto i 5 stadi; uscite, scritture, memorie e il resto dello stato sempre. La lettura che incontra una scrittura (`quarters`) va da L − 2 a L − 3 |
| `core-v4-shell/aws/rapporti.tcl` | i registri nuovi nella classe giusta; la prima casella della catena dipende dagli stadi |
| `core-v4-shell/aws/prova_design.py` | il conto degli stadi, che oggi parte dalla casella 2 |
| `cl-v4-exchange/space.py` | il suo circuito lento apposta cerca una riga che cambia |
| `f2-exchange-prep/tests/not_seen.txt`, `not_shown.txt` | si rifanno **a circuito fermo, prima** delle 32 prove lunghe: hanno i nomi dei registri, e già l'innesto li ha cambiati |
| `clock-250/core_split.py`, `core_beside.*` | il primo non serve più. Il secondo resta: confronta il core nuovo con quello di prima, congelato, con la corsia (`LANE`) accesa e spenta |

## 2. Corsia dai comandi: `FNX_CORSIA`
Come `FNX_STADI`: obbligatoria, 0 o 1, senza valore di riserva.
1. `lancia.sh`: rifiuta se manca o è altro. Con 1: al massimo 2.047 core, 8 URAM in più, e circa 26.000 + 180 per core LUT in più (da `space.txt`: 80.712 a 306 core).
2. `sulla_macchina.sh`: scrive `FNX4_LANE` in `fnx4_sizes.vh` e lo rilegge.
3. `rapporti.tcl`: conta la corsia **nel circuito finito** (i registri in `g_lane`, e le sue 8 URAM) e la scrive nella riga `forma_costruita`. Diversa da quella chiesta è l'errore di forma di oggi, che `regola.py` conosce già. I suoi registri, e `lane_v`/`lane_port` del core, sono un pezzo con un nome suo **dentro la classe `solo_v4`**: una classe nuova sparirebbe dalla riga finale, perché `regola.py` butta i nomi che non conosce.
4. `prova_design.py`: un numero in più nella taglia, e il guasto "il top non guarda la corsia", che deve essere visto prima di pagare.
5. `small-cl`: stessi comandi, ma la sua forma è senza corsia: `shape.json` dice 0. `afi_on_machine.sh`, scritto a mano, è **l'ultima porta prima dell'immagine FPGA**: legge la corsia contata e rifiuta il file se è diversa o se nessuno l'ha contata.
   Chi usa la taglia di sette cose passa a otto: `prepara()` in `prova_design.py`, `fewer-bram/short_tests.sh`, `small-cl/tests/test_commands.py`, `LEGGIMI.md`, `small-cl/PIANO.md` e `PASSAGGIO.md`.
6. `clock-250/forms.py`: la forma da 306 chiede la corsia e diventa pronta per misurare il **clock**. Resta scritto che il programma dell'host rifiuta ancora i programmi con la corsia (`host-v4/src/check.c`): per calcolare davvero serve un altro lavoro.

## 3. Che cosa non si fa
Nessuna sintesi, nessuna spesa. Non si tocca l'host. Non si accorciano `lv` in `fnx4_passo.sv` e i fili fra macchina e core: sono i prossimi percorsi lenti, e sono un lavoro a parte.

## 4. Prove, e quando va bene
1. Core nuovo e di prima, fianco a fianco: 5, 6, 7, 14 stadi, con e senza memoria, con e senza corsia: 0 differenze, ogni guasto visto. Reti di Yosys uguali a 3 e 4 stadi.
2. Percorsi di Yosys con filo da 0,2 / 0,3 / 0,4 ns: il core da solo non supera 3,80 / 4,50 / 5,20 ns senza corsia e 3,80 / 4,50 / 5,55 con la corsia (5,53 è il percorso della corsia già misurato nella macchina intera). Sopra, si cambia il circuito o si ferma.
3. Comandi: ogni valore sbagliato rifiutato **prima** di chiamare AWS; circuito costruito con la corsia chiesta spenta, e al contrario: rifiutato, anche da `afi_on_machine.sh`. Programmi: `fewer-bram/short_tests.sh`, `small-cl/tests/test_commands.py`, `make_commands.py --check`, `regola.py --prova`, `forms.py --check` (324 e 306).
4. Tutte le prove di `github/after-graft.txt`, le 32 lunghe comprese, sul circuito finale. Le liste si rifanno con le stesse 32 prove: la prima corsa le scrive, e chi non torna si rilancia.
5. `review` di gstack con tutti gli specialisti e un revisore esterno nuovo, fino a "pulito". Poi il ramo comune.

**Se una prova del core fallisce per colpa della divisione,** la divisione esce e resta l'innesto già fatto: sono due commit separati.
