# gstack `review` completa, giro 8: 4ec7947d..c7a085d5 (ultime correzioni)
Riassunto fedele del rapporto (in inglese). **Esito: PULITO.** 0 critici, 0 alti, 0 medi, 3 bassi, tutti su frasi e tutti corretti:
1. bastano 128 richieste senza risposta, non "più di 128";
2. le 40 storie nuove non riscrivono nessun posto: il piano le metteva insieme alle altre;
3. un commento nel codice: l'errore 11 comincia dopo la richiesta 63, non 62.

**Rifatto dal revisore:** 3.000 storie nuove, circa 2.100 fermate con 65-78 risposte, nessun falso allarme. Tutti i 127 valori sbagliati del puntatore in 2.151 fermate: visti tutti; con esattamente 64 risposte scusati solo quelli troppo alti, come scritto in PIANO §5.
**Passi della skill non fatti:** registro, controllo automatico e secondo modello (non installati o vietati qui); della lista degli specialisti c'è solo `cross-cutting`, applicata dal revisore.
**Non guardato:** corse vere con UVM, 5×5, tempi, `link_faults.sh`, `cost4.sh`, 17 dei 19 sbagli apposta.
