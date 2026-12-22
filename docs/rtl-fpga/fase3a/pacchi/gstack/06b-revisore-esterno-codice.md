# Revisore esterno 06b: codice dell'opzione pacchi (commit 86703d33)

**Esito: PULITO** (0 CRITICO, 0 ALTO; 2 MEDIO provati).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (letto il codice e fatte le prove su questa macchina, file temporanei in `/tmp/rev06b.UX1F/`):**
  - letti `compila_pacchi.py`, `prova_pacchi.py`, `mutanti_pacchi.py`, `prova_c64.py`, `RISULTATI-PACCHI.md`, le uscite in
    `lab/rtl-fpga/fase3a/risultati/pacchi/`, e le parti usate di `compila_fpga.py`, `anticipa.py`, `catene_mux.py`,
    `dividi_fpga.py`, `a2/impacchetta.py`, `a2/misura.py` (`padroni_pacchi`, `fissa_per`), `fnx.py`;
  - nessun modulo di `a2/` ha lo stesso nome di un modulo della fase 1 o 2: il `sys.path` di `compila_pacchi` non
    cambia il `compila_fpga` usato da `pacchi=False`;
  - un mio generatore (`gen.py`): i circuiti di `circuito_con_contatori`, più 1-2 catene di mux lunghe 8-20 (che
    `catene_mux` trasforma davvero), letture con contatori nell'indirizzo, e nel 30 % dei casi un bus con un nome strano
    (`a/tl2axi4/count_pacco_x`, `z/tl2axi4/count_3/q`, `anticipa`, `x:y`, `b0/tl2axi4/count_pacco`); F 1, 2, 3, 4, 8;
    k `None`, 1, 2, 4; L 1, 2, 3, 14; KaHyPar, divisione come funzione o come oggetto; catene e `solo_tagliate` a caso.
    Ogni circuito passa dai controlli di `prova_pacchi.una` (esecuzione contro l'interprete, FPGA giusta, `uguali`).
    600 circuiti (semi 0-29 e 100-249, 300-449, 500-649, 700-849), tutti con catene trasformate: **568 compilati e
    giusti, 32 fermati con `ErrorePacchi` per il registro con prefisso `anticipa/` (caso descritto), nessun altro
    errore, nessun programma sbagliato**;
  - il controesempio del rilievo 1 (`ce_memoria2.py`) e il mutante del rilievo 2 (`mutante_nome.py`).
- **NON verificato:**
  - non ho rifatto `prova_c64.py` (vietato dal compito, circa 50 minuti): ho solo controllato che le uscite
    `c64-k96.txt` e `c64-k80.txt` dicano quello che dice la tabella del documento (sì: VCPL 4.605 e 5.266, 140 registri
    nuovi, 128 + 12, 2 lasciati, 1.447 s, 8.160 MiB, tutte le righe `uguale`);
  - non ho rifatto `prova_pacchi.py 1000` né `mutanti_pacchi.py 150` per intero: ho rifatto, con il mutante del rilievo
    2, `prova_spenta(150)`, `prova_contatori(150)` e `casi_apposta()`, che senza mutante passano tutte;
  - non ho letto niente in `docs/rtl-fpga/fase3a/pacchi/gstack/` (a parte scrivere questo file).

## Confermati

1. **`pacchi=False` dà il programma di `compila_fpga`.** Il codice è `return CF.compila_fpga(f, F, **kw)`; gli
   argomenti per posizione dopo `F` sono rifiutati (`*`), quindi non si può confondere `k`. Nessun modulo di `a2/`
   copre un modulo della fase 1 o 2 (`ls` delle cartelle: nessun nome in comune).
2. **`pacchi=True` dà programmi giusti, e ogni registro nuovo è nella FPGA di tutti i suoi contatori.** Oltre alla
   prova del repo, 568 circuiti del mio generatore, con catene trasformate, k `None` compreso, passano
   l'esecuzione contro l'interprete, `fpga_giusta` e `uguali`. Ragionamento sul codice, coerente con le prove: i vertici
   di `dividi_fpga` si uniscono solo per memorie lette senza passare da registri; un registro nuovo unisce solo vertici
   dei suoi contatori, che `dove` mette tutti nella stessa FPGA, tranne nel cono A\* delle letture anticipate, ed è il
   caso escluso da `nell_indirizzo`.
3. **Fermate descritte:** un registro con prefisso `anticipa/` e F > 1 dà `ErrorePacchi` (32 casi su 600 nel mio
   generatore, tutti così). Un registro o una memoria con il nome `<bus>/tl2axi4/count_pacco_<n>` dà `ErrorePacchi`
   (`casi_apposta`). `bus_ignorati` copre tutti i casi in cui `gruppi` si ferma: nomi fuori regola, zeri davanti,
   doppi, buchi. `non_accettati` copre tutti i casi in cui `impacchetta` si ferma: interno, next diretto, uscita,
   scrittura.
4. **Numeri del documento uguali alle uscite salvate:** `prova-pacchi.txt` (1.000, 4.503 registri nuovi, 994 bus
   divisi, 265 casi), `mutanti-pacchi.txt` (13 su 13), e la tabella del 64 core.

## Corretti

Nessuno: non ho cambiato file del repo.

## Aperti (rilievi provati)

### 1. MEDIO: una memoria che si chiama `anticipa/<n>` ferma `pacchi=True` con `fnx.ErroreFnx`, mentre `pacchi=False` compila

Il documento e il docstring dicono che l'opzione si ferma solo nei due casi di nomi riservati, e sempre con
`ErrorePacchi`. Non è così quando ci sono catene. `catene_mux` rinumera gli id quando trova una catena, e dopo
`impacchetta` ci sono meno registri e più `extract`, quindi le letture hanno id diversi. Il secondo `anticipa` crea il
registro `anticipa/<id nuovo>` prima delle memorie. Se una memoria del chip ha quel nome, la memoria è un "nome
ripetuto". Il controllo `riservati` guarda solo i registri.

Prova: `/home/claude/strumenti/venv/bin/python -I /tmp/rev06b.UX1F/ce_memoria2.py`. Il circuito ha 16 contatori, una
catena di 8 mux, una lettura anticipabile e una seconda memoria che si chiama `anticipa/x`; F = 2, k = 1, L = 3. Uscita:

```
memoria anticipa/20: pacchi=False -> ErroreFnx: memoria: nome anticipa/20 ripetuto | pacchi=True -> fnx.ErroreFnx: ... (difetto già di compila_fpga)
memoria anticipa/22: pacchi=False -> compila | pacchi=True -> fnx.ErroreFnx: memoria: nome anticipa/22 ripetuto
(tutti gli altri x da 15 a 29: compilano tutte e due)
```

Quindi c'è un terzo caso di fermata, che non è `ErrorePacchi`. Non dà mai un programma sbagliato, e serve un nome
molto strano (nel 64 core le memorie con quel prefisso non ci sono: non l'ho contato, il documento dice 0 solo per i
registri). Per questo è MEDIO e non ALTO. Ci sono due correzioni possibili. La prima: estendere `riservati` a ogni nome
di stato, cioè registri e memorie, con prefisso `anticipa/` quando F > 1, e scriverlo nel documento. La seconda:
scrivere nel documento che il caso esiste.

### 2. MEDIO: la prova 3 non trasforma mai una catena, quindi l'abbinamento dei registri `anticipa/<n>` per ordine non è provato

`prova_pacchi` dice "catene accese o spente". Però `circuito_con_contatori` non fa mai una catena che `catene_mux`
trasformi (`conta_catene.py`):

```
circuiti di prova 3 con catene trovate: 0 su 1000
casi apposta con catene: 0 su 300
```

Senza catene gli id delle letture restano uguali dopo `impacchetta`, e i nomi `anticipa/<n>` coincidono fra d0 e la
compilazione impacchettata. Il caso in cui cambiano, e in cui `fissa_per` deve abbinarli per ordine, non è mai
eseguito. Prova con un mutante (`mutante_nome.py`): `fissa_per` abbina i registri `anticipa/` per nome e, se il nome
manca, li mette nella FPGA 0.

```
python -I mutante_nome.py prova 150  ->  prova_spenta passa; prova_contatori {'compilati': 150, ...}; casi_apposta (4, 265);
                                         MUTANTE SFUGGE a prova_pacchi
python -I mutante_nome.py gen 30 0   ->  16 errori su 30, per esempio "seme 28 F 3 k 2 funzione catene True solo True:
                                         ErroreDividiFpga pozzi dello stesso vertice in due FPGA: ('r', 'anticipa/20')
                                         ... e pacchi=False compila"
```

Il codice vero è giusto su questo caso: 568 su 568 compilati e giusti nel mio generatore. La lacuna è solo nelle prove.
Per questo è MEDIO. Correzione: aggiungere a `circuito_con_contatori` (o a `casi_apposta`) catene di mux lunghe almeno
`catene_mux.N_MIN` che usino contatori, e aggiungere questo mutante a `mutanti_pacchi.py`.

## Rilievi per voto

CRITICO 0, ALTO 0, MEDIO 2, BASSO 0. **PULITO.**
