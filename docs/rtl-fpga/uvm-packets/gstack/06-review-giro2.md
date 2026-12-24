# Pacchetti UVM, giro 2: revisione con gstack `review`, tutti gli specialisti (24/12/2026)

**Esito: PULITO. 0 CRITICO, 0 ALTO, 2 MEDIO, 5 BASSO.** Le correzioni del giro 1 risolvono davvero i loro problemi e i numeri dei risultati sono giusti:
li ho ricalcolati tutti con un mio programma. I due medi sono frasi di `RISULTATI.md` da correggere, non errori nel codice o nella misura.

Rivisto: commit 542f3b41 più `RISULTATI.md` non ancora salvato. I tre segnaposto (`@@LR10@@`, `@@PATCH@@`, `@@REVIEW@@`) non li ho contati.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, correzioni del giro 1** (3×3 riletto da file, 8 agenti, codice di adesso):

| Rilievo del giro 1 | Prova rifatta | Esito |
| --- | --- | --- |
| dati del chip nei log (`compare.py`) | letto il codice: stampa solo nomi, conteggi, impronte. Nei risultati salvati nessun dato | corretto |
| memoria con indirizzi storti | gli 8 guasti nuovi di `corrupt.py`; 6 miei a caso, fino a 1.500 richieste storte per corsa, anche a cavallo dei due bordi della memoria e con maschere a caso (6.861 errori in una corsa) | tutti uguali: messaggi, operazioni, risposte |
| indirizzo sbagliato nel messaggio "richiesta vecchia" | rifatto `leak.patch` del revisore esterno | uguale |
| prove fallite che passano per buone | finto simulatore: una corsa uccisa, una con `UVM_FATAL`, una con errori | `check_live.sh` esce con 1 in tutti e tre i casi, con 0 solo se va tutto bene |
| messaggio "richiesta vecchia" stampato una volta sola (`r173`, 57 messaggi contro 45 nei risultati salvati) | rifatto con il codice di adesso | uguale, 57 e 57 |
| due controlli mai scattati | `t27w`, `t38_long0`, `1`, `2` | scattano tutti e due, uguali nei due banchi |

- **Verificato, la misura:** 400 righe, nessuna doppia; ogni banco ha posto medio 3,5 su 0-7, quindi l'ordine è bilanciato; carico fra 0,56 e 1,18. Mediane, minimi,
  massimi, rumore, viaggi, byte e tutte le 40 coppie della tabella della sezione 6 rifatte da zero dai CSV. Differenze massime 0,01, solo dove entra il rumore, che nasce da numeri
  a caso (per esempio 3,07 invece di 3,08). La regola applicata è quella della sezione 5 del piano. `analyze.py` e `analyze.sh` ridanno i file salvati, byte per byte.
- **Verificato, il chip:** `convert.sh` rifatto con il codice di adesso: stesse operazioni e registri di `convert.txt`. 583.106 è in `lr10-fnxir/risultati/`.
- **Verificato, il 5×5 riletto, 22 agenti:** banco di oggi, corretto e pacchetti uguali sulla registrazione corta (14.711 operazioni); 57.863 uguali sulla lunga.
- **Verificato, perché (b) è alta:** ho fermato 28 volte il programma con UVM e 1 agente e guardato dove era: 22 volte stava risvegliando processi in attesa o dentro UVM. La spiegazione di `RISULTATI.md` regge.
- **NON verificato:** lr10 e le corse su GitHub ancora in corso; i 2.416.819 di lr10 (il commit non è in questa copia); "la macchina era ferma, tranne pochi secondi" (nel CSV non c'è niente che lo dica o lo smentisca);
  le ore della sezione 9. Non ho rifatto le misure di tempo né costruito banchi nuovi.
- **Passi di gstack non fatti:** script di aiuto, telemetria, secondo modello (il revisore esterno è un lavoro a parte). In questa versione della skill c'è una sola lista per specialisti, `cross-cutting.md`: le altre passate le ho fatte io a mano.

## MEDIO
**M1. La prima frase confronta due misure diverse e non dice il numero che dà la regola del piano.** `RISULTATI.md`, "In breve": "il lavoro di UVM scende da 56,9 µs a 0,8-1,8 µs".
- 56,9 è una differenza fra due corse. 0,8 e 1,8 sono un orologio attorno al solo UVM. Con lo stesso metodo dei 56,9 i pacchetti fanno **10,5** (metodo b, `analysis.txt`, 22 agenti: `Ub 10.515`), senza la logica.
  La regola scritta prima di misurare dice di prendere il più alto dei due: 10,5.
- 39,9 dei 56,9 µs spariscono già con il banco di oggi corretto (`fixed 17.054`), senza pacchetti. In cima non c'è.
- Con la regola del piano e il motore a 3× `analysis.txt` dice `never`: nessun numero di agenti. Il documento dice "aperto" anche per 22 agenti, dove il caso peggiore è tutto sotto la soglia (2,08-2,31, "no" nella sezione 6).
- Non è un alto: le righe subito dopo dicono che il conto a 3× non è chiuso, e la sezione 4 ha tutti i numeri.
- *Rimedio:* "da 56,9 µs (17,1 se il banco è scritto bene) a 0,8-1,8 misurando UVM da solo, 10,5 con la regola del piano"; e "con la regola del piano, a 3× non si arriva a un sì con nessun numero di agenti".

**M2. Il documento descrive male che cosa paga Verilator nel conto.** Sezione 1: "Verilator usa sempre il più veloce fra i due" banchi. Sezione 4: "usa sempre questo", cioè il banco corretto.
- `uvm_verdict.py` fa altro: `min(bench, logic + uvm)`, con la logica a 0 nel numero più basso. Verilator può usare anche lui i pacchetti, con la logica gratis.
- *Prova:* in tutte le righe della tabella il numero più basso usa U, mai il banco corretto. 22 agenti, 3×, metodo (a): con il conto vero **2,52**; con quello scritto nel documento verrebbe **2,87**.
- I numeri sono giusti e più severi verso di noi di come sono raccontati. Ma chi legge non può rifarli, e la sezione 6 non spiega da dove vengono "peggiore" e "migliore".
- *Rimedio:* scrivere che Verilator paga il meno caro fra banco di oggi, banco corretto e pacchetti; nel numero più basso la logica non gli costa niente e il nostro motore rallenta del 15%.

## BASSO
**B1. "Il banco corretto dà gli stessi errori, solo in ordine diverso" non è vero** (`RISULTATI.md`, sezione 8). *Prova*, rifatta qui e già in `results/patches-8.txt`: in tre guasti dà **un errore in più**.
`window_mem+0`: oggi 0 errori, corretto 1 (`an agent never completed a window`). `mmio10`: 10 e 11. `mem10`: 3.030 e 3.031. Negli ultimi due l'errore in più è `answer without a request`, non una finestra.
Non tocca la misura: con uscite buone è uguale. *Rimedio:* correggere la frase.

**B2. "Contando due volte" non copre tutto.** `analyze.sh` rifà solo i valori di mezzo. Minimi, massimi, rumore e casi peggiori, compresi 3,08 e 2,50 che stanno in cima al documento, li calcola solo `analyze.py`
(*prova:* `grep -c worst analysis_awk.txt` dà 0). `CLAUDE.md` vuole ogni calcolo rifatto in un secondo modo. Il mio conto li conferma tutti. *Rimedio:* aggiungerli ad `analyze.sh`, o dirlo.

**B3. La prova delle "57.863 operazioni, tutte uguali" non è in `results/`.** Lì c'è solo il conteggio in `measure.csv`, fatto con le liste spente. Il fatto è vero (l'ho rifatto). *Rimedio:* salvare la riga di `compare.py`.

**B4. Il controllo di `collect.sh` non ferma un dato da 64 bit.** Cerca parole di 17 o più cifre esadecimali, un dato da 64 bit ne ha 16. *Prova:* una riga con un valore finto di 16 cifre passa.
Oggi nei file salvati non c'è nessun dato, perché li toglie già `corrupt.sh`: è solo la seconda rete che ha un buco. *Rimedio:* togliere le impronte attese (`sha256 …`, `text …`) e poi fermarsi da 16 cifre in su.

**B5. Tre valori da 64 bit sono rimasti nella storia pubblica di git.** Erano nel rapporto 05 al commit 3819439d, già pubblicato; il commit 9f8fc5be li toglie dal file ma non dalla storia. Due sono parole del nostro programma di prova,
il terzo è un dato scritto durante la corsa. Niente Verilog, quindi danno quasi nullo, ma la regola era "mai". *Rimedio:* dirlo a Mirco. Non riscrivere la storia: servirebbe `--force`, vietato.

## Note, senza voto
- (c) non conta la lettura e la traduzione degli anelli. Dalle corse con la sola logica vale 0,04-0,08 µs per ciclo con 22 agenti: aggiunta al caso peggiore di (c), il risultato a 3× resta sopra 2,54.
- La corsa di lr10 ancora accesa è quella del commit 3819439d, prima dell'ultima correzione di `pk_agents.svh`. Quando arriva conviene scrivere accanto al risultato di quale commit è.

## Specialisti
| Passata | Esito |
| --- | --- |
| Correttezza della logica e correzioni del giro 1 | nessun rilievo |
| Prove e casi limite | B1, B3 |
| Sicurezza e dati pubblici | B4, B5 |
| Contratti degli script | nessun altro rilievo |
| Misura e conti | M1, M2, B2 |
| Manutenzione, trasversale | nessun altro rilievo |

Pre-Landing Review: 7 issues (0 critici, 0 alti, 2 medi, 5 bassi). Gate edits: none, i controlli cambiati dal giro 1 sono tutti più severi. Scelta dei voti e dell'ambito: deciso da Claude, da rivedere.

PULITO
