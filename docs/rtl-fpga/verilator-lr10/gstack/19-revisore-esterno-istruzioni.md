# Revisore esterno: istruzioni di lancio (24/12/2026)

File letto: `COME-SI-LANCIA.md`, confrontato con `aws/launch.sh`, `collect.sh`, `limits.sh`, `on_machine.sh`, `cost.py` al commit 6adb4a37. Nessuna chiamata ad AWS.

**Voti: 0 critici, 0 alti, 0 medi, 3 bassi.**

## Che cosa torna
- **Comandi:** giusti così come sono. Solo caratteri normali, una riga ciascuno; il `;` dopo `export` fa sì che `$FNX_SHA` sia già pieno quando parte `curl`. I quattro script pubblici a quel commit si scaricano e sono identici a quelli del repo (`cmp`).
- **Lancio:** il comando 1 incollato tale e quale, con solo user-data e HOME temporanea, dà "macchina c8a.16xlarge, tetto 330 min dall'avvio, avvio al più 15 min", rc=0.
- **Raccolta:** il comando 2 è uguale a quello che stampa il lancio. Incollato tale e quale con un `aws` finto: a 35 min in corso non tocca niente; a 35 min con preparazione fallita spegne; a 180 min finita stampa e spegne; a 295 min in corso dice di rilanciare subito; a 340 min già cancellata mostra le righe rimaste e toglie l'allarme.
- **Tempi:** 35 = 25+10, 2 ore = 120, 4 ore e 50 = 290, 5 ore e 30 = 330 (`limits.sh`).
- **Costi:** `cost.py` dà 11,68 € per 3 ore e 22,39 € al massimo (345 min); l'ora costa 3,894 €. Sono i numeri del foglio.

## Rilievi
1. **BASSO: non dice che il comando 1 si incolla una volta sola.** `launch.sh` righe 61-62 cerca solo macchine `pending,running,stopping,stopped,shutting-down`: quelle già cancellate non contano. Se dopo la raccolta si incolla per sbaglio il comando 1, parte una seconda misura (altri 12 €, fino a 22,39 €). A misura in corso invece si ferma da solo. Frase proposta: "Il comando 1 si incolla una volta sola. Dopo si usa solo il 2."
2. **BASSO: non dice che la raccolta può restare ferma 10 minuti.** `collect.sh` riga 46: 20 giri da 30 secondi. Nella prova a 35 min in corso ha fatto tutte le 20 attese prima di rispondere. Chi non lo sa può chiudere la pagina prima della risposta. Frase proposta: "Può metterci 10 minuti: resta sulla pagina finché dice che cosa fare."
3. **BASSO: due frasi poco chiare.** "Così non si paga per niente" può sembrare "gratis": 35 minuti costano circa 2,27 € (35 × 3,894 / 60). E il foglio dice di incollare in chat solo il testo di un errore: anche i risultati vanno incollati (lo scrive `collect.sh`, riga 78).

## Che cosa non è provato
- Il comportamento vero di AWS e di CloudShell, e la durata di 2-3 ore: resta una stima, come dice il foglio.

## Nota sul metodo
Per usare l'`aws` finto ho importato `test_fake_aws.py`, che all'importazione esegue tutte le sue prove. Così `launch.sh` è girato anche senza `FNX_SOLO_USERDATA=1`, fuori dal limite che avevo. È girato solo con l'`aws` finto e cartelle temporanee: nessuna macchina, nessuna spesa. Poi ho rifatto le prove della raccolta senza eseguire quelle del file.

PULITO
