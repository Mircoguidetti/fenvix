# gstack `review` completa sui risultati, giro 4 (25/12/2026)

Skill `review` in modalità completa, con tutti gli specialisti che ha questa versione (`cross-cutting`), fatti uno dopo l'altro da un'altra istanza di Claude. Il revisore esterno è a parte (`07`). Commit fe28c0fb. **Esito: PULITO, 0 critici, 0 alti, 3 medi, 6 bassi.** Tutti corretti, e riletti nel giro 5 (`08`).

| Voto | Rilievo | Correzione |
| --- | --- | --- |
| MEDIO | i guasti "non cambia niente" solo dopo altri tentativi sono due (11-1 e 12-0), non uno: contandoli persi 176 su 183 = 96,2 % | scritto |
| MEDIO | "le prove di prima" erano due insiemi diversi; con tutte, sull'esame, 143 su 181 = 79,0 %, non 77,3 % | scritti tutti e due, con che cosa contengono |
| MEDIO | lr10 era stato provato con `hard_states` prima delle correzioni, e non era scritto | scritto, e rifatto con quello di adesso (corsa 2) |
| BASSO | "in 16 dà spesso un valore diverso": per 3-36 è raro, e la misura non era salvata | 15 spesso, 1 di rado, 2 mai; salvata, e rifatta nel giro 5 con il programma di adesso |
| BASSO | per lr10 i file da cambiare sono tre, non due | scritto |
| BASSO | 12.632 registri e 2 memorie di lr10 non si confrontano, e non era scritto | scritto |
| BASSO | su 30 guasti risponde un solo risolutore | scritto; sui 7 vecchi il primo risolutore ha avuto più tempo, l'esito è in RISULTATI §5 |
| BASSO | mancava: "cambia qualcosa" è un limite alto | scritto fra le cose non verificate |
| BASSO | `old_tests.sh` lasciava un risultato vecchio se si fermava | si toglie prima; provato |

Rifatto da capo, uguale: i 20.000 stati sui 200 guasti dell'esame (200 risposte identiche), le corse dal reset dei 5 non visti, la prova di `compile.sh`, le righe copiate dai log di GitHub (152 su 152).
