# Istruzioni più ricche: il contratto (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

Questo foglio dice che cosa scrive il compilatore nuovo e che cosa devono leggere il modello, il caricatore e, dopo, il circuito. Vale **in aggiunta** a `../isa-v4/ISA-v4.md` e `../corsia-v4/CORSIA-v4.md`: quello che qui non c'è resta com'è lì.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i bit di questo foglio sono quelli che leggono i circuiti di `circuit.write_machine`: le stesse parole, nella macchina intera in Verilator e nel modello, danno gli stessi valori (`rich_circuits.py`, esito in `MODELLO-E-COMPILATORE.md`).
- **NON verificato:** il circuito vero dentro la shell, e il caricatore dell'host in C. Non esistono ancora.

## 1. Il passo su una sorgente
Un'istruzione può avere un **passo**: una sola delle sue sorgenti, prima di essere usata, diventa

`((x >> lo) & (2^w − 1)) << pos`, con `w ≥ 1`, `lo + w ≤ 16`, `pos + w ≤ 16`.

| Istruzione | Sorgenti che possono avere il passo |
| --- | --- |
| SHR | a |
| AND, OR, XOR, SEQ, MUX | a, b |
| LUT | a, b, c |

- **Il passo da solo** è una SHR di 0 con il passo su a. Non c'è un'istruzione nuova.
- **Un MUX** guarda un bit qualsiasi di c, da 0 a 15, e non solo il bit 0. Può avere insieme il bit e il passo su a o b.
- **Una LUT con il passo non ha la sorgente d**: i suoi bit servono al passo. La sua funzione non deve guardare d; se la guarda, il programma è rifiutato.
- **Il riporto non passa dal passo.** ADDC, SUBB, GETC non hanno il passo. Non lo hanno nemmeno ADD, SUB, MUL, MULH, SHL, SRA, FSHR, SLICE, SLTU, SLTS, SET, SEND, XSEND, XRCV, LLD, LST. Il risultato di un'istruzione con il passo ha riporto 0, come oggi.
- **I tempi non cambiano:** L e Lf sono quelli di prima (5 e 4 su lr10). Ma con i passi **L è almeno 5 e Lf almeno 4**, non 3: con 3 e 4 stadi il core non ha il passo e legge parole di 64 bit (28/12/2026: prima qui c'era scritto 4 per tutti e due). Compilatore e modello rifiutano di meno.

## 2. Le parole
Sono sempre di 72 bit, core e corsia. `rot = (lo − pos) mod 16`. Un'istruzione senza passo e senza bit ha la parola di oggi, con gli zeri in alto.

| | Quale sorgente | rot | w − 1 | pos | Bit del MUX |
| --- | --- | --- | --- | --- | --- |
| **Core** | 71:70 (0 nessuna, 1 a, 2 b, 3 c) | 69:66 | 65:64 (alti), 14:13 (bassi) | 12:9 | 8:5 |
| **Corsia** | 6:5 (0 nessuna, 1 a, 2 b); per una LUT è il codice 71:67: 25 a, 26 b, 27 c, invece di 30 | 18:15 | 14:11 | 10:7 | 4:1 |

Una parola con un bit acceso fuori da questi campi, con un passo su una sorgente che non può averlo, o con una misura fuori dai limiti, è rifiutata. A ogni istruzione corrisponde una parola sola.

## 3. Il programma
- `NOME.fnxp.json`: il documento di oggi, con `isa` = **6** e un campo in più, `isa_today` (4, 5, 104 o 105), che dice com'è il programma a parte i passi: con o senza corsia, con o senza memorie già piene.
- `NOME.fnxr.bin`: le parole dei core, **16 byte per parola**. `inizio` e `lunghezza` nel documento si contano in parole; `bin_sha256` è l'impronta di questo file.
- `NOME.fnxc.bin`: le parole della corsia, come oggi (erano già a 16 byte).
- Il file `.fnxp.bin` di oggi non c'è. Un lettore di oggi rifiuta `isa` = 6 e non trova le parole.

## 4. Le misure della macchina
- **Coda degli XSEND di un core: al più 256 posti**, non 512. I 512 costano 4 punti di LUT: con una memoria in ogni core, o senza corsia, si passa il 90% (`SPAZIO.md`). Chi carica rifiuta un programma che ne vuole di più, anche quando le memorie sono già piene (`isa_today` 104 e 105).
- **Porta dell'host:** resta di 64 bit. Per una parola del programma di un core si scrivono prima i bit 71:64, all'indirizzo della parola con il bit 17 acceso, poi i bit 63:0. La corsia ha già due metà.
- Tutto il resto (cassette, tabella di 32 voci, lotti, scadenze) è come oggi.

## 5. Che cosa NON c'è ancora
Il circuito nel motore vero, il caricatore C dell'host, la sintesi. Il caricatore di oggi (`carica4.py`) scrive solo i 64 bit bassi: con un programma nuovo sbaglierebbe, e per questo `isa` = 6 non gli piace.
