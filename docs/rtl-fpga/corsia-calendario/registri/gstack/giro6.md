# Giro 6 di revisione (corsia a gruppo, registri): correzioni del giro 5

Oggetto: `git diff 97295a45 5bdf3893` (RISULTATI.md, giro5.md).

## gstack `review` (full review, tutti gli specialisti, istanza nuova)
Esito: **PULITO**. Critici 0, alti 0, medi 0, bassi 1.
- Rifatti dai registri: 2.549-3.334 (`oggi_migliorato`), 1,30-1,49× (1,2978 ... 1,4864), STIMATO 2.243 (FPGA 6 e 7 senza vincoli 1.976 e 1.928, RISULTATO.md r. 231 e 233), stop 22:09:57 senza `# fine`, 11,1 minuti per FPGA, 32 letture, 162 su 256. Tutti veri.
- BASSO: l'intestazione non elenca fra gli STIMATI il VCPL del chip con i vincoli. Corretto.

## Revisore esterno (istanza nuova di Claude, solo file e domanda)
Esito: **PULITO**. Critici 0, alti 0, medi 0, bassi 1.
- Stessi controlli, tutti veri; anche il vecchio 1,51× = 3394/2242 confermato come errore corretto.
- BASSO: lo stesso dell'intestazione. Corretto.
- Nota senza voto: ultima scrittura della corsa vincolata alle 00:15:01 (riavvio 00:18:59). Aggiunta.

Le due righe corrette si rileggono nel giro successivo, insieme ai risultati di Vivado.
