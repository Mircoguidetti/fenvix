# Revisione indipendente del lavoro UVM (23/12/2026, sera)

Ramo `claude/agenti` a 86e3ac6a, più gli aggiornamenti del thread UVM fino alle 21:54 UTC. Sola lettura: niente scritto sul ramo, niente al thread UVM. `RIS` = `lab/rtl-fpga/g1-g2/RISULTATI.md`.

## Verdetto

**No, non del tutto: il guscio funziona e le regole sono seguite, ma il lavoro gira da più di sei ore su macro, header e unità di tempo, con un metodo che prova a prevedere ogni caso, e G3 non è cominciato.**

## Fatti a favore

- **Il nucleo regge.** `nomi.cpp` e `guscio_comune.cpp` non cambiano dal commit d676fbc1 (22/12, 12:08). Lo dicono anche i due revisori da capo (RIS r. 686).
- **PicoRV32 va.** Un altro lavoro, cocotb K1, ha usato il guscio a tre commit: 23 prove su 23, stessi valori del chip su 13 uscite su 18 (`cocotb-k1/RISULTATI.md`). Le altre 5 sono G3.
- **Riaprire dopo il giro 22 è stato giusto.** La revisione da capo ha trovato un errore grave su una forma comune: una macro definita in un file e usata in un altro (chip 42, guscio 41, nessun avviso; rapporto 45, R1).
- **Le regole sono rispettate.** Metodo cambiato ai giri 20, 23, 25 e 26. Con l'ALTO del giro 27, G1-G2 non si può chiudere.

## Fatti contro

- **Tempo.** Stima 11-17 h (PIANO-v4 r. 626). Al giro 22 erano 24 h 15 min (RIS, "Tempo"). Dalla "chiusura" delle 15:45 sono passate altre 6 h, circa una a giro.
- **Sempre lo stesso punto.** Dal giro 18 in poi i difetti ALTI e MEDI del codice riguardano tutti macro, header e unità di tempo (RIS r. 682-690). `genera.py` è passato da 939 a 1.400 righe fra il giro 22 e il 26; il programma di PicoRV32 è rimasto identico (RIS r. 378).
- **Il metodo non chiude la classe.** Cambiato al giro 25, falso al 26; cambiato al 26, ALTO al 27 (DICHIARATO dal thread, il rapporto non è ancora sul ramo).
- **Un solo chip vero.** Oltre a PicoRV32, i chip di `chip/` sono scritti da noi.
- **I chip veri provati si fermano prima, e non per le macro** (MISURATO): `serv_rf_top` e `darkriscv` nel convertitore (fili assegnati a pezzi, Q1, già noto al traduttore), `riscv_core` nel convertitore (Q2e-ter), `serv_state` perché 21 uscite su 23 sono G3. Ho saltato apposta il passo delle macro.
- **Molte forme inseguite sono rare.** In 10 progetti pubblici (1.278 file, senza le cartelle `vendor`): 28 `ifdef` dentro un `define`, tutti con un nome normale; nomi incollati, presi da un parametro o da un'altra macro: 0. Dieci progetti non sono i clienti.
- **Che cosa aspetta.** G3 (10-15 h, "la parte dove si sbaglia in silenzio", PIANO-v4 r. 627), G4, U3-U5b, pacchetti UVM, cocotb K2.

## La soluzione, provata in piccolo

Invece di prevedere quali macro cambiano il chip, si controlla la costruzione vera del banco: si passa dal preprocessore di Verilator con i file e le opzioni di quel banco, e si confronta il testo del chip con quello usato per fare il guscio. Se è diverso, ci si ferma. Il testo di confronto esiste già (`chip-TOP.e.v`), e il thread stesso scrive che "il passo dopo è leggere direttamente il file di opzioni del banco" (RIS r. 489).

Prova (`build_check.py`, usa e getta): 27 casi presi dalle prove del thread, 27 giusti. Sono 21 sul chip che cambia o no, 1 sull'header diverso trovato con `-I` (oggi un limite dichiarato), 5 sulle macro che il chip lascia al banco. In uno dei 5 avevo scritto io l'esito atteso sbagliato, e l'ho corretto dopo aver letto il chip. Copre tutte le forme di macro dei giri 18-26 che ho provato, senza regole per ogni forma.

Limiti: vale se il banco si costruisce con Verilator; per i simulatori a pagamento restano i controlli dentro il guscio. Non sostituisce le sonde sul tempo. I casi del giro 27 non sono sul ramo e non li ho provati. Il guscio vero nella parte "banco" è sostituito da un modulo vuoto.

## Che cosa farei

1. Non fermare il thread adesso: finisce le prove del giro 27.
2. Prima del giro 28, mettere il controllo sulla costruzione vera e fare il giro su quello, non su altre forme di macro.
3. Poi G3 subito, e in G4 almeno un chip vero in più.

## Controlli

- **Revisore esterno** (un'altra istanza di Claude, con solo i file e la domanda): stesso verdetto, "non del tutto". Ho rifatto le sue prove sui chip veri: confermate. Corretto un suo dato: il passo delle macro su `serv_state.v` finisce, in 14 s su 4 core. Lui avrebbe fatto prima il giro 28 e cambiato metodo solo dopo.
- **gstack 1.114.0.0**, `plan-eng-review`: applicata solo la parte "Scope Challenge", a mano e in sola lettura. Rilievo: si ricostruisce ciò che si può misurare direttamente. Non ho fatto le altre sezioni né la domanda interattiva.

## Non verificato

- Rocket nel generatore: non sono riuscito a costruirlo (Maven risponde 429, due tentativi). In `g1-g2` non risulta mai provato.
- I rapporti del giro 27 e `rifai_g12.sh`, che non ho rilanciato.
