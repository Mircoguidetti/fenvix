# gstack `review`, tutti gli specialisti: la misura di Verilator su lr10 (25/12/2026)

**PULITO: 0 critici, 0 alti, 3 medi, 8 bassi.** I numeri principali (19,92, 19,96, 109,8, 2,15, 2,8, 3,4, 4,3) sono giusti e le regole di `PIANO.md` sono applicate come scritte.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato (rifatto con un terzo programma):** 114 righe, 48 + 10 = 58 corse, tutte `ok`; kHz = cicli / secondi in tutte e 58; tutte le mediane; una sola coppia di corse oltre il 10% (`thread-pgo`).
- **Verificato:** `choose.py` e `allcores.py`, rilanciati sulle righe grezze, ridanno le stesse `NUMBER`, `REFERENCE`, `NO_PROFILES`, `PAPER`, `UNSTEADY`, `RATIO`, `MISSING`.
- **Verificato (in copia):** `compare_c8a.sh` dà 71 righe uguali e lo stesso file salvato. Con un guasto messo apposta nel file awk mostra la differenza ed esce con 1. `version_test.sh`: solo il passo `run`, con programmi finti.
- **Verificato sull'articolo v2 (WebFetch, che risponde a domande e non dà il testo intero; con `curl` arXiv è bloccato, 403):** 9,27 con 28 thread, 6,27 con 32, core, cache, 5.006, g++ 10.5, da 2 a 32 thread, programma non nominato.
- **NON verificato:** Verilator non è stato ricompilato né rilanciato (vietato in questo giro); ora di accensione e fattura AWS; i cicli del motore, presi da `synthesis_speed.txt`.
- **gstack:** `SKILL.md`, `sections/`, `gate-integrity.md` e l'unico file in `specialists/` (`cross-cutting.md`), letto e applicato da me, senza un secondo agente. Codex non usato. Telemetria, registro e programmi `gstack-*` non lanciati, su richiesta. Controllo dei segreti sui file nuovi: niente.

## Rilievi provati
**1. MEDIO - §2: "Più thread: è la parte più grande, ed è misurata" non regge.** Dipende dalla corsa a 28 thread, che il §3 chiama sospetta.
Prova: 24 thread 14,4701; 28 thread 12,9336 (finestre da 9,27 a 14,83); 32 thread 15,6976. Con 12,93 i passi sono × 1,40 e × 1,46. Con il valore a metà fra 24 e 32 (15,08) diventano × 1,63 e × 1,26: l'ordine si rovescia. In più il documento mette "quanto pesa ciascuna causa" fra le cose NON verificate.
Testo: "- **Più thread:** da 28 a 64 è × 1,46 nelle corse fatte, ma la corsa a 28 è sospetta (§3). Se a 28 la velocità fosse a metà fra 24 e 32 thread (15,08), i due passi sarebbero × 1,63 e × 1,26. **Quale parte sia più grande non è stabilito.**"
E nell'ipotesi sulla versione: "...basterebbero a spiegare il × 1,40 (almeno 1,28 × 1,21 = 1,55), ma con il valore più basso non un × 1,63."

**2. MEDIO - §4: "229,9 MHz (la sintesi fatta)" sta in una tabella a 324 core, ma la sintesi era con 64.** Il documento non lo dice, e non dice che 324 core non sono mai stati sintetizzati.
Prova: `synthesis_speed.txt`, riga 1: "clock 229.9 MHz, 64 cores"; "most|with the exchange module|127"; a 324 core Block RAM al 249%, al 92% solo con E2 e K1. `CONTROLLO-25-12-k1-sintesi.md`: "NON verificabile gratis: il clock a 324 core; se Vivado riesce a piazzarli".
Testo, colonna: "229,9 MHz (sintesi con 64 core)". Sotto la tabella: "Vale solo se 324 core stanno in ogni FPGA e reggono quel clock. Il circuito sintetizzato ne tiene al più 127; con le modifiche E2 e K1 ci stanno sulla carta (Block RAM al 92%), ma nessuna sintesi l'ha provato."

**3. MEDIO - i fogli di lancio dicono ancora di lanciare la misura.** Il sì di Mirco era per una misura sola.
Prova: `COME-SI-LANCIA.md`: "**1. Lancio, una volta sola**", con il comando; nessuna riga dice che è fatta. `TABELLA-DI-MARCIA.md` r. 139: "Entro il 27/12 | lanciare la misura di Verilator"; r. 103: "non l'abbiamo mai misurato noi". Il blocco automatico c'è, ma `PIANO-97-CORE.md` §5 dice che da un'altra regione di CloudShell non vale. Rischio: fino ad altri 22,39 €.
Testo, in cima a `COME-SI-LANCIA.md`: "**MISURA GIÀ FATTA IL 25/12: non lanciare niente.** Risultati in `RISULTATI-MISURA.md`." In `TABELLA-DI-MARCIA.md`, r. 139: "**Fatto il 25/12:** 19,96 kHz, `../verilator-lr10/RISULTATI-MISURA.md`"; r. 103: "**Misurato da noi il 25/12: 19,96 kHz.** Il 5,5× sale da 51 a 109,8 kHz."

**4. BASSO - §1 e §2: "19,42 kHz, il 2,2% in meno".** I due numeri non vanno insieme.
Prova: 19,4160 / 19,9605 = -2,7%. Il -2,2% è la mediana dei 5 rapporti di coppia (riga `RATIO`).
Testo §1: "la velocità è 19,42 kHz contro 19,96. Coppia per coppia la mediana è -2,2%, ma la regola scritta prima dice 'non deciso', quindi vale il più alto." §2: "...la mediana delle coppie è -2,2%, non deciso."

**5. BASSO - §1: clang "è il 4,5% più lento di g++".**
Prova: 18,8833 / 19,7293 = 0,957, cioè 4,3% più lento; è g++ a essere il 4,5% più veloce. Testo: "è il 4,3% più lento di g++".

**6. BASSO - §1: "la fortuna della scelta non c'entra" vale per 19,92, non per 19,96.**
Prova: 19,96 è la più alta fra più mediane (`PIANO.md` §3, punto 10), quindi è scelta dopo aver visto le corse. L'effetto è 0,2%.
Testo: "...quindi la fortuna della scelta non entra nel 19,92. Il 19,96 è la mediana più alta, per regola: può contenere un po' di fortuna, ma dista solo lo 0,2%."

**7. BASSO - §1, riga "senza profili, quello che un cliente ottiene seguendo la guida: 19,73".** Anche il 19,92 è senza profili: stessa configurazione, stesso programma. E la guida consiglia clang.
Prova: righe `NUMBER` e `NO_PROFILES`, tutte e due `guide-gcc 64 auto`; `PIANO.md` §2: "la guida consiglia clang". Con clang: 18,88.
Testo: "Il migliore senza profili nella tappa delle opzioni: stessa configurazione del numero, 3 corse | 19,73". Sotto: "Il numero stesso è senza profili. Con clang, come consiglia la guida, si ottiene 18,88."

**8. BASSO - `verilator-5006-5054.txt` promette più di quello che contiene, e `version_test.sh` non controlla.**
Prova: l'intestazione dice "right cycle with the expected fingerprints", ma nelle righe le impronte non ci sono. Il registro vero (`/tmp/v5006/r3-2.log`) viene da un altro script, `run.sh`, che taglia a 200 caratteri: si vedono 13 cifre su 16 della prima impronta e niente della seconda. I cicli sono giusti in 8 su 8. Con un programma finto che cade (exit 134), `version_test.sh` stampa "5006  kHz  cycles" ed esce con 0.
Testo dell'intestazione: "Run with an earlier script with the same commands; every run ends at the right cycle; the fingerprints were cut in the log, so they are not fully checked." In `version_test.sh`: fermarsi se il ciclo o le impronte non sono quelli di `results/3x3-reference.txt`.

**9. BASSO - §3: "un server da 32 core ha un altro processore e meno cache" è scritto come un fatto, senza fonte.**
Prova: nel documento non c'è una fonte e nel repo non ho trovato la cache di server AMD da 32 core. Testo: "un server da 32 core può avere un altro processore e un'altra cache, e **non l'abbiamo misurato**".

**10. BASSO - "opzioni dell'articolo": l'articolo dice solo `-O3`.**
Prova: articolo: "with all optimizations enabled (-O3)". `--x-assign 0` viene dal Makefile della demo (`rules.mk` r. 60). Testo, alla prima citazione nel §2: "quelle dell'articolo (`-O3`, con il resto preso dal Makefile della demo di Parendi)".

**11. BASSO - §5: gli orari di accensione e raccolta non sono in nessun risultato salvato.**
Prova: `grep "09:45:16\|11:12:39"` nelle due cartelle `verilator-lr10` trova solo un commento in `read_c8a.py` r. 65. Il conto è giusto (3,89 € l'ora; 3,63 e 5,67 €).
Testo: "Gli orari di accensione e raccolta sono RIPORTATI dalle scritte di CloudShell incollate in chat, non salvate qui." Vale anche per "Non è rimasto acceso niente".

## Controllato e giusto
Tabella del §4 e soglie (2.277, 3.717, 2.931 cicli; 408 e 322 MHz); obiettivo 1 da 27,8 a 59,9; confronti a 4,1, 4,3 e 5,2; × 1,21; 2,5 volte; coppie da 1,28 a 1,60; righe aggiunte in `PIANO.md` e `RISULTATI-KIT.md`. I due programmi sono scritti in modo diverso e contano la cosa giusta; condividono solo dati e ipotesi.

Pre-Landing Review: 11 rilievi (0 critici, 11 informativi). Gate edits: none, nessuna prova tolta o allentata.

**PULITO**
