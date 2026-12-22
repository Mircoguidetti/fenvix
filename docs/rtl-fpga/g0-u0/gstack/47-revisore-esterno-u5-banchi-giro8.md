# Revisore esterno, U5 banchi, giro 8 (rilettura delle correzioni del giro 7)

Bersaglio: `git diff 1bfaefb4 ff41c67b -- lab/rtl-fpga/g0-u0/u5` (`banchi/RISULTATI.md`, `banchi/prove-d6/rifai.sh`).
Revisore: istanza di Claude nuova, solo file e domanda. Prove in `/home/claude/agw/rev-u5-est8/`.

**Esito: PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO provati).

## Cosa ho controllato

1. **Numeri di riga di `memorie_tolte`: giusti.** `git show COMMIT:lab/rtl-fpga/fase1/fnxir/converti.py`:
   - 87351feb: `def memorie_tolte` r. 1497, `return sorted(tolte)` r. 1535, la regex `(seq\.firreg|seq\.compreg|seq\.firmem)\b` r. 1518;
   - d5f512aa: `def memorie_tolte` r. 1587, `return` r. 1625, regex r. 1608.
   - `diff` delle due funzioni (1497-1535 contro 1587-1625): nessuna differenza. Quindi la spiegazione dei due errori di conteggio vale con tutti e due i commit.
2. **`converti()`**: r. 2295 a 87351feb e r. 2385 a d5f512aa sono `def converti(self):`; la funzione intera (2295-2346 contro 2385-2436) è uguale riga per riga (`diff` vuoto). Vedi BASSO 1.
3. **`rifai.sh` esce con 0:** `bash .../prove-d6/rifai.sh corsa1` → 8 righe "atteso", `esito: 0`, uscita 0. `riassunto.txt` uguale byte per byte (`cmp`) a `banchi/risultati/prove-d6.txt`.
4. **`rifai.sh` prende un numero di memorie sbagliato:** copia del file (`mut_rifai.sh`, solo `QUI` fissato e due attese cambiate: varianti2 "1+memorie", regfile "2+memorie") → le due righe "NON ATTESO", `esito: 1`, uscita 1. La sostituzione `${4//+/ }` funziona.
5. Riga 7 della tabella "Revisioni": i conteggi (gstack 0/0/0/2, esterno 0/0/0/1) tornano con `45-` e `46-`; la frase "su 5 pezzi ... stesse fermate" è quella di `46-` (r. 63-68).

## Rilievi

**BASSO 1 — i due intervalli di `converti()` non coprono lo stesso codice.** `RISULTATI.md` r. 174 scrive
"r. 2295-2331 a 87351feb, r. 2385-2436 a d5f512aa". La funzione è uguale con 90 righe di spostamento, quindi
2295-2331 corrisponde a 2385-2421 (fino al controllo Q1, `self._rete`, r. 2331 / 2421); 2385-2436 è la funzione intera
(a 87351feb sarebbe 2295-2346). Prova: `sed -n 2331p` a 87351feb e `sed -n 2421p` a d5f512aa danno la stessa riga
`self._rete(op.risultati[0])  # Q1 ...`; r. 2436 a d5f512aa è `return f`. Non è falso (la funzione intera contiene i
controlli), ma i due numeri non sono la stessa cosa. Correzione: "r. 2385-2421 a d5f512aa".

**BASSO 2 — il controllo delle memorie confronta un pezzo di testo, non il numero.** `grep -qF "1 memorie"` trova
anche "11 memorie", e "0 memorie" trova "10 memorie". Prova: copia di `rifai.sh` con un convertitore finto
(`finto.py`) che scrive `cima: 4 operazioni, 1 registri, 10 memorie, ...`: i casi `sotto` e `v01`, che aspettano
"0 memorie", escono "atteso" (`corsa_finta/riassunto.txt`). Con i numeri di oggi (0, 1, 2) un errore che li porti
a 10-12 è poco probabile, per questo è BASSO. Correzione: cercare `, N memorie,` (con la virgola e lo spazio prima)
o `grep -qE "(^|[^0-9])N memorie"`.

Nessun file del repository cambiato oltre a questo rapporto; niente commit né push.
