# Giro 5 di revisione (corsia a gruppo, registri): righe del Rocket a 64 core

Oggetto: commit 97295a45 (RISULTATI.md §2, §3, intestazione, §6; registri delle corse r64 interrotte; coda4.sh).

## gstack `review` (full review, tutti gli specialisti, istanza nuova)
Esito: **PULITO**. Critici 0, alti 0, medi 1, bassi 2.
- MEDIO: colonna "Oggi (migliorato)" e guadagno del Rocket a 64 core presi da `vcpl_oggi` invece di `oggi_migliorato` (2.550-3.394 e 1,51× invece di 2.549-3.334 e 1,49×). Corretto.
- BASSO: "fino a 29 per ciclo" smentito dalla riga nuova (32). Corretto.
- BASSO: "banco più pieno 156 su 256" smentito dal 162 della FPGA 3. Corretto.
- Attenzione senza voto: rilanciare `coda4.sh` riscrive il registro (git lo ridà).

## Revisore esterno (istanza nuova di Claude, solo file e domanda)
Esito: **PULITO**. Critici 0, alti 0, medi 2, bassi 3.
- MEDIO: lo stesso di gstack su `oggi_migliorato` (3.334/2.243 = 1,486, come `RISULTATO.md` r. 206-207). Corretto.
- MEDIO: "fino a 29 per ciclo". Corretto.
- BASSO: "156 su 256". Corretto.
- BASSO: il VCPL del chip intero si può stimare (FPGA più lenta, 2.243, perché le FPGA 6 e 7 senza vincoli stanno fra 1.926 e 1.986). Aggiunto come STIMATO.
- BASSO: la corsa delle porte si è fermata verso le 22:10 (ultima scrittura 22:09:57, senza `# fine`), non alle 23:10; la durata intera è circa 1 ora e mezza. Corretto.

Le correzioni vanno a un revisore nuovo (giro 6).
