# Giro 2 sul codice: revisore esterno, commit 56415cf7 (25/12/2026)
Un'altra istanza di Claude, nuova, con solo i file e la domanda. Riassunto del rapporto.

**PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 4 BASSO.** Tutti corretti nel commit che aggiunge questo file.

| Voto | Rilievo provato | Correzione |
| --- | --- | --- |
| MEDIO | La prova 2 si chiudeva senza nessun bit confrontato | come nel rapporto gstack |
| MEDIO | Il file della 4b non diceva quali copie erano state confrontate: una copia con sé stessa dava lo stesso file | `build.sh` scrive nome della copia, impronta dei sorgenti e del programma; i file dei risultati li riportano e si controllano |
| BASSO | Righe doppie o sbagliate accettate accanto a quelle giuste (1c, 2, 4a) | si pretende il file riga per riga |
| BASSO | Il filtro contro i nomi interni del chip guardava solo l'inizio della riga | ora tutta la riga |
| BASSO | Prova 5 senza i cicli del motore; prova 6 senza dire che cosa ha misurato, e rapporto non ricalcolato | aggiunti e ricontrollati |
| BASSO | Errori di `chips.sh` non nascosti nei log pubblici | nascosti |

Rifatti dal revisore con esito identico: le 4 copie del chip, 1a, 1c, 2 (guscio buono), 4a, 4b.
