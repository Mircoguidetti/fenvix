# Review di own1.diff e own2.diff (gstack `review`, "full review", `--all-specialists`), albero e847b513

**Verdetto: PULITO.** CRITICO 0, ALTO 0, MEDIO 0, BASSO 3. Sono tre righe di documenti: codice, prove e workflow sono giusti.

## Bassi
**B1. Conto dei cambiamenti a macchina sbagliato di uno.** `RISULTATI-compilatore-v4.md:37` ("visti 4.068 su 4.069", "altri 508") e `risultati/coverage-mutants.txt:22` ("seen in all: 4068").
- Prova: la somma delle 16 righe `mutants seen by` nei log è 4.068, ma dentro c'è `'nobody': 1`, cioè quello sfuggito (`coverage_check.py:1018`). I visti sono 4.067.
- Secondo conto: le parti 2 e 15 di 18 su 4.577 (`todo[i::18]`) sono 255 + 254 = 509, e 4.577 - 509 = 4.068 provati.
- Giusto: "visti 4.067 su 4.068", "altri 509". Va corretto prima di sommare le parti 2 e 15, se no il totale non torna. L'esito non cambia: ne è sfuggito uno solo.

**B2. "Oggi 289" non è più vero.** Stessa riga 37: "stanno in `mutants.txt` con il motivo (oggi 289)". `read_mutants()` sull'albero di oggi ne legge 292: 3 righe le ha aggiunte l'innesto A (`INNESTO-A.md`). 289 vale per il commit `79b2b5df`. Basta scrivere così.

**B3. Una frase vecchia sull'innesto A.** `RISULTATI-lotti-invii.md:120`: A3 "aspetta l'innesto A delle memorie da file e il via di Mirco (`PASSAGGIO.md` §2)". L'innesto è entrato (`5bbe2b14`, già in `claude/agenti`) e il §2 citato ora dice il contrario. Resta solo il via di Mirco.

## Controllato
- **Limiti in `cut_long`, in copia con le cartelle accanto:** a 4, 5 e 6 gruppi `cuts` fallisce, con 57, 33 e 9 casi sbagliati, come scritto. Senza limite 3.000 su 3.000, e i numeri sono quelli di `test-batches.txt` e di L4 (260, 128 su 894, 66, 140, 9).
- **`11**9` al posto di `10**9` in `Opzioni`:** `command` fallisce proprio su `0.0000000005`. Senza quel caso passava. Con il codice giusto passa.
- **Log della corsa 51755957415** (tentativo 1, commit `79b2b5df`), scaricati e confrontati riga per riga: caso, disco, room, uguale, riparto, guasti 0 e 5000 e i 289 motivi sono uguali ai file (267 e 22 giusti; guasti 261 su 261, due volte). `NOT SEEN` è uno solo, nella parte 13. Le parti 2 e 15 sono cadute per un errore 503 nello scaricamento.
- **`test-batches.txt`:** non è della corsa e non dice di esserlo; dal log cambia solo in `cuts`, in due righe di guasti e nei tempi.
- **Workflow:** con un server di prova che dà 503 due volte, il `curl` nuovo riprova e finisce bene. L'impronta sha256 è ancora controllata dopo.
- **PASSAGGIO.md, CONSEGNA.md, LEGGIMI.md:** merge dell'innesto A e suoi file, prove da rilanciare, `sources.py check` (76 file, tutti uguali), coda da 256 o 512, `QUEUE` = 512, massimo 72, regola 4 nel foglio citato: giusti.
- **Specialista `cross-cutting`, fatto da me:** nessun danno che non si annulla, nessun controllo allentato (la prova `cuts` ora chiede di più). Nessuna chiave e nessun dato privato nelle righe aggiunte.

## Non controllato
- Parti 2 e 15: la corsa è ancora in corso (tentativo 2, rifà anche la 13). È dichiarato, non è un rilievo. "Finita e letta" in `CONSEGNA.md` sarà vero solo dopo.
- Non rifatti qui: le altre parti di `test_batches.py`, `prove.py`, `golden.py` e i cambiamenti a macchina (letti solo i log); le prove dell'innesto A e di `fewer-bram`.
- Saltati come chiesto: telemetria, web, altri agenti, domande. Nessuna correzione applicata (deciso da Claude, da rivedere). `/tmp/g27` non è cambiato.

Pre-Landing Review: 3 issues (0 critical, 3 informational). Gate edits: none (letto a mano, `gstack-gate-diff` non lanciato). **PULITO**
