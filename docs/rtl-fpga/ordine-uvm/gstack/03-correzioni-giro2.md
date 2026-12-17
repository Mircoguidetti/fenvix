# plan-eng-review sulle correzioni del giro 2 (17/12/2026)

Skill: gstack `plan-eng-review` 1.111.7.0, bersaglio C (diff delle correzioni). Revisore esterno giro 2 (istanza nuova,
solo file e domanda): **PULITO**, 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO. Numeri del piano tutti uguali all'uscita dei
programmi (controllato dal revisore). Correzioni:

| # | Voto | Rilievo | Correzione |
|---|---|---|---|
| 1 | BASSO | U6 "senza fase né padrone" (fase 5) ma "U6, fase 5" nella sezione 9 voce 9 | voce 9: "senza fase né padrone: da stimare e collocare" |
| 2 | BASSO | "con il rimedio 12,1 g, restano 1,4 g" vale solo con 3 banchi; con 2 banchi 12,5 g, restano 1,0 g; il 13 era scritto fisso nei due programmi | testo: "12,1-12,5 g, restano 1,0-1,4 g (U5 su 3 o 2 banchi)", rimedio "9-18,3 h"; `margine.py` e `margine.awk` ora calcolano la parte spostata da U5 e U4 letti dai dati (stesso risultato: 15,00 h / 12,50 g / 1,00 g e 18,33 h / 12,08 g / 1,42 g) |

Esito skill: 0 CRITICO, 0 ALTO. Correzioni a un revisore nuovo (giro 3).
