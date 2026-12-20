# Piano B fatto: lotti a parole strette sul chip a 16 tile (20/12/2026)

Richiesta: Mirco, 20/12 16:35 UTC: portare il chip a 16 tile (Rocket + Gemmini) verso 2× contro Verilator con il
"piano B, parole strette" (`RISULTATO-16tile.md` §5 punto 2), partendo da `RISULTATO-tile-condiviso.md` (commit
c8caa615). Costo 0 €, niente AWS. Codice in `lab/rtl-fpga/luce-giro5-ia/strette/` (vedi il README lì); convertitore,
interprete, generatori del giro 3, 4 e del tile condiviso, banco e `fai.sh` usati da fuori, non cambiati.

**Cosa vendiamo e a chi** (`PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di
chip che usano Verilator. Qui non ci sono numeri di mercato.

Etichette: MISURATO (oggi, da noi), STIMATO (calcolo o modello nostro), RIPORTATO (altro file del repo o fonte terza),
DICHIARATO (detto dalla macchina o da un venditore, non controllato).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** lotti a parole strette a 4, 8 e 16 tile; correttezza contro i lotti di oggi (impronte di tutte le 16
  corsie e dump della corsia 1) e contro l'interprete della fase 1 (4, 8 e 16 tile, corsia 1, fino a 40.011 cicli); chip finti
  da 1 a 64 tile contro l'interprete, anche con tutte le forme larghe di `mul/div/mod`, `shrs` e confronti con segno
  visibili (`--larghe`); 5 errori messi apposta nel generatore e 11 nelle forme larghe, tutti scoperti dalla prova; velocità contro Verilator a 4, 8 e
  16 tile con 8 e 16 corsie, 3 serie per chip (15-19 corse), più un secondo modo di misura; stato toccato a ogni ciclo
  contato sul codice generato; dimensione del codice; quanto conta AVX-512 a 16 tile.
- Le 16 corsie del banco del giro 4 sono 4 test diversi (reset di 8, 9, 10, 11 cicli) ripetuti 4 volte: "impronte di 16
  corsie uguali" vuol dire 4 test diversi uguali, come nei RISULTATI di prima.
- **NON verificato:** una macchina diversa da questa (§1, attenzione); 4 core occupati insieme; i chip senza tile
  ripetuti (Gemmini 32×32 da solo, Rocket a 64 core) con le parole strette; la causa del guadagno con un contatore
  della CPU (`perf` non c'è: la lettura "memoria" è STIMATA da quanto stato si tocca).

## 1. Risposta breve

**Sì: a 16 tile i lotti a parole strette fanno 6,6× Verilator (mediana di 19 corse, 16 corsie; da 5,0 a 9,2×,
MISURATO), contro 2,1× dei lotti di oggi nelle stesse corse.** Con 8 corsie la mediana è 6,6×. Secondo modo (tempo
del processo intero preso da fuori): 6,3-6,5×. A 8 tile 6,0×, a 4 tile 4,5×.

- Risultati identici: uguali ai lotti di oggi e all'interprete (§3).
- Stato toccato a ogni ciclo, 16 corsie: 16 tile **13,7 MB** (8 tile 6,9; 4 tile 3,6), MISURATO sul codice
  generato (`stato_toccato.py`, `risultati/stato-toccato.txt`). Prima: 79,6 MB (8 tile 39,7; 4 tile 20,1), RIPORTATO
  da `RISULTATO-16tile.md` §4 (lotti del giro 4; il tile condiviso tocca le stesse parole, RIPORTATO da
  `RISULTATO-tile-condiviso.md` §1). È sotto la stima del piano (18-26 MB) perché i valori futuri
  R si copiano solo per i registri il cui valore futuro è un altro registro (§2).
- Codice: quasi uguale ai lotti di oggi (16 tile 5,05 MB contro 4,72; Verilator 29,9 MB).
- Il guadagno non dipende da Verilator: nella stessa corsa le parole strette vanno **3,2 volte** i lotti di oggi a 16
  tile (16 corsie, mediana di 19 corse), 2,5 a 8 tile, 2,1 a 4 tile.

**Attenzione, macchina diversa da ieri.** Qui `lscpu` dichiara 504 MiB di L3, 4 core, AVX-512 (DICHIARATO dalla
macchina virtuale). I lotti di oggi a 16 tile qui fanno 2,1× (ieri, su un'altra macchina, 1,13×; RIPORTATO da
`RISULTATO-tile-condiviso.md`). Per questo il numero più solido è il rapporto nella stessa corsa (3,2×), e su una
macchina come quella di ieri il risultato contro Verilator sarà più basso di 6,6× (STIMATO, non misurato: quella
macchina non c'è più). Una stima prudente: 1,13 × 3,2 = 3,6× (STIMATO: suppone lo stesso rapporto strette/oggi).

**Senza AVX-512** (B = 4, `-mno-avx512f`, 5 corse a 16 tile, `risultati/varianti-16g16.txt`): parole strette
2,95-3,06×, mediana 3,04×; lotti di oggi nelle stesse corse 0,87-1,16× (MISURATO **su questa macchina** con le
istruzioni AVX-512 spente; Verilator compilato con `-march=native`). Su una macchina come quella di ieri e senza
AVX-512 il numero può scendere sotto il 2×: con la stessa correzione prudente di sopra, 3,04 × 1,13 / 2,1 ≈ 1,6×
(STIMATO, non misurato). **Soluzione:** la strada AVX2 con istruzioni scritte a mano (§6 punto 2), che toglie il costo
delle conversioni generiche; con AVX-512 lo stesso passaggio (da conversioni generiche a istruzioni scritte a mano) vale
qui 6,82 / 4,04 = 1,7 volte (MISURATO, tabella del §4).

**Tempi contro la stima:** stima 3 giorni (STIMATO, da senior); fatto in circa 2,5 ore di lavoro mio (generatore,
prove, misure). Per la regola del progetto, un lavoro finito molto prima della stima si rilegge da capo: fatto (§5),
più la revisione gstack ed esterna sul codice intero.

## 2. Come è fatto

`genera_strette.py` è una copia cambiata di `tile/genera_tile.py` (che resta com'è). Differenze:

1. **Stato in quattro vettori** per larghezza: `T1` (1 byte per corsia, valori fino a 8 bit), `T2` (fino a 16), `T4`
   (fino a 32), `T8` (8 byte: fino a 64 bit, e le parole dei valori più larghi una dopo l'altra). Ogni tile ha la sua
   regione in ognuno dei quattro vettori, con la stessa disposizione.
2. **Solo i posti usati** ("compatte"): ingressi, registri, nodi salvati (letti da un altro pezzo, uscite, valori
   futuri, operandi delle scritture, sorgenti delle porte), porte dei tile e le copie R. I nodi che restano nelle
   variabili locali non hanno più un posto in memoria. Ordine: quello dei pezzi, cioè l'ordine di calcolo.
3. **I conti non cambiano**: restano le funzioni `op` del giro 3 e 4, sempre su vettori da 64 bit nei registri della
   CPU. Si converte solo quando si legge da `T1/T2/T4` (estensione con zeri) e quando si salva (si tengono i byte bassi).
   Così il rischio del piano (35,3% dei nodi con operandi di larghezza diversa, `RISULTATO-16tile.md` §5) non si
   presenta: non c'è da riscrivere 24 operazioni per 4 larghezze.
4. **Conversioni AVX-512.** Con `__builtin_convertvector` GCC 13 fa un'istruzione per corsia (MISURATO con `objdump`:
   `movzbl` + `vpinsrq` per ogni corsia) e il codice a 4 tile passava da 3,6 a 6,5 MB (`risultati/codice-varianti.txt`). Con B = 8 e AVX-512 si usano gli
   intrinseci `vpmovzxbq/wq/dq` (lettura) e `vpmovqb/qw/qd` (scrittura): un'istruzione per conversione, codice 3,6 MB.
   Senza AVX-512, o con `-DSTRETTE_GENERICO`, resta la forma generica (corretta, più lenta: §1 e §4).
5. **Fronte senza R quasi ovunque.** Prima: scritture delle memorie, R = tutti i valori futuri, registri = R. Ora:
   scritture delle memorie, R solo per i registri il cui valore futuro è un altro registro (MISURATO sul FNX-IR: 9.412
   registri su 49.663 a 4 tile, 37.636 su 196.171 a 16 tile), poi registri = valore futuro direttamente (nodi, ingressi e porte non cambiano nel fronte), poi i
   registri da R.
6. `leggi`/`scrivi` e `modello.mappa` usano un posto codificato: (indice della larghezza << 28) | posizione. Il banco
   del giro 4 e `fai.sh` vanno così come sono.

## 3. Correttezza (MISURATO)

| Prova | Esito | File |
| --- | --- | --- |
| 4 tile: impronte di 16 corsie e dump della corsia 1 dopo 2.000 cicli, contro i lotti di oggi | uguali, 50.244 parole | `risultati/correttezza-4g16.txt` |
| 4 tile: contro l'interprete, corsia 1, 14.011 cicli | 50.244 parole su 50.244 uguali | idem |
| 8 tile: impronte e dump dopo 16.000 cicli, contro i lotti di oggi | uguali, 99.644 parole | `risultati/correttezza-8g16.txt` |
| 8 tile: contro l'interprete, corsia 1, 16.011 cicli | 99.644 parole su 99.644 uguali | idem |
| 16 tile: impronte di 16 corsie dopo 40.000 cicli contro quelle già nel repo (lotti vecchi, uguali all'interprete) | 16 su 16 uguali | `risultati/correttezza-16g16.txt` |
| 16 tile: contro l'interprete, corsia 1, 40.011 cicli | 198.444 parole su 198.444 uguali (4.584 s, 11,2 GB) | idem |
| chip finti, 10 cicli, ogni ciclo tutte le uscite e tutti i registri di 16 corsie: B = 8 con AVX-512, 1, 2, 3, 16, 23, 30, 64 tile, pezzi da 7 e 1.000 nodi, semi 0-9 (140 casi); pezzi da 1 nodo, 3 e 23 tile (10); B = 4, 2, 23, 64 tile (30); B = 8 generico, 2, 30, 64 tile (15) | **195 casi su 195 uguali** | `risultati/prove-chip-finti.txt` |
| --larghe: chip finti con un nodo per ogni forma larga in ogni tile e fuori (`mul/div/mod` e confronti con segno a 65, 100, 127 bit; `shrs` a 65, 127, 128, 165, 200 bit) più quelle casuali, ogni nodo largo visibile; 10 cicli, 16 corsie: B = 8 con AVX-512, 1, 3, 16 tile, pezzi da 7 e 1.000 nodi, semi 700-705 (36 casi); B = 4 e B = 8 generico, 3 e 16 tile, semi 700-702 (12). Nei 18 chip a B = 8: 4.701 nodi larghi, 4.701 visti dalla prova (`conta_larghe_finti.py`) | **48 casi su 48 uguali** | `risultati/prove-larghe.txt` |
| --larghe: 11 errori messi apposta nelle forme larghe (ognuna delle 9 operazioni fino a 127 bit scritta come un'altra; `shrs` fino a 127 e da 128 bit senza spostamento), semi 700-705, 3 tile | **tutti e 11 scoperti, in 6 semi su 6** | `risultati/mutanti-larghe.txt` |
| 5 errori messi apposta nel generatore (valori troncati, nodo non salvato, niente R, porte non ricopiate prima del fronte, scritture dopo i registri) | tutti e 5 scoperti, in 8, 6, 6, 10 e 1 semi su 10 | `risultati/mutanti.txt` |

I chip finti (`prova_strette.py`) hanno la forma dei chip veri: parte fuori prima e dopo i tile, porte, costante
diversa per tile (come il numero dell'hart), secondo turno dei tile, memorie dei tile, registri che prendono il valore
di un altro registro, di un valore di fuori o di un registro di un tile, valori da 1 a 200 bit, tutte le operazioni
(di base `mul/div/mod`, `shrs` e i confronti con segno solo con operandi fino a 64 bit; le loro forme larghe del giro 4
sono provate in due modi: `mul`, `shrs`, `slt` e `sgt` larghe sono nei chip veri, che a 16 tile ne hanno 1.264 nodi,
`mul` a 73 e 106 bit, `shrs` a 65, 78 e 165 bit, `slt`/`sgt` a 65 bit, e quindi passano dal confronto con l'interprete
qui sopra; `div/mod` e `sle` nei chip veri non ci sono a nessuna larghezza e `sge` solo stretta (MISURATO,
`conta_larghe.py` → `risultati/operazioni-larghe.txt`): tutte e 10 le forme larghe sono provate con
`prova_strette.py --larghe`, che in ogni tile e nella parte fuori mette un nodo per ogni operazione a 65, 100 e 127 bit
(`shrs` a 65, 127, 128, 165 e 200 bit, con quantità larga o stretta) e rende visibile ogni nodo largo (uscita se di
fuori, registro del tile se di un tile): nei 18 chip dei semi 700-705 sono 4.701 nodi larghi e la prova li vede tutti
(`conta_larghe_finti.py`); un errore messo apposta in ognuna delle 10 operazioni larghe viene scoperto
(`mutanti_larghe.py`); vedi le righe "--larghe" della tabella, `risultati/prove-larghe.txt` e
`risultati/mutanti-larghe.txt`);
dopo il giro 1 di revisione anche nodi di fuori dopo l'ultimo turno dei tile (turno 4) letti dai tile come valore
futuro (con la prova di prima l'errore "porte non ricopiate prima del fronte" non si vedeva: 0 semi su 10).
I programmi dei revisori del tile condiviso (23, 30 e 64 tile) non sono nel repo: questi li sostituiscono.

## 4. Velocità

Tutte sul core 2, corse alternate (Verilator, poi lotti di oggi e strette con 8 e 16 corsie), con le altre prove
ferme (SIGSTOP) durante le misure. Lotti in cicli × corse / s, cioè 8 o 16 test insieme (come nei RISULTATI di prima).
Tabella intera: `risultati/tabelle.txt` (da `tabelle.py`); corse: `risultati/misura-*-[abc].txt`.

| Chip | Corse | Verilator cicli/s (mediana) | Lotti di oggi, 16 corsie | Strette, 16 corsie | Strette, 8 corsie | Strette / oggi, stessa corsa |
| --- | --- | --- | --- | --- | --- | --- |
| 4 tile | 15 | 2.878 | 1,47-3,07, mediana 2,10 | 3,09-5,68, mediana **4,49** | mediana 4,57 | 2,13 |
| 8 tile | 17 | 1.045 | 1,67-3,28, mediana 2,31 | 4,18-8,37, mediana **5,96** | mediana 5,89 | 2,50 |
| 16 tile | 19 | 671 | 1,63-3,05, mediana 2,11 | 5,02-9,23, mediana **6,62** | mediana 6,64 | 3,20 |

- Le mediane delle tre serie sono vicine (16 tile, 16 corsie: 6,72, 6,54, 6,62).
- Secondo modo (`../misura_esterna.sh`, tempo del processo intero con avvio, 3 corse): 4 tile 4,38-4,40×, 8 tile
  5,49-5,90×, 16 tile 6,31-6,49× (`risultati/esterna-*-strette.txt`).
- Il vantaggio cresce con il chip: il codice di Verilator cresce con i tile (7,9, 15,2, 29,9 MB), quello dei lotti
  quasi no (3,6, 4,1, 5,1 MB).

**Quanto conta AVX-512 a 16 tile** (5 corse, 16 corsie, `risultati/varianti-16g16.txt`, mediane):

Codice: `size`, `risultati/codice-varianti.txt`.

| Lotti | Codice | Rapporto con Verilator |
| --- | --- | --- |
| strette B = 8 con AVX-512 | 5,05 MB | 6,82 |
| strette B = 8, conversioni generiche | 9,67 MB | 4,04 |
| strette B = 4 senza AVX-512 (`-mno-avx512f`) | 7,49 MB | 3,04 |
| lotti di oggi B = 4 senza AVX-512 | 3,99 MB | 1,13 |

## 5. Rilettura da capo (lavoro finito molto prima della stima)

Ho riletto tutto il generatore e la prova. Trovato e corretto prima delle revisioni:
- la prova non aveva il secondo turno dei tile (nodi del tile che leggono valori di fuori calcolati dopo il primo
  turno, come i 38 nodi per tile del chip vero): aggiunto;
- i registri dei tile avevano larghezze tutte diverse, quindi quasi mai "valore futuro = un altro registro" (il caso
  delle copie R): ora larghezze ripetute; l'errore "niente R" ora si vede (prima in 1 seme su 10);
- file `.cpp` di una generazione vecchia nella stessa cartella finivano nell'eseguibile (`fai.sh` compila tutti i
  `.cpp`): ora il generatore si ferma se la cartella ne ha già (dopo il giro 1: anche con cartelle `obj_*` o eseguibili
  `lotti_*`, perché `fai.sh` collega tutti gli oggetti vecchi);
- il programma C++ della prova era una funzione enorme (3,3 GB di g++ a 64 tile, memoria piena): ora usa tabelle;
- la prima prova di velocità a 4 tile aveva il codice quasi doppio (6,5 MB) per le conversioni di GCC: ora AVX-512.

## 6. Prossimi passi (a 0 €)

1. Le parole strette valgono anche per i chip senza tile ripetuti: provarle con `genera_lotti_pezzi.py` del giro 4
   sui chip del giro 5 (Gemmini 32×32) e sul Rocket a 64 core. Stima 0,5 giorni (STIMATO: la disposizione per
   larghezza è la stessa, senza le regioni dei tile).
2. Strada AVX2 con intrinseci per le CPU senza AVX-512 (oggi 3,0×, con le conversioni generiche): `vpmovzx` esiste
   anche in AVX2, le scritture strette no (serve un `vpshufb`). Stima 0,5 giorni (STIMATO).
3. Rimisurare su una macchina con meno L3 quando ce n'è una gratis: qui il numero assoluto dipende dalla cache.

## Revisione

Regole: skill gstack `review` completa (`--all-specialists`, sola lettura; gstack c2a5f2a in `/tmp/gstack`, i programmi
`gstack-*` non installati perché manca bun: modo ridotto, specialisti fatti dal revisore stesso uno per uno; Codex
non c'è) + revisore esterno nuovo (un'altra istanza di Claude, solo i file e la domanda). Solo rilievi provati, con voto.

**Giro 1** (commit `2f35454f`, codice intero).
- gstack `review`: **pulito**, 0 CRITICO, 0 ALTO, 3 MEDI, 1 BASSO. 12 specialisti più l'audit dei casi limite. Ha
  rifatto le prove con chip suoi (32 casi scritti a mano: uscite dai tile, rotazioni di registri fra fuori e tile, nodo
  di fuori nel turno 4, valori da 100 bit, anche con -O3, B = 4 e conversioni generiche): tutti uguali all'interprete.
- Revisore esterno: **pulito**, 0 CRITICO, 0 ALTO, 2 MEDI, 3 BASSI. Ha rigenerato i lotti a 4, 8 e 16 tile dal
  commit (identici a quelli misurati), rifatto le impronte (uguali), 40 chip finti suoi con forme in più (0
  differenze), i mutanti (stessi numeri) e tutte le mediane (uguali).
- Confermati da tutti e due: correttezza (nessun controesempio), tutti i numeri delle tabelle, le dimensioni del
  codice, lo stato toccato, i registri con R.
- Corretti (con la prova):
  - MEDIO (gstack): il mutante "porte non ricopiate prima del fronte" toglieva tutte e due le chiamate a `porte()`
    (`str.replace` su un testo che compare 2 volte); quello vero non era scoperto (0 su 10), perché i chip finti non
    avevano nodi di fuori dopo l'ultimo turno dei tile. Corretto: `cambia` controlla che il testo compaia una volta;
    i chip finti hanno ora una catena fuori (turno 2) → tile (turno 3) → fuori (turno 4) → valore futuro di un registro
    di ogni tile. Ora il mutante vero è scoperto in 10 semi su 10. Nei chip veri non cambia niente (turni 0-3).
  - MEDIO (tutti e due): il documento chiamava MISURATE l'interprete a 16 tile e i chip finti fino a 64 tile mentre
    erano ancora in corsa, e i file non c'erano. Ora sono finiti e salvati (`risultati/correttezza-16g16.txt`,
    `risultati/prove-chip-finti.txt`).
  - MEDIO (gstack): il blocco contro le generazioni vecchie guardava solo i `.cpp`; con `.o` vecchi `fai.sh` dava in
    silenzio un eseguibile misto (prova del revisore: impronte diverse senza errori). Ora il generatore si ferma anche
    con cartelle `obj_*` ed eseguibili `lotti_*`. I chip misurati non erano toccati (oggetti tutti più nuovi di
    `lotti.h`, tanti `.o` quanti `.cpp`, controllato dal revisore).
  - MEDIO (esterno): "anche su CPU senza AVX-512 si resta sopra il 2×" valeva solo su questa macchina; con la
    correzione prudente viene circa 1,6× (STIMATO). Ora scritto così, con la soluzione (strada AVX2).
  - BASSI: 79,6 / 39,7 / 20,1 MB ora RIPORTATI (non MISURATI); dimensioni del codice delle varianti e `objdump` in
    `risultati/codice-varianti.txt`; il dump confrontato con l'interprete ora è scritto nei file di correttezza;
    scritto che le 16 corsie sono 4 test diversi ripetuti.
- Aperti: nessuno.

**Giro 2** (diff `2f35454f..9cba5689` nel contesto di tutto il lavoro, due revisori nuovi).
- gstack `review`: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO. 12 specialisti e audit dei casi limite fatti dal
  revisore stesso. Ha rifatto i mutanti (stessi numeri, quello delle porte 10 su 10), controllato i turni dei chip finti
  (fuori 0, 2, 4; tile 1, 3), provato il blocco sui file vecchi, 57 chip suoi (pezzi da 1 a 1.000 nodi, 2-16 tile,
  B = 8, B = 4, generico, -O3): 0 diversi; lotti a 4 tile rigenerati identici; 22 righe di `prove-chip-finti.txt` rifatte
  identiche; tutte le tabelle rifatte identiche.
- Revisore esterno: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO. 20 chip suoi con forme in più (operazioni larghe a
  73 e 146 bit, catene di registri, memoria di fuori scritta dai tile): 0 diversi; 4 tile contro l'interprete sulle
  corsie 2 e 3 dopo 600 cicli: uguali; le varianti senza AVX-512 danno le stesse impronte; stato "prima" ricontato da lui
  (circa 80,5 MB).
- Corretto: BASSO (esterno), "tutte le operazioni" nella prova: le forme larghe di `mul/div/mod`, `shrs` e dei confronti
  con segno non sono nei chip finti. Ora scritto, con i nodi larghi del chip vero contati (`operazioni-larghe-16g16.txt`, ora `operazioni-larghe.txt`).
- Osservazioni non contate (gstack): la catena forzata del turno 4 copia in pratica `reset`; il mutante "scritture dopo
  i registri" si vede in 1 seme su 10 (già scritto); la mediana senza AVX-512 è 3,035 (scritta 3,04).
- Aperti: nessuno.

**Giro 3** (diff `9cba5689..913e6b1b`, due revisori nuovi).
- gstack `review`: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.
- Revisore esterno: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSI.
- Corretti (con la prova):
  - BASSO (tutti e due): il testo diceva che le forme larghe di `div/mod` e `sle`/`sge` erano provate sui chip veri, ma
    i chip veri non ne hanno (0 `div/mod` e 0 `sle` a qualsiasi larghezza, `sge` solo stretta). Ora §3 separa le forme
    larghe presenti nei chip veri (`mul`, `shrs`, `slt`, `sgt`) da quelle provate con `prova_strette.py --larghe`:
    48 casi su 48 uguali, con 202 nodi larghi di tutte e 10 le operazioni nei chip finti (senza `--larghe`: 0).
    Questa correzione non bastava: vedi il giro 4.
  - BASSO (esterno): il file dei conteggi non aveva il programma nel repo. Ora `conta_larghe.py` (chip veri,
    `risultati/operazioni-larghe.txt`, a 4 e 16 tile) e `conta_larghe_finti.py` (chip finti).
- Aperti: nessuno.

**Giro 4** (commit `2de3877b`, due revisori nuovi).
- gstack `review`: **non pulito**, 0 CRITICO, 1 ALTO, 0 MEDIO, 0 BASSO.
- Revisore esterno: **non pulito**, 0 CRITICO, 1 ALTO, 0 MEDIO, 1 BASSO.
- Confermati da tutti e due: senza `--larghe` i chip finti sono identici a prima (80 e 200 chip confrontati); i conteggi
  sui chip veri (`operazioni-larghe.txt`, sha256 dei chip uguali a `prepara-*.txt`); i 202 nodi larghi; le righe di
  `prove-larghe.txt` rifatte uguali.
- Corretti (con la prova):
  - ALTO (tutti e due, stesso rilievo): con `--larghe` solo 12 dei 202 nodi larghi arrivavano a un valore confrontato
    (uscite e registri); un errore messo apposta in `divu`, `divs`, `mods` o `sle` larghe passava la prova (18 casi su
    18 uguali). Quindi "provate con `--larghe`" non era vero per quelle forme. Corretto: con `--larghe` ogni tile e la
    parte fuori hanno un nodo per ogni forma larga, fatto con operandi che cambiano a ogni ciclo, e ogni nodo largo è
    visibile (uscita se di fuori, registro del tile se di un tile). Ora 4.701 nodi larghi su 4.701 sono visti dalla
    prova (`conta_larghe_finti.py`, che ora conta anche il cono di ciò che si confronta); 48 casi su 48 uguali;
    `mutanti_larghe.py`: 11 errori nelle forme larghe, tutti scoperti in 6 semi su 6. Senza `--larghe` i chip finti
    restano identici a prima (80 chip, semi 0-9 e 700-705, 1/2/3/16/23 tile: 0 diversi).
  - BASSO (esterno): "fino a 127 bit" e "`shrs` fino a 200 bit" erano solo i limiti del generatore; le larghezze vere
    erano 65-100 bit e nessuno `shrs` da 128 bit in su. Ora le forme sono messe apposta a 65, 100, 127 bit e `shrs` anche
    a 128, 165, 200 bit (larghezze contate in `risultati/prove-larghe.txt`).
- Osservazione non contata (gstack): nei chip finti di base solo circa il 25% dei nodi arriva a un valore confrontato;
  le forme strette hanno comunque centinaia di nodi visti per operazione. `conta_larghe_finti.py` ripeteva a mano i
  limiti: ora usa `attiva_larghe()` di `prova_strette.py`.
- Aperti: nessuno.

**Giro 5** (commit `269154a2`, due revisori nuovi).
- gstack `review`: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO. Ha contato 4.701 nodi larghi su 4.701 che sono
  direttamente un'uscita o il valore futuro di un registro, nessuno costante; 32 errori suoi, uno per ogni coppia
  (operazione, larghezza) delle forme messe apposta, su un seme nuovo (730): 32 su 32 scoperti; `mutanti_larghe.py`
  rifatto (11 su 11) e i "nodi cambiati" ricontati identici; 156 chip senza `--larghe` identici a quelli di `2de3877b`.
- Revisore esterno: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO. Ha rifatto i 36 casi a B = 8 (identici al file) e 2
  dei 12 a B = 4 e generico; gli 11 errori su 3 semi (tutti scoperti) più 6 suoi sul segno (`divs→divu`, `slt→ult`, …),
  tutti scoperti in 6 semi su 6; 336 confronti dei chip senza `--larghe` con tre commit di prima: 0 diversi.
- Note non contate: la quota dei nodi di base che arriva a un valore confrontato è 28,7% (scritto "circa 25%");
  `mutanti_larghe.py` scrive in una cartella fissa, `/tmp/mutanti_larghe/`.
- Aperti: nessuno.

**In tutto: 5 giri.** Rilievi per giro (gstack + esterno): giro 1, 0 CRITICO, 0 ALTO, 5 MEDI, 4 BASSI; giro 2, 1 BASSO;
giro 3, 3 BASSI; giro 4, 2 ALTI (lo stesso rilievo dai due), 1 BASSO; giro 5, nessuno. Esito dell'ultimo giro: pulito.
