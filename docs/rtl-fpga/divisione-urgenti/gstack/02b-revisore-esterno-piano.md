# Revisore esterno, piano, giro 2 (23/12/2026)

**Esito: NON PULITO.** Critici 0, alti 1, medi 0, bassi 4.

**Il piano darebbe una risposta giusta e onesta?** Sì nel metodo: confronto con oggi e con la divisione cieca, tre semi per tutti, X rifatto, regola scritta prima, limiti controllati da `verifica.py`.
**I programmi fanno quello che dice il piano?** Non ancora: il primo (`grafo.py`) si ferma sempre, quindi oggi la risposta non arriva.

## Rilievi
1. **ALTO: `grafo.py` si ferma sempre con `KeyError: 'nv'`.** `cattura` chiede a `dividi_fpga` tante parti quanti sono i pozzi. I vertici non sono mai più dei pozzi, quindi scatta `elif not liste or nv <= F` (`dividi_fpga.py`,
   metodo `guardia`): KaHyPar, anche quello finto, non viene chiamato e `preso` resta vuoto.
   Prova: circuito finto da 464 registri, `grafo.py` com'è → `line 68, nv = h['nv'], KeyError: 'nv'`; `cattura` da sola → `metodo guardia preso {}`. È successo anche su Rocket, nella corsa già in moto: `/tmp/u/grafo.log` finisce con lo stesso `KeyError: 'nv'` e `grafo.pkl` non c'è.
   Correzione: due chiamate. La prima con F = 8 e il KaHyPar finto (`blockID` = 0) per prendere l'ipergrafo; la seconda con F = nv e `a_caso` finto, con `randrange` che dà 0, 1, 2, ... Provata sullo stesso circuito:
   `grafo.py` finisce e `dividi_urgenti.py` gira, nuova e cieca. Aggiungere una prova su un circuito piccolo.
2. **BASSO: il conto svelto non può ridare 20.165 parole (§5).** `Grafo.conto` lavora prima di impacchettare i contatori e con tutte le letture anticipate: ogni contatore da 1 bit vale una parola. In A2 le parole di oggi sono 34.865 senza
   impacchettare (15.694 di contatori) e 20.165 con (994 di contatori): `a2-misura/{oggi,A2}-k96-a-a0.txt`. Non cambia il periodo, che viene dalla compilazione.
   Correzione: contare i 16 contatori di un pacco come una parola e scegliere le letture, oppure prendere le parole da `prepara_corta.py` e correggere il §5.
3. **BASSO: manca il km1 con cui il piano sceglie la cieca (§3.5).** `kahypar_parti` torna solo i blocchi; il file salvato ha `conto` con `ops, urgenti, da, a`, niente km1. Correzione: calcolarlo sugli iperarchi di `g.archi`, stamparlo e salvarlo.
4. **BASSO: manca il filtro del 3 % scritto in testa a `dividi_urgenti.py`.** Il testo dice "fra quelli con il lavoro totale entro il 3 %"; il codice fa solo `min(trovate, key=lambda t: max(t[0]['urgenti']))`.
   Correzione: controllare i pesi per FPGA dopo KaHyPar e scartare chi supera il 3 %, oppure togliere la frase.
5. **BASSO: due comandi non funzionano come sono scritti.** (a) `python del venv -I` per `grafo.py` e `dividi_urgenti.py`: `ModuleNotFoundError: No module named 'numpy'`; funziona il python di sistema con `PYTHONPATH` del venv, come in `catena.sh`.
   (b) `otto.py --matrice` con le sole righe `coppie_da_` che stampa `prepara_corta.py`: `MANCA: vcpl e vcpl_senza_sposta`, uscita 2. Correzione: cambiare la riga d'uso; aggiungere le due righe `vcpl` al file della matrice (non entrano in `TX_NS`).

## Nota, non è un rilievo
Sul circuito finto (a caso, non somiglia a Rocket) i due passi pareggiano il lavoro urgente ma lo aumentano: la FPGA più carica passa da 114 a 240 operazioni, la cieca a 192. Il confronto con oggi del §4 lo farebbe vedere. Conviene guardare
il conto svelto prima di spendere le ore di compilazione.

## Cosa NON ho verificato
Le divisioni vere di Rocket (il grafo non c'è ancora), il periodo, il tempo stimato di 6 h. Non ho rifatto i numeri del §2.
Prove in `/tmp/rev02b/` (`prova.py`, `e2e.py`).
