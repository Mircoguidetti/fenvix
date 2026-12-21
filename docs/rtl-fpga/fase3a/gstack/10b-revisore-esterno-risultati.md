# Fase 3a, revisore esterno 10b: RISULTATI.md della corsa del 21/12/2026

Revisore esterno indipendente (un'altra istanza di Claude). Ho ricevuto solo i file e la domanda. Non ho letto
`docs/rtl-fpga/fase3a/gstack/`. Non ho fatto commit, push né installazioni. I file temporanei sono in `/tmp/ris-esterno3/`.
C'è un'eccezione: `conto/prova_otto.sh` costruisce da sé la piattaforma finta in `/tmp/fnx-3a-otto`, un percorso scritto
nello script.

**Esito: PULITO.** Ho trovato zero errori CRITICI e zero ALTI provati. Ho trovato 4 rilievi BASSI.

## Come ho rifatto i conti

Ho scritto un programma mio, `/tmp/ris-esterno3/rifo.py`, diverso da `otto.py` e da `otto.awk`:
- i numeri li ho copiati a mano dalle righe di `risultati/corsa-21-12.txt`;
- la banda di M3 e M4 l'ho ricalcolata dai cicli (2.097.152 B / (41.625 × 4 ns) = 12,596 GB/s; 14,308 GB/s), con lo
  stesso risultato delle righe GB/s;
- W l'ho ricalcolato come 7 × ceil(2.545 × 2 / 64) × 64 = 35.840 B;
- il fattore massimo per lr10 l'ho trovato per bisezione invece che con la formula chiusa.

Ho anche eseguito i due programmi sulla corsa vera (`python3 conto/otto.py ...` e `awk -v dati=... -f conto/otto.awk ...`)
e la prova `bash conto/prova_otto.sh`, che ha stampato `PROVA OTTO: OK` (rc=0).

## Confermati (con il conto rifatto)

- **Righe grezze.** Le righe FNX sono 49 (da r. 4 a r. 52). Ci sono 3 blocchi `INIZIO_MISURA`/`FINE_MISURA|errori=0`. Non c'è
  nessuna riga `AVVISO`. `misura.c` r. 401 stampa un avviso se 0x14 ≠ 31, quindi la frase "nessun avviso su 0x14" è vera.
  Il numero di campioni torna con il codice: M1 e M2 10.000; M5 e M6 2.000 (r. 258, 282); M6 a 4 KB 200; M7 200 e 20
  (r. 337). M8 è una media su 100.000 barriere, con i thread fissati sulle CPU da 0 a 7 (r. 358).
- **Tabella MISURATI.** Tutti i valori tornano con le righe. L_w = (343 − 288 − 3) × 4 = 208 ns.
  - p99/p50: M1 1,0104; M2 1,178; M5 1,180; M6 1,734 e 2,166.
  - M6 a 4 KB: 4096 / 3260 = 1,256 GB/s. M7 a 64 KB: 65536 / 32880 = 1,993 GB/s.
  - Il massimo di M6 è 601.663.707 ns = 0,60 s. Il p99 è `v[1980]`, quindi sopra stanno al più 19 campioni (≤ 20).
  - Contatore della shell: 32.768 / 512 = 64.
  - 4 ns per ciclo: con in_volo = 1, 213.257 cicli × 4 = 853.028 ns, contro 857.582 ns misurati dall'host.
- **PCIM diretto.**
  - Il caso leggero dà 5.708 ns; il caso pesante 13.923 ns. Le parti: scrittura 2.712 ns, attesa 1.152-2.304 ns,
    lettura 1.844-3.996 ns.
  - Con i p99: 14.325 ns. Lo spazio fino a 14,68 µs è di 0,355 µs.
  - Margini: k 96: 1,073-1,473 a 250 MHz e 1,609-2,209 a 375 MHz; k 80: 0,905-1,243 e 1,358-1,865.
  - Per avere margine 1 con k 80 a 250 MHz, t_x deve restare sotto 11.622 ns. Al caso pesante mancano 2.301 ns.
    L'attesa in più vale 1,5 × 1.152 = 1.728 ns.
  - Rispetto al punto di 10 µs della fase 2 la differenza è di 3,92 µs. I margini 1,07 e 1,26 di
    `RISULTATI-fase2.md` r. 32 sono a 250 MHz.
- **Con l'host.**
  - Le formule seguono la sez. 5 del piano.
  - BAR4: 33.853-55.845 ns con M8; 12.052-34.044 ns con 1 µs; 13.052-35.044 ns con 2 µs.
  - XDMA: 57.649-71.661 ns; 35.848-49.860 ns; 36.848-50.860 ns.
  - Margini al più 0,103 e 0,154 con M8. Con la barriera attiva, a k 96 e 250 MHz: 1,164 e 1,115; a k 80 e 250 MHz:
    0,982 e 0,941. XDMA al più 0,008.
  - La frase "3 casi su 4" è giusta.
- **lr10.**
  - f = 5.120.000 / 1.541.605 = 3,3212. L'esponente è ln(34.865/3.291) / ln(1.470.854/32.565) = 0,6194, da cui
    f2 = 2,1034.
  - t_x con f = 3,32: 13.128-32.548 ns; con f2: 9.235-22.776 ns.
  - Margini con f = 3,32: 0,166-1,112 e 0,249-1,667 (k 96); 0,140-0,938 e 0,210-1,407 (k 80).
  - Fattore massimo trovato per bisezione: 4,038 e 1,186; 6,18 e 2,04; 5,388 e 1,724; 2,85 e 0,713. Tutti uguali al
    documento.
  - 32,55 − 14,68 = 17,87 µs.
- **Fonti.**
  - `a2-contatori-k96.txt`: la coppia (3, x) ha 2.539-2.545 parole; la somma è 17.788; i contatori sono 15.694 /
    34.865 = 45%; 2.048 / 2.545-2.539 = 80,5-80,7%.
  - `FRA-FPGA.md` r. 253: 3.291 parole; r. 11: 32.565 operazioni.
  - `REGISTRI.md` §4: A2 costa +1-2 g, gratis, e "aspetta la misura di t_x della fase 3a".
  - `PIANO-v3.md` r. 57: 14,68 µs. `PIANO-v4.md` r. 65: f2.48xlarge con quota a 192 vCPU. R4 nel piano: circa 2 g.
- **Costo.** Con il disco da 120 GB: 18 min = 0,674 € e 25 min = 0,936 €. Il caso tipico di `costo.py` (60 min,
  300 GB) dà 2,268 €. La divisione 5 + 15 + 2 + 10 + 28 è quella di `costo.py` r. 12.
- **Orari.** `minuti()` conta i minuti interi (r. 19). FINE cade fra 15:12:27 e 15:13:26, quindi lo spegnimento avviene
  al più verso le 15:28:26. Avvio più lavoro durano 1,9-2,9 min.
- **Barriera.**
  - `barriera.c` è corretta: l'ultimo thread azzera `arrivati` prima di far avanzare `giro`, e le operazioni sono
    sequenzialmente consistenti.
  - L'ho eseguita qui (Intel Xeon a 2,3 GHz, 4 core) in 5 corse con 4 thread. Barriera attiva: 587, 607, 687, 611 e
    711 ns. pthread: da 25.393 a 31.283 ns. Con 2 thread: 504 e 14.003 ns.
  - Questi numeri sono coerenti con "da 0,57 a 1,28 µs" e con "25-32 µs".
- **Programmi.**
  - `otto.py` e `otto.awk` danno righe uguali sulla corsa.
  - Il caso fatto a mano di `prova_otto.sh` l'ho rifatto: 7,87 e 17,78; 7,68 e 14,86; 18,20; 0,89 e 1,37; 19,18 e
    44,19 sono tutti giusti.
  - Le regole "chiamata con errori buttata", "vale l'ultima chiamata buona" e "L_w sotto zero messo a 0" sono uguali
    nei due programmi.
- **Etichette.** MISURATO, STIMATO, RIPORTATO e DICHIARATO sono coerenti con `dati.txt` e con le fonti. In particolare:
  VCPL MISURATO; obiettivo e lr10_x86 RIPORTATO; k, Δ_s, barriera attiva e lr10 STIMATO; orari di `raccogli.sh`
  DICHIARATO.

## Rilievi (tutti BASSI)

1. **BASSO: il riassunto in cima su lr10 dice più del dettaglio.** In "Cosa NON ha verificato", l'ultimo punto dice:
   "nel caso leggero si arriva all'obiettivo". Con f = 3,32, k 80 e 250 MHz il margine del caso leggero è 0,938, quindi
   sotto 1. Lo stampa anche `otto.py` (`lr10 64core-F8-k80 ... 250 MHz 0.14-0.94`). La sezione "lr10" dice
   correttamente "3 casi su 4". Con f2 = 2,10 invece tutti e 4 i casi leggeri stanno sopra 1: 1,098-1,952 (dal mio
   `rifo.py`). Correzione: scrivere "nel caso leggero si arriva all'obiettivo in 3 casi su 4 con f = 3,32 e in tutti
   con f = 2,10".
2. **BASSO: "la matrice toglie le due ipotesi più pesanti" non è vero.** Il punto 2 della sezione "lr10" dice "toglie
   le due ipotesi più pesanti del caso pesante (lettore più carico al massimo possibile, 35.840 B)". La matrice 8 × 8
   cambia solo R_i, cioè il lettore più carico. Non tocca k, l'attesa delle bandierine (α) né Δ_s: per questi la
   sezione "Cosa resta da misurare" chiede la f2.48xlarge. Ho misurato quanto pesa ogni ipotesi nel caso pesante
   (`rifo.py`):

   | Caso | k = 1,5 | R al massimo | attesa doppia | Δ_s |
   | --- | --- | --- | --- | --- |
   | 64 core | 4.506 ns | 3.229 ns | 1.728 ns | 404 ns |
   | lr10 con f = 3,32 | 10.715 ns | 10.724 ns | 1.728 ns | 404 ns |

   Quindi la matrice toglie una sola delle quattro ipotesi. Correzione: "toglie l'ipotesi del lettore più carico al
   massimo possibile (35.840 B)".
3. **BASSO: la citazione di R5 non è parola per parola.** RISULTATI scrive fra virgolette: "i suoi byte si stimano dal 64
   core in proporzione". `PIANO-3a.md` sez. 7 dice: "i suoi byte scambiati si stimano dal 64 core in proporzione, come
   fa già la fase 2". Il senso non cambia.
4. **BASSO: l'intestazione della tabella dice "mediana, p50" per tutte le righe.** M3 e M4 sono invece una sola corsa
   di 512 raffiche per punto (righe 34-43, nessun p50). M8 è una media, e questo nella tabella è scritto. Per M3 e M4
   manca la nota "una corsa, non una mediana".

Osservazione non contata come rilievo: il costo minimo "circa 18 min" non è proprio un minimo. Lo spegnimento più
presto possibile è alle 15:27:27, cioè 16,9 min dopo l'accensione, che fanno 0,64 € invece di 0,67 €. La differenza è
di 3 centesimi e il testo dice "circa".

## Aperti (non verificabili da me)

- "0,57-1,28 µs" e "25-32 µs" della barriera vengono in parte dalle revisioni 08 e 09, che non ho letto per regola.
  Il file `risultati/barriera-sviluppo-21-12.txt` da solo dà 0,57-0,83 e 27,0-30,7 µs. Le mie 5 corse stanno dentro
  l'intervallo dichiarato (0,59-0,71 e 25,4-31,3 µs).
- "Rifatti da capo dai revisori (08*, 09*)": non l'ho verificato, per la stessa regola. Il mio conto rifatto dà gli
  stessi numeri.
- Il disco "vero da 120 GB" non compare in nessun file grezzo del repo: viene dall'uscita di `lancia.sh`, che non è
  salvata. Sul costo pesa meno di 1 centesimo.
- Gli orari di `raccogli.sh` (15:35, "in spegnimento") e il controllo finale 0/0/0 sono DICHIARATI, come scrive il
  documento.
- Il registro AXI che manca nella taratura (`taratura.txt` r. 3) potrebbe spostare b(1) di qualche ciclo, cioè di
  qualche ns su L_w. Non l'ho misurato. Sul t_x vale meno dell'1%.
