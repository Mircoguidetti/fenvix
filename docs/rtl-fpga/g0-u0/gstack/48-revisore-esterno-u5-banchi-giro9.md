# Revisore esterno, U5 banchi, giro 9 (rilettura delle correzioni dei bassi del giro 8)

Bersaglio: `git diff ff41c67b d676fbc1 -- lab/rtl-fpga/g0-u0/u5` (`banchi/RISULTATI.md`, `banchi/prove-d6/rifai.sh`).
Revisore: istanza di Claude nuova, solo file e domanda. Prove in `/home/claude/agw/rev-u5-est9/`.

**Esito: PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO provati).

## Cosa ho controllato

1. **Righe di `converti()` a d5f512aa (BASSO 1 del giro 8): giuste.** `git show COMMIT:lab/rtl-fpga/fase1/fnxir/converti.py`
   salvato in `converti-87.py` e `converti-d5.py`:
   - r. 2295 (87351feb) e r. 2385 (d5f512aa): `def converti(self):`;
   - r. 2331 e r. 2421: la stessa riga `self._rete(op.risultati[0])  # Q1 ...`;
   - `diff` di 2295-2331 (87351feb) contro 2385-2421 (d5f512aa): vuoto. I due intervalli ora coprono lo stesso codice.
2. **`rifai.sh` esce con 0:** `bash .../prove-d6/rifai.sh /home/claude/agw/rev-u5-est9/corsa1` → 8 righe "atteso",
   `esito: 0`, uscita 0; `riassunto.txt` uguale byte per byte (`cmp`) a `banchi/risultati/prove-d6.txt`. Con la nuova
   regex anche "D6" (preceduto da `(`) e "fpga_ram.mem" (preceduto da uno spazio) si trovano ancora.
3. **Convertitore finto (BASSO 2 del giro 8): corretto.** `finto.py` scrive `TOP: 4 operazioni, 1 registri, N memorie, ...`;
   copia di `rifai.sh` (`mut_10.sh`, cambiati solo `QUI` e `C`):
   - N = 10, 11, 12, 20: `sotto` e `v01` (attesi "0 memorie") danno "NON ATTESO"; anche i casi da 1 e 2 memorie
     danno "NON ATTESO"; uscita 1 (`corsa_finta_N/riassunto.txt`);
   - controlli positivi N = 0, 1, 2: "atteso" solo per i casi con quel numero (N=1: `fpga_ram_varianti1` e
     `regfile_due_blocchi`), gli altri "NON ATTESO". Il controllo quindi non è troppo stretto.
4. **Riga 8 della tabella "Revisioni":** i conteggi (esterno 0/0/0/2) e le due correzioni tornano con `47-`.
5. `git status` del repository pulito prima di questo rapporto.

## Osservazione (non è un rilievo)

Con `grep -E` il `.` di `fpga_ram.mem` vale "qualsiasi carattere" e il commento del ciclo dice "un carattere che non è
una cifra" mentre la regex esclude anche lettere e `_`. Nessuno dei due cambia un esito dei casi di oggi (punto 2).

Nessun file del repository cambiato oltre a questo rapporto; niente commit né push.
