# Review a71b540d..b16612bb (gstack `review`, "full review", `--all-specialists`)

**Verdetto: PULITO.** CRITICO 0, ALTO 0, MEDIO 0, BASSO 3.

## Bassi
**B1. Con costo 0 K non arriva mai a 7, e un limite a 5 o a 6 gruppi passa ancora.** (`test_batches.py:443`; `RISULTATI-lotti-invii.md`, "Rilettura finale": "Con costo 0 [...] Ora K arriva a 7")
- Causa: i semi con K = 7 e `s % 4 == 1` sono 50 (53, 113, 173...) e hanno tutti `s % 6 == 5`: la riga 444 cambia il loro costo in uno maggiore di 0.
- Prova, contando le chiamate nei 3.000 casi: con costo 0, K da 1 a 6 e mai 7; al più 5 gruppi (14 casi). Con `min(most, 5)` e con `min(most, 6)` in `cut_long`: 3.000 su 3.000, `ALL GOOD`.
- Il codice di oggi è giusto e il limite a 4 si vede: è un buco della prova e una frase non esatta.
- Correzione: con `s // 60 % 3` al posto di `s // 10 % 3` il limite a 5 si vede (5 casi sbagliati), quello a 6 ancora no: serve anche un caso che abbia bisogno di 7 gruppi. Oppure si scrive "fino a 5 gruppi" nei RISULTATI.

**B2. Il permesso per GitHub Actions è citato dal posto sbagliato.** (`PASSAGGIO.md:104`)
- Il foglio manda a `PIANO-compilatore-v4.md` §4. Lì (riga 102) c'è solo "regola del 24/12": non c'è il sì di Mirco, né che la regola vale più di `CLAUDE.md`.
- Chi vede solo il repository, e legge in `CLAUDE.md` riga 36 che serve un sì, non può controllare. Il testo giusto è in `lavori-lanciabili/CONTROLLO-25-12-memorie.md` (righe 124 e 126): "regola 4 di Mirco del 24/12 [...] prevale su [...] `CLAUDE.md` [...] non serve un altro sì". Basta cambiare la citazione. La regola originale sta nelle istruzioni del progetto, che non vedo.

**B3. La frase vecchia sulla sintesi resta in un terzo documento.** `RISULTATI-compilatore-v4.md:285`: lotti "in revisione", e `XRCV` e formato v4 "aspettano il risultato della sintesi di prova". I lotti sono chiusi (giri 22 e 23) e la sintesi è fatta. I rapporti 39 e 39b citavano solo gli altri due documenti, che sono corretti.

## I rilievi del giro prima
- **39:** M1, M2, M3, B1, B2 e B4 corretti; B3 corretto, con la citazione da cambiare (B2 qui).
- **39b:** M1, B1, B2, B3, B4, B6 e B7 corretti; B5 corretto per il limite a 4, non fino a K = 7 (B1 qui).

## Controllato
- **Limite a 4 in `cut_long`, in una copia:** 14 casi sbagliati, la prova fallisce. Senza limite: 3.000 su 3.000, numeri uguali al log e ai RISULTATI (308, 140, 128 su 894, 66, 14). Con costo maggiore di 0 anche un limite a 4 o a 6 in `cut` si vede (18 e 4 casi).
- **Guasti:** 90 su 90, due volte. `coverage_check.py rules`: `ALL GOOD`, 88 guasti nei lotti, come scritto.
- **`quota-scambio`:** 2 FPGA danno `IndexError`, anche con `scambio.F = 2`; cambiando anche il valore di serie di `calendari` gira. `entrate` dà a un core 200 parole di un lotto. `L = 14`, tetto 250 e `tutto.sh` righe 8-9: giusti.
- **Foglio:** elenco dei file della modifica 2, `NCON` 4.096 mai controllato dal compilatore, ISA §9 e PROGETTO §4, ingressi in `chip4.py`, `installa-rocket.sh`, `sources.py check` (dice già 9 file nostri cambiati), workflow. I file citati esistono.
- **Specialista `cross-cutting`, fatto da me:** nessun danno che non si annulla. Nessun controllo allentato. Nessuna chiave e nessun dato privato nelle righe aggiunte.

## Non controllato
Le altre parti di `test_batches.py` (solo `cuts` e `faults`), `prove.py`, `golden.py`, i cambiamenti a macchina e GitHub Actions; Rocket e lr10. Saltati come chiesto: telemetria, rete, altri agenti, domande. Nessuna correzione applicata (deciso da Claude, da rivedere); `/tmp/g25` non è cambiato.

Pre-Landing Review: 3 rilievi (0 critical, 3 informational). Gate edits: none (letto a mano, `gstack-gate-diff` non lanciato). **PULITO**
