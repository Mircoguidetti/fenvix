# Revisore esterno, giro 3: risultati della rimisura (23/12/2026)

Letti: `RIMISURA.md`, `rimisura.py`, `risultati/rimisura/`, registri e tabelle in `/tmp/rip/rim`, i quattro documenti citati riga per riga. Corse sr1/br1/br6 non rilanciate. Conto mio: `/tmp/rip-rim3-e/conta.py`.

## Cosa torna (rifatto da me)
- **Legami:** 108, 299 e 2.118; spezzati 0 su tutti i 9 calendari; nessun riporto senza produttore o con due. Catene che toccano la corsia: 15, 49-50 e 9 legami, quindi il controllo guarda casi veri. Istruzioni nella corsia (B 2): 3.664, 4.220, 5.371, uguali.
- **Rapporti:** 1.656/694 = 2,386; 1.626/783 = 2,077; 3.889/1.851 = 2,101. Variazioni +2,97% e −0,76%. µs 2,776, 3,132, 7,404. Contro Lf 2 a 236,5 MHz +1,44%, +0,85%, +8,62% / +4,57%; a 240,8 MHz −0,37%, −0,95%, +6,68%; contro due gruppi −0,14%, −0,51%, +3,94% / −0,59%. Soglie 720,7, 810,2, 1.913,6.
- **"La scelta di Lf 4 non cambia" regge:** i tre numeri stanno sotto le soglie del piano e il motivo è il margine (0,399 contro 0,087 ns), che non dipende dal VCPL.
- **Controlli:** le opzioni sono quelle pubblicate; il chip è controllato con l'impronta; il programma si ferma se uno qualunque dei controlli trova errori; PicoRV32 k 16 `uguale_al_pubblicato: true`; Verilator 10.219 e 5.129, 0 diverse. Nessun file di altri modificato (`git status`).
- **§3, numeri nuovi:** aperte tutte le righe citate: i valori "oggi" ci sono e i valori "da scrivere" sono giusti.

## Rilievi (tutti in §2-§3)
1. **BASSO, il testo attorno ai numeri resta sbagliato.** `registri/RISULTATI.md` r. 60-61 dice che Lf 4 "è migliore sul Rocket piccolo" e "alla pari" solo sul grande; r. 243-244 "il Rocket grande è quindi alla pari". Con 694 il piccolo fa +1,4% / −0,4%: è alla pari anche lui. §3 cambia solo le cifre.
   Correzione: aggiungere a r. 60-61 e 243-244 "alla pari su Rocket piccolo e grande, migliore solo sul 6 core"; in §2 scrivere anche −0,4% e −1,0% a 240,8 MHz.
2. **BASSO, percorso rotto e frase troppo larga nella nota da mettere in testa.** Da `corsia-calendario/registri/RISULTATI.md`, `../riporti-corsia/RISULTATI.md` non esiste (`ls`: No such file); serve `../../riporti-corsia/`. E "vengono da calendari che spezzano riporti" non vale per tutti: `RISULTATI.md` §2 ne segna alcuni (737, 747, 779, 1.787) come "non contati, dubbi".
   Correzione: due percorsi diversi, anche per `RIMISURA.md`, e "spezzano riporti o non sono stati contati".
3. **BASSO, righe mancanti nell'elenco "nota sola".** `registri/RISULTATI.md` r. 64 e 66 (3,9%, 4,6%, −0,6%: da 1.902/1.831 e 1.924/1.840) e r. 112 (0,5% = 1.840/1.831). `RISULTATO.md` r. 197 (3,6% = 1.904/1.838; 1.885, 1.805) e r. 246 (limite dei separati 1,61-2,44× = 1.626/1.010 e 3.889/1.595).
   Correzione: aggiungerle.
4. **BASSO, r. 164 è nel gruppo sbagliato.** È messa fra le "colonne di Lf 2 e dei due gruppi", ma le 5.564 letture sono del Rocket piccolo **Lf 4** (`da-capo-sr1_k64_Lf4_s4-guasto4.txt`: VCPL 674), cioè la forma scelta, e `RIMISURA.md` non ne dà il numero nuovo.
   Correzione: riga a parte, "prova con il guasto fatta sul calendario vecchio da 674, non rifatta".
5. **BASSO, fonti che restano vecchie.** `registri/vivado/risultati/frequenza.txt` r. 13-16 ha 674, 789, +4,5%, +0,1%, e `frequenza.py` li rilegge dai file vecchi; `RISULTATI.md` r. 62 e 217 lo citano come fonte, r. 232-233 citano le corse del 21/12. Dopo le correzioni testo e fonte non tornano.
   Correzione: metterli in §3 e indicare `riporti-corsia/risultati/rimisura/` come fonte di 694 e 783.
6. **BASSO, rimando.** `RISULTATI-LR10.md` r. 199 cita "`registri/RISULTATI.md` r. 107", che è la riga Lf 2 con 1.831: con 1.851 il rimando va a r. 240.

Conteggi: 0 CRITICO, 0 ALTO, 0 MEDIO, 6 BASSO.

PULITO (0 critici, 0 alti, 0 medi, 6 bassi)
