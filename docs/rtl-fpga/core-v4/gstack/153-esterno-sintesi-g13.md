# Sintesi di prova, giro 13: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 4 BASSI. Istanza di Claude nuova, solo file e domanda, sulle modifiche dopo il giro 12 (`cb37252d`). Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: programma e documenti confrontati; `core_di` su 11.418 elementi della rete; 23 guasti messi nella regola e 6 nella guardia.
- NON verificato: `--prova-larghi`, rete 8 × 8, Vivado.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | §7: raccolta o consegna peggiori non vuol dire sempre "incerto" (240/245/200/220 è "v4") | corretto |
| B2 | 240/245/245/239: "v4" e "incerto" insieme | tolto con la tabella |
| B3 | 12 registri di core senza nome non sono messi nel loro core; rimessi, il risultato è uguale | scritto nel programma |
| B4 | `--prova` non prende i testi scambiati né gli argomenti in ordine sbagliato; `check_guard` prova un nome solo | la tabella si confronta con il piano, la riga di comando si prova, `check_guard` ha 5 casi |
