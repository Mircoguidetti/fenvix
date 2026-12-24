Esito: PULITO. 0 / 0 / 2 / 2

("Pulito": zero critici e zero alti. Ordine dei voti: critici / alti / medi / bassi.)

# Revisore esterno, giro 5 del codice, 24/12/2026

## Risposta alla domanda
1. **Può scrivere un programma che calcola una cosa diversa dal chip?** Non ho trovato nessun caso.
2. **I controlli possono accettare un programma sbagliato?** Non ho trovato nessun caso.
3. **Rifiuta un chip che potrebbe compilare?** **Sì, in due casi** (M1, M2). Per tutti e due ho provato una correzione piccola: i programmi escono, passano i controlli e sono uguali all'interprete.
4. **Il rapporto dice cose false?** I numeri del programma scritto erano sempre giusti. `why_none` può dare il motivo sbagliato (B1), ma l'ho visto solo abbassando un limite della macchina, non con i limiti veri.

## Che cosa ho verificato
Script miei in `/tmp/rv5b`, un processo alla volta, con altri lavori accesi sulla macchina. Generatore di chip e confronto miei. I rapporti vecchi li ho aperti solo dopo i miei rilievi.

| Prova (MISURATO) | Quanto | Risultato |
| --- | --- | --- |
| Chip a caso (`fuzz.py`, semi 0-97): larghezze 1-130, 0-4 memorie con più porte, costanti larghe in uscita, la stessa parola in tante uscite, ingressi in uscita, ingressi che nessuno legge; tori da 1x1 a 8x8, 1-3 semi, con e senza corsia. Programma **riletto dal disco**, contro la macchina di riferimento e `fast_run.py` | 186 programmi, 6 cicli l'uno: uscite, registri, memorie | 0 diversi; 5 chip rifiutati perché tutto lo stato è morto, e il messaggio lo dice |
| Chip più grandi (200 o 500 passi del generatore), solo `fast_run.py` | 22 programmi, 6 cicli | 0 diversi |
| Chip con tantissime uscite (`many.py`), solo `fast_run.py` | 48 programmi, 2 cicli | 0 diversi; 12 rifiuti, tutti per limiti della macchina (oltre 8.160 parole in uscita, oltre 4.096 parole di programma) |
| Forme scelte a mano (`shapes.py`): banchi di memorie larghe, banco di registri, filtro, registri in fila, catene con tante uscite, bus copiato su tante porte; solo `fast_run.py` | 47 programmi senza modifiche al codice, 3 cicli | 0 diversi; M1, M2 |
| Rapporto contro documento e parole: `vcpl`, `isa`, `instructions`, `carries`, stato tolto, avviso, minimo fra i semi, lato giusto dei due VCPL; giro con corsia contro giro `--no-lane` | i 208 programmi delle prime due righe | sempre vero |
| Programmi rovinati (`mut.py`): un bit di una parola o un numero del documento | 18 programmi, 1.080 guasti; 181 accettati ed eseguiti 3 cicli | 0 sbagliati (alcuni di questi guasti non cambiano niente: numero già a 0) |
| Attesa della raccolta (`finish`) | 6 forme e 4 chip a caso in cui il programma aspetta | programma giusto |
| `sources.py check` | 71 file | tutti uguali |

**LETTO:** `compile_lane.py`, `graph.py`, `emit_v5.py`, `verify_program.py`, `search.py`, `lane_registers.py`, `schedule.cpp`, `schedule.py`, `fast_run.py`, `proofs.py`, `circuits.py`, parte di `reference.py`; `modello_v5.py`, `registri4.py`, `dividi4.py`, parte di `carica4.py`; il contratto della corsia, l'inizio di ISA-v4, il piano (righe lunghe tagliate), la bozza dei risultati.

## Che cosa NON ho verificato
- `tests.py`, P1-P9 e i guasti di P4: non li ho rilanciati e non ne giudico l'esito.
- PicoRV32, Rocket, Verilator: non rifatti. Quindi non so se M2 cambia i loro VCPL senza corsia.
- La macchina di riferimento sui chip grandi: lì solo `fast_run.py`.
- Divisioni (il compilatore le rifiuta e lo dice), più FPGA, circuito vero, latenze diverse da quelle vere.

## Rilievi

### M1. MEDIO. Un core che legge più di 256 parole di ingresso fa rifiutare il chip, anche se gli altri core hanno posto
**Dove:** `graph.py`, `_add_inputs_and_outputs`, funzione `receive`: una parola letta da un core normale entra solo nella cassetta di quel core. Per la corsia c'è già la strada "un altro core riceve e manda"; per i core normali no.
**Prova:** `memone`: 9 memorie da 512 bit x 16, ognuna con indirizzo, abilitazione e dato presi dagli ingressi. Toro 2x2, `--memories-every 4`, semi 1-6: `core 0 reads more than 256 input words`, con tutti i semi.
Sono 306 parole di ingresso su 1.024 posti (30%): sotto il terzo che P9 usa per dire "rifiuto senza motivo". Lo stesso con 30 memorie su 4x4 (1.020 posti su 4.096).
P9 non lo vede perché nessuna delle sue sei forme ha memorie. `RISULTATI.md` dichiara solo il caso della somma larga, non questo.
**La macchina lo regge:** lo stesso chip con uno XOR fra ingresso e memoria (`memvia`) si compila, 379 cicli. Con `--memories-every 2` si compila anche `memone`, ma quello è un altro circuito.
**Correzione provata** (`relay.py`, circa 10 righe): se la cassetta è piena, la parola la riceve il core con meno lavoro che ha posto, e la manda con un `SEND`. I due chip escono (575 e 541 cicli), passano tutti i controlli e sono uguali all'interprete. Copre anche il limite dichiarato della somma larga letta dagli ingressi (non provato). Se non si fa, va scritto fra i limiti; in ogni caso aggiungere a P9 una forma con memorie.

### M2. MEDIO. Un ingresso letto da un core e copiato in tante uscite: tutte le copie partono da quel core
**Dove:** `graph.py`, `P.posto_uscita[x] = min(reads_it[x])`: se qualcuno legge la parola, il lavoro degli altri core non si guarda.
**Prova 1, rifiuto:** `addcast`: bus da 512 bit sommato a un registro e copiato in 130 uscite, 2x2, `--no-lane`: `a program of 4288 words, more than the 4096 of a core`. Usa il 26% delle parole di programma. Senza la somma lo stesso bus si compila, 1.070 cicli. Con la corsia `addcast` si compila.
**Prova 2, confronto falsato:** bus da 64 bit, 64 uscite, 4x4:

| | Senza corsia | Con la corsia |
| --- | --- | --- |
| Oggi | 295 | 92 |
| Con la correzione | **91** | 92 |

Il rapporto fa sembrare che la corsia dia 3,2 volte: qui tutto il guadagno viene dal posto delle uscite. Il README chiama `--no-lane` "the fair comparison".
**Correzione provata** (`place.py`): scegliere il core con meno lavoro, contando 1 in più se non riceve già la parola, e contare un `XSEND` per ogni copia (oggi se ne conta uno per parola). `addcast` da 512 bit esce anche senza corsia, 1.181 cicli. Dopo il cambio vanno rimisurati i due chip veri.

### B1. BASSO. `why_none` può dire "non sta" quando un programma con la corsia sta ed è stato controllato
**Dove:** `compile_lane.py`, fine di `compile_chip`: prende il primo motivo di `refused` dalla parte che manca, senza sapere se dopo un altro programma di quella parte è passato. Può succedere solo quando il programma aspetta la raccolta, perché allora `shortest_that_fits` li prova tutti.
**Prova, con un limite abbassato da me** (coda degli `XSEND` da 512 a 256): `buspass`, 1.000 parole, 5x5. `why_none`: `too big for the core we built: ... 340 valori in una coda`. Ma almeno sei programmi con la corsia sono passati (906, 843, 819... cicli); vince quello senza, 750. Il motivo giusto è "la ricerca non ha trovato niente di più corto".
Con il limite vero ho provato 4 chip simili fino a 2.000 parole e 48 a caso: non è successo.
**Correzione:** `shortest_that_fits` dice anche se un programma con la corsia è passato; in quel caso si usa la seconda frase.

### B2. BASSO. Il messaggio di M1 non dice che cosa fare
**Dove:** `graph.py`, `GraphError`. `core 0 reads more than 256 input words` non dice che il numero di core con memoria conta: con `--memories-every 2` lo stesso chip esce. Chi legge pensa che il chip non ci stia.
**Correzione:** se il core ha memorie, aggiungere "prova `--memories-every` più basso". Con M1 corretto il caso quasi sparisce.

## I rilievi del giro 4 (`06b`)
| Rilievo | Stato |
| --- | --- |
| M1: più di 256 parole dritte in uscita | **Risolto** (MISURATO): 257 parole su 8x8, 33 cicli. Resta M2 qui sopra, che è nella stessa scelta |
| M2: tantissime uscite rifiutate | **Risolto nei casi provati** (MISURATO): un mio chip da 3.000 uscite su 2x2 `--no-lane` esce, 1.517 cicli, e nessuno dei miei chip si è fermato per la coda. `multi3000` e `gap` di allora non li ho rifatti |
| B1: senso di `null` | Risolto con `why_none`, tranne il caso raro di B1 qui sopra |
| B2: "non resta niente" | **Risolto** (MISURATO): ora dice solo di usare `--keep-dead-state` |
| B3: motivo vecchio in `equal_changes.txt` | Risolto nel testo (LETTO): la riga con `idle + 2` non c'è più e il motivo è riscritto |
| B4: tori lunghissimi lenti | Dichiarato in `RISULTATI.md` (LETTO) |
