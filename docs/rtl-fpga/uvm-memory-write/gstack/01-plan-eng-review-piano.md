# 01 — gstack `plan-eng-review` sul piano (26/12/2026)

Skill completa di gstack 1.115.0.0 (commit 9c35285), fatta da un'istanza di Claude separata con i file e la domanda. Questo è il riassunto del suo resoconto: il testo intero non è stato conservato.

**Esito: pulito. 0 critici, 0 alti, 2 medi, 5 bassi.** I numeri vengono dai suoi prototipi, non dal codice finale (che non c'era ancora).

Provato: 400 circuiti a caso, 1.553 letture anticipate, 12.681 scritture, con il ricalcolo i valori sono giusti; l'uguaglianza del circuito rifatto vale su `early.v` con 2 FPGA; con il prototipo dei reset `l`, `n1`, `declared_1` e `falls_early` sono uguali al chip, `prova_orders` 9.600 corse con 0 differenze, `fuzz_multi names` sui chip 1-9 giusto; `opening.py --scan` dà 12 errori oggi.

| # | Voto | Rilievo | Che cosa si è fatto |
|---|---|---|---|
| 1 | MEDIO | `not_safe`, quando non sa, vieta tutti i registri ma non le memorie: una memoria che sceglie il ramo di un `full_case` sarebbe scrivibile (chip `ev.v`) | le memorie sono nell'elenco; chip `kept.v` nelle prove |
| 2 | MEDIO | il controllo a caso non ha una riga per dire che una memoria dà valori diversi | riga `BADMEM`, che chiude la memoria con il motivo; un guasto la prova |
| 3 | BASSO | le prove devono dire quante letture anticipate hanno davvero toccato | `count_early.cpp`; con `--early` la prova fallisce se sono 0 |
| 4 | BASSO | cambiare E cambia il programma del motore: eccezione alla prova 7 da dichiarare (mix.v da 101 a 112 passi) | elenco a parte nei risultati |
| 5 | BASSO | programma con immagini, letture anticipate e reset asincrono: il messaggio dovrebbe nominare il reset | caso che `multi_clock.py` ferma già prima (trovato dal revisore esterno) |
| 6 | BASSO | scrivere che E cambia prima di `abbassa.py` | scritto nel piano e nel codice (`_with_edges`) |
| 7 | BASSO | una lettura per parola copia ogni volta tutto lo stato | una fotografia per scrittura |
