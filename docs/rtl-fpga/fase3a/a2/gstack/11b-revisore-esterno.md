# A2, giro 11: revisore esterno (seconda opinione indipendente) sulle modifiche 7d90dfd9 → 52290c56

Revisore: un'altra istanza di Claude. Ha ricevuto solo i file e le domande; non ha letto niente in `docs/rtl-fpga/fase3a/a2/gstack/`.

## Cosa ha verificato / cosa NON ha verificato

**Ha verificato (con comandi eseguiti, su una copia in `/tmp/a2-est11/` di `lab/rtl-fpga` e `docs/rtl-fpga`, al commit 52290c56):**
- `prova_otto.sh` sulla copia: `PROVA OTTO: OK` (15 s). La copia usa `/tmp/a2-est11/fnx-otto` al posto di `/tmp/fnx-3a-otto`, così non si scontra con altri lavori.
- `prova_misura.py` sulla copia, con `TMPDIR=/tmp/a2-est11/tmp`: `PROVA MISURA: OK`, uscita 0, nessuna cartella temporanea rimasta.
- Un caso a mano nuovo per `otto.py --matrice --vcpl-da` e `otto.awk -v matrice= -v vcpl_da=`, conto fatto a mano prima di lanciare i programmi.
- 18 ingressi sbagliati dati ai due modi (uscita e messaggio di tutti e due).
- 8 mutanti di `otto.py` e `otto.awk` contro `prova_otto.sh`; 7 mutanti di `misura.py` e `prova_misura.py` contro `prova_misura.py`.

**NON ha verificato:**
- Non ha lanciato `misura.py` o `corse.sh` sul 64 core. Non ha toccato `/tmp/a2/`, `/tmp/a2-mut7/`, `/tmp/a2-m11/` né `lab/rtl-fpga/fase3a/risultati/a2-misura/`.
- Non ha controllato i numeri di `misura.py` sul 64 core né le altre parti di A2 (`righe.py`, `verdetto.py`, `stima.py`). Ha visto solo che `righe.py` chiama `otto.py --matrice` senza `--vcpl-da` (riga 44).
- Non ha controllato i file con fine riga CRLF o con caratteri strani oltre ai casi elencati sotto.

## 1. Caso a mano (domanda 1)

Righe di misura: la chiamata buona di `mano.txt` di `prova_otto.sh`, quindi L_r = 1000 ns, L_w = 1000 ns, B_w = 8,96 B/ns, B_r = 10 B/ns.
Matrice `m.txt` (parole): 0→7 10, 2→5 100, 2→6 32, 4→5 1, 7→0 500; VCPL 3000 e 3200. `v.txt` è la stessa matrice con VCPL 6000 e 7000.

Conto a mano, a blocchi da 64 B: 0→7 = 20 B → 64; 2→5 = 200 B → 256; 2→6 = 64; 4→5 = 64; 7→0 = 1000 B → 1024.
Righe: 64, 320, 64, 1024, quindi W = 1024. Colonne: 1024, 320, 64, 64, quindi R_hi = 1024. Totale 1472, R_lo = 184.
- lo = 1000 + 1024/8,96 + 1000 + 1000 + 184/10 = 3132,69 ns → **3,13 µs**
- hi = 1,5 × (1114,29 + 2000 + 1000 + 102,4) + 404 = 6729,03 ns → **6,73 µs**
- Ciclo 1e6/27810 = 35,958 µs. Con VCPL 6000 a 250 MHz: 250 × (35,958 − 6,729)/6000 = **1,22** e 250 × (35,958 − 3,133)/6000 = **1,37**. A 375 MHz: **1,83-2,05**. Con VCPL 7000 a 250 MHz: **1,04-1,17**.

Uscita dei due modi: `PCIM diretto: t_x(8) fra 3.13 e 6.73 µs`, `TX_NS 3132.6857142857143 6729.02857142857`,
`byte di questa compilazione, VCPL di v.txt, con lo spostamento (VCPL 6000), PCIM diretto: 250 MHz 1.22-1.37, 375 MHz 1.83-2.05`,
`... senza spostamento (VCPL 7000), PCIM diretto: 250 MHz 1.04-1.17 ...`. Il `diff` fra python e awk sulle righe PCIM, con l'host, margini e lr10 è vuoto. Uscita 0 per tutti e due.

## 2. Ingressi sbagliati (domanda 1)

Formato: uscita di python [messaggio] | uscita di awk [messaggio].

| ingresso | python | awk |
|---|---|---|
| `--vcpl-da` file che non c'è | 2 [non si legge il file nonce.txt] | 2 [... in nonce.txt] |
| `--matrice` file che non c'è (con e senza vcpl-da) | 2 [nonce.txt] | 2 [nonce.txt] |
| vcpl-da con `vcpl 0` | 2 [... in vz.txt] | 2 [... in vz.txt] |
| vcpl-da con `vcpl -5` | 2 [vneg.txt] | 2 [vneg.txt] |
| vcpl-da con `vcpl_senza_sposta abc` | 2 [vabc.txt] | 2 [vabc.txt] |
| vcpl-da senza `coppie_da_4` | 2 [coppie_da_4 in vc7.txt] | 2 [vc7.txt] |
| vcpl-da cartella invece di file | 2 [dir.txt] | 2 [`awk: read error (Is a directory)`, il file non è nominato] |
| vcpl-da con `coppie_da_2 x ...` | 2 [vx.txt] | **0**, numeri uguali al caso buono |
| vcpl-da con `coppie_da_0` doppia e senza `coppie_da_7` | 2 [vdup.txt] | **0**, numeri uguali al caso buono |
| matrice senza `vcpl`, con vcpl-da buono | 2 [mnov.txt] | **0** (usa i VCPL di v.txt) |
| matrice con `vcpl 0`, con vcpl-da buono | 2 [mz.txt] | **0** |
| vcpl-da con fine riga CRLF | **0** | 2 |
| vcpl-da con `vcpl 6_000` | **0** (Python `int('6_000')` = 6000) | 2 |
| vcpl-da con `vcpl 06000` | **0** | 2 |
| **matrice con `coppie_da_0` doppia e senza `coppie_da_7`** | 2 | **0, numeri sbagliati**: 3,04-6,51 µs invece di 3,13-6,73 µs (si perde 7→0 = 1024 B) |
| **matrice con le 8 righe più una `coppie_da_7` ripetuta in fondo, tutta a zero** | **0, numeri sbagliati**: scrittore 320 B, 3,04-6,51 µs (vale l'ultima riga) | 2 |

## 3. Mutanti contro le prove (domanda 2)

`prova_otto.sh`:
- Presi (FALLITA): O1 awk senza il controllo nuovo di vcpl_da; O3 awk senza il taglio al nome del file; O4 python `da_altro = True`; O5 python senza il `try` sul file che non c'è; O9 awk con il messaggio che nomina la matrice al posto di vcpl_da.
- **Non presi (OK):**
  - O2: awk con `na < 1` al posto di `na != 8`. La prova toglie tutte le righe `coppie_da_` (senzac), mai una sola.
  - O6: python con il messaggio `MANCA: non si legge il file` senza il nome. La prova controlla il nome solo nel messaggio di awk: `o.txt` viene riscritto da awk prima del `grep`.
  - O8: awk con `mv1 !~ /^[0-9]+$/` nel controllo di vcpl_da (accetta VCPL 0). Si ferma lo stesso con 2 al controllo dopo, ma con il messaggio `... in m.txt`, cioè nomina la matrice invece di `zero.txt`. Comando eseguito: uscita 2, `MANCA: 8 righe coppie_da_ e i due VCPL in m.txt`. Il caso `zero.txt` della prova controlla solo l'uscita, non il nome.

`prova_misura.py` (contro mutanti di `misura.py`):
- A, senza il controllo dell'impronta: FALLITA, uscita 1, 0 cartelle rimaste.
- B, divisione salvata con un altro nome: `ERRATO: (b): la divisione salvata di A2 s2 non c'è`, FALLITA, 1, 0 rimaste.
- C, `vcpl_senza` si rompe (parte 3): `ERRATO: la prova si è rotta: ZeroDivisionError`, FALLITA, 1.
- D, `carica` senza il controllo di fnx_sha: FALLITA, 1.
- E, chiave `metodo` scritta con un altro nome (rottura nella parte 5, dopo la creazione della cartella): `la prova si è rotta: KeyError: 'metodo'`, FALLITA, 1, 0 rimaste.
- E2, uscita di misura non scritta: FALLITA, 1, 0 rimaste.

## 4. Rottura a metà (domanda 3)

- Una rottura dentro `corpo()` (Exception) diventa ERRATO, la prova stampa `PROVA MISURA: FALLITA`, esce con 1 e toglie le cartelle in `TEMP`. Provato con i mutanti C, E ed E2.
- KeyboardInterrupt nella parte 5: niente OK, uscita -2, cartelle tolte (`finally`).
- **Dice OK anche quando una parte non ha girato:** con il python di KaHyPar assente (mutante F: `py = '/nonce/python'`) stampa `KaHyPar non c'è: parte 5 saltata` e poi `PROVA MISURA: OK`, uscita 0. Così le prove della parte 5, compresa (b) corretta in questo giro, non girano e la prova risulta comunque OK. Il comportamento è scritto nel docstring ("se c'è") e nella riga stampata.

## Punti

**Confermati**
1. Sugli ingressi buoni otto.py e otto.awk danno gli stessi numeri: caso a mano nuovo e `prova_otto.sh`. I numeri tornano con il conto a mano.
2. Il nome del file da cui viene il VCPL è stampato giusto (`VCPL di v.txt`) da tutti e due, solo il nome senza la cartella.
3. File mancante, righe VCPL mancanti, VCPL ≤ 0, righe coppie mancanti nel file vcpl-da: uscita 2 in tutti e due, con il nome del file giusto (tabella sopra).
4. `prova_misura.py`: le rotture a metà danno FALLITA e uscita 1, le cartelle temporanee vengono tolte. Il controllo (b) prende davvero un'impronta tolta (mutante A) e un file salvato con un altro nome (mutante B).

**Rilievi**
- **MEDIO**: righe `coppie_da_` doppie nella matrice. Ognuno dei due modi accetta, con uscita 0 e numeri sbagliati, un file che l'altro ferma con 2:
  - awk: `coppie_da_0` doppia e `coppie_da_7` mancante, `nr` arriva a 8, t_x 3,04-6,51 invece di 3,13-6,73 µs;
  - python: una riga ripetuta in fondo, vale l'ultima (`v[x[0]] = x[1:]`), scrittore 320 B invece di 1024.
  
  Non è ALTO: `misura.py` scrive l'uscita con `'w'` e ogni chiave una volta sola (riga `open(x.uscita, 'w')`, ciclo `for o in range(F)`), quindi la catena normale non produce file così. Il difetto c'era già prima di questo giro.
- **BASSO**: con `--vcpl-da` i due modi non concordano su cosa è sbagliato. Python ferma con 2 una matrice senza VCPL o con VCPL 0 e un file vcpl-da con un numero non valido o con una riga doppia; awk li accetta. Non produce numeri sbagliati: i dati scartati non entrano nel conto.
- **BASSO**: CRLF, `6_000` e `06000` sono accettati da python e fermati da awk. Nessun numero sbagliato.
- **BASSO**: awk su un vcpl-da che è una cartella esce con 2, ma con l'errore di awk, che non nomina il file.
- **BASSO**: `prova_otto.sh` non prende tre mutanti (O2, O6, O8):
  - non controlla il nome del file nel messaggio di python;
  - non controlla il nome nel caso VCPL 0;
  - non prova un file vcpl-da a cui manca una sola riga `coppie_da_`.
  
  Il codice di oggi su quei casi è giusto (tabella), ma la prova non lo garantisce.
- **BASSO**: `prova_misura.py` dice OK con la parte 5 saltata quando manca il python di KaHyPar. È scritto, ma un "OK" che non ha fatto girare (b) e le misure sul caso a mano può essere letto come prova piena.

**Aperti**
- Se `misura.py` può scrivere una riga `ATTENZIONE` (conto mio diverso da parole_scambiate): `otto.py` la ignora. Lo deciderebbe un test con una matrice che ha quella riga, controllando se A2 vuole che otto si fermi. Non è nelle domande, non provato come errore.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 1 MEDIO, 5 BASSO.
