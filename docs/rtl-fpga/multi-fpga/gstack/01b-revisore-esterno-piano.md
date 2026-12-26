# Revisore esterno sul piano, giro 1 (25/12/2026)

Un altro Claude, solo con i file e la domanda. **0 critici, 1 alto, 3 medi, 2 bassi: non pulito.**

| Voto | Rilievo | Prova | Che cosa ho fatto |
| --- | --- | --- | --- |
| ALTO | X è un numero dato a mano: il conto del caricatore che lo verifica (`scambio_massimo`, `lavoro_di_troppo`) non è usato, e M2 prova la formula con sé stessa | 2 FPGA, 7 lotti da 1 parola, ciclo 30, X = 10: contratto e caricatore accettano, M2 dà 0 pause, il caricatore avvisa "pause di continuo". Su lr10, con 49 lotti per verso, 831 cicli prima del trasporto e dei dati | §3.10 nuovo; M4 chiede zero pause e misura lo scambio sul circuito |
| MEDIO | il controllo dello scambio guardava da chi parte la parola, non quale valore porta | §5.1 del contratto: S(k + 1) | §3.9: si segue il nome del valore anche fra le FPGA; guasto aggiunto in M3 |
| MEDIO | C5b si decide su calendari senza i posti di `XRCV` e `SEND`: l'errore è a favore della corsia | `CORSIA-v4.md` §5; `both.py`, "Not counted" | §5: esito provvisorio, si rifà con i programmi veri |
| MEDIO | uno stato a caso può non rispettare le letture anticipate | `fronte` riempie `derivati` solo con le immagini | §3.5 e M5 |
| BASSO | nel credito manca l'attesa dell'apertura | §5.4 del contratto | scritta come ipotesi, provata con partenze sfalsate |
| BASSO | M5 confrontava tori diversi | 2.316 è 18 × 18, 2.179 è 18 × 17 | corretto |
