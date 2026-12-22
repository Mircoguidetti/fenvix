# Piano: "si divide prima di impacchettare" come opzione del compilatore (22/12/2026)

Seguito di `docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md` (sez. "Conclusioni": "si divide prima di impacchettare, poi si
impacchetta dentro ogni FPGA", piano A2 sez. 5, B1). Chiesto dal coordinatore il 22/12, con l'ordine di Mirco del
21/12 di lavorare in autonomia. Gratis, tutto su questa macchina.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (letto il codice):** `compila_fpga.compila_fpga(f, F, ..., divisione=None, catene=True, ...)` accetta
  già una divisione data (funzione `g -> DivisioneFpga`), r. 193-229; `a2/misura.py` usa proprio questa porta per
  la divisione (a) di A2 (`divisione_oggi`, `padroni_pacchi`, `fissa_per`); `a2/impacchetta.py` impacchetta per bus,
  non per FPGA. Nessun commit sul compilatore della fase 2 dal 18/12 (`git log --since=2026-12-18 --
  lab/rtl-fpga/fase2/compilatore`: vuoto). Chi usa `compila_fpga` da fuori: `fase3/programmi/compila_v2.py`,
  `n4-memoria/`, `fase2/analisi/`, `fase2/modello/` e altri (grep).
- **Verificato dai revisori del giro 1 (prototipi eseguiti, `gstack/01b-*.md`, `gstack/01c-*.md`):** con i passi
  1-3 i programmi usciti sono uguali all'interprete (198 su 198 e 949 su 949 circuiti a caso con contatori, anche con
  bus divisi fra FPGA); senza contatori lo sha256 è quello di `compila_fpga` (12 su 12, 60 su 60); impacchettare non
  cambia le catene né l'ordine delle letture anticipate; ma la compilazione **si ferma** su circuiti validi quando un
  contatore entra nell'indirizzo di una lettura anticipata (rilievo R1, sotto, passo 2); escludere quei contatori
  ha dato 400 su 400 giusti. Sul 64 core quei contatori sono 0 (MISURATO dal revisore 01c).
- **NON verificato:** la regola di esclusione su chip veri diversi dal 64 core (lo prova il passo 3 solo su circuiti
  a caso); la prova 5 non è ancora rifatta.

## Dove va il codice (deciso da Claude, da rivedere)

Il coordinatore chiede un'opzione **dentro** il compilatore della fase 2, spenta per difetto. Non lo faccio dentro:
le regole di Mirco dicono che i thread non modificano i file del compilatore, e il sì di Mirco ad A2 (21/12) lo
escludeva in modo esplicito. La regola dice anche come si fa: un file separato che usa il compilatore da fuori.

- `lab/rtl-fpga/fase3a/pacchi/compila_pacchi.py`: `compila_fpga_pacchi(f, F, pacchi=False, **kw)`, con gli stessi
  argomenti di `compila_fpga`. Con `pacchi=False` chiama `compila_fpga(f, F, **kw)` e basta: chi usa il compilatore
  oggi (guscio UVM, shell F2, fase 3) non cambia niente, e nessun file del compilatore cambia.
- Se Mirco vuole l'opzione dentro `compila_fpga`, lo spostamento è piccolo (una chiamata all'inizio di
  `compila_fpga`), ma è un cambio a un file del compilatore e va chiesto a lui.

## Cosa fa con `pacchi=True`

1. Divide il FNX-IR com'è, nello stesso modo in cui lo dividerebbe `compila_fpga`: `g0 = anticipa(catene_mux(f))`
   (o `anticipa(f)` con `catene=False`); `d0 = divisione(g0)` se l'utente ne dà una, altrimenti
   `dividi_fpga(g0, F, alfa=alfa)`.
2. Impacchetta i contatori da 1 bit `tl2axi4/count*` **dentro ogni FPGA**: `impacchetta(f, dove=...)` con `dove` =
   FPGA di ogni contatore in `d0`. I contatori di un bus si dividono per FPGA, ognuno in ordine di indice, 16 per
   registro; i registri nuovi si numerano `count_pacco_<n>` di seguito nel bus. Con `dove=None` `impacchetta` resta
   quello di oggi, bit per bit (stesso sha256 `a451a2f9bd10dbab...` sul 64 core). `impacchetta.py` è un file mio (A2).
   **Esclusi** (giro 1, R1): i contatori che entrano nel cono dell'indirizzo di una lettura anticipabile
   (`anticipa.anticipabili` sul FNX-IR dopo le catene, seguendo anche le catene di letture). Perché: il calcolo in
   anticipo di quell'indirizzo usa il `next` del contatore (`anticipa.py` r. 109-111); dopo l'impacchettamento
   userebbe il `concat` dei `next` di tutto il pacco (`impacchetta.py` r. 140), che può leggere un'altra memoria e
   unire due vertici che `d0` mette in FPGA diverse (`dividi_fpga.py` r. 188-190: la compilazione si ferma).
   Restano registri da 1 bit come oggi.
3. Compila il FNX-IR impacchettato con la divisione di `d0` fissata (`fissa_per` e `padroni_pacchi` di `misura.py`,
   importati da lì com'è, perché `a2/prova_misura.py` li usa con quel nome): ogni registro nuovo nella FPGA dei suoi
   contatori, tutto il resto dove era. Se l'utente dà `divisione` come oggetto `DivisioneFpga` già fatto (lo accetta
   `compila_fpga`, r. 214-217) e non come funzione, si usa com'è dopo il controllo dell'impronta su `g0` (giro 1, R6).
4. Se il circuito non ha contatori, `pacchi=True` dà lo stesso programma di `pacchi=False` (si prova al passo 4).
5. Si ferma con un errore chiaro (mai un programma sbagliato) se `impacchetta` o `fissa_per` non possono lavorare.

## Prove (tutte gratis, su questa macchina)

1. **Spenta = come prima:** `pacchi=False` dà gli stessi `doc` e `prog` (sha256 di `test_compila_fpga.sha`) di
   `compila_fpga` sui circuiti a caso di `test_compila_fpga.casuali` (F 2, 3, 4, 8) e sui casi di prova; per
   costruzione, ma si prova.
2. **`impacchetta(dove=None)` = oggi:** sha256 del 64 core impacchettato uguale a `a451a2f9bd10dbab...`;
   `a2/prova_impacchetta.py` passa com'è.
3. **Contatori di un bus in FPGA diverse:** circuiti a caso con contatori aggiunti (più bus, indici 0..N-1, alcuni da
   2 bit, alcuni nell'indirizzo di una lettura), compilati con `pacchi=True` per F 2, 4, 8 e divisioni anche a caso:
   - il programma eseguito dà, a ogni ciclo, le stesse uscite e lo stesso stato dell'interprete sul FNX-IR di
     partenza (ogni contatore letto dal suo bit), come `test_compila_fpga.confronta`;
   - **la FPGA giusta** (giro 1, R2/R3; il vecchio "ogni registro nuovo in una sola FPGA" era sempre vero): la FPGA
     padrona di ogni registro nel `doc` è, per ogni pacco, la FPGA di `d0` di **tutti** i suoi contatori, e per ogni
     altro registro, memoria e uscita la sua FPGA di `d0`;
   - `uguali.py` sul FNX-IR impacchettato, esteso (giro 1, R2/R3 di 01b e 01c) con la FPGA di ogni contatore presa
     da `d0` per nome e con gli esclusi, così i gruppi attesi si fanno per (bus, FPGA) in modo indipendente da
     `impacchetta`; senza questi argomenti `uguali.py` resta quello di oggi;
   - un caso fatto apposta per l'esclusione (il controesempio dei revisori: contatore nell'indirizzo di `memr mA`,
     un altro contatore del bus con `next` che legge `mB`, mA e mB in FPGA diverse): compila ed è giusto.
4. **Senza contatori:** `pacchi=True` uguale a `pacchi=False` (sha256) sui circuiti a caso.
5. **64 core:** `compila_fpga_pacchi(..., pacchi=True)` a k 96 e k 80 ridà i VCPL MISURATI di A2 (a) a0: 4.605 e
   5.266 (`risultati/a2-misura/A2-k{96,80}-a-a0.txt`), con la stessa matrice delle parole. Circa 15-20 min per k.
6. Mutanti di `compila_pacchi.py` e delle parti nuove di `impacchetta.py` e `uguali.py` (per esempio `dove`
   ignorato, cioè pacchi a cavallo di due FPGA; esclusione tolta; divisione non fissata; bit sbagliato; oggetto
   `DivisioneFpga` ignorato): ognuno preso da una prova. "`dove` ignorato" deve essere preso dalla prova della FPGA
   giusta, non per caso da una fermata.

## Stima (senior, lavoro per lavoro)

| Lavoro | Ore | Perché |
| --- | --- | --- |
| `impacchetta(dove=...)` e modulo comune per `fissa_per` | 1 | cambio piccolo in un file già provato |
| `compila_pacchi.py` | 1,5 | 3 passi, quasi tutto già in `misura.py` |
| esclusione e `uguali.py` per FPGA | 1 | regola corta, provata dal revisore 01c |
| prove 1-4 e mutanti | 3 | generatore di contatori nuovo, confronto con l'interprete e FPGA giusta |
| prova 5 (64 core, 2 compilazioni) | 1 | macchina occupata circa 40 min |
| revisioni (gstack + revisore esterno) | 6 | A2 ne ha avuti 22 giri in circa 11,6 ore (git log, revisore 01c); qui il codice è più piccolo, circa 6-8 giri |
| **totale** | **13,5** | circa due giornate di lavoro di una persona, qui una notte e una mattina |

## Piano B

(La "`fissa` parziale" del primo piano non esiste: `dividi_fpga.py` r. 188 vuole tutte le chiavi; giro 1, R4.)
- Se dopo l'esclusione la compilazione si ferma ancora su un caso (`ErroreDividiFpga`): si ricalcolano da fuori i
  vertici di `dividi_fpga` sul FNX-IR impacchettato e si tolgono dai pacchi i contatori dei vertici che avrebbero due
  FPGA, poi si rifà (suggerito dal revisore 01b); se non basta, l'opzione si ferma con un errore chiaro che dice di
  usare `pacchi=False` per quel circuito. Mai un programma sbagliato: lo garantiscono le prove della FPGA giusta e
  dell'interprete.
- Se un caso dà un programma sbagliato: si toglie l'impacchettamento per FPGA e si impacchetta solo dove ogni bus sta
  in una FPGA (come nel 64 core), scritto nel documento.
