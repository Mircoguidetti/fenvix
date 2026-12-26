# Istruzioni più ricche: modello e compilatore, piano (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €, nessuna macchina GitHub.

**Che cosa ha chiesto Mirco (26/12, 15:17):** finire la revisione della prova; controllare se i core nuovi ci stanno; se ci stanno **e gstack approva**, costruire modello e compilatore. Il circuito viene dopo.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** il guadagno (`RISULTATI.md`); lo spazio (`SPAZIO.md`); nel codice, che chi scrive e chi legge le istruzioni passa sempre dalle stesse due coppie di funzioni, `codifica` e `decodifica` di `fase2/motore/isa.py` per i core e di `corsia_isa.py` per la corsia.
- **NON verificato:** il clock vero, che dà solo la sintesi. Se la sintesi dice che il clock scende più del 10%, questo lavoro non serve.

## 1. Che cosa si costruisce
Un compilatore che scrive il programma **intero** di lr10 con le istruzioni nuove, e un modello che lo esegue. Oggi c'è solo la misura: le parole del programma sono scritte **senza** il passo nuovo, quindi non si possono eseguire.

| Pezzo (tutti in `lab/rtl-fpga/rich-instructions/`) | Che cosa fa | Da che cosa parte |
| --- | --- | --- |
| `rich_isa.py` | l'unico posto dove stanno il passo e i suoi bit: scrive e legge le parole di core e corsia, da 72 bit, e fa il conto del passo. I bit sono quelli che leggono i circuiti di `circuit.write_machine` | `isa-v4.csv`, `corsia-v4.csv`, letti da fuori |
| `rich_model.py` | l'interprete di riferimento e l'esecutore veloce per lr10: fanno il passo su una sorgente, poi l'istruzione di oggi | `modello_v5.py` in una copia privata, `fast_multi.py` |
| `rich_compile.py` | il compilatore: `rich.fused`, poi divisione, calendario, registri e lotti di oggi, poi le parole nuove, i controlli e i file | `compile_multi.py` |
| `rich_tests.py` | le prove del §3, con un banco Verilator per il core e uno per la corsia | `tests.py`, `circuit_test.py` |

**Contratto nuovo, in breve** (`CONTRATTO.md`, da scrivere per primo): `isa` = 6, con o senza corsia. Coda di uscita di un core: al più **256** posti, non 512, perché così i core nuovi ci stanno anche con una memoria in ogni core: 512 costano 4 punti di LUT (`SPAZIO.md`). Una sorgente fra a, b, c passa per ((x >> lo) & (2^w − 1)) << pos, lo + w ≤ 16, pos + w ≤ 16; un MUX guarda il bit `bit` di c; il riporto non passa dal passo: ADDC, SUBB, GETC, LLD, LST, SEND, XSEND non lo hanno. Il file delle parole dei core è a 16 byte per parola, come quello della corsia, con un nome suo (`.fnxr.bin`): un caricatore di oggi non lo può leggere per sbaglio.

## 2. Che cosa NON si tocca
- **Nessun file dell'altro account.** `core-v4/`, `lane-circuit/`, `lane-compiler/`, `multi-fpga/`, `corsia-v4/`, `isa-v4/`, `fase2/` si leggono e basta. Le modifiche stanno in copie private dei moduli, dentro il processo.
- **Non si fa:** il circuito, il caricatore dell'host, il modello C++ che fa coppia con il circuito, la memoria del programma vera. Vengono dopo, con il circuito.
- **Memorie con un primo contenuto da file:** il compilatore nuovo le passa come quello di oggi, se non serve cambiare niente; se serve, si rifiuta il chip con un messaggio chiaro e si scrive qui.

## 3. Le prove, decise adesso
1. **Parole:** ogni istruzione con ogni forma del passo va e torna uguale; ogni campo fuori misura e ogni bit acceso fuori dai campi è rifiutato; le parole di oggi, con i bit nuovi a zero, dicono la stessa istruzione.
2. **Modello contro circuito:** le stesse parole nel modello e nei circuiti di `circuit.write_machine` in Verilator, **core e corsia**, caricate dalla porta dell'host a 64 bit, valori a caso, per ogni istruzione e ogni sorgente. È la prova che modello e circuito parlano la stessa lingua. Oggi quei due circuiti sono provati solo con i programmi di oggi (`machine_test.py`), cioè con il passo spento.
3. **Chip piccoli a caso** (almeno 200, con e senza corsia, da 1 a 4 FPGA): programma nuovo nell'interprete contro il chip di partenza, ogni uscita, registro e memoria di ogni ciclo.
4. **Guasti messi apposta:** almeno uno per ogni parte del passo (lo, w, pos, quale sorgente, bit del MUX, codice della LUT), nel compilatore, nel modello e nel controllo dei nomi: tutti visti. Il controllo di oggi non guarda i campi di una LUT oltre alla tabella (`verify_program.py`): senza una correzione un passo sbagliato su una LUT passerebbe.
5. **lr10 intero, 8 FPGA, con la corsia, seme 3:** il compilatore dà **1.856 cicli**, gli stessi della misura; il programma dà gli stessi valori del chip per 30 cicli da stati a caso, ogni registro e memoria (come nelle prove di `multi-fpga`). Tutto con la coda da 256.
6. **Senza istruzioni nuove** (interruttore spento) escono le stesse parole del compilatore di oggi.

**Finito** quando le sei prove passano, gstack `review` e un revisore esterno nuovo dicono "pulito". Se la prova 5 dà un numero di cicli diverso, prima si capisce perché.

## 4. Rischi
- **Il passo sbagliato in un caso raro.** Per questo le prove 3 e 5 confrontano con il chip di partenza, non con il programma già fuso; e il compilatore, a ogni compilazione, confronta il programma fuso con quello di prima su valori a caso (`fuse.same`) e si ferma se è diverso: il controllo dei nomi parte dal programma già fuso e da solo non se ne accorgerebbe.
- **Memoria di questa macchina:** una compilazione di lr10 usa 8-9 GB. Mai due insieme.
- **Gli stadi vuoti del core li usa anche la proposta di `../clock-250/`** (§5). Non tocca modello e compilatore, perché l'attesa resta 5; il circuito, dopo, deve mettere insieme le due cose.
- **Doppione con l'altro account:** il suo compilatore può cambiare mentre si lavora. Le sostituzioni si fermano con un errore se il testo da cui partono è cambiato.

## 5. Da decidere (gstack)
A. **Costruire adesso** modello e compilatore, come sopra.
B. **Solo la parte gratis:** portare nel compilatore di oggi le istruzioni unite con quello che c'è già (`rich.joined`, `stronger.py`), almeno 1,5-2,6% di cicli, nessun cambio al circuito.
C. **Aspettare** il clock vero della sintesi di lr10 (prevista dal 05/01), che dice se il 5,5× passa già senza.
