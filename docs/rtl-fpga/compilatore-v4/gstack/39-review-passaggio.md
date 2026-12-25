# Review f4dad01c..a71b540d (gstack `review`, "full review" con `--all-specialists`, più i controlli di `plan-eng-review` sul foglio)

**Verdetto: PULITO.** Critici 0, alti 0, medi 3, bassi 4. I medi e i bassi sono quasi tutti in `PASSAGGIO.md`; codice e prove cambiati sono giusti.

## Medi (tutti in `docs/rtl-fpga/compilatore-v4/PASSAGGIO.md`)
**M1. Il codice da "usare e non riscrivere" non funziona con 2 FPGA, cioè proprio con il primo passo consigliato.** (§3, tabella; §4, "Consiglio")
- `quota-scambio/scambio.py:15` ha `F = 8` fisso, e la riga 124 lo fissa anche nel valore di serie: `def calendari(self, scad, X, fase, quali=range(F))`. Il foglio vieta anche di cambiare quella cartella.
- Prova (`/tmp/g24-w/s/f2.py`, grafi minimi, `Scambio(...).tratta(100)`):
```
8 as is                      P 72
2 as is                      IndexError list index out of range
2 patched F (scambio.F = 2)  IndexError list index out of range
2, F e valore di serie di calendari cambiati da fuori: P 72
```
- Perché non alto: si vede subito, e da fuori si aggira. Correzione: una riga nelle trappole (F = 8 e L = 14 sono fissi in `scambio.py` e `rete.py`; `lista.so` si costruisce a mano e si indica con `QUOTA_LISTA`; come si cambiano da fuori, o quali funzioni si copiano).

**M2. Gli ingressi del chip passano anche loro da cassetta e `XRCV`, e il foglio non lo dice.** (riga "Parole usate"; §4, passi 1 e 5)
- Foglio: la cassetta è "dove arrivano le parole delle altre FPGA", e `XRCV` legge "quelle parole". Contratto, `ISA-v4.md:58`: "arrivano i valori da fuori: dalle altre FPGA **e dall'host**". `chip4.py` mette infatti un `XRCV` per ogni parola di ingresso.
- Nei passi l'ingresso compare solo al 5, come lotto da scrivere nel file. Ma i suoi `XRCV` occupano posti della cassetta e cicli: vanno nel calendario (passo 1) e nella scelta sul periodo (passo 4). Chi segue l'ordine alla lettera deve tornare sui passi 1 e 4 quando arriva un chip con ingressi (PicoRV32).
- Correzione: aggiungere "e dall'host" alla definizione, e gli ingressi al passo 1.

**M3. Manca la consegna: una regola del contratto e un limite del caricatore.** (§4 passi 1-2; §6 "Limiti")
- `ISA-v4.md:430`: "di uno stesso lotto un core ne riceve al più 16"; `PROGETTO-core-v4.md` §4: "la divisione in lotti deve farlo". Senza, su un programma lo scambio sale da 1.485 a 1.841 cicli (ISA §9).
- Il codice consigliato non lo fa. Prova (`/tmp/g24-w/s/cap.py`): `scambio.entrate` su 200 parole di un lotto lette da un core solo ne dà 200 a quel core.
- Il foglio scrive il limite della raccolta (4.096 passi) e non quello della consegna, che rifiuta allo stesso modo: `carica4.py`, `chiede(len(tab) <= self.lim['NCON'], ... consegna di ... passi)`, NCON = 4096. Nel compilatore nessun controllo lo guarda (`grep NCON`: zero righe).
- Perché non alto: il PROGETTO §4 è fra le letture, e sul Rocket di oggi la consegna è di 1.077-1.090 passi.

## Bassi
**B1. `RISULTATI-lotti-invii.md` §5 è vecchio:** dice che `XRCV` e formato v4 "aspettano il risultato della sintesi di prova". È fatta dal 24/12 (`works.csv`, S1 e S2 "DONE 24/12"); `CONSEGNA.md` e il foglio dicono che si aspettano innesto A e via di Mirco. È una delle letture obbligate.
**B2. L'elenco dei file dell'innesto A è corto** (foglio §2.2: quattro file). `memory-images/ported/2-compiler.patch` cambia anche `documento.py`, `prove.py`, `test_batches.py` e `rules_batches.txt`. Conta solo se A3 parte prima dell'innesto: `documento.py` è quello che scrive il file del programma.
**B3. GitHub Actions senza dire il permesso.** Il foglio dice di lanciare dal ramo nuovo, ma `CLAUDE.md` righe 32 e 36 chiede un sì per i minuti di Actions e vieta i push che le fanno partire. La regola del 24/12 che lo permette sta nel `PIANO-compilatore-v4.md` §4, che non è fra i paragrafi da leggere (§2, §5, §6). Basta citarla.
**B4. Le impronte di `lane-compiler` sono già vecchie oggi.** Il foglio scrive "se cambiano". `sha256sum -c lane-compiler/sources.txt`: 7 file nostri su 11 FAILED. Le rifà l'innesto A; se A3 parte prima, quelle prove sono ferme non per colpa sua. Da scrivere.

## Che cosa ho controllato e va bene
- **Codice:** in `batches.py` cambiano solo le descrizioni, e sono vere (gruppi i meno possibili, lotti no).
- **Prove, rifatte in una copia:** `cuts` 3.000 su 3.000, con gli stessi numeri del log e dei RISULTATI (223, 140, 134 su 969, 68; 41 casi con tanti cicli e costo 0). `faults`: 90 su 90, due volte. `coverage_check.py rules`: 52 pezzi, 41 e 11, 88 guasti. `golden.py`: 753 su 753.
- **Numeri:** 8.200 + 6 × 1.344 = 16.264; 1.030 righe, 6 oltre il tetto; 14 giri (10-23); giri 19, 20, 22 e 23 puliti nelle tabelle dei RISULTATI; il 23 anche nei rapporti `38` e `38b`.
- **Foglio:** esistono tutti i file citati; righe `+++` della modifica 5; 229,9 MHz; A3 = 5 giorni e poi L1; limiti contro `LIMITI`; regola §5.4; 250 e 252 su 256; 221 su 400; 3.713-4.031 contro 2.666; 1,7-3,6 %; ramo, `run.txt` e cancellazione della corsa nel file di Actions; reset prima del caricamento; costanti a 0 non scritte (`documento.py`); forma dei posti in `batches.json`.
- **Passi:** innesto A prima di A3, un solo push, fermarsi per la modifica 5: uguali al foglio di controllo del 25/12. La chiusura si può misurare.
- **Segreti e dati privati:** nessuno nelle righe aggiunte.

## Che cosa NON ho controllato
- La corsa dei cambiamenti a macchina su GitHub Actions (in corso) e il suo stato; "quasi 5 minuti l'uno" per un cambiamento non visto.
- `prove.py` intero e le altre prove di `test_batches.py` (`programs`, `roads`, `disk`...); Rocket e lr10 non ricompilati; 687 MB non rimisurati.
- Che l'innesto A sia entrato o no sul ramo comune di adesso.

## Formato della skill
Pre-Landing Review: 7 rilievi (0 CRITICAL, 7 INFORMATIONAL). Specialista unico `cross-cutting`, fatto da me: nessun danno che non si annulla.
Gate edits: none. `gstack-gate-diff` eseguito, ma il suo elenco copre tutto il ramo unito; i cambiamenti a `test_batches.py` li ho letti a mano: casi e un guasto in più, nessun controllo allentato.
Saltati, come chiesto o perché non ci sono: telemetria e registro, Codex (non installato) e secondo modello, altri agenti, rete, domande (deciso da Claude, da rivedere: nessuna correzione applicata, sola lettura). `/tmp/g24` non è cambiato.

**PULITO** (zero critici e zero alti provati)
