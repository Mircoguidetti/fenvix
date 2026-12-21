# Giro 7 di revisione (corsia a gruppo, registri): frequenza di Vivado e Lf 4

Oggetto: `git diff 7b24fd96 20dd48b4` (riassunto della corsa AWS del 21/12, frequenza.py, vincolo Lf 4 su Rocket grande e a 6 core, costo_aws.py, RISULTATI.md §1, intestazione, §5, §6; righe del giro 6).

## gstack `review` (full review, tutti gli specialisti, istanza nuova)
Esito: **PULITO**. Critici 0, alti 0, medi 1, bassi 4.
- Tutti i numeri rifatti (frequenza.py uguale a frequenza.txt; sha256 di corsia.v al commit 7b43e49f = af78c049116acfdc; solo un commento diverso da oggi). Repo pubblico: nessun dato da togliere (solo un IP privato della VPC).
- MEDIO: "Soluzione Lf 4" non confrontata con i due gruppi da 4 già misurati (Rocket grande: 779 a 250 MHz = 3,116 µs contro 3,156 di Lf 4). Corretto: confronto nel §1 e nel §5, motivo della scelta scritto.
- BASSO: commento di costo_aws.py superato. Corretto.
- BASSO: 09:02, 10:10 e "0 macchine, 0 dischi" non erano in un file. Corretto: `vivado/risultati/raccogli-aws-20261221.txt` (uscita incollata da Mirco, RIPORTATO; accensione dalla console).
- BASSO: percorsi da `op_r` (codice), non "indirizzo". Corretto.
- BASSO: flusso predefinito di Vivado da dichiarare. Corretto.
- Senza voto: `len(p) >= 3` con `p[3]` in frequenza.py. Corretto (>= 4).

## Revisore esterno (istanza nuova di Claude, solo file e domanda)
Esito: **PULITO**. Critici 0, alti 0, medi 1, bassi 2.
- MEDIO: "uguale o migliore" non regge sul Rocket grande con la seconda stima di Lf 2 (240,8 MHz: −1,7%). Corretto: "alla pari, dentro l'incertezza", sensibilità nel §5 e in frequenza.py.
- BASSO: uscita di raccogli.sh non salvata. Corretto (come sopra).
- BASSO: costo_aws.py e RISULTATI.md non allineati sul caso dei 68 min. Corretto.

Le correzioni vanno a un revisore nuovo (giro 8).
