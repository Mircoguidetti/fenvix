# Riporto di E2, giro 2: `review` completa (25/12/2026)

Commit 4ae1ba34, confrontato con cbeade43. Letto con più attenzione quello che è cambiato dopo 5d21c288. Prove in una copia in `/tmp/rs-w`.

**Esito: PULITO. Critici 0 / alti 0 / medi 0 / bassi 3.**

L'alto e i medi del primo giro sono corretti davvero. Due bassi sono corretti solo a metà. Il circuito è quello di E2, e con i file vecchi o vuoti provati `lancia.sh` si ferma prima di chiamare AWS.

## Rilievi

**1. BASSO. La stima dei tempi può dire "niente oltre i limiti" anche se tutte e due le CL sono oltre.**
Dove: `lab/rtl-fpga/core-v4-shell/stima_yosys.py`, funzioni `sempre` e `oltre`.
Il file dei risultati scrive la regola: "Una classe è troppo lenta se è oltre il suo limite in tutte e due". Il codice invece prende il migliore delle due CL **per ogni valore del filo**, e solo dopo guarda il limite.
Prova: numeri inventati, dati alle funzioni vere. La prima CL è a 1,12 volte con il filo da 0,2 ns, la gemella a 1,12 volte con quello da 0,4.

| Che cosa si guarda | Classi oltre il limite |
| --- | --- |
| prima CL | `solo_v4`, `scambio` |
| gemella | `solo_v4`, `scambio` |
| le due insieme, come fa il programma | nessuna |

- **Con i numeri di oggi la risposta non cambia:** `solo_v4` è oltre solo nella prima CL (1,05), `scambio` solo nella gemella (1,13, limite 1,10).
- `RISULTATI.md` però non dice che nella gemella `scambio` supera il limite: scrive solo "Adesso niente è oltre i limiti".

Correzione: `lente = [c for c in oltre(una, metro) if c in oltre(altra, metro)]`, anche in `--prova-lenti`, e una riga in `RISULTATI.md` sull'1,13.

**2. BASSO. Due correzioni del primo giro sono a metà, e `RISULTATI.md` §3 dice "corretti tutti".**
- `lab/rtl-fpga/cl-v4-exchange/make_rtl.py:41`: adesso si ferma se la cartella di `XCL_RTL` non c'è, ma non se un file ha il nome sbagliato. Prova: cartella con il solo `fnx4_corre.sv`, che contiene codice rotto; `XCL_RTL=<cartella> python3 run_tests.py --quick lint` stampa `ALL PASSED`. Quindi la prova passa sul circuito vero senza dirlo. `run_faults.py` non è colpito: usa i nomi veri.
- `lab/rtl-fpga/cl-v4-exchange/frozen/README.md:9`: per `before/` elenca ancora solo `core_alone.py` e `space.py`. Con `grep` la leggono anche `core-v4-shell/aws/prova_design.py:81`, `core-v4-shell/aws/test_aws_finto.sh:225-226` e `cl-v4-merge/same_as_e2.py:73`.

Correzione: fermarsi se nella cartella c'è un file che non è fra quelli `cl` di `sources.txt`, e completare la riga del README.

**3. BASSO. Il piano dice una cosa e `regola.py` ne fa un'altra, nel caso corretto dopo il primo giro.**
Dove: `docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md:102` (§4, che l'incarico permette di toccare).
Il piano: se la memoria è sotto il 95 % di C, "`regola.py` aggiunge che prima si corregge la memoria". Da c7b51cf4 non è più vero quando il passo nomina la strada B.
Prova: `python3 regola.py 130 200 210 150 1 memoria=110` risponde "prima di cambiare strada e prima di pagare un'altra sintesi decide Claude con gstack", e "prima si corregge la memoria" non c'è. `regola.py --prova` non se ne accorge, perché non confronta quella frase.
Correzione: aggiungere il caso alla riga 102.

## I rilievi del primo giro

| Rilievo | Adesso |
| --- | --- |
| alto (skill) e medio (esterno): `stima_yosys.py` rossa e non detto | corretto: causa misurata, file rifatto, limite non alzato. Resta il rilievo 1 |
| medio: la shell può sparire da `host` | corretto: percorsi a mano, e l'errore è fra i guasti, visto |
| medio: `regola.py` dà due ordini opposti | corretto nel programma, provato su tutte le combinazioni di una griglia. Resta il rilievo 3 |
| basso: nessuna prova sui percorsi delle URAM | corretto: l'errore è fra i guasti, visto |
| basso: `lancia.sh` non guarda core, ponte e file vuoti | corretto: core vecchio, ponte vecchio, `exchange_skid.sv` e `fnxs_crc.svh` vuoti, tutti fermati |
| basso: `XCL_RTL` su una cartella che non c'è | a metà: rilievo 2 |
| basso: frasi false nei documenti | `LEGGIMI.md` corretto; il README di `frozen/` a metà: rilievo 2. La cartella `results/` manca perché la prova è in corso |

## Che cosa ho provato e non ha dato problemi

| Prova | Esito |
| --- | --- |
| `make_rtl.py --check`, `same_as_e2.py`, `fai_ponte.py --controlla`, `fai_aws.py --controlla`, `regola.py --prova`, anche dopo il merge | passano |
| `prova_rapporti.py` | passa, 10 guasti visti su 10 |
| `test_aws_finto.sh`, con i 9 circuiti sbagliati | passa; mai chiamato AWS |
| `prova_design.py` | passa, 4 guasti visti su 4 |
| `test_macchina.sh passa` | passa |
| `stima_yosys.py --prova-lenti` | trovato: 1,18 / 1,21 / 1,23 volte, come scritto |
| `run_tests.py --quick lint` | passa; con una cartella che non c'è, fallisce come deve |
| Corsa GitHub 51682277577, letta nei log | 271 programmi giusti e 29 saltati; 2.022 programmi, tre volte, 0 sbagliati; 179 guasti su 179 |
| Numeri di `RISULTATI.md` contro `stima-yosys.txt` | tornano: 164.267 LUT, 422 Block RAM, 128 URAM |
| Il merge 61e268c7 | non tocca circuito, prove della CL o comandi AWS del riporto |
| Segreti nel diff del riporto | nessuno trovato |

**Una notizia:** l'ultima parte di `run_faults.py`, segnata "in corso", è finita alle 00:49 UTC: 23 su 23. In tutto sono 183 su 183. La corsa è sul commit 5d21c288.

**Non provato:** `stima_yosys.py` intera (ho letto il file salvato), `--prova-larghi`, `space.py`, `fault_in_real_file.py`, gli altri casi di `test_macchina.sh`, `test_collect.py`, le prove di `exchange-shell`, `scambio-pcim` e `f2-exchange-prep`. Vivado vero qui non c'è.

## La skill
- `review` di gstack. Questa versione ha un solo specialista (`cross-cutting.md`) e `--all-specialists` non esiste più: l'ho fatto io, come chiesto, quindi **non è una lettura indipendente**. Codex non è installato: la seconda opinione la dà il revisore esterno.
- **Danno che non si annulla:** il peggiore è pagare una sintesi con il circuito sbagliato. Non ho trovato un modo in cui succeda con questi file.
- **Gate edits: none.** `gstack-gate-diff` ha segnalato pezzi del riporto solo per `noqa` sugli import. La gemella rende la stima meno severa, ma il motivo è misurato e una catena lunga vera si vede ancora.
- Il registro interno di gstack (`gstack-review-log`) non l'ho scritto. Nessuna modifica al repository.
