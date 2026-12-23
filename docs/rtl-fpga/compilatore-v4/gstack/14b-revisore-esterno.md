# Giro 14b: revisore esterno indipendente sul codice e sui risultati del compilatore v4 (23/12/2026)

**Conto: 0 critici, 1 alto, 0 medi, 1 basso. NON PULITO.**
L'alto è un buco nelle prove, non un errore del compilatore: il codice di oggi rispetta tutte le regole toccate. È "alto" perché la scala
ricevuta dà quel voto a "una prova non si accorge che una regola del piano non è rispettata". L'effetto sui programmi di oggi è zero.

Non ho letto altri file di `gstack/`. Nessun file del repo cambiato, tranne questo. Programmi di lavoro in `/tmp/rv-c4es`.

## Rilievi

### A1 (ALTO): tre regole del §3 del piano si possono togliere e tutte le prove restano verdi
Prova: copia del codice con una riga cambiata, poi `prove.py` della copia (`/tmp/rv-c4es/mut.py`, `corri.sh`).

| Regola del piano | Riga cambiata | Prove lanciate | Esito |
| --- | --- | --- | --- |
| §3.7 "I candidati restano su disco: nella seconda parte la scelta si fa sul periodo" | `compila4.py`, `compila_su_disco`, prima di `del parti`: si cancellano i `cand-*` non scelti | `mano divisione riparto uguale disco comando morti` | TUTTO BENE in tutte |
| §3.7 "errore con il motivo di ognuno" | `compila4.py`, `scegli`: `{motivi}` -> `{motivi[:1]}` | `mano divisione uguale caso disco comando` | TUTTO BENE in tutte |
| §3.6 costanti "prima la pipeline, poi la rete" | `registri4.py`, `scegli`: le due metà di `liberi` scambiate | `mano riparto uguale caso disco comando divisione` | TUTTO BENE in tutte |

- La prima è quella che conta. Con la riga cambiata PicoRV32 a 8 FPGA esce uguale (VCPL 666) ma restano 8 candidati su 24. Su lr10 i 48 candidati
  costano 4.081 s: se sparissero lo si scoprirebbe solo nella seconda parte. Neanche P8 lo vede: esegue solo i candidati scelti.
- Le altre due cambiano solo il testo dell'errore e il posto delle costanti: programma giusto, stesso VCPL.
- Oggi il codice le rispetta: 24 file `cand-*` su 24 per PicoRV32 e 48 su 48 in `/tmp/v4/p8/lr10.lavoro`.
- Correzione (tre controlli brevi e tre guasti in `GUASTI`): in `disco_uno`, un file `cand-p-passi-seme.pkl` per ogni candidato senza errore; in
  `limiti`, due semi e tutti e due nel messaggio; in `caso_uno`, nessuna costante nella rete se nella pipeline del core c'è ancora posto.

### B1 (BASSO): "conti uguali ai registri veri (642 riparti)" dice più di quello che la prova guarda
`RISULTATI` §1, riga "Prove mirate". `riparto_uno` (`veri`) confronta solo padroni, copie e arrivi dei `SEND`, come scrive il suo commento. Ingressi,
costanti e risultati non sono confrontati. Rifatto il confronto anche per quelli (`/tmp/rv-c4es/conti.py`, 500 circuiti di `caso(4s+3)`, 799 riparti): i posti degli
ingressi sono diversi in 694 riparti e quelli delle costanti in 558. È solo una stima, i registri veri si riscelgono dopo: nessun programma
sbagliato. Correzione: scrivere "padroni, copie e arrivi contati come quelli veri".

## Che cosa ho provato a rompere, senza riuscirci
- **Circuiti che il generatore delle prove non fa** (`gen.py`, `fuzz.py`): tutte le operazioni tranne le divisioni (che la legalizzazione rifiuta), valori fino a 400
  bit, memorie da 1 a 100 voci e fino a 70 bit, `next` costanti o di un altro registro, 1-8 FPGA, tori 1x1 ... 8x8, N 1-8, L 1-20, Rn da 1. Confronto
  con il chip **di partenza**: 2.437 programmi eseguiti, 0 diversi; 157 con il rimedio (a) e 127 con il (b).
- **Programmi finiti guastati a caso** (`muta.py`: campi, ordine, valori iniziali, posti, caselle, tabelle, larghezze, VCPL): 16.836 visti dal controllo. Dei
  non visti, 21 non girano (posto in un core che non c'è, o già scritto dall'host): li ferma `scrivi_file`, quindi il file non esce. Tutti gli altri
  non visti danno gli stessi risultati dell'interprete.
- **Rimedi dei registri a misura vera** (R 2.048, Rn 256; `press.py`): core da 3.355 registri della pipeline e da 446 della rete riportati nei limiti in un
  giro, programmi uguali all'interprete. Dove il chip è troppo pieno il compilatore si ferma con il motivo.
- **Altri guasti nel codice, presi:** ingressi nella parte della rete, 100 giri invece di 8, un margine solo, core lontani, gruppi del riparto tolti, sbilanciamento al
  30 %. Meno core di N con le memorie: tolto l'errore, le prove
  restano verdi, ma il controllo finale ferma il programma.
- **Guasti non presi, ma senza un effetto che conti:** `W` scritto 32.768 anche con N 1 (il limite resta fatto rispettare da `dividi._memorie`); posti sul toro scelti senza guardare
  il traffico (FPGA 0 del 64 core, seme 1: 3.596 invece di 3.603); un tipo solo di gruppo tolto dal riparto (`frozenset(chi[x])`).
- **Righe di comando vere** su PicoRV32 e Rocket: semi ripetuti o negativi, F 0, L 0, Rn 3, divisione di un altro F, nome da osservare che non c'è, meno core di N,
  Rocket senza `--osserva`: errore, o programma giusto. Un file che non esiste dà il testo d'errore di Python, ma uscita 1 e nessun programma.
- `esegui.py` si ferma se nella corsa non cambia niente; `esegui_grande.py` si ferma se nel programma ci sono letture anticipate.

## I numeri dei risultati
- **Rifatti e identici:** `caso` con 2.400 circuiti (ogni riga), `guasti` (56 righe su 56), VCPL di PicoRV32 (597, 616, 586, 666) e del Rocket piccolo (1.517, 1.220,
  1.731), FPGA 0 del 64 core con il seme 1 (3.603).
- **Letti nei file e giusti:** P7 (VCPL per FPGA, 935/193 e 937/194 registri, 3.190 e 3.195 istruzioni, 594 e 556 s), P8 (le tre righe della tabella, 488/174, 198 al
  massimo, 1.939, 48 su 48, 4.081 s, 1.093 s, 11,57 GB), o8-memorie 2.510-2.568, soglia da 3.601.
- **P7 con N 1** è stato compilato prima dell'ultima modifica di `controlla4.py` (06:10): ho ripassato il programma con il controllo di oggi, 0 errori in 8 FPGA e negli scambi.
  Con N 4 la corsa `--sposta`, fatta con il codice di oggi, dà gli stessi file (stesso sha256).
- Quello che non è verificato (velocità, core per FPGA, core v4, lr10 con un programma vero) è detto.

## Che cosa NON ho verificato
- Non ho rifatto le corse lunghe: compilazione di lr10, 300 cicli del 64 core, lr10 intero contro l'interprete, 3x3. Ho letto i loro log.
- La tabella dei giri di revisione (§4 dei risultati): rimanda a file che non dovevo leggere.
- Che modello e interprete di lr10 insieme non stiano in 14 GB: il log di quella corsa è stato sovrascritto.
