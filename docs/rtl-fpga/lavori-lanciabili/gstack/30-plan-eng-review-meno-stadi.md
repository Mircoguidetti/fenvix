# plan-ceo-review, plan-eng-review e review: meno stadi, scadenze e corsia su lr10 (25/12/2026)

gstack, skill `plan-ceo-review` (Step 0), `plan-eng-review` e `review` sui programmi, seguite a mano: gli script non sono installati, Codex nemmeno. Oggetto: `../RISULTATO-MENO-STADI-25-12.md` e `lab/rtl-fpga/lavori-lanciabili/short-wait/`. Modo: HOLD SCOPE. Non parte niente da qui.

## Step 0
- **Premessa sfidata: "lo scambio obbliga alla corsia".** Falsa sul calendario di lr10. La regola chiedeva di misurare prima le scadenze: tolte quelle, il ciclo lo decide il calcolo. Due programmi diversi, 2.316 e 2.331.
- **Premessa sfidata: "meno stadi e corsia si sommano".** Quasi per niente, con le scadenze: 2.179 cicli insieme, 2.205 la corsia da sola. Tagliano la stessa attesa.
- **Che cosa c'è già:** scadenze nel contratto, nel circuito e nelle sue prove; calendario della corsia e suo controllo; opzione `--L`. Manca il compilatore che scrive le scadenze, e la corsia per più di una FPGA.
- **Ordine cambiato rispetto a `STRADA-5.5x`:** prima le scadenze, poi la corsia, poi le istruzioni ricche. Motivo: la corsia ora ha una misura su lr10, le istruzioni ricche hanno solo un conto.

## Alternative
| Strada | Sforzo | Sulla carta, 250 MHz | Esito |
| --- | --- | --- | --- |
| Scadenze e 5 stadi | 3-4 giorni | 5,3× | si fa per prima: serve a tutte |
| Più la corsia | altri 14,5-16,5 giorni | 5,6× | compilatore in parallelo; circuito dopo il sì di Mirco |
| Più le istruzioni ricche | 8-12 giorni, circuito non stimato | circa 5,8×, da un conto | riserva; insieme alla corsia se il clock resta a 229,9 |
| Solo aspettare | 0 | 4,5× | no: il lavoro delle scadenze serve comunque |

## Architecture
```
dato ricevuto --(XRCV: L cicli)--> lettori --> ... --> XSEND --(L + X)--> altra FPGA, entro la scadenza del gruppo
periodo = max(calcolo, invio + L + X - scadenza)
```
- **[P1] L'istruzione che riceve mancava** nella prima versione della misura. Aggiunta in tutti e due i programmi, L cicli prima dell'uso, e un invio in più per la corsia (33 cicli a 14 stadi, come in `lane-compiler/tests.py`). Le misure sono state rifatte.
- **[P2] Fermata:** il contratto non le dà scadenza (§5.4). Con un ciclo in volo il suo invio deve partire entro circa 200-390 cicli dall'inizio. Non è misurato: scritto fra le cose non verificate.
- **[P2] Corsia:** nel contratto un invio verso le altre FPGA costa L cicli e ne parte uno per ciclo; nella prima versione costava 4 e ne potevano partire otto. Corretto dopo il primo giro del revisore, misure rifatte.

## Code quality
- `corsia.cpp` e `ricontrolla.py` usati da fuori; le modifiche stanno in una copia, ogni sostituzione controlla di trovare il suo testo una volta sola.

## Tests
- Regole del motore: `ricontrolla.py`, 0 errori su ogni calendario. Scadenze e scambio: ricontrollati in `both.py` e in `deadlines.py`.
- Accordo fra programmi: 2.805 (compilatore v4, `both.py`, `deadlines.py`); chip a 6 core, 3.607 nei due.
- Tabella fatta due volte: `table.py`, `table.awk`.

## Performance
- La ricerca della corsia chiede fino a 10 minuti a FPGA. La memoria della macchina è finita una volta, con troppi lavori insieme.

## Outside voice
Revisore esterno nuovo: `31-revisore-esterno-meno-stadi.md`.

## Decisione
Deciso da Claude, da rivedere: scadenze per prime, corsia nel compilatore in parallelo. Aperto, lo decide Mirco: se la corsia parte.
