# Esito delle revisioni dell'opzione pacchi (22/12/2026)

Giro 6 sul codice: **PULITO, zero rilievi** per tutti e due.
- `14c-review-codice.md`: gstack `review`, full, `--all-specialists`.
- `14b-revisore-esterno-codice.md`: revisore esterno nuovo.

Il motivo scritto per 12b B1 (km1 con alfa ≠ 1) regge: la misura di 14c dà lo stesso programma 20 volte su 20.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** i revisori del giro 6 hanno rifatto `prova_pacchi.py 1000`, `mutanti_pacchi.py 150` (23 su 23) e
  le prove di A2, con uscite identiche a quelle salvate. 14b ha provato anche 13 suoi mutanti di `compila_pacchi.py`:
  11 sono presi e 2 sono equivalenti, e ha mostrato perché.
- **NON verificato:**
  - `prova_c64.py` è del commit `68811497` (nota N1 di 14b). Dopo quel commit `compila_pacchi.py` è cambiato in due
    punti: il controllo dei nomi `anticipa/`, che nel 64 core sono 0 (grep), e `pacchi` dato solo per nome. Nessuno
    dei due tocca la strada del 64 core, ma la compilazione non è stata rifatta con il codice di oggi (circa 50 min).
  - Chip veri diversi dal 64 core.

## Riepilogo dei giri

| Giro | Su cosa | gstack | Revisore esterno | Esito |
| --- | --- | --- | --- | --- |
| 1 | piano | 1 A, 4 M, 1 B | 1 A, 2 M, 1 B | NON PULITO |
| 2 | piano | 5 B | 3 M, 2 B | pulito |
| 1 | codice | 1 M, 3 B | 1 M, 2 B | pulito |
| 2 | codice | 1 M, 1 B | 2 M | pulito |
| 3 | codice | 3 B | 1 M, 1 B | pulito |
| 4 | codice | 2 B | 1 M, 2 B | pulito |
| 5 | codice | 2 B | 1 M, 3 B | pulito |
| 6 | codice | 0 | 0 | **pulito, zero rilievi** |

(A = ALTO, M = MEDIO, B = BASSO.) Nessun revisore ha trovato un programma sbagliato, in nessun giro.

## Note dei revisori, senza voto

- 14b N2: `prova_c64.py` confronta i primi 16 caratteri dello sha256 dell'impacchettamento rifatto con i dati di
  `info`.
- 14b N3: `fpga_giusta` non controlla la FPGA dei registri `anticipa/<n>`. Quei casi li prende il compilatore, che si
  ferma con `ErroreDividiFpga`.
