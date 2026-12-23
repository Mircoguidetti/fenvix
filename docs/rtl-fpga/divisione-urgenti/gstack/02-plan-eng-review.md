# Revisione tecnica del piano e dei programmi, giro 2 (23/12/2026)

**Esito: NON PULITO.** 0 critici, 0 alti, 2 medi, 5 bassi. I medi e l'alto del giro 1 sono corretti nel piano. I 2 medi nuovi sono nei programmi: la catena si ferma con un errore e la misura non arriva in fondo.
Si correggono in pochi minuti e nessuno dei due dà un numero sbagliato di nascosto.

- **Skill:** gstack `plan-eng-review` 1.0.0: perimetro, architettura, qualità, prove, prestazioni. Non eseguiti: script di avvio, telemetria, domande, ricerca web, registro. Revisore esterno: lo lancia un altro.
- **Oggetto:** `PIANO.md` (md5 `7577455e…`), `grafo.py` (`4dc47ca3…`), `dividi_urgenti.py` (`5fd61393…`), `prepara_corta.py` (`b65ecf1e…`). Correzioni proposte, non applicate.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato:** i tre programmi letti riga per riga accanto a `prepara.py`, `dividi_fpga.py`, `misura.py`, `rete.py`, `insieme.py`, `otto.py`; prove piccole in `/tmp/rg2` (non nel repo); i registri delle corse in `/tmp/u`.
- **NON verificato:** nessuna divisione nuova sul chip vero (il grafo non esce, M1), quindi non so se l'idea guadagna. `dividi_urgenti.py` è provato solo su un grafo finto da 400 vertici: gira, e tiene insieme i vertici uniti.
  Il confronto con `prepara.py` è fatto solo su a1, non su a0 e a2.

## Rilievi MEDI

### M1. `grafo.py` si ferma sempre: non cattura mai l'ipergrafo
`(10/10)` `grafo.py` r. 46 chiama `dividi_fpga` con F = numero dei pozzi. Ma `dividi_fpga.py` r. 198 dice `elif not liste or nv <= F:` e in quel caso non chiama KaHyPar. I vertici sono sempre al più quanti i pozzi, quindi il finto KaHyPar non riceve niente.
**Prova:** la corsa vera, `/tmp/u/grafo.log`: `File ".../grafo.py", line 68 … nv = h['nv'] … KeyError: 'nv'`. Su un grafo di 7 pozzi: `metodo guardia catturato {}`.
Senza grafo non esistono né la divisione nuova né la cieca: la misura non risponde.
**Correzione (provata sul grafo piccolo):** due chiamate. (1) `dividi_fpga(g, pozzi, a_caso=X)`, con `X.randrange` che dà 0, 1, 2…: una parte per vertice, per coni e letture. (2) `dividi_fpga(g, 2)` col finto KaHyPar e `blockID(v) = v % 2`: dà l'ipergrafo.
Fermarsi se `d.metodo` della seconda non è `kahypar` o se i vertici delle due non sono uguali.

### M2. Quello che salva `prepara_corta.py` non si apre con `insieme.py`, `limite.py` e `controlla.py`
`(10/10)` `prepara_corta.py` r. 41 salva una divisione finta, `SimpleNamespace(NX, NY, k, km1)`. `rete.py` r. 50 (`self.rifai(self.div)`) la usa appena apre la FPGA, **prima** di leggere quella di `--div`; `calendario.py` r. 70 vuole `div.core`.
**Prova:** `rete.Fpga` su `/tmp/q/a0/fpga0.pkl` con la divisione finta: `AttributeError: 'types.SimpleNamespace' object has no attribute 'core'`. I tre programmi passano tutti da lì (`insieme.py` r. 26, `controlla.py` r. 14, `limite.py` r. 106).
Il controllo `--uguale-a` non se ne accorge: guarda solo NX e NY.
**Correzione (provata sulla FPGA 0 di a0: si apre):** dopo `ridividi.py`, mettere in `fpga<p>.pkl`, al posto di quella finta, una divisione vera (quella del seme 1). `quota-scambio` non si tocca.

## Rilievi BASSI
- **B1. Le righe d'uso non funzionano.** `grafo.py` r. 7 e `dividi_urgenti.py` r. 9 dicono "python del venv, `-I`". **Prova:** `venv/bin/python -I grafo.py` dà `ModuleNotFoundError: No module named 'numpy'`. **Correzione:** scrivere il comando vero (python3 con `PYTHONPATH` del venv, senza `-I`, come in `/tmp/u/catena.sh`).
- **B2. `otto.py --matrice` rifiuta l'uscita di `prepara_corta.py` (§3.6).** **Prova:** con le sole righe `coppie_da_*`: `MANCA: vcpl e vcpl_senza_sposta`, esce con 2. Con due righe finte in più, sulla divisione di oggi, dà 3.560 e 7.510 ns, cioè 890 e 1.878 cicli: giusti. **Correzione:** stampare anche `vcpl 1` e `vcpl_senza_sposta 1`, scrivendo che non si usano.
- **B3. La cieca si sceglie col km1 (§3.5), ma il km1 non si vede e non indica la migliore.** `dividi_urgenti.py` non lo stampa né lo salva. **Prova** (A2, k 96, a0, semi 1 / 2 / 3): km1 114.519 / 114.766 / **114.279**, VCPL 4.605 / 4.553 / **5.272**. Il km1 più basso è la più lenta.
  Resta BASSO perché la nuova deve battere anche quella di oggi, che è una cieca pure lei, e perché quei VCPL sono con la vecchia divisione fra i core. **Correzione:** stampare il km1; se la nuova passa contro oggi, compilare su a0 anche le altre due cieche e confrontare con la migliore.
- **B4. Il programma non fa quello che dice.** Dice (r. 4-5) che tiene il giro migliore "fra quelli con il lavoro totale entro il 3 %"; r. 188 guarda solo le operazioni urgenti. E il conto svelto è sul grafo con tutte le 1.457 letture: le 20.165 parole "dopo la scelta delle letture" (§5) le dà solo `prepara_corta.py`
  (`/tmp/u/v/a1.log`: 258 letture, 20.165 parole). **Correzione:** controllare il 3 % sui pesi e fermarsi se nessun giro ci sta; nel §5 scrivere che le 20.165 parole si controllano in `prepara_corta.py`, con un `assert` per la divisione di oggi.
- **B5. Due esiti insieme (§4).** **Controesempio:** lento −5 % su oggi e −1 % sulla cieca, veloce −5 % su tutte e due: vale sia "in parte" (un solo trasporto) sia "basta cambiare seme" (che toglie l'idea). **Correzione:** "si leggono in ordine, vale il primo che torna".

## Le sezioni della skill
- **Perimetro:** accettato; tre programmi piccoli, il resto si riusa. **Architettura:** il flusso del §3 è quello giusto; M1 e M2 sono i due punti in cui i pezzi non si attaccano.
- **Qualità:** B1, B4. **Prove:** manca una prova corta della catena intera; con una FPGA sola avrebbe trovato M2 in un secondo.
- **Prestazioni:** `grafo.py` è arrivato a 8,1 GiB (`ps`): non va fatto insieme a una compilazione. La correzione di M1 toglie anche circa 1 minuto (la "guardia" cerca il minimo per ogni vertice).
- **Guasti silenziosi:** nessuno trovato; M1, M2 e B2 si fermano con un errore. **Lavoro in parallelo:** no.

## Punti

**Confermati**
- `prepara_corta.py` fa gli stessi passi di `prepara.py` fino ai pezzi (r. 69-83 contro r. 57-74) e su a1, con la divisione di oggi, dà lo stesso programma, istruzione per istruzione, su tutte e 8 le FPGA
  (`/tmp/u/v/a1.log`: `uguale a a1: [True, … True]`, 258 letture, 20.165 parole).
- `dividi_urgenti.py`: peso = sole operazioni urgenti divise fra i vertici urgenti che le contengono (r. 139-145), passo 2 con pesi, iperarchi e 3 % di oggi (r. 185), chi manda rifatto a ogni giro (r. 184).
- I contatori di uno stesso registro nuovo restano insieme (`Uniti`), per la nuova e per la cieca.

**Corretti** (giro 1)
- gstack: M1 (peso), M2 (grafo di oggi), M3 (cieca dentro la regola), M4 (niente divieto, X rifatto), B1, B2, B3 nel piano. B4 in parte: il numero esatto c'è, il controllo sta in un altro programma (B4 di oggi).
- Revisore esterno: 1 (semi 1, 2 e 3 per tutte, su a0, a1 e a2, migliore e mediana), 2, 3, 4. Del punto 1 la soglia resta 3 % e la differenza fra i semi si scrive accanto al risultato: accettabile, perché deve reggere nelle tre compilazioni e anche come mediana.

**Aperti:** M1, M2, B1, B2, B3, B4, B5.
