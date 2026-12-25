# Compilatore v4, prima parte: revisore esterno, giro 17 (commit 7d0ce96c)

**Esito: NON PULITO. Critici 0, alti 2, medi 0, bassi 3.**

Nessun programma sbagliato trovato. I due alti: il LEGGIMI chiama "certo" un posto che non lo è (chip validi rifiutati al 18 % di pieno), perché descrive male `g`; la regola nuova del §3.2 (rifare la divisione senza certe letture anticipate) la guarda un solo chip, e si può rompere in cinque modi con le prove verdi.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, e non si è rotto:**
- **Programmi sbagliati.** 1.475 chip miei a caso (`s/fuzz.py`, semi 0-1136 e 200000-200337): registri e memorie fino a 130 bit, `mul`, spostamenti, `repl`, confronti con segno, memorie da 1 a 300 voci, più scritture, F 1-8, N 1-7, L 1-14, tori anche 1 × 5 e 3 × 1, registri scarsi. 1.135 compilati ed eseguiti per 40 cicli, tutti uguali all'interprete; 315 rifiutati per i registri, 25 senza stato vivo, 0 errori strani.
- **La strada nuova del §3.2.** 384 chip con tabelle lette a un ingresso (`s/few.py`): 53 passano dalla seconda divisione, tutti uguali all'interprete, e la divisione salvata ridà lo stesso programma 53 volte su 53. Anche dalla riga di comando (`s/cli.sh`): uguale per 60 cicli, stesso programma con `--divisione`.
- **PicoRV32** in 5 forme che le prove non fanno (F 3, 5, 1, 8, 2; N 1, 2, 3, 5; L 3, 9, 14; R 300 con Rn 64): 1.500 cicli con ingressi a caso, uguali. Non il firmware.
- **La formula del posto certo, con `g` contato giusto** (cioè di legame in legame, con un conto scritto da me sul chip di partenza): 6.660 chip vicino al limite, 1.752 dei quali partendo da tutte le memorie nella stessa FPGA: posto trovato sempre; 832 anche eseguiti, uguali. La formula regge: è la descrizione di `g` che è sbagliata (A1).
- **Quanto spesso la ricerca manca**, su 300 semi diversi dai loro: `sure_split` 300 / 300 / 298 / 293 (80, 92, 94, 97 %), `same_mix` 300 / 298 / 298 / 293 / 269 (70, 80, 85, 90, 94 %), `full_cores` con 24 core: 34 mancati su 300 senza core liberi, 0 con uno, 0 con due; con 81 core e uno libero 9 mancati su 202. Sono vicini ai numeri del LEGGIMI (300 e 295; 299, 298, 292, 267; 28; 4 su 100).
- **Nomi strani** (registro `anticipa/4`, `x:q`, stesso nome fra ingresso, registro e uscita): giusti, tranne B3.
- **Prove rifatte sul codice com'è:** `golden`, `mano`, `disco` passano. `coverage_check.py rules`: 80 / 70 / 10, 249 guasti nominati. I guasti in `prove.py` sono 252, i casi di `golden.txt` 563.
- **Numeri di RISULTATI** contro i log: P1, P2 (`caso`, `room`, `riparto`, `disco`, `mano`), P3, P4 (3x3), P7 e P8: tornano.

**NON verificato:** Rocket, 3x3, 64 core e lr10 non rifatti (letti solo i log); `guasti`, `mutants`, `reasons` non guardati, come chiesto; la riga con 81 core e due liberi del LEGGIMI ("mai") non rifatta fino in fondo; il confronto su 80.000 casi di RISULTATI §4 non rifatto.

**Da sapere sulla mia indipendenza.** Per sbaglio, cercando altro, ho aperto le prime 30 righe di `gstack/31b-revisore-esterno.md` (giro 16), che mi era stato detto di non leggere; quelle righe dicono anche che il LEGGIMI descrive male `g`. La prova di A1 era già scritta ed eseguita prima. Un elenco dei processi mi ha anche mostrato un comando dell'altro revisore: non ho usato il suo codice né i suoi risultati.

## A1 — ALTO: il posto "certo" del LEGGIMI non è certo
**Dove:** `LEGGIMI.md:41-42` (il codice che conta i gruppi è `fronte.py`, `memory_groups`).

Il LEGGIMI dice che il posto è certo sotto `F × (C × (S - m) - g)`, con `g` = le memorie "che uno stesso registro, uscita o scrittura legge nello stesso ciclo". Mancano due cose che il compilatore invece conta:
1. **i legami si passano:** se il registro r0 legge m0 e m1, e r1 legge m1 e m2, allora m0, m1 e m2 stanno insieme, anche se nessuno le legge tutte e tre;
2. **la memoria scritta sta insieme a quelle che la scrittura legge:** se m1 riceve il dato letto da m0, stanno insieme.

**Prova** (`python /tmp/x17-w/s/cert.py`): 12 memorie da 4.000 parole lette a un indirizzo che viene da un ingresso, 8 FPGA.

| Chip | Core con memoria per FPGA | Pieno | `g` come dice il LEGGIMI | Limite "certo" | Parole | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| registro i = m(i) xor m(i+1) | 1 (toro 4 × 1, N 4) | 18 % | 8.000 | 166.144 | 48.000 | **rifiutato** |
| m(i+1) scritta con il dato di m(i) | 1 (toro 4 × 1, N 4) | 18 % | 4.000 | 198.144 | 48.000 | **rifiutato** |
| m(i+1) scritta con il dato di m(i) | 2 (toro 2 × 1, N 1) | 18 % | 4.000 | 166.144 | 48.000 | **rifiutato** |

Motivo stampato: `le memorie (48000 parole) non stanno in 1 core da 32768 parole`. Lo stesso dalla riga di comando: `compila4.py /tmp/x17-w/cli/pair.fnx --F 8 --toro 4x1 --memorie-ogni 4` (e `copy.fnx`). I due chip sono validi: con toro 8 × 1 compilano e sono uguali all'interprete.
Con `g` vero (48.000) il limite viene sotto zero, quindi la formula non promette niente: il compilatore si comporta come deve, è la frase che promette troppo. `prove.py mano` non lo vede perché `certain` riceve i gruppi già fatti.

**Correzione proposta.** Nel LEGGIMI: "`g` è il gruppo più grande di memorie legate, **di legame in legame**: due memorie sono legate se uno stesso registro, uscita o scrittura le legge nello stesso ciclo, o se una scrittura dell'una legge l'altra". Meglio ancora: quando rifiuta, il compilatore scrive il gruppo più grande e il limite, così chi legge non deve contarlo a mano. E una prova che parte da un chip, conta `g` come lo dice il LEGGIMI, e controlla che il posto si trovi.

## A2 — ALTO: la regola nuova del §3.2 si rompe con le prove verdi
**Dove:** `fronte.py`, `prepara` (`if not other and len(few) < len(letture):`) e `separate_reads`; prova `own_memories` in `prove.py:1026`.

La regola: "Se nessuna ricerca trova posto si rifà tutto senza anticipare le letture che [...] legherebbero una memoria ad altre". Ho messo un segno in quel punto e ho lanciato `golden`, `mano`, `comando`, `uguale`, `riparto`, `divisione`, `caso`, `disco` e `room`: **in tutte le prove ci si passa una volta sola** (`/tmp/x17-w/reach.txt`), in `own_memories`, con F 2, N 1, in memoria. Quindi nessuna prova guarda la riga di comando, più di 2 FPGA, N > 1. Cinque guasti miei che nessuna prova vede:

| Guasto | Che cosa succede con il guasto |
| --- | --- |
| mai dalla riga di comando (`and cartella is None`) | il chip della loro prova (12 memorie da 4.000) si rifiuta con `compila4.py` |
| solo con F fino a 2 (`and F <= 2`) | con F 4 N 1 e con F 8 N 4 il chip si rifiuta; senza guasto compila ed è uguale |
| `separate_reads` guarda solo i primi due argomenti (`f.nodi[x][2][:2]`) | la stessa tabella con i registri d'indirizzo dietro un `mux` (tieni o carica) si rifiuta; senza guasto compila |
| sempre, anche quando la prima ricerca ha trovato posto (tolto `not other and`) | cambiano 63 programmi su 89 fra quelli con le memorie spostate |
| la seconda divisione parte da tutto nella FPGA 0 | non misurato; la prova non se ne accorge |

**Prova.** `python /tmp/x17-w/s/brk.py c "NOME" own` lancia `own_memories` sul codice rotto; i cinque nomi sono in `brk.py`: `second not on disk`, `second only F<=2`, `ties only through one register`, `second always`, `second home all in 0`. Esito di tutti: `NOT SEEN`. Per i primi tre e per l'ultimo le altre prove non possono vedere niente, perché di lì non ci passano; il quarto l'ho lanciato su `golden`, `mano`, `disco`, `room`, `comando`, `uguale`, `riparto`, `divisione` e `caso`: tutte verdi. I chip rifiutati escono da `s/eff.py`, `s/cli.sh` e `s/mux.py`, i 63 programmi da `s/always.py`.
Il codice di oggi è giusto: il rilievo è che si può rompere senza accorgersene. I 4 guasti che ci sono oggi provano solo quel chip.

**Correzione proposta.** In `own_memories`: lo stesso chip con F 4 N 1 e F 8 N 4, e con i registri dietro un `mux`; un caso in `DISK_CASES` per la riga di comando; un caso dove la prima ricerca trova posto e si controlla che la divisione sia quella. Un guasto per ognuno, e un caso di `golden.py` che passi di lì. Ancora meglio: chip a caso con tabelle come `s/few.py`, dove 53 su 384 ci passano.

## B1 — BASSO: "quattro ricerche" ora sono otto
`LEGGIMI.md:40` dice "si fanno quattro ricerche". Dopo le quattro, `fronte.py` le rifà tutte sul chip con meno letture anticipate, come dice il piano. Prova: nei 53 chip di `s/few.py` `spread_memories` è chiamata due volte, la prima senza esito. **Correzione:** aggiungere la frase del piano nel LEGGIMI.

## B2 — BASSO: "8.192 con `--memorie-ogni 1`" non vale sempre
`LEGGIMI.md:45`: due memorie da più di 8.192 parole con N 1 "non stanno mai nello stesso core". Prova (`s/edge.py`): memorie da 9.000, 9.000 e 20.000 parole, toro 2 × 1, N 1: compila, uguale all'interprete, e le due da 9.000 sono **tutte e due nel core 1**. Se nella FPGA c'è una memoria oltre 16.384 parole, ogni core ne ha 32.768. **Correzione:** aggiungere "se nessuna memoria della FPGA supera 16.384 parole".

## B3 — BASSO: una memoria che si chiama `anticipa/N` ferma il compilatore con più FPGA
Prova (`s/edge.py`): una memoria chiamata `anticipa/4`, dove 4 è il numero di una lettura anticipata. Con F 1 compila; con F 2 e 4 esce `ErroreFnx: memoria: nome anticipa/4 ripetuto`. Con un registro dello stesso nome invece funziona. Viene da `fase2/compilatore/anticipa.py`, che guarda solo i nomi dei registri già messi. In un chip vero è quasi impossibile. **Correzione:** scriverlo nel LEGGIMI fra i nomi riservati, insieme al prefisso `x:` degli ingressi, che oggi non c'è.
