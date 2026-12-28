# Revisione di RISULTATI.md (26/12/2026)

## Giro 1, commit 52b03cf75: pulito per tutti e due (gstack `review` completa e revisore esterno nuovo)
0 critici, 0 alti. gstack: 4 medi, 4 bassi. Esterno: 3 medi, 3 bassi. Tutti su frasi e numeri del foglio, nessuno sul codice. Corretti tutti:
- 11.200 corse erano 6.400 diverse, con 4.800 rifatte; ora è scritto, con quante finiscono in una fermata;
- "sul codice finale" non era vero per Rocket, memoria divisa, modello dei registri e confronto con prima (fatte prima dell'ultima correzione): **rifatte**;
- "rifiuta o si ferma" era troppo forte: in due casi avvisa e va avanti;
- mancavano due limiti: indice che esce dalla memoria, registro con il reset ancora acceso;
- una memoria in un blocco `generate` non è rifiutata dal traduttore: non ha un nome;
- 5 chip che si fermano prima e dopo, non 3; 8 rifiuti del traduttore e 1 di `genera.py`, non 9; gli altri numeri sono giusti;
- `prova_forms.py` cambia tre righe e due forme in più del foglio di incarico: ora è scritto.

Controllato anche: nel diff non ci sono chiavi, dati privati, indirizzi, Verilog di altri o file compilati; i file cambiati sono solo quelli permessi.

## Giro 2, commit 664b0c222: pulito (un revisore nuovo, con la skill gstack `review`)
1 medio, 1 basso, tutti e due sulla frase del limite 4: l'avviso sull'indice non è raro (sul Rocket piccolo vale per 632 nomi su 672) e riguarda anche i vettori. Corretti. Le altre frasi corrette sono vere; le quattro prove rifatte sul codice finale danno gli stessi numeri.

## Giro 3, solo le frasi corrette: pulito, nessun rilievo
Un revisore nuovo ha ricontato i nomi con avviso sul Rocket piccolo e su PicoRV32: i numeri sono giusti.
