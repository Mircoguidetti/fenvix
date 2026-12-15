# gstack review (completa, --all-specialists): chiusura della fase 1, revisione da capo

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tutto il codice della fase 1 (`git diff 82d769c^ HEAD -- lab/rtl-fpga/ docs/rtl-fpga/contratti/`), con
  11 specialisti; ogni rilievo è stato rifatto con un comando prima di correggerlo; dopo le correzioni sono stati
  rifatti tutti i test e le due prove Rocket con programma (file in `lab/rtl-fpga/fase1/risultati/`).
- NON verificato: le prove a più core (`misura-core-*.txt`, `divisore-rocket-32core.txt`, `divisore-rocket-64core.txt`)
  sono di prima di queste correzioni e non sono state rifatte (costano ore). Le correzioni aggiungono solo controlli
  che fermano (non cambiano FNX-IR sulla strada FIRRTL), quindi quei numeri restano validi; un rilievo che li
  tocca andrebbe rifatto.

- Skill: gstack `review`, "full review" con `--all-specialists`, 15/12/2026. Motivo (regola del progetto): la fase 1
  è finita molto prima della stima (circa 8 ore contro 12,5 giorni, `docs/rtl-fpga/STIMA-fasi-0-1.md`), quindi il
  codice si rivede da capo.
- Revisore esterno della skill (Codex): non installato; seconda opinione = altra istanza di Claude (registro).

Dispatching 11 specialists: testing, maintainability, security, performance, data-migration, api-contract, design,
simplification, state-machines, audit dei casi limite, cross-cutting (dopo gli altri).

| specialista | esito | rilievi |
|---|---|---|
| security (test letti in sola sintesi), performance, design (nessuna interfaccia grafica), state-machines (`STATE_MATRIX_CHECK: ok machines=0`) | NO FINDINGS | 0 |
| audit casi limite | 1 CRITICO, 1 INFO | **CRITICO**: sulla strada Verilog, un operando con segno in un'espressione senza segno (`$signed(a4) + b8`, `sa4 & b8`, `c ? sa4 : b8`, `sa4 < b8`, `$signed(a) * b`) dava FNX-IR sbagliato senza errore: circt-verilog 1.165 lo estende con il segno, lo standard IEEE 1800 §11.8.1 e Verilator con zeri (prova: `moore.sext %a : l4 -> l8` poi `moore.add`; interprete 12, Verilator 28). INFO: selezione variabile fuori intervallo (`a[n +: 4]`): Verilator dà lo stesso valore nei due modelli, non X, quindi falsa fermata |
| api-contract | 1 CRITICO, 1 INFO | **CRITICO**: la strada `mlir` da riga di comando saltava i controlli prima di circt-opt (Q2d, Q2e, Q4, S2): un ciclo `for` passava con uscita 0 e FNX-IR sbagliato. INFO: `test_memorie.py --solo` con un nome che non esiste dava uscita 0 |
| testing | 1 CRITICO, 2 INFO | **CRITICO**: `prova_rocket.py` stampava i nomi mai confrontati in modo stretto ma non fermava (pico lo fa): una regressione che rende un registro sempre X passava. INFO: file dei risultati vecchi rispetto ai test (`test-errori.txt` 49 casi, oggi 66); il caso `latch` accettava qualsiasi errore |
| cross-cutting | 1 CRITICO, 2 INFO | **CRITICO**: le porte non erano controllate: un'uscita più stretta o mancante in FNX-IR non veniva confrontata (prova: `out z` di 4 bit contro 8 in Verilator, 20 cicli "uguali"). INFO: Verilator definisce la macro `VERILATOR` e non aveva le cartelle `-I` del convertitore (falsa fermata); FNX-IR senza clock non si poteva confrontare (falsa fermata) |
| data-migration | 1 INFO | il banco non controllava profondità delle memorie e larghezze: una memoria dichiarata di 8 parole invece di 16 passava (prova: 400 cicli senza Differenza) |
| maintainability | 5 INFO | import non usati (`glob`, `re`, `field`, `random`), variabili non lette (`fw`, `tipo_a`), `rapporto` non controllato in `test_operazioni.py` |
| simplification | 1 INFO | tre rami uguali in `_controlla_scartate` |

Giudizio del capo: 4 rilievi critici, tutti veri (rifatti con un comando) e corretti; tutti gli INFO veri e corretti
o scritti come limite dichiarato con il motivo. Il rilievo sul segno conferma la regola della revisione da capo: era
un risultato sbagliato in silenzio, il peggior tipo di errore per il progetto.

## Correzioni (decisioni "deciso da Claude, da rivedere")
1. **Q2g (segno)**, `converti.py`: prima della conversione, `circt-verilog --ir-moore` sullo stesso testo che legge
   Verilator (dopo il preprocessore, Q2f), preso **subito dopo l'import, prima di `cse`** (con `cse` due estensioni
   uguali si fondono e una posizione sbagliata sparisce: MISURATO, il caso `sa < b` non si vedeva). Ogni `moore.sext`
   deve stare nella stessa riga e colonna di un `EXTENDS` di Verilator (e non di un `EXTEND`); nessun `moore.zext`
   dove Verilator fa solo `EXTENDS`. Altrimenti la conversione si ferma con riga, colonna e come riscriverla.
   Direzione prudente: un'estensione che non si trova in Verilator ferma. Contratto §4 e §5 aggiornati.
   Prove: i 5 progetti dell'audit si fermano tutti; picorv32 passa e resta uguale (MISURATO, 20.000 cicli e
   firmware intero); `V_SEGNO` (estensioni giuste: confronto con segno, `>>>`, assegnamento, mux con segno) 3.000
   cicli uguali nei due modi; 3 casi nuovi in `test_errori.py`, fra cui quello che `cse` nascondeva.
2. **Strada `mlir` tolta dalla riga di comando** (resta solo `converti_testo(..., "mlir")` per i test). Contratto §4.
3. **Nomi mai stretti in Rocket**: `prova_rocket.py --mai-stretti-permessi FILE`; con `--controllo` è obbligatorio.
   Un nome mai confrontato in modo stretto che non è nel file ferma la prova con uscita 1. Elenchi in
   `lab/rtl-fpga/fase1/rocket/mai-stretti-{piccolo,grande}.txt`, con il motivo per gruppo; elenco intero di ogni
   prova in `mai_stretti.txt` nella cartella di lavoro.
4. **Porte (H5)**, `banco/verilator.py`: le porte di `V<top>.h` devono essere esattamente clock, ingressi e uscite di
   FNX-IR con le stesse larghezze. 2 casi rossi nuovi per progetto in `test_banco.py`.
5. **Forma di memorie e registri (H5)**, `banco/confronto.py`: profondità (intervallo VPI e numero di parole),
   larghezza (cifre esadecimali di VPI = ceil(w/4)), bit oltre la larghezza a ogni ciclo, indice fuori o ripetuto.
   3 casi rossi nuovi per progetto in `test_banco.py` (profondità dimezzata, registro +4 bit, registro −1 bit).
6. INFO: `--solo` sconosciuto → errore d'uso; `latch` vuole il suo messaggio (J2); `test_operazioni` ferma su avvisi
   non attesi; import e variabili non usati tolti; rami di `_controlla_scartate` uniti; `-I` delle cartelle dei file
   anche a Verilator; FNX-IR senza clock ferma il banco con un messaggio (contratto §2); `VERILATOR` e selezione
   fuori intervallo scritti come limiti dichiarati nel banco (fermano, mai un risultato sbagliato accettato).
7. Tutti i file dei risultati dei test rifatti sul codice corretto.

## Prove dopo le correzioni (MISURATO, 15/12)
Tutti sul codice corretto, file in `lab/rtl-fpga/fase1/risultati/`:
- `test-errori.txt` 69/69; `test-lettore.txt` 24/24; `test-operazioni.txt` 5 larghezze × 2 modi, 2.000 cicli uguali;
  `test-banco.txt` 16 guasti visti su 16; `test-misura.txt` 5/5; `test-memorie.txt` 46 righe "cicli uguali"
  (23 casi × 2 modi, fra cui `F_LARGO`, `F_DUE_ISTANZE`, `V_SEGNO`) e 4 fermate H5 attese; `test-divisore.txt`
  25 casi × k 2, 4, 8 uguali all'interprete.
- `picorv32-fine-firmware.txt`: firmware intero (`ok`), 621.533 cicli uguali a Verilator, uscita 0. Il valore
  predefinito di `--cicli` era 200.000 (il firmware non finiva): ora 1.000.000, la prova si ferma da sola alla fine.
- `rocket-piccolo-programma.txt`: 24.000 cicli uguali, hash finale `19924d6d90606a1a` (lo stesso di prima delle
  correzioni), programma giusto (0xc0ffee01, 0x2d13de8), 156 nomi mai stretti tutti dichiarati, uscita 0.
- `rocket-grande-programma.txt`: 26.000 cicli uguali, hash finale `931e949ea7e58ada` (lo stesso di prima), programma
  giusto, 558 nomi mai stretti tutti dichiarati (474 registri senza reset e 84 memorie, controllati sul .fir con
  `rocket/verifica_mai_stretti.py`), uscita 0.
- `divisore-pico.txt` e `divisore-rocket-piccolo.txt` (nuovi: il piano chiede anche questi due chip divisi):
  3.000 cicli uguali all'interprete per k = 2, 4, 8.

## Revisore esterno
(sotto, giro per giro)
