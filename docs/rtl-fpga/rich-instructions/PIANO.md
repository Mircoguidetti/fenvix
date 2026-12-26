# Istruzioni più ricche, solo la prova del guadagno: piano (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €.
Incarico: `../lavori-lanciabili/CONTROLLO-26-12.md` §1, §3, §7. Punto di partenza: `CONSEGNA.md` (altro account), con quattro programmi mai eseguiti.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (letto):** codice, risultati e numeri di partenza citati qui.
- **NON verificato:** tutto quello che la prova deve ancora misurare.

## 1. La domanda
Se un'istruzione può spostare e tagliare i bit di una sua sorgente, di quanto si accorcia il ciclo di lr10 su 8 FPGA, tolto quello che costa al clock?

## 2. La regola, scritta prima dei numeri
Da `CONTROLLO-26-12.md` §3, non cambia: **(meno cicli) meno (clock perso), mediana di 3 semi**. Almeno 8%: si propone il lavoro intero. Da 4 a 8%: riserva. Sotto 4%: si chiude la prova e si scrive.

Quello che il foglio lascia aperto, deciso qui prima di misurare (*deciso da Claude, da rivedere*):
1. **Decide il caso con la corsia** (306 core, divisione `words-1`, scambio 1.919, 5 stadi, semi 1, 2, 3): il circuito della corsia è già partito. Il caso senza corsia (324 core) si scrive accanto con la stessa formula.
2. **Meno cicli** = 1 − cicli nuovi ÷ cicli di oggi, seme per seme. I cicli di oggi sono quelli già misurati: 2.065 / 2.080 / 2.064 con la corsia, 2.414 / 2.228 / 2.239 senza.
3. **Clock perso** = 1 − max(core, corsia) di oggi ÷ max(core, corsia) nuovi: percorsi più lunghi in Yosys, filo a 0,3 ns. Il clock lo fa il più lento dei due. Mai sotto zero: un guadagno non si conta. Senza corsia si guarda il solo core.
   - **Decide la lettura del foglio:** "oggi" sono il core e la corsia come sono adesso.
   - Accanto si scrive la lettura severa: "oggi" con l'ALU spostata nello stadio vuoto, un miglioramento che si può fare anche senza istruzioni nuove. Se le due letture danno fasce diverse si dice.
   - "Nuovo" è la migliore delle forme con il passo in più che non allungano l'attesa.
4. **Decide `rich`**, le istruzioni nuove anche nella corsia. `rich-cores` (solo nei core normali) si scrive accanto e non decide: le sue istruzioni per la corsia sono quelle scelte per `rich`, senza rifare la ricerca, quindi i suoi cicli sono un massimo.
5. Se manca un seme, la regola non si legge.

## 3. Come si misura
```
lr10 (impronta 219896a3) -> divisione words-1 -> fronte (com'è) -> [fuse] -> KaHyPar -> corsia -> scadenze -> calendario e registri -> cicli
```
- `measure.py` usa i moduli di `multi-fpga/` da fuori. Fa anche registri, lotti e parole del programma, e passa dal caricatore di oggi. Le parole sono scritte senza la parte nuova, che oggi non ha una codifica: servono a controllare registri, tempi, lunghezze e lotti, non i valori. I valori li controlla `fuse.same`, i tempi anche `rich.check_schedule`, scritto a parte.
- `plain` rifà il programma di oggi in **un solo caso per forma** (seme 3 con la corsia, seme 3 senza): serve a provare che lo strumento dà gli stessi cicli già misurati (2.064 e 2.239), non a rimisurare.
- **Codifica:** nessuna, ma si controlla che ci starebbe:
  - core: 67 bit, su 72 di una riga di URAM;
  - corsia (`../corsia-v4/corsia-v4.csv`, registri da 12 bit): MUX con passo e bit scelto 18 bit in più, liberi 18; LUT con passo 14 in più, liberi 13. Il bit che manca si recupera scrivendo insieme inizio, larghezza e posizione (1.496 combinazioni valide, 11 bit invece di 12);
  - tabella delle LUT, 32 voci per FPGA: una LUT con il passo usa i bit della sua quarta sorgente, quindi la foglia che non conta deve stare lì. `rich.normal` riscrive così tutte le LUT prima di fondere, e le 32 voci bastano sempre; se no il programma si ferma.

## 4. Prove dello strumento
| Prova | Che cosa deve succedere |
| --- | --- |
| `plain` su lr10, seme 3 | gli stessi cicli già misurati |
| `tests.py`: circuiti piccoli a caso, 1-4 FPGA, con e senza corsia | `plain` uguale al compilatore di `multi-fpga`; programma fuso uguale a quello di prima; calendario ricontrollato per una strada sua; guasti messi apposta visti |
| `circuit_test.py`: core e corsia modificati, in Verilator | le istruzioni nuove danno il valore giusto al ciclo giusto; i programmi di oggi girano come prima; guasti messi apposta visti |
| Yosys sul core di oggi | ridà 5,42 ns con filo 0,3 (`road/results/core-latency.txt`) |

## 5. Il clock
Yosys sul core (L = 5) e sulla corsia (Lf = 4), con e senza il passo, con l'ALU dov'è oggi o negli stadi che oggi sono vuoti. Nessuna forma allunga l'attesa. È una stima buona per confrontare, non un clock.
**Che cosa so già, e lo scrivo perché pesa:** le quattro forme della bozza le ho guardate prima di fissare il §2.3. Lì il passo costava 5,77 ns contro 5,42. Ho riscritto il passo (una rotazione e una maschera al posto di due spostamenti e una maschera): stessa funzione, meno logica. Prima di decidere si prova che calcola giusto.

## 6. Dove gira
Tutto su questa macchina (4 processori, 15 GB), se una compilazione di lr10 dura meno di un'ora: sono 6, più i 2 `plain`. GitHub solo se serve e solo dopo il via del coordinatore; allora si aggiunge un workflow, che oggi non c'è.

## 7. Che cosa NON si fa
Codifica, circuito vero, compilatore completo, confronto ciclo per ciclo con il chip. Nessun file fuori da `rich-instructions/`. Nessuna AWS.

## 8. Revisioni del piano
| Giro | Chi | Critici / alti / medi / bassi |
| --- | --- | --- |
| 1 | revisore esterno nuovo | 1 / 1 / 2 / 2. Corretti tutti: "oggi" era più severo del foglio e mancava la forma migliore del circuito; il clock si contava per circuito e non sul più lento; `rich-cores` poteva decidere con uno svantaggio non detto; i lotti non erano controllati; 18 bit liberi e non 19; il workflow non c'era |
| 2 | revisore esterno nuovo, piano corretto e programmi | **pulito**: 0 / 0 / 1 / 1. Corretti: su lr10 la tabella delle LUT chiedeva 38 voci su 32 (ora `rich.normal`); i guasti del calendario provati erano meno di quelli scritti (aggiunti) |
