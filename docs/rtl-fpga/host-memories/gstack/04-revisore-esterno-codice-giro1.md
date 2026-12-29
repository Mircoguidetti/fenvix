# Codice, giro 1: revisore esterno (28/12/2026)

Un'altra istanza di Claude (Codex non è installato), con solo i file e la domanda.

# Revisione esterna del codice: programma host, memorie da file e a pezzi (base cb017864, HEAD f131ec4b)

**Voti: CRITICO 0, ALTO 0, MEDIO 0, BASSO 4. Verdetto: PULITO.**

## Rilievi provati
1. **BASSO, due righe di `memories.txt` finiscono rosse anche con il codice giusto.**
   - `opening` (riga 4): rifatta sull'albero `--at HEAD --front --only 7`. Tutte le 14 prove dicono OK, poi `the opening proof FAILS: 19 wrong`, uscita 1. Sono 19 file senza riga in `paths.txt`; con lo stesso tipo di albero erano 19 anche alla partenza. Il 25 di `PIANO.md` §3 riga 7 vale solo per l'albero `--base`.
   - `lines 1/1` (ultima riga): `NOT CAUGHT program.c:750  rt->with_images = isa >= 100 -> isa > 100`, `1 wrong`, quindi uscita 1 (`owners_faults.py`, `return bool(...)`). Il cambio è equivalente: 100 è già rifiutato alla riga prima. Manca in `runtime-host/tests/known-faults.txt`.
   - Effetto: il colore del lavoro non distingue un errore vero; bisogna leggere le righe.
2. **BASSO, rimandi a file che non ci sono.** `PIANO.md:4` cita `../ISA.md`: `ls docs/rtl-fpga/ISA.md` dice "No such file"; il contratto è `docs/rtl-fpga/contratti/ISA.md`. `PIANO.md:9` e `host-v4/README.md:60` rimandano a `docs/rtl-fpga/host-memories/RISULTATI.md`, che non esiste in HEAD.
3. **BASSO, documento superato.** `docs/rtl-fpga/host-lane/RISULTATI.md:38`: "I formati 6, 104 e 105 restano rifiutati da `host-v4`". Adesso 104 e 105 si caricano.
4. **BASSO, testo d'errore.** Un programma 105 su una macchina senza corsia è rifiutato bene, ma il testo dice "isa 5: the machine has no lane" (`host-v4/src/image.c:47`; provato). Stessa frase "isa 5" in `runtime-host/src/program.c:813`.

## Che cosa ho provato a rompere
- **Accettati e rifiutati** (programma mio, `review1b-tmp/fuzz.py`, 1.568 casi): documenti 4, 5, 104, 105 con un campo cambiato in pezzi, immagini, `loadable`, `isa`, `derivati`, contro `modello_v4.py` e `modello_v5.py` con `images=True`. Unica differenza, 4 casi: `derivati` = {} in un programma `isa` 5 senza immagini, che il C rifiuta e Python accetta. Quel controllo non è toccato dal diff.
- **Corse su 4, 5, 6 e 8 FPGA** (`review1b-tmp/eight.py`): 80 sequenze, 128 programmi con immagini, pezzi, derivati, 0 errori. Le corse a caso del diff arrivano solo a 3 FPGA; da 4 a 8 il diff prova solo il caricamento.
- **Programmi di oggi.** isa 4: `same.py`, 1.560 programmi, 20.541.605 parole uguali nello stesso ordine. isa 5 (programma mio, `same5.py`): 1.356 casi, libreria vecchia contro nuova, stesse parole nello stesso ordine; cambia solo il testo del rifiuto di `isa` sconosciuti, 8 casi.
- **Prove del diff rifatte, tutte RIGHT:** `loader.py` (images, pieces, both), `filled.py` words, runs, runs5; cl e cl5 sulla CL intera con accessi persi (8 sequenze ognuna); `big.py`: `pair` a 300 cicli con 1 e 2 FPGA, `opening` a 100 cicli con 1 FPGA, 104 e 105; `--lie first` e `last` visti (su `pair`, 2 FPGA); `run_tests.py`; `host-lane/words.py` (ridotto); quattro righe `asan` corte.
- **Le prove vedono gli errori?** I 17 guasti nuovi: 17 visti. I 29 cambi sulle righe nuove di `program.c` e `state.c`: 28 visti, 1 equivalente (rilievo 1).

## Workflow
Parte solo con un push su `claude/project-thread-08j99f` che cambia `memories.txt`; `contents: read`, nessun segreto, `persist-credentials: false`, `ubuntu-24.04`, al più 4 macchine, tempo massimo messo. Il repo risulta pubblico. Nessun rilievo di sicurezza. Non l'ho fatto girare su GitHub.

## Piano
Coerente con il codice, a parte i rilievi 1 e 2.

## Non provato
Righe lunghe di `memories.txt` per intero, `pieces`, `pieces-faults`, `core` con ASan, tutti i guasti di prima, `opening` con 2 FPGA, F2 vera.

## Che cosa si è fatto dei rilievi
1. `opening`: la riga di `memories.sh` ora è verde se tutte le prove passano e la lista dei file è quella di partenza; `known-faults.txt` ha la riga che mancava. 2-4: come nel rapporto 03. Le sequenze su 4-8 FPGA sono entrate nelle prove (`filled.py runs8`).
