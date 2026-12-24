# Revisore esterno, pezzo 1, giro 2 (24/12/2026)

Letto e provato il commit 90876ba9 in un clone a parte. Ho ricevuto solo i file e la domanda; non ho letto questa cartella.
Un "guasto" qui sotto è una copia di `rtl/` con una riga cambiata, provata con `run_tests.py --quick` (`XCL_RTL`).

**Risposta breve.** Nei file del circuito non ho trovato errori. Le prove vedono quello che dicono, tranne tre buchi: tre guasti miei passano
senza essere visti. Oggi nessuno dei tre guasti è nel circuito.

## Rilievi
### 1. MEDIO: nessuna prova si accorge se il registro 0x30 cancella gli errori 0-3 di 0x08
- **Dove:** `bench/reset_bench.cpp:106-111` (di 0x08 si guardano solo il bit 4 e che i bit da 5 in su siano 0); `bench/cl_patches.py`, `no_cl_errors` (chiede solo che 0x08 sia 0).
- **Perché conta:** `PIANO.md` §2 dice che il bit azzera la macchina, "non il ponte". Un errore del ponte che sparisce con il reset dei core è un errore silenzioso, proprio nel punto della regola 7 in cui l'host riparte dopo un guaio.
- **Prova:** in `fnx4_cl.sv` ho cambiato `err <= (err & ~err_spegni) | err_set;` in `err <= (err & ~err_spegni & {1'b1, {4{!rst_core}}}) | err_set;`.
  `run_tests.py --quick reset bridge` → `ALL PASSED, part 0/1: reset bridge, 247 s`, rc 0. Lo stesso con `rst_core_va` al posto di `rst_core`: `ALL PASSED`, 177 s.
  Le altre prove non le ho lanciate su questo guasto: leggendo il codice, vogliono 0x08 = 0, quindi non possono vedere un errore cancellato.
- **Cura:** in `reset_bench.cpp` accendere anche i bit 0, 1 e 3 (strobe parziale, indirizzo fuori finestra, burst sbagliato), tenere il valore atteso e confrontarlo a ogni lettura di 0x08. Aggiungere il guasto a `run_faults.py`.

### 2. BASSO: in `sizes` le misure non sono tutte diverse fra loro, e tre scambi di parametri passano
- **Dove:** `bench/cl_cores.py:247-251`. Il commento dice "Every size different from the one of today and from the others", ma CP = NAG = 128, XF = NCON = 1024, NRAC = P = 2048.
- **Prova:** tre guasti, ognuno con `run_tests.py --quick sizes:0 sizes:1`:
  - `.CP(NAG)` e `.NAG(CP)` in `fnx4_per_cl.sv` → `ALL PASSED`, 78 s;
  - `.NRAC(P)` e `.P(NRAC)` in `fnx_cl_f2.sv` → `ALL PASSED`, 48 s;
  - `.XF(NCON)` e `.NCON(XF)` in `fnx4_cl.sv` → `ALL PASSED`, 48 s.
- **Quanto pesa:** con i valori di oggi i primi due scambi non cambiano niente (256 = 256, 4096 = 4096): escono solo quando qualcuno cambia una misura. Il terzo dovrebbe vederlo `large`, che legge le misure dai registri; non l'ho lanciato.
- **Cura:** valori tutti diversi (dove i limiti non lo permettono, una seconda serie di misure che separi le coppie uguali), e i tre scambi fra i guasti.

### 3. BASSO: `large` non controlla la maschera delle memorie del top così com'è
- **Dove:** `bench/cl_cores.py:233-244`, `large`: confronta i registri 18-20, che non dicono quali core hanno la memoria. Chi carica il programma se ne accorge solo per i core che usano `LLD` o `LST`.
- **Prova:** default di `MEM_MASK` nel top con il core 63 senza memoria (`{1985'b0, {63{1'b1}}}`): `large:0` → `ALL PASSED`, 200 s; `large:1` → `ALL PASSED`, 46 s.
  Contando le istruzioni dei due programmi, 10 core su 64 non usano mai la memoria: 1, 4, 7, 23, 40, 44, 47, 59, 60, 63. Con la maschera tutta a 0 invece la prova fallisce, come deve ("il core 0 costruito non ha la memoria").
- **Cura:** in `large` leggere `CTL_MEM` di tutti i 64 core, come fa già `sizes` per i suoi due.

## Che cosa ho provato senza trovare errori
**Il circuito, letto riga per riga** (`fnx4_cl.sv`, `fnx4_per_cl.sv`, la parte nuova di `fnx_cl_f2.sv`, con `exchange_shell.sv`, `exchange_ocl_tap.sv`, il passo e il core v4):
- il bit 4 copre le richieste in viaggio (RIT registri), la scrittura PCIS aperta, e i cicli in cui il bit sale e scende;
- lo scambio e il ponte hanno solo il reset della shell; 0x30 arriva solo alla macchina: è quello che chiede la regola 7.

**Le prove di partenza:** `lint`, `reset`, `port`, `bridge`, `held:8`, `full:8`, `sizes:0`, `full no rst:8`: tutte passate.

**La regola 7 senza `rst`:** stampato il motivo di ogni fallimento. `full no rst`, 16 casi su 16: errore "OLD TRAFFIC", da 1 a 4 messaggi dopo l'accensione, cioè messaggi vecchi davvero arrivati all'host. `no rst`, 8 su 8: crediti di troppo, trasporto che non si svuota, macchina ferma. Il motivo è giusto in tutti.

**Guasti miei visti dalle prove:**
| Guasto | Chi lo vede |
| --- | --- |
| `tx_pronto` in ritardo di un ciclo | `held:8` |
| `cr_pronto` in ritardo di un ciclo | `starts:2` |
| `rx_k` di 16 bit, `rx_corsa` di 15 bit | `starts:1` |
| `tx_k` di 24 bit | `starts:0` |
| 0x30 come impulso di un ciclo e non livello | `reset` |
| 0x30 che azzera 0x20 | `reset` |

**Guasti miei non visti, ma che non fanno danno** (controllati sul codice): non contare il settimo registro del viaggio (a quel punto la risposta è già uscita), e non contare `P_BRESP` e il ciclo in cui si prende l'indirizzo PCIS (le parole sono già contate, o arrivano dopo a core in reset e si contano lì).

**Guasti di `run_faults.py` rifatti:** 49, 66, 109, 138, 154, 155: "6 faults as they should be of 6". I motivi sono quelli giusti. Il 49 (`tx_pronto` sempre 1) si vede perché la macchina non aspetta abbastanza (129 cicli, ne servono 200), non da una riga persa.

**L'elenco `SAME`:** le quattro voci sono davvero senza effetto.
- `bready` e `rready` sempre 1: il ponte risponde solo mentre `exchange_ocl_tap` è in `PASS_WRITE` o `PASS_READ`, dove sono già alti.
- Richiesta nel reset non buttata: `m_rst` è ancora 1 quando arriva, e la macchina la butta (`d_req`, `d_core`); rilanciata (109).
- Richiesta dello stesso ciclo non contata: l'OCL in quel ciclo non chiede niente, le scritture PCIS sono già coperte, e le letture PCIS chiedono 8 parole di fila, quindi ce n'è sempre una prima o una dopo che conta.

**Non fatto:** le serie complete (girano altrove), gli altri guasti dell'elenco, la sintesi.

Voti: CRITICO 0, ALTO 0, MEDIO 1, BASSO 2.

PULITO
