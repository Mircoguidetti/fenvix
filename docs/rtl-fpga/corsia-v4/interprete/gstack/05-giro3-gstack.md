# Giro 3, gstack: `plan-eng-review` sul piano (versione 3) e `review` sul codice di C3, 23/12/2026

**Cosa vendiamo e a chi** (`PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

| Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- |
| 0 | 0 | 0 | 3 | **PULITO** |

**In breve:** i rilievi del giro 2 sono chiusi e le correzioni non hanno rotto niente di quello che ho provato. Non ho trovato nessuna risposta sbagliata dell'interprete. I tre bassi riguardano le prove e un errore poco chiaro.

Codice visto: commit `c27eca61`. I miei programmi stanno in `/tmp/c3-gstack-3/`: sono temporanei, i risultati sono qui. Non ho cambiato nessun file del repo, tranne questo rapporto.
Percorsi corti: `modello`, `prove`, `guasti`, `genera` = i file `*_v5.py` in `lab/rtl-fpga/corsia-v4/`; `cambi` = `cambi_automatici.py`.

## Bassi

### B1. Nessuna prova esegue un programma giusto con R diverso da 2.048 o Rn diverso da 256
Il contratto li lascia liberi (`contratti/ISA.md` r. 44 e 49). `a_mano` (`prove` r. 64) e `genera` (r. 295) mettono sempre 2.048 e 256. I casi con R = 1.024 (`prove` r. 391-392 e 785) sono tutti programmi da rifiutare.

Prova: in `modello` ho scritto 1.792 al posto di `p.rete`, prima a r. 218 e poi a r. 262. **Tutte le prove veloci passano** in tutti e due i casi. Con un programma giusto a mano, due `SEND` nella parte della rete:

| R, Rn, registro | Codice di oggi | Con 1.792 |
| --- | --- | --- |
| 1.024, 256, 800 | 6 e 7, giusti | rifiutato, K7 |
| 512, 64, 450 | 6 e 7, giusti | rifiutato, K7 |

Il codice di oggi è giusto: manca la prova. È basso perché il core costruito ha solo 2.048 e 256 (`carica4.py`).
**Correzione:** in `_casi_a_mano` un programma giusto con R = 1.024 e Rn = 256, con un `SEND` da un core e uno dalla corsia al registro 800; i due cambi entrano in `GUASTI`.

### B2. `cambi` conta come "visto" anche un cambio fermato dal tempo, e con una parte vuota esce 0
- `cambi` r. 73 mette 120 secondi per cambio. `guasti.corri` allo scadere rende `P4: Tardi`, e `cambi` r. 77 lo conta fra i "visti" senza scriverlo.
  Prova: il cambio di r. 203, che non cambia niente, con il tempo a 15 secondi rende `P4: Tardi ''`, cioè "visto".
- Qui, con 2 processi, un cambio che non cambia niente dura 58-85 secondi: il margine c'è, ma su una macchina carica è poco.
- `cambi --parte 300/400` stampa "0 cambi" ed **esce 0**: è lo stesso difetto che il giro 2 (B5) ha fatto correggere negli altri due programmi.

**I 234 "visti" sono messi male?** Non risulta. Ho rifatto un quarto dei cambi (62 su 248) scrivendo il motivo: 60 presi da una prova, 2 uguali, **0 fermati dal tempo**. Anche i 14 uguali salvati hanno finito in tempo. Gli altri 186 non li ho rifatti. In `guasti.txt` il motivo è scritto riga per riga e "Tardi" non c'è mai.
**Correzione:** in `cambi` contare a parte `Tardi` e `MemoryError`, e uscire 1 se ce ne sono; uscire 1 se la parte è vuota.

### B3. Un numero non intero nei nomi, nei posti dei lotti o nelle memorie passa il caricamento
La correzione del giro 2 (`modello` r. 71-73) guarda `init`, `tabella`, `cassetta`, `Rd` e il numero del core. Restano fuori gli altri. Prova (`sonde.py`), un programma giusto con un numero cambiato:

| Cosa | Caricamento | Poi |
| --- | --- | --- |
| registro di un nome 20.0 o 20.5, in un core normale | accettato | `TypeError` di Python |
| larghezza `w` 16.0; posto della cassetta 0.0; `base` di una memoria 0.5 | accettato | `TypeError` di Python |
| `casella` 9.0 | accettato | gira, risultato giusto |

Non dà mai un risultato sbagliato, perché si ferma. Nella corsia i nomi sono già controllati (`modello`, `_nome_posti`). Il controllo che manca è della v4 (`modello_v4.py` r. 196), e un compilatore normale non scrive decimali: per questo è basso.
**Correzione:** in `_leggi` di `modello`, un controllo solo che scorre tutto il documento e rifiuta ogni numero con la virgola, con un caso in P3.

## Consigli (non sono difetti, non contano)
- `RISULTATI.md` r. 17 e il piano dicono "ogni condizione". Cinque `if` senza confronto (r. 43, 167, 188, 263, 296) non hanno un cambio automatico. Li ho provati io: nessun problema (vedi sotto). Si può aggiungere il tipo, o scrivere "ogni condizione composta".
- `prove` r. 813 dice "ogni registro si usa una volta sola". Dal giro 2 non è più vero: il seme 1 è dispari, e in quel circuito 17.119 registri sono riusati.
- Il guasto "letture e caselle mai buttate" viene preso perché il cambio stesso si rompe (`AttributeError`, manca `letti`), non dal controllo delle note. Scritto bene, viene preso lo stesso da P6 (80 note invece di 8). Conviene mettere quella forma.

## Rilievi del giro 2
| Rilievo | Chiuso? | Come l'ho visto |
| --- | --- | --- |
| gstack M1, esterno M1: memoria | **sì** | stesso circuito di P7, 40 Vcycle in una corsa: da 269 a **277 MB**, picco compreso. Il codice vecchio arriva a 1.034 MB in 10. Velocità uguale, fatti girare insieme: 4,1 contro 4,4 s per Vcycle. Quindi i 3,9 s di oggi contro i 2,3 di prima vengono dalla macchina, non dalla correzione |
| gstack M2, esterno M2: P8 | **sì** | i cambi che sfuggivano sono nell'elenco e sono presi; per quelli rimasti vedi B1 |
| gstack B1, esterno B1: numeri di P7 | sì | 3,86 s, 296 MB e 12,9 minuti, uguali al file |
| gstack B2: `guasti.txt` composto | sì | 100 righe, nello stesso ordine di `GUASTI`, 100 PRESO |
| gstack B3: `Limiti` e registro 21 | sì | esempio di `LEGGIMI.md` eseguito dai file, con la corsia su una o due FPGA: funziona |
| gstack B4: `F` enorme | sì | `F` = 10⁹ rifiutato subito (P3) |
| gstack B5: scelta vuota | sì per `prove` e `guasti` | `P8`, `p10`, `P` e `--solo zzz` escono 1; `cambi` no (B2) |
| gstack B6: minimo dei riporti | sì | 0,125 × 400 = 50 |
| esterno B2: valori non interi | sì per i campi chiesti | cinque casi in P3; gli altri campi in B3 |
| esterno B3: `strada` | sì | tolta, e tolta dal piano |

## Cosa ho controllato ed è giusto
- **Prove:** `prove_v5.py --veloce --processi 2` passa tutta (44 s). Le impronte dei file di fuori sono uguali a quelle salvate, e quei file non sono cambiati dal commit `1928850c`.
- **Semi nuovi**, mai usati dalle prove: P4 con i semi 2000-2119, 3.120 programmi, **0 risposte diverse**; P2 con i semi 3000-3199, 200 programmi e 4.548 Vcycle uguali all'interprete RTL, con 9.604 registri riusati.
- **Il riuso dei registri non è a vuoto:** nei 200 circuiti dispari di P2, nella corsia 2.994 registri sono riscritti, in 170 programmi; 415 riscritture cadono nel ciclo di una lettura.
- **Altri 373 cambi miei**, di tipi che `cambi` non fa (`if` sempre vero o falso, istruzioni tolte, elementi tolti da un elenco, `*`, `//`, `|`, `not`, nomi scambiati come L e Lf): 355 presi, 18 sfuggiti. Due sono B1. Sedici non cambiano nessun risultato: 9 sono parametri che la v4 rifiuta lo stesso (45 prove su 45), gli altri 7 li ho letti uno per uno.
- **`UGUALI`: le 10 spiegazioni sono vere.** Quella su `alu` l'ho provata: 4.200 istruzioni vere, tutte quelle che calcolano, con valori a caso nei campi che non hanno: 0 risultati diversi. Le altre le ho seguite sul codice. Nessuna copre un cambio che dà un'altra risposta.
- **Pulizia delle note:** si fa al ciclo 0 di ogni Vcycle e tiene gli arrivi ancora in viaggio, quindi non può nascondere uno scontro a cavallo di una pausa. P5 lo conferma: 120 scontri trovati con un ciclo in meno, come prima.
- **`scritto` senza "chi aveva scritto prima":** giusto. In `_emetti` la corsia viene dopo tutti i core, quindi nessun core può leggere dopo di lei nello stesso ciclo.
- **`RISULTATI.md`:** ogni numero di P1-P9 corrisponde a `prove.txt`, `guasti.txt` e `automatici.txt`. `cambi()` rende davvero 248 cambi.

## Sezioni delle skill
Copia usata: gstack 1.113.3.0 (`96a8f60`).

**`plan-eng-review`**
- Portata: accettata com'è. Un file nuovo (`cambi_automatici.py`), dentro P8. Architettura: nessun rilievo; la seconda forma (copiare il modello della v4) è già nel piano, scartata con il motivo. Qualità: B3. Prove: B1, B2. Velocità e memoria: nessun rilievo.
- Cosa c'è già e cosa resta fuori (C2, C5, C7, V = 2, modello C++): come nel piano, giusto.

```
json + fnxp.bin + fnxc.bin -> K13 -> K1-K12 -> regole v4 -> Limiti
       [P3; altri campi: B3] [P3]  [P3, P4]    [P3]         [P9, anche FPGA 1]
Macchina: core + corsia -> pausa -> lotti -> host -> corsa lunga
          [P1 P2 P4 P6; R e Rn: B1] [P5]  [P2]   [P2 P6]  [P6 P7]
```

- Se va storto: memoria piena in una corsa lunga, ora P6 e P7 la vedono; un cambio fermato dal tempo contato come visto, in silenzio (B2). Buchi critici: 0.
- Lavori: T1 il caso con R = 1.024 e due guasti (B1); T2 `Tardi` e parte vuota (B2); T3 numeri con la virgola (B3). Indipendenti e piccoli. TODOS: nessuno.
- REALITY: premise-table pass "sotto 1 GB" vero, 277 MB a 40 Vcycle, unverified=0 docs/rtl-fpga/corsia-v4/interprete/PIANO.md:71
- REALITY: already-done pass nessun altro interprete isa 5 docs/rtl-fpga/corsia-v4/interprete/PIANO.md:22
- REALITY: surface-check pass esempio di LEGGIMI eseguito lab/rtl-fpga/corsia-v4/LEGGIMI.md:24
- REALITY: binding-decisions pass solo C3, V = 1 docs/rtl-fpga/corsia-v4/CORSIA-v4.md:37
- REALITY: numbers pass tutti uguali ai file docs/rtl-fpga/corsia-v4/interprete/RISULTATI.md:11
- REALITY: deferred-asks pass `banco4.cpp` a C7 docs/rtl-fpga/corsia-v4/CORSIA-v4.md:159
- REALITY: pr-count pass nessuna PR docs/rtl-fpga/corsia-v4/interprete/PIANO.md:7

**`review`** ("full review", `--all-specialists`)
- `Pre-Landing Review: 3 issues (0 critical, 3 informational)`. Portata: niente di estraneo al passo. Completamento del piano: fatti tutti i file e P1-P9.
- `Gate edits: none`: nessuna prova tolta o allentata. Il minimo dei riporti è salito, P7 ha un tetto di memoria in più. Diff guardato a mano: lo strumento di gstack scrive fuori dal repo.
- Specialisti: **non posso lanciare sottoagenti, li ho fatti io in fila** dalle schede. testing e testing-reliability: B1, B2; reliability: B3; performance: niente; maintainability e simplification: i consigli; cross-cutting, security e targeted: niente (nessun segreto nel diff, nessuna rete, nessuna spesa). Non si applicano: api-contract, data-migration, state-machines, design. Quindi il revisore trasversale **non è indipendente**: il parere indipendente è quello del revisore esterno, che non ho letto.

**Saltato, come chiesto:** telemetria, aggiornamenti, scritture fuori dal repo, web, voce esterna, correzioni. **Non rilanciati interi:** `prove_v5.py` senza `--veloce`, `guasti_v5.py`, `cambi_automatici.py`: per quelli ho letto le uscite salvate. Scelte: ho preso le raccomandazioni, **"deciso da Claude, da rivedere"**.

**VERDETTO:** PULITO per le regole del progetto (zero critici, zero alti). I bassi si correggono o si scrivono con il motivo, poi un revisore nuovo li rilegge.
