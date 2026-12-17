# Piano T10: prova gratis del debug, alternativa A (17/12/2026, corretto dopo la plan-eng-review)

Piano da far passare da gstack `plan-eng-review` e dal revisore esterno prima del codice. Base: `PROGETTO-fase2.md`
§T10 e `debug-e-luce/memo-debug-v4.md` §3-4 (alternativa A, raccomandata, "deciso da Claude, da rivedere").

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (lettura del codice, 17/12):**
  - il modello C++ (`fase2/modello/veloce.py`, `Macchina._vcycle`) dà a ogni ciclo tutti i registri del programma
    (`p.registri`, anche quelli `interno`), le uscite e le memorie per nome FNX-IR; l'adattatore
    `ModelloComeInterprete` (`fase2/modello/confronto_verilator.py`) dà l'interfaccia del banco;
  - l'interprete della fase 1 (`fase1/fnxir/interprete.py`) tiene lo stato in `R` (registri per id FNX-IR, anche gli
    `interno`) e `M` (memorie per id): per ripartire da una fotografia basta riempirli (codice nuovo nella fase 2, la
    fase 1 non si tocca);
  - i banchi della fase 1 (`banco_pico.BancoPico`, `prova_rocket.BancoReset`) danno gli ingressi ciclo per ciclo con
    `ingressi(k)`, `osserva(k, uscite)`; il PicoRV32 ha un banco reattivo (gli ingressi dipendono dalle uscite);
  - la mappa dei nomi FNX-IR -> Verilator esiste (`fase1/banco/confronto.py`, classe `Mappa`, con `nomi_firtool` per
    i Rocket): si riusa per i nomi delle forme d'onda;
  - Verilator 5.054 qui ha lo scrittore FST suo (`include/fstcpp/`, `verilated_fst_c.h`) ma **nessun lettore FST**;
    `fstapi.c` di GTKWave non c'è sulla macchina (`find / -name fstapi.c`: nessun risultato).
- **Verificato (MISURATO dal revisore della plan-eng-review, `gstack/22-plan-eng-review-debug-a.md`, prove in
  `/tmp/rev_t10/`):**
  - lo scrittore FST di Verilator **non compila così com'è**: manca `lz4.h` (c'è solo la libreria `liblz4.so.1`, senza
    intestazione); con un `lz4.h` nostro di 3 righe (le dichiarazioni delle funzioni usate) e il collegamento a
    `/lib/x86_64-linux-gnu/liblz4.so.1` compila e gira. Lo scrittore resta non modificato: si aggiunge solo
    l'intestazione mancante, fuori dai suoi file;
  - l'istante "prima del fronte" è lo stesso nell'interprete e in un `main` Verilator con traccia (PicoRV32, 20 cicli,
    2.688 valori, 0 diversi; traccia spostata di un ciclo: 22 diversi);
  - con `--trace --trace-max-array 100000 --trace-max-width 0 --trace-underscore` la VCD del Rocket piccolo ha 702/702
    registri e 41/41 memorie con i nomi della `Mappa` e le stesse larghezze; senza `--trace-max-width 0` 5 memorie non
    hanno voci, senza `--trace-underscore` manca `core._r`;
  - con F = 1 il programma del modello ha tutti i registri, anche gli `interno` (`legalizza.py:444-446`); i registri
    delle letture anticipate esistono solo con F > 1; riempire `R` e `M` dell'interprete ridà uscite e stato uguali;
  - il PicoRV32 ha 0 registri `interno` (142 registri); il Rocket piccolo 17, di cui 12 valgono 0 al ciclo 8.976.
- **NON verificato:** che GTKWave apra le nostre FST (GTKWave non c'è); quanti nomi di fili combinatori CIRCT conserva
  (fuori da questo passo, vedi §5). La dimensione delle forme d'onda del Rocket grande ora è MISURATA (`risultati/debug-a.txt`: VCD
  nostra 2.073.458 byte, FST 102.497, VCD di Verilator 3.235.010 e 4.199.629).

## 1. Cosa prova (e cosa no)
Prova che **fotografia + ricalcolo nell'interprete** danno le stesse forme d'onda di Verilator negli ultimi 1.024 cicli
prima del ciclo N, per registri, memorie e porte di primo livello, con i nomi di Verilator. Non prova (memo §4): il
determinismo del banco vero, il tempo di scarico dalla FPGA (fase 3), le 8 FPGA (fase 4), i testbench DPI (fase 5).

## 2. Come
Chip: PicoRV32 (N = 12.000, dentro il firmware), Rocket piccolo (N = 10.000, dentro il programma di prova), poi Rocket
grande (N = 10.000) se la prima coppia passa. Finestra W = 1.024 cicli, F = 1.
1. **Corsa del modello C++** (programma compilato come in T5) col banco della fase 1 per N cicli. Al ciclo N − W
   si salva la **fotografia** dello stato che **entra** nel ciclo N − W (dopo il fronte del ciclo N − W − 1, cioè lo
   stato restituito dal Vcycle N − W − 1: rilievo 7): tutti i registri del programma (anche `interno`) e tutte le
   memorie, per nome FNX-IR. Dal ciclo N − W a N si registrano ingressi e uscite di ogni ciclo e lo stato finale.
2. **Ripartenza dell'interprete** (`fase2/debug/ripartenza.py`): un `Interprete` nuovo sullo stesso FNX-IR, con `R` e
   `M` riempiti dalla fotografia per nome; ogni nome del FNX-IR deve esserci (copertura, H5), niente valori oltre la
   larghezza. Si rigiocano i W cicli con gli **ingressi registrati** (non col banco: è quello che farà il motore vero,
   che registra gli ingressi esterni). Controlli: uscite di ogni ciclo uguali a quelle registrate dal modello; stato
   al ciclo N uguale a quello del modello.
3. **Forme d'onda** (`fase2/debug/onde.py`): un punto per ciclo, preso **prima del fronte** (ingressi del ciclo k,
   uscite del ciclo k, registri e memorie entrati nel ciclo k): ogni registro non `interno`, ogni memoria (una voce
   per indice) e ogni porta di primo livello, col nome di Verilator dato dalla `Mappa` della fase 1. Due file dallo
   stesso giro sugli stessi valori:
   - **VCD** (testo, scrittore nostro): serve al confronto;
   - **FST** scritta con lo scrittore FST di Verilator (`fstcpp` non modificato, più il nostro `lz4.h`, in una
     piccola libreria C++ chiamata da Python): è il formato per il cliente. Non c'è un lettore FST qui: la FST si
     scrive dagli stessi valori della VCD e non si rilegge (limite scritto nel risultato). Rilievo 5 (MEDIO, scritto
     con il motivo): un lettore (`pywellen` 0.25.7, ruota binaria) si potrebbe installare, ma in questa sessione non
     si aggiungono pacchetti nuovi; resta la catena D.
4. **Riferimento Verilator:** un `main` nostro (`fase2/debug/vl_traccia.cpp`, come `numeri/vl_misura.cpp`: Verilator
   non si tocca) con il banco in C++ (PicoRV32) o il solo reset (Rocket), compilato con `--trace
   --trace-max-array 100000 --trace-max-width 0 --trace-underscore` (rilievo 2); la traccia si apre al ciclo N − W e prende un punto
   per ciclo nello stesso istante (dopo la `eval` con clock basso e ingressi del ciclo, prima del fronte). Due modelli
   per la regola P1: `--x-assign 0 --x-initial 0` e `--x-assign 1 --x-initial unique` con valori iniziali a 1, come
   `fase1/banco/verilator.py`.
5. **Confronto** (`fase2/debug/confronta_onde.py`): lettore VCD nostro (solo le parti che usa Verilator: `$scope`,
   `$var`, `#tempo`, valori binari e scalari); per ogni nome della nostra VCD e ogni ciclo, i bit **stretti** (uguali
   nei due Verilator) devono essere uguali ai nostri. Copertura: ogni nome della nostra VCD deve esserci in quella di
   Verilator con la stessa larghezza, e ogni registro non `interno`, memoria e porta del FNX-IR deve esserci nella
   nostra (H5). Si scrivono segnali, bit-ciclo stretti, bit-ciclo X, differenze (attese 0). Nomi **mai stretti** (rilievo 6
   della plan-eng-review; regola corretta dopo il revisore esterno, giro 1): si contano **per nome FNX-IR** (una
   memoria è mai stretta se tutte le sue voci sono X in tutti i cicli della finestra; una voce sola sempre X non conta,
   ma i suoi bit-ciclo X si contano). L'elenco della fase 1 vale per 24.000 cicli e non per una finestra corta (il
   revisore ha misurato sul Rocket piccolo, cicli 8.976-9.999, 7 nomi sempre X non dichiarati, per esempio
   `dcache/pstore2_addr`; sul PicoRV32 la voce `cpuregs[0]` è sempre X, ma per la regola sopra conta solo nei bit-ciclo
   X). Regola di arresto (non circolare, revisore giro 2): un nome mai stretto è accettato solo se (a) è
   nell'elenco della fase 1, oppure (b) in tutti i cicli della finestra vale il suo valore iniziale in **tutti e due** i
   Verilator (0 nel modello `--x-initial 0`, tutti 1 nel modello `--x-initial unique` con valori iniziali a 1): cioè
   non è mai stato scritto dall'inizio della corsa, o è stato scritto solo con valori X (per esempio `pcpi_insn <= 'bx`
   in `picorv32.v`), ed è per questo che resta X. Un nome che non soddisfa (a) né (b)
   ferma la prova. Il risultato scrive i nomi accettati con la regola usata, quanti sono e la quota di bit-ciclo
   stretti sul totale.

## 3. Prove (nessuna prova senza un errore che prenderebbe)
1. Guasto "fotografia sbagliata": fotografia del ciclo N − W − 1 al posto di N − W → il controllo del punto 2 o il
   confronto deve fermarsi.
2. Guasto "registro `interno` sbagliato", sul **Rocket piccolo** (il PicoRV32 non ne ha, rilievo 4): si invertono i
   bit di `icache_tag_array_rw6946_ind_d0` nella fotografia (N = 10.000). Il revisore esterno (giro 2) ha misurato
   che questo guasto cambia solo registri non `interno` nei cicli 1-8 della finestra e poi svanisce: uscite e stato a
   N restano uguali, quindi i controlli del punto 2 **non** lo vedono; lo vede solo il confronto delle onde con
   Verilator (punto 5), che in questa prova è acceso. Limite scritto: sul motore vero, senza Verilator, un guasto che
   svanisce nella finestra non si vede dal controllo di stato. Un `interno` (`icache_data_arrays_1_rw6986_ind_d0`)
   non cambia niente nella finestra e non si può usare.
3. Guasto "ingresso registrato cambiato" (PicoRV32, N = 12.000): `mem_rdata` cambiato al ciclo **11.497**, fissato
   nel test (il primo con `mem_ready = 1` nella seconda metà della finestra; il revisore giro 2 ha misurato uscite
   diverse dal ciclo 11.510 e stato finale diverso). In un ciclo con `mem_ready = 0` il cambio non tocca il chip e
   lo vede solo il confronto della porta `mem_rdata` con Verilator; 9 dei 76 cicli con `mem_ready = 1` della seconda
   metà non cambiano uscite né stato: per questo il ciclo è fissato; deve fermarsi.
4. Guasto "scrittore che perde un segnale": la copertura deve fermarsi.
5. Guasto "VCD di Verilator spostata di un ciclo": il confronto deve fermarsi (prova che i tempi sono allineati).
6. Le prove 1, 3, 4, 5 (e la prova della porta invertita aggiunta dopo la review del codice, §12) sono in `fase2/debug/test/test_debug_a.py` e girano sul PicoRV32 (svelto), la 2 sul Rocket
   piccolo; i chip veri nel risultato
   `fase2/risultati/debug-a.txt`.

## 4. Rischi e catena (tutte a 0 €)
- Verilator con `--trace` e una memoria grande (Rocket grande, 8.192 voci da 64 bit) dà VCD da centinaia di MB per
  1.024 cicli: B si traccia solo dal cambio (VCD scrive solo i valori che cambiano, quindi probabilmente basta); C le
  memorie si confrontano solo a N − W e a N (stato), non a ogni ciclo.
- Nomi delle memorie nella traccia diversi da quelli VPI della `Mappa`: si leggono dalla VCD di Verilator e si scrive
  la regola; se non torna, la memoria si confronta per stato (catena C).
- Lettore FST assente: la FST è scritta ma non letta (sopra). Se serve una prova sulla FST, D: la libreria FST di
  GTKWave usata così com'è, ma va scaricata (pacchetto nuovo: chiede il sì prima).

## 5. Fuori da questo passo
Nomi dei fili combinatori (contratto FNX-IR nuovo, 1,5 g nel memo): la prima versione dà registri, memorie e porte,
come scritto in `PROGETTO-fase2.md` §T10. Alternativa B (fotografie periodiche): piano a parte dopo questo.

## 6. Stima (da senior, STIMATO)
`vl_traccia.cpp` e compilazione con le due opzioni X: 1 h (c'è già `vl_misura.cpp`); fotografia, ripartenza e
rigioco con controlli: 1,5 h; VCD nostra e libreria FST: 1,5 h; lettore VCD e confronto con P1 e copertura: 1,5 h;
prove dei guasti: 1 h; corse su 3 chip e correzioni: 1,5 h; revisioni: 2 h. Circa 10 h, come la riga del progetto.

## 7. Correzioni dopo la plan-eng-review (giro 1: 1 ALTO, 5 MEDIO, 1 BASSO)
1. ALTO, corretto: FST, manca `lz4.h` → intestazione nostra, scrittore non modificato (§2 punto 3, "Verificato").
2. MEDIO, corretto: opzioni di traccia complete (§2 punto 4).
3. MEDIO, corretto: guasto dell'ingresso in un ciclo con `mem_ready = 1` (§3 prova 3).
4. MEDIO, corretto: guasto dell'`interno` sul Rocket piccolo, bit invertiti (§3 prova 2).
5. MEDIO, scritto con il motivo: la FST non si rilegge; nessun pacchetto nuovo in questa sessione (§2 punto 3).
6. MEDIO, corretto: nomi mai stretti fermano la prova se non dichiarati (§2 punto 5).

## 8. Revisore esterno, giro 1: NON PULITO (1 ALTO)
1. ALTO, corretto: l'elenco dei mai stretti della fase 1 non vale per una finestra di 1.024 cicli (7 nomi in più sul
   Rocket piccolo, `cpuregs[0]` sul PicoRV32, prova in `/tmp/rev_t10b/`) e il piano non diceva se si conta per voce o
   per memoria → elenco per finestra dai soli Verilator, con motivo, conto per nome FNX-IR (§2 punto 5).
7. BASSO, corretto: istante della fotografia scritto senza ambiguità (§2 punto 1).

## 9. Revisore esterno, giro 2: NON PULITO (1 ALTO, 1 MEDIO, 2 BASSO), corretti
1. ALTO: il guasto dell'`interno` svanisce e i controlli di stato non lo vedono → registro fissato fra quelli presi,
   confronto con Verilator acceso, limite del motore vero scritto (§3 prova 2).
2. MEDIO: regola dei mai stretti circolare → criterio (a)/(b) verificabile sui dati dei due Verilator (§2 punto 5).
3. BASSO: esempio di `cpuregs[0]` in contraddizione con la regola → riscritto.
4. BASSO: frase sul ciclo con `mem_ready = 0` e ciclo del guasto non fissato → corretti (§3 prova 3).

## 10. Revisore esterno, giro 3: PULITO (1 BASSO, corretto)
Il revisore ha provato la regola (b) sui due chip (Rocket piccolo: 163 nomi mai stretti nella finestra, tutti passano;
PicoRV32: 11 registri con la (b), 2 porte con la (a)) e le prove 1 e 2. BASSO: la (b) vale anche per un registro
scritto con X → frase corretta (§2 punto 5); la correzione si rilegge insieme al codice, nella review del codice.

## 11. Risultati (MISURATO, 17/12/2026, `lab/rtl-fpga/fase2/risultati/debug-a.txt`)
Codice: `lab/rtl-fpga/fase2/debug/` (`debug_a.py`, `vl_traccia.cpp`, `fst_scrivi.cpp`, `lz4/lz4.h`,
`test/test_debug_a.py`). Finestra di 1.024 cicli che finisce all'ultimo ciclo della corsa; fotografia dello stato che
entra nel primo ciclo della finestra, presa dal modello C++, rigiocata nell'interprete della fase 1.

| chip | cicli | segnali nella VCD (nomi FNX-IR) | bit-ciclo stretti | valori diversi | mai stretti (a) / (b) | tempo |
|---|---|---|---|---|---|---|
| PicoRV32 | 12.000 | 192 (161) | 2.226.809 (89,53%) | 0 | 2 / 0 | 103 s |
| Rocket piccolo | 10.000 | 6.555 (745) | 8.579.072 (3,98%) | 0 | 156 / 7 | 212 s |
| Rocket grande | 10.000 | 13.275 (1.987) | 19.344.384 (2,18%) | 0 | 558 / 155 | 431 s |

- Su tutti e tre i chip: le uscite del rigioco sono uguali al modello ciclo per ciclo, lo stato finale è uguale, la
  VCD nostra ha tutti i nomi del FNX-IR (copertura), e su ogni bit stretto il valore è uguale a quello dei due Verilator.
- FST scritta con lo scrittore di Verilator non modificato, unità di tempo 1 ns come la VCD (12.787 / 45.482 / 102.497 byte); non riletta (nessun
  lettore FST qui, §7 punto 5).
- Le percentuali di bit stretti sono basse sui Rocket perché la maggior parte dei bit dipende dal valore iniziale
  casuale (X): con due Verilator a valori iniziali diversi quei bit si escludono, come dice la regola P1 (§2 punto 5).
  Il confronto sui bit stretti resta di 8,6 e 19,3 milioni di bit-ciclo.
- Prove dei guasti (§3): tutte e 6 fermate (la 6 aggiunta dopo la review del codice, §12).
  1. fotografia sbagliata: uscite diverse al ciclo 10.976 (`pcpi_rs1`);
  2. `interno` del Rocket piccolo (`icache_tag_array_rw6946_ind_d0`, bit invertiti): 25 valori diversi su bit
     stretti, visti solo dal confronto con Verilator, come previsto dal piano;
  3. ingresso `mem_rdata` invertito al ciclo 11.497: uscite diverse al ciclo 11.510;
  4. nome tolto dalla VCD (`reg_pc`): fermata dalla copertura;
  5. VCD spostata di un ciclo: 11.127 valori diversi su bit stretti (11.594 prima di togliere i nomi doppi);
  6. porta `trap` scritta con i bit invertiti: 1.024 valori diversi su bit stretti (prima della correzione passava).
- Sul Rocket grande la regola (b) accetta 155 nomi (valore iniziale in entrambi i Verilator per tutta la finestra):
  restano al valore iniziale per tutti i 1.024 cicli; ogni nome (anche quelli della regola (a)) è scritto per intero nel file dei risultati.
- **NON verificato da queste corse:** che GTKWave apra la FST; la velocità del rigioco sulla FPGA (qui gira
  l'interprete in Python, il tempo in tabella non è un numero del prodotto).

## 12. Review del codice, giro 1 (gstack `review` full, specialisti A e B, più revisore esterno)
Esito: specialista A PULITO (1 MEDIO, 4 BASSO); specialista B NON PULITO (2 ALTO, 1 MEDIO, 4 BASSO); revisore esterno
PULITO (2 MEDIO, 2 BASSO). Stessi rilievi visti da più revisori contati una volta:
1. ALTO (B; MEDIO per l'esterno), corretto: sul PicoRV32 8 porte `output reg` hanno lo stesso nome Verilator del loro
   registro; la VCD aveva 8 nomi doppi e il lettore ne confrontava una copia sola (il revisore esterno ha mostrato che
   una porta invertita passava). Ora si scrive una voce per nome; il registro gemello si controlla uguale alla porta a
   ogni ciclo; il lettore VCD si ferma se un nome compare due volte con codici diversi (nella nostra VCD ogni voce ha un codice suo); prova 6 nuova (porta invertita). Numeri del
   PicoRV32 rifatti: 192 segnali, 2.226.809 bit-ciclo stretti (prima 200 e 2.301.561, con 74.752 contati due volte).
2. ALTO (B; MEDIO per A e l'esterno), corretto: il file dei risultati scriveva solo 8 nomi mai stretti per regola;
   ora li scrive tutti.
3. MEDIO/BASSO, corretto: la FST aveva unità di tempo 1 s (`setTimecale(0)`), ora 1 ns come la VCD.
4. BASSO, corretto: la prova 2 ora controlla che il guasto `interno` sia visto solo dal confronto con Verilator.
5. BASSO, corretto: `libfst.so` si ricompila se `fst_scrivi.cpp` o `lz4.h` sono più nuovi.
6. BASSO, corretto: `--w` < 1 o N ≤ W + 1 dà un errore chiaro.
7. BASSO, corretto: in `vl_traccia.cpp` il controllo dell'indirizzo `a + 4` traboccava a 32 bit; ora in 64 bit.
8. BASSO, scritto: il piano (§2) nomina `ripartenza.py`, `onde.py`, `confronta_onde.py`; il codice è tutto in
   `debug_a.py` (il commento di `fst_scrivi.cpp` è corretto). Il §2 resta com'era approvato.
9. Nota: la frase della regola (b) corretta al giro 3 del piano (§2 punto 5, "o è stato scritto solo con valori X") era da rileggere con il codice: nessuno dei tre revisori ha rilievi su di essa.
Le correzioni ripassano da una review nuova (giro 2).

## 13. Review del codice, giro 2: PULITO
gstack `review` full (tutti gli specialisti, applicati da un solo agente: lo strumento per lanciare sotto-agenti non
c'era) PULITO, 2 BASSO; revisore esterno nuovo PULITO, 2 BASSO (con 4 guasti suoi di un bit in un ciclo, tutti presi
tranne `cpuregs[0]`, che è X). BASSO corretti: controllo di `--w` anche con la N di serie; prova 6 scritta nel §3 e
nel test; dimensione delle onde del Rocket grande spostata fra i dati misurati; frase del lettore VCD precisata.
