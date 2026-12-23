# Revisore esterno, giro 3: PIANO-compilatore-v4.md (23/12/2026)

Ho ricevuto solo il piano e la domanda. Non ho letto gli altri file di `gstack/`. File di lavoro in `/tmp/rv-es3`.

**Esito: 0 critici / 0 alti / 1 medio / 2 bassi. PULITO** (zero critici e alti).

## Rilievi

### M1, MEDIO. §7: i contatori impacchettati NON vanno "messi davanti". A2 ha misurato che così il 64 core peggiora, e il pezzo giusto esiste già
Il piano dice: "impacchettare i contatori (A2: è un passo FNX-IR → FNX-IR che si può mettere davanti)". La fonte dice il contrario:
- `fase3a/a2/RISULTATI-A2.md` r. 66-67: "si divide prima di impacchettare, poi si impacchetta dentro ogni FPGA".
- Se il passo sta davanti al compilatore, la divisione fra FPGA si rifà sul chip impacchettato: è la forma (b). VCPL a k 96, da
  `lab/rtl-fpga/fase3a/risultati/a2-misura/A2-k96-*.txt` (`grep "^vcpl "`):

| Forma | VCPL delle 3 compilazioni |
| --- | --- |
| (a) divisione prima, poi pacchi | 4.605 / 5.040 / 4.450 |
| (b) pacchi davanti, divisione rifatta | 5.838 / 5.781 / 5.900 |

  La migliore di (b) è il 15 % sopra la peggiore di (a) (5.781 / 5.040). Il verdetto di A2 per (b) a k 96 è "uguale" a oggi, non "meglio".
- Il passo giusto è già scritto e provato: `lab/rtl-fpga/fase3a/pacchi/compila_pacchi.py` (`docs/rtl-fpga/fase3a/pacchi/RISULTATI-PACCHI.md`: 1.000
  circuiti contro l'interprete, 23 mutanti su 23, stessi numeri di A2 a0). Nella tabella del §1 non c'è.

Conseguenza anche su P7: chiede "contatori impacchettati e la divisione di oggi fra le FPGA (a0)", ma `compila4.py` (§3) non ha un modo per ricevere una
divisione già fatta. Con la riga di comando del §3 e i pacchi davanti si ottiene (b), e la soglia di 4.017 viene da (a). P7 non passerebbe per un motivo che
non è un errore del compilatore.

**Correzione:** in §7 scrivere "si divide prima, poi si impacchetta dentro ogni FPGA (`compila_pacchi.py`)"; aggiungere la riga al §1; in §3
un'opzione per la divisione data (`compila_fpga` ha già `divisione=`, con il controllo dell'impronta) e usarla in P7.

### B1, BASSO. Memorie senza `LLD` né `LST`: con N > 1 le funzioni di O8 si fermano, con N = 1 no
Con lo stato morto tenuto, una memoria che nessuno scrive e la cui lettura non serve non ha istruzioni. `o8.gruppi_memoria`, che prepara l'ingresso di `assegna`,
alza "senza LLD né LST: caso non previsto qui"; `dividi._memorie` la mette nel pezzo 0.
Prova (`/tmp/rv-es3/orf.py`, generatore `test_anticipa.circuito`, semi 0-299, F = 1): **50 circuiti su 300 rifiutati** da O8, 0 dalla strada N = 1.
Non dà programmi sbagliati: rifiuta circuiti buoni, e P2 perde proprio i casi N 2 e 4 con `--tieni-stato-morto`. Nei chip guardati (64 core, 3x3 e
10x10 di lr10) nessuna memoria è senza porte.
**Correzione:** una riga in §3.4: queste memorie vanno in un core con memoria che ha posto, contando le loro parole nel tetto.

### B2, BASSO. "La FPGA più lenta varia di 275 cicli su 2.570: O8 §1": il numero è giusto, la fonte no
275 = 2.843 − 2.568, da `o8-memorie/risultati/lr10sm/p5-k331-N4-s2.json` e `-s3.json`. In `RISULTATI-O8.md` 2.843 non compare mai (`grep -c "2\.843"` = 0);
il §1 dà per N 4 solo la mediana e il costo. **Correzione:** citare i due file.

## Cosa ho provato e regge
- **La strada del §3 dà programmi giusti.** Prototipo mio (`proto.py`): stato morto tolto in metà dei casi, due passi con KaHyPar, memorie di O8,
  registri in due parti con F > 1, L 3 e 14, Rn 4, 8 e 256, tori fino a 4 × 3. 400 circuiti: **290 eseguiti nel modello v2 della fase 3 e uguali all'interprete**
  per 12 cicli (F 1-4: 68 / 74 / 72 / 76), 0 sbagliati. 110 rifiutati: 74 per la rete piena (qui senza rimedi), 20 senza uscite che dipendono dallo stato,
  16 per B1. Non copre: rimedi dei registri, parole non lette, spostamento di alberi.
- **`lista.cpp` uguale al compilatore nodo per nodo:** 400 circuiti a caso, L 1, 3 e 14, 7 tori, con `XSEND`: 0 differenze (`lis.py`).
- **KaHyPar con vertici fermi su casi piccoli:** 100 casi (tutti, quasi tutti, metà, uno fermi): nessun arresto, nessun vertice mosso.
- **Parole non lette:** capitano in 20 circuiti a caso su 300, quindi la condizione di P2 si può soddisfare. `unisci` ricava davvero il numero dalla posizione.
- **Regole ISA:** le costanti nella parte della rete sono permesse (ISA v2 §2 punto 5: l'host scrive in una parte qualsiasi); una copia può avere parole del
  padrone (ISA v4 §8, `modello_v4.py`); k 96 dà oggi un toro 10 × 10; `posti_memoria` con N = 1 non è definita.
- **Numeri ritrovati nelle fonti:** 31.918 e 2.607; 217 compilazioni; 3.826 e la soglia 4.017; 645 e 234 registri; 331 core; 3.713-4.031 contro 2.666
  (`rtl-a?-X2666.txt`: 4.031 / 3.889 / 3.713); 6.196; 5.001-5.072 e 4.679-4.696; 10 g e 18 g del core v4; `FnxRocket.scala` r. 71 e una sola uscita `io_vivo`.
- **Somme della stima:** 9 + 7,5 = 16,5; 10 più 3-4 = 13-14.

## Cosa non ho verificato
- P7 e P8 sui chip veri: superano il limite di 1 minuto e 2 GB. Che 12 × 8 con N 4 stia sotto 4.017 lo dirà la prova.
- I numeri che il piano prende da `gstack/` (8 su 400, 341-350): non ho aperto quei rapporti.
- La ricerca in `/mnt/project-files/` citata nel §1.
