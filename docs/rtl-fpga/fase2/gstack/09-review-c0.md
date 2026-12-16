# gstack review (full, --all-specialists): C0, lettura di array ad albero nel convertitore

- Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`, 16/12/2026 (log
  `e4d19eab-a0a5-427e-a8a4-0a5ec952ae6f`). Diff `13d0a73..c4fe45b`: `fase1/fnxir/converti.py` (caso `create` di
  `_leggi_array_uno`, avviso H6-ter), prove `test_memorie.py` (`V_ARR_N`) e `test_albero_c0.py`, risultati, M-GEN
  rifatto, `COMPILATORE.md`.
- Specialisti in due agenti: A (checklist, testing, testing-reliability, reliability, state-machines, targeted,
  security), B (checklist, maintainability, performance, api-contract, simplification, cross-cutting, data-migration).
  Codex non installato: il revisore esterno di CLAUDE.md è un'istanza nuova di Claude (solo file e domanda).
- Approvazioni dentro la skill: *deciso da Claude, da rivedere*; nessuna rientra nei casi 1-5.

## Giro 1
Pre-Landing Review: **0 CRITICAL** (A: 5 INFORMATIONAL; B: 4 INFORMATIONAL). Revisore esterno: **PULITO**,
0 CRITICI, 0 ALTI, 1 MEDIO, 0 BASSI. Rifatti da loro, tutti uguali: albero contro catena di prima su 84 circuiti
Verilog (A) e 35.190 casi su un modello delle espressioni da 1 a 69 elementi (esterno); Rocket piccolo vecchio e nuovo
nell'interprete 24.000 cicli (B ed esterno), Rocket grande 1.500 cicli (B); M-GEN (VCPL 3.841); `test_memorie.py`
completo (esterno, 28 casi), `test_divisore.py`, `test_albero_c0.py`; 4 guasti in più inventati da A, tutti presi;
H6-ter non scatta su Rocket piccolo e grande.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | esterno (MEDIO), B | `analisi/misura_array.py` contava 9 letture su 29 (piccolo) e 48 su 79 (grande): la regex saltava le righe con attributi `{sv.namehint = ...}`; il documento non diceva gli array da 8 del piccolo | regex su ogni riga con `"hw.array_get"`, si ferma su una riga non riconosciuta; rifatta (29 e 79, come i revisori), salvata in `risultati/misura-array.txt`; testo di `COMPILATORE.md` corretto (la conclusione, tutti 2^bit, resta) |
| 2 | B (BASSO) | la riga d'uso di `misura_array.py` non funzionava | "Uso (da fase2/): ... ../fase1/fnxir"; provata |
| 3 | B (BASSO) | "Rocket nuovo uguale al vecchio per 24.000 cicli" senza file dei risultati; `uscita 0` tolta dai file delle prove | confronto salvato in `fase2/risultati/c0-uguale-prima.txt`; i file `fase1/risultati/test-*.txt` rifatti con `uscita N` in fondo |
| 4 | B (BASSO) | gli `extract` dei bit dell'indice si ripetevano per ogni array letto con lo stesso indice (+39 piccolo, +128 grande, MISURATO dal revisore del giro 2) | cache per (indice, bit) in tutto il modulo (`self._bit_indice`) |
| 5 | A | il testo di H6-ter diceva "elemento 0 dell'array hw", ma con l'indice ristretto da CIRCT l'elemento lo sceglie CIRCT | testo dell'avviso e di `COMPILATORE.md`: "un elemento scelto da CIRCT o dal convertitore" |
| 6 | A | H6-ter non dice quale array (avvisi con le stesse misure diventano uno) | non corretto: `_leggi_array_uno` non ha l'operazione MLIR; l'avviso serve a dire che il confronto può differire, e il confronto con Verilator dice poi il nome dell'uscita diversa |
| 7 | A | H6-ter scatta anche quando l'indice non può uscire (CIRCT lo allarga) | scritto in `COMPILATORE.md` come avviso prudente, come H6 su `V_DIR` |
| 8 | A | "indice più stretto" in `V_ARR_N`: l'albero non lo vede mai (circt-opt vuole ceil(log2 N) bit) | scritto nella descrizione del caso |
| 9 | A (fuori dal diff) | array `reg` scritto in `always @*` dà un `RecursionError` invece di un `ErroreConversione`, prima e dopo C0 | non toccato in C0: c'era già; segnato qui |

## Giro 2 (passata completa sul diff `13d0a73..43f5da5`, specialisti e revisore esterno nuovi)
Pre-Landing Review: **0 CRITICAL**, 1 INFORMATIONAL. Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI,
0 BASSI. Rifatti da loro: albero contro catena chiamando `_leggi_array_uno` direttamente (414 e 35.190 casi, con la
cache condivisa fra due array), Rocket piccolo vecchio e nuovo 24.000 e 2 × 30.000 cicli casuali, Rocket grande 1.500
e 10.000 cicli, M-GEN, `misura_array.py`, `test_memorie.py` completo (due volte), `test_divisore`, `test_errori`,
`test_lettore`, `test_banco`, `test_operazioni`, `test_albero_c0`: tutto uguale ai file. Cache dei bit sicura: gli
id FNX non si riusano, un convertitore per conversione, un solo modulo dopo l'appiattimento; un guasto sulla chiave
della cache lo prende `V_ARR_N`.

| # | Fonte | Rilievo | Azione |
|---|---|---|---|
| 1 | specialisti (BASSO) | in questo file, giro 1 riga 4: "+40 / +130" extract; misurati 39 e 128 | corretto |
| 2 | specialisti (nota) | nessun guasto fisso sulla chiave della cache | aggiunto a `test_albero_c0.py` come terzo guasto: preso da `V_ARR_N` (`fase1/risultati/test-albero-c0.txt`, 3 su 3) |
| 3 | esterno (nota senza prova) | H6-ter usa `_indice_ristretto` durante la conversione: un registro con `next` non ancora impostato potrebbe non farlo scattare | non è un rilievo (nessun controesempio); riguarda solo l'avviso, non il valore |

## Giro 3 (diff `43f5da5..53bfd1d`, specialisti e revisore esterno nuovi)
Pre-Landing Review: **0 rilievi**. Revisore esterno: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 0 BASSI. Rifatti: i 3
guasti (ogni copia differisce dal `converti.py` del repo per la sola riga attesa, tutti presi con `confronto.Differenza`),
gli extract in più senza cache (39 e 128). Nota senza voto del revisore esterno: `prova_guasti` conta come preso
qualsiasi uscita diversa da 0, anche un crash; oggi tutti e tre escono con `Differenza` (risultati salvati), quindi
non cambia l'esito. **Revisione chiusa al giro 3.**
