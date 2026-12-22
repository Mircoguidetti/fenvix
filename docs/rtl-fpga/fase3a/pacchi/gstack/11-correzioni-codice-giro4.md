# Correzioni dopo il giro 4 sul codice (22/12/2026)

Giro 4: **PULITO** per tutti e due.
- `10c-review-codice.md` (gstack `review`, full, `--all-specialists`): 2 BASSI.
- `10b-revisore-esterno-codice.md` (revisore esterno nuovo): 1 MEDIO e 2 BASSI.

Nessun programma sbagliato e nessuna fermata fuori dai casi descritti: 480 circuiti nel fuzz di 10b.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `prova_pacchi.py 60` (con la soglia nuova: OK), i 2 mutanti nuovi presi,
  `prova_pacchi.py 1000` e `mutanti_pacchi.py 150` rifatti, le prove di A2 rifatte. Le uscite sono in
  `lab/rtl-fpga/fase3a/risultati/pacchi/`.
- **NON verificato:** `prova_c64.py` non è rifatto: `compila_pacchi.py` non cambia in questo giro.

| Rilievo | Voto | Correzione |
| --- | --- | --- |
| 10b M1: il mutante "next = sé stesso accettato" sfuggiva; il generatore non metteva mai un contatore come next diretto | MEDIO | il generatore a volte mette next = sé stesso (3 %) o un altro contatore (3 %); mutante aggiunto e preso |
| 10b B2: "anticipa/ con F 1 non riservato" non era provato | BASSO | caso in `casi_apposta` (F 1, `anticipa/x`: compila ed è giusto); mutante aggiunto e preso |
| 10b B3: uscite delle prove di A2 non salvate | BASSO | `risultati/pacchi/a2-prove.txt` |
| 10c B1: con N da 50 a 59 la prova si fermava su codice giusto (primo indice doppio al seme 59) | BASSO | soglia dei controlli sui conti a N 100, scritta nel docstring e nel documento |
| 10c B2: "2 sulle prove, 1 sul codice" per il giro 2 (sono 3 e 1) | BASSO | corretto |
