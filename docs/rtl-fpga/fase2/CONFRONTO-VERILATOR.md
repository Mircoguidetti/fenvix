# Piano T5: il modello C++ confrontato direttamente con Verilator sui 3 chip (16/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (lettura del codice, 16/12):** `fase1/banco/confronto.py` confronta un simulatore con l'interfaccia
  dell'interprete (`imposta`, `valuta`, `fronte`, `stato`) con due Verilator (`--x-assign 0` e `1`, regola P1),
  stretto sui bit uguali nei due; `fase1/prova_rocket.py` e `prova_pico.py` costruiscono FNX-IR, Verilator, banco e
  controlli di fine (programma di prova, firmware, nomi mai stretti dichiarati). Il modello C++ (`modello/veloce.py`)
  dà per ogni Vcycle uscite (prima del fronte) e stato dopo il fronte per nome, già confrontati così con l'interprete
  in `test_compila_fpga.py` e nelle prove lunghe di T4 e T7.
- **Verificato (MISURATO in fase 1, `fase1/risultati/`):** hash finali dell'interprete contro Verilator, sui bit
  stretti: Rocket piccolo (FIR `gen-tiny-prova2`, 24.000 cicli) `19924d6d90606a1a`; Rocket grande (`gen-default-prova2`,
  26.000) `931e949ea7e58ada`; PicoRV32 (621.533 cicli, fine del firmware) `32d346e3f6534847`. Tempi della fase 1:
  Verilator 28-51 s a compilare; PicoRV32 408 s di confronto con l'interprete.
- **Verificato (16/12):** i FIR della fase 1 ci sono (`/home/claude/strumenti/src-rocket/gen-tiny-prova2/` e
  `gen-default-prova2/`).
- **Fatto (MISURATO, 16/12, `fase2/risultati/confronto-verilator.txt`):** le 4 corse, tutte uguali a Verilator sui
  bit stretti a ogni ciclo, con lo **stesso hash finale della fase 1**: PicoRV32 621.533 cicli, firmware 'ok\n'
  (456 s); Rocket piccolo 24.000 cicli (759 s) e grande 26.000 (2.021 s), programma di prova giusto, nomi mai stretti
  tutti dichiarati; Rocket piccolo con F = 2, 24.000 cicli, stesso hash. Picco 121-436 MiB (più 152-476 MiB dei
  processi di firtool e Verilator). Guasti (`modello/test/test_confronto_verilator.py`): (a)-(e) tutti presi con
  nome e ciclo giusti; 30 istruzioni cambiate: 14 `Differenza`, 6 errori del modello, 10 nessuna differenza (soglia
  10). Dopo il giro 1 della review l'adattatore si ferma anche se una memoria ha meno voci del FNX-IR (`confronta`
  usa `zip`) o se un valore ha bit oltre la larghezza; guasti (g) e (h) presi; PicoRV32 e Rocket piccolo rifatti con
  i controlli nuovi, uguali e con lo stesso hash.

## 1. Cosa fa
Regola del piano (PROGETTO-fase2 T5): "sui 3 chip, una corsa del modello direttamente contro Verilator con il banco
della fase 1 (regola P1), come prova indipendente". Oggi il modello è confrontato solo con l'interprete, e
l'interprete con Verilator: se l'interprete sbagliasse in un modo che il compilatore copia (stessa lettura sbagliata
del FNX-IR), nessuna prova lo vedrebbe. Questo passo toglie l'interprete dal mezzo.

## 2. Le scelte
- **S1. Programma nuovo `fase2/modello/confronto_verilator.py`, il codice della fase 1 non cambia.** Importa da
  `fase1/` così com'è: `converti`, `nomi_firtool`, `banco/verilator.py`, `banco/confronto.py` (`confronta`),
  `prova_rocket.BancoReset`, `controllo_atteso`, il banco del PicoRV32. Cambiare `prova_rocket.py` toccherebbe prove
  chiuse e rifatte; un programma nuovo le lascia valide.
- **S2. Adattatore `ModelloComeInterprete`** con l'interfaccia dell'interprete sopra `veloce.Macchina`:
  `imposta(v)` tiene gli ingressi; `valuta()` scrive gli ingressi, fa un Vcycle, tiene il risultato e dà le uscite;
  `valuta()` si ferma se le uscite del modello non sono esattamente quelle del FNX-IR (copertura delle uscite: un'uscita
  persa finirebbe solo fra i mai stretti, e su PicoRV32 due uscite lo sono già) e se è chiamato due volte nello stesso
  ciclo (farebbe due Vcycle); `fronte()` controlla che `valuta()` sia stato chiamato in questo ciclo (se no errore: il
  Vcycle fa valuta e fronte insieme, e un ordine diverso darebbe un confronto falso); `stato()` dà registri non `interno` e memorie per nome
  dal risultato, e si ferma se un nome del FNX-IR manca nel modello (copertura, H5). Il modello non vede mai
  l'interprete: la sola verità è Verilator.
- **S3. Compilazione:** come le prove lunghe (`compila_fpga` con F = 1 di serie e regola di k; `--F` per provare
  anche più FPGA), programma scritto su file e riletto (`modello_rif.scrivi_file` / `Programma.da_file`), così si
  prova il formato che leggerà la FPGA.
- **S4. Corse:** Rocket piccolo 24.000 cicli e grande 26.000 con `--controllo` e l'elenco dei nomi mai stretti della
  fase 1; PicoRV32 fino alla fine del firmware ('ok\n', 621.533 cicli). In più Rocket piccolo con F = 2 (prova
  indipendente anche degli scambi fra FPGA). Esito per corsa: 0 differenze sui bit stretti, hash finale, controlli
  di fine, tempi. **Prova in più:** l'hash finale sui bit stretti deve essere uguale a quello della fase 1 (stesso
  FIR, stesse maschere di Verilator): se il modello e l'interprete hanno lo stesso stato, l'hash è lo stesso.
- **S5. Le prove delle prove (guasti):** un modello guasto deve fermare il confronto con una `confronto.Differenza`
  (o l'errore dell'adattatore dove detto) che nomina il nome e il ciclo giusti, su PicoRV32 con pochi cicli: (a) un
  bit di `reg_pc` cambiato al ciclo 299 (stretto dopo il reset: rifatto dal revisore esterno del giro 1, preso); (b)
  un bit di un'uscita stretta (`trap` o `mem_addr`, non `pcpi_insn` né `trace_data`, che sono mai strette) dopo il
  reset; (c) `fronte` senza `valuta` e `valuta` due volte (errore dell'adattatore); (d) un nome tolto dallo stato e
  (e) un'uscita tolta (errore di copertura dell'adattatore). Più guasti nel programma: istruzioni cambiate nel
  `Programma` **dopo** `da_file` e **prima** di `veloce.Macchina(p)` (che esporta il programma nel suo `__init__`),
  sostituendo la tupla `(ciclo, nome, val, testo)` in `p.core[fc]['prog']` con un campo (v, k, b, a) a cui si
  inverte il bit 0 (il file ha lo sha256 del binario: cambiarlo nel file si ferma al caricamento, MISURATO dai
  revisori del giro 1). Non ogni istruzione cambiata deve dare una differenza: una parte calcola logica che non
  arriva a un bit stretto in pochi cicli (revisore della correzione: su 30 parole a caso, 400 cicli, 14 `Differenza`,
  3 errori del modello, 13 nessuna differenza, MISURATO). Per questo la prova cambia 30 istruzioni non NOP (le NOP non
  hanno campi e non sono esportate) scelte con `random.Random(1)`, una per corsa da 400 cicli (con 150 cicli le
  differenze scendono a 9, MISURATO dal revisore), inverte il bit 0 del primo campo presente nell'ordine v, k, b, a, e
  chiede: almeno il 70% delle `Differenza` misurate nella prima corsa con Verilator (numero e seme scritti nella prova
  e nei risultati; la misura del revisore sull'hash di tutto lo stato dà 14, quindi la soglia sarà circa 10), ogni altra corsa finita senza differenze o con un errore
  del modello (mai un'eccezione d'altro tipo), e stampa i tre conteggi; un modello che ignorasse le istruzioni
  cambiate (per esempio uno che rilegge il file) darebbe 0 `Differenza` e fallirebbe.
- **S6. Memoria e tempo:** `ulimit -v 4000000` come sempre; il Rocket grande in fase 1 è stato dentro con
  l'interprete, il modello C++ occupa meno. Le corse lunghe girano una alla volta.

## 3. Prove (regola: nessuna prova senza un errore che prenderebbe)
1. `test_confronto_verilator.py`: i guasti di S5, tutti presi; senza guasti la corsa breve passa.
2. Le 4 corse di S4, risultati in `fase2/risultati/confronto-verilator.txt` con gli sha dei sorgenti.

## 4. Rischi e catena (tutte a 0 €)
- Un nome del FNX-IR che il modello non ha (registri tolti dalla legalizzazione): S2 si ferma; B: prendere il nome
  dalla mappa dei nomi della legalizzazione (`W.stato`); C: dichiararlo con il motivo, come i mai stretti.
- Un bit stretto diverso: è un errore vero del compilatore o del modello (l'interprete lo ha già dato uguale) o
  dell'interprete; si cerca con la corsa breve e si corregge; fermarsi non è un'opzione.
- FIR della fase 1 mancanti: si rifanno con `fase1/rocket/` (circa 10 min, come in fase 1).

## 5. Stima (da senior, STIMATO)
Programma e adattatore 1 h; guasti 0,5 h; 4 corse lunghe 1 h di macchina (Verilator 30-50 s a compilare, confronto
limitato da Verilator e dalla mappa dei nomi); revisioni 1,5 h. In tutto circa 4 h, dentro le 6 h della riga
"Confronto sui 3 chip + Rocket a 64 core" del progetto (il 64 core è T6).
