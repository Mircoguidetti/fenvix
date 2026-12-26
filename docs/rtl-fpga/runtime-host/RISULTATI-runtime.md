# Risultati: il nucleo del programma dell'host (fase 4, 23/12/2026)

**Fatto.** Libreria C che legge un programma ISA v4 (V = 1), legge e scrive registri e memorie per nome, ricalcola i registri derivati, fa e rimette
fotografie (anche su file), divide le corse lunghe e parla con il banco di prova. Codice in `lab/rtl-fpga/runtime-host/`, uso in `README.md`, disegno in `PROGETTO-runtime.md`. Costo 0 €.
**Dal 26/12 sera** legge anche i programmi con la corsia (`isa` 5): prove e limiti in `../host-lane/RISULTATI.md`. I numeri qui sotto sono di prima.
Etichette: MISURATO (qui), STIMATO, RIPORTATO (dai revisori).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** il nucleo si comporta come il contratto (ISA v4 §2.6, §5.5, §6, §8) su una macchina finta in Python, contro l'interprete FNX-IR della fase 1; niente accessi sbagliati alla memoria; quello che
  succede quando sbagliano la strada, il banco, il file o la memoria.
- **Verificato dai revisori (RIPORTATO, `gstack/08`):** sopra il modello di riferimento del contratto, `isa-v4/modello_v4.py`, con lotti e cassette: 2.673 e 449 programmi, 0 differenze. Solo V = 1 e parole da 16 bit.
- **NON verificato, perché la parte v4 è rimandata (`DOPO-parte-v4.md`):** il nucleo con una macchina vera, con l'RTL, con il modello C++ del motore; i posti alternati veri.
- **NON verificato, perché non esiste ancora:** un programma scritto dal compilatore vero nel formato di ISA §8.

## Le prove (MISURATO, Intel Xeon 2,1 GHz, 4 processi, gcc 13.3, Python 3.13)
| Che cosa | Quanto | Esito |
| --- | --- | --- |
| Sequenze a caso di 30 azioni, confrontate con il riferimento dopo ogni azione | 4.000 | 0 differenze |
| Operazioni FNX-IR contro `ops.py`, larghezze 1-200 bit | 832.000 casi | 0 differenze |
| Testi JSON contro il lettore di Python | 84.000 | 0 differenze |
| Corse ai confini (N, condizioni, pezzi, 2^32, 2^64) | 2.940 | giuste |
| Errori del banco a ogni ciclo, 3 corse per caso | 1.760 | giusti |
| Strada che fallisce alla chiamata n / memoria che finisce alla richiesta n | 151 / 172 | errore giusto, e dopo si riparte |
| Strada che non rispetta le regole / programmi buoni e rotti / file di fotografia rovinati | 17 / 241 / 521 | accettati o rifiutati come si deve |
| Derivati dalle memorie più grandi, nell'ultimo core dell'ultima FPGA, con indirizzi dentro e fuori | 103 | giusti |

Tutto insieme: 25 s; con AddressSanitizer e UBSan 134 s. Alla fine di ogni prova la memoria presa è stata resa tutta. Righe provate (gcov): tutte, 1.410 su 1.410.

**Guasti.** Si rompe una riga alla volta e le prove se ne devono accorgere: sono 1.092. **1.041 presi, 48 che nessuna prova può prendere**
(in `tests/known-faults.txt`, ognuno con il motivo), 3 che non compilano, 0 da spiegare. Il conto somma due corse: quella completa sul commit c2913fcf (1.084 guasti, 33 minuti con altri lavori accesi) e, dopo le ultime correzioni, i guasti
nuovi e tutti quelli rimasti fuori almeno una volta, 118 in tutto, rifatti uno per uno. **La corsa completa è stata rifatta il 23/12 sera** sul commit 86e3ac6a (MISURATO, 28 minuti), e di nuovo dopo la traduzione in inglese (MISURATO, 27 minuti): tutte e due le volte gli stessi conti. Dei 1.041 presi, 1.022 li prendono le prove
normali, 8 quelle con AddressSanitizer e 11 non fanno finire le prove.

**Velocità (MISURATO, un programma inventato con 1.000.000 di registri da 16 bit, JSON da 126 MB, senza macchina sotto):** apertura 3,2 s, fotografia 0,15 s, ripristino 0,29 s, 762 MB al massimo.
Il tempo vero lo farà il trasporto verso la macchina, che qui non c'è.

## Quello che serve sapere agli altri
1. **Al padrone dell'ISA:** in `derivati` di §8 una costante `["k", v]` non ha larghezza, ma `concat`, `repl` e i confronti con segno la usano. La libreria la prende dall'altro argomento dove la regola FNX-IR le vuole
   uguali, e rifiuta `concat` e `repl` con una costante così e il confronto con segno fra due. **Soluzione:** in quei casi il compilatore scrive un nodo `const`, che la larghezza ce l'ha. Una riga in §8 basta.
2. **Alla strada B:** il nucleo va bene anche per lei, se il suo compilatore scrive il formato di §8 con ogni uscita in un posto suo (non su un registro di stato o di arrivo).
3. **A chi scrive una strada:** tutto quello che deve fare è in `include/fnx_backend.h`. Al più 32.768 parole per chiamata.
4. **Limite scelto qui (da rivedere):** i nodi dei coni dei derivati arrivano a 65.536 bit; una divisione così larga costa un quarto di secondo (RIPORTATO 0,255 s), e il costo va con il quadrato.

## Tempo
Stima 4 g da senior; tempo vero circa 5 ore (dalle 8:18 alle 13:20 UTC), revisioni comprese. È molto meno della stima, quindi vale la regola: il codice è stato riletto tutto da capo dopo le prove (via le parti morte: una copia doppia di `concat`, il ciclo delle memorie a
pezzi che non poteva mai servire, tre campi inutili) e rivisto da due revisori che lo hanno letto riga per riga.

## Revisione
Piano: 7 giri. Codice: 3 giri, l'ultimo pulito per tutti e due con soli rilievi bassi (0 / 0 / 0 / 3 e 0 / 0 / 0 / 4), corretti. Vedi la tabella in fondo a `PROGETTO-runtime.md` e i rapporti in `gstack/`.
