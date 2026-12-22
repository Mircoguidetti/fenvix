# Revisore esterno, giro 7: contratto ISA v4 (22/12/2026)

**Esito: PULITO.** Critici 0 / alti 0 / medi 1 / bassi 0.

Revisore indipendente: ho ricevuto solo i file e la domanda. Non ho aperto i rapporti in `gstack/`, i messaggi di commit o
le cartelle degli altri. Ho lavorato su una copia in `/tmp/rev7-esterno` (i miei programmi sono in `mio/`, non salvati nel repo).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** il testo contro il modello, `isa-v4.csv`, la v2 e le righe citate di `PIANO-v4.md`; i numeri del testo contro
  `risultati/`; `prove_v4.py` rifatto; i programmi del compilatore vero portati a v4; la pausa minima con un conto a parte.
- **NON verificato:**
  - `guasti_v4.py` non l'ho rifatto: ho solo confrontato il testo con `risultati/guasti.txt`;
  - KaHyPar non è installato qui: nel compilatore vero la divisione fra core (e fra FPGA) è a caso, il resto è il suo codice;
  - con V = 2 i programmi del compilatore vero hanno nello stadio 0 solo le `XRCV`: il suo schedule non è modulare. Istruzioni
    di ogni tipo nei due stadi le ho viste solo con il generatore del repo;
  - circuiti piccoli, nessun chip vero; niente RTL né sintesi; le stime in giorni di §10 non le ho giudicate.

## Rilievi

### 1. MEDIO: il testo dice all'host di svuotare sempre le uscite, ma non le parole della fermata (§5.5)

**Dove.** §5.5, r. 282: "**Uscite:** l'host le svuota sempre, anche mentre aspetta di mandare gli ingressi." In §5.1 `uscita` e
`fermata` sono due tipi di lotto diversi, e tutti e due vanno all'host. Per la fermata il testo dice solo che cosa fare con una
maschera diversa da 0 (r. 294 e seguenti) e alla fine della corsa (r. 314 e 319). Chi scrive il runtime può quindi leggere le
parole della fermata solo a fine corsa quando la maschera è 0, perché durante la corsa non gli servono.

**Prova.** Host che svuota sempre le uscite ma non prende le parole della fermata durante la corsa; maschera 0, ingressi a
flusso, N = 12, una coda per lotto; programmi del generatore, semi 0-19, V = 1 e V = 2 (`mio/mani.py`, punto 2):

| Host | Finisce | "macchina bloccata" |
| --- | --- | --- |
| quello del modello | 38 su 38 | 0 |
| lascia lì le parole della fermata | 0 | 38 su 38 |

Il motivo è il credito di §5.4: dopo Q parole non prese, la FPGA che manda la fermata va in pausa e non riparte più.
Il modello fa la cosa giusta (`host_legge` vale per tutti i lotti verso l'host): è il testo a dire meno del modello.

**Perché non è alto.** Ho provato a smentirlo: la regola si ricava da §5.4 (un lotto che nessuno prende ferma chi manda), e il
blocco si vede subito, alla prima corsa più lunga di pochi Vcycle. Non dà mai un risultato sbagliato.

**Correzione.** In §5.5 scrivere: "**Uscite e parole della fermata:** l'host le svuota sempre tutte e due, anche con la
maschera a 0 e anche mentre aspetta di mandare gli ingressi." Aggiungere a `prove_v4.py` il caso dell'host che non prende
le parole della fermata, accanto a quello dell'host che non legge le uscite.

## Cosa ho provato e ha retto

- **`prove_v4.py`**: tutte le prove passano in 62 s; i conteggi sono uguali a `risultati/prove.txt`.
- **Compilatore vero portato a v4** (`compila_fpga.py`: catene, letture anticipate, legalizzazione, LUT, calendario; circuiti a
  caso di `test_anticipa.py`, valori da 1 bit a più parole, L 1/3/14, da 1 a 4 FPGA, 1/2/4 core). Confronto con l'interprete della
  fase 1 sul FNX-IR originale: registri, memorie, uscite a flusso, uscite da fermo, numero del Vcycle.
  - 2.400 programmi (1.200 con V = 1, 1.200 con V = 2, 813 con zone doppie), 71.595 Vcycle, **zero differenze**;
  - dentro: 2.463 fermate prima di N, 7.680 gruppi di depositi con 5.742 registri derivati rifatti (cono FNX-IR calcolato
    dall'host come in §6.3), 3.763 fotografie ripristinate in una macchina nuova con i temporanei a caso, host reattivo, ingressi
    fermi, code per lotto, coppia e mittente, numero di corsa vicino al giro;
  - altri 160 programmi a clock fermo (§5.3): 4.777 Vcycle, zero errori.
  - Con V = 2 il modello ha rifiutato, con l'errore giusto, due abitudini del compilatore di oggi: un'uscita collegata
    direttamente a un ingresso (la scriverebbe una `XRCV`, stadio 0) e un'uscita scritta da una `LUT` nell'ultimo stadio. Le regole
    ci sono già (§2.2, §2.5): serve un'istruzione in più, e il compilatore ne deve tenere conto.
- **Fotografia fra programmi diversi:** 480 passaggi fra un programma V = 1 e uno V = 2 dello stesso circuito, avanti e indietro:
  sempre lo stesso stato. "Per nome" (§6.4) basta davvero.
- **Pausa minima (§5.3):** conto a parte su tutte le coppie di messaggi, 7 tori da 1 × 1 a 5 × 3: con hmax zero scontri. Con un
  ciclo in meno se ne trovano nei tori 1 × 4, 2 × 2, 3 × 2 (6), 4 × 3 (12) e 5 × 3 (15).
- **Ragionamento rifatto a mano, senza buchi trovati:** nomi e copie di §2.3-2.4 nei due stadi; aperture di §5.2 per V = 1 e V = 2;
  due raccolte e due posti della fermata; assenza di blocchi con FPGA ferme, credito Q = 1 e coda per mittente; host reattivo con la
  maschera; che cosa resta del Vcycle buttato.
- **Numeri del testo:** §9 uguale a `conti.txt`, e i due programmi dei conti danno le stesse righe; somme di §10 (13 g e 6 g);
  856/398/458 programmi, 19.075 Vcycle, 131 guasti, 99 controlli (90 + 2 + 7), 17 su 86, 116 su 116, 96 e 22 (20 con la pausa);
  operazioni dei circuiti 7-38, fino a 94 con le letture anticipate. Tornano tutti.
- **Righe citate** di `PIANO-v4.md` (302, 406, 409, 585, 759), `compila.py` (149-155, 173) e `CL-bozza.md`: giuste.
