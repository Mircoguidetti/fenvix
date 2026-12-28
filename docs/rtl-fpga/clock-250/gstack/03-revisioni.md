# Revisioni di codice e risultati (gstack `review` completa nei giri 1, 2, 7, 9, 11, 12 e 13; un revisore esterno nuovo in tutti), 26-28/12/2026

I revisori sono altre istanze di Claude: ricevono solo i file e la domanda. Codex non è installato. Le scelte ai punti di approvazione sono "decise da Claude, da rivedere".

| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | gstack | 1 | 0 | 3 minori | | non pulito |
| 1 | esterno, parte A | 0 | 0 | 5 | 3 | pulito |
| 1 | esterno, parte B | 0 | 0 | 2 | 4 | pulito |
| 2 | gstack | 0 | 0 | 1 | 0 | pulito |
| 2 | esterno, codice | 0 | 0 | 1 | 1 | pulito |
| 2 | esterno, documento | 0 | 2 | 2 | 3 | non pulito |
| 3 | esterno, codice | 0 | 0 | 3 | 4 | pulito |
| 4 | esterno, codice con `small-cl` | 0 | 0 | 0 | 1 | pulito |
| 4 | esterno, documento | 0 | 1 | 1 | 2 | non pulito |
| 5 | esterno, documento e proposta per il core | 0 | 0 | 0 | 3 | pulito |
| 6 | esterno, core diviso da 5 stadi in su, confronto, documento | 0 | 0 | 1 | 2 | pulito |
| 7 | gstack, tutto quello che è cambiato dopo il giro 1 | 0 | 0 | 1 minore | | pulito |
| 7 | esterno, confronto con i tre casi in più, numeri del documento | 0 | 0 | 0 | 0 | pulito |
| 8 | esterno, `graft.py` con i segnali e la sua prova | 0 | 0 | 1 | 1 | pulito |
| 9 | gstack, innesto, core diviso nel file vero, `FNX_CORSIA` | 0 | 0 | 3 minori | | pulito |
| 9 | esterno, lo stesso | 0 | 0 | 2 | 1 | pulito |
| 10 | esterno, le correzioni del giro 9 e il conto delle LUT | 0 | 0 | 1 | 5 | pulito |
| 11 | gstack completa, le correzioni del giro 10, le liste e le corse 12-14 | 0 | 0 | 2 | 4 | pulito |
| 11 | esterno, lo stesso | 0 | 0 | 3 | 4 | pulito |
| 12 | gstack completa, le correzioni del giro 11 e la corsa dei 305 guasti | 0 | 1 | 0 | 4 | non pulito |
| 12 | esterno, lo stesso | 0 | 1 | 2 | 2 | non pulito |
| 13 | gstack completa, le correzioni del giro 12 e i 307 guasti | 0 | 0 | 1 | 5 | pulito |
| 13 | esterno, lo stesso | 0 | 0 | 1 | 3 | pulito |
| 14 | esterno, le correzioni del giro 13 | 0 | 0 | 0 | 3 | pulito |

- **Critico del giro 1:** con la parte A sul ramo comune e `small-cl` non aggiornato, una sua sintesi si pagava e il file finale veniva rifiutato. Risolto: `small-cl` è cambiato insieme, con il sì di Mirco.
- **Alti del giro 2:** un gruppo di prove a 5 stadi non partiva per un conteggio, e il documento lo dava per passato; l'elenco delle prove dopo l'innesto era incompleto. Corretti.
- **Alto del giro 4:** il documento diceva che a 5 stadi il core si fermava a circa 235 MHz. Il revisore ha costruito il controesempio, e da lì viene il core diviso (`RISULTATI.md`, punto 4).
- **Medio del giro 6:** la skill gstack non era stata ripassata nei giri 3, 4 e 5, e il documento diceva di sì. Il passaggio è stato fatto nel giro 7. Bassi: spazio e percorsi del core diviso erano della prima versione (rimisurati), e una prova corta non era archiviata (tolta, la copre quella intera).
- **Minore del giro 7 (gstack):** se il terminale si chiudeva mentre `graft.py` scriveva, i file restavano a metà. Ora tornano com'erano, anche con Ctrl-C e con segnali a raffica: `tests/graft_stops.py` lo prova in 9 modi, e sul programma di prima fallisce.
- **Medio del giro 8:** la prova con due segnali non vedeva la mancanza della protezione dal secondo. **Cambio di metodo:** `graft.py` ora annota il segnale e si ferma solo fra un passo e l'altro, quindi niente può restare a metà, nemmeno il ritorno; la prova manda segnali a raffica fino alla fine.
- **Nei quattro circuiti nuovi e nel core diviso nessun giro ha trovato un errore.** Tutti i rilievi provati sono stati corretti.
- **Cambio di metodo:** dopo il giro 2 i difetti dell'innesto si cercano con una prova automatica (`tests/graft_stops.py`); quelli del core diviso con il confronto a ogni ciclo (`tests/core_beside.py`), partito dal banco scritto dal revisore del giro 5.
- **Giro 9, i 4 difetti, tutti nei programmi di prova.** 1) La lista delle impronte di `cl-v4-exchange` era quella di prima della divisione: 21 righe della corsa 11 si fermavano subito. Aggiornata. 2) A 5 stadi 4 guasti sugli indirizzi fuori dalla memoria non si vedevano più: il confronto con il core vecchio non guarda più la parola letta a ogni ciclo. **Cambio di metodo:** invece di allargare il confronto c'è una prova apposta, `beyond` in `core_alone.py`, che chiede quelle parole dalla porta dell'host. Li vede tutti e quattro, a 5 stadi e con ogni numero di stadi. 3) `stima_yosys.py` non partiva più: chiamava una funzione cambiata. 4) La sua ricerca dei fili che arrivano a tutti i core non conosceva i registri nuovi. Corretta: nel circuito nuovo l'elenco è uguale a quello di prima, e i 5 fili larghi messi apposta sono trovati. Il basso: `RISULTATI.md` era quello di prima dell'innesto.
- **Trovato dalla corsa 11, non dai revisori:** `lancia.sh` contava circa il 5% di LUT in più di quelle che il circuito nuovo usa. Numeri rifatti in tutte le forme.
- **Medio del giro 10:** la ricerca dei fili larghi non mostra che il reset `m_rst` arriva agli ultimi registri di raccolta e consegna, due per core. Era così anche nel circuito di prima, e anche prima non lo mostrava. Il circuito non cambia adesso: il reset è già fra i fili da accorciare. Ora è scritto nel programma e in `RISULTATI.md`. Bassi: quattro frasi vecchie o sbagliate nei fogli, corrette. Il quinto, non corretto con il motivo: con la corsia, 14 stadi e 352, 353 o 370 core il comando accetta forme che per Yosys stanno fra il 100,01% e il 100,3% delle LUT. È dentro la tolleranza dichiarata del 2%, e nessuno userebbe una forma sopra il 90%.
- **Giro 11.** Medi: `stuck.py --merge` non si accorgeva se in un pezzo mancavano delle righe (ora confronta con il conto scritto da ogni pezzo, e `--check` lo prova); le corse 10-14 non erano in `results/github-runs.txt` (ci sono); `f2-exchange-prep/RISULTATI.md` dava per rifatti anche i 305 guasti, che erano ancora in corso, e diceva che il core non era cambiato. Bassi: numeri e nomi vecchi in tre frasi, l'etichetta del limite in `space.py`, i conti delle 13 parti non salvati (`f2-exchange-prep/results/stuck.txt`), il ramo da cui partono le corse. Tutti corretti. I due allentamenti di quel giro, il limite della cassetta in `space.py` e i 24 giri del primo taglio di `stuck.py`, li hanno rimisurati tutti e due i revisori: sono giusti.
- **Alto del giro 12, trovato da tutti e due:** la corsa 16 doveva rifare le parti 18 e 19 della 15, ma due guasti aggiunti in mezzo alla lista avevano spostato tutte le parti: 22 guasti su 307 non li provava nessuno, e i conti sembravano interi. Rifatti per nome (corsa 17). **Perché non succeda più:** `circuit_faults.py` scrive anche quanti guasti ha la lista intera, quindi parti di liste diverse si riconoscono.
- **Medi e bassi del giro 12:** `stuck.py --merge` contava i bit ma non le voci "mai scritto" e "non tenuto" (ora sì, e `--check` lo prova); `collect.py` perdeva i lavori dopo il centesimo e poteva svuotare una corsa senza più dati (ora legge tutte le pagine, e se i conti non tornano si ferma senza scrivere); due rimandi al file sbagliato e un elenco di giri vecchio. Tutti corretti.
- **Giro 13.** I due revisori hanno rifatto da soli il conto dei 307 guasti dai file delle prove: 198 visti e 109 no, ognuno una volta, come dice la lista. Medio: `RISULTATI.md` scriveva "ultimo esito: pulito" prima che il giro fosse finito. Bassi: `--check` non provava le voci "non tenuto"; `--merge` accettava un pezzo senza il suo conto delle voci "mai scritto"; `collect.py` poteva svuotare una corsa riaperta e ancora agli attrezzi; quattro frasi vecchie o in disaccordo. Tutti corretti.
- **Giro 14.** Il revisore ha tolto dai file veri, una alla volta, tutte le righe che contano: `--merge` le rifiuta tutte. I tre bassi restano aperti, con il motivo. 1) `collect.py` sostituisce le righe di una corsa già salvata se quella corsa viene fatta ripartire e la si rilegge prima della fine: le righe vecchie restano in git, e una corsa salvata non si fa ripartire, se ne apre una nuova. 2) `--check` prova il controllo delle voci "non tenuto" ma non che `--merge` lo chiami. 3) `--check` non prova che i pezzi abbiano lo stesso totale. Negli ultimi due casi `--merge` di oggi controlla giusto: manca solo la prova che se ne accorgerebbe se qualcuno togliesse quelle righe.
- **Perché i giri finiscono qui:** gli ultimi due hanno trovato solo dettagli dei programmi di prova e dei fogli, nessuno nel circuito, e il giro 14 ha già usato un metodo diverso: ha rotto apposta i programmi e i dati, invece di rileggerli.
