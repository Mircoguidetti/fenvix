# gstack `plan-eng-review` sul piano (24/12/2026)

gstack 1.114.1.0, commit 149f572. Skill e sezioni seguite per intero da un'altra istanza di Claude; gli script di gstack non sono installati. Riassunto. **Esito: PULITO, 0 critici, 0 alti, 4 medi, 3 bassi.** Tutti corretti nel piano.

| Voto | Rilievo | Prova |
| --- | --- | --- |
| MEDIO 1 | la prova 5 lavora quasi sempre con il chip in reset | `esegui_grande.py:39` mette a caso anche il reset; `ResetCatchAndSync_d3.sv` vuole 3 cicli bassi: fuori dal reset 6-15 cicli su 60 |
| MEDIO 2 | `faults.py` si ferma con un errore se ogni parola del programma viene letta | riga 80, `max()` di una lista vuota, provato con un programma adattato |
| MEDIO 3 | "tutti al lavoro" non è misurato: con `traffic.S` i core aspettano quasi sempre | contatori sul 3x3: 6-17% di istruzioni per ciclo; 30-35% ripetendo un pezzo di calcolo 1.500 volte |
| MEDIO 4 | la prova 1 su lr10 non ha una macchina, e la prova 2 ne dipende | §4 contro §2 |
| BASSO 1 | la FPU va accesa | `CSRFile.sv:472` e 386 |
| BASSO 2 | l'ultimo giro non viene riletto | `traffic.S:58-62` |
| BASSO 3 | due push ravvicinati accendono 10 macchine | nessun blocco nel piano |

Controllati e a posto: il bus di memoria non tace (sul 3x3 11.424 letture e 4.976 scritture con un programma adattato), la fine del test, la regola della velocità.
