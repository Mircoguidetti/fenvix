# gstack `review` sul codice, giro 1 (26/12/2026)

- Skill: `review` di gstack, modo completo con tutti gli specialisti, sul commit di lavoro 3357c1d18.
- Esito: **pulito**, 0 critici, 0 alti, 2 medi, 1 basso.

| Voto | Rilievo | Prova | Che cosa si è fatto |
|---|---|---|---|
| MEDIO | `prova_clocks.py` non girava: la funzione che sostituisce `range` prendeva solo 2 argomenti, e il conto delle letture anticipate cercava uno spazio che nel testo è scritto in ottale | eseguita | corretti tutti e due |
| MEDIO | `prova_refused.py` si fermava sulla parte delle memorie da file (riga dell'immagine senza indirizzo di partenza) | eseguita | corretta: ora arriva in fondo |
| BASSO | un commento di `multi_clock.py` diceva che le memorie da file passano di lì: non è vero, si fermano prima, come già succedeva | eseguito | tolta la frase |

Provato giusto con circuiti suoi: decine di migliaia di parole, 353 e 661 scritture che cambiano una lettura anticipata, 3.620 + 1.362 corse di reset, 210 corse a più orologi: 0 differenze.
Senza `--backdoor` il guscio è uguale byte per byte, salvo i chip con reset attivo alto e valore di reset diverso da quello iniziale.
