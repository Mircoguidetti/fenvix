# Giro 5, revisore esterno: codice e risultati del compilatore v4, prima parte (23/12/2026)

**Conti: critici 0 / alti 4 / medi 1 / bassi 4. NON PULITO.**

Il compilatore non ha difetti trovati: nessun programma sbagliato, nessun numero di misura falso. I 4 alti sono tutti dello stesso tipo:
una regola scritta nel piano §3 si può togliere dal codice e `prove.py` resta tutto verde (anche `guasti`, 98 su 98 "presi").
Contano come ALTO per la definizione data al revisore, non perché oggi esca qualcosa di sbagliato. Il codice di oggi le rispetta tutte e 4.

Come li ho provati: copia di `lab/rtl-fpga` in `/tmp/rv-c5es/lab/`, una riga cambiata per copia (scritta sotto), poi `mano`, `divisione`, `uguale`,
`morti`, `comando`, `disco`, `riparto`, `caso` (2.000 circuiti) e `guasti`: "TUTTO BENE" per tutte e 9, in tutte e 4 le copie.

## Alti

### A1. §3.1, "stato morto tolto **prima** delle catene": nessuna prova guarda l'ordine
- **Guasto:** `morti.togli` applica `catene_mux.catene_mux(f)` prima di togliere lo stato morto, e `fronte.prepara` non la rifà.
- **Prove:** tutte verdi. Su 1.200 circuiti di `caso` esce lo stesso programma 1.200 volte: in quei circuiti l'ordine non si vede mai.
- **Controesempio:** catena di 64 mux da 16 bit, con ogni gradino letto da un registro morto; F 1, toro 4 × 4, N 1, semi 1 2 3.
  Codice vero: **VCPL 210** (1 catena, 64 mux). Codice guasto: **VCPL 1.176** (0 catene). Tutti e due giusti contro l'interprete.
- **Correzione:** questo chip in `prove.py`, con la richiesta che la catena sia trovata (`info['fronte'].info['catene']['mux'] == 64`), e il guasto in `GUASTI`.

### A2. §3.4, memoria senza `LLD` né `LST` "in un core con memoria **dove c'è posto**": nessuna prova guarda la scelta del core
- **Guasto:** in `dividi4._memorie_n` queste memorie vanno tutte nel primo core con memoria (`con = {min(con)}` durante il ciclo su `sole`, poi si rimette `con`).
  Anche cambiando solo `b = min(sorted(con), key=lambda q: uso[q])` in `b = min(con)` restano verdi `mano`, `divisione`, `uguale`, `comando`, `disco`, `riparto` e `caso` (`guasti` lì non vale: cerca quella riga).
- **Controesempio:** `chip_memorie(4, 15000, 1)`, toro 4 × 1, N 2, stato tenuto. Codice vero: compila, 30.000 parole in ognuno dei due core, uguale all'interprete.
  Codice guasto: "le memorie non stanno in 2 core da 32768 parole". Quindi un chip valido non si compilerebbe più e nessuno se ne accorgerebbe.
- **Perché sfugge:** il caso di `limiti()` ha 3 memorie: 30.000 parole nel primo core ci stanno lo stesso.
- **Correzione:** aggiungere a `limiti()` il caso con 4 memorie (32768 come W atteso) e il guasto.

### A3. §3.4, "per gli altri [N] il passo 1 (`x + y` multiplo di N)": nessuna prova guarda il passo
- **Guasto:** in `dividi4.posti_memoria`, `passo = passo if N in o8.PASSO or N == 1 else 2`.
- **Controesempio:** `circuito_grande(Random(1), 6)`, toro 6 × 4, stato tenuto. Codice vero: N 3, 5 e 6 compilano e sono uguali all'interprete.
  Codice guasto: tutti e 3 rifiutati ("controllo del programma finito: memoria in un core senza memoria", core 7, 14, 10 con N 3).
- **Perché sfugge:** `limiti()` guarda quanti posti ci sono per riga, uguale con passo 1 e 2; l'unico N 3 compilato ha una riga sola (6 × 1), dove il passo non
  conta; `caso` usa solo N 1, 2 e 4. Il controllo a parte ha la regola giusta, ma nessuna prova gli dà un N così su più righe.
- **Correzione:** compilare ed eseguire N 3 su un toro con più righe (per esempio 6 × 4), o mettere N 3 e 5 in `caso`; più il guasto.

### A4. §3.6, primo rimedio: "i `SEND` **verso quel core** partono più tardi": nessuna prova guarda quali `SEND`
- **Guasto:** in `registri4.sistema`, quando un core ha la rete piena si ritardano i `SEND` verso **tutti** i core
  (`margine = {c: margine.get(c, max(margine.values())) for c in range(NX·NY)}` solo per calcolare `testa`).
- **Effetto** su 1.200 circuiti di `caso` (65 con il rimedio): 53 programmi diversi, 12 con il Vcycle più lungo e nessuno più corto (il peggiore, seme 635, da 224 a 254),
  il seme 1021 non si compila più; 3 rifiutati (288, 359, 478) invece si compilano. I programmi usciti restano giusti.
- **Correzione:** in `caso_uno` guardare `testa` quando arriva a `tempi.tempi`: solo `SEND` con arrivo in un core che al giro prima non stava; più il guasto.

## Medi

### M1. Il controllo "la divisione che resta scritta è quella del programma" (`caso_uno`, §3.8) si fida del codice che deve controllare
Rifà il candidato con `C.candidato(..., riparti=False)` e confronta il programma: se `registri4.sistema` non rispetta `riparti`, sbaglia allo stesso modo da tutte e due le parti.
Prova: `if da_ripartire and riparti:` cambiato in `if da_ripartire:`; `mano`, `divisione`, `uguale`, `comando`, `disco`, `riparto` e `caso` verdi (`guasti` e `morti` non rifatte su questa copia).
Su 3.000 semi, 52 spostamenti tenuti: in 3 (semi 15, 710, 1165, tutti dentro `caso`) la divisione scritta **non** è quella del programma.
Il programma resta giusto e il piano non scrive questa regola: per questo non è un alto.
Correzione: confrontare `x['div'].core` con la divisione che torna da `candidato` (secondo valore), non solo i programmi.

## Bassi
- **B1.** RISULTATI §1, P4: "altri 3 sono rifiutati da tutti e due". Falso: `togli_morti.py` non rifiuta niente. Sui semi 12, 27 e 58 esce con 0 e scrive il file con 0 registri
  e 0 memorie; rifiuta solo `morti.py`. Correzione: "su altri 3 non resta stato: `morti.py` si ferma, come vuole il piano".
- **B2.** RISULTATI §4: c'è una riga vuota fra il giro 3 e il giro 4, quindi la tabella si spezza e il giro 4 si vede come testo con le barre.
- **B3.** RISULTATI §3 e `esegui_grande.py`: l'interprete di serie su lr10 "da solo passa il tetto di 13,5 GB" (nel codice "passa i 13 GB da solo"). Il file `p8-lr10-interprete-memoria.txt` dice 12,94 GB
  per il programma e 13,50 GB per **tutta la macchina**, fermato lì. Correzione: "è a 12,94 GB quando la macchina arriva al tetto di 13,5". La conclusione non cambia.
- **B4.** Memorie senza istruzioni quasi al pieno: 16.000 + 16.000 + 11.000 + 11.000 + 10.500 parole (64.500) stanno in 2 core da 32.768 (32.000 e 32.500), ma il compilatore dice
  "le memorie non stanno in 2 core". Riempie dal più grande nel core più vuoto e non cerca altro. Succede solo sopra il 98 % e con memorie che nessuno usa; con più core passa.
  Non lo conto come "chip valido che non si compila" per un uso vero. Basta scriverlo nel LEGGIMI, o dire "non ho trovato come metterle".

## Che cosa ho provato a rompere senza riuscirci
- **Circuiti a caso miei**, con un generatore diverso (tutte le operazioni tranne le divisioni, larghezze 1-100 bit e oltre, moltiplicazioni e spostamenti larghi, operazioni morte, registri `x:...`, nomi uguali fra
  ingressi, registri e uscite, memorie profonde 1, F fino a 8, N 1-4, L 1-20): 4.300 circuiti, **3.512 eseguiti, 0 diversi**, sul modello Python e su quello C++. 188 senza stato vivo, 600 rifiutati per i registri, tutti con R o Rn piccoli.
- **Controllo a parte (P5):** circa 7.000 guasti a caso nel programma finito (istruzioni, attese, valori iniziali, tabelle, padroni, copie, caselle, ingressi, uscite, memorie, VCPL). Nessun programma con un comportamento diverso gli è sfuggito.
  Gli sfuggono solo documenti malformati (41: registro o core −1, core non dichiarato, due valori nello stesso posto), che il modello rifiuta e quindi `scrivi_file` non scrive.
- **PicoRV32 e Rocket piccolo** con opzioni a caso (toro anche 1 × 16, 9 × 2, 12 × 8; N 1-8; R da 128; `--osserva`; `--sposta`): 39 su 40 e 42 su 55 compilati, tutti uguali all'interprete per 150 cicli. Gli altri rifiutati per i registri, tutti con Rn o R ridotti.
- **Bordi:** chip con la sola costante (F 1, 2, 8), uscita uguale a un ingresso, ingresso che nessuno legge, registri che si scambiano, `next` costante, memoria da 32.768 parole, registro da 5.000 e da 30.000 bit, L 1 e L 70.000 (attese oltre 65.535): giusti.
- **F = 1 con i due passi di serie** contro la fase 2: 120 circuiti, stesse istruzioni agli stessi cicli.
- **Altre righe cambiate, prese dalle prove:** N 1 per la strada di O8, disposizioni non tutte provate, 7 o 9 giri, bilanciamento tolto, caselle per parole non lette, F fuori da 1-8, nome occupato, figli orfani, secondo passo senza vertici fermi,
  un seme che non sta fa cadere gli altri, ritardi per un core solo, tetti del riparto senza margine, divisione vecchia dopo lo spostamento, VCPL e W sbagliati.
  Non presa ma senza effetto: il limite di memoria in `documento.parte`, che ripete quello di `dividi4`.

## Numeri del documento
- **Rifatti:** PicoRV32 597 / 616 / 586 / 666 e Rocket 1.517 / 1.220 / 1.731 (stessi VCPL, stessi semi; binari di PicoRV32 F 1 e F 8 identici); Rocket F 4 per 12.000 cicli (719 / 260, 41 / 17); P1 400 (155 + 245); P2 2.400 circuiti, tutti i conti
  uguali (2.059, 273 + 19, 49, 138, 70, 113, 509, 38, 64); riparti 642; prove mirate e riga di comando; +1,2 % di P8; 3x3 con lo stato morto e dal reset (0 uscite su 20 cambiano, come scritto); FPGA 5 di lr10 da sola, con un altro seme.
- **Controllo a parte rifatto con il codice di oggi** sui due programmi del 64 core: 0 errori, VCPL 3.594 e 3.603, registri 937 / 194 e 935 / 193. Serviva: N 1 era stato compilato alle 6:09, prima delle ultime modifiche a `fronte.py`, `controlla4.py` e `compila4.py`.
- **Riletti dai log e giusti:** tabelle di P7 e P8, 48 divisioni senza rimedi, 488 / 174 / 1.939, 198 su 256, 172.138 registri (è la somma delle 8 FPGA), 12.631 tolti, 4.081 s, 1.093 s, 11,57 e 4,87 GB, 2.510-2.568 di `o8-memorie`, 3.601 di `divisione-urgenti`,
  98 guasti (da 3 a 23 per capitolo, più 8), 42 nuovi. Il codice che ha compilato lr10 ha la stessa impronta di quello di oggi (tranne `esegui.py` e `prove.py`).

## Che cosa NON ho verificato
- Non ho ricompilato lr10, il 64 core né il 3x3, e non ho rieseguito lr10 intero, il 64 core (300 cicli) né PicoRV32 con il firmware: letti i log.
- Tempi e memoria delle compilazioni: solo letti. Conto dei tempi della seconda parte e stima in giorni: non guardati.
- Le cartelle usate da fuori (fase 1, 2 e 3, O8, quota-scambio): lette dove serviva, non riviste.
- "In nessun giro è stato trovato un programma sbagliato": non controllato, sta nei rapporti che non dovevo leggere.
- `guasti` sul codice originale: non rifatta da sola (passa 98 su 98 sulle 4 copie, che differiscono per una regola).
