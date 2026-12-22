# Correzioni dopo il giro 1 sul codice (22/12/2026)

Giro 1 sul codice e sui risultati: **PULITO** per tutti e due.
- `04c-review-codice.md` (gstack `review` full, `--all-specialists`; gli specialisti li ha applicati il revisore,
  che segna `completed: false`; il revisore esterno della skill manca perché Codex non è installato): 1 MEDIO, 3 BASSI.
- `04b-revisore-esterno-codice.md` (revisore esterno nuovo, con un suo generatore di circuiti): 1 MEDIO, 2 BASSI.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `prova_pacchi.py 1000` e `mutanti_pacchi.py 150` rifatti dopo le correzioni (uscite in
  `lab/rtl-fpga/fase3a/risultati/pacchi/`); `grep -c "anticipa/\|count_pacco_"` sul 64 core: 0.
- **NON verificato:** `prova_c64.py` non è rifatto. Le correzioni non toccano la strada del 64 core: il controllo
  nuovo dei nomi `anticipa/` passa (0 nomi) e il resto è uguale.

| Rilievo | Voto | Correzione |
| --- | --- | --- |
| 04c M1: la prova non controlla che l'opzione impacchetti qualcosa | MEDIO | nel caso R1, `count_1` deve essere nella mappa; prova 3: almeno un pacco per circuito e almeno un bus diviso; mutante nuovo "niente impacchettato" (13 su 13) |
| 04b M1, 04c B2: un registro del chip `anticipa/x` dà `ValueError` | MEDIO | con F > 1 l'opzione si ferma prima con `ErrorePacchi` (prefisso riservato), provato; spenta compila |
| 04b B1, 04c B1: un nome `<bus>/tl2axi4/count_pacco_<n>` già presente ferma l'opzione | BASSO | resta una fermata pulita (`ErrorePacchi`), ora provata e scritta nel documento e nel docstring come nome riservato |
| 04b B2: il terzo argomento posizionale è `pacchi`, in `compila_fpga` è `k` | BASSO | `pacchi` solo per nome (`*, pacchi=False`) |
| 04c B3: "8,2 GB" | BASSO | scritto 8.160 MiB (8,0 GiB) |
| 04b aperto: con il generatore del revisore l'esclusione R1 non si vede | — | la prende il caso fatto apposta (mutante "esclusione degli indirizzi tolta" preso) |
