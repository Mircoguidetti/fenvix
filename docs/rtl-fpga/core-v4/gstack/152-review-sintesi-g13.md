# Sintesi di prova, giro 13: gstack `review` completa, tutti gli specialisti (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 4 BASSI. Istanza di Claude nuova, solo sulle modifiche dopo il giro 12 (`cb37252d`). Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: nel circuito di oggi nessun registro di core con nome è preso per centrale; i 5 fili larghi messi apposta si trovano; regola su casi a mano.
- NON verificato: Vivado, rete 8 × 8, `stima_yosys.py` intero, comandi AWS.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | un vettore per core con nome `d_`, `m_`, `q_`, `n_` passerebbe per centrale (`e_core` rinominato `d_err`) | un indice solo per i nomi centrali; il caso è in `check_guard` |
| B2 | `c_rd` conta i core al contrario | corretto e controllato: gli ingressi di ogni gruppo vengono dallo stesso core |
| B3 | 250/250/250/200: "v4" e "incerto" insieme | tolto con la tabella |
| B4 | "10.000 combinazioni" sono 14.641 | corretto |
