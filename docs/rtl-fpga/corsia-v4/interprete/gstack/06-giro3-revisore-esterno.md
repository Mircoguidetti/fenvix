# Giro 3, revisore esterno: la corsia nell'interprete (C3), 23/12/2026

Revisore: un'altra istanza di Claude. Ha ricevuto solo i file e la domanda; non ha letto gli altri pareri in questa cartella.

**Conteggio: 0 critici, 0 alti, 0 medi, 3 bassi. Esito: PULITO** (nessun errore critico o alto provato).

Domanda: `modello_v5.py` esegue e controlla i programmi `isa` = 5 come dice il contratto, in ogni caso permesso? Le prove dimostrano quello che c'è scritto?
Risposta: sì, in tutto quello che ho provato. Non ho trovato nessun programma vietato accettato, nessuno permesso rifiutato, nessun valore o riporto diverso.

## Rilievi

### B1 (BASSO) Un numero non intero nei nomi, nelle memorie o nei lotti passa il caricamento, poi il programma cade con un errore di Python
Il piano (tabella "Dove va esteso") promette solo interi in `init`, `tabella`, `cassetta`, `Rd`, e lì è vero. Nei posti dei nomi della corsia anche.
Restano fuori i nomi dei core normali, le memorie e i lotti. Il K13 del contratto dice "tutti numeri interi".
Prova: un programma di un core e una corsia, giusto, con un solo numero cambiato, scritto nei file e riletto con `Programma.da_file`:

| Cambio | Caricamento | Dopo |
| --- | --- | --- |
| registro `[0, 0, 20.0]` o `20.5` in un core | accettato | `TypeError: list indices must be integers or slices, not float` |
| `w` = 16.0 o 15.5 di un registro | accettato | `TypeError: unsupported operand type(s) for >>` |
| `base` di una memoria 0.0 o 0.5 | accettato | `TypeError: 'float' object cannot be interpreted as an integer` |
| posto di cassetta, `a` o parola di un lotto 0.0 | accettato | `TypeError` |

Non dà mai una risposta sbagliata: si ferma sempre. Ma chi usa `Programma` per controllare (C2) riceve un sì, e poi un errore che non dice quale regola è rotta.
**Correzione:** in `Programma._leggi`, prima di `super()._leggi`, una visita di `registri`, `uscite`, `ingressi`, `memorie`, `pacchi` e `lotti` che rifiuta con K13 ogni `float`; in P3 un caso per ognuno.

### B2 (BASSO) "Un cambio per ogni condizione" non è del tutto vero
`RISULTATI.md` (riga P8), `PIANO.md` (P8), `LEGGIMI.md` e la testa di `cambi_automatici.py` dicono: un cambio per ogni confronto, numero, segno, condizione e chiamata.
`cambi()` guarda `Compare`, `BoolOp`, `IfExp`, somme, numeri interi e chiamate da sole su una riga. Un `if` con dentro solo un nome o un `not` non lo cambia.
Prova: 5 `if` su 25 non hanno nessun cambio: righe 43 (`not cond`), 167 e 188 (`self.corsia`), 263 (`not giusto`), 296 (`controlla`).
Li ho provati io, con altri: 124 cambi (ogni `if` a vero e a falso, `|`, `*`, assegnazioni tolte, filtri), con `guasti_v5.corri`. 119 visti. I 5 non visti non cambiano nessuna risposta:
riga 140 (`vuoto` è sempre vuoto), 145 (segna posti che nessuno guarda), 203 (testo di un errore), 204 (segna un autore per "nessun registro"), 296 (`scrivi_file` controlla anche quando la prova chiede di no).
Quindi le prove reggono; è sbagliata solo la frase.
**Correzione:** aggiungere `ast.If` a `cambi()` (vero e falso) e rifare la corsa, oppure scrivere "ogni confronto, numero, segno, chiamata e condizione composta".

### B3 (BASSO) I 139 programmi "con un riporto a 1" sono contati su 200, non su 400
`RISULTATI.md`, riga P2: "400 circuiti a caso [...] 286 programmi con catene di riporto nella corsia, 139 con un riporto a 1".
Prova: `prove_v5.py`, funzione `p2`: `rip = in_parallelo(_riporti, range(n // 2))`, cioè i primi 200 circuiti. Il minimo del piano (50) è rispettato lo stesso, e la prova è più forte di come si legge.
**Correzione:** scrivere "139 su 200 guardati".

## Che cosa ho controllato, ed è giusto
Programmi miei in `/tmp/c3-esterno-3/` (non salvati nel repo). Il giudice è scritto da capo dal contratto: regole, operazioni, riporti, memoria, rete, lotti fra FPGA. Non usa `modello_v5.py` né
`corsia_isa.controlla` per giudicare; usa di fuori solo la codifica delle parole e i circuiti di `genera_v5.py`.

| Prova | Numeri | Differenze |
| --- | --- | --- |
| Accettato o rifiutato, giudice contro interprete. Da 1 a 4 FPGA, metà con memorie; 11 programmi su 12 rotti in un punto (cicli, registri, core di arrivo, operazioni, posti, VCPL, X, scadenze, L, Lf, Sc) | 13.200 programmi: 5.722 accettati (4.622 fra quelli rotti), 7.478 rifiutati | 0 |
| Negli accettati: ogni registro scritto, di stato o costante, con il riporto di quelli scritti, e ogni memoria. Corse da 1 a 25 Vcycle, ritardi fino a 3 VCPL, pause a caso, partenze sfalsate, tre tipi di coda, veleno, ripristino in una macchina nuova | 52.349 Vcycle, 598.517 registri | 0 |
| Le stesse due prove con il clock fermo al posto della pausa | 4.200 programmi, 17.460 Vcycle | 0 |
| Corse lunghe in una volta sola: 1.500 Vcycle, 1-4 FPGA, ritardi fino a 150 cicli | 12 programmi, 18.000 Vcycle, stato alla fine | 0 |
| Registri larghi 32 e 48 bit con parole anche in FPGA diverse, pacchi, lotti di stato: lettura, deposito, fotografia, ripristino con veleno | 5.121 Vcycle, 2.046 voci di stato | 0 |
| Code degli `XSEND` in `Limiti`, rifatte ciclo per ciclo per 12 periodi su ogni FPGA | 491 FPGA | 0 |
| Documento con valori al limite (Lf, Sc, Pc, L, Rn, Rnd, voli, Rd, VCPL, `corsie`) | 26 casi | tutti come il contratto |

Altre cose guardate:
- Un `XSEND` della corsia alla fine del periodo arriva alla raccolta (s + L) dopo la fine del periodo: è permesso, il lotto parte con il numero di Vcycle giusto, e la FPGA non si dichiara ferma prima.
- Le note di ogni Vcycle si buttano davvero: dopo 1.500 Vcycle sono quelle di uno solo. Cresce solo il quaderno dell'host che viene dalla v4 (`detti`): con 1.200 registri circa 0,1 MB per Vcycle
  (6 MB dopo 5, 17 dopo 100, 24 dopo 200). Per i 200 cicli del piano non conta; per corse da decine di migliaia di cicli in una volta sola conviene dividerle.
- Pausa del §6: con le pause e i ritardi a caso, nessuno scontro in nessun programma accettato.
- `prove_v5.py --veloce --processi 2` rilanciato: passa tutto, 47 secondi, stesse impronte dei file di fuori di `risultati/prove.txt`.
- `RISULTATI.md` contro `risultati/`: P1, P2, P3 (87 e 53), P4 (13.000, K8 3.403), P5 (120 e 4.484), P7 (3,9 s, 296 MB, 12,9 minuti), P8 (100; 248, 234, 14) e P9 (15 e 5) corrispondono, tranne B3.
- I 100 guasti dell'elenco si trovano tutti una volta sola nel modello di oggi, e nessuno è "visto" solo per tempo scaduto. I cambi automatici di oggi sono ancora 248, con le stesse righe.

## Che cosa non ho controllato
- `guasti_v5.py` e `cambi_automatici.py` interi: non rilanciati, come chiesto; ho letto le uscite salvate. Per i cambi automatici l'uscita non dice quale prova li ha visti.
- Le prove P1-P9 intere: ho rilanciato solo quelle veloci. P7 grande (14.252 operazioni) non rilanciata.
- Il mio giudice usa i circuiti di `genera_v5.py`, rotti a caso: forme di programma che né lui né i miei cambi fanno non sono coperte.
- Host reattivo e fermata su un segnale con il mio giudice: li copre solo P2.
- Il circuito: il collegamento fra corsia e core nel Verilog non c'è ancora (C7).
- `corsia_isa.py`, `modello_v4.py` e `carica4.py` sono stati letti, non rivisti da capo.
