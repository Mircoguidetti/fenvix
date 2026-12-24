# gstack `review` sul codice del banco UVM di riferimento, giro 2 (24/12/2026)

**Verdetto: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO.**
Tutti i rilievi del giro 1 sono chiusi e le correzioni non portano errori nuovi. Restano tre cose piccole: una in `check_results.sh`, due nel testo
di `RISULTATI.md`.

Oggetto: `lab/rtl-fpga/uvm-reference-bench/`, `.github/workflows/uvm-reference-bench.yml`, `RISULTATI.md`; ramo a `acad2c60` più le modifiche non
salvate (`run_all.sh`, commento in `bench_cfg.svh`, `results/`, `RISULTATI.md`). Gli sha256 dei file sono quelli di `results/sha256.txt`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, con 12 corse mie** sui programmi pronti e su una copia con la maschera guastata apposta (tabelle sotto).
- **Verificato, con un secondo programma scritto da me:** il file `.hex` vero, eseguito istruzione per istruzione, contro una copia del modello.
- **Verificato, con 14 cartelle di risultati alterate:** `check_results.sh`.
- **Verificato, leggendo:** ogni riga delle tabelle di `RISULTATI.md` contro `results/`; il log pubblico della corsa GitHub 51575572273.
- **NON verificato:**
  - lr10 con 3 giri: la corsa 51585514384 era ancora in corso alle 13:25. Quella finita (51575572273) usa il codice **vecchio** e 1 giro;
  - quindi non so se su lr10 con 3 giri il silenzio resta sotto 50.000 cicli (con 1 giro era 42.787, finestra 100.000);
  - il log pubblico della corsa nuova (ho letto solo il workflow, che nelle stampe non è cambiato);
  - `run_all.sh` rifatto da zero da me; corse di ore; guasti sul 5×5; equivalenza del reset sincrono.

## Rilievi del giro 1
| Rilievo | Stato | Prova |
| --- | --- | --- |
| gstack 1 CRITICO, esterno 2: "tutto bene" con corse fallite | CHIUSO | 16 FAIL su 16: `NOT AS EXPECTED: 3x3 good runs clean: expected 16, found 0`, exit 1 |
| gstack 2, esterno 3 ALTO: si ferma alla tabella delle porte | CHIUSO | `run_all.log` arriva in fondo; tabella con 50 e 51 porte, 0 diverse fra quelle usate |
| gstack 3 ALTO, esterno 4: traffico "on" ma mai fatto | CHIUSO | finestre stampate (da 2 a 5); con `+WINDOW=200000` la corsa dà 1 errore TRAFFIC e FAIL |
| gstack 4 MEDIO: falso errore di coerenza su `BtoT` | CHIUSO | controllo tolto (`tile_agent.svh` r. 66), piano §3.2 corretto; 30 e 118 richieste `BtoT` nelle corse, 0 errori |
| gstack 5 MEDIO: qualsiasi FAIL vale come guasto visto | CHIUSO | riga "programma che non parte" messa al guasto 2: exit 1 |
| gstack 6 MEDIO: guasti 2 e 5 "0 volte" | CHIUSO | ora 5.491 e 1; il guasto 5 è contato una volta sola |
| gstack 7 BASSO: silenzio che non conta quello dell'errore | CHIUSO | guasto 1, 8 agenti: `longest silence: ... cores 94454` |
| gstack 8 BASSO: codice che non serve | CHIUSO | `grep`: i quattro pezzi non ci sono più |
| esterno 1 ALTO: dati persi e PASS | CHIUSO | guasto 7: 2 agenti RESULT, 4 e 8 DATA; 3.598-3.600 riletture diverse da zero sul 3×3 (attese 6 × 300 × 2 = 3.600) |
| esterno 5 BASSO: maschera non controllata | CHIUSO | tre guasti alla maschera visti tutti (sotto) |
| esterno 6 BASSO: `BtoT` mai provata | CHIUSO | come gstack 4 |

## Problemi nuovi

### 1. BASSO. `check_results.sh` non controlla i guasti con 1, 2 e 4 agenti
`check_results.sh` r. 20-21: con 1, 2 e 4 agenti guarda solo che il guasto abbia agito, non chi l'ha visto. Confidenza 10/10.

**Prova.** Copia di `results/` con la riga "guasto 4, 4 agenti" cambiata da `FAIL ... errors 1 ... [RESULT] 1` a `PASS ... errors 0`:
```
$ bash check_results.sh m; echo $?
ALL CHECKS AS EXPECTED
0
```
**Danno:** se domani il guasto 4 sfuggisse con 4 agenti, lo script direbbe lo stesso "tutto bene" e la tabella di `RISULTATI.md` sarebbe sbagliata.
Oggi la tabella è giusta: ho confrontato tutte le 28 caselle con `3x3-faults.txt`.
**Correzione:** scrivere nello script l'esito atteso di ogni casella (28 righe: guasto, agenti, nomi degli errori).

### 2. BASSO. `RISULTATI.md`: tre numeri senza prova salvata, uno non torna
Confidenza 10/10.
- **"circa 45 minuti"** (r. 78, e `run_all.sh` r. 3). La corsa salvata è durata circa 33: `3x3/DigitalTop.before.sv` creato alle 12:26:19, ultima riga di
  `run_all.log` alle 12:58:54.
- **"si ferma su 8 errori diversi su 8"** (r. 11). Nel repository non c'è né l'elenco degli 8 né il programma che li prova. La sostanza è vera: rifatta da
  me con 11 errori, 11 fermate.
- **"circa 7 GB"** (r. 62). È vero, ma manca la fonte: log pubblico della corsa 51575572273, `allocated 7106.184 MB`.

**Correzione:** scrivere il tempo misurato; salvare la prova degli errori come piccolo script; citare la corsa per i 7 GB.

### 3. BASSO. "Un controllo acceso che non ha mai lavorato è un errore" non vale per i dati comuni
Confidenza 9/10. Righe che si contraddicono:
- `RISULTATI.md`, sotto "Prove sul chip giusto": "Un controllo acceso che non ha mai lavorato è un errore."
- `scoreboard.svh` r. 122 stampa `private and shared` quando si guardano tutti i core, ma le r. 113-117 non guardano mai `n_data_shared`.

**Danno oggi: nessuno.** Il contatore è stampato ed è sempre pieno: 119-128 sul 3×3, 496-541 sul 5×5.
**Correzione:** una riga in `check_phase`: errore se `cfg.watched == cfg.cores && n_data_shared == 0`.

## Le cinque domande
**1. PASS sbagliato?** Non trovato, a parte il n. 1. Alterazioni che fermano `check_results.sh`: 3×3 tutto fallito; un avviso sul 3×3; un avviso sul 5×5; una
riga in meno; file mancante; porte diverse; tabella delle porte vuota; guasto mai applicato; programma mancante; chip senza guasto che fallisce; guasto
visto dal controllo sbagliato. Altre due passano (16 volte la stessa riga; uscita 139 con il riassunto UVM completo): non sono rilievi, `run_all.sh` lancia
righe tutte diverse e non ho un modo reale di arrivarci.

**2. Falsi errori?** Nessuno. Seme 1 dove non è scritto altro:

| Chip, giri | Agenti | Opzioni | Fine (ciclo) | Finestre | Silenzio più lungo di un core | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 3×3, 2 | 8 | - | 115.171 | 2 | 10.107 | PASS, 0 errori |
| 3×3, 9 | 8 | - | 509.851 | 10 | 10.107 | PASS, 0 errori |
| 3×3, 3, seme 5 | 8 | `+MEM_LAT=800 +STALL=80` | 709.139 | 14 | 15.505 | PASS, 0 errori |
| 5×5, 2 | 24 | - | 91.406 | 1 | 16.811 | PASS, 0 errori |
| 5×5, 9 | 24 | - | 381.479 | 7 | 24.092 | PASS, 0 errori |

- **Finestra:** il silenzio non cresce con i giri; 50.000 basta anche con 9.
- **Rilettura:** già con 2 giri c'è (1.799 sul 3×3, 1.320 sul 5×5).
- **Maschera:** programma mio con scritture da 1, 2, 4 e 8 byte e letture da 1, 2, 4 e 8 byte su mmio a indirizzi diversi: 16 accessi, 0 errori di maschera
  (gli altri errori sono giusti: quel programma non è il traffico). E vede i guasti:

| Maschera guastata | Agenti | Esito |
| --- | --- | --- |
| nessuna (stesso programma) | 8 | PASS |
| scritture in memoria, un byte in meno | 1 e 8 | PROTOCOL 50 |
| letture dalla memoria, un byte in meno | 8 | PROTOCOL 50 |
| scritture su mmio, un byte in meno | 2 | PROTOCOL 8, RESULT 8 |

**3. Programma uguale al modello?** Sì. 25 esecuzioni, con core a velocità molto diverse e due ordini a caso: 6 core (2, 3, 9, 11 giri), 22 core (2, 3, 9), 97 core
(2, 3, 9, 10, 100), più 1, 64, 65 e 126 core. Tutti i risultati e il totale uguali, 0 accessi a blocchi privati di altri. Ogni core rilegge dati suoi diversi da
zero già con 2 giri (con 97 core: 15).

**4. Numeri di `RISULTATI.md`?** Tabelle giuste. 435 bit, 8.700 bit, 24.889 cicli, 50 e 51 porte, 3 contro 7 bit: tornano. Eccezioni: n. 2 e n. 3.
**Da non dimenticare:** la frase in cima "0 errori con 6, 22 **e 97** core" oggi per lr10 si appoggia al codice vecchio. Vale solo se la corsa 51585514384
finisce bene; va guardato anche che dica `warnings 0`, perché un avviso sulla finestra non fa fallire la corsa su GitHub.

**5. Verilog senza licenza in pubblico?** Non trovato. Nel log pubblico finito: 1.070 righe, 0 con `assign`, `always @` o `endmodule`; nessun file caricato
dalla corsa in corso (`total_count` 0). Del build si stampano solo il numero di avvisi e la prima riga di ogni `%Error`, tagliata a 160 caratteri: la riga di
Verilog citata sta sotto e non esce. Nel repository ci sono solo nomi e larghezze delle porte (`ports-3x3-lr10.md`) e, in `faults.py`, i pochi pezzi di riga da
cercare per mettere i guasti: non è il Verilog del chip.

## Passate degli specialisti (fatte da me)
La skill ha un solo file in `specialists/`, `cross-cutting.md`, seguito per intero. Le altre passate seguono le domande del compito.

| Passata | Trovato |
| --- | --- |
| cross-cutting: danni che non si annullano | niente: nessun dato perso, nessuna spesa, nessun Verilog pubblicato |
| cross-cutting: guasti in silenzio, integrazione | n. 1 |
| protocollo, coerenza, maschera | niente |
| prove (test) | n. 1, 3 |
| programma di traffico | niente |
| sicurezza del workflow | niente: `contents: read`, stampe tagliate |
| documenti e numeri | n. 2, 3 |

## Skill: cosa ho seguito e cosa ho saltato
- **Seguito:** passi 1, 3, 4 (cross-cutting), 5 in sola lettura, 5.8 come rapporto, `gate-integrity.md`.
- **Saltato, manca qui:** programmi `gstack-*` (avvio, `gstack-gate-diff`, `gstack-review-precision gate`, registro, telemetria), `codex`, `AskUserQuestion`.
- **Saltato, per compito:** altri agenti; correzioni (passo 5); `greptile-triage.md` (nessuna pull request).
- **Voce esterna (`edge-case-audit.md`):** non fatta, Codex non è installato. Serve il revisore esterno.

`Pre-Landing Review: 3 issues (0 critical, 3 informational)`. Gate edits: finestra a 50.000 e controllo `ASK` tolto (RH-15, RH-1): tutti e due giustificati, il
primo da una misura (24.889 cicli), il secondo dalla prova del giro 1. La finestra ora è contata, quindi non spegne più il controllo.

Per rifare le prove: `/tmp/rev2-gs` (`emu.py`, `runs.txt`, `mut/`, `sizes.hex`).
