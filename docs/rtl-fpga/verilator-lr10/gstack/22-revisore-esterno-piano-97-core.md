# Revisore esterno: piano della tappa con 97 core (25/12/2026)

**Zero critici, zero alti, 4 medi, 2 bassi.** Il numero di prima, il massimo di 22,39 € e la corsa pagata sono protetti dalle regole del piano. Una frase è falsa e mancano alcune cose chieste dal paragrafo 2.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** piano, richiesta, `bench.sh`, `choose.py`, `aws/`; la regola del §3 provata sui dati veri e su 40.000 casi a caso per ogni livello di rumore; i conti di tempo e spesa rifatti con i due programmi salvati.
- **NON verificato:** il codice nuovo (si sta scrivendo), niente chiamate ad AWS, e se la misura è già partita.

## Rilievi provati
**1. MEDIO. §3: la frase "anche con una quinta uguale uscirebbe non deciso" è falsa.** Regola del piano applicata alle 4 coppie più una quinta uguale a una di loro:
| Quinta | Mediana - 1 | Distanza | Esito |
| --- | --- | --- | --- |
| 1,108 | 0,099 | 0,094 | **cambia davvero** |
| 1,099 | 0,099 | 0,094 | **cambia davvero** |
| 1,021 o 1,014 | 0,021 | 0,094 | non deciso |

Uguale con i rapporti non arrotondati di `speed-4.txt`. Quindi dati che il piano chiama "non è un risultato" possono uscire "cambia davvero" con una corsa in più. Si corregge la frase; la regola può restare (vedi sotto).

**2. MEDIO. §3: non è scritto se una velocità conta dopo una corsa sbagliata.** Il piano chiede solo "almeno 3 corse". `PIANO.md` §3 punto 10 dice invece che una mediana "non conta mai se una corsa ha dato un risultato sbagliato". Esempio: 3 corse giuste di B a 10 kHz, la quarta con impronta sbagliata, `REFERENCE` 9,6. Con il testo nuovo il 5,5× è 55 kHz, con la regola di prima 52,8. Va scritto quale vale, anche per una corsa fuori tempo.

**3. MEDIO. §5: resta aperta la strada della doppia spesa con i comandi vecchi.** `launch.sh` al commit dei comandi in giro (6adb4a37) non legge `machine.txt`: lo cerca `grep` e trova solo la riga che lo scrive. Guarda solo le macchine accese. Quindi: comandi nuovi, raccolta, poi comandi vecchi = seconda macchina, fino ad altri 22,39 €. Il paragrafo 2 chiede tre rimedi che il piano non nomina (`grep`: 0 righe per "già lanciato", "COME-SI-LANCIA", "messaggio vecchio"): avviso in cima al messaggio e a `COME-SI-LANCIA.md`, correzione del messaggio vecchio, controllo che la misura non sia già partita. Il "Limite" del §5 parla solo della regione.

**4. MEDIO. §6: mancano prove e una trappola del paragrafo 2.**
- Nessuna prova per il blocco del §5; la richiesta dice "con la sua prova".
- Nessuna prova per il §4: una coppia parte solo se ci sta, limiti delle tappe di prima e tetto invariati (prova 5 della richiesta). C'è solo "tempo finito".
- Non è scritto che il programma nuovo si salva già pronto nel repository con la sua impronta. Oggi non c'è (`git ls-files`), e `make_program.py` vuole `ld.lld` e `llvm-objcopy`, che `on_machine.sh` non installa per nome. Né che `launch.sh` e `on_machine.sh` (fisso a 6 file) cambiano insieme.

**5. BASSO. §3: "cambia davvero" può voler dire 0,1%.** Rapporti 1,0010 1,0012 1,0011 1,0013 1,0010: esito "cambia davvero", anche se stanno tutti fra 0,97 e 1,03. Succede sui dati veri con 1 thread (1,005 1,007 1,007 1,005, quinta 1,006), che `speed-1.txt` chiama "no change above the threshold". Basta stampare sempre la percentuale accanto all'esito.

**6. BASSO. §4: se la durata tipica passa a 199 in `limits.sh`, il conto citato somma due volte.** `allcores_cost.py` parte da `TYPICAL_MIN`: con 199 (provato su una copia) dice "ends at minute 218" invece di 199. La spesa in più (1,21 €) non cambia.

## La regola del §3 regge?
**Sì, come prova contro il rumore.** Se non cambia niente, dice "cambia davvero" in circa 6-8 casi su 1.000, con rumore di una corsa dallo 0,5% all'8%. È severa: con un cambio vero del 6% lo vede nel 100% dei casi se il rumore è 0,5%, nel 40% se è 2%, nel 5% se è 5%. Quindi "non deciso" è un esito probabile, e non vuol dire "non cambia".

## Che cosa torna
- 18,6 minuti e 1,21 € in più, 22,39 € al massimo: uguali nei due modi.
- Ciclo 491.403 e impronte al commit 460904c7: ci sono.
- Rapporto di prima stampato prima della tappa, file a parte, limite al minuto 283: `choose.py` non vede le corse nuove e nessuna tappa di prima perde minuti.

PULITO
