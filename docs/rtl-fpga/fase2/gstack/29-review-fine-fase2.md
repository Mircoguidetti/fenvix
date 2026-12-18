# Revisione di fine fase 2 (17-18/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tutte le prove e tutti i guasti della fase 2 rifatti da capo (`lab/rtl-fpga/fase2/risultati/fine-fase2-prove.txt`);
  due review gstack `review` complete con `--all-specialists` su tutto il codice della fase 2 (dal commit `f6a56e7`);
  un revisore esterno nuovo sull'obiettivo della fase; le correzioni con le prove rifatte; i programmi di oggi contro
  Verilator fino alla fine del programma (`risultati/confronto-verilator-oggi.txt`); il 64 core a k 96 nel modello C++
  (`risultati/t8-64core-k96-cpp.txt`).
- NON verificato qui: la velocità sulle FPGA vere e t_x (fase 3a).

## Prove rifatte (MISURATO)
19 file di prove, tutti con uscita 0; 7 file di guasti, 357 guasti, tutti presi (`fine-fase2-prove.txt`).

## Review gstack 1: compilatore
Specialisti in linea (gli agenti non possono lanciare altri agenti): testing, maintainability, security, performance,
data-migration, api-contract, simplification, state-machines, reliability, cross-cutting, più i casi limite.
- 0 CRITICI, 0 ALTI.
- MEDIO: `test_compila_fpga` contava i circuiti uguali senza una soglia. Corretto: `uguali >= 0.9 * n` e, nei circuiti
  con catene, `u > 0 and mux > 0 and ns == 0`.
- BASSO: il riparto dei registri conta come liberati gli ingressi che sono anche uscite del chip (caso del revisore:
  stima 2.032, vero 3.219). Effetto solo giri in più, mai un programma sbagliato. Scritto in `REGISTRI.md` §6 punto 11,
  non corretto (*deciso da Claude, da rivedere*).
- BASSO: `FRA-FPGA.md` diceva che la FPGA 0 riceve solo gli ingressi che legge; il codice glieli manda tutti
  (`p == 0 or i in d.letti[p]`). Testo corretto.

## Review gstack 2: modello, motore, debug, numeri
- 0 CRITICI, 0 ALTI, 4 BASSI, tutti corretti:
  1. `corri.cpp` leggeva N con `atoi` (testo sbagliato = 0 Vcycle senza errore). Ora `strtol` con controllo, uscita 2;
     `test_corri` prova 4 valori sbagliati.
  2. `debug_b.py` non ricostruiva libfst quando cambiavano `fst_scrivi.cpp` o `lz4/lz4.h` (`debug_a` sì). Ora sì.
  3. `vl_rigioca.cpp` confrontava la rilettura solo per i fili stretti: ora tutte le larghezze, con esadecimale
     normalizzato. `test_debug_b`: TUTTE PASSATE.
  4. `soglia.awk` non si fermava quando mancava la riga `ops` di un chip (`soglia.py` sì). Ora si ferma; uscita su dati
     di oggi identica a `risultati/soglia.txt`.

## Revisore esterno (istanza nuova di Claude, solo file e domanda: "la fase 2 ha fatto quello che il piano promette?")
PULITO: 0 CRITICI, 0 ALTI.
- MEDIO: i programmi di oggi (VCPL 635, 1.232, 1.465) non erano confrontati con Verilator fino alla fine del programma
  (lo erano quelli del 16/12). Fatto: `risultati/confronto-verilator-oggi.txt`.
- BASSO: k 96 mai eseguito nel modello C++. Fatto: `risultati/t8-64core-k96-cpp.txt`, 300 Vcycle uguali all'interprete.
- BASSO: il 6,20 della voce B non ricalcolato. Fatto in `NUMERI.md`: non torna, vorrebbe t_x di circa 9,4 µs.
- BASSO: conti a mano in `NUMERI.md`. Già dichiarati lì.

## Revisore esterno sulle correzioni e sul rapporto (istanza nuova, solo file e domanda)
Giro 1: PULITO, 0 CRITICI, 0 ALTI. Ha rieseguito `test_corri`, `test_compila_fpga`, `test_debug_b` (tutte passate) e
`soglia.awk` con la riga `ops` di pico tolta (si ferma, uscita 1); numeri del rapporto ritrovati nei file citati.
- MEDIO: `RISULTATI-fase2.md` diceva "23 review full con tutti gli specialisti"; il registro non dichiara tutti gli
  specialisti nelle righe 69, 76, 82 e 86. Corretto: il rapporto nomina quelle righe (al giro 2 aggiunta la 52).
- BASSO: segnaposto nella riga 88 del registro. Corretto.
- Nota senza voto: `soglia.awk` scrive l'errore dopo le righe già stampate; esce comunque 1. Non cambiato.

Giro 2 (revisore nuovo sulle correzioni): PULITO, 0 CRITICI, 0 ALTI. Conti 42 / 15 / 23 / 4 rifatti e giusti.
- MEDIO: anche la riga 52 dice solo "review (full)": aggiunta (5 righe su 27).
- MEDIO: la riga 66 non ha un revisore esterno suo (rapporto 23: "outside_status: skipped"); il rapporto diceva che
  ogni riga l'aveva. Corretto: 41 su 42, con l'argomento rivisto nelle righe 70-71.
- BASSO: la riga 88 diceva ancora aperto il segnaposto; BASSO: nella colonna Durata c'era il nome di un file. Corretti.

Giro 3 (revisore nuovo): PULITO, 0 rilievi. Conti e righe 52, 69, 76, 82, 86 e 66 rifatti con awk e giusti. Due
note senza voto sul testo, sistemate ("3 BASSI (fatti)" ora "2 fatti, 1 già dichiarato"; riga 76 "non dichiara").
