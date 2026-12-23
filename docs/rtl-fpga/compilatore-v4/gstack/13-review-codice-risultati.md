# Review del codice e dei risultati del compilatore v4, prima parte (giro 3, 23/12/2026)

Skill gstack `review`, "full review" con `--all-specialists` (specialisti fatti uno dopo l'altro da chi scrive), su tutti i file di `lab/rtl-fpga/compilatore-v4/`
(non in git: il diff sono i file interi) e su `RISULTATI-compilatore-v4.md` contro `risultati/`. Piano: `PIANO-compilatore-v4.md`. PR type: application.
Il revisore esterno è un altro rapporto; `12b` non l'ho letto.

**Esito: 0 critici, 1 alto, 2 medi, 4 bassi. NON PULITO.**

In breve: **nessun programma sbagliato trovato**, e il compilatore fa quello che dice il §3. Le correzioni del giro 2 funzionano. L'alto è una riga falsa del
documento (il numero di processi in P7): è alto per la regola dei voti ("un risultato scritto è falso"), ma tocca solo un tempo di compilazione.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo (al più 2 processi, `ulimit -v 4000000`):** `prove.py` mano, comando, divisione, uguale (400), caso (gli stessi 2.400, stessi numeri del documento, più 1.000
  semi nuovi), morti con PicoRV32 e 3x3, riparto, disco (400 semi nuovi), i 45 guasti (tutti presi); 24 guasti miei; 3x3 di lr10 con lo stato morto tenuto, compilato ed eseguito;
  `esegui_grande.py` sul 3x3 giusto e su 5 programmi guastati; il controllo di oggi sul programma P7 con N 1; `rocket_piccolo.py`.
- **Riletto contro i file:** tutti i numeri delle tabelle di P1-P8, i VCPL scelti, i registri, i programmi più lunghi, la regola dei due passi, le citazioni di `o8-memorie` e
  `divisione-urgenti`, i conti dei giri 1 e 2 (non `12b`). Tornano, tranne A1 e B4.
- **NON verificato:** il 64 core e lr10 ricompilati o rieseguiti (troppo grandi per i limiti di questa revisione: letti log e rapporti); il firmware intero di PicoRV32; che modello e
  interprete di lr10 insieme non stiano in 14 GB (nessun file lo mostra).
- File di prova in `/tmp/rv-c3gs/`. Il codice non è cambiato durante la revisione (`cmp` con la copia dell'inizio).

## ALTO

### A1. "Compilazione, 2 processi: 594 s e 556 s" è falso: erano 3 (`RISULTATI-compilatore-v4.md:57`)
- `/tmp/v4/catena.sh:9` lancia N 1 con `--processi 3`.
- I log lo dicono da soli. In `p7-c64-n4.txt` i 24 lavori sommano 882 s, e fra il fronte (233 s) e il controllo (25 s) ne passano al più 336: 882 / 336 = 2,6, con 2 processi non si può.
  Lo stesso N 1: 811 / 309 = 2,6. E in tutti e due la FPGA 2 finisce per prima, prima della 0 e della 1.
- Con 2 processi c'è solo `p7-c64-n4-sposta.txt`: 764 s, spostamento compreso.
- **Correzione:** "3 processi" nella riga 57.

## MEDI

### M1. P4 è scritta "passa", ma metà non è stata fatta e non è detto (`RISULTATI-compilatore-v4.md:30`, `:3`; piano §4, P4)
Il piano chiede "3x3 **con e senza**" lo stato morto, "stesse uscite". In `risultati/` c'è solo il 3x3 senza (12.474 registri); né la riga di P4 né "NON verificato" lo dicono.
- L'ho fatta io: `compila4.py dt.fnx --F 8 --toro 6x6 --semi 1 --tieni-stato-morto` → 0 errori, VCPL 3.399; `esegui.py` 100 cicli → UGUALE, 13.607 registri (1.517 cambiano) e 775 memorie.
  Quindi **la prova passa**: manca solo dal documento. Per questo è medio e non alto.
- **Correzione:** rifarla, salvare i due log in `risultati/` e aggiungerla alla riga di P4.

### M2. I "due conti" del riparto si possono confondere e le prove restano verdi (`registri4.py:143`, `prove.py:326-330`)
`riparto_uno` dice di "ricontare tutto da capo", ma riconta con `K._posti`, la funzione che deve provare: se `_posti` sbaglia parte, sbagliano insieme.
- Guasto mio: le copie contate nella pipeline (`(1, 1)` → `(0, 1)`). Mano, divisione, morti, uguale, caso (2.000), riparto (600), disco e comando: **TUTTO BENE**.
  I rifiuti "nessun rimedio" o "dopo 8 giri" salgono però da 241 a 275 e il rimedio (b) riesce 65 volte invece di 98. Sfugge anche contare gli arrivi nella pipeline (`:144`; rifiuti 250).
- Non esce un programma sbagliato: un chip che ci sta viene rifiutato. Stesso voto di M1 del giro 2, stessa regola del §3.6.
- **Correzione, provata (`posti3.py`):** dopo il riparto rifare `tempi.nodi` con la divisione nuova e confrontare padroni e copie veri (`P.padrone`, `P.copie`) con quelli di `_posti`, per le
  parole il cui `next` è scritto da un'istruzione. Codice di oggi: 0 differenze su 474 riparti; col guasto: 402 su 509. Più il guasto in P6.
- Per le parole con `next` costante, di stato o d'ingresso `_Conti` non segue il padrone che cambia (530 casi). Non costa niente: col padrone vero i compilati restano 1.720 su 2.000.

## BASSI

### B1. Lo spostamento può fermarsi dopo la prima FPGA e nessuna prova lo vede (`compila4.py:162-173`, `prove.py:149-155`)
Guasto mio: `fai` solo la prima volta. Tutte le prove verdi, perché `caso_uno` guarda che le FPGA provate siano quelle giuste, non che il giro finisca al momento giusto. Sul 3x3 si vedrebbe
(`p3-3x3-f8.txt`: dopo la prima la macchina è a 2.071, alla fine a 1.996). **Correzione:** in `caso_uno`, se l'ultima FPGA provata è scesa, alla fine la più lenta deve essere fra quelle provate.

### B2. `prove.py comando` resta appeso se la compilazione si ferma subito (`prove.py:493`)
`while 'seme' not in p.stdout.readline()`: a fine file `readline` dà `''` per sempre. Prova: `main` di `compila4.py` che esce subito → fermo dopo 25 s al 100 % di CPU, senza un messaggio.
**Correzione:** uscire dal giro quando la riga è vuota e segnare la prova come sbagliata.

### B3. Su disco il controllo può ricevere parametri sbagliati senza che si veda (`compila4.py:306`)
Guasti miei: `1` al posto di `o.N`, oppure `False` al posto di `not o.tieni_parole`: tutte le prove verdi. Così sui chip veri il controllo non guarderebbe più i posti delle memorie, o le parole
non lette. Oggi i parametri sono giusti. **Correzione:** due guasti doppi in P6 con `disco_uno`, come quelli già scritti per gli errori persi (memorie nei primi core; parole tenute).

### B4. Piccole cose nel documento (`RISULTATI-compilatore-v4.md:30` e tabella di P3)
- "Stesso testo su 60 circuiti a caso": sono 57; gli altri 3 sono rifiutati perché non resta stato (`prove-morti.txt`: 61 uguali = 57 + 2 chip + 2 prove di `--osserva`; 3 rifiutati).
- Il segno di fine del Rocket (0xc0ffee01, 0x2d13de8) e "N 4, 3 semi" di PicoRV32 sono veri (rifatto il primo, letti i rapporti in `/tmp/v4/pico`), ma nessun file di `risultati/` li mostra.

## Le correzioni del giro 2, rilette
| Rilievo | Esito |
| --- | --- |
| A1 strada su disco senza prove | fatto: `disco_uno`, funzioni in comune, 6 guasti presi. Restano B1 e B3 |
| M1 due tetti del riparto | fatto per i tetti (tre guasti presi); restano i due conti: M2 |
| B1 file vecchi con parametri sbagliati | fatto: tolto il `togli_vecchi` di `main`, `comando` se ne accorge |
| B2 prove appese se muore un processo | fatto, `in_processi` anche in `gira`. Un altro caso: B2 qui sopra |
| Nuovo: i figli muoiono col padre; nome occupato | fatti: tolta la `prctl` o il blocco, `comando` se ne accorge |

## Il piano §3 e gli specialisti
- **3.1-3.9:** tutti fatti. 3.6: M2. 3.8: B1. 3.9: B3.
- **`esegui_grande.py`:** sul 3x3 dà UGUALE; tolto un `LST` o un `XSEND`, o scambiate due caselle, dà DIVERSO. Tolti un `ADD` e un `SEND` in 20 cicli non cambia niente che si veda:
  li prende il controllo a parte (provato), quindi le due prove servono insieme, come dice il piano.
- **P7:** il programma N 4 rifatto col codice di oggi è lo stesso byte per byte (`n4` e `n4s`); quello N 1, compilato prima delle ultime correzioni, passa il controllo di oggi con 0 errori.
- **Prove:** M1, M2, B1, B3. **Affidabilità:** B2. **Contratto ISA v2, prestazioni, sicurezza, manutenzione, semplificazione, trasversale:** niente di serio.
  **Migrazioni, macchine a stati, interfaccia:** non c'entrano. **Gate edits:** none, i file sono tutti nuovi.

`Pre-Landing Review: 7 issues (1 alto, 6 informativi)`
