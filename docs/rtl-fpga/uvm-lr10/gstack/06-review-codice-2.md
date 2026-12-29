# Codice nuovo, giro 4: gstack `review`, tutti gli specialisti (commit cc031c036)
Riassunto fedele. **Esito: NON PULITO.** 0 critici, 1 alto, 2 medi, 1 basso. Saltati: telemetria, Codex, Greptile, web. Niente su lr10.
1. **ALTO.** `six.sh` si fermava su una macchina nuova: `cycles.sh` senza una parola in più ora toglie lo stato, e `six.sh` cercava ancora i programmi `kept`. Falliva a voce alta. Corretto: `six.sh` dice `kept`.
2. **MEDIO.** In 30 cicli a caso `stop_next` è quasi sempre 1, quindi un pezzo solo sbagliato non si vedeva: 16 modifiche su 16 non viste. Corretto (vedi `07`).
3. **MEDIO, stima.** `like 22 lane` con 9 programmi può superare i 350 minuti di GitHub. Corretto in parte: prima tutti i semi con lo scambio 2.240, poi gli altri, che costano pochi minuti l'uno. Un taglio perde solo l'ultima colonna.
4. **BASSO.** Righe di divisioni o scambi diversi si potevano mescolare in un conto. Corretto: un file per ogni scambio, e `cost_lr10.py` si ferma se trova due volte lo stesso seme.
