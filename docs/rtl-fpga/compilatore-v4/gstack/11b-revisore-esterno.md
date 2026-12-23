# Revisore esterno del codice, giro 11b (23/12/2026)

Letti: tutti i .py di `lab/rtl-fpga/compilatore-v4/`, il piano, ISA e FNX-IR, i moduli usati da fuori. Non letti gli altri rapporti di `gstack/`.
Prove mie in `/tmp/rv-c1es` (non nel repo).

**Esito: critici 0, alti 1, medi 2, bassi 3. NON PULITO.**
Il compilatore non ha mai dato un programma sbagliato. L'alto riguarda le prove automatiche, non il programma che esce.

## ALTO 1. Cinque regole del §3 si possono rompere e `prove.py` resta "TUTTO BENE"
Il piano, P6, chiede guasti "almeno uno per ogni regola del §3". In `GUASTI` (`prove.py:325`) ci sono 3.1, 3.2, 3.3, 3.4, 3.5, 3.6 e 3.9: mancano
**3.7 (scelta e limiti) e 3.8 (alberi)**. Per 3.4 mancano i due passi.
Prova: copia del compilatore con cinque guasti **insieme**:
1. `dividi4.py:48`: `urg = set()`, cioè i due passi non si fanno mai;
2. `compila4.py:91`: a parità di VCPL si sceglie l'ultimo `XSEND` più **tardi**;
3. `compila4.py:166`: alberi spostati sulla FPGA **meno** lenta;
4. `documento.py:29`: limite di 4.096 parole tolto;
5. `documento.py:26`: limite della memoria del core tolto.

| Prova sulla copia guasta | Risultato |
| --- | --- |
| `caso`, semi 0-2049 in tre pezzi (700 + 650 + 650, più dei 2.000 di serie) | 1.710 eseguiti, 0 sbagliati, tutti i contatori richiesti sopra zero, TUTTO BENE |
| `uguale` 300, `mano`, `morti` | TUTTO BENE |
| `guasti` (60 semi per guasto invece di 300) | 25 su 25 presi |

L'unico segno è la riga "due passi con lavoro urgente", che sparisce dalla stampa: `servono` (`prove.py:439`) non la chiede.
Per 4 e 5 il controllo finale fermerebbe il programma, ma nessuna prova arriva mai a quei limiti.
Il codice vero oggi fa bene queste cose: 4.200 istruzioni in un core rifiutate con il motivo, due memorie da 20.000 parole in un core rifiutate.
Correzione: `due passi con lavoro urgente` in `servono`; in `caso_uno` controllare che le istruzioni urgenti siano divise come nel primo passo, che a
parità vinca l'ultimo `XSEND` più presto e che si sposti la FPGA più lenta; due casi a mano ai limiti (programma e memoria); questi guasti in `GUASTI`.

## MEDIO 1. `controlla4.py:225`: un `SEND` verso un core fuori dal toro non dà errore, gira per sempre e riempie la memoria
Il ciclo `while (x, y) != (xd, yd)` parte prima del controllo "core non dichiarato" (r. 234). Con `core` ≥ NX·NY, `yd` non si raggiunge mai e l'insieme
`fili` cresce senza fine.
Prova: mio circuito del seme 2, toro 4 × 4, un `SEND` portato al core 16: `MemoryError` alla r. 229 con il tetto a 1,2 GB, nessun errore riportato.
Nessun programma sbagliato passa, ma il controllo si blocca invece di dirlo.
Correzione: controllare il core prima del ciclo, scrivere l'errore e saltare l'istruzione.

## MEDIO 2. `compila4.py:218` e `:250`: se un processo figlio muore, il compilatore aspetta per sempre
`multiprocessing.Pool` non si accorge di un figlio ucciso (memoria finita, KaHyPar che cade): il lavoro perso non torna mai.
Prova: `compila_su_disco` con 2 processi e il figlio del seme 2 ucciso con SIGKILL: ancora fermo dopo 12 s, fermato da `timeout` (rc 124); lo stesso
chip di solito finisce in meno di 1 s. Conta per le misure lunghe in fila: i processi del 64 core usano circa 3 GB l'uno.
Correzione: `concurrent.futures.ProcessPoolExecutor` (dà `BrokenProcessPool`), oppure un processo per lavoro guardando il codice d'uscita.

## BASSO 1. `compila4.py:185-259`: se la compilazione fallisce resta il programma di prima
Prova: `solo.fnx` compilato in `c/s`, poi ricompilato con `--R 2 --Rn 1`: "NON COMPILATO", rc 1, ma `c/s.fnxp.*` e `c/s.rapporto.json` sono quelli
vecchi ed `esegui.py` dice "UGUALE". Uno script che non guarda il codice d'uscita misura il programma sbagliato.
Correzione: togliere `NOME.fnxp.*` e `NOME.rapporto.json` all'inizio.

## BASSO 2. `esegui.py:58` e `:82`: con `--a-caso --ogni K` i valori messi dalla prova contano come "cambiati"
Prova: un chip con un solo registro che copia sé stesso (`next %1 %1`). Senza `--ogni` la prova si ferma, giusto ("non cambia niente"); con
`--a-caso 1 --ogni 10` dice UGUALE, `registri_cambiati: 1`. Il confronto dei valori resta giusto, il conto no.
Correzione: dopo aver messo i valori a caso, aggiornare `prima[n]`.

## BASSO 3. `compila4.py:295` e seguenti: parametri fuori contratto scoperti solo alla fine, con un errore di Python
Prova: `--F 9`, `--Rn 100` e `--R 4096` compilano tutto e cadono in `scrivi_file` (`ErroreModello`); `--F 0` cade in KaHyPar (`bad_alloc`); `--toro 12`
dà `ValueError`. Nessun programma viene scritto, ma su lr10 si perde tutta la corsa. Correzione: controllarli in `main`.

## Che cosa ho provato senza trovare errori
| Prova | Risultato |
| --- | --- |
| Circuiti miei: registri fino a 130 bit, registri che si copiano, uscite uguali a ingressi, registri o costanti, memorie senza letture o scritture, 0-3 scritture, voci di 1-5 parole; F fino a 8 con FPGA vuote; tori 1 × 5, 7 × 1, 3 × 5, 8 × 8; N da 1 a 8; L da 1; Rn da 1; R da 20 | 2.352 circuiti, 1.644 eseguiti, 0 diversi dall'interprete, 0 errori del controllo |
| Guasti a caso nel programma finito (campi, ordine, valori iniziali, tavole, scambi, padroni, copie, posti di ingressi e uscite, memorie) | 6.679 presi, 0 sfuggiti con valori sbagliati; 3 non visti (memoria senza istruzioni in un core non dichiarato), fermati dal modello |
| P1 allargata, circuiti larghi e k fino a 100, F 1-5 | 705 uguali alla fase 2, 0 diversi |
| `compila_su_disco` contro `compila`; file riletto contro il chip **originale**, con i nomi tolti | 166 programmi uguali e giusti, 94 rifiuti uguali |
| Righe di comando: `--divisione`, `--osserva`, `--sposta --anche-un-passo`, F = 8 con FPGA vuote, `esegui.py --cartella` | giuste |
| I 25 guasti di `prove.py`, 60 semi l'uno, sul codice vero | 25 su 25 presi |

Il controllo finale non guarda le larghezze (`w`) di registri, uscite e ingressi: lo fa in parte il modello. Il compilatore le copia dal FNX-W, quindi non lo conto.

## Non provato
Chip veri (PicoRV32, Rocket, lr10): P3, P7 e P8 non le ho rifatte, per non pesare sulle misure in corso.

## Da sapere: ho superato il tetto di memoria
Verso le 05:54 la mia prova dei guasti a caso girava senza tetto di memoria insieme a un'altra mia prova, e il ciclo del MEDIO 1 l'ha fatta crescere. Il
sistema ha ucciso due processi Python da 8,4 GB (pid 25566) e 7,5 GB (pid 25586). Uno è quasi certamente il mio; **l'altro non so di chi sia**. La
misura `p7/n4` non è stata toccata: è finita (VCPL 3.603) e `esegui.py` dice UGUALE su 300 cicli. Se un altro lavoro è morto verso quell'ora, va rilanciato. Da lì in poi:
un processo alla volta, con un tetto di 1,4 GB.
