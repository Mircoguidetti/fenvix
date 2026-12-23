# Confronto D4, giro 14: gstack `plan-ceo-review` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 3 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `70`), su `0bfa472d`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`, somme e margini, crescite rifatte su 60 casi, procedura di §6 con i sei programmi e 400.000 combinazioni a caso.
- NON verificato: misure sull'RTL, clock e area, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | i tre casi a 80 core possono dividersi sull'obiettivo (a 262 MHz: 1,00 / 0,99 / 0,98) e la carta non dice cosa fare | vale il margine più basso dei tre |
| M2 | la misura con 3 copie non scatta quando è la v4 con due cicli a stare vicino a 1 (a 170 MHz 0,98 diventa 1,14) | la misura si fa sempre, senza soglie |
| B1 | con cinque casi B e uno v4 la carta consiglia comunque la v4 | si consiglia la strada che esce in più casi; a pari numero la v4 |
| B2 | passo 5: con due clock diversi il comando ristampa una scelta | stesso clock nei due posti, si legge solo il margine |
| B3 | `PIANO-v4.md` §2 r. 70 porta ancora il margine 0,56-1,63, senza lo scambio dentro la macchina | file fuori da questo lavoro: segnalato al coordinatore |
