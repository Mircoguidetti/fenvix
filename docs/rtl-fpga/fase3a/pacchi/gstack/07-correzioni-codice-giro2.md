# Correzioni dopo il giro 2 sul codice (22/12/2026)

Giro 2: **PULITO** per tutti e due.
- `06c-review-codice.md` (gstack `review`, full, `--all-specialists`): 1 MEDIO e 1 BASSO.
- `06b-revisore-esterno-codice.md` (revisore esterno nuovo): 2 MEDI.

Nessun programma sbagliato: i rilievi riguardano le prove e un caso di fermata.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `prova_pacchi.py 1000` e `mutanti_pacchi.py 150` sono rifatti dopo le correzioni;
  le uscite sono in `lab/rtl-fpga/fase3a/risultati/pacchi/`.
- **NON verificato:** `prova_c64.py` non è rifatto. Il controllo nuovo sulle memorie `anticipa/` passa sul 64 core
  (`grep`: 0 nomi) e il resto della strada non è cambiato.

| Rilievo | Voto | Correzione |
| --- | --- | --- |
| 06c M1: il documento dice "almeno un registro nuovo per circuito", il codice controlla il totale; il mutante "niente pacchi con F 4 o 8" passava | MEDIO | controllo per F dentro `prova_contatori`: almeno un registro nuovo ogni 2 circuiti compilati; documento corretto (è sul totale per F); mutante aggiunto |
| 06c B1: il controllo era in `main`, nessun mutante lo provava ("solo il contatore del caso R1" sfuggiva) | BASSO | spostato in `prova_contatori`; mutante aggiunto |
| 06b M1: una memoria `anticipa/<n>` dava `fnx.ErroreFnx` | MEDIO | `riservati` guarda anche le memorie; caso aggiunto in `casi_apposta`; documento corretto |
| 06b M2: la prova 3 non trasformava mai una catena, e il mutante "anticipa/<n> per nome" sfuggiva | MEDIO | catene di mux da 8 a 20 nei circuiti della prova 3, con contatori e a volte come indirizzo di una lettura; la prova chiede almeno un circuito con catene trasformate; mutante aggiunto |
| 06c N1: il docstring dice "solo su nomi riservati" | — | riscritto: su circuiti validi ErrorePacchi viene dai nomi riservati; gli altri ErrorePacchi sono controlli mai scattati nelle prove |
| 06c N2: conto dei rilievi del giro 1 nel documento (4 BASSI) | — | scritto 2 MEDI e 3 BASSI, contando una volta sola quelli trovati da tutti e due |
