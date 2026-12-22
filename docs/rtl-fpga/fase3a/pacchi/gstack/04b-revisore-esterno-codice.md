# Revisore esterno 04b: codice dell'opzione pacchi (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Ha ricevuto solo i file e la domanda. Non ha letto gli altri
file in `docs/rtl-fpga/fase3a/pacchi/gstack/`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti, script in `/tmp/rev04b.jzoi/`, fuori dal repo):**
  - letti per intero `compila_pacchi.py`, `compila_fpga.py`, `anticipa.py`, `dividi_fpga.py`, `impacchetta.py`,
    `misura.py` (`padroni_pacchi`, `fissa_per`), `prova_pacchi.py`, `prova_c64.py`, e il diff
    `git diff 67a10ff8 68811497` di `impacchetta.py` e `uguali.py`;
  - un generatore mio (`rev.py`, `gen`), diverso da `circuito_con_contatori`: prefissi annidati, registri dichiarati
    in ordine sparso, contatori come selettori di catene di mux da 8 a 14 (così `catene_mux` lavora), letture in
    catena con l'indirizzo preso da un contatore, contatori interni, contatori come `en` o indirizzo di una
    scrittura, next dei contatori di 5 forme (costante, mux, somma con un altro contatore, next diretto, xor).
    Su 600 circuiti (F 1, 2, 3, 5, 8; KaHyPar o divisione a caso; catene e solo_tagliate accesi o spenti):
    `{'ok': 600}`. 0 programmi sbagliati, 0 fermate, 4.008 registri nuovi. Per ogni circuito ho controllato:
    - `pacchi=False` dà lo stesso sha256 di `compila_fpga`;
    - il programma scritto, riletto ed eseguito in `modello_rif` dà le stesse uscite e lo stesso stato
      dell'interprete, per 20 cicli;
    - ogni registro nuovo è nella FPGA di d0 di tutti i suoi contatori, e gli altri registri del circuito sono
      nella FPGA di d0;
    - ogni contatore da 1 bit lasciato fuori sta in uno degli elenchi di esclusione.

    Su 120 di questi circuiti ho contato 522 contatori nell'indirizzo, 874 non accettati e 193 bus divisi fra più
    FPGA;
  - **i miei controlli trovano gli errori:** ho cambiato il codice in memoria (mutanti). Con tutti i pacchi nella
    FPGA 0 i controlli lo vedono su 89 circuiti su 96; con il bit sbagliato nella mappa, su 114 su 120. Con
    l'esclusione R1 tolta (`nell_indirizzo` vuoto) il mio generatore dà ancora 120 circuiti giusti su 120: quel caso
    lo copre solo `caso_r1` di `prova_pacchi.py`, non il mio generatore;
  - casi fatti a mano (`casi.py`, `casi2.py`): vedi i rilievi;
  - il vecchio `impacchetta.py` e il vecchio `uguali.py` (presi da `67a10ff8`) contro i nuovi con i valori di
    difetto (`vecchio_nuovo.py`, `vn2.py`), su 4.500 circuiti (miei e di `circuito_con_contatori`). Stesso testo,
    stessa mappa, stessi `gruppi` e stesso messaggio d'errore. Sui 375 circuiti impacchettati anche `attesi`,
    `struttura` e `simula` danno lo stesso risultato. Uscita: `FINE`, nessun `DIVERSO`;
  - `a2/prova_impacchetta.py` rieseguito: `PROVA IMPACCHETTA: OK`;
  - 64 core: ho confrontato campo per campo, con uno script, `risultati/a2-misura/A2-k{96,80}-a-a0.txt` con
    `risultati/pacchi/c64-k{96,80}.txt`. Sono uguali 15 campi su 15 per ogni k: k, vcpl, vcpl_fpga, km1,
    parole_scambiate, registri_nuovi, istruzioni_fpga e coppie_da_0..7. Lo sha `a451a2f9bd10dbab` è quello di
    `RISULTATI-A2.md`;
  - nell'intervallo `67a10ff8..68811497` nessun file in `lab/rtl-fpga/fase2/` è cambiato (`git diff --stat`).
- **NON verificato:**
  - non ho rifatto `prova_c64.py` (fuori dal compito per tempo e memoria): il confronto sul 64 core è fra i file
    salvati;
  - non ho rieseguito `prova_pacchi.py`, `mutanti_pacchi.py`, `a2/prova_misura.py` e `a2/prova_controllo.sh`;
  - non ho provato il modello C++ né chip veri diversi dal 64 core.

## Rilievi

### Confermati (veri come scritti nel documento)

1. **`pacchi=False` dà il programma di oggi.** Il codice è una riga: `if not pacchi: return CF.compila_fpga(f, F,
   **kw)`. Sui 600 circuiti miei lo sha256 è uguale.
2. **Con `pacchi=True` i programmi sono giusti e i registri nuovi stanno nella FPGA dei loro contatori:** 600
   circuiti su 600 con il mio generatore, con controlli che trovano gli errori (vedi i mutanti sopra).
3. **Il 64 core dà la stessa compilazione di A2 (a) a0:** i 15 campi sono uguali nei file per k 96 e k 80.
4. **Con i valori di difetto `impacchetta.py` e `uguali.py` si comportano come prima:** lo dicono la lettura del
   diff e il confronto vecchio/nuovo su 4.500 circuiti.

### Corretti (affermazioni del documento smentite da una prova)

**M1. MEDIO. "L'opzione non si ferma su circuiti validi" è falso per un nome di registro che comincia con
`anticipa/`, e l'errore è un `ValueError` fuori dal contratto.** Esempio: un circuito valido (2 contatori, una
lettura anticipabile) con un registro del chip che si chiama `anticipa/x`, oppure `anticipa/5`, dove 5 è l'id di
una lettura (`anticipa.py` lo rinomina in `anticipa/5_`).

```
registro 'anticipa/x', F=2
  compila_fpga:              compila 62872a84d3bf
  compila_fpga_pacchi(True): ValueError: invalid literal for int() with base 10: 'x'
nomi anticipa: {5: 'anticipa/5_'}
compila_fpga: compila
pacchi: ValueError invalid literal for int() with base 10: '5_'
```

- Causa: `int(n[1].split('/')[1])` in `compila_pacchi.py` (riga che costruisce `ant`) e in `misura.fissa_per`
  (riga 80).
- `compila_fpga` gestisce questi nomi (`anticipa.py`: "non succede nei chip veri"). L'opzione invece cade con
  un'eccezione che non è né `ErrorePacchi` né un errore di `compila_fpga`, mentre il docstring promette solo
  quelle due.
- Non dà mai un programma sbagliato. Con F = 1 compila.
- Correzione possibile: riconoscere i registri D dai nomi restituiti da `anticipa` (`letture`), non dal prefisso.
  Oppure, almeno, prendere l'errore e trasformarlo in `ErrorePacchi`, e scrivere il caso nel documento.

**B1. BASSO. Un nome di registro nuovo già usato ferma l'opzione.** Esempio: un registro valido
`b/tl2axi4/count_pacco_0` accanto al bus `b`, per esempio un FNX-IR già impacchettato con dei contatori da 1 bit
rimasti fuori.

```
registro 'b/tl2axi4/count_pacco_0', F=2
  compila_fpga:              compila d5e149ca1b96
  compila_fpga_pacchi(True): ErrorePacchi: impacchettamento: b/tl2axi4/count_pacco_0: il nome esiste già
```

È una fermata pulita (`ErrorePacchi`), uguale ad A2, ma smentisce la stessa frase del documento. Correzione: dire
nel documento che si ferma in questo caso, oppure numerare i registri nuovi saltando i nomi già usati.

**B2. BASSO. Il terzo argomento posizionale non è `k`, come in `compila_fpga`, ma `pacchi`.** Il documento dice
"con gli stessi argomenti di `compila_fpga`". Invece `compila_fpga_pacchi(f, 2, 1, k=1, ...)` accende l'opzione
senza dirlo: sha diverso da `compila_fpga(..., k=1)`, `'pacchi' in info` = True. E `compila_fpga_pacchi(f, 2, 1,
3, TAB)` dà `TypeError`. Oggi nessuno la chiama così: `grep` non trova chiamate posizionali. Correzione:
`def compila_fpga_pacchi(f, F, *, pacchi=False, **kw)`.

### Aperti

- Il mio generatore non trova la mancanza dell'esclusione R1 (mutante non preso, 120 su 120). Quella regola la
  prova solo il caso fatto apposta di `prova_pacchi.py`, che secondo `mutanti-pacchi.txt` la prende. Non è un
  errore: un controesempio a caso per R1 è raro.

## Esito

**PULITO** (0 CRITICO, 0 ALTO; 1 MEDIO: M1; 2 BASSI: B1 e B2). Le quattro affermazioni chieste sono confermate.
La frase "l'opzione non si ferma su circuiti validi" va corretta o ristretta, per M1 e B1.
