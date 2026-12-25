# Compilatore v4, prima parte: revisore esterno, giro 18 (commit c6c5abfc)

**Esito: NON PULITO. Critici 0, alti 1, medi 1, bassi 1.**

Nessun programma sbagliato trovato. L'alto è una frase del LEGGIMI: dice che un chip "non può starci", ma quel chip ci sta e gira.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (eseguito qui):**
- **Programmi contro l'interprete.** 3.257 programmi fatti da circuiti miei (`fuzz1.py`), 0 diversi. Forme: larghezze da 1 a 129 bit e oltre, tutte le operazioni tranne la divisione, memorie con profondità non potenza di 2 e indirizzi fuori misura, 0-3 scritture per memoria, uscite prese dagli ingressi, nomi `anticipa/...`, 1-8 FPGA, tori 1x3, 5x1, 7x1, 2x9, N 1-7, L 1-20. Gli unici rifiuti: registri (R e Rn piccoli apposta), nomi riservati, nessuno stato vivo.
- **Casi a mano** (`odd.py`): L fino a 40.000, parole di memoria da 3.000 bit, memorie da 32.768 voci, chip senza stato, ingresso `x:r0` insieme al registro `r0`. Tutti uguali all'interprete, o rifiutati con il motivo giusto (Rn 1 e N 9 su 8 core).
- **"Dove il posto è certo".** 4.000 chip miei senza esecuzione e altri 534, di cui 508 anche compilati ed eseguiti, con il toro più piccolo che la formula permette e i legami contati da me dal chip: posto trovato sempre, 0 rifiuti (`fuzz2.py`). `certain_chip` su 681 semi: 0 errori.
- **Regole rotte apposta.** 25 guasti miei (`breaks.py`): 22 presi, 1 non preso (medio 1), 1 senza effetto sul programma (`alfa` con la divisione fissa) e 1 non finito di provare (a parità di parole, quale core).
- **Numeri.** Tabelle P3, P7, P8, P1, P2 `caso` e `memory-limits.txt` contro i log: tornano. `golden.py`: 563 su 563.

**NON verificato:** P3, P7 e P8 non rieseguiti (solo i log); `memory_limits.py` non rilanciato; `guasti`, `mutants` e `reasons` completi (girano altrove); le frasi storiche sui giri passati; il core v4.

## ALTO 1. "Quel chip con quei core non può starci" è falso
**Dove:** `LEGGIMI.md` r. 43 ("se supera `C × S`, quel chip con quei core non può starci"); il numero esce da `fronte.py` r. 258-259.

Il compilatore prova con tutte le letture anticipate, poi senza quelle che legano memorie separate. Il numero stampato vale solo per la seconda prova. Con una via di mezzo il gruppo si divide e il chip ci sta.

**Controesempio** (`/tmp/x18-w/middle.py`, `python middle.py 4 3 8`): 8 FPGA, toro 4x1, N 4, quindi C × S = 32.768.
- Parte A: una tabella letta a un ingresso riempie 4 registri, ognuno legge la sua memoria da 14.000 parole. Qui serve **non** anticipare.
- Parte B: un registro legge insieme 3 memorie da 14.000 parole, con gli indirizzi presi da 3 tabelle. Qui serve anticipare.

In tutto 98.064 parole su 262.144 (37 %).
```
no partition found, ... the biggest group of memories that must stay together has 42000 words
REFUSED FPGA 0: ... le memorie (56016 parole) non stanno in 1 core da 32768 parole
```
42.000 > 32.768, quindi per il LEGGIMI è impossibile. Anticipando solo le letture della parte B (cambiata da fuori la sola risposta di `separate_reads`), stesso chip e stessi core:
```
memories moved to FPGAs with more room
MIDDLE compiled, vcpl 163 errors {} run: None      <- 60 cicli uguali all'interprete, modello C++ e Python
```
Lo stesso con `3 3 4` (64 %) e `3 3 5` (51 %).

Il rifiuto in sé è scritto (r. 62: "non le vie di mezzo"). È falsa la frase che lo chiama impossibile: chi la legge compra core o cambia il chip senza motivo. In questo caso nemmeno `--divisione`, che il messaggio consiglia, aiuta: accetta solo le due impronte che il compilatore sa fare.

**Correzione:** la minima è la frase: "se supera `C × S`, il compilatore non può farcelo stare: anticipando solo una parte delle letture potrebbe starci". Meglio anche una terza prova: togliere solo le letture dei gruppi che superano `C × S`, invece di tutte. E questo chip nelle prove.

## MEDIO 1. Seconda prova "con tutti i semi": sulla riga di comando le prove guardano solo i primi due
**Dove:** piano §3.4 ("Lo stesso si prova, con tutti i semi"); `compila4.py`, `some_candidates` in `compila_su_disco`.

**Guasto:** `for s in o.semi` diventa `for s in (o.semi[:2] if level else o.semi)`. Restano verdi `disco` (300), `comando`, `golden` (563), `morti`, `caso` (2.000), `room` (300), `uguale`, `riparto`, `divisione` e le prove di `mano` sulle memorie, sui limiti e sui rimedi. Di `mano` non ho rilanciato con questo guasto le altre (caso a mano, processi, catene, alberi, libreria, file vecchi, documento malformato, `certain_*`).

**Effetto** (`third.py`, il chip della prova dove ci sta solo il seme 2, con `--semi 1 3 2`):
```
originale: (1, 3, 2) compiled 3758 None
guasto:    (1, 3, 2) REFUSED FPGA 0: nessun candidato sta nei limiti
```
Il codice di oggi è giusto. È medio e non alto perché la regola ha già una prova: in memoria questo guasto è preso, e "solo il primo seme" è preso anche su disco.

**Correzione:** in `DISK_CASES` il caso -2 con i semi `(1, 3, 2)`, e il guasto nell'elenco.

## BASSO 1. `risultati/prove-disco.txt` è più vecchio delle prove
Il log dice `{'candidati rimasti su disco': 4, 'stesso programma': 2}` per "memories moved and second try, on the command line too". Il codice di questo commit ha 4 casi (`DISK_CASES` da -1 a -4) e dà:
```
{'candidati rimasti su disco': 8, 'stesso programma': 4, 'stesso programma, con alberi spostati': 1}
```
Il log è del commit f562dccb (giro 13). La prova passa. **Correzione:** rilanciare `python prove.py disco --quanti 2400` e salvare il log.

## Provato, e NON si è rotto
Guasti presi da una prova:
- §3.4: primo tetto dei core 1,25; tetto che cresce del 20 %; 60.000 scelte invece di 100.000; 200 prove per core invece di 300; seconda prova solo se tutti i semi sono "pieni"; un seme in meno in memoria; posti fissi con N 6, 7 e 9; ultimo tetto più basso.
- §3.4 su disco: seconda prova solo per la prima FPGA; seconda prova solo con N 1.
- §3.2: tetto fra le FPGA (due modi); 700 scelte invece di 1.000; soglia 20.000 invece di 16.384; limite 100 dentro una FPGA; meno memorie invece di meno parole; prima i gruppi con più memorie; gruppi senza le uscite; letture legate solo dal ciclo prima; seconda divisione solo con meno di 8 FPGA.
- §3.1: `--osserva` solo per i registri. §3.6: due soli margini di ritardo.
