# Correzioni dopo il giro 5 sul codice (22/12/2026)

Giro 5: **PULITO** per tutti e due.
- `12c-review-codice.md` (gstack `review`, full, `--all-specialists`): 2 BASSI.
- `12b-revisore-esterno-codice.md` (revisore esterno nuovo): 1 MEDIO e 3 BASSI.

Il MEDIO di 12b e il B1 di 12c sono lo stesso rilievo. Nessun programma sbagliato e nessuna fermata fuori dai casi
descritti.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `prova_pacchi.py 120`, il mutante nuovo (preso), `prova_pacchi.py 1000`,
  `mutanti_pacchi.py 150` e le prove di A2 rifatte, con le uscite intere in `lab/rtl-fpga/fase3a/risultati/pacchi/`.
- **NON verificato:** `prova_c64.py` non è rifatto, perché `compila_pacchi.py` non cambia.

| Rilievo | Voto | Correzione |
| --- | --- | --- |
| 12b M1, 12c B1: documento e docstring dicono che la prova vuole un contatore con next diretto, ma il codice non lo controllava | MEDIO | aggiunto `next_diretto` ai controlli di presenza |
| 12b B2: `info['pacchi']['fpga_pacco']` non provato (da lì viene "128 nella FPGA 3, 12 nella 6") | BASSO | `fpga_giusta` confronta `fpga_pacco` con la FPGA dei contatori e con le chiavi dei pacchi; mutante "fpga_pacco di info sbagliato" preso |
| 12b B3: "ridà esattamente la compilazione di A2" dice troppo | BASSO | riscritto: stesso FNX-IR impacchettato e stessi numeri; il programma non è confrontato byte per byte |
| 12c B2: `a2-prove.txt` teneva solo le ultime righe | BASSO | uscite intere |
| 12b B1: togliendo `alfa` dal secondo passo della divisione, `info['km1']` cambia con alfa ≠ 1 e `solo_tagliate=False`, e la prova non se ne accorge | BASSO | **non corretto, con il motivo:** il programma resta lo stesso (lo dice il revisore), perché la divisione è fissata pozzo per pozzo. `km1` è solo un numero di diagnosi, che l'opzione prende com'è da `compila_fpga`. Il codice di oggi passa `alfa` in tutti e due i passi (`compila_pacchi.py`, `divisione_fissa`) |
