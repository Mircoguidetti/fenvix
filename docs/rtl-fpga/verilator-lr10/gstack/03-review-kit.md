**Esito: NON PULITO. 0 CRITICO, 1 ALTO, 2 MEDIO, 4 BASSO.**

# Giro 1 sul kit: `review` di gstack (24/12/2026)

**Skill:** `review` di gstack, tutto il contenuto ("full review"), con tutti gli specialisti (`--all-specialists`). La cartella della skill ne contiene uno solo, `cross-cutting.md`: l'ho passato io, senza altri agenti. In più ho letto i file per: costo e freni, segreti, prove, prestazioni, correttezza del numero, `gate-integrity.md`.
**Non fatto, come da incarico:** registro gstack, telemetria, GitHub, correzioni. Il secondo modello che la skill chiede (passo 4) è il revisore esterno, che va lanciato a parte.
**Oggetto:** `lab/rtl-fpga/verilator-lr10/` e `../PIANO.md`, file nuovi non ancora nel ramo.

**In breve:** freni, costo, accensione e raccolta reggono. Il problema è nel resoconto: può dire "non manca niente" anche quando il programma più veloce non è mai stato misurato. Si corregge con poco.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** le quattro prove del kit, girate qui; guasti nuovi messi da me con gli strumenti finti; prezzi nel listino di AWS; immagine nell'elenco di Canonical; profilo dei thread con il Verilator 5.054 vero sul 3×3 a 16 thread.
- **NON verificato:** niente è girato su AWS. Non ho visto finire lr10 con "guida", né le cinque configurazioni vere sul 3×3: le due corse sono ancora accese (§6.1 e §6.2 del piano restano aperti). La durata vera sul server la dice solo la corsa.

## Rilievi provati

| N | Voto | Dove | Che cosa |
| --- | --- | --- | --- |
| 1 | **ALTO** | `choose.py:56-57`, `choose.awk` (blocco `report`), `on_machine.sh` (`end`) | Il resoconto dice `MISSING\|nothing` anche se il numero di thread migliore non è stato compilato o misurato |
| 2 | **MEDIO** | `choose.py:20`, `choose.awk:4`, `bench.sh:95` | Una sola corsa lenta in un modo elimina lo stesso programma anche nell'altro modo |
| 3 | **MEDIO** | `bench.sh`, `final()` | Dopo una corsa finale sbagliata si fanno lo stesso le altre; se il tempo finisce non esce nessun resoconto |
| 4 | BASSO | `bench.sh:32` | In un terminale la variabile `LINES` viene cambiata da bash: le righe finiscono in un file chiamato "40" |
| 5 | BASSO | `bench.sh:95` | Una corsa uccisa dal sistema è scritta come "stopped after 360 s" |
| 6 | BASSO | `bench.sh`, `run()` e `cpus()` | Con thread pari a tutte le CPU (64 su c8a) "fissato" e "automatico" sono la stessa cosa |
| 7 | BASSO | `launch.sh:126`, `limits.sh` | Se la preparazione fallisce presto, la macchina resta accesa senza lavoro fino alla prima raccolta, a 120 minuti |

### 1. ALTO. "Non manca niente" quando manca il più veloce
**Prova A.** `bench.sh` con gli strumenti finti, thread 28, 20 e 16, compilazione di `guide-20` fallita (`guide-20 compile`):
```
FNX|ERROR|compile|guide-20|error: fake
FNX|NUMBER|13.1300 kHz|full-pgo|16|pinned|median of 5 new runs|...
FNX|MISSING|nothing
```
Senza il guasto il numero è 13,65 (`test_bench.sh`, caso `good`). Il kit dà un Verilator più lento del vero e lo dichiara completo.
**Prova B.** `guide-20` si blocca una volta sola nel modo automatico: stesso 13,13 e stesso `MISSING|nothing`, e le righe `FNX|ERROR` sono **zero**. Sul server la riga finale direbbe `errors=0`.
**Perché ALTO.** L'errore va a nostro favore, perché abbassa il traguardo del 5,5×. Succede anche se la compilazione arriva all'ora limite: esce solo "stage build stopped at its limit", senza dire quali numeri di thread sono saltati. Il §3 punto 5 del piano dice "Il kit scrive che cosa ha saltato".
**Causa.** `missing` guarda solo le quattro altre configurazioni, mai i thread e i modi previsti.
**Correzione.** Scrivere nel file dei risultati l'elenco previsto (thread × modi). `report` elenca in `MISSING` ogni coppia senza una corsa buona e scrive "at least". Ogni corsa sbagliata esce anche come `ERROR`. Aggiungere i due casi a `test_bench.sh`.

### 2. MEDIO. Una corsa lenta elimina anche il modo che va bene
**Prova.** È la prova B: `guide-20 pinned` aveva 10,5 ed era il migliore. È uscito perché `guide-20 auto` ha superato il tempo.
**Quanto pesa.** Fra i due modi la differenza può essere enorme: nella corsa vera di oggi sul 3×3, stesso programma `guide-2`, un modo ha fatto 258 s e l'altro 12,7 s. Qui però c'erano altri lavori accesi. Su un server vuoto non è provato, e il piano fissa questa regola (§3 punto 6): per questo è MEDIO.
**Correzione.** Ciclo o impronte sbagliati eliminano il programma. Il tempo scaduto elimina solo quella coppia programma e modo. Va cambiata anche la regola 6 del piano, prima di misurare.

### 3. MEDIO. Le corse finali si sprecano su un programma già eliminato
**Prova A.** `full-pgo-20` bloccato in tutte le finali: escono cinque righe `RUN|final|full-pgo|...|wrong`, una dopo l'altra. La prima bastava a eliminarlo.
**Prova B.** Stessa prova con un limite di tempo sulla tappa: codice 124, quattro righe `RUN|final` e **nessuna** riga `NUMBER`, `NO_PROFILES` o `MISSING`, perché `choose report` sta dopo le corse.
**Sul server.** Cinque blocchi da 360 s fanno 30 minuti. Se le opzioni finiscono alla loro ora limite (250), alla tappa finale ne restano 33: la configurazione di riserva non ci sta. Se la corsa va veloce, il tempo invece c'è.
**Correzione.** Uscire dal giro alla prima corsa sbagliata, anche in `select_` e `options`. Far scrivere il resoconto da `on_machine.sh` anche quando la tappa finale è stata fermata.

### 4. BASSO. `LINES` è una variabile di bash
**Prova.** `bench.sh prepare` in un terminale di 40 righe: `$WORK/lines.txt` non esiste e nella cartella corrente nasce un file "40". Sul server non succede: con l'uscita su file la variabile resta giusta (provato).
**Correzione.** Cambiare nome, per esempio `LINES_FILE`.

### 5. BASSO. Memoria finita scritta come tempo scaduto
**Prova.** Programma finto ucciso con `kill -KILL` in meno di un secondo: esce `wrong|stopped after 360 s`. Il codice 137 è anche quello di una corsa uccisa per mancanza di memoria.
**Correzione.** Con 137 guardare quanto è durata la corsa, oppure scrivere "killed (137)".

### 6. BASSO. A 64 thread su c8a i due modi sono uguali
**Prova.** Verilator lascia stare i thread solo se le CPU permesse sono meno di quelle della macchina (`verilated_threads.cpp:153`). Rifatto il controllo qui: con 3 CPU su 4 dà "affinity already set", con 4 su 4 "Verilator assegna da solo". A 64 thread su 64 CPU `numactl` non toglie niente.
**Correzione.** Scriverlo nel piano §2, oppure saltare "fissato" quando le CPU sono tutte. Il numero non cambia.

### 7. BASSO. Un guasto all'inizio costa fino a circa 6 €
**Prova.** `setup` fallito chiama `end`, che lascia la macchina accesa. `launch.sh` dice di raccogliere dal minuto 120. Da 25 a 120 minuti su c8a sono 95 minuti: 7,79 € × 95/120 = 6,17 €. Resta sotto il tetto dichiarato.
**Correzione.** Far dire a `launch.sh` di lanciare la raccolta anche dopo circa 30 minuti: se la corsa è viva non tocca niente.

## Controlli fatti senza rilievi
- **Prove del kit:** `test_choose.py 60`, `test_bench.sh`, `test_fake_aws.py`, `test_machine.sh`: tutti i casi tengono.
- **Costo:** `cost.py` e `cost.awk` danno le stesse 9 righe, uguali alla tabella del piano. Listino AWS letto oggi: c7i 2,856, c8a 3,44864, c8i 2,99872 $ l'ora, 128 GiB ciascuna. Tornano.
- **Immagine:** `ami-0bc61800db4b2b4d5` è nell'elenco pubblico di Canonical.
- **Freni:** spegnimento a tempo e forzato prima di ogni scaricamento; allarme creato e riletto, se manca la macchina si termina; l'allarme si toglie solo a macchina sparita.
- **Profilo dei thread:** avevo il dubbio che un profilo buono desse comunque `PROFOUTOFDATE`. Sul 3×3 vero con 16 thread no: nessun avviso, nessun costo a zero. La corsa di prova era di soli 300 cicli e senza ottimizzazione; su lr10 con 28 thread non l'ho provato (pesante, da non fare adesso).
- **Confronto con Parendi:** la configurazione "articolo" ha `-Os` di serie e le opzioni del suo Makefile. La memoria della prova A4 aggiunge solo pochi contatori.
- **CPU scelte:** su una macchina finta da 32 core e 64 CPU, 28 thread danno 28 core diversi, 48 danno 32 core più 16 gemelli.
- **Memoria:** un clang su lr10 arriva a circa 0,8 GB; 64 insieme sono circa 51 GB su 128.
- **Segreti:** ricerca di chiavi e token nei file nuovi: niente. Il file della memoria A4, che il server scarica, è già nel ramo.
- **Correzioni al piano dopo i giri 01 e 02:** ci sono tutte nel testo. Quella sul "kit scrive che cosa ha saltato" nel codice non è completa (rilievo 1).
- **Prove allentate o spente** (`gate-integrity.md`): nessuna.

`Pre-Landing Review: 7 issues (1 critical, 6 informational)` nei termini di gstack. `Gate edits: none: sola lettura`.

NON PULITO
