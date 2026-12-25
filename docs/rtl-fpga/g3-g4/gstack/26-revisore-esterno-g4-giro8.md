# G4, revisore esterno, giro breve sull'ultima correzione (commit 8b3d10b6, diff da 1504664a)

## Verdetto: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO
Il MEDIO di 23 e 24 è corretto: nessun guscio giusto è più `WRONG` per un `force` nelle prove fatte, e un guscio con righe sbagliate prima della fermata resta `WRONG`. La regola nuova ha un piccolo punto cieco dopo il `force`, da scrivere come limite (B1).

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con comandi eseguiti (file in `/tmp/rev59/ext`):**
- **Seme 235 rifatto da zero** (`fuzz_comb.py --seeds 235:235 --variants 2`): `same 1 stop_run 1`, exit 0. Prima era `WRONG`.
- **`prova_classi.py`**, sui gusci già fatti dagli autori: `190:1:right` dà `stop_run`; `554:0:before` e `522:2:before` danno 3 `WRONG` ciascuno. Exit 0 per tutti e tre, uguale alle uscite degli autori.
- **"429 su 429"**, rilanciato `scan.py` (programmi copiati): 96 + 56 + 109 + 56 + 56 + 56 = 429 `stop_run`, 0 `WRONG`, 6 banchi, 56 istanti, 2 valori. Nel banco 319 v33 altre 56 corse finiscono senza fermata e con righe diverse: sono tutte `order` (`differ.py`), quindi nemmeno lì un guscio giusto è `WRONG`.
- **Banco nuovo, non degli autori** (`late3.py`: seme 190 variante 1, `force` in 56 istanti e con 2 valori):
  - guscio giusto: 105 fermate su 105 `stop_run`, 15 delle quali erano `WRONG` con la regola vecchia; le altre 7 corse sono `same`;
  - guscio sbagliato (`o1` errata quando 8 bit di `i1` valgono N, per i 54 N che senza `force` danno `WRONG`): vedi B1.
- **`genera.py`**: letti i controlli del guscio. "Si ferma al più tardi al fronte dopo che il valore forzato è diverso dal suo" è vero.

**NON verificato:**
- gli altri casi di `prova_classi.py` (il conto 815 / 106 / 10 non è cambiato con questo diff: `right` non aggiunge corse con difetto);
- il seme 190 rifatto da zero: usato il guscio già fatto dagli autori;
- gli altri semi di GitHub Actions, i Rocket, `prova_pico.sh`, `rifai_g12.sh`.

## Rilievi

### B1. BASSO: un errore del guscio che nasce dopo il `force`, sull'uscita forzata, può essere `stop_run`
**Causa:** `lab/rtl-fpga/g1-g2/fuzz_comb.py`, funzione `classify`, `end = max(int(m[1]), int(at[1]) - 10)`, senza più un limite fra `force` e fermata. Finché dura il `force`, le righe mostrano il valore forzato e non quello del guscio. Se il guscio calcola un valore sbagliato proprio lì, si ferma con il motivo giusto e le righe prima sono uguali a quelle del chip.

**Prova** (`late3.py`, 56 istanti per 2 valori per 54 difetti):
```
DEFECT new WRONG / old WRONG         3315
DEFECT new stop_run / old stop_run     20
DEFECT new stop_run / old WRONG         7
(uguali alla corsa del guscio giusto 2706)
K=1  V=1 N=238: force 16,  fermata 35  (il guscio giusto non si ferma)
K=22 V=1 N=124: force 226, fermata 245 (il guscio giusto non si ferma)
```
Quindi 27 corse su 3.342 sono `stop_run` con un guscio sbagliato: 20 lo erano già con la regola vecchia, 7 sono nuove.

**Perché solo BASSO:** l'errore deve cadere per la prima volta nei due giri del `force`, sull'uscita forzata, e solo circa un banco su 10 ha un `force`. Tutti i 54 difetti sono `WRONG` nello stesso banco senza `force`.

**Correzione più piccola:** una frase in testa a `fuzz_comb.py`, vicino a `stop_run`: "an error of the forced output that begins after the force is not seen: the other benches see it". Nessun cambio al codice è necessario.

## Risposte alle domande
1. **Rilievo corretto?** Sì.
   - Guscio giusto: mai `WRONG` per un `force`, in 429 + 105 fermate e nel seme 235.
   - Guscio sbagliato prima della fermata: resta `WRONG` se le righe sono diverse prima di `max(force, fermata - 10)`. Confermato dai due casi `before` e dalle 3.315 corse qui sopra.
   - Difetto nuovo: solo B1.
2. **Frasi cambiate: vere.**
   - `RISULTATI-g3.md`: "429 su 429", 6 banchi, 56 momenti, due valori: rifatto. "Mai" vale per le corse provate, e la frase dà il numero.
   - `RISULTATI-g4.md`, righe 6 e 7: vere. La riga 6 descrive ora la regola corretta e la riga 7 dice che la prima versione era un'altra. I semi 190 e 235 sono a posto, e il 190 è in `prova_classi.py`.
   - Testa e commenti di `fuzz_comb.py` e `prova_classi.py`: veri; manca solo il limite di B1.
   - Commento di `EFFECTS` in `genera.py`: ora le frasi sono in ordine.

**Cartella rivista:** `git status` vuoto. C'è una cartella `__pycache__` in `lab/rtl-fpga/g1-g2`, ignorata da git, creata alle 07:34 durante la revisione, probabilmente dal mio lancio di `prova_classi.py`; non l'ho cancellata perché non posso escludere che sia dell'altro revisore.
