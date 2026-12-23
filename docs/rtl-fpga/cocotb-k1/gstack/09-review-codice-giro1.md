# K1, codice e risultati: gstack `review`, giro 1 (23/12/2026)

Bersaglio: tutti i file di `lab/rtl-fpga/cocotb-k1/` (nuovi, non in git). Revisore nuovo, sessione non interattiva.
**Esito: PULITO (solo rilievi bassi). 0 CRITICI, 0 ALTI, 0 MEDI, 4 BASSI.** Nel giudizio e nelle controprove non ho trovato
né un "torna" sbagliato né un falso errore. `rerun.sh` non esce con 0 nei casi sbagliati che ho provato.

## Cosa ha verificato / cosa NON ha verificato
- **Letti per intero:** i 7 file di K1, il piano, `banco.py`, `test_pico.py` e `k0.py` di K0. Di `g1-g2/` solo le parti che K1 usa.
- **Corsa da zero a 6db27969** (`/home/claude/k1/base/work/`, non mia): finita, 23 corse su 23 e 1.201 controprove su 1.201. L'ho
  rigiudicata da una copia: stesso risultato, uscita 0. Uguale alla prima prova (`try`) in tutti i campi, tranne i secondi.
- **NON verificato:** la corsa a c1ad3fd4, ancora in corso; un guscio vero dopo G3 o G4 (non esiste: esiti costruiti da me).
- **Coperture mancanti della skill:** la voce esterna non è disponibile (Codex non è installato). La skill vuole anche un secondo
  revisore lanciato a parte (passo 4): qui non ho lo strumento per lanciarlo, quindi quella lettura l'ho fatta io.
- **Non fatti:** avvio della skill, telemetria, onboarding, registro delle revisioni, e il controllo automatico dei "gate" (vuole un
  diff in git). Il controllo di precisione non serve, perché non ci sono critici.

## Prove sul giudizio (`/tmp/rev-k1-codice-gstack/`, `check.py` e `cli.py`)
| Che cosa ho provato | Risultato |
| --- | --- |
| Esiti giusti costruiti con `OMIT` di oggi, vuota e in tre modi parziali, a 6db27969 e a un altro commit (10 casi) | nessun falso errore; 1.188-1.201 controprove per caso, tutte notate |
| L'esito di una corsa dato al posto di quello di un'altra, 504 scambi per caso | rifiutati tutti |
| 105 giudizi guasti, ognuno dimentica un campo diverso | le controprove se ne accorgono in tutti e 105 |
| Dal comando `judge`: 8 valori sbagliati, ai due commit | uscita 1 in tutti e 16 |
| Dal comando `judge`: esiti di oggi con `OMIT` vuota o parziale; una corsa che manca | uscita 1 |
| `rerun.sh` senza argomenti, con cartella che esiste, con commit che non esiste | uscita 2, 1, 128 |

## Rilievi
**B1. BASSO (fiducia 10/10). `RISULTATI.md:59`: "i 26 `full_case`" è un numero sbagliato.**
- **Prova:** in `picorv32.v` i `full_case` sono 10 e i `parallel_case` 16. Il 26 è la somma: il resoconto di `genera.py` dice "26
  `full_case`/`parallel_case`".
- **Rimedio:** "i 10 `full_case`".
**B2. BASSO (10/10). `RISULTATI.md:64`: "due file C++", ma `shell-args` ne stampa tre.**
- **Prova:** `k1.py:38-39` e il comando fatto girare: `guscio_picorv32.cpp`, `guscio_comune.cpp`, `nomi.cpp`.
- **Rimedio:** "tre file C++".
**B3. BASSO (10/10). `k1.py:114`: se la costruzione dal Makefile (Q6) fallisce, lo script non nomina la prova e perde tutte le altre.**
- **Prova (`crash.py`):** con un guscio che non si costruisce, `run` muore con `FileNotFoundError: .../sim_build/Vtop`, perché apre
  l'eseguibile senza guardare se c'è. `outcomes.json` si scrive solo alla fine (`k1.py:320-322`, letto nel codice), quindi `judge` non parte.
- **Perché BASSO:** l'uscita resta diversa da 0, nessun falso sì. Il piano però promette "esce con 1 e la nomina".
- **Rimedio:** se l'eseguibile manca, `engine_programs` vuoto e un errore nell'esito: così è il giudizio a dire "Q6 NOT AS EXPECTED".

**B4. BASSO (9/10). `Makefile:1-3`: l'uso a mano, seguito alla lettera, dà un test fallito anche con un guscio sano.**
- **Prova:** il commento non nomina il filtro, quindi partono tutti i test di `test_k1.py`. `write_output` vuole `on_top`: sul guscio
  sano con `picorv32` in cima fallisce, "contains no child object named u" (provato con il runner, non con il Makefile). Fallisce
  anche `internal`, come in Q10.
- **Rimedio:** aggiungere al commento `COCOTB_TEST_FILTER='\.ports$'`.

## Il codice fa quello che dicono piano e risultati?
- **Scope Check: CLEAN.** Diff letto per intero (7 file). Q1-Q15, C1, C2 e C3 ci sono tutte. In più rispetto al piano c'è solo
  `chip_last_case`, che dimostra la causa di Q15, come il piano chiedeva.
- **Una differenza innocua:** il piano dice di riusare `giudica` di `k0.py`; `read_results` la riscrive, perché servono anche due
  test per corsa e i campi separati.
- **RISULTATI.md:** a parte B1 e B2, i numeri che ho controllato sono veri: valori del firmware, 621.534, 91 scambi, 144, 307.385,
  8 voci del `case`, 24 cicli, versioni. La corsa intera è durata circa 13 minuti (il file dice "circa 15").
- **Da non dimenticare:** le righe 18-19 danno già per fatta la corsa a c1ad3fd4, e la cartella `risultati/` non c'è ancora. Le due
  cose sono vere solo se quella corsa torna e i file si copiano.

## Pre-Landing Review: 4 issues (0 critical, 4 informational)
Gate edits: none: file nuovi, nessun controllo esistente toccato.
Nessuna correzione fatta. Raccomandazione: correggere B1-B4, senza un giro 2 per questi (deciso da Claude, da rivedere).
