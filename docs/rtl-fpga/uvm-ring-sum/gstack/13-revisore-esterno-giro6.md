# Revisore esterno nuovo, giro 6: correzioni del giro 5 (commit c43e9999)
Riassunto fedele del rapporto (in inglese). Il revisore ha avuto solo i file e la domanda.

**Esito: PULITO.** 0 critici, 0 alti, 2 medi.

1. **MEDIO, regressione.** La condizione nuova `n > SLOTS && over + 2 > SLOTS && out_of_step` scusava un guasto del collegamento: i due puntatori di un bus vecchi di qualche risposta danno n = 128-k, e il bus restava senza controllo.
   Prova: puntatori presi da una fermata prima, 60.000 cicli. Modo 1: scusati 8.171 di 8.298, con il lettore di prima 0. Modo 2: 19.635 di 19.805. Modo 3: 14.499 di 14.638.
   Non è alto perché chiede due parole di stato sbagliate insieme, dopo un errore 7, 8 o 11 del chip.
2. **MEDIO.** `sum_all.sh` faceva passare un lettore che smette di controllare un bus al primo errore del chip. Prova: con quello sbaglio messo apposta, 12 corse buone su 12 e uscita 0.

**Provato senza trovare niente:** 1.501 corse intorno alle 128 richieste senza risposta e 537 con altro traffico, nessun falso allarme.
**Non guardato:** corse vere con UVM e motore, `link_faults.sh`, chip a 22 core, costi.

## Che cosa è cambiato (commit 225d5cbf)
- Il lettore lascia un bus solo con da 65 a 79 risposte nuove, i due puntatori d'accordo e un errore 11 già visto.
- `sum_test`: una specie di guasto in più (i puntatori di qualche fermata prima, 15.906 provati, 15.906 visti), e ogni bus lasciato senza controllo deve avere una ragione contata a parte.
- `sum_mutants.sh`: due sbagli in più, uguali a quelli trovati qui. 19 trovati su 19.
