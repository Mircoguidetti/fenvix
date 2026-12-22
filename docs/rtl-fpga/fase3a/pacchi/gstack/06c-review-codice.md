# Opzione pacchi: revisione delle correzioni del giro 1 sul codice (revisore indipendente, 22/12/2026)

Diff rivisto: `git diff 68811497 86703d33 -- lab/rtl-fpga/fase3a/pacchi lab/rtl-fpga/fase3a/risultati/pacchi
docs/rtl-fpga/fase3a/pacchi/RISULTATI-PACCHI.md` (5 file, +48 −11). Rilievi del giro 1 letti in `gstack/04b-*` e
`gstack/04c-*`. Non ho letto `gstack/05-correzioni-codice-giro1.md`, come chiesto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito qui; programmi in `/tmp/rev06c.BCux/s/`, fuori dal repo):**
  - `prova_pacchi.py 1000`: `PROVA PACCHI: OK`, esito 0, 714 s (in parallelo con i mutanti). L'uscita è identica,
    riga per riga, a `risultati/pacchi/prova-pacchi.txt` (`diff`: vuoto).
  - `mutanti_pacchi.py 150`: 13 su 13 presi, esito 0, 531 s. L'uscita è identica a `risultati/pacchi/mutanti-pacchi.txt`
    (`diff`: vuoto). Il mutante nuovo "niente impacchettato" è preso: `Sbagliato: caso R1: impacchettati []`.
  - `api.py`: `pacchi` come terzo o quarto argomento posizionale dà `TypeError`; i nomi riservati con F 1, 2 e 3,
    come registro e come memoria (sotto, punti corretti 2 e 3).
  - `senza_prefisso.py`: con il controllo del prefisso `anticipa/` tolto (solo in memoria), `casi_apposta` si
    ferma con `ValueError`, quindi la prova vede se il controllo manca.
  - `vuoti.py`: conta i circuiti della prova 3 senza nessun registro nuovo (rilievo M1).
  - `mut_nuovi.py`: due mutanti miei, A e B, provati sia con `prova_pacchi.main` sia con `mutanti_pacchi.tutta`
    (rilievi M1 e B1).
  - Nel 64 core (`/tmp/a2/c64/rocket.fnx`) `grep -c 'anticipa/'` e `grep -c 'count_pacco'` danno 0 tutti e due.
  - Nel repo nessuno chiama `compila_fpga_pacchi` con argomenti posizionali dopo F (`grep`).
  - `picco_mib 8160` in `c64-k96.txt`: 8.160 MiB sono 7,97 GiB, quindi "8,0 GiB" è giusto.
- **NON verificato:**
  - `prova_c64.py` non l'ho rifatto, come chiesto;
  - `a2/prova_impacchetta.py`, `a2/prova_misura.py` e `a2/prova_controllo.sh` non li ho rifatti: il diff non tocca
    `a2/`;
  - chip veri diversi dal 64 core.

## Skill gstack

`review` in modalità full review con `--all-specialists`, eseguita dalla skill in un contesto separato. Ha dato
2 rilievi, segnati "important": il controllo nuovo della prova 3 è solo sui totali, mentre il documento dice "per
circuito"; e quel controllo non è dentro `mutanti_pacchi.tutta`. Li ho verificati tutti e due con i comandi sotto
(M1 e B1). La skill non lancia un altro revisore esterno: **questo rapporto è la seconda opinione indipendente
chiesta dal chiamante**. Ho ricevuto solo i file e la domanda.

## Risposte alle domande

1. **`pacchi` si dà solo per nome: sì.** `compila_fpga_pacchi(f, 2, True, ...)`, `(f, 2, 1, ...)` e
   `(f, 2, True, 3, ...)` danno `TypeError: compila_fpga_pacchi() takes 2 positional arguments but 3 were given`
   (con 4: "but 4 were given").
2. **Un registro `anticipa/...` con F > 1 si ferma con `ErrorePacchi`: sì.** Vedi il punto corretto 2.
3. **La prova chiede che l'opzione impacchetti davvero: sì, ma solo sui totali** (M1). Il caso R1 chiede che
   `x/tl2axi4/count_1` sia impacchettato. `main` chiede che i registri nuovi in tutto siano almeno quanti i circuiti
   compilati e che almeno un bus sia diviso. Il documento invece dice "per circuito".
4. **Il mutante nuovo è preso: sì.** Lo prende il caso R1. Il controllo sui totali di `main` invece nessun mutante
   lo prova (B1).
5. **Le uscite salvate corrispondono al documento: sì.** Tutti e due i file sono identici alle mie uscite.
   1.000, 4.503, 994, 265, 4 divisioni e 13 su 13 sono quelli del documento.

## Rilievi

### Confermati (errori provati)

**M1 — MEDIO. "Almeno un registro nuovo per circuito" è falso: la prova controlla solo il totale.** Lo dice
`RISULTATI-PACCHI.md` r. 22-23. Il codice (`prova_pacchi.py` r. 374) chiede invece
`conti['pacchi'] >= conti['compilati']` e `conti['bus_divisi'] > 0`, cioè sui totali.

- Un controllo per circuito non passerebbe nemmeno oggi:

  ```
  $ python -I /tmp/rev06c.BCux/s/vuoti.py 1000
  compilati 1000 con mappa vuota 103 per F {2: 12, 8: 29, 1: 33, 4: 29}
  ```

- Il controllo sui totali lascia passare un difetto vero. Mutante A: l'opzione non impacchetta niente quando F è 4
  o 8 (`non_accettati` dà tutti i contatori), cioè su circa metà dei circuiti:

  ```
  $ python -I /tmp/rev06c.BCux/s/mut_nuovi.py A main 1000
  prova 3 (contatori): {'compilati': 1000, 'pacchi': 1290, 'bus_divisi': 312, ...}
  PROVA PACCHI: OK
  ```

- Perché MEDIO e non di più: il programma resta sempre giusto (manca solo il guadagno). Inoltre `prova_c64` lo
  prenderebbe sul 64 core, perché confronta i 140 registri nuovi e lo sha con A2. È la stessa ragione del voto di
  M1 nel giro 1 (`04c`), qui su una parte più piccola.
- Correzione:
  - nel documento, scrivere quello che la prova chiede davvero ("in tutto almeno tanti registri nuovi quanti i
    circuiti, e almeno un bus diviso");
  - oppure rendere il controllo più stretto, per F: per ogni F, almeno un circuito con registri nuovi, e per
    ogni F > 1 almeno un bus diviso. Il mutante A verrebbe preso.

**B1 — BASSO. Nessun mutante prova il controllo nuovo di `main`.** `mutanti_pacchi.tutta` chiama
`prova_spenta`, `prova_contatori` e `casi_apposta`, ma il controllo dei totali sta in `prova_pacchi.main` (r. 374).
Il mutante nuovo è preso solo dal caso R1. Mutante B: si impacchetta solo `x/tl2axi4/count_1`, il contatore del
caso R1:

```
$ python -I /tmp/rev06c.BCux/s/mut_nuovi.py B tutta 150
tutta: nessun errore -> SFUGGE
$ python -I /tmp/rev06c.BCux/s/mut_nuovi.py B main 1000
prova 3 (contatori): {'compilati': 1000, 'pacchi': 0, 'bus_divisi': 0, ...}
SBAGLIATO: prova 3: troppo pochi pacchi (0) o nessun bus diviso
SystemExit 1
```

- Il mutante lo prende `prova_pacchi.py`, ma non `mutanti_pacchi.py`. Quindi il "13 su 13" non dice niente sul
  controllo dei totali.
- Perché BASSO: la prova vera (`prova_pacchi.py 1000`) lo prende, e nessuna affermazione del documento è falsa.
- Correzione: spostare il controllo dentro `prova_contatori` (con `raise Sbagliato`) e aggiungere il mutante B (o
  il mutante A, se il controllo diventa per F) a `MUTANTI`.

### Corretti (i rilievi del giro 1 sono chiusi)

1. **Giro 1, `04b` B2 e `04c` N1 (argomento posizionale): chiuso.** `def compila_fpga_pacchi(f, F, *, pacchi=False,
   **kw)`; il terzo argomento posizionale dà `TypeError` (domanda 1). I mutanti di `mutanti_pacchi.py` che
   ridefiniscono la funzione con `pacchi=False` posizionale non cambiano niente: chiamano sempre per nome.
2. **Giro 1, `04b` M1 e `04c` B2 (`anticipa/...` con `ValueError`): chiuso.** Risultati di `api.py`, sul caso R1
   con un registro in più:

   ```
   reg 'anticipa/x'   F=1: spenta compila; pacchi=True compila, giusto, mappa ['x/tl2axi4/count_1']
   reg 'anticipa/x'   F=2: spenta compila; pacchi=True ErrorePacchi: registri del chip con il prefisso 'anticipa/' ...
   reg 'anticipa/5'   F=2 e 3: ErrorePacchi        reg 'anticipa/0'   F=2 e 3: ErrorePacchi
   reg 'anticipa/x/y' F=2 e 3: ErrorePacchi        (con F=1 tutti compilano e sono giusti)
   mem 'anticipa/x'   F=1, 2, 3: pacchi=True compila, giusto
   ```

   Il caso di `04b` (`anticipa/5`, che `anticipa.py` rinomina in `anticipa/5_`) ora si ferma prima. Il
   `int(...split('/')[1])` di `compila_pacchi.py` e di `misura.fissa_per` vede solo i registri che `anticipa.py`
   crea, e il loro nome è sempre `anticipa/<numero>` (`anticipa.py` r. 88). Una memoria con quel prefisso non dà
   fastidio: entrambe le righe guardano solo i registri (`n[0] == 'r'`, `g.regs`). Togliendo il controllo, la prova
   si ferma (`senza_prefisso.py`: `PRESO ValueError invalid literal for int() with base 10: 'x'`).
3. **Giro 1, `04b` B1 e `04c` B1 (nome `count_pacco` già usato): chiuso nel documento.** Registro o memoria
   `x/tl2axi4/count_pacco_0`, con F 1, 2 e 3: con `pacchi=True` si ferma con
   `ErrorePacchi: impacchettamento: x/tl2axi4/count_pacco_0: il nome esiste già`, e con `pacchi=False` compila.
   È quello che dicono ora `RISULTATI-PACCHI.md` e il docstring ("un registro o una memoria"). Il caso è anche
   dentro `casi_apposta`.
4. **Giro 1, `04c` M1 (la prova non chiedeva che si impacchetti): chiuso nella parte che conta.** Il caso R1 chiede
   `mappa == ['x/tl2axi4/count_1']`, `main` chiede dei totali minimi, e il mutante "tutti non accettati" è nella
   lista ed è preso. Restano M1 e B1 qui sopra.
5. **Giro 1, `04c` B3 (memoria del 64 core): chiuso.** "8.160 MiB (8,0 GiB) su 15 GiB" corrisponde a
   `picco_mib 8160`. `free -m` dà 16.087 MiB in tutto, cioè 15 GiB in `free -g`.
6. **Le correzioni non rompono niente.** Con il codice nuovo, `prova_pacchi.py 1000` e `mutanti_pacchi.py 150`
   danno uscite identiche a quelle salvate. Il controllo del prefisso è prima di ogni altro passo e scatta solo con
   `pacchi=True` e F > 1. `pacchi=False` resta una riga sola: `return CF.compila_fpga(f, F, **kw)`.

### Aperti / note senza voto (non provati come errori)

- **N1.** La frase "ErrorePacchi c'è solo su nomi riservati" (docstring) è più forte di quello che si prova. Ci sono
  altri `raise ErrorePacchi`: `KeyError` in `dove`, `padroni_pacchi`, `fissa_per`. Non ho trovato un circuito che li
  faccia scattare, e nemmeno i giri precedenti (oltre 3.000 circuiti). Quindi non è un rilievo.
- **N2.** "2 MEDI e 4 BASSI" del giro 1 (`RISULTATI-PACCHI.md`, "Revisioni"). Contando i rilievi diversi dei
  rapporti `04b` e `04c`, con il voto più alto, io trovo 2 MEDI e 3 BASSI. Con un voto per ogni rapporto e senza
  doppioni non torna nessun conto preciso. Non ho letto `05`, che forse spiega il conto, quindi non lo do come
  errore.
- **N3.** Le due righe nuove di `RISULTATI-PACCHI.md` (r. 22-23) hanno 4 spazi di rientro invece di 6. In Markdown
  restano dentro lo stesso punto dell'elenco, quindi non cambia niente.

## Esito

Un giro: CRITICO 0, ALTO 0, MEDIO 1 (M1), BASSO 1 (B1). **PULITO** (zero CRITICO e zero ALTO provati). Le cinque
cose chieste sono confermate. M1 (frase del documento falsa, controllo solo sui totali) e B1 (controllo nuovo
senza mutante) vanno corretti o scritti con il motivo, e la correzione ripassa da un revisore nuovo.
