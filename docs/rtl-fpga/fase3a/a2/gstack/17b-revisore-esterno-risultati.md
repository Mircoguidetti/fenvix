# A2, revisore esterno sui risultati (17b, versione del commit 17058264)

Revisore indipendente: ho ricevuto solo i file e le domande, non le conclusioni di chi ha scritto. Temporanei in
`/tmp/a2-ris4e/` (miei programmi: `rifai.py`, `sha.py`, `mutanti.py`, `contro.py`, e gli ingressi dei controesempi).
Non ho lanciato `misura.py`, `corse.sh` né `corse_extra.sh`; non ho scritto in `/tmp/a2/`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti il 22/12):**
  - in `docs/rtl-fpga/fase3a/` e `lab/rtl-fpga/fase3a/` HEAD (8ea2353b) è uguale a 17058264 (`git diff --stat` vuoto);
  - tutti i numeri di `RISULTATI-A2.md` rifatti con un mio programma (`/tmp/a2-ris4e/rifai.py`), che legge le 22
    uscite grezze e le 5 in più e rifà da sé byte a blocchi da 64 B, t_x (formula riscritta da me con gli ingressi
    della riga "Ingressi" di `otto`: scarto 0,00 ns rispetto all'ingresso del verdetto), margini, campi, scelta di
    oggi, giudizi, verdetto, rumori, scomposizione del guadagno, 375 MHz, VCPL senza spostamento, km1, parole,
    matrici, istruzioni, tabella delle divisioni in più;
  - `verdetto.py`, `controllo_verdetto.awk` e `righe.py` rilanciati: uscite identiche a quelle salvate;
  - `otto.py` contro `otto.awk` su 22 uscite + 2 capi di lr10: 24 su 24 uguali; `otto.py` ridà i 22 file di
    `a2-otto/` e i 5 `.otto` delle corse in più; `confronto_extra.py` ridà `confronto.txt`;
  - sha256 del FNX-IR impacchettato: `impacchetta()` rifatto in memoria (testo e testo riletto) = sha256 di
    `/tmp/a2/pk/a2.fnx` = `a451a2f9bd10dbab...`; 2.240 contatori in 140 registri;
  - `divisione_da_b.py` rilanciato su s2 e s3 (uscita in `/tmp/a2-ris4e/`): passa la sua prova su `div-oggi.pkl`
    e scrive file identici (confronto dei dizionari) a quelli usati in `/tmp/a2/divx/`; con una divisione di A2
    come B si ferma con 2;
  - `prova_controllo.sh`: OK; poi 19 mutanti miei dell'awk (`/tmp/a2-ris4e/mutanti.py`) e controesempi per quelli
    non presi.
- **NON verificato:** i 14 mutanti dell'awk citati nel documento (non sono nel repo che potevo leggere); la versione
  di `corse_extra.sh` che girò davvero il 22/12 (il file dice che dopo è stato cambiato, "ora", e c'è un solo commit);
  la simulazione di `uguali.py` (non rifatta, 9 min, solo letta l'uscita); le prove di `impacchetta.py` e di
  `misura.py`. Non ho letto `docs/rtl-fpga/fase3a/a2/gstack/`; una mia `grep` su tutto il repo ha mostrato per
  sbaglio qualche riga di 04b, 05b, 14b, 14c e 16c (km1 e "KaHyPar si ripete uguale"): non le ho usate come prova,
  ho rifatto quei controlli dai file della fase 2.

## Domanda 1: i numeri, le etichette e le frasi

### Confermati (rifatti, stessi numeri del documento)

- Verdetto: k 80 oggi (a) pesante 0,9984-1,0329, leggero 1,2008-1,2422; A2 (a) 1,2341-1,4281 / 1,4055-1,6264 meglio;
  A2 (b) 1,1306-1,4251 / 1,2905-1,6210 meglio. k 96 oggi (b) 1,0720-1,2237 / 1,2957-1,4718; A2 (a) 1,4111-1,5982 /
  1,6071-1,8201 meglio; A2 (b) 1,1981-1,2307 / 1,3675-1,4020 uguale. "A2 tiene" con il mio programma.
- Differenze 0,20 e 0,19; 0,20-0,43 e 0,19-0,53 (sez. 4).
- Scomposizione: solo t_x di A2 1,1300-1,1690 meglio (k 80), 1,2079-1,3850 uguale (k 96); solo VCPL di A2
  1,0904-1,2618 e 1,2468-1,4121, meglio. Sensibilità: con t_x tutti uguali, t_x di A2 = quelli di oggi, × 1,5 e × 2
  il verdetto resta "A2 tiene"; con × 2 il minimo di A2 (a) a k 80 è 0,908.
- Rumori: sa oggi 0,0183 / 0,0882, sa A2 0,0977 / 0,0963, sb 0,0341 / 0; prodotto 0,69 %.
- Tabella delle divisioni in più: tutti e 18 i numeri e i cali del VCPL (−13,4 %, −10,3 %, −21,9 %, −19,6 %, −8,3 %,
  −9,1 %: "da −8 % a −22 %"). `oggi-k96-su-oggi-s2.txt` è identico riga per riga a `oggi-k96-b-s2.txt` (km1,
  VCPL per FPGA, istruzioni, matrice), tranne intestazione, tempo e memoria: la divisione ricostruita è la stessa.
- km1 113.539 / 113.786 / 113.299 e 114.816 / 116.080 / 116.643; (b) uguale a k 80 e a k 96 (anche la matrice);
  in (a) 3 ordini con lo stesso km1, le stesse parole e la stessa matrice (1 matrice distinta per circuito).
- Nessuna `ATTENZIONE`, conto mio = compilatore in 22 su 22.
- Sez. 2: parole 34.865 / 20.165, contatori 15.694 / 994, scrittore 35.840 / 8.960 B (FPGA 3 in tutti e due),
  lettore più carico 9.792 / 5.632 B, medio 8.960 / 5.312 B, 140 registri nuovi, 10.315 parole strette; matrice di
  oggi uguale alla tabella; righe diverse solo la 3 e la 6, con i valori scritti; t_x 5,71-13,92 (fase 3a),
  5,73-10,82, 3,56-7,51; scrittura 2.713 → 834 ns; −3,1 e −3,3 µs; istruzioni 2.178.792 → 2.210.472 (+1,45 %);
  FPGA 3 5.135 → 4.124 e FPGA 2 4.605 a k 96; i 3 casi su 6 con VCPL a k 80 sotto k 96.
- Sez. 3: 375 MHz 1,85-2,44 / 2,12-2,73 (A2) e 1,50-1,86 / 1,60-2,21 (oggi); VCPL senza spostamento 5.719-5.888,
  4.584-5.164, 6.084-6.294, 5.376-5.948; 5.888 → 5.266 e 6.084 → 6.084; tabella di lr10 (tutti i numeri sono nei
  file `a2-otto/` e nell'uscita di `otto.py` senza `--matrice`).
- Testa: VCPL di oggi a0 = `fase2/numeri/dati.txt` r. 10-11 (6.084, 5.135); piano r. 15-16 dice 5.058 contro 5.376;
  3 riavvii e 1 limite di 2 h nel `corse.log`; mawk 1.3.4 è l'unico awk.
- "A2 k 96 (b) seme 2 ha riusato `div-A2-s2.pkl`... è la stessa che il seme 2 avrebbe rifatto": il file è uscito
  dalla corsa delle 01:56 (ora 02:01), riusato dalla corsa delle 02:58. Che KaHyPar con lo stesso seme ridia la
  stessa divisione lo mostrano i file della fase 2: km1 113539 e operazioni per FPGA uguali in
  `t8-64core-k80-sposta`, `-k80-riparato`, `-k96-sposta` e `-k96-senza-sposta`, e oggi a0 di A2 ridà i VCPL per FPGA
  della fase 2.

### Rilievi

- **BASSO 1 (frase che dice più dei dati), r. 155-157:** "Con la divisione rifatta (b) dipende da k: a k 96 no
  (A2 (b) 5.781-5.900 contro oggi (b) 5.135-5.798), a k 80 sì (5.009-6.252 contro 6.084-6.504)". In tutti e due i k
  i campi si sovrappongono (k 96: 5.781 < 5.798; k 80: 6.252 > 6.084). Con la regola dei campi del documento stesso
  sarebbe "uguale" in tutti e due i k. Si può dire solo che le medie vanno in versi opposti (k 80: 5.667 contro 6.298;
  k 96: 5.840 contro 5.532). Il verdetto non cambia.
- **BASSO 2 (regola del piano non seguita alla lettera):** il piano (sez. 3, r. 138-139) dice: "Un 'passa' va
  scritto con questo numero accanto". Invece il verdetto (r. 3) e "A2 passa a k 80 e a k 96" (r. 64) non hanno il
  numero "per caso" accanto: il numero arriva solo a r. 101-105. Il numero è giusto (12,57 % e 5,48 %, al più 5,48 %
  per il verdetto); manca solo nel punto dove il piano lo vuole.

Nessun numero sbagliato trovato; le etichette MISURATO e STIMATO sono giuste.

## Domanda 2: `controllo_verdetto.awk` e `prova_controllo.sh`

### Confermati

- L'awk rifà la regola della sez. 3: margini a 250 MHz a precisione piena con ciclo 1/27.810 Hz; oggi (b) = a0 + s2 +
  s3; campi min-max; meglio / peggio / uguale ("uguale" anche quando i campi si toccano); scelta di oggi con il minimo
  pesante più alto, poi il massimo, poi (a); passa se almeno una divisione è meglio nel pesante e non peggio nel
  leggero; "tiene" se passa a k 80 e a k 96. Ridà esattamente `a2-verdetto-controllo.txt`. I miei ingressi di prova
  danno sempre lo stesso esito con l'awk e con `verdetto.py`.
- Controlli in più dell'awk, non presenti in `verdetto.py` (VCPL intero, t_x ≤ 35.000 ns, riga vuota = fermo):
  sull'ingresso vero non cambiano niente.
- `prova_controllo.sh`: "PROVA CONTROLLO: OK". Prende 13 dei miei 19 mutanti: scelta con il minimo più basso, solo
  (b), ignorare k 96, leggero che deve essere meglio, pesante che basta non peggio, oggi (b) senza a0 (pesante e
  leggero), leggero confrontato con il pesante, a0 preso da a1, pesante e leggero scambiati, obiettivo sbagliato,
  massimo preso come minimo, e un mutante misto.

### Rilievi

- **MEDIO 1: tre mutanti dell'awk che cambiano l'esito su ingressi validi e normali non vengono presi.**
  `bash prova_controllo.sh` con l'awk cambiato dice comunque "PROVA CONTROLLO: OK" (`/tmp/a2-ris4e/mutanti.py`).
  Su un ingresso valido, che `verdetto.py` accetta, l'esito di ognuno cambia:

  | Mutante (riga dell'awk) | Ingresso (`/tmp/a2-ris4e/`) | `verdetto.py` e awk vero | Mutante |
  | --- | --- | --- | --- |
  | M8: `if (!passa && k == 96) tiene = 0` (non conta un "non passa" a k 80) | `solo96.txt`: A2 uguale a oggi a k 80, meglio a k 96 | piano B | A2 tiene |
  | M6: `if (dd == "a" && cp == "meglio" ...)` (conta solo la divisione (a)) | `solob.txt`: passa solo A2 (b), a tutti e due i k | A2 tiene | piano B |
  | M5: scelta di oggi con `lmin`/`lmax` (caso leggero) invece del pesante | `sceltaleggero.txt`: il pesante sceglie oggi (a) (minimo 1,10 contro 1,00), il leggero sceglierebbe (b) | A2 tiene | piano B |

  Nella prova mancano tre casi: "passa solo a k 96", "passa solo A2 (b)" e "il pesante e il leggero sceglierebbero
  divisioni di oggi diverse". Sono casi normali, non costruiti ai margini. Il voto è MEDIO e non ALTO perché l'awk
  vero è giusto: l'ho letto riga per riga, e il mio programma e `verdetto.py` danno lo stesso esito. Quindi il
  verdetto "A2 tiene" non cambia. Quello che è più debole del previsto è la prova del secondo conto.
- **BASSO 3: non sono presi nemmeno i mutanti sulle parità.** Sono tre: M1 (`amin >= omax`), M2 (`amax <= omin`) e M3
  (a parità piena di oggi vince (b)). Anche questi cambiano l'esito su ingressi validi:
  - `tocca.txt`: la riga A2 (a) a0 è uguale a quella di oggi con il margine più alto, sul file vero. L'esito giusto è
    "piano B", M1 dà "A2 tiene";
  - `tocca2.txt`: il leggero di A2 tocca il minimo di oggi. L'esito giusto è "A2 tiene", M2 dà "piano B";
  - `pari.txt`: oggi (a) e (b) hanno lo stesso campo pesante e un leggero diverso. L'esito giusto è "piano B", M3 dà
    "A2 tiene".

  Servono margini esattamente uguali, cioè righe con lo stesso VCPL e lo stesso t_x, quindi nella pratica è
  improbabile: per questo il voto è BASSO.

## Domanda 3: `divisione_da_b.py` e `corse_extra.sh`

### Confermati

- `divisione_da_b.py` fa ciò che dice. Ricava `anticipa` (FPGA dei `anticipa/<n>` in ordine di n) e `fpga_nome`
  (registri non `anticipa`) da `blocco_pozzo`, e scrive i campi che `misura.py` usa in (a): `blocco_pozzo` e
  `anticipa` in `fissa_per`, `fpga_nome` in `padroni_pacchi`, `fnx_sha` in `carica`. Prima prova la costruzione su
  `div-oggi.pkl`, poi controlla che A e B vengano dallo stesso FNX-IR e che B sia una divisione di oggi: rilanciato,
  con B = `div-A2-s1.pkl` si ferma con 2. Rilanciato su s2 e s3 dà file identici a quelli usati. La prova più forte
  è che oggi compilato sulla s2 ricostruita ridà tutta la compilazione di oggi (b) s2, non solo il VCPL.
- `corse_extra.sh` fa ciò che dice, se lo si lancia dalla cartella `fase3a`: costruisce le due divisioni se mancano,
  lancia le 5 compilazioni con nomi d'uscita e intestazioni giuste (`divisione a`, `id a0`), salta quelle già fatte,
  scrive il `.txt` solo con uscita 0, poi i `.otto` e `confronto.txt`. Rilanciati da me, `otto.py` e
  `confronto_extra.py` ridanno esattamente i file salvati. I `.log` non hanno errori.

### Aperti

- Che le 5 corse in più siano finite con uscita 0 si deduce dall'esistenza dei `.txt` e da log senza errori. Il
  `corse.log` salvato non ha righe "uscita", perché la versione di allora non le scriveva (il file lo dice). Lo
  deciderebbe solo la versione dello script che girò, che non è in git (`git log` di `corse_extra.sh`: un solo
  commit, 17058264).

## Altri punti aperti (non sono rilievi)

- **Perché scende il VCPL:** a k 96 a0 la FPGA 3 di A2 vale 5.058 prima dello spostamento ed è ancora la più lenta.
  Scende a 4.124 solo con lo spostamento tenuto (`spostate 3:5058->tenuto`). Oggi la stessa FPGA passa da 5.376 a
  5.135. Una parte del calo viene quindi dallo spostamento, che con A2 riesce meglio. La compilazione proposta in
  sez. 4 (impacchettare solo `mbus` o solo `sbus`) dovrebbe guardare la FPGA 3 sia con lo spostamento sia senza.
- L'awk si ferma con 2 su un t_x fra 35.000 e 35.958 ns e su una riga vuota, che `verdetto.py` accetta. Non cambia
  niente sull'ingresso vero, che arriva al più a 11.096 ns.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO.

- MEDIO 1: `prova_controllo.sh` non prende i mutanti dell'awk M5, M6 e M8 (scelta di oggi con il leggero, solo la
  divisione (a), "non passa" a k 80 ignorato). Su ingressi validi cambiano l'esito; controesempi in `/tmp/a2-ris4e/`.
- BASSO 1: r. 155-157, "a k 96 no, a k 80 sì" sul VCPL di (b), ma in tutti e due i k i campi si sovrappongono.
- BASSO 2: il numero "per caso" non sta accanto al "passa" (r. 3 e 64), come chiede il piano r. 138-139.
- BASSO 3: i mutanti sulle parità M1, M2 e M3 non vengono presi (controesempi `tocca`, `tocca2`, `pari`).
