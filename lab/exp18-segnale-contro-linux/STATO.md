# Prova 18: stato al 14/12/2026 (misura fermata)

## Cosa ha verificato / cosa NON ha verificato
- Verificato: piano rivisto (gstack `plan-eng-review` + 4 giri di revisore esterno, l'ultimo non pulito: 1 ALTO sui
  permessi, poi risolto dal sì di Mirco "Sì a tutto"); 10 sandbox SWE-rebench-V2 con il runtime OpenHands 0.62.0
  funzionanti; sonde (`risultati/sonde.txt`); 11 test di `script/test_banco.py` passati.
- NON verificato: nessun numero della misura. Nessuna prova della griglia è stata fatta. Le correzioni dopo la
  revisione del codice (gstack `review` completa, 7 specialisti: 2 CRITICI, 2 ALTI, vari MEDI e BASSI) sono scritte ma
  non sono passate da una nuova revisione né da un revisore esterno, e non sono state provate sul banco.

## Perché si è fermata
Il 14/12/2026 il coordinatore ha chiesto di fermare la misura e salvare il lavoro così com'è: Fenvix come prodotto di
risparmio RAM è fermo e Mirco ha chiesto a cosa serve la misura. Decisione di Mirco e del coordinatore, non un esito
della misura: questa prova non dice niente sul segnale dell'agente, né a favore né contro.

## Cosa mancherebbe per ripartire
1. Rifare la revisione del codice (gstack `review` completa + revisore esterno) sulle correzioni.
2. Prova di fumo di ogni condizione su una sandbox (indice 8, jinja); poi `picchi.json` dalle N.
3. Griglia completa a scala 1 e 3 (circa 10-12 ore di macchina, gratis), analisi con i due metodi, `RISULTATI.md`.

## Correzioni fatte dopo la revisione del codice (non ancora riviste)
- `rigioca.py`: un processo con un thread per sandbox, PRONTO/VIA (import fuori dalla misura), segnali con
  instance_id (prima C e Cpre non agivano mai), invii non bloccanti con conteggio dei persi, errori HTTP segnati,
  file scritti in modo atomico.
- `regolatori.py`: socket sempre svuotato in ogni modo; svuotamento interrompibile (tool/preavviso); in Cpre il
  preavviso annulla lo svuotamento e la rilettura si ferma solo a una nuova attesa; Binatt con CPU media sulla
  finestra T; Bpress un thread per sandbox, limite cambiato solo se la scrittura riesce; errori dei thread registrati.
- `banco.py`: nuova interfaccia del rigiocatore; fine traiettoria dal file dei passi; docker kill prima di
  force_empty; cache svuotata per default; controllo del regolatore vivo; pulizia del socket e dei processi.
- `analisi.py`: punti con OOM, traiettorie non finite, azioni mancanti o fallite, regolatore morto esclusi dalla
  scelta; bootstrap del p99 su tutte le ripetizioni; regola 5 (rumore); interpolazione con i valori peggiori.
- Restano da fare i BASSI su `estrai.py` (docstring che cita tempi.py, `primo_utente`) e `sonda_svuota.py` (percorso
  scritto a mano), e l'aggiornamento di `PIANO.md` (integrale da t0_rigioco).
